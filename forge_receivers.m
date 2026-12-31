function p = forge_receivers(folder, tag)
% Sensor positions from a .rec file, as [north east depth] in metres.
% tag is '56PSS', '78BGeochain' or '16BAllDAS'.
hit = forge_find(folder, ['^' tag '\.rec$']);
lines = regexp(fileread(hit{1}), '\r\n|\n|\r', 'split');
p = zeros(0, 3);
for i = 1:numel(lines)
    v = strsplit(strtrim(lines{i}));
    if numel(v) == 8 && all(isstrprop(v{1}, 'digit'))
        x = str2double(v(2:4));                      % east north depth, feet
        p(end+1, :) = [x(2) x(1) x(3)] * 0.3048;
    end
end
% drop repeated positions (3 components share one position), keep the order
keep = true(size(p, 1), 1);
for i = 2:size(p, 1)
    keep(i) = ~any(all(p(1:i-1, :) == p(i, :), 2));
end
p = p(keep, :);
end
