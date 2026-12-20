% RUN_SMOKE_TEST
% Short execution to verify that the simulation models compile and run without errors.
% Designed to complete within a few seconds on an ordinary laptop.

addpath('../config');
addpath('../src');

disp('--- Starting Hybrid STIN Smoke Test ---');

% Fixed seed for reproducibility
rng(42, 'twister');

params = parameter_registry();
config = simulation_config();

% Shorten simulation for smoke test
config.simulation_time_sec = 2.0; % 2 seconds only (20 steps)
params.num_ue = 10; % Reduce UEs for fast execution

algorithms = {'strongest_link', 'threshold', 'load_aware', 'proposed'};
smoke_test_results = struct();

for i = 1:length(algorithms)
    alg = algorithms{i};
    config.algorithm_to_run = alg;
    
    disp(['Testing algorithm: ', alg, ' ...']);
    try
        results = run_simulation_loop(params, config);
        disp(['  [OK] Completed. Mean Delay: ', num2str(results.mean_delay_ms), ' ms, Handovers: ', num2str(results.total_handovers)]);
        smoke_test_results.(alg) = results;
    catch ME
        disp(['  [FAILED] Error during execution: ', ME.message]);
        rethrow(ME);
    end
end

if ~exist('../results/raw', 'dir')
    mkdir('../results/raw');
end
save('../results/raw/smoke_test_results.mat', 'smoke_test_results', 'params', 'config');
disp('Saved results to results/raw/smoke_test_results.mat');

disp('--- Smoke Test Passed successfully! ---');
