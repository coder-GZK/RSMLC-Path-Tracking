function results = run_all_simulations()
%RUN_ALL_SIMULATIONS Reproduce Section 5, compiled Figs. 4--12 and Table 2.
repositoryRoot = fileparts(mfilename('fullpath'));
previousPath = path;
restorePath = onCleanup(@() path(previousPath));
addpath(fullfile(repositoryRoot, 'utils'), ...
    fullfile(repositoryRoot, 'sim_A_convergence'), ...
    fullfile(repositoryRoot, 'sim_B_curvature_speed'), ...
    fullfile(repositoryRoot, 'sim_C_road_conditions'));
outputDirectory = fullfile(repositoryRoot, 'results');
if ~isfolder(outputDirectory)
    mkdir(outputDirectory);
end
fprintf('\nSimulation A: convergence at 20 m/s.\n');
results.A = run_sim_A_convergence(outputDirectory);
fprintf('\nSimulation B: S-turn at 10 and 20 m/s.\n');
results.B = run_sim_B_curvature_speed(outputDirectory);
fprintf('\nSimulation C: dry, wet and ice-snow at 14 m/s.\n');
results.C = run_sim_C_road_conditions(outputDirectory);
[results.table2, results.convergence] = section5_metrics( ...
    results.A.responses, results.B.responses, results.C.responses);
writetable(results.table2, fullfile(outputDirectory, 'table2_metrics.csv'));
writetable(results.convergence, fullfile(outputDirectory, 'simulation_A_metrics.csv'));
save(fullfile(outputDirectory, 'simulation_responses.mat'), 'results');
fprintf('\nSection 5.1 convergence metrics (SI units):\n');
disp(results.convergence);
fprintf('\nTable 2 (errors and steering in SI units):\n');
fprintf('%-6s %-7s %8s %8s %8s %8s %8s %8s %8s %7s\n', ...
    'Case', 'Control', 'e1_MAE', 'e1_RMSE', 'e1_Peak', ...
    'e2_MAE', 'e2_RMSE', 'u_MAE', 'u_RMS', 'ts');
for row = 1:height(results.table2)
    fprintf('%-6s %-7s %8.4f %8.4f %8.4f %8.4f %8.4f %8.4f %8.4f %7.3f\n', ...
        results.table2.Scenario{row}, results.table2.Controller{row}, ...
        results.table2{row, 3:end});
end
fprintf('\nAll simulations completed. Metrics are saved in results/.\n');
fprintf('Figures: %s\n', fullfile(outputDirectory, 'figures'));
end
