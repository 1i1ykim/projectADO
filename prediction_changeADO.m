function change = prediction_changeADO(params_old, params_new, delay_range)
    % Computes the mean absolute difference between two sigmoid predictions.
    old_pred = sigmoid(delay_range, params_old(1), params_old(2));
    new_pred = sigmoid(delay_range, params_new(1), params_new(2));
    change = mean(abs(new_pred - old_pred));
end