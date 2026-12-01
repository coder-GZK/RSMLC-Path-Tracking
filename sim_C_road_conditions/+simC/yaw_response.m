function [ax, lines] = yaw_response(t, values, ax, switchTimes)
%YAW_RESPONSE Yaw-angle error in radians.
if nargin < 3
    ax = [];
end
if nargin < 4
    switchTimes = [10,20];
end
[ax, lines] = simC.plot_response(t,values,'Yaw angle error (rad)',ax,switchTimes);
end
