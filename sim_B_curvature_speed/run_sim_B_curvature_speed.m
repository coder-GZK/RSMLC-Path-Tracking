function result = run_sim_B_curvature_speed(outputDir)
%RUN_SIM_B_CURVATURE_SPEED Reproduce Section 5.2 and compiled Figures 8--10.
% RESULT.RESPONSES contains the 10 and 20 m/s runs, in that order.
% Each response uses rows PID, BL-SMC, SMLC, and RSMLC.
scriptDir = fileparts(mfilename('fullpath'));
repoDir = fileparts(scriptDir);
if nargin < 1 || isempty(outputDir)
    outputDir = fullfile(repoDir, 'results');
end
figureDir = fullfile(outputDir, 'figures');
if ~isfolder(figureDir)
    [created, message] = mkdir(figureDir);
    assert(created, '%s', message);
end
previousPath = path;
restorePath = onCleanup(@() path(previousPath));
addpath(fullfile(repoDir, 'utils'));

speeds = [10, 20];
result.responses = cell(1, numel(speeds));
for k = 1:numel(speeds)
    sim = simB.simulate_case2(speeds(k));
    assert(sim.dt == 0.001 && all(isfinite(sim.e1(:))) && ...
        all(isfinite(sim.e2(:))) && all(isfinite(sim.u(:))), ...
        'SimulationB:InvalidResponse', 'Invalid sampling grid or response.');
    result.responses{k} = sim;
end
simB.export_case2_scenario(result.responses{1}, fullfile(figureDir, 'Figure_08'));
for k = 1:numel(speeds)
    sim = result.responses{k};
    simB.export_case2_response(sim.t, sim.e1, sim.e2, sim.u, ...
        fullfile(figureDir, sprintf('Figure_%02d', 8+k)), sim.switchTime);
end
result.config = struct('speeds_mps', speeds, 'dt_s', 0.001, ...
    'radii_m', [100, 50], 'steeringLimit_rad', pi/4);
result.figureFiles = {'Figure_08', 'Figure_09', 'Figure_10'};
end
