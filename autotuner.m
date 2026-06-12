% AUTOTUNER.m
% This script simulates the exact ESP32 constraints (15V saturation, 125Hz loop, anti-windup)
% to optimize Kp, Ki, Kd gains for a given identified plant model.

clc; clear; close all;

%% 1. SETTINGS
TF_NAME = 'OL_33';           % Name of the Transfer Function in the workspace
TARGET_VOLTAGE_STEP = 1.0;   % Step size to optimize over (e.g. 1V jump)
DESIRED_SETTLING_TIME = 0.5; % Not explicitly strictly enforced, but S-curve behavior modeled

% ESP32 Hardware Constraints
MAX_VOLTAGE = 15.0;          % Saturation limit applied mechanically
DT = 0.008;                  % 125Hz loop time identically matching ESP32 firmware
SIM_TIME = 2.0;              % Total simulation time to evaluate

%% 2. LOAD & DISCRETIZE PLANT
try
    sys_c = evalin('base', TF_NAME);
catch
    error('Could not find transfer function "%s" in workspace. Make sure to identify your model first!', TF_NAME);
end

% Convert continuous transfer function to discrete state-space to run a real-time manual logic simulation
sys_d = c2d(ss(sys_c), DT, 'zoh');

%% 3. COST FUNCTION SETUP
% Initial guess [Kp, Ki, Kd]
initial_guess = [1.0, 0.0, 0.0]; 

disp('Starting Non-Linear Optimization (Saturation physics included)...');
options = optimset('Display','iter', 'MaxIter', 400, 'TolX', 1e-3, 'TolFun', 1e-3);

% We use absolute value natively so gains gracefully remain strictly Positive (>=0)
best_gains = fminsearch(@(gains) simulate_cost(abs(gains), sys_d, DT, SIM_TIME, TARGET_VOLTAGE_STEP, MAX_VOLTAGE), initial_guess, options);
best_gains = abs(best_gains);

fprintf('\n=====================================\n');
fprintf('        OPTIMIZATION COMPLETE        \n');
fprintf('=====================================\n');
fprintf('Optimal Kp : %.4f\n', best_gains(1));
fprintf('Optimal Ki : %.4f\n', best_gains(2));
fprintf('Optimal Kd : %.4f\n', best_gains(3));

% Recommend the controller format to use in matlabcode
fprintf('\nTo use this immediately, simply plug these gains into matlabcode/absolutetarget:\n');
fprintf('RAW_KP = %.4f;\nRAW_KI = %.4f;\nRAW_KD = %.4f;\n\n', best_gains(1), best_gains(2), best_gains(3));

%% 4. PLOT THE RESULTS
[cost, y_history, u_history, t] = simulate_cost(best_gains, sys_d, DT, SIM_TIME, TARGET_VOLTAGE_STEP, MAX_VOLTAGE);

figure('Name', 'Optimized PID with Constrained Saturation', 'Color', 'w', 'WindowState', 'maximized');
subplot(2,1,1);
plot(t, y_history, 'b-', 'LineWidth', 2); hold on;
yline(TARGET_VOLTAGE_STEP, 'k--', 'Target', 'LineWidth', 1.5);
title(sprintf('[%s] Simulated Output (Kp=%.3f, Ki=%.3f, Kd=%.3f)', TF_NAME, best_gains(1), best_gains(2), best_gains(3)), 'Interpreter', 'none');
ylabel('Joint Voltage (V)');
grid on; legend('Simulated Output', 'Location', 'southeast');

subplot(2,1,2);
plot(t, u_history, 'g-', 'LineWidth', 2); hold on;
yline(MAX_VOLTAGE, 'r--', 'Max Voltage Limit', 'LineWidth', 1.5);
yline(-MAX_VOLTAGE, 'r--', 'LineWidth', 1.5);
title('Motor Control Effort (Saturation Applied)');
ylabel('Motor Output (-15V to 15V)'); xlabel('Time (s)');
grid on; legend('Clamped Motor Voltage', 'Location', 'northeast');


%% --- INTERNAL SIMULATION FUNCTION ---
function [cost, y_history, u_history, t_history] = simulate_cost(gains, sys_d, dt, sim_time, target, max_v)
    Kp = gains(1);
    Ki = gains(2);
    Kd = gains(3);
    
    A = sys_d.A;
    B = sys_d.B;
    C = sys_d.C;
    D = sys_d.D;
    
    N = round(sim_time / dt);
    
    state = zeros(size(A,1), 1);
    y = 0;
    
    integral = 0;
    prev_error = target - y;
    
    y_history = zeros(1, N);
    u_history = zeros(1, N);
    t_history = (0:N-1) * dt;
    
    % Emulate hardware initial Proportional Calculation
    stepScale = abs(target - 0) / 3.3;
    dynamic_pwm_limit = max(stepScale * 255.0, 30.0);
    dynamic_limit_v = dynamic_pwm_limit * (max_v / 255.0);
    
    cost = 0;
    
    for k = 1:N
        error = target - y;
        
        % Anti-windup clamping natively mirroring ESP32 code!
        integral = integral + error * dt;
        max_int = 1.0 / max(Ki, 0.001);
        integral = max(min(integral, max_int), -max_int);
        
        deriv = (error - prev_error) / dt;
        prev_error = error;
        
        % Calculate raw PID output (3.3V domain conceptually projected to 15V logic)
        u_raw = Kp*error + Ki*integral + Kd*deriv;
        
        % Saturation (Dynamic Limit mechanics mapping identical S-curves)
        u_clamped = max(min(u_raw, dynamic_limit_v), -dynamic_limit_v);
        
        % Step discrete plant logic mathematically mapping real time
        y = C * state + D * u_clamped;
        state = A * state + B * u_clamped;
        
        % Save history states
        y_history(k) = y;
        u_history(k) = u_clamped;
        
        % --- COST CALCULATION ENGINE ---
        time_elapsed = k * dt;
        
        % 1. Standard Error tracking (ITAE - Integral of Time-weighted Absolute Error)
        % This forces the arm to settle exactly around the target over time.
        cost = cost + abs(error) * time_elapsed * dt;
        
        % 2. Heavy Penalty for Overshoot 
        % We want smooth, locked approaches, not a bouncing pogo-stick!
        if y > target
            cost = cost + (y - target) * 25 * dt; 
        end
        
        % 3. Smoothing Penalty for high-frequency control effort oscillation 
        % (Saves the motor from chattering/shaking needlessly!)
        if k > 1
             cost = cost + abs(u_history(k) - u_history(k-1)) * 0.05;
        end
    end
end
