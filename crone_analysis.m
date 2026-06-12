% BODE COMPARISON: Zero Load vs 180g vs 500g for each joint
clc; close all;

%% ── WRIST ────────────────────────────────────────────────────────────────────
G_wrist_0   = tf([645.4], [1, 480.3, 1.013e04, 0]);
G_wrist_180 = tf([206.6], [1, 167.8, 3537, 269.1]);
G_wrist_500 = tf([108.4], [1, 109.4, 2152, 310.3]);

figure('Name', 'WRIST — Bode Comparison', 'Color', 'w', 'WindowState', 'maximized');
bode(G_wrist_0, 'b-', G_wrist_180, 'r--', G_wrist_500, 'm-.');
title('WRIST — Bode Plot: Zero Load vs 180g vs 500g');
legend('Zero Load', '180g', '500g', 'Location', 'southwest');
grid on;

%% ── BASE ─────────────────────────────────────────────────────────────────────
G_base_0   = tf([142.9], [1, 130.8, 2351, 0]);
G_base_180 = tf([77.02], [1, 76.41, 1216, 245.1]);
G_base_500 = tf([94.75], [1, 127, 1430, 937.9]);

figure('Name', 'BASE — Bode Comparison', 'Color', 'w', 'WindowState', 'maximized');
bode(G_base_0, 'b-', G_base_180, 'r--', G_base_500, 'm-.');
title('BASE — Bode Plot: Zero Load vs 180g vs 500g');
legend('Zero Load', '180g', '500g', 'Location', 'southwest');
grid on;

%% ── ELBOW ────────────────────────────────────────────────────────────────────
G_elbow_0   = tf([185.2], [1, 157.3, 3145, 180.4]);
G_elbow_180 = tf([16.4],  [1, 32.6, 351.6, 40]);
G_elbow_500 = tf([64.8],  [1, 91.61, 2009, 714.2]);

figure('Name', 'ELBOW — Bode Comparison', 'Color', 'w', 'WindowState', 'maximized');
bode(G_elbow_0, 'b-', G_elbow_180, 'r--', G_elbow_500, 'm-.');
title('ELBOW — Bode Plot: Zero Load vs 180g vs 500g');
legend('Zero Load', '180g', '500g', 'Location', 'southwest');
grid on;

%% ── SHOULDER ─────────────────────────────────────────────────────────────────
G_shoulder_0   = tf([5.353], [1, 16.84, 101.3, 26.23]);
G_shoulder_180 = tf([167.7], [1, 351, 3409, 1183]);
G_shoulder_500 = tf([118.9], [1, 409.3, 4302, 33.24]);

figure('Name', 'SHOULDER — Bode Comparison', 'Color', 'w', 'WindowState', 'maximized');
bode(G_shoulder_0, 'b-', G_shoulder_180, 'r--', G_shoulder_500, 'm-.');
title('SHOULDER — Bode Plot: Zero Load vs 180g vs 500g');
legend('Zero Load', '180g', '500g', 'Location', 'southwest');
grid on;
