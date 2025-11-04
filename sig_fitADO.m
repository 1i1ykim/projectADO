function params = sig_fitADO(delays, choices)

arguments
    delays (:,1) {double}
    choices (:,1) {double, logical}
end

    % glmfit requires a column of 1s for the intercept term (b0)
    X = [ones(size(delays)), delays]; 
    
    % Perform the fit. 'binomial' specifies the distribution of the data,
    % and 'logit' is the link function that corresponds to the sigmoid shape.
    b = glmfit(delays, choices, 'binomial', 'link', 'logit');

    % glmfit returns coefficients 'b' for the linear model: b(1) + b(2)*x
    % We need to convert these back to the parameters of your sigmoid function:
    % 1 / (1 + exp(-k * (x - x0)))
    
    k = b(2);       % The slope parameter 'k' is simply the coefficient of x.
    x0 = -b(1)/b(2); % The indifference point 'x0' is derived from the intercept and slope.

    params = [k, x0];
end