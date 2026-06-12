# Pre-Defense Presentation Outline: Robotic Trajectory Control
**Target Duration:** 10 Minutes (~1 minute per slide)

---

## Slide 1: Title Slide
*   **Title:** High-Precision Trajectory Control of a Robotic Joint using ESP32 and Digital Twin Validation
*   **Subtitle:** Pre-Defense Presentation
*   **Visual:** A nice photo of your robotic arm or the physical hardware setup.
*   **Talking Point:** "Welcome to our pre-defense. Today we will walk you through our approach to controlling a robotic joint, starting from the physical hardware selection, moving into real-time firmware, and ending with our mathematical modeling and trajectory control strategy."

---

## Slide 2: Presentation Agenda
*   **Visual:** A simple bulleted list or a visual roadmap diagram.
*   **Talking Points:** 
    *   "Before we dive in, here is a quick overview of what we will cover today:"
    *   **1. Hardware Architecture (Slides 3-4):** Why we selected the ESP32-S3, BTS7960, and ADS1115, and how they connect.
    *   **2. Data Integrity (Slide 5):** Ensuring reliable communication using CRC-8 validation.
    *   **3. Real-Time Firmware (Slide 6):** How we utilized FreeRTOS to ensure strict, unblocked control loops.
    *   **4. System Modeling (Slide 7):** How we estimated the Transfer Function of our physical robot.
    *   **5. Trajectory Control (Slides 8-9):** Transitioning from simple step inputs to Trapezoidal Velocity Profiles using Simulink.
    *   **6. Validation (Slide 10):** Showing the final real-time MATLAB overlay of our hardware perfectly tracking the mathematical theory.

---

## Slide 3: Hardware Architecture & Selection
*   **Visual:** Photos or icons of the ESP32-S3, BTS7960, and ADS1115.
*   **Talking Points:** 
    *   **ESP32-S3 (The Brain):** Chosen for its dual-core architecture, high clock speed, and native FreeRTOS support. Crucially, it features a native **USB CDC (Communication Device Class)** port, bypassing traditional UART bridge bottlenecks to provide ultra-low-latency, high-speed streaming directly with MATLAB.
    *   **BTS7960 (The Muscle):** A MOSFET-based H-bridge chosen for its support of **high PWM frequencies (up to 25kHz)**, ensuring silent and smooth motor operation. Unlike older bipolar drivers (like L298N), it has a **negligible voltage drop**, ensuring the full 15V supply reaches the motors for maximum torque efficiency.
    *   **ADS1115 (The Senses):** A 16-bit external ADC. The ESP32's internal ADC is notoriously noisy and non-linear. The ADS1115 communicates via I2C and provides the pristine, high-resolution position data required for precise mathematical control.

---

## Slide 4: Hardware Interconnection
*   **Layout:** Picture of the block diagram on the left side of the slide; key points listed beside it on the right.
*   **Visual:** A block diagram showing the flow of data. (MATLAB PC <-> ESP32 <-> BTS7960 <-> Motor <-> Potentiometer <-> ADS1115 <-> ESP32).
*   **Talking Points:** 
    *   "Our system operates in a closed loop. The PC acts as the high-level trajectory planner, communicating with the ESP32 via the native high-speed USB CDC connection."
    *   "The ESP32 acts as the real-time controller, sending PWM signals to the motor driver and reading I2C data from the sensor."

---

## Slide 5: Data Integrity with CRC-8 Validation
*   **Layout:** CRC-8 packet diagram placed at the top/center; talking points and text added directly below the diagram.
*   **Visual:** A diagram of a packet structure: [HEADER] [PAYLOAD] [CRC8].
*   **Talking Points:** 
    *   "Because we are streaming control parameters and high-speed setpoints, any bit error caused by electrical noise (EMI) could result in unpredictable robot behavior."
    *   "We implemented a **Symmetric CRC-8 Validation** system (Polynomial 0x07). Every packet sent from MATLAB is checked by the ESP32, and every sensor packet sent back is checked by MATLAB."
    *   "If a checksum mismatch occurs, the packet is discarded. This ensures that the robot only ever acts on verified, pristine data, providing a critical layer of safety for high-speed motion."

