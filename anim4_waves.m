%% ANIMATION 4: waves leaving a sliding crack and an opening crack
% Seen from above. The crack is vertical and runs north-south at the centre.
% Far-field terms only, in uniform rock. The pulse is made much wider (25 Hz)
% than a real magnitude 0 event (about 220 Hz) so that you can see it move.
out = fullfile(pwd, 'figures');
if ~isfolder(out), mkdir(out); end
gifFile = fullfile(out, 'anim4_waves.gif');
k = forge_const();
fc = 25;
pulse = @(tau) (2 * pi * fc)^2 * max(tau, 0) .* exp(-2 * pi * fc * max(tau, 0));

x = linspace(-600, 600, 241);                 % East, m
y = linspace(-600, 600, 241);                 % North, m
[E, N] = meshgrid(x, y);
R = max(sqrt(E.^2 + N.^2), 1);
gN = N ./ R;  gE = E ./ R;
station = [320 150];                          % virtual sensor: [east north], m
Rs = norm(station);  sN = station(2) / Rs;  sE = station(1) / Rs;

times = linspace(0, 0.24, 90);
ts = linspace(0, 0.24, 600);
psi = [0 90];
label = {'Sliding (double couple)', 'Opening (tensile)'};

for s = 1:2
    M = forge_tensor(0, 90, 0, psi(s), 0);
    % P moves the ground towards/away from the source; S moves it sideways
    Pa{s} = (M(1,1) * gN.^2 + 2 * M(1,2) * gN .* gE + M(2,2) * gE.^2) / k.alpha^3;
    Sa{s} = ((M(1,1) * gN + M(1,2) * gE) .* (-gE) + (M(1,2) * gN + M(2,2) * gE) .* gN) / k.beta^3;
    mN = M(1,1) * sN + M(1,2) * sE;  mE = M(1,2) * sN + M(2,2) * sE;
    radial{s} = (mN * sN + mE * sE) / k.alpha^3 * pulse(ts - Rs / k.alpha) / (4 * pi * k.rho * Rs);
    side{s} = (-mN * sE + mE * sN) / k.beta^3 * pulse(ts - Rs / k.beta) / (4 * pi * k.rho * Rs);
end
scale = 0;
for s = 1:2
    scale = max([scale, max(abs(Pa{s}(:))), max(abs(Sa{s}(:)))]) ;
end
scale = scale * pulse(1 / (2 * pi * fc));
top = 0;
for s = 1:2, top = max([top, max(abs(radial{s})), max(abs(side{s}))]); end

fig = figure('Color', 'w', 'Position', [60 30 1000 720]);
colormap(forge_redblue());
for s = 1:2
    ax = axes('Position', [0.07 + 0.49 * (s - 1), 0.36, 0.40, 0.56]);
    img(s) = imagesc(x, y, zeros(size(E)), [-1 1]);
    set(ax, 'YDir', 'normal'); axis(ax, 'image'); hold(ax, 'on');
    plot(ax, [0 0], [-60 60], 'k-', 'LineWidth', 3);
    plot(ax, station(1), station(2), 'k^', 'MarkerFaceColor', 'g', 'MarkerSize', 9);
    xlabel(ax, 'East (m)'); ylabel(ax, 'North (m)');
    text(ax, -570, -555, 'outer ring: P wave    inner ring: S wave');
    head(s) = title(ax, label{s});

    tax = axes('Position', [0.07 + 0.49 * (s - 1), 0.07, 0.40, 0.19]);
    hold(tax, 'on'); box(tax, 'on');
    axis(tax, [0 240 -1.1 1.1]);
    xlabel(tax, 'time at the sensor (ms)');
    title(tax, 'black: towards/away (P), red: sideways (S)');
    tr(s) = plot(tax, nan, nan, 'k-', 'LineWidth', 1.5);
    ts2(s) = plot(tax, nan, nan, 'r-', 'LineWidth', 1.5);
end

for i = 1:numel(times)
    if ~ishandle(fig), break; end
    t = times(i);
    for s = 1:2
        u = Pa{s} .* pulse(t - R / k.alpha) + Sa{s} .* pulse(t - R / k.beta);
        v = u / scale;
        set(img(s), 'CData', sign(v) .* sqrt(abs(v)));  % square root shows weak waves
        shown = ts <= t;
        set(tr(s), 'XData', ts(shown) * 1000, 'YData', radial{s}(shown) / top);
        set(ts2(s), 'XData', ts(shown) * 1000, 'YData', side{s}(shown) / top);
        set(head(s), 'String', sprintf('%s    t = %3.0f ms', label{s}, t * 1000));
    end
    drawnow;
    [A, map] = rgb2ind(frame2im(getframe(fig)), 256);
    if i == 1
        imwrite(A, map, gifFile, 'gif', 'LoopCount', Inf, 'DelayTime', 0.08);
    else
        imwrite(A, map, gifFile, 'gif', 'WriteMode', 'append', 'DelayTime', 0.08);
    end
end