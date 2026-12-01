function [ax, lines, inset] = yawerror_e2(t, values, ax, switchTime)
% Compare the yaw angle error of the Simulation B controllers.
if nargin < 3
    ax = [];
end
if nargin < 4
    switchTime = [];
end
style = struct('mainY',[-0.30,0.50],'insetY',[-0.02,0.02], ...
    'insetPosition',[0.39422,0.56711,0.24048,0.26510], ...
    'arrowRunRise',[0.04090,0.16779]);
[ax, lines, inset] = simB.plot_case2_response(t,values,'Yaw angle error (rad)',ax,switchTime,style);
end
