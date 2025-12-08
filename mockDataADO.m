function data = mockDataADO(n_trials, true_k, true_x0, candidate_delays)
    %
    % Usage:
    %   data = generate_synthetic_data(); % Uses defaults
    %   data = generate_synthetic_data(100, 0.5, 15); % Custom size and params
    %
    % Inputs:
    %   n_trials (optional): Number of trials to generate (default: 200)
    %   true_k (optional): Slope of the sigmoid (default: 0.5)
    %   true_x0 (optional): Indifference point (default: 20)
    %   candidate_delays (optional): Available delays (default: 1:40)
    
    % --- Set Defaults if arguments are missing ---
    if nargin < 1, n_trials = 200; end
    if nargin < 2, true_k = 0.5; end
    if nargin < 3, true_x0 = 20; end
    if nargin < 4, candidate_delays = (1:40)'; end
    
    % --- 1. Select Random Delays ---
    % Randomly sample delays from the candidate list for the requested number of trials
    delays = randsample(candidate_delays, n_trials, true);
    
    % --- 2. Calculate Probabilities ---
    % Use the sigmoid function to get P(Accept) for each chosen delay
    % (Ensure you have sigmoid.m in your folder)
    p_accept = sigmoid(delays, true_k, true_x0);
    
    % --- 3. Simulate Choices ---
    % Generate binary choices (0 or 1) based on those probabilities
    choices = binornd(1, p_accept);
    
    % --- 4. Package as Table ---
    % Matches the output format of pull_dataADO.m
    data = table(delays, choices, 'VariableNames', {'delay', 'choice'});
    
    fprintf('Generated synthetic data: %d trials (True k=%.2f, x0=%.1f)\n', ...
        height(data), true_k, true_x0);
end