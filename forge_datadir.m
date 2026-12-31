function folder = forge_datadir()
% Finds the data folder. The first time, it unzips the download for you.
here = pwd;
hit = forge_find(here, '^16BAllDAS\.rec$');
if isempty(hit)
    z = dir(fullfile(here, '*GES16Aand16B*.zip'));
    if isempty(z)
        error(['Data not found. Put GES16Aand16BStimulationMonitoringApril2024.zip ' ...
               'in this folder: %s'], here);
    end
    fprintf('Unzipping %s ...\n', z(1).name);
    unzip(fullfile(here, z(1).name), fullfile(here, 'data'));
    hit = forge_find(here, '^16BAllDAS\.rec$');
end
folder = fileparts(hit{1});
end
