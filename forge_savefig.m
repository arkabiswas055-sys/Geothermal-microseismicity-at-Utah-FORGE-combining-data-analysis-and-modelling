function forge_savefig(fig, name)
% Saves a figure as a PNG in the "figures" folder.
% full path: exist('figures','dir') also finds folders on MATLAB's search path
out = fullfile(pwd, 'figures');
if ~isfolder(out), mkdir(out); end
drawnow;
set(fig, 'PaperPositionMode', 'auto');
print(fig, fullfile(out, name), '-dpng', '-r110');
end
