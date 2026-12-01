function [ax, lines, inset] = plot_case2_response(t, values, yLabel, ax, switchTime, style)
% Draw Simulation B responses and curvature-transition insets.
if nargin < 5
    switchTime = [];
end
if nargin < 6
    style = [];
end
validateattributes(t, {'numeric'}, {'real','finite','vector','increasing'});
assert(numel(t) >= 2, 'Case2:PlotTime', 'At least two time samples are required.');
t = t(:);
if size(values,1) ~= numel(t) && size(values,2) == numel(t)
    values = values.';
end
assert(size(values,1) == numel(t), 'Case2:PlotSamples', ...
    'Each controller response must have one value per time sample.');

names = {'PID','BL-SMC','SMLC','RSMLC'};
styles = {'--',':','-.','-'};
colors = [1,0.49,0.25; 0,1,0; 0,0,1; 1,0,0];
switch size(values,2)
    case 4
        controllers = 1:4;
    case 3
        controllers = [1,2,4];
    case 2
        controllers = [3,4];
    otherwise
        error('Case2:PlotControllers', 'Supply responses from two, three, or four controllers.');
end

originalPosition = [0.08980,0.14541,0.89046,0.80761];
standalone = isempty(ax);
if standalone
    fig = figure('Color','white','InvertHardcopy','off', ...
        'Name',yLabel,'NumberTitle','off','Position',[394.6,366.6,567.2,238.4]);
    ax = axes('Parent',fig,'Units','normalized','Position',originalPosition);
end
lines = plot(ax,t,values,'LineWidth',2);
for k = 1:numel(lines)
    controller = controllers(k);
    set(lines(k),'DisplayName',names{controller},'LineStyle',styles{controller}, ...
        'Color',colors(controller,:));
end
set(ax,'Color','white','Box','on','Layer','top','LineWidth',1,'TickDir','in', ...
    'FontName','Times New Roman','FontSize',10,'FontWeight','bold', ...
    'Tag','Case2ResponseAxes');
grid(ax,'off');
timeLimits = [t(1),t(end)];
xlim(ax,timeLimits);
if ~isempty(style)
    set_time_ticks(ax,timeLimits,2);
    ylim(ax,include_data(style.mainY,values));
end
timeLabel = xlabel(ax,'Time(s)','FontName','Times New Roman','FontSize',12,'FontWeight','bold');
if standalone
    % Place the caption below the time ticks in standalone panels.
    set(timeLabel,'Units','normalized','Position',[0.5,-0.081,0],'VerticalAlignment','top');
end
ylabel(ax,yLabel,'FontName','Times New Roman','FontSize',10,'FontWeight','bold');
legend(ax,lines,'Location','northeast','FontName','Times New Roman','Box','on', ...
    'FontSize',10,'FontWeight','bold','AutoUpdate','off');

inset = [];
if ~isempty(style)
    if isempty(switchTime)
        switchTime = known_case2_switch(t);
    end
    if ~isempty(switchTime)
        validateattributes(switchTime,{'numeric'},{'scalar','real','finite','>',t(1),'<',t(end)});
        inset = draw_switch_inset(ax,lines,t,values,switchTime,style,originalPosition);
    end
end
end

function switchTime = known_case2_switch(t)
% Recover event timing from the two full response grids.
switchTime = [];
speeds = [10,20];
radii = [100,50];
samplePeriod = 0.001;
endTimes = floor(pi*sum(radii)./(speeds*samplePeriod))*samplePeriod;
tolerance = 16*eps(t(end));
match = find(abs(endTimes-t(end)) <= tolerance,1);
if ~isempty(match) && all(abs(t-(0:numel(t)-1)'*samplePeriod) <= tolerance)
    switchTime = pi*radii(1)/speeds(match);
end
end

function inset = draw_switch_inset(ax, lines, t, values, switchTime, style, originalPosition)
fig = ancestor(ax,'figure');
mainPosition = hgconvertunits(fig,ax.Position,ax.Units,'normalized',fig);
insetTemplate = style.insetPosition;
relativeInset = [(insetTemplate(1:2)-originalPosition(1:2)),insetTemplate(3:4)] ...
    ./ originalPosition([3,4,3,4]);
insetPosition = [mainPosition(1:2)+relativeInset(1:2).*mainPosition(3:4), ...
    relativeInset(3:4).*mainPosition(3:4)];

timeLimits = xlim(ax);
% The inset spans 1.2 s before and 2.8 s after the switch
% for the 20 m/s panel. Scale that window with the traversal time.
zoom = switchTime + [-1.2,2.8]*diff(timeLimits)/23.5;
zoom = [max(zoom(1),t(1)),min(zoom(2),t(end))];
visible = t >= zoom(1) & t <= zoom(2);
inset = [];
if nnz(visible) < 2
    return;
end
inset = axes('Parent',fig,'Units','normalized','Position',insetPosition);
hold(inset,'on');
for k = 1:numel(lines)
    plot(inset,t(visible),values(visible,k),'LineWidth',1.5, ...
        'Color',lines(k).Color,'LineStyle',lines(k).LineStyle, ...
        'DisplayName',lines(k).DisplayName);
end
xlim(inset,zoom);
set_time_ticks(inset,zoom,4);
ylim(inset,include_data(style.insetY,values(visible,:)));
set(inset,'Color','white','Box','on','Layer','top','TickDir','in', ...
    'FontName','Times New Roman','FontSize',9,'Tag','Case2SwitchInset');

% Point to the curvature transition in the main axes.
yLimits = ylim(ax);
sample = find(t >= switchTime,1);
tip = [(switchTime-timeLimits(1))/diff(timeLimits), ...
    (max(values(sample,:))-yLimits(1))/diff(yLimits)+0.035];
tip = mainPosition(1:2) + tip.*mainPosition(3:4);
runRise = style.arrowRunRise.*mainPosition(3:4)./originalPosition(3:4);
annotation(fig,'arrow',[tip(1)-runRise(1),tip(1)], ...
    [tip(2)+runRise(2),tip(2)],'Color','black','LineWidth',0.5, ...
    'HeadLength',9,'HeadWidth',9,'Tag','Case2SwitchArrow');
set(fig,'CurrentAxes',ax);
end

function limits = include_data(preferred, values)
finiteValues = values(isfinite(values));
limits = preferred;
if ~isempty(finiteValues)
    dataLimits = [min(finiteValues),max(finiteValues)];
    pad = 0.055*max(diff(preferred),diff(dataLimits));
    limits = [min(preferred(1),dataLimits(1)-pad), ...
              max(preferred(2),dataLimits(2)+pad)];
end
end

function set_time_ticks(ax, limits, intervals)
target = diff(limits)/intervals;
candidates = [1,2,5,10]*10^floor(log10(target));
[~,index] = min(abs(candidates-target));
step = candidates(index);
xticks(ax,ceil(limits(1)/step)*step:step:limits(2));
end
