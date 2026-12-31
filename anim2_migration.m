%% ANIMATION 2: how one stage spreads out (migration)
out = fullfile(pwd, 'figures');
if ~isfolder(out), mkdir(out); end
gifFile = fullfile(out, 'anim2_migration.gif');
if ~exist('stageName', 'var'), stageName = '16A Stage 8'; end   % try other stages
folder = forge_datadir();
c = forge_load(folder);

idx = strcmp(c.stage, stageName);
t = c.t(idx) - min(c.t(idx));
x = [c.east(idx), c.north(idx), c.depth(idx)];
origin = median(x(1:20, :), 1);
r = sqrt(sum((x - origin).^2, 2));
D = forge_percentile(r(t > 600).^2 ./ (4 * pi * t(t > 600)), 95);
sz = min(max(20 * 3.^c.mag(idx), 6), 120);

fig = figure('Color', 'w', 'Position', [60 60 1150 540]);
ax1 = subplot(1, 2, 1); hold(ax1, 'on'); box(ax1, 'on');
ax2 = subplot(1, 2, 2); hold(ax2, 'on'); box(ax2, 'on');

% wide enough for the earthquakes and for the largest front circle
half = max(1.05 * max(max(abs(x(:, 1:2) - origin(1:2)))), 1.03 * sqrt(4 * pi * D * max(t)));
plot(ax1, x(:, 1), x(:, 2), '.', 'Color', [0.85 0.85 0.85]);
plot(ax1, origin(1), origin(2), 'kp', 'MarkerSize', 14, 'MarkerFaceColor', 'y');
axis(ax1, 'equal');
axis(ax1, [origin(1) - half, origin(1) + half, origin(2) - half, origin(2) + half]);
xlabel(ax1, 'East (m)'); ylabel(ax1, 'North (m)');

plot(ax2, t / 3600, r, '.', 'Color', [0.85 0.85 0.85]);
axis(ax2, [0 max(t) / 3600, 0, 1.05 * max(r)]);
xlabel(ax2, 'hours since the first event of the stage');
ylabel(ax2, '3D distance from the starting point (m)');

circle = plot(ax1, nan, nan, 'r-', 'LineWidth', 1.5);
front = plot(ax2, nan, nan, 'r-', 'LineWidth', 2);
ang = linspace(0, 2 * pi, 200);
times = linspace(max(t) / 120, max(t), 120);
a = []; b = [];
for i = 1:numel(times)
    if ~ishandle(fig), break; end
    seen = t <= times(i);
    h = [a; b];
    if ~isempty(h), delete(h); end
    a = scatter(ax1, x(seen, 1), x(seen, 2), sz(seen), t(seen) / 3600, 'filled');
    b = scatter(ax2, t(seen) / 3600, r(seen), sz(seen), t(seen) / 3600, 'filled');
    set(ax1, 'CLim', [0 max(t) / 3600]);
    set(ax2, 'CLim', [0 max(t) / 3600]);

    R = sqrt(4 * pi * D * times(i));
    set(circle, 'XData', origin(1) + R * cos(ang), 'YData', origin(2) + R * sin(ang));
    tt = linspace(0, times(i), 200);
    set(front, 'XData', tt / 3600, 'YData', sqrt(4 * pi * D * tt));
    title(ax1, sprintf('%s map: front radius %.0f m', stageName, R));
    title(ax2, sprintf('r = sqrt(4 pi D t), D = %.2f m^2/s (rough guide)', D));

        drawnow;
    [A, map] = rgb2ind(frame2im(getframe(fig)), 256);
    if i == 1
        imwrite(A, map, gifFile, 'gif', 'LoopCount', Inf, 'DelayTime', 0.08);
    else
        imwrite(A, map, gifFile, 'gif', 'WriteMode', 'append', 'DelayTime', 0.08);
    end
end
