function [b, sigma, N] = forge_bvalue(mag, Mc)
% Aki-Utsu b-value with the Shi & Bolt standard error, for magnitudes >= Mc.
k = forge_round_even(mag(:) / 0.1);
k = k(k >= forge_round_even(Mc / 0.1));
M = k * 0.1;
N = numel(M);
b = log10(exp(1)) / (mean(M) - (Mc - 0.05));
sigma = 2.30 * b^2 * sqrt(sum((M - mean(M)).^2) / (N * (N - 1)));
end
