function [ax, lines, inset] = lateral_e1(t, values, ax, switchTime)
% Compare the lateral position error of the Simulation B controllers.
if nargin < 3
    ax = [];
end
if nargin < 4
    switchTime = [];
end
style = struct('mainY',[-0.35,0.30],'insetY',[-0.01,0.01], ...
    'insetPosition',[0.57193,0.22903,0.24048,0.30537], ...
    'arrowRunRise',[0.02257,0.16107]);
[ax, lines, inset] = simB.plot_case2_response(t,values,'Lateral position error (m)',ax,switchTime,style);
end
