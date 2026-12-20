function allocated_bw = resource_allocator(association, sinr_bs, sinr_sat, queue_states, params)
% RESOURCE_ALLOCATOR Distributes the bandwidth of each node among its associated UEs.
% Uses a queue-aware proportional allocation strategy.
%
% INPUT:
%   association - [num_ue x 1] current association vector
%   sinr_bs, sinr_sat - channel conditions
%   queue_states - [num_ue x 1] current backlog
%   params - Simulation parameters
%
% OUTPUT:
%   allocated_bw - [num_ue x 1] bandwidth allocated to each UE (Hz)

    num_ue = length(association);
    num_bs = size(sinr_bs, 2);
    num_sat = size(sinr_sat, 2);
    num_total_nodes = num_bs + num_sat;
    
    allocated_bw = zeros(num_ue, 1);
    
    % Capacity of nodes
    node_capacity_hz = zeros(num_total_nodes, 1);
    node_capacity_hz(1:num_bs) = params.bs_bandwidth_mhz * 1e6;
    node_capacity_hz(num_bs+1:end) = params.sat_bandwidth_mhz * 1e6;
    
    % Group UEs by associated node
    for n = 1:num_total_nodes
        ue_list = find(association == n);
        
        if isempty(ue_list)
            continue;
        end
        
        num_associated = length(ue_list);
        
        % Proportional allocation based on Queue size (Queue-aware scheduling)
        % Avoid division by zero by adding a small constant
        q_subset = queue_states(ue_list) + 1e-3; 
        
        % Normalize weights
        weights = q_subset / sum(q_subset);
        
        % Calculate bandwidth allocation
        bw_allocs = weights .* node_capacity_hz(n);
        
        allocated_bw(ue_list) = bw_allocs;
    end
end
