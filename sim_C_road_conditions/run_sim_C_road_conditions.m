function result = run_sim_C_road_conditions(outputDir)
%RUN_SIM_C_ROAD_CONDITIONS Section 5.3, Figures 11--12, and Table 2 data.
% Run from this directory or add this directory to the MATLAB search path.
% The default output folder is results/ in the repository root.
scriptDir = fileparts(mfilename('fullpath'));
repoRoot = fileparts(scriptDir);
if nargin < 1 || isempty(outputDir)
    outputDir = fullfile(repoRoot,'results');
end
previousPath = path;
restorePath = onCleanup(@() path(previousPath));
addpath(scriptDir,fullfile(repoRoot,'utils'));
figureDir = fullfile(outputDir,'figures');
if ~isfolder(figureDir)
    mkdir(figureDir);
end
sim = simC.simulate_case3();
assert(sim.dt == 0.001 && sim.speed == 14 && sim.duration == 30);
assert(isequal(sim.initialState,[-0.3;0;-0.001;0]));
assert(isequal(sim.Cf([1,sim.switchIndices]),[80000,40000,7500]));
assert(all(isfinite(sim.e1(:))) && all(isfinite(sim.e2(:))) && ...
    all(isfinite(sim.u(:))), 'The simulation produced a nonfinite response.');
simC.export_scenario(sim,fullfile(figureDir,'Figure_11'));
options = struct('e1',[-0.36,0.08],'e2',[-0.10,0.10],'e1Inset',[]);
simC.export_response(sim,fullfile(figureDir,'Figure_12'),options);
result.responses = sim;
result.config = struct('section','5.3','figures',[11,12], ...
    'firstTransition',5,'controllerNames',{sim.controllerNames});
end
