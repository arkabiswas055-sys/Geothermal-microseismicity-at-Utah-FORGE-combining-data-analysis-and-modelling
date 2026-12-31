%% STEP 3: do the catalogues agree for the same earthquakes?
cats = forge_catalogues();
fprintf('\n=== STEP 3 ===\n');
for i = 1:numel(cats)
    for j = i+1:numel(cats)
        a = cats{i};  b = cats{j};
        [ia, ib] = forge_match(a.t, b.t, 0.5);
        if numel(ia) < 30
            fprintf('%s / %s: only %d matches, skipped\n', a.name, b.name, numel(ia));
            continue
        end
        d = [b.east(ib) - a.east(ia), b.north(ib) - a.north(ia), b.depth(ib) - a.depth(ia)];
        shift = median(d, 1);
        spread = 1.4826 * median(abs(d - shift), 1);
        dm = b.mag(ib) - a.mag(ia);  dm = dm(~isnan(dm));
        fprintf('%s minus %s: %d matched events\n', b.name, a.name, numel(ia));
        fprintf('   position spread east/north/depth: %.0f / %.0f / %.0f m\n', spread);
        if ~strcmp(a.name, 'GES')   % GES uses local coordinates, so no absolute shift
            fprintf('   constant shift east/north (same UTM frame): %.0f / %.0f m\n', shift(1:2));
            fprintf('   depth difference %.0f m (the two depth datums differ)\n', shift(3));
        end
        fprintf('   magnitude: median %+.2f, standard deviation %.2f\n', median(dm), std(dm));

        fig = figure('Color', 'w', 'Position', [60 60 1100 450]);
        subplot(1, 2, 1);
        plot(d(:,1), d(:,2), '.'); axis([shift(1)-500 shift(1)+500 shift(2)-500 shift(2)+500]);
        axis square; grid on;
        xlabel('east difference (m)'); ylabel('north difference (m)');
        title([b.name ' minus ' a.name ', same events']);
        subplot(1, 2, 2);
        plot(a.mag(ia), b.mag(ib), '.'); hold on;
        L = [min(a.mag(ia)) max(a.mag(ia))];
        plot(L, L, 'k--', L, L + median(dm), 'r-'); grid on;
        xlabel([a.name ' magnitude']); ylabel([b.name ' magnitude']);
        legend('events', 'equal', 'median offset', 'Location', 'northwest');
        forge_savefig(fig, ['step3_' a.name '_' b.name '.png']);
    end
end
