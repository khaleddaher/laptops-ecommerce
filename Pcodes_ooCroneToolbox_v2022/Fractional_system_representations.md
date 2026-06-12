# CRONE Toolbox: Fractional System Representations

This document is a readable guide based on the CRONE Toolbox "Fractional system representations" demonstration. It introduces the main classes for defining and manipulating fractional-order systems in MATLAB.

---

## 1. Fractional Explicit Polynomials (`frac_poly_exp`)

### SISO Case (Single-Input Single-Output)

By analogy to classical polynomials, fractional polynomials in the explicit form are defined as:

$$ fpe(s) = a_0 + \dots + a_i s^{\alpha_i} + \dots + a_N s^{\alpha_N} $$

where the $a_i$ refer to coefficients, and the word **explicit** refers to the real powers of $s$. Consequently, two linked vectors `[a_i]` and `[\alpha_i]` are necessary to define a `frac_poly_exp` object.

**Example:**
```matlab
fpe = frac_poly_exp([2 1 3], [1.2 0.5 0]);
```

**Output:**
```text
frac_poly_exp from input 1 to output:
2 s^1.2 + s^0.5 + 3
```

---

### MIMO Case (Multi-Input Multi-Output)

It is also possible to define `frac_poly_exp` objects of higher dimension which can be used for defining MIMO transfer functions (see `frac_tf` objects) with the help of cells.

**Example:**
```matlab
fpe_MIMO = frac_poly_exp({[1,2] [2 1 3]; 2 5}, {[2 0.3] [1.2 0.5 0]; 0.1 0});
```

**Output:**
```text
frac_poly_exp from input 1 to output:
#1: s^2 + 2 s^0.3
#2: 2 s^1.2 + s^0.5 + 3

frac_poly_exp from input 2 to output:
#1: 2 s^0.1
#2: 5
```

Another way for creating MIMO `frac_poly_exp` objects consists of concatenating existing SISO and/or MIMO objects.

**Example:**
```matlab
fpe_MIMO3 = [fpe_MIMO ; fpe, fpe];
```

**Output:**
```text
frac_poly_exp from input 1 to output:
#1: s^2 + 2 s^0.3
#2: 2 s^1.2 + s^0.5 + 3

frac_poly_exp from input 2 to output:
#1: 2 s^0.1
#2: 5

frac_poly_exp from input 3 to output:
#1: 2 s^1.2 + s^0.5 + 3
#2: 2 s^1.2 + s^0.5 + 3
```

---

### Overloaded Operators

Usual MATLAB operators (`isnan`, `isempty`, `==`, etc.) and functions (`+`, `-`, `*`, `^`) have been overloaded for the `frac_poly_exp` class.

**Example:**
```matlab
newfpe = 5 * fpe_MIMO - fpe_MIMO; 
sysfpe = fpe_MIMO^2;
```

**Output for `newfpe`:**
```text
frac_poly_exp from input 1 to output:
#1: 4 s^2 + 8 s^0.3
#2: 8 s^1.2 + 4 s^0.5 + 12

frac_poly_exp from input 2 to output:
#1: 8 s^0.1
#2: 20
```

**Output for `sysfpe`:**
```text
frac_poly_exp from input 1 to output:
#1: 4 s^1.3 + 2 s^0.6 + 6 s^0.1
#2: 10 s^1.2 + 5 s^0.5 + 15

frac_poly_exp from input 2 to output:
#1: 10 s^0.1
#2: 25
```

---

## 2. Fractional Implicit Polynomials (`frac_poly_imp`)

Fractional polynomials of the implicit form are defined as children of the `frac_poly_exp` class:

$$ fpi(s) = (fpe(s))^\beta $$

where the `frac_poly_exp` object $fpe(s)$ is held to the (fractional) power $\beta$ to define a `frac_poly_imp` object.

**Example:**
```matlab
fpi = frac_poly_imp(frac_poly_exp([2 1 3], [1.2 0.5 0]), 1.5);
```

**Output:**
```text
( 2 s^1.2 + s^0.5 + 3 )^1.5 
```

*Note: Usual operators can also be used with `frac_poly_imp` objects.*

---

## 3. Fractional Linear Time Invariant Base Class (`frac_lti`)

The `frac_lti` class has attributes common to and hence inherited in the three children classes (`frac_tf`, `frac_ss`, `frac_zpk`):

