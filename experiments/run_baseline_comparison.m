% RUN_BASELINE_COMPARISON
% Executes the core simulation across all algorithms and plots key metrics.

addpath('../config');
addpath('../src');
mkdir('../results/figures');
mkdir('../results/processed');

params = parameter_registry();
config = simulation_config();

algorithms = {'strongest_link', 'threshold', 'load_aware', 'proposed'};
alg_names = {'Strongest Link', 'Threshold', 'Load Aware', 'Proposed MPC'};

metrics_delay = zeros(1, length(algorithms));
metrics_95_delay = zeros(1, length(algorithms));
metrics_ho = zeros(1, length(algorithms));

for i = 1:length(algorithms)
    config.algorithm_to_run = algorithms{i};
    res = run_simulation_loop(params, config);
    
    metrics_delay(i) = res.mean_delay_ms;
    metrics_95_delay(i) = res.tail_delay_95_ms;
    metrics_ho(i) = res.total_handovers;
end

% Save data
save('../results/processed/baseline_comparison.mat', 'algorithms', 'metrics_delay', 'metrics_95_delay', 'metrics_ho');

% Plot 1: Delay
f1 = figure;
bar([metrics_delay', metrics_95_delay']);
set(gca, 'xticklabel', alg_names);
legend('Mean Delay (ms)', '95th Pctl Delay (ms)');
ylabel('Latency (ms)');
title('Latency Comparison Across Algorithms');
grid on;
saveas(f1, '../results/figures/baseline_latency.png');

% Plot 2: Handovers
f2 = figure;
bar(metrics_ho);
set(gca, 'xticklabel', alg_names);
ylabel('Total Handovers');
title('Handover Frequency');
grid on;
saveas(f2, '../results/figures/baseline_handovers.png');

disp('Baseline comparison completed and saved.');
