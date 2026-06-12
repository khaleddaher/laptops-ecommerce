% evaluate_cases.m
warning('off', 'all');
fprintf('Evaluating transient responses...\n\n');

cases = {'base', 'shoulder', 'elbow', 'wrist', 'grip'};

for i = 1:length(cases)
    joint = cases{i};
    switch joint
        case 'base'
            Kp = 115.929311299854; Ki = 13.5717061940131; Kd = 0; N = 100;
            NUM = [117.4]; DEN = [1, 126, 1895, -29.81];
        case 'shoulder'
            Kp = 45.9424; Ki = 30.4600; Kd = 2.1967; N = 285.7070;
            NUM = [5.353]; DEN = [1, 16.84, 101.3, 31.59];
        case 'elbow'
            Kp = 80.0030;  Ki = 57.4640;  Kd = 2.2487;  N = 457.1300;
            NUM = [37.73]; DEN = [1, 29.23, 765.4, 37.73];
        case 'wrist'
            Kp = 75.7172; Ki = 57.5026; Kd = 2.0452; N = 5.9470;
            NUM = [302.1 / 15]; DEN = [1, 25.58, 324.9, 0];
        case 'grip'
            Kp = 50; Ki = 0; Kd = 0; N = 100;
            NUM = [302.1 / 15]; DEN = [1, 25.58, 324.9, 0];
    end
    
    G = tf(NUM, DEN);
    C = pid(Kp, Ki, Kd, 1/N);
    T = feedback(C*G, 1);
    S = stepinfo(T);
    
    fprintf('--- %s JOINT ---\n', upper(joint));
    fprintf('  Rise Time:     %.3f seconds\n', S.RiseTime);
    fprintf('  Settling Time: %.3f seconds\n', S.SettlingTime);
    fprintf('  Overshoot:     %.2f %%\n', S.Overshoot);
    fprintf('  Peak:          %.3f\n\n', S.Peak);
end
