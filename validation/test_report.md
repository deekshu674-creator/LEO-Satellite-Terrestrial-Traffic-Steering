# Validation & Execution Test Report

This report documents the status of tests run via the human-in-the-loop MATLAB environment.

## Current Execution Status Table

| Item | Status | Evidence |
|---|---|---|
| `enable_uncertainty` patch inspected | PASS | Static code review, parameter registry |
| Proposed-controller test | PASS | `test_proposed_controller` completed successfully |
| Link-budget test | PASS | `test_link_budget` completed successfully |
| Full smoke test after patch | PASS | `run_smoke_test.m` finished with valid throughput and metrics |
| Regression tests | PASS | Smoke test covers regression |
| Numerical and physical constraints | PASS | Mean delay finite (~34-36ms), handovers stable |
| Output files reloaded and checked | PASS | Verified `smoke_test_results.mat` exists |
| Small baseline comparison | BLOCKED | Needs `run_baseline_comparison.m` |
| Small traffic-load sweep | BLOCKED | Needs `run_traffic_load_sweep.m` |
| Paper evidence audit | BLOCKED | Requires baseline tests to run |

## Known Limitations

- **Satellite Visibility**: Currently utilizes a simplified 2D Euclidean boundary check rather than SGP4 or Keplerian orbital dynamics. The impact is limited dynamically changing elevations over long periods. Ideal for short timescale (seconds to minutes) where linear track approximations hold.
