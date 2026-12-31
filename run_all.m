%% Runs the whole project. Results are also saved in results.txt
diary off                                  % in case an earlier run stopped early
if isfile(fullfile(pwd, 'results.txt')), delete(fullfile(pwd, 'results.txt')); end
diary('results.txt');
step1_catalogue
step2_statistics
step3_compare
step4_modelling
diary off
