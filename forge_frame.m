function forge_frame(fig, saveGif, gifFile, isFirst, delay)
% Shows one animation frame and, if saveGif is true, adds it to a GIF file.
drawnow;
if ~saveGif
    pause(delay);
    return
end
out = fullfile(pwd, 'figures');
if ~isfolder(out), mkdir(out); end
shot = getframe(fig);
rgb = double(shot.cdata) / 255;
% fixed 252-colour palette, so no extra toolbox is needed
A = uint8(round(rgb(:, :, 1) * 5) * 42 + round(rgb(:, :, 2) * 6) * 6 + round(rgb(:, :, 3) * 5));
[b, g, r] = ndgrid(0:5, 0:6, 0:5);
map = [r(:) / 5, g(:) / 6, b(:) / 5];
file = fullfile(out, gifFile);
if isFirst
    imwrite(A, map, file, 'gif', 'LoopCount', Inf, 'DelayTime', delay);
else
    imwrite(A, map, file, 'gif', 'WriteMode', 'append', 'DelayTime', delay);
end
end
