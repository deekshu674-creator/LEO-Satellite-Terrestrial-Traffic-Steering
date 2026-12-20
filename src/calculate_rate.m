function [rate_bs, rate_sat] = calculate_rate(sinr_bs, sinr_sat, allocated_bw_bs, allocated_bw_sat)
% CALCULATE_RATE Computes the achievable data rate using the Shannon capacity formula.
%
% INPUT:
%   sinr_bs - [num_ue x num_bs] SINR (linear) for terrestrial links
%   sinr_sat - [num_ue x num_sat] SINR (linear) for satellite links
%   allocated_bw_bs - [num_ue x num_bs] bandwidth allocated by BS (Hz)
%   allocated_bw_sat - [num_ue x num_sat] bandwidth allocated by Sat (Hz)
%
% OUTPUT:
%   rate_bs - [num_ue x num_bs] achievable rate (bps)
%   rate_sat - [num_ue x num_sat] achievable rate (bps)

    % Idealized Spectral Efficiency Model
    % R = B * log2(1 + SINR)
    
    rate_bs = allocated_bw_bs .* log2(1 + sinr_bs);
    rate_sat = allocated_bw_sat .* log2(1 + sinr_sat);
    
end
