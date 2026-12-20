function results = run_simulation_loop(params, config)
% RUN_SIMULATION_LOOP Core execution loop for the discrete-time simulation.
%
% INPUT:
%   params - parameter registry
%   config - experiment configuration
%
% OUTPUT:
%   results - struct containing logged metrics over time

    % Set random seed for reproducibility
    rng(config.seed);
    
    num_steps = floor(config.simulation_time_sec / params.dt);
    
    % Initialize network
    network = generate_network(params);
    
    % Initialize State Variables
    queue_states = zeros(params.num_ue, 1);
    prev_association = zeros(params.num_ue, 1);
    
    % Logging structures
    results.latency = zeros(params.num_ue, num_steps);
    results.queue_lengths = zeros(params.num_ue, num_steps);
    results.throughput = zeros(params.num_ue, num_steps);
    results.handovers = zeros(params.num_ue, num_steps);
    results.deadlines_missed = zeros(params.num_ue, num_steps);
    
    for t = 1:num_steps
        time_sec = t * params.dt;
        
        % 1. Update Network State
        network = update_network_state(network, params, time_sec);
        
        % 2. Calculate Channels & Visibility
        visibility = satellite_visibility(network, params, time_sec);
        loss_bs_db = terrestrial_channel(network, params);
        loss_sat_db = satellite_channel(network, params, time_sec);
        [sinr_bs, sinr_sat] = calculate_sinr(loss_bs_db, loss_sat_db, params);
        
        % 3. Network Selection
        switch config.algorithm_to_run
            case 'strongest_link'
                association = baseline_strongest_link(sinr_bs, sinr_sat, visibility);
                allocated_bw = resource_allocator(association, sinr_bs, sinr_sat, queue_states, params);
                
            case 'threshold'
                association = baseline_threshold(sinr_bs, sinr_sat, visibility, prev_association, 3.0); % 3dB hysteresis
                allocated_bw = resource_allocator(association, sinr_bs, sinr_sat, queue_states, params);
                
            case 'load_aware'
                association = baseline_load_aware(sinr_bs, sinr_sat, visibility, 20, 100);
                allocated_bw = resource_allocator(association, sinr_bs, sinr_sat, queue_states, params);
                
            case 'proposed'
                [association, allocated_bw] = proposed_controller(sinr_bs, sinr_sat, visibility, prev_association, queue_states, params);
                
            otherwise
                error('Unknown algorithm specified in config.');
        end
        
        % Format bandwidth arrays for rate calculation
        bw_bs = zeros(params.num_ue, params.num_bs);
        bw_sat = zeros(params.num_ue, params.num_sat);
        is_sat_link = zeros(params.num_ue, 1);
        
        for u = 1:params.num_ue
            n = association(u);
            if n > 0
                if n <= params.num_bs
                    bw_bs(u, n) = allocated_bw(u);
                else
                    bw_sat(u, n - params.num_bs) = allocated_bw(u);
                    is_sat_link(u) = 1;
                end
            end
        end
        
        % 4. Calculate Rate
        [rate_bs, rate_sat] = calculate_rate(sinr_bs, sinr_sat, bw_bs, bw_sat);
        total_rate = sum(rate_bs, 2) + sum(rate_sat, 2);
        
        % 5. Traffic Generation & Queue Evolution
        arrivals = traffic_generator(params);
        queue_states = queue_update(queue_states, arrivals, total_rate, params.dt);
        
        % 6. Delay and Performance Calculation
        is_ho = (association ~= prev_association) & (prev_association > 0);
        delay = calculate_delay(queue_states, total_rate, is_sat_link, is_ho);
        
        % Log metrics
        results.latency(:, t) = delay;
        results.queue_lengths(:, t) = queue_states;
        results.throughput(:, t) = min(total_rate, queue_states/params.dt + arrivals/params.dt); % Actual throughput
        results.handovers(:, t) = is_ho;
        results.deadlines_missed(:, t) = (delay > params.deadline_sec);
        
        % Update state for next step
        prev_association = association;
    end
    
    % Post-processing summary
    results.mean_throughput_mbps = mean(results.throughput, 'all') / 1e6;
    % Filter out Inf delays for mean calculation (representing outage)
    valid_delays = results.latency(results.latency < inf);
    if isempty(valid_delays)
        results.mean_delay_ms = inf;
        results.tail_delay_95_ms = inf;
    else
        results.mean_delay_ms = mean(valid_delays) * 1000;
        results.tail_delay_95_ms = prctile(valid_delays, 95) * 1000;
    end
    results.total_handovers = sum(results.handovers, 'all');
    results.outage_prob = sum(results.latency == inf, 'all') / numel(results.latency);
    results.deadline_violation_prob = sum(results.deadlines_missed, 'all') / numel(results.deadlines_missed);
end
