%% ANIMATION 1: the earthquake cloud growing through April 2024
out = fullfile(pwd, 'figures');
if ~isfolder(out), mkdir(out); end
gifFile = fullfile(out, 'anim1_cloud.gif');
folder = forge_datadir();
c = forge_load(folder);
das = forge_receivers(folder, '16BAllDAS');           % [north east depth]
r78 = forge_receivers(folder, '78BGeochain');
r56 = forge_receivers(folder, '56PSS');
% depth plotted as negative z, so deeper is lower
c.depth = -c.depth;
das(:, 3) = -das(:, 3);  r78(:, 3) = -r78(:, 3);  r56(:, 3) = -r56(:, 3);

sz = min(max(14 * 3.^c.mag, 4), 140);
% 1-hour steps during the 16A stimulation (to 9 April), then 6-hour steps
hours = [1:144, 150:6:ceil(max(c.t) / 3600) + 5];
window = 3;                                           % "new" = last 3 hours

fig = figure('Color', 'w', 'Position', [60 60 1200 620]);
ax1 = axes('Position', [0.06 0.12 0.50 0.78]); hold(ax1, 'on');
plot3(ax1, das(:, 2), das(:, 1), das(:, 3), 'k-', 'LineWidth', 2);
plot3(ax1, r78(:, 2), r78(:, 1), r78(:, 3), 'g^', 'MarkerFaceColor', 'g');
h56 = plot3(ax1, r56(:, 2), r56(:, 1), r56(:, 3), 'ks', 'MarkerSize', 11, 'MarkerFaceColor', 'g');
r58 = forge_receivers(folder, '58SLB');  r58(:, 3) = -r58(:, 3);
plot3(ax1, r58(:, 2), r58(:, 1), r58(:, 3), 'md', 'MarkerFaceColor', 'm');
allZ = [c.depth; r78(:, 3); r56(:, 3); r58(:, 3)];
% limits that ignore the few far-off events, so the cloud is easy to see
lim = @(v, s) [min([forge_percentile(v, 0.5); s]) - 80, max([forge_percentile(v, 99.5); s]) + 80];
axis(ax1, [lim(c.east, [das(:,2); r78(:,2); r56(:,2)]), ...
    lim(c.north, [das(:,1); r78(:,1); r56(:,1)]), ...
    min(allZ) - 50, max(allZ) + 50]);
set(ax1, 'Clipping', 'on');
grid(ax1, 'on');
xlabel(ax1, 'East (m)'); ylabel(ax1, 'North (m)'); zlabel(ax1, 'Z = -depth (m)');

ax2 = axes('Position', [0.63 0.12 0.34 0.70]); hold(ax2, 'on');
zlim(ax1, [min(allZ) - 50, 0]);
xl = xlim(ax1);  yl = ylim(ax1);
patch(ax1, xl([1 2 2 1]), yl([1 1 2 2]), [0 0 0 0], [0.6 0.45 0.3], ...
    'FaceAlpha', 0.3, 'EdgeColor', 'none');
text(ax1, xl(1), yl(2), 0, 'Ground surface (depth 0)', 'VerticalAlignment', 'bottom');
box(ax2, 'on');
plot(ax2, c.day, c.mag, '.', 'Color', [0.8 0.8 0.8]);
ylim(ax2, [-1.6 2.2]); ylabel(ax2, 'Magnitude');
forge_dateaxis(ax2, max(c.day));
cursor = plot(ax2, [0 0], [-1.6 2.2], 'r-', 'LineWidth', 1.5);
info = text(ax2, 0, 2.55, '', 'FontSize', 11);

old = []; new = []; done = [];
for i = 1:numel(hours)
    if ~ishandle(fig), break; end                      % window was closed
    now_s = hours(i) * 3600;
    seen = c.t <= now_s;
    recent = seen & c.t > now_s - window * 3600;
    past = seen & ~recent;

    h = [old; new; done];
    if ~isempty(h), delete(h); end
    old = []; new = []; done = [];
    if any(past)
        old = scatter3(ax1, c.east(past), c.north(past), c.depth(past), sz(past), ...
            [0.45 0.55 0.75], 'filled');
    end
    if any(recent)
        new = scatter3(ax1, c.east(recent), c.north(recent), c.depth(recent), sz(recent), ...
            [0.95 0.35 0.05], 'filled');
    end
    if any(seen)
        done = plot(ax2, c.day(seen), c.mag(seen), '.', 'Color', [0.1 0.3 0.6]);
    end

    day = now_s / 86400;
    if day >= 2 + 14 / 24 && day <= 4 + (11 + 40 / 60) / 24
        set(h56, 'MarkerFaceColor', 'r');  state = 'OFF';
    else
        set(h56, 'MarkerFaceColor', 'g');  state = 'on';
    end
    set(cursor, 'XData', [day day]);
    set(info, 'String', sprintf('%s    %d earthquakes    sensor 56-32: %s', ...
        datestr(datenum(2024, 4, 3) + day, 'dd mmm HH:MM'), sum(seen), state));
    view(ax1, -35 + 70 * i / numel(hours), 25);        % slowly rotate
    title(ax1, 'Black: 16B fibre. Triangles/square: sensors. Orange: last 3 hours');

    drawnow;
    [A, map] = rgb2ind(frame2im(getframe(fig)), 256);
    if i == 1
        imwrite(A, map, gifFile, 'gif', 'LoopCount', Inf, 'DelayTime', 0.08);
    else
        imwrite(A, map, gifFile, 'gif', 'WriteMode', 'append', 'DelayTime', 0.08);
    end
end