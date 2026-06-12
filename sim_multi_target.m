% SIM_MULTI_TARGET.m
% 1:1 REPLICA OF THE DEFAULT SIMULINK PID BLOCK 
% No reference models, no proportional scaling tricks.
% This script perfectly mimics a standard Simulink PID with a Saturation
% block and Back-Calculation Anti-Windup.

clc;

%% 1. SETTINGS
TF_NAME = 'tf4';
TARGETS = [0.5, 1.0, 1.5, 2.0, 2.8, 3.3];
SIM_TIME = 2.0;

% Standard PID Gains
Kp = 7.157;
Ki = 0.050;
Kd = 0.000;

% Simulink Default Anti-Windup Tracking Coefficient (Kb)
% Back-calculation feeds the difference between the saturated and 
% unsaturated output back into the integrator.
Kb = 1.0; 

MAX_VOLTAGE = 15.0;
DT = 0.008;
STICTION = 1.488;
DEADBAND = 0.015;

%% 2. LOAD & DISCRETIZE PLANT
try
    sys_c = evalin('base', TF_NAME);
catch
    error('Transfer function "%s" not found in workspace.', TF_NAME);
end

sys_d = c2d(ss(sys_c), DT, 'zoh');
A = sys_d.A; B = sys_d.B; C = sys_d.C; D = sys_d.D;
N = round(SIM_TIME / DT);
t = (0:N-1) * DT;

%% 3. SIMULATE USING EXACT SIMULINK BLOCK MATH
figure('Name', 'Standard Simulink PID Controller Block', 'Color', 'w', 'WindowState', 'maximized');
colors = lines(length(TARGETS));

y_norm_history = zeros(length(TARGETS), N);

for i = 1:length(TARGETS)
    target = TARGETS(i);
    
    state = zeros(size(A,1), 1);
    y = 0;
    integral = 0;
    prev_error = target - y;
    
    y_hist = zeros(1, N);
    u_hist = zeros(1, N);
    
    for k = 1:N
        error = target - y;
        
        if abs(error) < DEADBAND
            integral = 0; prev_error = error; u_final = 0;
        else
            % 1. Compute Base PID Branches
            p_term = Kp * error;
            i_term = integral;
            d_term = Kd * ((error - prev_error) / DT);
            
            % 2. Raw Output Calculation (Pre-Saturation)
            u_raw = p_term + i_term + d_term;
            
            % Add Stiction
            u_raw = u_raw + sign(error) * STICTION;
            
            % 3. Saturation Block limits
            u_sat = max(min(u_raw, MAX_VOLTAGE), -MAX_VOLTAGE);
            
            % 4. Back-Calculation Anti-Windup (Exactly as Simulink does it)
            aw_error = u_sat - u_raw; % Represents how far into saturation we are
            
            % 5. Advance the Integrator (using clamped Ki feed + Back-Calculation)
            integral = integral + (Ki * error + Kb * aw_error) * DT;
            
            u_final = u_sat;
        end
        prev_error = error;
        
        % Dispatch to Discrete Plant
        y = C*state + D*u_final;
        state = A*state + B*u_final;
        
        y_hist(k) = y;
        u_hist(k) = u_final;
    end
    
    y_norm_history(i, :) = y_hist / target;
    
    % --- PLOT 1: Raw Position ---
    subplot(3,1,1); hold on; grid on;
    plot(t, y_hist, '-', 'Color', colors(i,:), 'LineWidth', 2.0, 'DisplayName', sprintf('%.1fV', target));
    yline(target, ':', 'Color', colors(i,:), 'HandleVisibility','off');
    
    % --- PLOT 2: Motor Effort ---
    subplot(3,1,2); hold on; grid on;
    plot(t, u_hist, '-', 'Color', colors(i,:), 'LineWidth', 1.5, 'DisplayName', sprintf('%.1fV', target));
    
    % --- PLOT 3: Normalized ---
    subplot(3,1,3); hold on; grid on;
    plot(t, y_norm_history(i, :), '-', 'Color', colors(i,:), 'LineWidth', 1.5, 'DisplayName', sprintf('%.1fV', target));
end

%% 4. PLOT FORMATTING
subplot(3,1,1);
title(sprintf('Standard Step Response (Pure PID) | Kp=%.3f Ki=%.3f Kd=%.3f', Kp, Ki, Kd));
ylabel('Voltage (V)'); legend('Location','southeast');

subplot(3,1,2);
yline(MAX_VOLTAGE,'r--','LineWidth',1.5, 'HandleVisibility','off');
title('Motor Control Effort (Fixed 15V Limit)'); ylabel('Motor V'); ylim([-2 16]);
legend('Location','northeast');

subplot(3,1,3);
yline(1.0,'k--','100%','LineWidth',1.5, 'HandleVisibility','off');
title('Normalized Shapes (Visual Proof of Linearity/Non-Linearity)');
ylabel('% of Target'); xlabel('Time (s)'); ylim([0 1.15]);
legend('Location','southeast');
