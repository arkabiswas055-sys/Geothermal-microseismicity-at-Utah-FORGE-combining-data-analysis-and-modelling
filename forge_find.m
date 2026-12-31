function files = forge_find(root, pattern)
% All files below folder "root" whose name matches the regular expression "pattern".
files = {};
d = dir(root);
for i = 1:numel(d)
    name = d(i).name;
    if d(i).isdir
        if ~strcmp(name, '.') && ~strcmp(name, '..')
            files = [files; forge_find(fullfile(root, name), pattern)];
        end
    elseif ~isempty(regexp(name, pattern, 'once'))
        files{end+1, 1} = fullfile(root, name);
    end
end
end
