function map = forge_redblue()
% Blue - white - red colour map.
up = linspace(0, 1, 128)';
one = ones(128, 1);
map = [[up, up, one]; [one, flipud(up), flipud(up)]];
end
