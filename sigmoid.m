function y = sigmoid(x, k, x0)
    % Computes the logistic sigmoid function.
    y = 1 ./ (1 + exp(-k .* (x - x0)));
end
