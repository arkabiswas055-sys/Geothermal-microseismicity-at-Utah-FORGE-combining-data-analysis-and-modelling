function model = forge_model(folder, c)
% Source position, real sensor positions, noise levels and the 6 basis tensors.
idx = strcmp(c.stage, '16A Stage 8');
model.src = [median(c.north(idx)), median(c.east(idx)), median(c.depth(idx))];

r56 = forge_receivers(folder, '56PSS');
r78 = forge_receivers(folder, '78BGeochain');
das = forge_receivers(folder, '16BAllDAS');
r58 = forge_receivers(folder, '58SLB');
model.r78 = r78;  model.r56 = r56;  model.das = das; model.r58 = r58;

fib = das(1:3:end, :);                              % every 3rd fibre channel
[~, along] = gradient(fib);                         % derivative down the rows
along = along ./ sqrt(sum(along.^2, 2));

names = {'78B', '56', 'fib', '58'};
recs = {r78, r56, fib, r58};
dirs = {[], [], along, []};
snr = [20 20 2 20];                                 % assumed signal/noise ratios                                    % assumed signal/noise ratios
dc = forge_tensor(30, 70, 20, 0, 0);
for i = 1:4
    A = forge_amps(dc, model.src, recs{i}, dirs{i});
    model.sensor(i).name = names{i};
    model.sensor(i).rec = recs{i};
    model.sensor(i).e = dirs{i};
    model.sensor(i).sigma = median(max(abs(A), [], 2)) / snr(i);
end

pairs = [1 1; 2 2; 3 3; 1 2; 1 3; 2 3];
for j = 1:6
    T = zeros(3);
    p = pairs(j, :);
    if p(1) == p(2), v = 1; else, v = 1 / sqrt(2); end
    T(p(1), p(2)) = v;  T(p(2), p(1)) = v;
    model.E{j} = T;
end
end
