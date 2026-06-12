% tune_simulink_model.m
% This script automatically tunes your Simulink model's PID controller 
% taking the Saturation block into account natively via the Simulink API!

clc; clear; close all;

% Name of the Simulink model 
sys = 'ProjKhaled_Rebuilt';

% Ensure model is fully loaded but closed to visuals to speed up tuning
if ~bdIsLoaded(sys)
    load_system(sys);
end

disp('Preparing model for programmatic optimization...');

%% 1. CONFIGURE WORKSPACE & SCOPE LOGGING
% We must explicitly tell the model's Scope to dump its logged data into the 
% MATLAB workspace so our script can analyze the performance on each pass.
set_param([sys '/Scope'], 'SaveToWorkspace', 'on', 'SaveName', 'simout', 'DataFormat', 'Array');

% Ensure the PID block reads from workspace variables rather than hardcoded masks!
set_param([sys '/PID Controller'], 'P', 'Kp', 'I', 'Ki', 'D', 'Kd');

% Give the simulation a proper test duration and trigger the Step at t=0
% The plant's max physical slew rate is ~101 deg/sec at full 15V. 
% It needs a MINIMUM of 3.55 seconds to physically travel 360 degrees!
sim_time = 5.0; 
set_param(sys, 'StopTime', num2str(sim_time));
set_param([sys '/Step'], 'Time', '0', 'Before', '0', 'After', '360');

%% 2. INITIALIZE COST OPTIMIZATION (FMINSEARCH)
% Initial guess [Kp, Ki, Kd]
% Using a mathematically sound guess to allow the optimizer gradient to find 
% the perfect balance of slamming the 15V wall without violent overshoot.
initial_guess = [70.0, 5.0, 0.5]; 

disp('Starting Nonlinear Saturation Optimizer...');
disp('The actual ode45 solver is now running the model hundreds of times in the background...');

% Setup optimization visually
options = optimset('Display','iter', 'TolX', 1e-3, 'TolFun', 1e-3, 'MaxIter', 400);

% Run Nelder-Mead Optimization using our custom Simulink cost function
best_gains = fminsearch(@(gains) simulate_simulink_cost(abs(gains), sys), initial_guess, options);
best_gains = abs(best_gains); % Strictly positive gains

%% 3. REPORT AND PLOT RESULTS
fprintf('\n=====================================\n');
fprintf('        OPTIMIZATION COMPLETE        \n');
fprintf('=====================================\n');
fprintf('Optimal Kp : %.4f\n', best_gains(1));
fprintf('Optimal Ki : %.4f\n', best_gains(2));
fprintf('Optimal Kd : %.4f\n', best_gains(3));

% Apply best gains to base workspace for final native simulation
Kp = best_gains(1);
Ki = best_gains(2);
Kd = best_gains(3);
assignin('base', 'Kp', Kp);
assignin('base', 'Ki', Ki);
assignin('base', 'Kd', Kd);

% Run final sim
out = sim(sys, 'SrcWorkspace', 'current');
y_final = out.simout;
t_final = out.tout;
if size(y_final,2) > 1, y_final = y_final(:,end); end

% Pull effort Scope logs
set_param([sys '/Scope1'], 'SaveToWorkspace', 'on', 'SaveName', 'simout_effort', 'DataFormat', 'Array');
out = sim(sys, 'SrcWorkspace', 'current');
u_final = out.simout_effort;
if size(u_final,2) > 1, u_final = u_final(:,end); end

figure('Name', 'Nonlinear Saturated PID Result', 'Color', 'w', 'WindowState', 'maximized');
subplot(2,1,1);
plot(t_final, y_final, 'b-', 'LineWidth', 2.0); hold on; grid on;
yline(360, 'k--', 'Target', 'LineWidth', 1.5);
title(sprintf('Final Optimized Output | Kp=%.3f Ki=%.3f Kd=%.3f', best_gains(1), best_gains(2), best_gains(3)));
ylabel('Position (Degrees)'); 

subplot(2,1,2);
plot(t_final, u_final, 'g-', 'LineWidth', 1.5); hold on; grid on;
yline(15, 'r--', 'Saturation Wall', 'LineWidth', 1.5);
yline(-15, 'r--', 'LineWidth', 1.5);
title('Motor Control Effort');
ylabel('Volts'); xlabel('Time (s)');
ylim([-2 16]);

disp('Done! The optimized gains are ready.');

%% --- INTERNAL SIMULINK HOOK ALGORITHM ---
function cost = simulate_simulink_cost(gains, sys)
    % Declare variables LOCALLY so standard SrcWorkspace='current' instantly finds them!
    Kp = gains(1);
    Ki = gains(2);
    Kd = gains(3);
    
    % FIRE THE SIMULINK ODE45 ENGINE NATIVELY!
    try
        sim_data = sim(sys, 'SrcWorkspace', 'current', 'ReturnWorkspaceOutputs', 'on');
    catch
        cost = 1e6; % Penalize severely if math breaks or unstable
        return;
    end
    
    y = sim_data.simout;
    t = sim_data.tout;
    if size(y,2) > 1, y = y(:,end); end
    
    target = 360; % Assuming Step block target converts to 360 degrees
    error = target - y;
    
    % COST EVALUATION
    dt = mean(diff(t));
    if isnan(dt) || isempty(t); cost = 1e6; return; end
    
    % ITAE (Integral of Time Absolute Error) forces fast settling around the target
    cost = sum(abs(error) .* t) * dt;
    
    % Heavy penalty for catastrophic overshoot
    overshoot = max(y) - target;
    if overshoot > 0
        cost = cost + (overshoot * 50); 
    end
    
    % Stability penalty 
    if any(isnan(y)) || any(isinf(y))
        cost = 1e6;
    end
end
