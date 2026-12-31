function yes = forge_hasges()
% True if the GES download (zip, or already unzipped) is in this folder.
yes = ~isempty(forge_find(pwd, '^16BAllDAS\.rec$')) || ...
      ~isempty(dir(fullfile(pwd, '*GES16Aand16B*.zip')));
end
