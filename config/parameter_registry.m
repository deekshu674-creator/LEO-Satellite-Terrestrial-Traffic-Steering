function params = parameter_registry()
% PARAMETER_REGISTRY Defines all physical and systemic parameters for the ISTN simulation.
% This ensures no hidden/magic numbers exist in the main code.
%
% OUTPUT:
%   params - Struct containing all simulation parameters.

    % ==========================================
    % 1. System Level Parameters
    % ==========================================
    params.dt = 0.1; % Simulation time step (seconds)
    params.num_ue = 50; % Number of User Equipments (UEs)
    params.num_bs = 4; % Number of Terrestrial Base Stations
    params.num_sat = 2; % Number of LEO Satellites visible during simulation
    params.area_size_km = 10; % Simulation area dimension (10x10 km)
    
    % ==========================================
    % 2. Terrestrial Network Parameters (3GPP UMa inspired)
    % ==========================================
    params.bs_tx_power_dbm = 46; % BS transmit power in dBm
    params.bs_bandwidth_mhz = 20; % Total BS bandwidth in MHz
    params.bs_antenna_gain_dbi = 15; % BS antenna gain
    params.bs_height_m = 25; % BS height
    params.bs_noise_figure_db = 7; % UE receiver noise figure
    
    % ==========================================
    % 3. Satellite Network Parameters (LEO)
    % ==========================================
    params.sat_altitude_km = 600; % LEO orbit altitude
    params.sat_tx_power_dbm = 43; % Satellite transmit power in dBm (per beam)
    params.sat_bandwidth_mhz = 50; % Total satellite bandwidth in MHz
    params.sat_antenna_gain_dbi = 30; % Satellite antenna gain
    params.sat_min_elevation_deg = 10; % Minimum elevation angle for visibility
    params.sat_speed_kmps = 7.5; % Approximate LEO ground track speed
    
    % ==========================================
    % 4. User Equipment (UE) Parameters
    % ==========================================
    params.ue_height_m = 1.5; 
    params.ue_antenna_gain_dbi = 0; % Omnidirectional UE antenna
    params.thermal_noise_density_dbm_hz = -174; % Thermal noise
    
    % ==========================================
    % 5. Traffic & Queueing Parameters
    % ==========================================
    params.packet_size_bits = 8000; % Average packet size (1 KB)
    params.arrival_rate_mbps = 2.0; % Average traffic arrival rate per UE (Mbps)
    params.deadline_sec = 0.15; % Maximum allowed delay (150 ms)
    
    % ==========================================
    % 6. Controller & MPC Parameters
    % ==========================================
    params.prediction_horizon = 5; % Look-ahead steps (H)
    params.weight_queue = 1.0; % Objective weight for queue length/latency
    params.weight_switching = 50.0; % Objective weight to penalize handovers
    params.enable_uncertainty = true; % Whether to apply robust margin for channel uncertainty
    params.uncertainty_margin_db = 3.0; % Robust margin for channel uncertainty
    
end
