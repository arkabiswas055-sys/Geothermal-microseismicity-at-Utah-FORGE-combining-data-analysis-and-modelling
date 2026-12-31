%% STEP 1: plot the event locations against time and magnitude
cats = forge_catalogues();
fprintf('\n=== STEP 1 ===\n');
for n = 1:numel(cats)
    c = cats{n};
    day = c.t / 86400;
    has = ~isnan(c.mag);
    fprintf('%-8s %6d events (%d with magnitude), day %.2f to %.2f, M %.2f to %.2f\n', ...
        c.name, numel(c.t), sum(has), min(day), max(day), min(c.mag(has)), max(c.mag(has)));
    % positions relative to the median of the cloud
    x = c.east - median(c.east);  y = c.north - median(c.north);
    sz = 4 * ones(size(day));
    sz(has) = min(max(8 * 2.5.^(c.mag(has) - median(c.mag(has))), 2), 60);

    fig = figure('Color', 'w', 'Position', [60 60 1300 400]);
    X = {x, x, y};  Y = {y, c.depth, c.depth};
    xl = {'East (m)', 'East (m)', 'North (m)'};  yl = {'North (m)', 'Depth (m)', 'Depth (m)'};
    for i = 1:3
        subplot(1, 3, i);
        scatter(X{i}, Y{i}, sz, day, 'filled');
        xlabel(xl{i}); ylabel(yl{i}); grid on; box on;
        title([c.name ', colour = days since 3 April']);
        if i > 1, set(gca, 'YDir', 'reverse'); end
    end
    
    colorbar;
    forge_savefig(fig, ['step1_' c.name '_locations.png']);

    fig = figure('Color', 'w', 'Position', [60 60 1000 850]);
    V = {x, y, c.depth};
    lab = {'East (m)', 'North (m)', 'Depth (m)'};
    for i = 1:3
        subplot(4, 1, i);
        scatter(day(has), V{i}(has), 5, c.mag(has), 'filled');
        ylabel(lab{i}); box on; colorbar;
        % ignore the few far-off events so the cloud is visible
        ylim([forge_percentile(V{i}, 0.5) - 100, forge_percentile(V{i}, 99.5) + 100]);
        if i == 1, title([c.name ': position against time (colour = magnitude)']); end
        if i == 3, set(gca, 'YDir', 'reverse'); end
    end
    subplot(4, 1, 4);
    scatter(day(has), c.mag(has), 5, c.mag(has), 'filled');
    ylabel('Magnitude'); xlabel('days since 3 April 2024 (UTC)'); box on; colorbar;
    forge_savefig(fig, ['step1_' c.name '_time.png']);
end

%% Quality checks on the GES file
if forge_hasges()
    g = forge_load(forge_datadir());
    fprintf('GES: PGV = 187.75: %d, negative PGV: %d, error = 1e6: %d, check shots: %d\n', ...
        sum(g.pgv == 187.75), sum(g.pgv < 0), sum(g.err == 1e6), sum(g.status == 4));
end