*   **`var`**: Variable name (default is `'s'`, but can be `'p'`, `'z'`, or `'q'`).
*   **`ver`**: Version number (automatically handled).
*   **`Ts`**: (Optional) Sampling period.
*   **`N`**: (Optional) Number of corner frequencies used in Oustaloup and Trigeassou approximations.
*   **`band`** (or `[wb, wh]`): (Optional) The frequency interval on which the fractional system is approximated.
*   **`sim`**: (Optional) Simulation method. Defaults to `"Grunwald"` if `N` and `band` are not entered, otherwise defaults to `"Oustaloup"`.

You can use `get(object_name, 'attribute_name')` to view attributes and `set(object_name, 'attribute_name', value)` to modify them.

---

## 4. Fractional Transfer Functions (`frac_tf`)

A fractional transfer function allows representing **uncommensurate** fractional systems:

$$ sys\_tf(s) = \frac{b_0 + \dots + b_M s^{\beta_M}}{a_0 + \dots + a_N s^{\alpha_N}} $$

or **commensurate** systems:

$$ sys\_tf(s) = \frac{c_0 + \dots + c_m s^{m \cdot v}}{d_0 + \dots + d_n s^{n \cdot v}} $$

The `frac_tf` class inherits from `frac_lti` and adds two attributes: `num` and `den` (both are `frac_poly_exp` objects).

### Example: Default Simulation Method (Grünwald)
```matlab
sys_tf = frac_tf(1, frac_poly_exp([5 1], [1.5 0]));
get(sys_tf, 'sim')
```

**Output:**
```text
 Frac_tf transfer function : 
      1  
--------------
 5 s^1.5 + 1  

ans =
    'Grunwald'
```

### Example: Oustaloup Approximation
To use Oustaloup's rational approximation, you specify the number of cells (`N`) and the frequency band.

```matlab
sys_tf = frac_tf(1, frac_poly_exp([5 1], [1.5 0]), 'N', 10, 'band', [1e-2 1e2]);
get(sys_tf, 'sim')
```

**Output:**
```text
ans =
    'Oustaloup'
```

### Example: Changing the Simulation Method
```matlab
set(sys_tf, 'sim', 'OustaloupTrigeassou');
get(sys_tf, 'sim')
```

**Output:**
```text
ans =
    'OustaloupTrigeassou'
```

---

## 5. Fractional State Space (`frac_ss`)

The fractional (or pseudo-) state space representation is based on:

$$ \frac{d^v x(t)}{dt^v} = A x(t) + B u(t) $$
$$ y(t) = C x(t) + D u(t) $$

The attributes are `A`, `B`, `C`, `D`, and the commensurate order `v`.

**Example:**
```matlab
A = 1; B = 2; C = 3; D = 4; v = 1.5;
sys_ss1 = frac_ss(A, B, C, D, v);
```

You can also generate a `frac_ss` object directly from a `frac_tf` object (and vice versa):
```matlab
sys_ss2 = frac_ss(sys_tf);
```

**Output:**
```text
a =
      x1          x2          x3
x1     0           0        -0.8
x2   0.5           0           0
x3     0         0.5           0

b =
    x1
u1   1
u2   0
u3   0

c =
    y1          y2          y3
x1   0           0         0.8

d =
    y1
u1   0

order =
    0.5000
```

---

## 6. Fractional Zero-Pole-Gain (`frac_zpk`)

A commensurable transfer function can always be written in a factorized form:

$$ sys\_zpk(s) = K \frac{(s^v + z_0) \dots (s^v + z_m)}{(s^v + p_0) \dots (s^v + p_n)} $$

The attributes are `z` (zeros), `p` (poles), `K` (gain), and `v` (commensurate order).

**Example:**
```matlab
z = -1; p = 2; K = 3; v = 1.5;
sys_zpk1 = frac_zpk(z, p, K, v);
```

**Output:**
```text
Fractionnal continuous-time zero-pole-gain system :
    3 * (s^1.5 + 1) 
    --------------
    (s^1.5 - 2) 
```

You can also convert a transfer function to `frac_zpk`:
```matlab
sys_zpk2 = frac_zpk(sys_tf);
```

**Output:**
```text
Fractionnal continuous-time zero-pole-gain system :
    0.2
    ------------------------------------------
    (s^0.5 + 0.584804) (s^0.5 -(0.292402 + 0.506455*i)) (s^0.5 -(0.292402 - 0.506455*i)) 
```
