function association = baseline_threshold(sinr_bs, sinr_sat, visibility, prev_association, hysteresis_db)
% BASELINE_THRESHOLD Threshold-based handover with hysteresis margin.
% Minimizes ping-pong by only switching if the new link is significantly better.
%
% INPUT:
%   sinr_bs, sinr_sat - SINR (linear)
%   visibility - Satellite visibility
%   prev_association - [num_ue x 1] previous slot's association
%   hysteresis_db - threshold margin in dB
%
% OUTPUT:
%   association - [num_ue x 1] new association

    num_ue = size(sinr_bs, 1);
    num_bs = size(sinr_bs, 2);
    
    association = zeros(num_ue, 1);
    hysteresis_linear = 10^(hysteresis_db / 10);
    
    for u = 1:num_ue
        s_bs = sinr_bs(u, :);
        s_sat = sinr_sat(u, :);
        s_sat(~visibility(u, :)) = -1;
        all_sinr = [s_bs, s_sat];
        
        current_node = prev_association(u);
        
        if current_node > 0 && all_sinr(current_node) > 0
            % The current node is still active/visible
            current_sinr = all_sinr(current_node);
            
            % Check if there is another node that beats current + hysteresis
            [max_sinr, best_node] = max(all_sinr);
            
            if max_sinr > (current_sinr * hysteresis_linear)
                association(u) = best_node;
            else
                association(u) = current_node;
            end
        else
            % Current node died or first time slot
            [~, best_node] = max(all_sinr);
            association(u) = best_node;
        end
    end
end
