function [association, allocated_bw] = proposed_controller(sinr_bs, sinr_sat, visibility, prev_association, queue_states, params)
% PROPOSED_CONTROLLER MPC-based uncertainty-aware network selection and allocation.
% Uses a heuristic decoupling to handle the MINLP optimization.
%
% INPUT:
%   sinr_bs, sinr_sat - matrices of SINRs
%   visibility - Satellite visibility mask
%   prev_association - previous slot's association
%   queue_states - current UE queues
%   params - simulation configuration
%
% OUTPUT:
%   association - selected access node per UE
%   allocated_bw - allocated bandwidth per UE (Hz)

    num_ue = size(sinr_bs, 1);
    num_bs = size(sinr_bs, 2);
    num_sat = size(sinr_sat, 2);
    num_total_nodes = num_bs + num_sat;
    
    % Step 1: Uncertainty Application (Robustness margin)
    % We apply a worst-case penalty to the predicted SINRs
    if params.enable_uncertainty
        robust_penalty = 10^(-params.uncertainty_margin_db/10);
        robust_sinr_bs = sinr_bs .* robust_penalty;
        robust_sinr_sat = sinr_sat .* robust_penalty;
    else
        robust_sinr_bs = sinr_bs;
        robust_sinr_sat = sinr_sat;
    end
    
    % Mask non-visible satellites
    robust_sinr_sat(~visibility) = 0;
    
    % Step 2: Predictive Look-ahead Heuristic for Association
    % We rank links by a utility function combining SINR, Queue Size, and Switching Cost
    association = zeros(num_ue, 1);
    utility_matrix = zeros(num_ue, num_total_nodes);
    
    for u = 1:num_ue
        for n = 1:num_total_nodes
            if n <= num_bs
                curr_sinr = robust_sinr_bs(u, n);
            else
                curr_sinr = robust_sinr_sat(u, n - num_bs);
            end
            
            if curr_sinr > 0
                % Approximate future rate assuming equal bandwidth sharing initially
                approx_bw = params.bs_bandwidth_mhz * 1e6 / (num_ue / num_bs); % Rough estimate
                if n > num_bs
                    approx_bw = params.sat_bandwidth_mhz * 1e6 / (num_ue / num_sat);
                end
                
                % Expected rate
                expected_rate = approx_bw * log2(1 + curr_sinr);
                
                % Predictive Queue evolution (1 step surrogate)
                expected_queue = max(queue_states(u) - expected_rate * params.dt, 0);
                
                % Switching penalty
                switching_penalty = 0;
                if prev_association(u) > 0 && prev_association(u) ~= n
                    switching_penalty = params.weight_switching;
                end
                
                % Utility formulation (minimize cost)
                % Cost = wQ * Q_future + wS * Switching_Cost - R_expected (normalized)
                cost = params.weight_queue * expected_queue + switching_penalty - (expected_rate * 1e-4);
                
                % Store negative cost as utility
                utility_matrix(u, n) = -cost;
            else
                utility_matrix(u, n) = -inf;
            end
        end
    end
    
    % Greedy max-utility assignment
    for u = 1:num_ue
        [~, best_node] = max(utility_matrix(u, :));
        association(u) = best_node;
    end
    
    % Step 3: Resource Allocation
    % Allocate bandwidth based on the chosen associations using max-min fairness or proportional fairness.
    % We will call the external resource_allocator function for this.
    allocated_bw = resource_allocator(association, robust_sinr_bs, robust_sinr_sat, queue_states, params);
end
