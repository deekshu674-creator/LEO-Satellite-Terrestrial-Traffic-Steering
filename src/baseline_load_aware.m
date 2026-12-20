function association = baseline_load_aware(sinr_bs, sinr_sat, visibility, max_ue_per_bs, max_ue_per_sat)
% BASELINE_LOAD_AWARE Greedy network selection considering base station load.
% Iteratively assigns UEs to their strongest available node until capacity is reached.
%
% INPUT:
%   sinr_bs, sinr_sat - SINR matrices
%   visibility - Visibility mask
%   max_ue_per_bs, max_ue_per_sat - capacity limits (proxy for bandwidth)
%
% OUTPUT:
%   association - [num_ue x 1] integer array of node assignments

    num_ue = size(sinr_bs, 1);
    num_bs = size(sinr_bs, 2);
    num_sat = size(sinr_sat, 2);
    num_total_nodes = num_bs + num_sat;
    
    association = zeros(num_ue, 1);
    node_loads = zeros(num_total_nodes, 1);
    capacity = [ones(num_bs, 1) * max_ue_per_bs; ones(num_sat, 1) * max_ue_per_sat];
    
    % Sort UEs by maximum potential SINR (priority to best users)
    max_sinr_per_ue = zeros(num_ue, 1);
    for u = 1:num_ue
        s_sat = sinr_sat(u,:);
        s_sat(~visibility(u,:)) = -1;
        max_sinr_per_ue(u) = max([sinr_bs(u,:), s_sat]);
    end
    [~, ue_order] = sort(max_sinr_per_ue, 'descend');
    
    for i = 1:num_ue
        u = ue_order(i);
        s_sat = sinr_sat(u,:);
        s_sat(~visibility(u,:)) = -1;
        all_sinr = [sinr_bs(u,:), s_sat];
        
        % Sort nodes by SINR for this UE
        [~, node_order] = sort(all_sinr, 'descend');
        
        assigned = false;
        for j = 1:length(node_order)
            node = node_order(j);
            if all_sinr(node) > 0 && node_loads(node) < capacity(node)
                association(u) = node;
                node_loads(node) = node_loads(node) + 1;
                assigned = true;
                break;
            end
        end
        
        % If all preferred nodes are full, assign to strongest regardless (creates congestion)
        if ~assigned
            association(u) = node_order(1);
            node_loads(node_order(1)) = node_loads(node_order(1)) + 1;
        end
    end
end
