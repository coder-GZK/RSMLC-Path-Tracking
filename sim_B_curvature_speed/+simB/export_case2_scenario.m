function export_case2_scenario(sim, outputBase)
%EXPORT_CASE2_SCENARIO Export the common Simulation B path and curvature.
% Use the same reference samples as the numerical simulation (Figure 8).
assert(sim.speed == 10 && sim.dt == 0.001, ...
    'The manuscript scenario panel uses the 10 m/s Simulation B grid.');
assert(all(sim.kappa(1:sim.switchIndex-1) == 1/100) && ...
    all(sim.kappa(sim.switchIndex:end) == -1/50), ...
    'Unexpected Simulation B curvature sequence.');
paper = [84, 30.78] / 25.4;
fig = figure('Visible','off','Color','white','InvertHardcopy','off', ...
    'Units','inches','Position',[0.5,0.5,paper], ...
    'PaperUnits','inches','PaperSize',paper, ...
    'PaperPositionMode','manual','PaperPosition',[0,0,paper]);
cleanup = onCleanup(@() close(fig));
page = axes('Parent',fig,'Position',[0,0,1,1], ...
    'XLim',[0,1],'YLim',[0,1],'Visible','off','HandleVisibility','off');
patch(page,[0,1,1,0],[0,0,1,1],'white','EdgeColor','none');

pathPosition = [0.075,0.315,0.394,0.66];
curvePosition = [0.599,0.315,0.382,0.66];
pathAxes = axes('Parent',fig,'Position',pathPosition);
plot(pathAxes,sim.xRef + 30,sim.yRef,'Color',[0,0,1],'LineWidth',1.05);
format_axes(pathAxes);
xlim(pathAxes,[-200,200]); xticks(pathAxes,-200:100:200);
ylim(pathAxes,[-100,50]); yticks(pathAxes,-100:50:50);
xlabel(pathAxes,'Global X (m)','FontSize',6,'FontWeight','bold');
ylabel(pathAxes,'Global Y (m)','FontSize',6,'FontWeight','bold');
panel_label(fig,pathPosition,'(a)');

curveAxes = axes('Parent',fig,'Position',curvePosition);
plot(curveAxes,sim.t,sim.kappa,'Color',[0,0,1],'LineWidth',1.05);
format_axes(curveAxes);
xlim(curveAxes,[sim.t(1),sim.t(end)]); xticks(curveAxes,0:20:sim.t(end));
ylim(curveAxes,[-0.025,0.015]); yticks(curveAxes,-0.02:0.01:0.01);
curveAxes.YAxis.Exponent = 0;
ytickformat(curveAxes,'%g');
xlabel(curveAxes,'Time(s)','FontSize',6,'FontWeight','bold');
ylabel(curveAxes,'road curvature (1/m)','FontSize',6,'FontWeight','bold');
panel_label(fig,curvePosition,'(b)');

export_publication_figure(fig,outputBase,600);
end

function format_axes(ax)
set(ax,'Color','white','Box','on','Layer','top','LineWidth',0.5, ...
    'TickDir','in','FontName','Times New Roman','FontSize',5.5, ...
    'FontWeight','bold');
grid(ax,'off');
end

function panel_label(fig,position,label)
annotation(fig,'textbox',[position(1),0.015,position(3),0.11], ...
    'String',label,'FontName','Times New Roman','FontSize',8, ...
    'EdgeColor','none','HorizontalAlignment','center', ...
    'VerticalAlignment','middle','Margin',0);
end
