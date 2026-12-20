function network = update_network_state(network, params, time_sec)
% UPDATE_NETWORK_STATE Advances the mobility models for satellites and UEs.
%
% INPUT:
%   network - current network struct
%   params - simulation parameters
%   time_sec - next time step
%
% OUTPUT:
%   network - updated network struct

    % For this simulation, we primarily model the high-speed LEO mobility.
    % Terrestrial BS are stationary. UEs are modeled as pedestrian/slow moving
    % which is negligible compared to LEO speed. 
    
    % We do not strictly need to update the base matrix if satellite 
    % visibility functions compute positions on-the-fly using time_sec, 
    % but for completeness we can store the instantaneous positions here if needed.
    
    % As implemented in satellite_channel and satellite_visibility, 
    % the dynamic position is calculated inline using time_sec. 
    % We will keep this function as a placeholder for advanced UE mobility.
    
    network.current_time = time_sec;
    
end
