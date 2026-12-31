function Mc = forge_mc(mag)
% Magnitude of completeness: the fullest 0.1 bin, plus 0.2 (maximum curvature).
k = forge_round_even(mag(:) / 0.1);
count = accumarray(k - min(k) + 1, 1);
[~, i] = max(count);
Mc = (min(k) + i - 1) / 10 + 0.2;
end
