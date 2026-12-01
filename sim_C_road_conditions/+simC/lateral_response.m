function [ax, lines] = lateral_response(t, values, ax, switchTimes, insetLimits, focusFirstSwitch, mainLimits)
%LATERAL_RESPONSE Lateral error in metres with an 18--24 s inset.
% Optional inset bounds are supplied in millimetres.
if nargin < 3
    ax = [];
end
if nargin < 4
    switchTimes = [10,20];
end
if nargin < 5 || isempty(insetLimits)
    insetLimits = [];
end
if nargin < 6
    focusFirstSwitch = true;
end
if nargin < 7 || isempty(mainLimits)
    mainLimits = [-0.36,0.08];
end
if ~isempty(insetLimits),validateattributes(insetLimits,{'numeric'},{'real','finite','numel',2,'increasing'});end
standalone = isempty(ax);
[ax, lines] = simC.plot_response(t,values,'Lateral position error (m)',ax,switchTimes);
padding = 0.015*diff(mainLimits);
ylim(ax,[min(mainLimits(1),min(values(:))-padding), ...
    max(mainLimits(2),max(values(:))+padding)]);
legend(ax,'Location','southeast');
if ~isempty(switchTimes) && (focusFirstSwitch || numel(switchTimes) >= 2)
    draw_switch_inset(ax,t,values,sort(switchTimes(:).'),insetLimits,focusFirstSwitch);
end
if standalone && focusFirstSwitch
    simC.annotate_road_intervals(ax,t,switchTimes);
end
end

function draw_switch_inset(parentAxes,t,values,switchTimes,insetLimits,focusFirstSwitch)
% Place the zoom in the lower left of the parent plot, using its true times.
if focusFirstSwitch
    window = [18,min(t(end),24)];
    ticks = [18,20,22,24];
    relativePosition = [0.10,0.28,0.60,0.38];
    switchTimes = switchTimes(switchTimes>=window(1)&switchTimes<=window(2));
else
    window = [max(t(1),switchTimes(1)-1),min(t(end),switchTimes(2)+4)];
    ticks = unique([window,switchTimes(switchTimes > window(1) & switchTimes < window(2))]);
    relativePosition = [0.15,0.115,0.57,0.35];
end
selected = t >= window(1) & t <= window(2);
if nnz(selected) < 2
    return;
end
if size(values,1) == numel(t)
    values = values.';
end
fig = ancestor(parentAxes,'figure');
parentPosition = hgconvertunits(fig,parentAxes.Position,parentAxes.Units,'normalized',fig);
position = [parentPosition(1:2),0,0] + relativePosition.*parentPosition([3,4,3,4]);
inset = axes('Parent',fig,'Position',position);
zoom = values(:,selected);
[~, zoomLines] = simC.plot_response(t(selected),zoom,'m',inset,switchTimes);
set(zoomLines,'LineWidth',1.5);
legend(inset,'off');
xlabel(inset,'');
xlim(inset,window);
xticks(inset,ticks);
dataLimits = [min(zoom(:)),max(zoom(:))];
if isempty(insetLimits),insetLimits=dataLimits;else,insetLimits=1e-3*insetLimits;end
padding = max(1e-4,0.05*diff(dataLimits));
ylim(inset,[min(insetLimits(1),dataLimits(1)-padding), ...
    max(insetLimits(2),dataLimits(2)+padding)]);
inset.YAxis.Exponent = 0;
ytickformat(inset,'%g');
set(inset,'FontSize',8,'Tag','Case3RoadSwitchInset');
end
