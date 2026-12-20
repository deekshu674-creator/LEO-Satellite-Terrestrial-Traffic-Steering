function association = baseline_strongest_link(sinr_bs, sinr_sat, visibility)
% BASELINE_STRONGEST_LINK Selects the access node with the highest SINR.
%
% INPUT:
%   sinr_bs - [num_ue x num_bs] terrestrial SINR (linear)
%   sinr_sat - [num_ue x num_sat] satellite SINR (linear)
%   visibility - [num_ue x num_sat] boolean visibility matrix
%
% OUTPUT:
%   association - [num_ue x 1] integer indicating associated node index.
%                 1 to num_bs are terrestrial, 
%                 num_bs+1 to num_bs+num_sat are satellites.

    num_ue = size(sinr_bs, 1);
    num_bs = size(sinr_bs, 2);
    num_sat = size(sinr_sat, 2);
    
    association = zeros(num_ue, 1);
    
    for u = 1:num_ue
        % Get all possible SINRs
        s_bs = sinr_bs(u, :);
        s_sat = sinr_sat(u, :);
        
        % Mask out non-visible satellites
        s_sat(~visibility(u, :)) = -1;
        
        % Concatenate (Terrestrial first, then Satellite)
        all_sinr = [s_bs, s_sat];
        
        % Find the max
        [~, best_node] = max(all_sinr);
        association(u) = best_node;
    end
end
