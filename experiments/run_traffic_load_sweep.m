% RUN_TRAFFIC_LOAD_SWEEP
% Sweeps traffic arrival rates and evaluates the performance of the Proposed MPC vs Baseline.

addpath('../config');
addpath('../src');

params = parameter_registry();
config = simulation_config();

loads_mbps = [1.0, 2.0, 3.0, 5.0, 10.0];
algorithms = {'threshold', 'proposed'};
alg_names = {'Threshold (Baseline)', 'Proposed MPC'};

results_95_delay = zeros(length(loads_mbps), length(algorithms));
results_deadline = zeros(length(loads_mbps), length(algorithms));

for i = 1:length(loads_mbps)
    params.arrival_rate_mbps = loads_mbps(i);
    for j = 1:length(algorithms)
        config.algorithm_to_run = algorithms{j};
        res = run_simulation_loop(params, config);
        
        results_95_delay(i, j) = res.tail_delay_95_ms;
        results_deadline(i, j) = res.deadline_violation_prob;
    end
end

% Save data
save('../results/processed/traffic_load_sweep.mat', 'loads_mbps', 'algorithms', 'results_95_delay', 'results_deadline');

% Plot
f1 = figure;
plot(loads_mbps, results_95_delay(:,1), '-o', 'LineWidth', 2); hold on;
plot(loads_mbps, results_95_delay(:,2), '-x', 'LineWidth', 2);
legend(alg_names);
xlabel('Offered Traffic Load (Mbps per UE)');
ylabel('95th Percentile Latency (ms)');
title('Tail Latency vs Traffic Load');
grid on;
saveas(f1, '../results/figures/traffic_sweep_latency.png');
