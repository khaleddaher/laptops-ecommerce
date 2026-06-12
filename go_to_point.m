% --- TERGANE: GO TO POINT ---
% Hit RUN -> arm moves all 4 joints to the target voltages.
clc; delete(serialportfind);

% ==========================================
% TARGET POINT (Absolute Sensor Voltages)
% ==========================================
%              Base    Shoulder  Elbow   Wrist
TARGET_V = [  2.2075,  2.2337,  2.7046, 1.7129 ];

% ── Timing ──
RUN_TIME_SEC = 4;

% ── PID Gains ──
% 1 = Enable joint, 0 = Disable joint (stay off)
JOINT_ENABLE = [1, 1, 1, 1];

KP_arr = [106.8,   56.76,   177.4,   87.31 ];
KI_arr = [11.63,   16.49,   30,      8.258 ];
KD_arr = [0,       0,       0,       0     ];
N_arr  = [100,     285.707, 457.13,  5.947 ];
FF_arr = [0,       0,       0,       0     ];
DB_arr = [0,       0,       0,       0     ];

% ==========================================
% SERIAL SETUP
% ==========================================
esp32 = serialport("COM8", 500000);
esp32.Timeout = 0.05;
flush(esp32);
cleanupObj = onCleanup(@() cleanup_port(esp32));

% ── Read initial voltages ─────────────────────────────────────────────────────
fprintf('Reading initial position...\n');
rxBuf = uint8([]);
initial_v = NaN(1,4);

t_sync = tic;
while toc(t_sync) < 1.0
  if esp32.NumBytesAvailable > 0
    rxBuf = [rxBuf, read(esp32, esp32.NumBytesAvailable, 'uint8')];
  end
  while numel(rxBuf) >= 30
    idx = find(rxBuf == 0xBB, 1);
    if isempty(idx), rxBuf = uint8([]); break; end
    if idx > 1, rxBuf = rxBuf(idx:end); end
    if numel(rxBuf) < 30, break; end
    payload = rxBuf(2:29);
    if calcCRC8(payload) == rxBuf(30)
      initial_v = double(typecast(uint8(payload(1:16)), 'single'));
    end
    rxBuf = rxBuf(31:end);
  end
  pause(0.005);
end

if any(isnan(initial_v))
  error('Could not read from ESP32.');
end

fprintf('Current : [%.4f, %.4f, %.4f, %.4f] V\n', initial_v);
fprintf('Target  : [%.4f, %.4f, %.4f, %.4f] V\n', TARGET_V);

% ==========================================
% SEND COMMANDS (one 32-byte packet per joint)
% ==========================================
for j = 0:3
  if JOINT_ENABLE(j+1) == 1
    sp = typecast(single(TARGET_V(j+1)), 'uint8');
    kp = typecast(single(KP_arr(j+1)), 'uint8');
    ki = typecast(single(KI_arr(j+1)), 'uint8');
    kd = typecast(single(KD_arr(j+1)), 'uint8');
    ff = typecast(single(FF_arr(j+1)), 'uint8');
    db = typecast(single(DB_arr(j+1)), 'uint8');
    nn = typecast(single(N_arr(j+1)),  'uint8');
    payload = [uint8(1), uint8(j), sp, kp, ki, kd, ff, db, nn];
  else
    z4 = typecast(single(0), 'uint8');
    payload = [uint8(1), uint8(j), z4, z4, z4, z4, z4, z4, z4];
  end
  pkt = [uint8(170), payload, calcCRC8(payload)];
  write(esp32, pkt, 'uint8');
end

fprintf('Moving to target...\n');

% ==========================================
% RECORD DATA
% ==========================================
timeData = []; posData = []; effortData = [];
crcFails = 0; rxBuf = uint8([]);

