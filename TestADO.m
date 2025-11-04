function TestADO(k, x0)
    true_params = [k, x0]; 

    % 1. define simulation parameters
    n_seed_trials = 10;     % # initial random trials
    n_sim_trials = 40;      % # trials for the strategy to run
    candidate_delays = (1:30)'; % delays from 1 to 30 seconds

    % 2. seed data: create a small, random initial dataset
    initial_delays = randsample(candidate_delays, n_seed_trials, true); % 'true' allows replacement
    
    % Use the k and x0 that were passed into the function
    p_accept = sigmoid(initial_delays, k, x0);
    initial_choices = binornd(1, p_accept);
    initial_data = table(initial_delays, initial_choices, 'VariableNames', {'delay', 'choice'});

    % 3. run both simulations (assuming simulateADO now takes true_params)
    [~, history_ado] = simulateADO( ...
        initial_data, true_params, candidate_delays, n_sim_trials, 'ADO' ...
        );
    [~, history_random] = simulateADO( ...
        initial_data, true_params, candidate_delays, n_sim_trials, 'Random' ...
        );

    % 4. evaluate: get the final fitted parameters and calculate error
    final_params_ado = history_ado(end, :);
    final_params_random = history_random(end, :);
    
    % Calculate MSE
    error_ado = mean((final_params_ado - true_params).^2);
    error_random = mean((final_params_random - true_params).^2);
    
    % Print diagnostic info
    fprintf('\n--- Test Results ---\n');
    fprintf('  True Params:      k=%.3f, x0=%.3f\n', k, x0);
    fprintf('  Final ADO Fit:    k=%.3f, x0=%.3f (Error: %.4f)\n', final_params_ado(1), final_params_ado(2), error_ado);
    fprintf('  Final Random Fit: k=%.3f, x0=%.3f (Error: %.4f)\n', final_params_random(1), final_params_random(2), error_random);
end
