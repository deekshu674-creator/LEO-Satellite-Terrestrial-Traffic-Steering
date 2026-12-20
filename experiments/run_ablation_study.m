% RUN_ABLATION_STUDY
% Tests the proposed algorithm with individual components removed.

addpath('../config');
addpath('../src');

params = parameter_registry();
config = simulation_config();
config.algorithm_to_run = 'proposed';

% 1. Full Proposed (Robust MPC)
res_full = run_simulation_loop(params, config);

% 2. No Uncertainty Modelling
config.enable_uncertainty = false;
res_no_uncert = run_simulation_loop(params, config);

% 3. No Switching Cost Penalty
config.enable_uncertainty = true;
params.weight_switching = 0;
res_no_switch = run_simulation_loop(params, config);

% Compile results
scenarios = {'Full Proposed', 'No Uncertainty', 'No Switching Cost'};
delay_metrics = [res_full.mean_delay_ms, res_no_uncert.mean_delay_ms, res_no_switch.mean_delay_ms];
ho_metrics = [res_full.total_handovers, res_no_uncert.total_handovers, res_no_switch.total_handovers];

save('../results/processed/ablation_study.mat', 'scenarios', 'delay_metrics', 'ho_metrics');

f1 = figure;
subplot(1,2,1);
bar(delay_metrics);
set(gca, 'xticklabel', scenarios);
ylabel('Mean Delay (ms)');
title('Ablation: Latency');

subplot(1,2,2);
bar(ho_metrics);
set(gca, 'xticklabel', scenarios);
ylabel('Total Handovers');
title('Ablation: Handovers');

saveas(f1, '../results/figures/ablation_results.png');
