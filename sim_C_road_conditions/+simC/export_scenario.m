function export_scenario(sim,outputBase)
%EXPORT_SCENARIO Figure 11: connected-arc trajectory and road curvature.
paper=[84,30.78]/25.4;
fig=figure('Visible','off','Color','white','InvertHardcopy','off', ...
 'Units','inches','Position',[.5,.5,paper],'PaperUnits','inches', ...
 'PaperSize',paper,'PaperPositionMode','manual','PaperPosition',[0,0,paper]);
cleanup=onCleanup(@() close(fig));
page=axes('Parent',fig,'Position',[0,0,1,1], ...
 'XLim',[0,1],'YLim',[0,1],'Visible','off','HandleVisibility','off');
patch(page,[0,1,1,0],[0,0,1,1],'white','EdgeColor','none');
pathPosition=[.087,.325,.382,.622];curvePosition=[.599,.325,.382,.622];
oldVisible=get(groot,'DefaultFigureVisible');set(groot,'DefaultFigureVisible','off');
restore=onCleanup(@() set(groot,'DefaultFigureVisible',oldVisible));
% Copy the reference-path axes into the manuscript two-panel layout.
simC.reference_map(sim.xRef,sim.yRef);mapFigure=gcf;
closeMap=onCleanup(@() close(mapFigure));
sourceAxes=findall(mapFigure,'Type','axes');assert(numel(sourceAxes)==1);
sourceLines=findall(sourceAxes,'Type','line');assert(numel(sourceLines)==1);
assert(isequal(sourceLines.XData,sim.xRef)&&isequal(sourceLines.YData,sim.yRef));
pathAxes=copyobj(sourceAxes,fig);set(pathAxes,'Units','normalized','Position',pathPosition);
legend(pathAxes,'off');
set(pathAxes,'FontSize',5.5);
xlabel(pathAxes,'Global X (m)','FontSize',6,'FontWeight','bold');
ylabel(pathAxes,'Global Y (m)','FontSize',6,'FontWeight','bold');
panel_label(fig,pathPosition,'(a)');
curveAxes=axes('Parent',fig,'Position',curvePosition);
plot(curveAxes,sim.t,sim.kappa,'Color',[0,0,1],'LineWidth',1.05);
padding=max(.20*max(abs(sim.kappa)),.0025);
ylim(curveAxes,[-1,1]*(max(abs(sim.kappa))+padding));
yticks(curveAxes,[-.01,0,.01]);curveAxes.YAxis.Exponent=0;ytickformat(curveAxes,'%g');
xlim(curveAxes,[sim.t(1),sim.t(end)]);xticks(curveAxes,0:5:30);
set(curveAxes,'Color','white','Box','on','Layer','top','LineWidth',.5, ...
 'TickDir','in','FontName','Times New Roman','FontSize',5.5,'FontWeight','bold');
xlabel(curveAxes,'Time (s)','FontSize',6,'FontWeight','bold');
ylabel(curveAxes,'Road curvature (1/m)','FontSize',6,'FontWeight','bold');
panel_label(fig,curvePosition,'(b)');
assert(isempty(findall(fig,'Type','legend')));
export_publication_figure(fig,outputBase,600);
end

function panel_label(fig,position,label)
annotation(fig,'textbox',[position(1),.015,position(3),.11],'String',label, ...
 'FontName','Times New Roman','FontSize',8,'EdgeColor','none', ...
 'HorizontalAlignment','center','VerticalAlignment','middle','Margin',0);
end
