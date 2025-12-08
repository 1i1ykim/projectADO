function animateADO(all_data, history, n_seed_trials, true_params, delay_range, strategy)

    % Creates a live animation of the simulation, locking it to its own figure window.
    
    % --- Create a NEW figure and get its handle ---
    h_fig = figure('Name', sprintf('Live Simulation: %s', strategy), 'Position', [250 250 800 500]);
    
    n_sim_trials = size(history, 1);
    true_sigmoid = sigmoid(delay_range, true_params(1), true_params(2));
    
    for i = 1:n_sim_trials
        
        % --- Check if the figure is still valid (user might have closed it) ---
        if ~isgraphics(h_fig)
            fprintf('Animation figure was closed. Stopping animation.\n');
            break;
        end
        
        % --- Explicitly clear THIS figure ---
        clf(h_fig); 
        
        % --- Create axes on THIS figure ---
        ax = axes('Parent', h_fig);
        hold(ax, 'on');
        
        % --- Plotting logic (now targets 'ax') ---
        
        % 1. Plot all data points collected so far
        current_data_idx = 1:(n_seed_trials + i);
        current_data = all_data(current_data_idx, :);
        
        % Add jitter for visualization
        jitter = 0.02 * randn(height(current_data), 1);
        
        % Plot all points
        scatter(ax, current_data.delay, current_data.choice + jitter, ...
            'filled', 'MarkerFaceAlpha', 0.3, 'MarkerFaceColor', [0.5 0.5 0.5]);
        
        % Highlight the *newest* point
        scatter(ax, current_data.delay(end), current_data.choice(end) + jitter(end), ...
            100, 'filled', 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');

        % 2. Plot the 'True' sigmoid
        plot(ax, delay_range, true_sigmoid, 'k--', 'LineWidth', 2.5);
        
        % 3. Plot the *current* fitted sigmoid
        current_params = history(i, :);
        fitted_sigmoid = sigmoid(delay_range, current_params(1), current_params(2));
        plot(ax, delay_range, fitted_sigmoid, 'b-', 'LineWidth', 2);
        
        % 4. Add labels and title
        title(ax, sprintf('%s Strategy: Trial %d / %d (k=%.2f, x0=%.2f)', ...
            strategy, i, n_sim_trials, current_params(1), current_params(2)));
        xlabel(ax, 'Delay (s)');
        ylabel(ax, 'Probability of Accept');
        legend(ax, 'All Data', 'Newest Point', 'True Sigmoid', 'Fitted Sigmoid', 'Location', 'best');
        grid(ax, 'on');
        
        % Set consistent axis limits
        xlim(ax, [min(delay_range) max(delay_range)]);
        ylim(ax, [-0.1 1.1]);
        
        hold(ax, 'off');
        
        % --- Force MATLAB to draw now ---
        drawnow;
        pause(0.5); % Pause to control speed
    end
end