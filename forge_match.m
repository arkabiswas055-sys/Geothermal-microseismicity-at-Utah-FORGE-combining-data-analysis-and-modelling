function [ia, ib] = forge_match(ta, tb, tol)
% One-to-one pairs of events whose origin times differ by less than tol seconds.
[tb, order] = sort(tb(:));
ia = zeros(0, 1);  ib = zeros(0, 1);  used = false(size(tb));  j = 1;
[ta, oa] = sort(ta(:));
for i = 1:numel(ta)
    while j <= numel(tb) && tb(j) < ta(i) - tol, j = j + 1; end
    k = j;
    while k <= numel(tb) && tb(k) <= ta(i) + tol
        if ~used(k)
            used(k) = true;  ia(end+1, 1) = oa(i);  ib(end+1, 1) = order(k);  break
        end
        k = k + 1;
    end
end
end
