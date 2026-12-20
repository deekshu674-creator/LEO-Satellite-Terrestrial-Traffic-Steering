function next_queue = queue_update(current_queue, arrivals, service_rate, dt)
% QUEUE_UPDATE Evolves the queue state based on Lindley's equation.
%
% INPUT:
%   current_queue - [num_ue x 1] current queue size (bits)
%   arrivals - [num_ue x 1] bits arrived in the current slot
%   service_rate - [num_ue x 1] total service rate provided (bps)
%   dt - time step duration (seconds)
%
% OUTPUT:
%   next_queue - [num_ue x 1] queue size for the next slot (bits)

    % Served bits cannot exceed the available service capacity
    served_bits = service_rate * dt;
    
    % Lindley's equation ensuring non-negative queue length
    % Q(t+1) = max(Q(t) - served, 0) + arrivals
    next_queue = max(current_queue - served_bits, 0) + arrivals;
    
end
