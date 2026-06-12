% Simulate the base joint with Kp=112, Ki=12.72, and back-calculation
Kp = 112.0; Ki = 12.72; Kd = 0;
NUM = [117.4]; DEN = [1, 126, 1895, -29.81];
sys = tf(NUM, DEN);
[A, B, C, D] = tf2ss(NUM, DEN);
dt = 0.008;
sys_d = c2d(ss(A,B,C,D), dt, 'zoh');
A_d = sys_d.A; B_d = sys_d.B; C_d = sys_d.C;

t = 0:dt:4;
y = zeros(size(t));
u = zeros(size(t));
x = [0;0;0];
int_err = 0;

for k = 1:length(t)
    y_k = C_d * x;
    y(k) = y_k;
    e = 50 * (3.3/360) - y_k; % Step to 50 degrees
    
    p = Kp * e;
    u_raw = p + int_err;
    u_sat = max(min(u_raw, 15), -15);
    u(k) = u_sat;
    
    aw_error = u_sat - u_raw;
    int_err = int_err + (Ki * e + 1.0 * aw_error) * dt;
    
    x = A_d * x + B_d * u_sat;
end

figure;
plot(t, y * (360/3.3));
title('Simulated Response with Kb=1.0');
grid on;
saveas(gcf, 'sim_kb1.png');
