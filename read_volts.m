% --- TERGANE: VOLTAGE RECORDER ---
% Press ENTER       -> Record current joint position (in Volts)
% Type 'q' + ENTER  -> Quit and save
% Press Ctrl+C      -> Force stop (serial port auto-released)
clc; delete(serialportfind);

% ── Serial setup ──────────────────────────────────────────────────────────────
esp32 = serialport("COM8", 500000);
esp32.Timeout = 0.05;
flush(esp32);

% ── Safety: ALWAYS release serial port on exit or Ctrl+C ─────────────────────
cleanupObj = onCleanup(@() cleanup_serial(esp32));

% ── DISABLE MOTORS SO ARM GOES LIMP ──────────────────────────────────────────
fprintf('Disabling motors...\n');
speed_bytes = typecast(int16([0,0,0,0,0]), 'uint8');
payload = [uint8(0), speed_bytes, zeros(1, 19, 'uint8')];
pkt = [uint8(170), payload, calcCRC8(payload)];
write(esp32, pkt, 'uint8');
pause(0.1);

% ── Wait for first valid reading ──────────────────────────────────────────────
fprintf('Connecting to ESP32...\n');
rxBuf = uint8([]);
current_volts = NaN(1,4);

t_sync = tic;
while toc(t_sync) < 2.0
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
      current_volts = double(voltages(1:4));
      rxBuf = rxBuf(31:end);
    else
      rxBuf = rxBuf(2:end); % Advance by 1 to re-sync
    end
  end
  pause(0.005);
end

if any(isnan(current_volts))
  error('Could not connect to ESP32. Check connection.');
end

fprintf('Connected! Live voltages: [%.4f, %.4f, %.4f, %.4f] V\n\n', current_volts);

% ── Record and save one point ──────────────────────────────────────────────────
assignin('base', 'pointt_v', current_volts);

fprintf('==========================================\n');
fprintf('  ✅ POINT RECORDED SUCCESSFULLY\n');
fprintf('  Saved to workspace as "pointt_v": [%.4f, %.4f, %.4f, %.4f] Volts\n');
fprintf('==========================================\n');

% ── CRC8 ──────────────────────────────────────────────────────────────────────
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

% ── Serial port cleanup (called automatically by onCleanup) ──────────────────
function cleanup_serial(s)
  try
    delete(s);
    fprintf('[Cleanup] Serial port released.\n');
  catch
    % Already closed, ignore
  end
end
