%% STEP 2: magnitude completeness, b-value and migration, for each catalogue
cats = forge_catalogues();
fprintf('\n=== STEP 2 ===\n');
col = {'k', 'b', 'r'};
fig = figure('Color', 'w', 'Position', [60 60 1150 460]);
ax1 = subplot(1, 2, 1); hold(ax1, 'on'); set(ax1, 'YScale', 'log'); box(ax1, 'on');
ax2 = subplot(1, 2, 2); hold(ax2, 'on'); box(ax2, 'on'); grid(ax2, 'on');
leg = {};
for n = 1:numel(cats)
    mag = cats{n}.mag(~isnan(cats{n}.mag));
    Mc = forge_mc(mag);
    [b, sigma, N] = forge_bvalue(mag, Mc);
    fprintf('%-8s Mc = %5.1f   b = %.2f +/- %.2f   N = %d\n', cats{n}.name, Mc, b, sigma, N);
    leg{n} = sprintf('%s (b = %.2f, Mc = %.1f)', cats{n}.name, b, Mc);
    k = forge_round_even(mag / 0.1);
    level = (min(k):max(k))';
    plot(ax1, level / 10, arrayfun(@(v) sum(k >= v), level), [col{n} '.']);
    M = []; B = []; S = [];
    for tenth = round(Mc * 10) + (-3:6)
        [bt, st, Nt] = forge_bvalue(mag, tenth / 10);
        if Nt >= 50, M(end+1) = tenth / 10; B(end+1) = bt; S(end+1) = st; end
    end
    errorbar(ax2, M, B, S, [col{n} 'o-']);
    fprintf('         b ranges from %.2f to %.2f as Mc goes from %.1f to %.1f\n', ...
            min(B), max(B), M(1), M(end));
end
xlabel(ax1, 'Magnitude (scales differ!)'); ylabel(ax1, 'Events >= M'); legend(ax1, leg);
xlabel(ax2, 'chosen Mc'); ylabel(ax2, 'b-value');
forge_savefig(fig, 'step2_bvalue.png');

%% Migration in each stage of well 16A
% stage start and end, hours since 3 April 00:00 UTC (from the FOGMORE file times)
names = {'3R', '4', '5', '6', '7', '8', '9', '10'};
win = [17.48 23.50; 23.51 28.75; 28.75 35.00; 35.00 50.01; ...
       50.01 63.50; 63.50 72.31; 85.83 99.00; 99.00 104.34];
fprintf('\nApparent diffusivity D, m^2/s (rough guide; - = too few events)\nstage');
for n = 1:numel(cats), fprintf('%10s', cats{n}.name); end
fprintf('\n');
D = nan(size(win, 1), numel(cats));
for i = 1:size(win, 1)
    fprintf('%-5s', names{i});
    for n = 1:numel(cats)
        c = cats{n};
        idx = find(c.t >= win(i,1) * 3600 & c.t < win(i,2) * 3600);
        if numel(idx) >= 50
            t = c.t(idx) - win(i,1) * 3600;
            x = [c.east(idx), c.north(idx), c.depth(idx)];
            r = sqrt(sum((x - median(x(1:20, :), 1)).^2, 2));
            use = t > 600;
            D(i, n) = forge_percentile(r(use).^2 ./ (4 * pi * t(use)), 95);
            fprintf('%10.2f', D(i, n));
        else
            fprintf('%10s', '-');
        end
    end
    fprintf('\n');
end
fig = figure('Color', 'w', 'Position', [60 60 800 420]);
hold on; box on;
for n = 1:numel(cats), plot(1:size(win,1), D(:, n), [col{n} 'o-'], 'LineWidth', 1.5); end
set(gca, 'XTick', 1:size(win,1), 'XTickLabel', names);
xlabel('16A stage'); ylabel('D (m^2/s)'); legend(cellfun(@(c) c.name, cats, 'UniformOutput', false));
forge_savefig(fig, 'step2_migration.png');

%% Does the 56-32 sensor outage change the GES result? (well 16A)
if forge_hasges()
    g = forge_load(forge_datadir());          % times here are local
    a = g.is16A;
    off = g.t >= 2*86400 + 14*3600 & g.t <= 4*86400 + 11*3600 + 40*60;
    fprintf('\nGES 16A with and without the 56-32 sensor:\n');
    for Mc = [0.2 0.4]
        [b1, ~, n1] = forge_bvalue(g.mag(a & ~off), Mc);
        [b2, ~, n2] = forge_bvalue(g.mag(a & off), Mc);
        fprintf('  Mc %.1f: working b = %.2f (N %d), out b = %.2f (N %d)\n', Mc, b1, n1, b2, n2);
    end
end
