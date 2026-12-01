function [ax, lines, inset] = control_input_u(t, values, ax, switchTime)
% Compare the steering angle of the Simulation B controllers.
if nargin < 3
    ax = [];
end
if nargin < 4
    switchTime = [];
end
style = struct('mainY',[-0.20,0.80],'insetY',[-0.035,0.10], ...
    'insetPosition',[0.36883,0.49748,0.24048,0.30537], ...
    'arrowRunRise',[0.03103,0.15772]);
[ax, lines, inset] = simB.plot_case2_response(t,values,'Control input (rad)',ax,switchTime,style);
end
