function runRobustCheck()
    % runRobustCheck
    % Performs a 3x6 parameter sweep on 'k' and 'x0' to test ADO robustness.
    % Visualizes results in a single 18-subplot figure.

    % --- Configuration ---
    % 6 Columns of K (Noise/Slope)
    k_values = [0.001, 0.01, 0.1, 0.25, 0.5, 1.0]; 
    
    % 3 Rows of X0 (Indifference Point)
    x0_values = [5, 20, 35]; 
    
    n_reps = 20;
    n_trials = 165;     % Trials per simulation
    candidate_delays = (1:40)'; 
    
    % Create the large figure
    figure('Name', 'ADO Parameter Sweep (3x6)', 'Position', [50, 50, 1800, 900]);
    
    % --- Nested Loops for Grid Search ---
    % Outer Loop: Rows (x0)
    for i = 1:length(x0_values)
        true_x0 = x0_values(i);
        
        % Inner Loop: Columns (k)
        for j = 1:length(k_values)
            true_k = k_values(j);
            
            % Calculate subplot index (1 to 18)
            plot_idx = (i-1) * length(k_values) + j;
            
            fprintf('Running Batch %d/18: x0=%d, k=%.3f...\n', plot_idx, true_x0, true_k);
            
            % Storage for this batch
            mse_ado_batch = nan(n_reps, n_trials);
            mse_rand_batch = nan(n_reps, n_trials);
            
            % Run Repetitions
            for r = 1:n_reps
                % 1. Generate valid seed data (ensure contrast)
                valid_seed = false;
                while ~valid_seed
                    % Generate ~10 trials
                    initial_data = pull_dataADO;
                    if length(unique(initial_data.choice)) >= 2
                        valid_seed = true;
                    end
                end
                
                % 2. Run Simulations
                [~, hist_ado] = simulateADO(initial_data, [true_k, true_x0], candidate_delays, n_trials, 'ADO');
                [~, hist_rand] = simulateADO(initial_data, [true_k, true_x0], candidate_delays, n_trials, 'Random');
                
                % 3. Calculate MSE
                mse_ado_batch(r, :) = calculate_functional_mse(hist_ado, [true_k, true_x0], candidate_delays);
                mse_rand_batch(r, :) = calculate_functional_mse(hist_rand, [true_k, true_x0], candidate_delays);
            end
            
            % --- Plotting This Grid Cell ---
            subplot(3, 6, plot_idx);
            plot_results(mse_ado_batch, mse_rand_batch, true_k, true_x0, n_trials, plot_idx);
        end
    end
    
    fprintf('\n--- Parameter Sweep Complete ---\n');
    fprintf("ADO STD: %.3f\nRandom STD: %.3f", s_ado, s_rand)
end

% --- Helper: Plotting Logic ---
function plot_results(mse_ado, mse_rand, k, x0, n_trials, idx)
    hold on;
    
    % Calculate Stats
    m_ado = mean(mse_ado, 1);
    s_ado = std(mse_ado, 0, 1);
    m_rand = mean(mse_rand, 1);
    s_rand = std(mse_rand, 0, 1);
    t_vec = 1:n_trials;
    
    % 1. Shaded Error Regions (Standard Deviation)
    fill([t_vec, fliplr(t_vec)], [m_rand+s_rand, fliplr(m_rand-s_rand)], ...
        [0.8, 0.2, 0.2], 'FaceAlpha', 0.2, 'EdgeColor', 'none', 'HandleVisibility', 'off');
    fill([t_vec, fliplr(t_vec)], [m_ado+s_ado, fliplr(m_ado-s_ado)], ...
        [0.2, 0.2, 0.8], 'FaceAlpha', 0.2, 'EdgeColor', 'none', 'HandleVisibility', 'off');

    % 2. Solid Means
    p1 = plot(t_vec, m_rand, 'r-', 'LineWidth', 1.5);
    p2 = plot(t_vec, m_ado, 'b-', 'LineWidth', 1.5);
    
    % 3. Discrete Error Bars (Every 10th trial to save space in small plots)
    err_idx = 10:10:n_trials;
    errorbar(t_vec(err_idx), m_rand(err_idx), s_rand(err_idx), 'r.', 'HandleVisibility', 'off');
    errorbar(t_vec(err_idx), m_ado(err_idx), s_ado(err_idx), 'b.', 'HandleVisibility', 'off');

    % Styling
    grid on;
    xlim([1 n_trials]);
    ylim([0 0.25]); % Fixed Y-scale for comparison
    
    % Minimal Labels to save space
    if idx <= 6 % Top row only
        title(sprintf('k = %.3f', k));
    end
    
    if mod(idx-1, 6) == 0 % Left column only
        ylabel(sprintf('x0 = %d\nMSE', x0), 'FontWeight', 'bold');
    else
        set(gca, 'YTickLabel', []); % Hide Y-axis numbers for inner plots
    end
    
    if idx == 1
        legend([p1, p2], {'Rand', 'ADO'}, 'Location', 'northeast', 'FontSize', 6);
    end
    
    hold off;
end


% --- Helper: MSE Calculation ---
function mse_trace = calculate_functional_mse(history, true_params, delays)
    n_steps = size(history, 1);
    mse_trace = zeros(1, n_steps);
    eval_x = linspace(min(delays), max(delays), 100);
    true_y = sigmoid(eval_x, true_params(1), true_params(2));
    
    for i = 1:n_steps
        fit_y = sigmoid(eval_x, history(i, 1), history(i, 2));
        mse_trace(i) = mean((fit_y - true_y).^2);
    end
end



% test out different k (0.001, 0.01, 0.1, 0.25, 0.5, 1) and x0 (5, 20, 35) with mock data first
% then incorporate celia's and compare
% get celia's k=0.2 and x0=20