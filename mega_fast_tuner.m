% --- TERGANE: AGGRESSIVE BRUTE-FORCE TUNER FOR ALL JOINTS ---
% This script forces high bandwidths to generate aggressive gains
% that can punch through stiction on small angles without ff_stiction.
clc; clear; close all; warning('off', 'all');

% 1. Define all joints and their physical transfer functions
joints = {
    'BASE',     [117.4],        [1, 126, 1895, -29.81];
    'SHOULDER', [5.353],        [1, 16.84, 101.3, 31.59];
    'ELBOW',    [37.73],        [1, 29.23, 765.4, 37.73];
    'WRIST',    [302.1 / 15],   [1, 25.58, 324.9, 0]
};

% 2. FORCE high-speed search space
wc_grid = 8.0 : 1.0 : 20.0;  % Extremely High Bandwidth (Speed)
pm_grid = 50 : 5 : 80;       % Relaxed Phase Margin (Allow some aggression)

types = {'PI', 'PIDF'};

fprintf('======================================================\n');
fprintf(' 🚀 RUNNING AGGRESSIVE HIGH-SPEED TUNER (PI & PIDF) 🚀 \n');
fprintf('======================================================\n\n');

for i = 1:size(joints, 1)
    joint_name = joints{i, 1};
    NUM = joints{i, 2};
    DEN = joints{i, 3};
    G = tf(NUM, DEN);
    
    for t = 1:length(types)
        ctype = types{t};
        fprintf('Aggressive %s tuning for %s...\n', ctype, joint_name);
        
        raw_results = [];
        
        for wc = wc_grid
            for pm = pm_grid
                try
                    opts = pidtuneOptions('PhaseMargin', pm);
                    [C, info] = pidtune(G, ctype, wc, opts);
                    
                    T = feedback(C*G, 1);
                    S = stepinfo(T);
                    
                    if ~isnan(S.SettlingTime) && isfinite(S.SettlingTime) && isfinite(C.Kp)
                        % Score heavily favors pure speed (low settling time)
                        % Overshoot is only penalized lightly to prevent absolute chaos
                        score = (S.SettlingTime * 10.0) + (S.Overshoot * 0.1);
                        
                        Kd_val = 0; N_val = 100;
                        if strcmp(ctype, 'PIDF')
                            Kd_val = C.Kd;
                            N_val = 1/C.Tf;
                        end
                        
                        raw_results = [raw_results; score, wc, pm, C.Kp, C.Ki, Kd_val, N_val, S.Overshoot, S.SettlingTime];
                    end
                catch
                    continue;
                end
            end
        end
        
        if isempty(raw_results)
            fprintf('  ❌ No stable %s parameters found at these high speeds.\n\n', ctype);
        else
            % Sort by score (lowest penalty = fastest settling time)
            raw_results = sortrows(raw_results, 1);
            best = raw_results(1, :);
            
            fprintf('  ✅ Best Aggressive %s found:\n', ctype);
            fprintf('     KP = %.4f;\n', best(4));
            fprintf('     KI = %.4f;\n', best(5));
            fprintf('     KD = %.4f; N = %.4f;\n', best(6), best(7));
            fprintf('     (Tuned Bandwidth: %0.1f rad/s | Phase Margin: %0.1f deg | Overshoot: %0.1f%% | Settling Time: %0.2fs)\n\n', ...
                best(2), best(3), best(8), best(9));
        end
    end
    fprintf('------------------------------------------------------\n');
end
fprintf('======================================================\n');
fprintf('            AGGRESSIVE TUNING COMPLETE                \n');
fprintf('======================================================\n');
