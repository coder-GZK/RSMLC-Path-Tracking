function result = run_sim_A_convergence(outputDirectory)
%RUN_SIM_A_CONVERGENCE Reproduce Section 5.1 and compiled Figures 4--7.
% The output directory defaults to the repository's results directory.
repositoryRoot = fileparts(fileparts(mfilename('fullpath')));
previousPath = path;
restorePath = onCleanup(@() path(previousPath));
addpath(fullfile(repositoryRoot,'utils'));
if nargin < 1 || isempty(outputDirectory)
    outputDirectory = fullfile(repositoryRoot,'results');
end
figureDirectory = fullfile(outputDirectory,'figures');
if ~isfolder(figureDirectory)
    [created,message] = mkdir(figureDirectory);
    assert(created,'%s',message);
end
sim = simA.simulate();
assert(isequal(sim.t,0:0.001:10) && all(abs(sim.u(:)) <= pi/4) && ...
    all(abs(sim.rsmlc.delta) <= pi/4),'Simulation A sampling or steering mismatch.');
metrics = simA.metrics(sim);
scenarioFigure = simA.plot_scenario(sim);
simA.export_figure(scenarioFigure,fullfile(figureDirectory,'Figure_04'));
close(scenarioFigure);
[gainFigure,gainStatistics] = simA.plot_gain_regions();
simA.export_figure(gainFigure,fullfile(figureDirectory,'Figure_05'));
close(gainFigure);
[residualFigure,residualStatistics] = simA.residual_energy( ...
    sim.figure5,2e-4,'off','horizontal');
simA.export_figure(residualFigure,fullfile(figureDirectory,'Figure_06'));
close(residualFigure);
responseFigure = simA.plot_responses(sim,metrics);
simA.export_figure(responseFigure,fullfile(figureDirectory,'Figure_07'));
close(responseFigure);
result = struct('responses',sim,'metrics',metrics, ...
    'residual',residualStatistics,'gains',gainStatistics);
writetable(metrics,fullfile(outputDirectory,'simulation_A_metrics.csv'));
fprintf('\nSimulation A: Section 5.1 convergence metrics\n');
disp(metrics);
fprintf('Residual maxima: reactivation %.12g; steady tracking %.12g.\n', ...
    residualStatistics.maxReactivationRatio,residualStatistics.maxSteadyRatio);
fprintf('Initial residual spikes: %.3f--%.3f s.\n', ...
    residualStatistics.initialSpikeInterval_s);
end
