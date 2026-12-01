function export_response(sim, outputBase, responseLimits)
%EXPORT_RESPONSE Figure 12: lateral error, yaw error, and applied steering.
if nargin < 3 || isempty(responseLimits)
    responseLimits = struct();
end

paper = [84,121] / 25.4;
combined = new_figure(paper);
closeCombined = onCleanup(@() close(combined));
letters = 'abc';
for index = 1:numel(letters)
    letter = letters(index);
    panel = new_figure([paper(1),paper(2)/3]);
    closePanel = onCleanup(@() close(panel));
    draw_panel(panel,sim,responseLimits,letter,[0,0,1,1],paper(1));
    export_publication_figure(panel,[char(outputBase),'_',letter],600);
    clear closePanel;
    draw_panel(combined,sim,responseLimits,letter,[0,(3-index)/3,1,1/3],paper(1));
end
export_publication_figure(combined,outputBase,600);
end

function fig = new_figure(paper)
fig = figure('Visible','off','Color','white','InvertHardcopy','off', ...
    'Units','inches','Position',[0.5,0.5,paper], ...
    'PaperUnits','inches','PaperSize',paper, ...
    'PaperPositionMode','manual','PaperPosition',[0,0,paper]);
page = axes('Parent',fig,'Position',[0,0,1,1], ...
    'XLim',[0,1],'YLim',[0,1],'Visible','off','HandleVisibility','off');
patch(page,[0,1,1,0],[0,0,1,1],'white','EdgeColor','none');
end

function draw_panel(fig, sim, responseLimits, letter, region, paperWidth)
origin = [region(1:2),0,0];
proportions = region([3,4,3,4]);
ax = axes('Parent',fig,'Position',origin + [0.115,0.250,0.873,0.699].*proportions);
switch letter
    case 'a'
        [~,lines] = simC.lateral_response(sim.t,sim.e1,ax,sim.switchTimes, ...
            plot_limits(responseLimits,'e1Inset',[]),true, ...
            plot_limits(responseLimits,'e1',[]));
    case 'b'
        [~,lines] = simC.yaw_response(sim.t,sim.e2,ax,sim.switchTimes);
        base = [min(sim.e2(:)),max(sim.e2(:))];
        base = base + [-0.25,0.10]*max(diff(base),1e-3);
        limits = plot_limits(responseLimits,'e2',base);
        limits = [min(limits(1),base(1)),max(limits(2),base(2))];
        limits(2) = max(limits(2),0.15);
        ylim(ax,include_data_bounds(limits,sim.e2));
        legend(ax,'Location','north');
    case 'c'
        [~,lines] = simC.steering_response(sim.t,sim.u,ax,sim.switchTimes);
        bounds=[min(sim.u(:)),max(sim.u(:))];
        limits = bounds + [-0.24,0.10]*max(diff(bounds),1e-3);
        ylim(ax,include_data_bounds(limits,sim.u));
        legend(ax,'Location','northeast');
end
assert(numel(lines) == 4,'Case3:PlotControllers', ...
    'Each Figure 12 panel must include PID, BL-SMC, SMLC, and RSMLC.');

% Retain the typography of the manuscript response panels.
key = legend(ax);
components = [ax; key];
if letter == 'a'
    components = [components; findall(fig,'Type','axes','Tag','Case3RoadSwitchInset')];
end
scale = (paperWidth*96*0.873) / (567.2*0.890456);
fonts = findall(components,'-property','FontSize');
sizes = get(fonts,'FontSize');
set(fonts,{'FontSize'},cellfun(@(sizePt) max(5.5,scale*sizePt), ...
    sizes,'UniformOutput',false));
strokes = findall(components,'-property','LineWidth');
widths = get(strokes,'LineWidth');
set(strokes,{'LineWidth'},cellfun(@(widthPt) scale*widthPt, ...
    widths,'UniformOutput',false));
if isprop(key,'ItemTokenSize')
    key.ItemTokenSize = scale*key.ItemTokenSize;
end
simC.annotate_road_intervals(ax,sim.t,sim.switchTimes);
annotation(fig,'textbox',origin + [0.115,0.046,0.873,0.081].*proportions, ...
    'String',['(',letter,')'],'FontName','Times New Roman','FontSize',7.5, ...
    'EdgeColor','none','HorizontalAlignment','center', ...
    'VerticalAlignment','middle','Margin',0);
end

function limits = plot_limits(options,name,fallback)
limits = fallback;
if isfield(options,name) && ~isempty(options.(name))
    limits = options.(name);
    validateattributes(limits,{'numeric'},{'real','finite','numel',2,'increasing'});
end
end

function limits = include_data_bounds(limits,samples)
padding = 0.015*diff(limits);
limits = [min(limits(1),min(samples(:))-padding), ...
          max(limits(2),max(samples(:))+padding)];
end
