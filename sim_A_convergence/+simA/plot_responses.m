function fig = plot_responses(sim,metrics)
%PLOT_RESPONSES Figure 7: states and applied steering over the first 5 s.
% All settling markers use the complete 10 s record, as in Section 5.1.
fig = figure('Visible','off','Color','white','Units','inches', ...
    'Position',[1,1,5.0,8.4],'PaperPositionMode','auto');
layout = tiledlayout(fig,4,1,'TileSpacing','compact','Padding','compact');
data = {sim.s,sim.e1,sim.e2,sim.u};
labels = {'Sliding variable (m/s)','Lateral error (m)', ...
    'Yaw error (rad)','Steering input (rad)'};
names = {'(a)','(b)','(c)','(d)'};
for panel = 1:4
    ax = nexttile(layout);
    plot(ax,sim.t,data{panel}(1,:),'-.b','LineWidth',1.3);
    hold(ax,'on');
    plot(ax,sim.t,data{panel}(2,:),'-r','LineWidth',1.3);
    box(ax,'on'); xlim(ax,[0,5]);
    xlabel(ax,'Time (s)'); ylabel(ax,labels{panel});
    title(ax,names{panel});
    legend(ax,{'SMLC','RSMLC'},'Location','northeast','AutoUpdate','off');
    if panel <= 2
        if panel == 1
            times = metrics.SlidingSettling_s([2,1]);
            markerLabels = {'t_{s1}','t_{s2}'};
        else
            times = metrics.LateralSettling_s([2,1]);
            markerLabels = {'t_1','t_2'};
        end
        colors = {'r','b'};
        yl = ylim(ax);
        for index = 1:2
            xline(ax,times(index),'--','Color',colors{index}, ...
                'HandleVisibility','off','LineWidth',0.9);
            text(ax,times(index)+0.025,yl(2)-0.08*diff(yl), ...
                markerLabels{index},'Color',colors{index}, ...
                'VerticalAlignment','top','Clipping','on');
        end
    end
end
set(findall(fig,'-property','FontName'),'FontName','Times New Roman');
end
