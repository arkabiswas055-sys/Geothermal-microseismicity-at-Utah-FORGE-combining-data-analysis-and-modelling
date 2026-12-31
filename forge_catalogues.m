function cats = forge_catalogues()
% Loads every catalogue found in this folder into a cell array.
% Fields: name, t (seconds since 3 April 2024 00:00 UTC), east, north, depth (m), mag
cats = {};
day0 = datenum(2024, 4, 3);

if forge_hasges()
    g = forge_load(forge_datadir());
    s.name = 'GES';
    s.t = g.t + 6 * 3600;                     % local (UTC-6) to UTC
    s.east = g.east; s.north = g.north; s.depth = g.depth; s.mag = g.mag;
    cats{end+1} = s;
end

hit = forge_find(pwd, '^microseismic_catalog_Utah_FORGE_2024stim.*\.csv$');
if ~isempty(hit)
    fid = fopen(hit{1});
    d = textscan(fid, ['%s' repmat(' %f', 1, 12)], 'Delimiter', ',', 'HeaderLines', 1);
    fclose(fid);
    s.name = 'Niemz';
    T = char(d{1});                           % yyyy-mm-dd HH:MM:SS.fff
    num = @(a, b) str2double(cellstr(T(:, a:b)));
    s.t = (datenum(num(1,4), num(6,7), num(9,10)) - day0) * 86400 ...
          + num(12,13) * 3600 + num(15,16) * 60 + num(18, size(T, 2));
    [s.east, s.north] = forge_utm(d{3}, d{4});
    s.depth = d{5};  s.mag = round(d{8} * 100) / 100;
    cats{end+1} = s;
end

hit = forge_find(pwd, '^FOGMORE.*\.csv$');
z = dir(fullfile(pwd, '1744*.zip'));
if isempty(hit) && ~isempty(z)
    unzip(fullfile(pwd, z(1).name), fullfile(pwd, 'data1744'));
    hit = forge_find(pwd, '^FOGMORE.*\.csv$');
end
if ~isempty(hit)
    A = [];  id = {};
    for i = 1:numel(hit)
        fid = fopen(hit{i});
        d = textscan(fid, ['%s' repmat(' %f', 1, 16)], 'Delimiter', ',', ...
                     'HeaderLines', 1, 'EmptyValue', NaN);
        fclose(fid);
        n = numel(d{1});
        block = nan(n, 16);
        for j = 1:16, block(1:numel(d{j+1}), j) = d{j+1}(1:min(n, end)); end
        A = [A; block];  id = [id; d{1}];
    end
    T = char(id);                             % _yyyymmddHHMMSS.fff
    num = @(a, b) str2double(cellstr(T(:, a:b)));
    t = (datenum(num(2,5), num(6,7), num(8,9)) - day0) * 86400 ...
        + num(10,11) * 3600 + num(12,13) * 60 + num(14, size(T, 2)) + A(:, 9);
    % columns: 1 north, 2 east, 3 depth, 10 confidence, 14 channels S, 16 Mw S
    ok = A(:, 10) > 65;                       % the authors' recommendation
    mag = A(:, 16);
    mag(~(A(:, 14) >= 100)) = NaN;            % magnitude needs 100+ channels
    [t, order] = sort(t(ok));
    A = A(ok, :);  mag = mag(ok);  A = A(order, :);
    s.name = 'FOGMORE';
    s.t = t;  s.north = A(:, 1);  s.east = A(:, 2);  s.depth = A(:, 3);  s.mag = round(mag(order) * 100) / 100;
    cats{end+1} = s;
end
if isempty(cats), error('No catalogue found in %s', pwd); end
end
