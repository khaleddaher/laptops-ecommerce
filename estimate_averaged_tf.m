% --- CRONE PLANT BODE PLOT (ELBOW) ---
clc; close all;

%% 1. Define Nominal Plant (0g Weight) -> elbowTF1
G_nom = tf([183.3], [1, 167.4, 3107, 183.9]);

%% 2. Define Perturbed Plant (200g Weight) -> elbowTF200
G_pert = tf([100.2], [1, 109.4, 2000, 351.9]);

%% 3. Plot Bode Diagram
figure('Name', 'Elbow Plant Variations', 'Color', 'w', 'WindowState', 'maximized');
bode(G_nom, 'b-', G_pert, 'r--');
grid on;
title('Elbow Dynamics: 0g (Nominal) vs 200g (Perturbed)');
legend('G_{nom} (0g Weight - elbowTF1)', 'G_{pert} (200g Weight - elbowTF200)', 'Location', 'southwest');

% Export to workspace for CRONE design
assignin('base', 'G_nom', G_nom);
assignin('base', 'G_pert', G_pert);
disp('G_nom and G_pert loaded into workspace for the ELBOW!');
