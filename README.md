# Lithium-Ion Battery State Estimation and Charge Control

Academic team project, Systems Simulation Laboratory (ELE 3142), Manipal Institute of Technology, October 2026.

## Overview
A first-order Thevenin equivalent battery model is combined with a two-state Extended Kalman Filter (EKF) and a voltage-feedback PI charging controller. The estimator uses noisy current and voltage measurements to estimate state of charge (SOC) and polarization voltage. The controller independently regulates filtered terminal voltage, limiting commanded current to 0–40 A to produce a CC-CV-like charging profile.

```mermaid
flowchart LR
  PI[Voltage PI controller] --> CS[Ideal current source] --> B[Thevenin battery]
  B --> S[Voltage and current measurements] --> N[Simulated sensor noise]
  N --> E[EKF SOC estimate]
  N --> F[Voltage filter] --> PI
```

## Model parameters
| Parameter | Value |
|---|---:|
| Sample time | 100 us |
| Initial reference SOC | 0.5 |
| Initial EKF SOC | 0.3 |
| Compressed capacity | 46 A s |
| R0 | 0.05 ohm |
| R1 | 0.02 ohm |
| C1 | 1000/3600 F |
| Current noise standard deviation | 0.2 A |
| Voltage noise standard deviation | 0.1 V |
| Voltage reference | 54.6 V |
| Maximum current | 40 A |
| PI gains Kp, Ki | 10, 500 |
| Taper cutoff | 2.3 A |

## Files
- `battery_modelling_v2.slx`: integrated Simulink model.
- `battery_params.m`: workspace initialization.
- `battery_ekf.m`: standalone EKF source corresponding to the MATLAB Function implementation.
- `battery_metrics.m`: simulation, metric calculations and plots.
- [Saved simulation graphs](results/graphs.pdf): SOC tracking, noise spectrum, commanded current, terminal voltage, SOC error and OCV lookup curve (pages 1–6 respectively).

## Running the model
Use MATLAB R2024b, Simulink and Simscape Electrical Specialized Power Systems. Keep the model and scripts in the same MATLAB current folder.

```matlab
battery_params
open_system('battery_modelling_v2')
sim('battery_modelling_v2');
```

The model initialization callback also loads `battery_params`. Run `battery_metrics` to simulate again and calculate metrics using the logged timeseries. The ordinary run may stop at the taper cutoff. For the full two-second analysis, temporarily comment out the `Stop` block in the open model before running the metrics script, then restore it without saving the temporary change. The metrics script assumes the relevant thresholds are reached and enough data exists after 0.5 s. The original noise-spectrum plotting script is not included.

## Reported simulation results
| Metric | Reported value |
|---|---:|
| RMS SOC error after 0.5 s | 0.0003 (0.03 percentage points) |
| Maximum absolute SOC error after 0.5 s | 0.0011 |
| First entry into absolute SOC error band of 0.02 | 4 ms |
| Voltage overshoot | 0.266 V (0.49%) |
| Steady-state voltage error magnitude, full 2 s run | 0.0051 V |
| Reported settling interval (+/-0.1 V) | 0.331 s |
| Reported CC interval | 0.363 s |
| Reported taper cutoff | 0.890 s at SOC 0.991 |

These are archived report values, not independently rerun results. The CC interval is based on a voltage threshold in the metrics script; the saved current plot marks taper onset closer to 0.38 s. The settling metric is measured relative to the voltage threshold crossing, not simulation start. Convergence is first entry into the error band, not proof of remaining within it.

## Limitations
- Illustrative parameters and OCV curve; no measured battery data.
- Plant and EKF share exact parameters, so estimation performance is optimistic.
- Time-compressed simulation: approximately one simulated second represents one hour.
- Ideal current source; no independent current feedback loop or explicit CC/CV mode switch.
- EKF SOC is monitored, not used as charger feedback.
- No temperature, ageing or physical charger safety validation.


## Planned Extension: KF vs EKF Performance Comparison

A future extension of this project will investigate
the performance of the conventional Kalman Filter
(KF) and Extended Kalman Filter (EKF) for battery
state-of-charge estimation.

The comparative study will evaluate:

- SOC estimation accuracy
- Root Mean Square Error (RMSE)
- Mean Absolute Error (MAE)
- Maximum estimation error
- Convergence time
- Computational execution time
- Sensitivity to sensor noise
- Robustness against battery model mismatch
- Performance under different charging profiles

Both estimators will be evaluated under equivalent
simulation conditions to ensure a fair comparison.

The comparative study is planned and has not
yet been implemented or validated.



## Contributors

This project was developed as a team project
for the Systems Simulation Laboratory (ELE 3142)
at Manipal Institute of Technology.

| Contributor | GitHub Profile |
|---|---|
| V. Sharan Dhanvanthry Sharma | [GitHub](https://github.com/sharan-dhanvanthry) |
| Atla Durga Harsha Vardhan Reddy | [GitHub](https://github.com/har-web-crypto) |

Both contributors participated in the development
of the battery state estimation and charging
control simulation.

