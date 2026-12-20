function arrivals = traffic_generator(params)
% TRAFFIC_GENERATOR Generates traffic arrivals for the current time slot.
% Combines Constant Bit Rate (CBR) and bursty traffic components.
%
% INPUT:
%   params - Simulation parameters
%
% OUTPUT:
%   arrivals - [num_ue x 1] vector of traffic arrivals (bits)

    % Average arrivals per slot
    avg_arrivals_bits = (params.arrival_rate_mbps * 1e6) * params.dt;
    
    % Assume 50% CBR and 50% bursty (Poisson distributed packets)
    cbr_arrivals = ones(params.num_ue, 1) * (0.5 * avg_arrivals_bits);
    
    % Bursty arrivals: Number of packets follows Poisson distribution
    lambda_pkts = (0.5 * avg_arrivals_bits) / params.packet_size_bits;
    bursty_pkts = poissrnd(lambda_pkts, params.num_ue, 1);
    bursty_arrivals = bursty_pkts * params.packet_size_bits;
    
    arrivals = cbr_arrivals + bursty_arrivals;
end
