% TEST_PROPOSED_CONTROLLER
% Unit tests for the predictive traffic steering controller.

addpath('../config');
addpath('../src');

disp('--- Running Controller Unit Tests ---');
params = parameter_registry();
params.num_ue = 2;
params.num_bs = 2;
params.num_sat = 1;
params.enable_uncertainty = true;

% Mock inputs
sinr_bs = [10, 0.1; 0.1, 10]; % UE1 near BS1, UE2 near BS2
sinr_sat = [5; 5]; % Both see sat
visibility = [true];
prev_assoc = [1; 2];
queue_states = [1000; 1000];

%% Test 1: Basic execution (Uncertainty Enabled)
disp('Test 1: Basic execution with uncertainty');
params.enable_uncertainty = true;
try
    [assoc1, bw1] = proposed_controller(sinr_bs, sinr_sat, visibility, prev_assoc, queue_states, params);
    disp('  [PASS] Controller executed.');
catch ME
    disp(['  [FAIL] Error: ', ME.message]);
end

%% Test 2: Uncertainty Disabled
disp('Test 2: Uncertainty Disabled');
params.enable_uncertainty = false;
try
    [assoc2, bw2] = proposed_controller(sinr_bs, sinr_sat, visibility, prev_assoc, queue_states, params);
    disp('  [PASS] Controller executed.');
catch ME
    disp(['  [FAIL] Error: ', ME.message]);
end

%% Test 3: Satellite Only Visibility
disp('Test 3: Satellite only');
sinr_bs_zero = zeros(2,2);
try
    [assoc3, bw3] = proposed_controller(sinr_bs_zero, sinr_sat, visibility, prev_assoc, queue_states, params);
    if all(assoc3 == 3)
        disp('  [PASS] Assigned to satellite.');
    else
        disp('  [FAIL] Did not assign to satellite when BS unavailable.');
    end
catch ME
    disp(['  [FAIL] Error: ', ME.message]);
end

%% Test 4: Terrestrial Only Visibility
disp('Test 4: Terrestrial only');
visibility_off = [false];
try
    [assoc4, bw4] = proposed_controller(sinr_bs, sinr_sat, visibility_off, prev_assoc, queue_states, params);
    if all(assoc4 <= 2)
        disp('  [PASS] Assigned to terrestrial.');
    else
        disp('  [FAIL] Assigned to non-visible satellite.');
    end
catch ME
    disp(['  [FAIL] Error: ', ME.message]);
end

%% Test 5: High Congestion / Queue Wait
disp('Test 5: High Congestion');
queue_high = [1e8; 1e8]; % Massive queues
params.weight_queue = 1000;
try
    [assoc5, bw5] = proposed_controller(sinr_bs, sinr_sat, visibility, prev_assoc, queue_high, params);
    disp('  [PASS] Handled massive queues.');
catch ME
    disp(['  [FAIL] Error: ', ME.message]);
end

disp('--- Controller Tests Complete ---');
