function config = simulation_config()
% SIMULATION_CONFIG Defines the configuration for the simulation run, 
% separating structural parameters from experimental variables.
%
% OUTPUT:
%   config - Struct containing simulation run configuration.

    config.seed = 42; % Reproducible random seed
    config.simulation_time_sec = 60; % Total simulation duration (seconds)
    config.enable_uncertainty = true; % Toggle robust prediction
    config.algorithm_to_run = 'proposed'; % Options: 'strongest_link', 'threshold', 'load_aware', 'proposed'
    
    % Area configuration
    config.area_size_km = 10; % 10x10 km simulation area
    
    % Data logging
    config.save_raw_data = true;
    config.results_dir = '../results/raw/';
end
