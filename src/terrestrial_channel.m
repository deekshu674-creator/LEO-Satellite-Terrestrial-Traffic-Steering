function loss_db = terrestrial_channel(network, params)
% TERRESTRIAL_CHANNEL Calculates the path loss and fading for UE-BS links.
%
% INPUT:
%   network - Struct containing network positions
%   params - Simulation parameters
%
% OUTPUT:
%   loss_db - [num_ue x num_bs] matrix of channel gains/losses in dB

    num_ue = size(network.ue_positions, 1);
    num_bs = size(network.bs_positions, 1);
    loss_db = zeros(num_ue, num_bs);
    
    fc_ghz = 2.0; % Assume 2 GHz terrestrial carrier frequency
    
    for u = 1:num_ue
        ue_pos_3d = [network.ue_positions(u, 1), network.ue_positions(u, 2), network.ue_z(u)];
        for b = 1:num_bs
            bs_pos_3d = [network.bs_positions(b, 1), network.bs_positions(b, 2), network.bs_z(b)];
            
            % Distance in 3D
            d3d = norm(ue_pos_3d - bs_pos_3d);
            
            % Simple UMa Path loss model (Free space approximation for illustration)
            % PL = 20*log10(d) + 20*log10(fc) + 32.4
            pl_fspl = 20*log10(max(d3d, 10)) + 20*log10(fc_ghz) + 32.4; 
            
            % Add Rayleigh fading (Exponentially distributed power)
            fading_db = 10*log10(-log(rand() + 1e-6)); 
            
            % Total channel gain (including antennas, minus path loss)
            loss_db(u, b) = params.bs_antenna_gain_dbi + params.ue_antenna_gain_dbi - pl_fspl + fading_db;
        end
    end
end
