% --- Save this as a new file: simulateADO.m ---

function [data, history] = simulateADO(initial_data, true_params, candidate_delays, n_sim_trials, strategy)
    
    % Initialize
    data = initial_data;
    history = nan(n_sim_trials, 2); % Pre-allocate matrix to store [k, x0]
    
    fit_func = @sig_fitADO;
    
    true_k = true_params(1);
    true_x0 = true_params(2);
    
    for i = 1:n_sim_trials
        % 1. FIT: Fit the model to all data collected so far
        try
            current_params = fit_func(data.delay, data.choice);
        catch
            % Fit might fail if data is all 0s or all 1s (e.g., k=0)
            current_params = [0, median(data.delay)]; 
        end
        
        % 2. STORE: Save the fitted parameters
        history(i, :) = current_params;
        
        % 3. SELECT: Choose the next delay based on the strategy
        if strcmp(strategy, 'ADO')
            [next_delay, ~] = find_best_delayADO(data, candidate_delays);
            
        elseif strcmp(strategy, 'Random')
            % Randomly sample from the candidate delays
            next_delay = randsample(candidate_delays, 1);
        end
        
        % 4. SIMULATE: Simulate the rat's choice using the TRUE parameters
        p_accept = sigmoid(next_delay, true_k, true_x0);
        next_choice = binornd(1, p_accept);
        
        % 5. ADD: Add the new trial to the dataset
        new_trial = table(next_delay, next_choice, 'VariableNames', {'delay', 'choice'});
        data = [data; new_trial]; % Append new data
    end
end