startTime = tic;
while toc(startTime) < RUN_TIME_SEC
  if esp32.NumBytesAvailable > 0
    rxBuf = [rxBuf, read(esp32, esp32.NumBytesAvailable, 'uint8')];
  end
  while numel(rxBuf) >= 30
    idx = find(rxBuf == 0xBB, 1);
    if isempty(idx), rxBuf = uint8([]); break; end
    if idx > 1, rxBuf = rxBuf(idx:end); end
    if numel(rxBuf) < 30, break; end
    payload = rxBuf(2:29);
    if calcCRC8(payload) == rxBuf(30)
      v = double(typecast(uint8(payload(1:16)), 'single'));
      t = double(typecast(uint8(payload(17:20)), 'uint32')) / 1e6;
      p = double(typecast(uint8(payload(21:28)), 'int16'));
      timeData   = [timeData, t];
      posData    = [posData, v'];
      effortData = [effortData, p'];
    else
      crcFails = crcFails + 1;
    end
    rxBuf = rxBuf(31:end);
  end

  % Resend periodically
  if ~isempty(timeData) && mod(size(posData,2), 50) == 0
    for j = 0:3
      if JOINT_ENABLE(j+1) == 1
        sp = typecast(single(TARGET_V(j+1)), 'uint8');
        kp = typecast(single(KP_arr(j+1)), 'uint8');
        ki = typecast(single(KI_arr(j+1)), 'uint8');
        kd = typecast(single(KD_arr(j+1)), 'uint8');
        ff = typecast(single(FF_arr(j+1)), 'uint8');
        db = typecast(single(DB_arr(j+1)), 'uint8');
        nn = typecast(single(N_arr(j+1)),  'uint8');
        payload = [uint8(1), uint8(j), sp, kp, ki, kd, ff, db, nn];
      else
        z4 = typecast(single(0), 'uint8');
        payload = [uint8(1), uint8(j), z4, z4, z4, z4, z4, z4, z4];
      end
      pkt = [uint8(170), payload, calcCRC8(payload)];
      write(esp32, pkt, 'uint8');
    end
  end
  pause(0.001);
end

% ── Stop all joints ──────────────────────────────────────────────────────────
for j = 0:3
  z4 = typecast(single(0), 'uint8');
  payload = [uint8(1), uint8(j), z4, z4, z4, z4, z4, z4, z4];
  pkt = [uint8(170), payload, calcCRC8(payload)];
  write(esp32, pkt, 'uint8');
end

fprintf('Done. CRC failures: %d / %d\n', crcFails, size(posData,2)+crcFails);

% Zero timeline
if ~isempty(timeData), timeData = timeData - timeData(1); end

% ==========================================
% PLOT
% ==========================================
joint_names = {'BASE', 'SHOULDER', 'ELBOW', 'WRIST'};
figure('Name', 'TERGANE | Go To Point', 'Color', 'w', 'WindowState', 'maximized');
for i = 1:4
  subplot(2,2,i); hold on; grid on;
  plot(timeData, posData(i,:) * (360/3.3), 'r-', 'LineWidth', 2, 'DisplayName', 'Hardware');
  yline(TARGET_V(i) * (360/3.3), 'k-', 'LineWidth', 1.5, 'DisplayName', 'Target');
  title(sprintf('[%s] Kp=%.1f Ki=%.1f', joint_names{i}, KP_arr(i), KI_arr(i)));
  ylabel('Degrees'); xlabel('Time (s)');
  legend('Location','southeast');
  hold off;
end

% ── Functions ─────────────────────────────────────────────────────────────────
function crc = calcCRC8(data)
  crc = uint8(0);
  for i = 1:numel(data)
    crc = bitxor(crc, uint8(data(i)));
    for j = 1:8
      if bitand(crc,uint8(0x80)), crc = bitxor(bitshift(crc,1),uint8(0x07));
      else, crc = bitshift(crc,1); end
    end
  end
end

function cleanup_port(s)
  try, delete(s); fprintf('[Cleanup] Port released.\n'); catch, end
end
