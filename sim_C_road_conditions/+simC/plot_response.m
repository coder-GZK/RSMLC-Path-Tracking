function [ax, lines] = plot_response(t, values, yLabel, ax, switchTimes)
%PLOT_RESPONSE Four-controller time histories on the physical sample grid.
validateattributes(t, {'numeric'}, {'real','finite','vector','increasing'});
t = t(:);
if size(values,1) ~= numel(t) && size(values,2) == numel(t)
    values = values.';
end
assert(isequal(size(values),[numel(t),4]), ...
    'Four controller responses are required on the common time grid.');
standalone = isempty(ax);
if standalone
    fig = figure('Color','white','InvertHardcopy','off', ...
        'Name',yLabel,'NumberTitle','off','Position',[394.6,366.6,567.2,238.4]);
    ax = axes('Parent',fig,'Units','normalized', ...
        'Position',[0.08980,0.14541,0.89046,0.80761]);
end
names = {'PID','BL-SMC','SMLC','RSMLC'};
styles = {'--',':','-.','-'};
colors = [1,0.49,0.25; 0,1,0; 0,0,1; 1,0,0];
lines = plot(ax,t,values,'LineWidth',2);
for k = 1:4
    set(lines(k),'DisplayName',names{k},'LineStyle',styles{k}, ...
        'Color',colors(k,:));
end
set(ax,'Color','white','Box','on','Layer','top','LineWidth',1,'TickDir','in', ...
    'FontName','Times New Roman','FontSize',10,'FontWeight','bold', ...
    'Tag','Case3ResponseAxes');
grid(ax,'off');
xlim(ax,[t(1),t(end)]);
timeLabel = xlabel(ax,'Time (s)','FontName','Times New Roman', ...
    'FontSize',12,'FontWeight','bold');
if standalone
    set(timeLabel,'Units','normalized','Position',[0.5,-0.081,0], ...
        'VerticalAlignment','top');
end
ylabel(ax,yLabel,'FontName','Times New Roman','FontSize',10,'FontWeight','bold');
legend(ax,lines,'Location','northeast','FontName','Times New Roman','Box','on', ...
    'FontSize',10,'FontWeight','bold','AutoUpdate','off');
if isempty(switchTimes)
    return;
end
validateattributes(switchTimes,{'numeric'},{'real','finite','vector'});
switchTimes = switchTimes(switchTimes > t(1) & switchTimes < t(end));
if ~isempty(switchTimes)
    xticks(ax,unique([t(1),reshape(switchTimes,1,[]),t(end)]));
    for reversal = [5,15,25]
        if reversal>t(1)&&reversal<t(end)
            xline(ax,reversal,':','Color',[0.78,0.78,0.78], ...
                'LineWidth',0.5,'HandleVisibility','off');
        end
    end
    for switchTime = switchTimes(:).'
        xline(ax,switchTime,'--','Color',[0.60,0.60,0.60], ...
            'LineWidth',0.8,'HandleVisibility','off');
    end
end
end
