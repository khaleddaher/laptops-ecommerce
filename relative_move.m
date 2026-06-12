% --- TERGANE: RELATIVE MOVE & DATA LOGGER (ROBUST VERSION) ---
clc; delete(serialportfind); close all;

% ==========================================
% USER CONFIGURATION
% ==========================================
TARGET_JOINT   = 'elbow';   % 'base', 'shoulder', 'elbow', 'wrist', 'grip'
TARGET_DEGREES = 30;        % Relative movement in degrees
RUN_TIME_SEC   = 3.0;       % How long to record

% PID GAINS (PURE VOLTS/VOLTS)
Kp = 79.89;
Ki = 0;
Kd = 0;
FF_STICTION = 0;
DEADBAND_V  = 0;
% ==========================================

% Joint routing
switch lower(TARGET_JOINT)
    case 'base',     SENSOR_INDEX = 1; MOTOR_INDEX = 1;
    case 'shoulder', SENSOR_INDEX = 2; MOTOR_INDEX = 2;
    case 'elbow',    SENSOR_INDEX = 3; MOTOR_INDEX = 3;
    case 'wrist',    SENSOR_INDEX = 4; MOTOR_INDEX = 4;
    case 'grip',     SENSOR_INDEX = 1; MOTOR_INDEX = 5;
    otherwise, error('Unknown joint.');
end

% Serial setup
esp32 = serialport("COM8", 500000);
esp32.Timeout = 0.05;
flush(esp32);

% --- STEP 1: READ INITIAL POSITION ---
fprintf('Reading initial position...\n');
rxBuf = uint8([]);
initial_abs_volts = NaN;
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
        crcByte = rxBuf(30);
        if calcCRC8(payload) == crcByte
            voltages = typecast(uint8(payload(1:16)), 'single');
            initial_abs_volts = double(voltages(SENSOR_INDEX));
        end
        rxBuf = rxBuf(31:end);
    end
end

if isnan(initial_abs_volts)
    error('Could not read initial position. Check ESP32.');
end

% --- STEP 2: COMPUTE TARGET ---
TARGET_VOLTS_REL = TARGET_DEGREES * (3.3 / 360.0);
ABSOLUTE_SETPOINT = initial_abs_volts + TARGET_VOLTS_REL;

fprintf('Initial: %.3f V | Move: %.1f Deg | Target: %.3f V\n', ...
    initial_abs_volts, TARGET_DEGREES, ABSOLUTE_SETPOINT);

% --- STEP 3: PREPARE COMMAND ---
sp_byte = typecast(single(ABSOLUTE_SETPOINT), 'uint8');
kp_byte = typecast(single(Kp), 'uint8');
ki_byte = typecast(single(Ki), 'uint8');
kd_byte = typecast(single(Kd), 'uint8');
ff_byte = typecast(single(FF_STICTION), 'uint8');
db_byte = typecast(single(DEADBAND_V), 'uint8');
joint_idx = uint8(SENSOR_INDEX - 1);
payload = [uint8(1), joint_idx, sp_byte, kp_byte, ki_byte, kd_byte, ff_byte, db_byte, zeros(1, 2, 'uint8')];
pkt = [uint8(170), payload, calcCRC8(payload)];

% --- STEP 4: RECORDING LOOP (With continuous resend) ---
timeData = []; posData = []; effortData = [];
startTime = tic;
last_send_time = -inf;

while toc(startTime) < RUN_TIME_SEC
    elapsed = toc(startTime);

    % Resend command every 10ms to ensure the ESP32 stays in control
    if (elapsed - last_send_time) >= 0.010
        write(esp32, pkt, 'uint8');
        last_send_time = elapsed;
    end

    if esp32.NumBytesAvailable > 0
        rxBuf = [rxBuf, read(esp32, esp32.NumBytesAvailable, 'uint8')];
    end
    
    while numel(rxBuf) >= 30
        idx = find(rxBuf == 0xBB, 1);
        if isempty(idx), rxBuf = uint8([]); break; end
        if idx > 1, rxBuf = rxBuf(idx:end); end
        if numel(rxBuf) < 30, break; end
        
        payload = rxBuf(2:29);
        crcByte = rxBuf(30);
        if calcCRC8(payload) == crcByte
            voltages = typecast(uint8(payload(1:16)), 'single');
            raw_micros = typecast(uint8(payload(17:20)), 'uint32');
            pwms = typecast(uint8(payload(21:28)), 'int16');
            
            timeData = [timeData, double(raw_micros) / 1e6];
            posData  = [posData, (double(voltages(SENSOR_INDEX)) - initial_abs_volts) * (360/3.3)];
            effortData = [effortData, double(pwms(SENSOR_INDEX)) * (15/255)];
        end
        rxBuf = rxBuf(31:end);
    end
    pause(0.001);
end

% --- STEP 5: SAVE DATA ---
delete(esp32);
if ~isempty(timeData)
    timeData = timeData - timeData(1);
end

resp.time = timeData;
resp.pos  = posData;
resp.effort = effortData;
resp.target = TARGET_DEGREES;

var_name = sprintf('%sresponse', lower(TARGET_JOINT));
assignin('base', var_name, resp);

fprintf('Saved to workspace as: %s\n', var_name);

% Plot
figure('Color', 'w');
plot(timeData, posData, 'r', 'LineWidth', 2); grid on;
ylabel('Degrees'); title([upper(TARGET_JOINT) ' Response']);

function crc = calcCRC8(data)
  crc = uint8(0);
  for i = 1:numel(data)
    crc = bitxor(crc, uint8(data(i)));
    for j = 1:8
      if bitand(crc, uint8(0x80))
        crc = bitxor(bitshift(crc, 1), uint8(0x07));
      else
        crc = bitshift(crc, 1);
      end
    end
  end
end
