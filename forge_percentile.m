function v = forge_percentile(x, p)
% p-th percentile with linear interpolation (no toolbox needed).
s = sort(x(:));
n = numel(s);
h = (n - 1) * p / 100 + 1;
lo = floor(h);
hi = min(lo + 1, n);
v = s(lo) + (h - lo) * (s(hi) - s(lo));
end
