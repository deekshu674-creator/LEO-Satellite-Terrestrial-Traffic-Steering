function delay = calculate_delay(queue, service_rate, is_satellite_link, is_handover)
% CALCULATE_DELAY Estimates the end-to-end delay for the current slot.
%
% INPUT:
%   queue - [num_ue x 1] queue size (bits)
%   service_rate - [num_ue x 1] provided service rate (bps)
%   is_satellite_link - [num_ue x 1] logical, 1 if using SAT, 0 if terrestrial
%   is_handover - [num_ue x 1] logical, 1 if handed over in this slot
%
% OUTPUT:
%   delay - [num_ue x 1] estimated delay in seconds

    num_ue = length(queue);
    delay = zeros(num_ue, 1);
    
    % Constants for propagation delay
    prop_delay_terr = 1e-3; % 1 ms
    prop_delay_sat = 25e-3; % ~25 ms for LEO (round trip / one way depending on arch, assuming 25ms one way)
    
    % Handover interruption time
    ho_interruption = 50e-3; % 50 ms penalty for switching
    
    for u = 1:num_ue
        if service_rate(u) > 0
            % Queueing + Transmission delay approximation (M/M/1 proxy or fluid model)
            % Fluid model delay = Queue size / Service Rate
            qt_delay = queue(u) / service_rate(u);
            
            % Propagation delay
            if is_satellite_link(u)
                p_delay = prop_delay_sat;
            else
                p_delay = prop_delay_terr;
            end
            
            % Total delay
            delay(u) = qt_delay + p_delay + (is_handover(u) * ho_interruption);
        else
            % If no service, delay approaches infinity or max threshold
            delay(u) = inf;
        end
    end
end
