function network = generate_network(params)
% GENERATE_NETWORK Initializes the geographic positions of all nodes.
% 
% INPUT:
%   params - Simulation parameters
%
% OUTPUT:
%   network - Struct containing node coordinates (X, Y, Z in meters)

    % Area size
    area_length = params.area_size_km * 1000;
    
    % Generate UEs (Uniform random distribution)
    network.ue_positions = rand(params.num_ue, 2) * area_length;
    network.ue_z = ones(params.num_ue, 1) * params.ue_height_m;
    
    % Generate BSs (Grid distribution)
    grid_dim = ceil(sqrt(params.num_bs));
    spacing = area_length / grid_dim;
    [X, Y] = meshgrid(spacing/2 : spacing : area_length, spacing/2 : spacing : area_length);
    network.bs_positions = [X(:), Y(:)];
    
    % Truncate to exact number of BSs
    network.bs_positions = network.bs_positions(1:params.num_bs, :);
    network.bs_z = ones(params.num_bs, 1) * params.bs_height_m;
    
    % LEO Satellites (Initialize at simulated orbital positions)
    % A simplistic linear track overhead
    network.sat_positions = zeros(params.num_sat, 2);
    for s = 1:params.num_sat
        network.sat_positions(s, :) = [area_length/2, -area_length + (s-1)*2*area_length]; 
    end
    network.sat_z = ones(params.num_sat, 1) * (params.sat_altitude_km * 1000);
end
