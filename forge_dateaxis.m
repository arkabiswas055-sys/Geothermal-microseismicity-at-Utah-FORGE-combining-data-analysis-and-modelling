function forge_dateaxis(ax, lastDay)
% x axis in "days since 3 April 2024", labelled with dates.
ticks = 0:2:ceil(lastDay);
labels = cell(size(ticks));
for i = 1:numel(ticks)
    labels{i} = sprintf('%d Apr', 3 + ticks(i));
end
set(ax, 'XLim', [0 lastDay + 0.3], 'XTick', ticks, 'XTickLabel', labels);
end
