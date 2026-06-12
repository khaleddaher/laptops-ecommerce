# CRONE Toolbox: System Identification for Coefficient Estimation

This document provides a step-by-step walkthrough of the CRONE Toolbox demonstration for estimating coefficients of a fractional system using various identification algorithms.

---

## Step 1: Data Generation

Consider a continuous-time SISO fractional transfer function described by the following equation:

$$ G(s) =  \frac{0.5}{0.5 s^3 + 1.5 s^{1.5} + 1} $$

We first create a `frac_tf` object describing the model from fractional explicit polynomials:
```matlab
NUM = frac_poly_exp(0.5, 0);
DEN = frac_poly_exp([0.5 1.5 1], [3  1.5  0]);
sys_id = frac_tf(NUM, DEN);
```

Next, we generate synthetic data, simulate the system, and add artificial noise (`e`) to create realistic measured data (`yb`):
```matlab
Ts = 0.01;
u = [ones(100, 1); zeros(200,1); ones(500,1); zeros(800,1)] - 1; 
t = (0:length(u)-1)' * Ts;
e = 0.2 * randn(size(u));
y = lsim(sys_id, u, t);
yb = y + e; 
```

We then package this into an `iddata` object and plot it:
```matlab
ddata = iddata(yb, u, Ts);
figure(1), idplot(ddata)
```

*(End of Step 1)*

---

## Step 2: Analyze the Data-Generating System

Before identifying the system, we can look at the true step response and Bode diagram of our original data-generating system (`sys_id`).

```matlab
figure(2), step(sys_id, t);
bode(sys_id, {1e-2, 1e2});
```

*(End of Step 2)*

---

## Step 3: Least-Squares State-Variable Filter (LSSVF) Method

We first try to identify a model from the noisy data (`ddata`) using the traditional Least-Squares-based State-Variable Filter (LSSVF) method. 

We must define an initial model structure (`sys_init`) and specify the cut-off frequency and order of the SVF filter.

```matlab
% Define initialization structure
sys_init = frac_tf(frac_poly_exp([1], [0]), frac_poly_exp([1 1 1], [3  1.5  0]));

% Identify using LSSVF
sys_lssvf = lssvf(sys_init, ddata, [1e0  4]);
get(sys_lssvf, 'sys')
```

**Output:**
```text
 Frac_tf transfer function : 
            0.4908  
-------------------------------
 0.4604 s^3 + 1.491 s^1.5 + 1  
```

*(End of Step 3)*

---

## Step 4: Analyzing LSSVF Bias

As you can see, the originally defined system (`sys_id`) and the identified system (`sys_lssvf`) are not exactly the same. This happens because the output is corrupted by significant additive white noise.

Let's calculate the Noise-to-Signal Ratio (NSR):
```matlab
NSR = 10 * log10((y' * y) / (e' * e))
```

**Output:**
```text
NSR =
    6.8169
```
Because of this noise, the parameters identified by standard Least-Squares are biased.

*(End of Step 4)*

---

## Step 5: Instrumental Variable Technique (IVSVF)

To reduce the bias seen in the previous step, we can use an iterative bias reduction algorithm based on the Instrumental Variable (IV) technique built from an auxiliary model (`ivsvf`).

```matlab
sys_ivsvf = ivsvf(sys_init, ddata, [20, 1e-4], [1e0  3]);
get(sys_ivsvf, 'sys')
```

**Output:**
```text
 Frac_tf transfer function : 
            0.4916  
-------------------------------
 0.4698 s^3 + 1.498 s^1.5 + 1  
```
*Note: Sometimes an unstable model may be obtained initially. The toolbox implements a stabilization procedure to help the IV mechanism converge.*

*(End of Step 5)*

---

## Step 6: Simplified Refined Instrumental Variable (SRIVCF)

While IVSVF is asymptotically unbiased, it is suboptimal (variance is not minimal) and requires you to guess the cut-off frequency of the SVF filter.

It is usually better to use the **optimal iterative IV method (`srivcf`)**, which solves both problems and is the recommended first choice in practice.

```matlab
sys_srivcf = srivcf(sys_init, ddata, '0');
get(sys_srivcf, 'sys')
```

**Output:**
```text
 Frac_tf transfer function : 
            0.4929  
------------------------------
 0.464 s^3 + 1.494 s^1.5 + 1  
```

*(End of Step 6)*

---

## Step 7: Comparing the Methods

Let's compare how well each estimated model mimics the true output. The SRIVCF algorithm generally gives consistent estimates without bias and with minimum variance.

```matlab
figure(5)
plot(t, y, t, lsim(sys_lssvf, u, t),'k', ...
     t, lsim(sys_ivsvf, u, t),'r--',...
     t, lsim(sys_srivcf, u, t),'g-.')
legend('True Output', 'LSSVF output', 'IVSVF output', 'SRIVCF output')
title('Comparison between LSSVF, IVSVF and SRIVCF')
```

*(End of Step 7)*

---

## Step 8: Output-Error (OE) Algorithm

There is another way to identify a fractional system: using a continuous-time Output-Error (OE) model. This uses a nonlinear optimization approach to minimize the output error.

```matlab
sys_oe_coef = oe(sys_init, ddata, [], 'Coefficients');
get(sys_oe_coef, 'sys')
```

**Output:**
```text
Local minimum possible. lsqnonlin stopped because the final change in the sum of squares relative to its initial value is less than the value of the function tolerance.

 Frac_tf transfer function : 
             0.494  
-------------------------------
 0.4708 s^3 + 1.493 s^1.5 + 1  
```

We can plot this final model alongside the others for a complete comparison:
```matlab
figure(6)
plot(t, y, t, lsim(sys_lssvf, u, t),'k', ...
     t, lsim(sys_ivsvf, u, t),'r--',...
     t, lsim(sys_srivcf, u, t),'g-.',...
     t, lsim(sys_oe_coef, u, t),'c-.')
legend('True Output', 'LSSVF output', 'IVSVF output', 'SRIVCF output', 'OE output')
title('Comparison between LSSVF, IVSVF, SRIVCF and OE')
```

*(End of Step 8)*
