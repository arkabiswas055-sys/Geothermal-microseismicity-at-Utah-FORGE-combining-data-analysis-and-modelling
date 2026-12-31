function c = forge_load(folder)
% Reads the 26 earthquake CSV files into one structure, sorted by time.
%   c.t      seconds since 3 April 2024 00:00 (local time)
%   c.east, c.north, c.depth   metres (the files are in feet)
%   c.mag    moment magnitude
%   c.stage  e.g. '16A Stage 8'       c.is16A  true for well 16A
files = sort(forge_find(folder, '^FORGE16.*\.csv$'));
names = {'Origin Date', 'Origin Time', 'X', 'Y', 'Depth', 'MomMag', 'PGV', 'Stage', 'Status', 'Error'};
day0 = datenum(2024, 4, 3);
FT = 0.3048;

N = 0; maxRows = 10000;
num = nan(maxRows, 9);
stage = cell(maxRows, 1);
is16A = false(maxRows, 1);

for f = 1:numel(files)
    [~, base] = fileparts(files{f});
    if strncmp(base, 'FORGE16a', 8), well = '16A'; else, well = '16B'; end
    s = regexp(base, 'Stage 3R|Stage \d+|Post Stim', 'match', 'once');
    if isempty(s), s = 'Background'; end

    lines = regexp(fileread(files{f}), '\r\n|\n|\r', 'split');
    head = strtrim(strsplit(lines{1}, ',', 'CollapseDelimiters', false));
    col = zeros(1, numel(names));
    for j = 1:numel(names)
        k = find(strcmp(head, names{j}), 1);
        if isempty(k), error('Column "%s" not found in %s', names{j}, base); end
        col(j) = k;
    end

    for i = 2:numel(lines)
        v = strtrim(strsplit(lines{i}, ',', 'CollapseDelimiters', false));
        if all(cellfun('isempty', v)), continue; end     % blank rows (stage 8b)
        d = sscanf(v{col(1)}, '%d/%d/%d');               % day/month/year
        h = sscanf(v{col(2)}, '%d:%d:%f');
        N = N + 1;
        t = (datenum(d(3), d(2), d(1)) - day0) * 86400 + h(1) * 3600 + h(2) * 60 + h(3);
        x = str2double(v(col(3:10)));
        num(N, :) = [t, x(1) * FT, x(2) * FT, x(3) * FT, x(4), x(5), x(6), x(7), x(8)];
        stage{N} = [well ' ' s];
        is16A(N) = strcmp(well, '16A');
    end
end

num = num(1:N, :); stage = stage(1:N); is16A = is16A(1:N);
[~, order] = sort(num(:, 1));
num = num(order, :);

c.t = num(:, 1);       c.day = c.t / 86400;
c.east = num(:, 2);    c.north = num(:, 3);    c.depth = num(:, 4);
c.mag = num(:, 5);     c.pgv = num(:, 6);      c.stagecol = num(:, 7);
c.status = num(:, 8);  c.err = num(:, 9);
c.stage = stage(order);
c.is16A = is16A(order);
c.nfiles = numel(files);
end
