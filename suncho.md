I can explain this directly using established engineering principles, so no web search is needed!

### The Concept of Synchronization

Synchronization is the critical process of electrically matching an incoming generator’s output parameters to a live, running power grid before closing the Generator Circuit Breaker (GCB) to connect them.

Connecting a generator to the grid without properly matching these parameters is equivalent to a massive short circuit. It causes immense transient currents and physical shockwaves that can permanently damage the generator windings, shear the turbine shaft, or collapse the local grid.

To safely synchronize, four exact conditions must be met:

1. 
**Voltage Magnitude:** The voltage of the generator must equal the grid voltage. This is adjusted using the Automatic Voltage Regulator (AVR) to change the rotor's excitation current.


2. 
**Frequency:** The generator frequency must match the grid frequency. In practice, the generator is kept *slightly* higher (e.g., $50.1\text{ Hz}$ for a $50\text{ Hz}$ grid) so that the moment the breaker closes, the machine acts as a generator and instantly picks up load rather than acting as a motor.


3. 
**Phase Sequence:** The rotation of the phases (e.g., L1-L2-L3) of the generator must exactly match the phase sequence of the grid. This is hardwired during commissioning.


4. 
**Phase Angle:** The voltage waveforms must be perfectly in step. The phase angle difference ($\delta$) between the generator's voltage sine wave and the grid's voltage sine wave must be exactly zero at the exact moment the breaker closes.



---

### The Calculations of Synchronization

While automatic synchronizers handle the physical closure, several fundamental calculations govern this process:

#### 1. Mechanical Speed vs. Electrical Frequency

To match the grid frequency, the turbine governor must spin the generator at a precise mechanical speed known as **Synchronous Speed ($N_s$)**. The calculation is:


$$N_s = \frac{120 \times f}{P}$$

* $N_s$ = Mechanical speed of the rotor in Revolutions Per Minute (RPM)
* $f$ = Target grid frequency (Hz)
* $P$ = Number of magnetic poles in the generator

*(For example, a 2-pole generator on a 50 Hz grid must spin at exactly 3000 RPM).*

#### 2. Slip Frequency

When bringing the generator online, the operator adjusts the speed so it is slightly faster than the grid. The difference between the two is the **Slip Frequency ($f_{slip}$)**, which dictates how fast the phase angle is rotating relative to the grid:


$$f_{slip} = f_{gen} - f_{grid}$$


If the slip frequency is too high, the breaker cannot close fast enough to catch the phase angle at $0^\circ$.

#### 3. Voltage Difference ($\Delta V$) Across the Breaker

If the breaker is closed when the phase angle ($\delta$) is *not* zero, a massive voltage difference appears across the open contacts, driving a damaging surge current. The effective voltage difference is calculated using the law of cosines:


$$\Delta V = \sqrt{V_{gen}^2 + V_{grid}^2 - 2 \cdot V_{gen} \cdot V_{grid} \cdot \cos(\delta)}$$

* If synchronized perfectly ($\delta = 0^\circ$ and $V_{gen} = V_{grid}$), then $\Delta V = 0\text{ Volts}$.
* If synchronized completely out of phase ($\delta = 180^\circ$), $\Delta V = 2 \times V_{grid}$, causing a catastrophic short-circuit current.

#### 4. Power Transfer (Synchronizing Power)

Once synchronized, the generator is electromagnetically "locked" to the grid. The amount of Active Power ($P$) the generator pushes into the grid is dictated by the Load Angle ($\delta$)—which is how far the mechanical rotor is pushed ahead of the grid's rotating magnetic field by the turbine:


$$P = \frac{|V_{gen}| \cdot |V_{grid}|}{X_s} \sin(\delta)$$

* $P$ = Active Power output (MW)
* $V_{gen}$ = Generator terminal voltage
* $V_{grid}$ = Grid voltage
* $X_s$ = Synchronous reactance of the generator
* $\delta$ = Load angle (power angle)

By increasing the fuel or steam to the turbine, the mechanical torque increases, pushing $\delta$ wider, which proportionally increases the MW output delivered to the grid.