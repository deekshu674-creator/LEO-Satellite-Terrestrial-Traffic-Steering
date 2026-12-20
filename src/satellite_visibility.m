function visibility = satellite_visibility(network, params, time_sec)
% SATELLITE_VISIBILITY Calculates which UEs can see which satellites based on elevation angle.
%
% INPUT:
%   network - Network state and positions
%   params - Simulation parameters
%   time_sec - Current simulation time in seconds
%
% OUTPUT:
%   visibility - [num_ue x num_sat] logical matrix (1 = visible, 0 = blocked)

    num_ue = size(network.ue_positions, 1);
    num_sat = size(network.sat_positions, 1);
    visibility = false(num_ue, num_sat);
    
    for s = 1:num_sat
        % Calculate current satellite position
        current_sat_y = network.sat_positions(s, 2) + (params.sat_speed_kmps * 1000 * time_sec);
        sat_pos_3d = [network.sat_positions(s, 1), current_sat_y, network.sat_z(s)];
        
        for u = 1:num_ue
            ue_pos_3d = [network.ue_positions(u, 1), network.ue_positions(u, 2), network.ue_z(u)];
            
            % Distance calculation
            dist_horizontal = norm(sat_pos_3d(1:2) - ue_pos_3d(1:2));
            dist_vertical = sat_pos_3d(3) - ue_pos_3d(3);
            
            % Elevation angle (in degrees)
            elevation = atan2d(dist_vertical, dist_horizontal);
            
            if elevation >= params.sat_min_elevation_deg
                visibility(u, s) = true;
            end
        end
    end
end
