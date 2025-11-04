% --- Helper Functions ---

function [best_delay, best_ig] = find_best_delayADO(data, candidate_delays)
    % Determines which candidate delay produces the largest expected prediction change.
    params_old = sig_fitADO(data.delay, data.choice);
    delay_range = linspace(min(candidate_delays), max(candidate_delays), 100);

    best_delay = nan;
    best_ig = -inf;
% if it's nan or zero, break
    for d = candidate_delays
        try
            % Simulate 'accept' trial
            data_accept_delays = [data.delay; d];
            data_accept_choices = [data.choice; 1];
            params_accept = sig_fitADO(data_accept_delays, data_accept_choices);
            delta_accept = prediction_changeADO(params_old, params_accept, delay_range);
        catch
            % Fit failed (e.g., all 1s), so this path gives no information
            % warning: print out error
            delta_accept = 0;
        end

        try
            % Simulate 'reject' trial
            data_reject_delays = [data.delay; d];
            data_reject_choices = [data.choice; 0];
            params_reject = sig_fitADO(data_reject_delays, data_reject_choices);
            delta_reject = prediction_changeADO(params_old, params_reject, delay_range);
        catch
            % Fit failed (e.g., all 0s), so this path gives no information
            delta_reject = 0;
        end

        % Calculate expected information gain
        p_accept = sigmoid(d, params_old(1), params_old(2));
        ig = p_accept * delta_accept + (1 - p_accept) * delta_reject;

        % Handle potential NaN values from failed fits or p_accept
        if isnan(ig)
            ig = 0;
        end

        if ig > best_ig
            best_ig = ig;
            best_delay = d;
        end
    end
    
    % Fallback in case no delay provides information (e.g., first few trials)
    if isnan(best_delay)
        best_delay = randsample(candidate_delays, 1);
    end
end