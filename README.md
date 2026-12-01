# RSMLC Path-Tracking Simulations

MATLAB code to reproduce the three simulations in Section 5 of
**Robustness-Enhanced Sliding-Mode Learning Control for Path Tracking of
Autonomous Vehicles Under Uncertain Road Conditions**, by Zhikang Ge,
Hong Du, Chen Peng, Haiming Gao, Zhuo Wang, and Zhihong Man.

## Quick start

Use MATLAB R2020b or later with its standard graphics and Java support.
No additional toolboxes, Simulink models, Python packages, or input datasets
are required. Set the MATLAB current folder to the repository root and run
the following command.

```matlab
results = run_all_simulations;
```

The main entry point prints the convergence metrics for Simulation A and
the eight Table 2 metrics for Simulations B and C. It writes the following
files under `results/`, which Git ignores.

- `figures/` contains Figs. 4–12 as PDF and PNG files, plus the three
  individual panels of Fig. 12.
- `table2_metrics.csv` contains unrounded metrics for all 12 Table 2 rows.
- `simulation_A_metrics.csv` contains convergence and steering effort metrics.
- `simulation_responses.mat` contains the response trajectories and metrics.

## Control architecture

<p align="center">
  <a href="docs/images/rsmlc-control-architecture.png">
    <img src="docs/images/rsmlc-control-architecture.png" width="800" alt="RSMLC feedback loop from the reference path through recursive learning and steering to the vehicle and measured states">
  </a>
</p>

<p align="center"><em>Fig. 3. RSMLC control architecture for vehicle path tracking.</em></p>

## Simulations

| Case | Scenario | Paper |
| --- | --- | --- |
| [A](sim_A_convergence/run_sim_A_convergence.m) | Convergence on a 100 m radius curve at 20 m/s | Sec. 5.1, Figs. 4–7 |
| [B](sim_B_curvature_speed/run_sim_B_curvature_speed.m) | S-turn at 10 and 20 m/s on dry asphalt | Sec. 5.2, Figs. 8–10 |
| [C](sim_C_road_conditions/run_sim_C_road_conditions.m) | Dry asphalt, wet asphalt, and ice–snow at 14 m/s | Sec. 5.3, Figs. 11–12 |

Figure numbers follow the compiled paper. Simulation A compares conventional
sliding-mode learning control (SMLC) with robustness-enhanced sliding-mode
learning control (RSMLC). Simulations B and C also include proportional–
integral–derivative control (PID) and boundary-layer sliding-mode control
(BL-SMC).

### Run a single simulation

From the repository root, add the relevant scenario folder to the MATLAB
path and call its entry point. For example, to run Simulation C, use

```matlab
addpath('sim_C_road_conditions');
c = run_sim_C_road_conditions;
```

The three scenario entry points return their response data and export
figures. Each accepts an optional output folder, for example
`run_sim_C_road_conditions('my_results')`. The main entry point writes the
combined CSV and MAT outputs to `results/` in the repository root.

### Repository layout

Each `sim_*` folder contains its entry point and a MATLAB package with the
scenario model and plotting functions. The [utils/](utils/) folder contains
shared figure export and metric calculations.

## Numerical setup

All simulations use explicit Euler integration with a 1 ms time step and
limit the front-wheel steering angle to ±π/4 rad. The RSMLC increment is
limited to the same range before it is added to the previous command.
The vehicle has a mass of 980 kg and a yaw moment of inertia of 1,300 kg·m².
The center of mass is 1.05 m from the front axle and 1.32 m from the rear axle.

- **A** runs for 10 s with a cornering stiffness of 80,000 N/rad at each axle.
- **B** follows two adjoining semicircular arcs with radii of 100 m and
  50 m. The traversal time is rounded down to the 1 ms grid.
- **C** follows six tangent-continuous arcs of radius 100 m over 30 s.
  Curvature reverses every 5 s. The cornering stiffness at each axle is
  80,000 N/rad on dry asphalt (0–10 s), 40,000 N/rad on wet asphalt
  (10–20 s), and 7,500 N/rad on ice–snow (20–30 s).

At curvature switches in B and C, the simulation adjusts the yaw-error rate
to keep the physical yaw rate continuous. In C, the assumed RSMLC lower
bound on the steering input gain is 80 m/(s²·rad). It holds for the dry and
wet segments. The ice–snow segment evaluates performance below that bound.

The sliding-surface slope is 5. RSMLC uses learning gains of 0.0065 and
0.0085 and a dead-zone threshold of `1e-4`. SMLC uses gains of 0.15 and
0.20, a threshold of `1e-9`, and the nominal dry-road steering input gain.
PID uses negative feedback with nonnegative weights `[0.7, 0.3]` and gains
`Kp = [5.85, 1]`, `Ki = [0.05, 0]`, and `Kd = [2.45, 0]`, listed in lateral
error and yaw error order. Its integral uses left-rectangle accumulation.
BL-SMC uses a switching gain of 30, an offset of 0.01, a boundary-layer
thickness of 0.25, and a nominal cornering stiffness of 50,000 N/rad.

## Metric definitions

Mean and RMS values use all samples, including both endpoints. Table 2
takes the post-transient lateral peak from 3 s onward. The lateral settling
time is the first sample within the strict 0.01 m error band after which
the response stays inside that band until the first curvature switch.
In C, that switch occurs at 5 s. The command window prints the error and
steering metrics to four decimal places and the settling times to three.

For A, the sliding variable must remain within 2% of its initial
magnitude and the lateral error within 0.01 m for the rest of the run.
The post-transient lateral peak uses samples from 1.5 s onward, and the
steady steering RMS uses samples from 1 s onward.

## Citation

Replace the publication metadata placeholders when the final record is available.

```bibtex
@article{ge_rsmlc_path_tracking,
  author  = {Ge, Zhikang and Du, Hong and Peng, Chen and Gao, Haiming
             and Wang, Zhuo and Man, Zhihong},
  title   = {Robustness-Enhanced Sliding-Mode Learning Control for Path
             Tracking of Autonomous Vehicles Under Uncertain Road Conditions},
  journal = {PUBLICATION_METADATA_PENDING},
  year    = {YEAR_PENDING},
  doi     = {DOI_PENDING}
}
```

## License

Copyright © 2026 Zhikang Ge et al. [MIT License](LICENSE).
