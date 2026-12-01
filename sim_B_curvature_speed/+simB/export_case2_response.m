function export_case2_response(t, e1, e2, u, outputBase, switchTime)
% Export the three response panels for compiled Figures 9 and 10.
if nargin < 6
    switchTime = [];
end

paper = [84,121] / 25.4;
fig = figure('Visible','off','Color','white','InvertHardcopy','off', ...
    'Units','inches','Position',[0.5,0.5,paper], ...
    'PaperUnits','inches','PaperSize',paper, ...
    'PaperPositionMode','manual','PaperPosition',[0,0,paper]);
closeFigure = onCleanup(@() close(fig));
% Include the white page so the vector and raster exports share the margins.
page = axes('Parent',fig,'Position',[0,0,1,1], ...
    'XLim',[0,1],'YLim',[0,1],'Visible','off','HandleVisibility','off');
patch(page,[0,1,1,0],[0,0,1,1],'white','EdgeColor','none');

drawPanel = {@simB.lateral_e1,@simB.yawerror_e2,@simB.control_input_u};
responses = {e1,e2,u};
panelLetters = {'(a)','(b)','(c)'};
for k = 1:3
    pos = [0.115,0.084+(3-k)*0.333,0.873,0.233];
    ax = axes('Parent',fig,'Position',pos);
    [~,~,inset] = drawPanel{k}(t,responses{k},ax,switchTime);
    if k == 1 && ~isempty(inset)
        inset.Position(2) = inset.Position(2)-0.005;
    end
end

% Scale typography and line widths to the physical publication width.
scale = (paper(1)*96*0.873) / (567.2*0.890456);
fonts = findall(fig,'-property','FontSize');
sizes = get(fonts,'FontSize');
set(fonts,{'FontSize'},cellfun(@(sizePt) max(5.5,scale*sizePt), ...
    sizes,'UniformOutput',false));
strokes = findall(fig,'-property','LineWidth');
widths = get(strokes,'LineWidth');
set(strokes,{'LineWidth'},cellfun(@(widthPt) scale*widthPt, ...
    widths,'UniformOutput',false));
legends = findall(fig,'Type','legend');
for k = 1:numel(legends)
    if isprop(legends(k),'ItemTokenSize')
        legends(k).ItemTokenSize = scale*legends(k).ItemTokenSize;
    end
end
drawnow;
for k = 1:numel(legends)
    legends(k).Units = 'normalized';
    legends(k).Position(2) = legends(k).Position(2)+0.006;
end
arrows = findall(fig,'Tag','Case2SwitchArrow');
for k = 1:numel(arrows)
    arrows(k).HeadWidth = scale*arrows(k).HeadWidth;
    arrows(k).HeadLength = scale*arrows(k).HeadLength;
end

for k = 1:3
    labelY = 0.016+(3-k)*0.333;
    annotation(fig,'textbox',[0.115,labelY,0.873,0.032], ...
        'String',panelLetters{k},'FontName','Times New Roman','FontSize',7.5, ...
        'EdgeColor','none','HorizontalAlignment','center', ...
        'VerticalAlignment','middle','Margin',0);
end

% Export both vector PDF and raster PNG files.
export_publication_figure(fig,outputBase,600);
end
