%% ANIMATION 3: why the b-value depends on the completeness magnitude Mc
out = fullfile(pwd, 'figures');
if ~isfolder(out), mkdir(out); end
gifFile = fullfile(out, 'anim3_bvalue.gif');
folder = forge_datadir();
c = forge_load(folder);
mag = c.mag(c.is16A);

k = forge_round_even(mag / 0.1);
level = (min(k):max(k))';
cum = arrayfun(@(v) sum(k >= v), level);
bestMc = forge_mc(mag);

fig = figure('Color', 'w', 'Position', [60 60 1100 500]);
ax1 = subplot(1, 2, 1);
semilogy(ax1, level / 10, cum, 'ko'); hold(ax1, 'on'); grid(ax1, 'on');
axis(ax1, [min(level) / 10, max(level) / 10, 1, 1.5 * max(cum)]);
xlabel(ax1, 'Magnitude M'); ylabel(ax1, 'Number of 16A events >= M');
line1 = semilogy(ax1, [0 1], [1 1], 'r-', 'LineWidth', 2);
line2 = semilogy(ax1, [0 0], [1 1.5 * max(cum)], 'b--', 'LineWidth', 1.5);

ax2 = subplot(1, 2, 2); hold(ax2, 'on'); box(ax2, 'on'); grid(ax2, 'on');
axis(ax2, [-0.5 0.9 0.5 3.5]);
xlabel(ax2, 'chosen Mc'); ylabel(ax2, 'b-value with 1 standard error');
plot(ax2, [bestMc bestMc], [0.5 3.5], 'k:');
text(ax2, bestMc + 0.03, 0.7, 'usual choice');

first = true;
for tenth = -4:8
    if ~ishandle(fig), break; end
    Mc = tenth / 10;
    [b, sigma, N] = forge_bvalue(mag, Mc);
    if N < 50, continue; end
    Mline = [Mc, max(level) / 10];
    set(line1, 'XData', Mline, 'YData', sum(k >= tenth) * 10.^(-b * (Mline - Mc)));
    set(line2, 'XData', [Mc Mc]);
    title(ax1, sprintf('Mc = %.1f:  b = %.2f  (N = %d)', Mc, b, N));
    plot(ax2, [Mc Mc], [b - sigma, b + sigma], 'r-', 'LineWidth', 2);
    plot(ax2, Mc, b, 'ro', 'MarkerFaceColor', 'r');
    title(ax2, 'b does not settle on one value');

        drawnow;
    [A, map] = rgb2ind(frame2im(getframe(fig)), 256);
    if first
        imwrite(A, map, gifFile, 'gif', 'LoopCount', Inf, 'DelayTime', 0.8);
    else
        imwrite(A, map, gifFile, 'gif', 'WriteMode', 'append', 'DelayTime', 0.8);
    end
    first = false;
end
