function k = forge_const()
% Rock properties. Wave speeds are from the monitoring report (slide 7).
k.alpha = 19.1 * 0.3048 * 1000;            % P-wave speed, m/s
k.beta = 11.2 * 0.3048 * 1000;             % S-wave speed, m/s
k.rho = 2650;                              % density, kg/m^3 (assumed)
k.mu = k.rho * k.beta^2;
k.lambda = k.rho * k.alpha^2 - 2 * k.mu;
end
