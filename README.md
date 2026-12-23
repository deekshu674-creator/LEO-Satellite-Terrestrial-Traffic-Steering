# LEO-Satellite-Terrestrial-Traffic-Steering

**Zero-Toolbox MATLAB R2022b+ Framework for Ka-Band LEO Satellite & Terrestrial Predictive Handover and Joint Resource Allocation**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![MATLAB R2022b+](https://img.shields.io/badge/MATLAB-R2022b%2B-0076A8.svg)](config/simulation_config.m)
[![ORCID](https://img.shields.io/badge/ORCID-0009--0009--6354--6872-A6CE39.svg)](https://orcid.org/0009-0009-6354-6872)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25559834.svg)](https://doi.org/10.5281/zenodo.25559834)

An interdisciplinary space-communications simulation framework evaluating reliability-aware predictive traffic steering and queue-weighted bandwidth allocation in integrated 600 km LEO satellite (20 GHz Ka-band) + terrestrial macro-cell (2 GHz) networks. Zero external MATLAB toolboxes required.

## Quick Start (MATLAB)

```matlab
addpath('config', 'src', 'experiments', 'validation');
test_link_budget
test_proposed_controller
run_smoke_test
run_baseline_comparison
```

## Architecture

- `config/` — `parameter_registry.m`, `simulation_config.m`
- `src/` — Terrestrial/LEO channel models, elevation visibility masking, SINR/Shannon rate, queue dynamics, `proposed_controller.m`, `resource_allocator.m`, and 3 baseline controllers
- `experiments/` — `run_smoke_test.m`, `run_baseline_comparison.m`, `run_ablation_study.m`, `run_traffic_load_sweep.m`
- `validation/` — `test_link_budget.m`, `test_proposed_controller.m`

## Limitations

- Uses a simplified 3D Cartesian constant-velocity linear ground-track approximation ($v_{\text{sat}} = 7.5\text{ km/s}$) rather than Keplerian/SGP4 orbital dynamics.

## How to Cite This Software

If you use this software in academic research, engineering analysis, publications or derivative computational studies, please acknowledge the original software and cite the appropriate version.

- **APA:** Deekshit, M. S. (2026). *LEO-Satellite-Terrestrial-Traffic-Steering* (Version 1.0.0) [Computer software]. GitHub. https://github.com/deekshu674-creator/LEO-Satellite-Terrestrial-Traffic-Steering (ORCID: https://orcid.org/0009-0009-6354-6872)
- **BibTeX:**
```bibtex
@software{Deekshit2026_HybridSTIN,
  author  = {Deekshit, M Sai},
  title   = {{LEO-Satellite-Terrestrial-Traffic-Steering}},
  year    = {2026},
  version = {1.0.0},
  url     = {https://github.com/deekshu674-creator/LEO-Satellite-Terrestrial-Traffic-Steering},
  orcid   = {https://orcid.org/0009-0009-6354-6872},
  license = {MIT}
}
```

## Research Applications and External Acknowledgements

No external research applications have been registered yet.