---

## Slide 6: Real-Time Firmware with FreeRTOS
*   **Visual:** A diagram showing three concurrent FreeRTOS Tasks (Sensor Task, Serial Task, PID Task) with Mutex locks in the middle.
*   **Talking Points:** 
    *   "To achieve industrial-grade control, a simple Arduino `loop()` is insufficient. We utilized FreeRTOS to separate our system into dedicated tasks."
    *   "We implemented a strict **8-millisecond (125Hz)** Control Task that calculates the PID math. This loop never hangs or waits."
    *   "Data is safely shared between the Sensor Task and Control Task using **Mutexes**, ensuring memory is never corrupted. We also implemented an Exponential Moving Average (EMA) filter directly on the ESP32 to eliminate high-frequency sensor noise before it reaches the PID."

---

## Slide 7: System Identification (Plant Modeling)
*   **Visual:** A graph showing an open-loop step response (PWM voltage in, raw position out). 
*   **Talking Points:** 
    *   "Before we could control the robot smoothly, we needed to understand its physics. This is the longest and most critical part of our project."
    *   "We performed System Identification by sending open-loop voltage steps to the motor and logging the precise positional response over time."
    *   "Using MATLAB's System Identification Toolbox, we estimated a 3rd-order continuous transfer function. This mathematical model accurately represents the inertia, friction, and electrical characteristics of our physical hardware."

---

## Slide 8: The Control Problem (Why Step Inputs Fail)
*   **Visual:** A graph showing a violent, oscillating step response (from your earlier tests) and the motor voltage hitting the 15V saturation line.
*   **Talking Points:** 
    *   "Initially, we used standard step inputs for our PID controller (telling the robot to go from 0 to 90 degrees instantly)."
    *   "This caused two massive problems: **Actuator Saturation** (asking for impossible voltages) and **Stiction** (the motor sticking and slipping, causing violent oscillations)."
    *   "We realized that to fix this, we needed to stop commanding the robot where to be, and start commanding *how to get there*."

---

## Slide 9: Simulink & Trapezoidal Velocity Profiles
*   **Visual:** Screenshot of your Simulink model showing the Trapezoidal Trajectory block feeding into the PID block and the Plant.
*   **Talking Points:** 
    *   "We built a Digital Twin of our system in Simulink using our estimated Transfer Function."
    *   "We implemented a **Trapezoidal Velocity Profile**. Instead of a sudden step, the trajectory mathematically enforces a smooth acceleration phase, a constant cruising velocity, and a smooth deceleration phase."
    *   "Simulink allowed us to safely tune our PID gains and prove that this smooth reference curve completely eliminated saturation and stiction in simulation."

---

## Slide 10: Real-Time Hardware Validation (MATLAB)
*   **Visual:** Your most recent graph showing the Purple (Reference), Blue (Theory), and Red (Hardware) lines tightly hugging each other, alongside the control effort graph.
*   **Talking Points:** 
    *   "Finally, we ported our Simulink logic into a custom, real-time MATLAB script."
    *   "MATLAB calculates the normalized trajectory and streams precise setpoints to the ESP32 every 8 milliseconds."
    *   "As you can see in the results, our physical hardware (Red) tightly tracks our mathematical reference (Purple). We achieved such high electronic stiffness ($K_p = 80.5$) that the robot naturally overcomes its own internal friction without manual deadband hacks."

---

## Slide 11: Conclusion & Next Steps
*   **Talking Points:** 
    *   "In conclusion, by combining FreeRTOS real-time execution with mathematically sound trajectory generation, we transformed a jerky, sticking robotic joint into a smooth, predictable, and highly controllable system."
    *   "Our next steps involve applying this proven architecture across multiple joints simultaneously for complex, coordinated inverse kinematics."

---

## Slide 12: Q&A
*   **Visual:** "Thank You / Questions?"
