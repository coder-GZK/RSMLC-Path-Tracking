function annotate_road_intervals(ax, t, switchTimes)
%ANNOTATE_ROAD_INTERVALS Label dry, wet, and ice-snow intervals.
if numel(switchTimes) ~= 2 || isempty(t)
    return;
end
boundaries = [t(1), sort(switchTimes(:).'), t(end)];
if any(diff(boundaries) <= 0) || ...
        boundaries(1) < ax.XLim(1) || boundaries(end) > ax.XLim(2)
    return;
end

fig = ancestor(ax,'figure');
p = hgconvertunits(fig,ax.Position,ax.Units,'normalized',fig);
edges = p(1) + (boundaries-ax.XLim(1))*p(3)/diff(ax.XLim);
bandY = p(2) + 0.075*p(4);
textHeight = 0.095*p(4);
gap = 0.007*p(3);
names = {'Dry 0-10 s','Wet 10-20 s','Ice-Snow 20-30 s'};
headSize = 0.48*ax.FontSize;
arrowColor = [0.18,0.18,0.18];
for j = 1:numel(names)
    center = mean(edges(j:j+1));
    halfTextWidth = 0.34*diff(edges(j:j+1));
    textEdges = center + [-halfTextWidth,halfTextWidth];
    draw_arrow([textEdges(1),edges(j)+gap]);
    draw_arrow([textEdges(2),edges(j+1)-gap]);
    annotation(fig,'textbox',[textEdges(1),bandY-textHeight/2,2*halfTextWidth,textHeight], ...
        'String',names{j},'FontName','Times New Roman','FontSize',ax.FontSize, ...
        'Interpreter','none','HorizontalAlignment','center', ...
        'VerticalAlignment','middle','EdgeColor','none','Margin',0, ...
        'FitBoxToText','off','Tag','Case3RoadInterval');
end

% A southeast key belongs above the road labels and below the traces.
drawnow;
key = legend(ax);
if strcmp(key.Location,'southeast')
    legendPosition = hgconvertunits(fig,key.Position,key.Units,'normalized',fig);
    minimumBottom = bandY + textHeight/2 + 0.058*p(4);
    if legendPosition(2) < minimumBottom
        key.Units = 'normalized';
        legendPosition(2) = minimumBottom;
        key.Position = legendPosition;
    end
end

    function draw_arrow(x)
        annotation(fig,'arrow',x,[bandY,bandY],'Color',arrowColor, ...
            'LineWidth',0.5,'HeadLength',headSize,'HeadWidth',headSize, ...
            'Tag','Case3RoadInterval');
    end
end
