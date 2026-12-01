function fig = plot_scenario(sim)
%PLOT_SCENARIO Figure 4: circular reference path and constant curvature.
fig = figure('Visible','off','Color','white','Units','inches', ...
    'Position',[1,1,6.8,3.2],'PaperPositionMode','auto');
layout = tiledlayout(fig,1,2,'TileSpacing','compact','Padding','compact');
theta = pi/2 + (sim.speed/sim.radius)*(sim.t-sim.duration/2);
ax = nexttile(layout);
plot(ax,200-sim.radius*cos(theta),sim.radius*sin(theta),'k','LineWidth',1.3);
axis(ax,'equal'); box(ax,'on');
xlabel(ax,'X (m)'); ylabel(ax,'Y (m)'); title(ax,'(a) Reference trajectory');
ax = nexttile(layout);
plot(ax,sim.t,ones(size(sim.t))/sim.radius,'k','LineWidth',1.3);
xlim(ax,[0,sim.duration]); ylim(ax,[0,0.015]); box(ax,'on');
xlabel(ax,'Time (s)'); ylabel(ax,'Curvature (m^{-1})'); title(ax,'(b) Road curvature');
set(findall(fig,'-property','FontName'),'FontName','Times New Roman');
end
