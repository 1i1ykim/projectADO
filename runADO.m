function go()
    % --- Main Function ---
    % Orchestrates the data loading, simulation, and result display.

    full_data = pull_dataADO();
    fprintf('Total trials in dataset: %d\n', height(full_data));

    % --- Verifying the fit on the full dataset ---
    fprintf('\n--- Verifying the fit on the full dataset ---\n');
    figure('Name', 'Initial Fit on Full Dataset', 'Position', [100 100 800 500]);
    hold on;
    % Add jitter for visualization
    jitter = 0.02 * randn(height(full_data), 1);
    scatter(full_data.delay, full_data.choice + jitter, 'filled', 'MarkerFaceAlpha', 0.5);
    
    p_opt = sig_fitADO(full_data.delay, full_data.choice);
    true_k = p_opt(1);
    true_x0 = p_opt(2);
    fprintf('Initial ''True'' Parameters fit from data: k=%.3f, x0=%.3f s\n', true_k, true_x0);

    if true_k < 0.01
        warning('Fit failed. The ''k'' value is near zero. No sigmoid trend was found.');
    end
    
    delay_range_plot = linspace(min(full_data.delay), max(full_data.delay), 100);
    plot(delay_range_plot, sigmoid(delay_range_plot, true_k, true_x0), 'r-', 'LineWidth', 2);
    title('Initial Fit on Full Dataset');
    xlabel('Delay (s)');
    ylabel('Choice (1=Accept)');
    legend('Raw Data (with jitter)', 'Fitted Sigmoid', 'Location', 'best');
    grid on;
    hold off;

    % Ensure there's enough data to even start
    if length(unique(full_data.choice)) < 2
        error("The dataset does not contain both 'accept' and 'skip' choices. Cannot proceed.");
    end

    % True parameter for simulation using fit from the full dataset
    true_params = [true_k, true_x0];
    fprintf('True Sigmoid Parameters (from full data): k=%.3f, x0=%.3f s\n', true_params(1), true_params(2));

    % Simulation parameters
    candidate_delays = unique(full_data.delay)'; % Ensure it's a row vector for iteration
    n_sim_trials = 50; % Number of trials to simulate after the seed

    % Create initial seed data: first 5 accepts and first 5 skips
    n_seed_per_choice = 5;
    accept_seeds = full_data(full_data.choice == 1, :);
    skip_seeds = full_data(full_data.choice == 0, :);
    
    if height(accept_seeds) < n_seed_per_choice || height(skip_seeds) < n_seed_per_choice
        error('Could not find enough ''accept'' and ''skip'' trials to create a reliable seed.');
    end

    initial_data = [accept_seeds(1:n_seed_per_choice, :); skip_seeds(1:n_seed_per_choice, :)];
    initial_data = sortrows(initial_data); % Sort by original index if needed, or by delay

    fprintf('\nUsing %d accept and %d skip trials as the initial seed for the simulation.\n', n_seed_per_choice, n_seed_per_choice),;

    % ADO Simulation
    fprintf('Starting ADO simulation...\n');
    [~, history_ado] = simulateADO(initial_data, true_params, candidate_delays, n_sim_trials, 'ADO');

    % Random Simulation
    fprintf('Starting Random simulation...\n');
    [~, history_random] = simulateADO(initial_data, true_params, candidate_delays, n_sim_trials, 'Random');
    
    fprintf('\nSimulation Complete. Preparing Final Comparison Data.\n');
    
    % Final fits for plotting
    final_params_ado = history_ado(end, :);
    final_params_random = history_random(end, :);

    % MSE
    error_ado = mean((final_params_ado - true_params).^2);
    error_random = mean((final_params_random - true_params).^2);
    
    fprintf('Final ADO fit: k=%.3f, x0=%.3f s (Error: %.4f)\n', final_params_ado(1), final_params_ado(2), error_ado);
    fprintf('Final Random fit: k=%.3f, x0=%.3f s (Error: %.4f)\n', final_params_random(1), final_params_random(2), error_random);

    % --- Final Comparison Plot ---
    figure('Name', 'Simulation Results Comparison', 'Position', [150 150 800 500]);

    hold on;

    theme("light")

    plot(delay_range_plot, sigmoid(delay_range_plot, true_params(1), true_params(2)), 'k--', 'LineWidth', 2.5);
    plot(delay_range_plot, sigmoid(delay_range_plot, final_params_ado(1), final_params_ado(2)), 'b-', 'LineWidth', 2);
    plot(delay_range_plot, sigmoid(delay_range_plot, final_params_random(1), final_params_random(2)), 'g-', 'LineWidth', 2);
    title('Sigmoid Fits after 50 Trials');
    xlabel('Delay (s)');
    ylabel('Probability of Accept');
    legend( ...
        sprintf('True (k=%.2f, x0=%.2f)', true_params(1), true_params(2)), ...
        sprintf('ADO (k=%.2f, x0=%.2f)', final_params_ado(1), final_params_ado(2)), ...
        sprintf('Random (k=%.2f, x0=%.2f)', final_params_random(1), final_params_random(2)), ...
        'Location', 'best' ...
    );

    grid on;

    [~, history_random] = simulateADO(initial_data, true_params, candidate_delays, n_sim_trials, 'Random');
    
    fprintf('\nSimulation Complete. Preparing Final Comparison Data.\n');
    
    % --- Calculate MSE Convergence ---
    % calculate the MSE at *each* trial step to see how the error changes over time.
    mse_ado = mean((sigmoid(1:40, history_ado(:,1), history_ado(:,2)) - sigmoid(1:40, true_params(1), true_params(2))).^2, 2);
    mse_random = mean((sigmoid(1:40, history_random(:,1), history_random(:,2)) - sigmoid(1:40, true_params(1), true_params(2))).^2, 2);

    % --- Plot Convergence ---
    figure('Name', 'Convergence Plot (MSE vs. Trial)', 'Position', [200 200 800 500]);
    hold on;
    plot(mse_ado, 'b-', 'LineWidth', 2, 'DisplayName', 'ADO');
    plot(mse_random, 'g-', 'LineWidth', 2, 'DisplayName', 'Random');
    xline(height(initial_data), 'w-', 'DisplayName', 'initial data line');
    
    title('Parameter Fit Convergence');
    xlabel('Simulation Trial Number');
    ylabel('Mean Squared Error (MSE)');
    legend('Location', 'best');
    grid on;
    
    % Log scale for plot
    set(gca, 'YScale', 'log'); 
    
    hold off;
end

go();

% Convergence: how does error change over trial (as a function of cycle)?
% ADO might converge fast but not get to the right result
% * how does convergence change as a function of parameter (x, k), how is it different btw random & ado
% What are the parameter?
% visualization
% ** function diagram: what function calls what

% every trial record MSE and plot that, how quickly does it converge

% sigmoid fit of every trial in a movie (show which dots went into sigmoid)