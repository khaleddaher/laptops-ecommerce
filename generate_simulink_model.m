% generate_simulink_model.m
% This script programmatically builds the exact Simulink .slx model 
% shown in the Professor's screenshot directly from MATLAB!

clc; clear;

sys = 'ProjKhaled_Rebuilt';

% Close it if we already generated it previously
if bdIsLoaded(sys)
    close_system(sys, 0);
end

disp('Building Simulink Model programmatically...');
new_system(sys);
open_system(sys);

%% 1. ADD BLOCKS
% Sources & Sinks
add_block('simulink/Sources/Step', [sys '/Step'], 'Position', [50, 100, 80, 130]);
add_block('simulink/Sinks/Scope', [sys '/Scope'], 'Position', [900, 100, 930, 130]);
add_block('simulink/Sinks/Scope', [sys '/Scope1'], 'Position', [550, 20, 580, 50]); % Effort Scope

% Math Operations
add_block('simulink/Math Operations/Gain', [sys '/Gain1'], 'Position', [120, 100, 180, 130], 'Gain', '3.3/360');
add_block('simulink/Math Operations/Sum', [sys '/Sum'], 'Position', [220, 105, 240, 125], 'Inputs', '+-');
add_block('simulink/Continuous/PID Controller', [sys '/PID Controller'], 'Position', [280, 97, 320, 133]);
add_block('simulink/Math Operations/Gain', [sys '/Gain'], 'Position', [370, 100, 420, 130], 'Gain', '15/255');

% Non-Linear & Continuous Plant
add_block('simulink/Discontinuities/Saturation', [sys '/Saturation'], 'Position', [470, 100, 500, 130], 'UpperLimit', '15', 'LowerLimit', '-15');
add_block('simulink/Continuous/Transfer Fcn', [sys '/Transfer Fcn'], 'Position', [570, 85, 700, 145], ...
    'Numerator', '[302.1/15]', 'Denominator', '[1 25.58 324.9 0]');
    
add_block('simulink/Math Operations/Gain', [sys '/Gain2'], 'Position', [780, 100, 840, 130], 'Gain', '360/3.3');

%% 2. CONNECT BLOCKS (AUTOROUTING ENABLED)
% Main track
add_line(sys, 'Step/1', 'Gain1/1', 'autorouting', 'on');
add_line(sys, 'Gain1/1', 'Sum/1', 'autorouting', 'on');
add_line(sys, 'Sum/1', 'PID Controller/1', 'autorouting', 'on');
add_line(sys, 'PID Controller/1', 'Gain/1', 'autorouting', 'on');
add_line(sys, 'Gain/1', 'Saturation/1', 'autorouting', 'on');
add_line(sys, 'Saturation/1', 'Transfer Fcn/1', 'autorouting', 'on');
add_line(sys, 'Transfer Fcn/1', 'Gain2/1', 'autorouting', 'on');
add_line(sys, 'Gain2/1', 'Scope/1', 'autorouting', 'on');

% Branch connections (Feedback and secondary scope)
add_line(sys, 'Saturation/1', 'Scope1/1', 'autorouting', 'on');
add_line(sys, 'Transfer Fcn/1', 'Sum/2', 'autorouting', 'on');

%% 3. FINAL SETTINGS
% We force Simulink to use the exact ODE45 continuous equations seen in the screenshot
set_param(sys, 'Solver', 'ode45');
set_param(sys, 'StopTime', '2.5');

% Save the file natively!
save_system(sys);
disp('SUCCESS! ProjKhaled_Rebuilt.slx has been created in your folder and opened on your screen.');
