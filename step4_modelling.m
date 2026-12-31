%% STEP 4: double-couple and tensile sources; which components can be resolved?
if ~forge_hasges()
    fprintf('\nSTEP 4 skipped: it needs the GES zip for the sensor positions.\n');
    return
end
folder = forge_datadir();
c = forge_load(folder);
model = forge_model(folder, c);
k = forge_const();
fprintf('\n=== STEP 4 ===\n');
dc = forge_tensor(30, 70, 20, 0, 0);
ten = forge_tensor(30, 70, 20, 90, 0);

%% Synthetic seismograms at the shallowest geophone of well 78B-32
[~, i] = min(model.r78(:, 3));
rec = model.r78(i, :);
r = norm(rec - model.src);
t = (0:1/4000:0.4)';
fig = figure('Color', 'w', 'Position', [60 60 1100 600]);
comp = {'North', 'East', 'Down'};  label = {'Double couple', 'Tensile'};  M = {dc, ten};
for s = 1:2
    M0 = sqrt(sum(M{s}(:).^2) / 2);
    fc = 0.49 * k.beta * (3e6 / M0)^(1/3);
    pulse = @(tau) (2*pi*fc)^2 * tau .* exp(-2*pi*fc*tau) .* (tau > 0);
    A = forge_amps(M{s}, model.src, rec, []);
    u = pulse(t - r/k.alpha) * A(1:3) + pulse(t - r/k.beta) * A(4:6);
    for j = 1:3
        subplot(3, 2, (j-1)*2 + s);
        plot(t * 1000, u(:, j), 'k'); ylabel(comp{j});
        if j == 1, title(sprintf('%s, %.0f m away', label{s}, r)); end
        if j == 3, xlabel('time (ms)'); end
    end
end
forge_savefig(fig, 'step4_seismograms.png');

%% Each of the six components
sets = {{'56'}, {'78B'}, {'fib'}, {'78B','fib'}, {'78B','56'}, {'78B','56','fib'}, ...
        {'58'}, {'78B','56','fib','58'}};
setName = {'56-32 only', '78B only', 'fibre only', '78B+fibre', '78B+56-32', ...
           'all three', '58-32 only', 'all four'};
comps = {'Mnn', 'Mee', 'Mdd', 'Mne', 'Mnd', 'Med'};
toM = [1 1 1 1/sqrt(2) 1/sqrt(2) 1/sqrt(2)];   % basis coefficient -> tensor element
M0ref = 10^9.1;                                % moment of the Mw 0 test source
resolved = zeros(numel(sets), 6);  err = nan(numel(sets), 6);
for i = 1:numel(sets)
    [~, S, V] = svd(forge_G(model, sets{i}, model.src), 'econ');
    s = diag(S);  keep = s > 1e-8 * s(1);
    Vk = V(:, keep);
    resolved(i, :) = sum(Vk.^2, 2)';            % 1 = fully seen, 0 = invisible
    C = Vk * diag(1 ./ s(keep).^2) * Vk';
    err(i, :) = 100 * toM .* sqrt(diag(C))' / M0ref;
    err(i, resolved(i, :) < 0.99) = NaN;
end
for tab = 1:2
    if tab == 1, fprintf('\nResolution (1 = fully resolved)\n%-12s', '');
    else, fprintf('\nUncertainty from noise, %% of M0 (NaN = not resolved)\n%-12s', ''); end
    fprintf('%8s', comps{:}); fprintf('\n');
    for i = 1:numel(sets)
        if tab == 1, v = resolved(i, :); else, v = err(i, :); end
        fprintf('%-12s', setName{i}); fprintf('%8.2f', v); fprintf('\n');
    end
end
fig = figure('Color', 'w', 'Position', [60 60 800 420]);
imagesc(resolved, [0 1]); colorbar;
set(gca, 'XTick', 1:6, 'XTickLabel', comps, 'YTick', 1:numel(sets), 'YTickLabel', setName);
title('Resolution of each moment-tensor component');
forge_savefig(fig, 'step4_resolution.png');

%% Can double couple and tensile be told apart once location is uncertain?
% "catalogue" errors are the Niemz-FOGMORE spreads found in step 3 [north east depth]
errs = {[0 0 0], [20 20 20], [90 45 46]};
errName = {'exact', '20 m', 'catalogue spread'};
if exist('rng') > 1, rng(1); else, randn('state', 1); end
src = {dc, ten};  trials = 200;
fprintf('\nRecovered ISO / CLVD / DC (%%), mean (spread)\n');
for s = 1:2
    fprintf('True %s: %.0f / %.0f / %.0f\n', label{s}, forge_decompose(src{s}));
    truth = zeros(6, 1);
    for j = 1:6, truth(j) = sum(sum(src{s} .* model.E{j})); end
    for i = [2 4 6 8]
        G0 = forge_G(model, sets{i}, model.src);
        for e = 1:3
            res = zeros(trials, 3);
            for q = 1:trials
                if e == 1, G = G0;
                else, G = forge_G(model, sets{i}, model.src + errs{e} .* randn(1, 3)); end
                m = pinv(G) * (G0 * truth + randn(size(G0, 1), 1));
                Mest = zeros(3);
                for j = 1:6, Mest = Mest + m(j) * model.E{j}; end
                res(q, :) = forge_decompose(Mest);
            end
            fprintf('  %-11s %-17s %4.0f %4.0f %4.0f   (%.0f %.0f %.0f)\n', setName{i}, ...
                    errName{e}, mean(res, 1), std(res, 1, 1));
        end
    end
end
