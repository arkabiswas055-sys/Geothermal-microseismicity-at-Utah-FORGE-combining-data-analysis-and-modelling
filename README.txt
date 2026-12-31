UTAH FORGE, APRIL 2024: MATLAB project, version 2

SETUP: put these files and your data downloads in one folder, make it the
MATLAB Current Folder, and type run_all. No toolboxes should be needed.

DATA (do not rename)                                          NEEDED?
GES16Aand16BStimulationMonitoringApril2024.zip  (GDR 1674)    yes: sensors, step 4
microseismic_catalog_Utah_FORGE_2024stim_niemzetal2024.csv    for comparison
      (GDR 1622)
1744.zip  (FOGMORE DAS catalogue, GDR 1744)                   for comparison
FORGE_locations_Tau_20250821_1765.csv                         no (positions only,
      no time or magnitude, so none of the tasks can use it)

SCRIPTS
step1_catalogue   locations against time and magnitude
step2_statistics  Mc, b-value, migration for each catalogue
step3_compare     same earthquakes, different catalogues
step4_modelling   synthetics and resolution of each moment-tensor component
anim1 to anim4    optional animations (anim1-3 use the GES data).
                  Type saveGif = true first to save a GIF. In anim4 the pulse
                  is made much slower than real so that it can be seen.

TIMES are UTC (GES local time + 6 h). Magnitude scales differ between catalogues.

LIMITS: uniform rock, far-field terms only, assumed density and noise levels.
