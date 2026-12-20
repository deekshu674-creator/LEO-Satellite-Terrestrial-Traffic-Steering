function loss_db = satellite_channel(network, params, time_sec)
% SATELLITE_CHANNEL Calculates the path loss and fading for UE-Sat links.
%
% INPUT:
%   network - Struct containing network positions
%   params - Simulation parameters
%   time_sec - Current simulation time in seconds
%
% OUTPUT:
%   loss_db - [num_ue x num_sat] matrix of channel gains/losses in dB

    num_ue = size(network.ue_positions, 1);
    num_sat = size(network.sat_positions, 1);
    loss_db = -inf(num_ue, num_sat);
    
    fc_ghz = 20.0; % Assume Ka-band (20 GHz) for satellite downlink
    
    for s = 1:num_sat
        current_sat_y = network.sat_positions(s, 2) + (params.sat_speed_kmps * 1000 * time_sec);
        sat_pos_3d = [network.sat_positions(s, 1), current_sat_y, network.sat_z(s)];
        
        for u = 1:num_ue
            ue_pos_3d = [network.ue_positions(u, 1), network.ue_positions(u, 2), network.ue_z(u)];
            
            d3d = norm(ue_pos_3d - sat_pos_3d);
            d_km = d3d / 1000;
            
            % Free Space Path Loss (FSPL)
            pl_fspl = 20*log10(max(d_km, 1)) + 20*log10(fc_ghz) + 92.45;
            
            % Atmospheric loss approximation (e.g., 0.5 dB)
            atm_loss = 0.5;
            
            % Add Shadowing (e.g., Lognormal)
            shadowing_db = randn() * 3.0; % 3 dB standard deviation
            
            loss_db(u, s) = params.sat_antenna_gain_dbi + params.ue_antenna_gain_dbi - pl_fspl - atm_loss + shadowing_db;
        end
    end
end
