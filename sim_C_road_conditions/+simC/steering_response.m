function [ax, lines] = steering_response(t, values, ax, switchTimes)
%STEERING_RESPONSE Applied front-wheel steering in radians.
if nargin < 3
    ax = [];
end
if nargin < 4
    switchTimes = [10,20];
end
[ax, lines] = simC.plot_response(t,values,'Control input (rad)',ax,switchTimes);
end
