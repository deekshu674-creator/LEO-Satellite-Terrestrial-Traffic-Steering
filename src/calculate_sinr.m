function [sinr_bs, sinr_sat] = calculate_sinr(loss_bs_db, loss_sat_db, params)
% CALCULATE_SINR Computes the Signal-to-Interference-plus-Noise Ratio.
%
% INPUT:
%   loss_bs_db - [num_ue x num_bs] terrestrial channel gains (dB)
%   loss_sat_db - [num_ue x num_sat] satellite channel gains (dB)
%   params - Simulation parameters
%
% OUTPUT:
%   sinr_bs - [num_ue x num_bs] SINR (linear scale) for BS links
%   sinr_sat - [num_ue x num_sat] SINR (linear scale) for Sat links

    num_ue = size(loss_bs_db, 1);
    num_bs = size(loss_bs_db, 2);
    num_sat = size(loss_sat_db, 2);
    
    % Thermal noise calculation
    % Noise Power (dBm) = -174 + 10*log10(B) + NoiseFigure
    noise_power_bs_dbm = params.thermal_noise_density_dbm_hz + 10*log10(params.bs_bandwidth_mhz * 1e6) + params.bs_noise_figure_db;
    noise_power_sat_dbm = params.thermal_noise_density_dbm_hz + 10*log10(params.sat_bandwidth_mhz * 1e6) + params.bs_noise_figure_db; % Assuming same NF
    
    noise_bs_linear = 10^((noise_power_bs_dbm - 30) / 10);
    noise_sat_linear = 10^((noise_power_sat_dbm - 30) / 10);
    
    sinr_bs = zeros(num_ue, num_bs);
    sinr_sat = zeros(num_ue, num_sat);
    
    % Convert gains and Tx power to linear
    rx_power_bs = 10.^((params.bs_tx_power_dbm - 30 + loss_bs_db) / 10);
    rx_power_sat = 10.^((params.sat_tx_power_dbm - 30 + loss_sat_db) / 10);
    
    % Terrestrial SINR (Assuming inter-cell interference from all other BSs)
    for u = 1:num_ue
        for b = 1:num_bs
            signal = rx_power_bs(u, b);
            interference = sum(rx_power_bs(u, :)) - signal;
            sinr_bs(u, b) = signal / (interference + noise_bs_linear);
        end
        
        for s = 1:num_sat
            signal = rx_power_sat(u, s);
            % Assuming satellites operate on orthogonal frequencies to each other and to terrestrial
            interference = 0; 
            sinr_sat(u, s) = signal / (interference + noise_sat_linear);
        end
    end
end
