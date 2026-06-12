% =========================================================================
% DIRECT 1-LINE TUNING COMMANDS (NO LOOPS NEEDED)
% =========================================================================
% By passing the exact Bandwidth (wc) and Phase Margin (pm) we discovered 
% via the grid search, MATLAB will instantly spit out the exact same optimal 
% gains (Kp, Ki, Kd, N) without any loops!
% =========================================================================

% --- PURE PI CONFIGURATIONS ---

% 1. BASE (PI Mode) -> Best was Bandwidth 4.0 rad/s, Phase Margin 72 deg
C_base_PI     = pidtune(tf([117.4], [1, 126, 1895, -29.81]), 'PI', 4.0, pidtuneOptions('PhaseMargin', 72.0))

% 2. SHOULDER (PI Mode) -> Best was Bandwidth 2.0 rad/s, Phase Margin 69 deg
C_shoulder_PI = pidtune(tf([5.353], [1, 16.84, 101.3, 31.59]), 'PI', 2.0, pidtuneOptions('PhaseMargin', 69.0))

% 3. ELBOW (PI Mode) -> Best was Bandwidth 3.0 rad/s, Phase Margin 81 deg
C_elbow_PI    = pidtune(tf([37.73], [1, 29.23, 765.4, 37.73]), 'PI', 3.0, pidtuneOptions('PhaseMargin', 81.0))

% 4. WRIST (PI Mode) -> Best was Bandwidth 3.0 rad/s, Phase Margin 72 deg
C_wrist_PI    = pidtune(tf([302.1 / 15], [1, 25.58, 324.9, 0]), 'PI', 3.0, pidtuneOptions('PhaseMargin', 72.0))


% --- PIDF CONFIGURATIONS (with Derivative Damping) ---

% 5. SHOULDER (PIDF Mode) -> Best was Bandwidth 2.5 rad/s, Phase Margin 60 deg
C_shoulder_PIDF = pidtune(tf([5.353], [1, 16.84, 101.3, 31.59]), 'PIDF', 2.5, pidtuneOptions('PhaseMargin', 60.0))

% 6. ELBOW (PIDF Mode) -> Best was Bandwidth 4.0 rad/s, Phase Margin 72 deg
C_elbow_PIDF    = pidtune(tf([37.73], [1, 29.23, 765.4, 37.73]), 'PIDF', 4.0, pidtuneOptions('PhaseMargin', 72.0))

% 7. WRIST (PIDF Mode) -> Best was Bandwidth 5.0 rad/s, Phase Margin 63 deg
C_wrist_PIDF    = pidtune(tf([302.1 / 15], [1, 25.58, 324.9, 0]), 'PIDF', 5.0, pidtuneOptions('PhaseMargin', 63.0))
