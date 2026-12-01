function [fig,statistics] = plot_gain_regions()
%PLOT_GAIN_REGIONS Figure 5: Section 5.1 continuous-time sufficient sets.
% Shading shows the closure. Dashed edges and open circles identify strict
% boundaries and unattained infima; stars identify the implemented gains.
selected = [0.0065,0.0085];
b = 2*80000/980;
bounds = [0.99*b,1.01*b;100,2*95000/900];
budgets = {[0.002,0.5,1.2],[0.002,0.49]};
fig = figure('Visible','off','Color','white','Units','inches', ...
    'Position',[1,1,8.2,4.0],'PaperPositionMode','auto');
colors = [0.60,0.79,0.91;0.30,0.58,0.78;0.11,0.35,0.61];
statistics = struct;
for panel = 1:2
    b0 = bounds(panel,1); b1 = bounds(panel,2);
    rho = budgets{panel};
    oldMinimum = 1/(b0*1000);
    oldMaximum = (1-0.002)/b1;
    oldEta2 = (1+0.001)/b0;
    ax = axes(fig,'Position',[0.09+0.49*(panel-1),0.30,0.36,0.61]);
    hold(ax,'on'); box(ax,'on');
    x = unique([linspace(0,0.018,2401),1/b0,oldMinimum,oldMaximum]);
    coneHandles = gobjects(numel(rho),1);
    infima = zeros(numel(rho),2);
    legendLabels = cell(1,numel(rho)+2);
    for index = 1:numel(rho)
        lower = max(x,rho(index)/b0+abs(x-1/b0));
        inside = lower <= 0.025;
        coneHandles(index) = patch(ax, ...
            [x(inside),fliplr(x(inside))], ...
            [lower(inside),0.025*ones(1,nnz(inside))],colors(index,:), ...
            'EdgeColor','none','FaceAlpha',0.45);
        plot(ax,x,lower,'--','Color',colors(index,:),'LineWidth',1.1, ...
            'HandleVisibility','off');
        if rho(index) <= 1
            infima(index,:) = (1+rho(index))/(2*b0)*[1,1];
        else
            infima(index,:) = [1/b0,rho(index)/b0];
        end
        plot(ax,infima(index,1),infima(index,2),'o', ...
            'MarkerFaceColor','white','MarkerEdgeColor',colors(index,:), ...
            'LineWidth',1.2,'MarkerSize',5,'HandleVisibility','off');
        legendLabels{index+1} = sprintf('RSMLC (\\rho=%.3g)',rho(index));
    end
    oldHandle = patch(ax,[oldMinimum,oldMaximum,oldMaximum,oldMinimum], ...
        [oldEta2,oldEta2,0.025,0.025],[0.50,0.50,0.50], ...
        'FaceAlpha',0.40,'EdgeColor','none');
    plot(ax,[oldMinimum,oldMinimum,oldMaximum,oldMaximum], ...
        [0.025,oldEta2,oldEta2,0.025],'--','Color',[0.3,0.3,0.3], ...
        'LineWidth',1,'HandleVisibility','off');
    selectedHandle = plot(ax,selected(1),selected(2),'p', ...
        'MarkerFaceColor',[0.8,0.1,0.12],'MarkerEdgeColor','white','MarkerSize',11);
    xlim(ax,[0,0.018]); ylim(ax,[0,0.025]);
    xticks(ax,0:0.006:0.018); yticks(ax,0:0.005:0.025);
    ax.XAxis.Exponent = 0; ax.YAxis.Exponent = 0;
    xtickformat(ax,'%.3f'); ytickformat(ax,'%.3f');
    xlabel(ax,'Learning gain \eta_1'); ylabel(ax,'Learning gain \eta_2');
    if panel == 1
        title(ax,'(a) Nominal input-gain interval');
    else
        title(ax,'(b) Wide input-gain interval');
    end
    rhoMaximum = min(b0*sum(selected)-1,1+b0*diff(selected));
    text(ax,0.0006,0.0235,sprintf('b_0=%.2f, b_1=%.2f\n\\rho_{max}=%.3f (CT)', ...
        b0,b1,rhoMaximum),'VerticalAlignment','top','FontSize',8.5);
    legendLabels{1} = 'SMLC box (\rho_m=0.002)';
    legendLabels{end} = 'Selected gains';
    leg = legend(ax,[oldHandle;coneHandles;selectedHandle],legendLabels, ...
        'Box','off','FontSize',8.5,'NumColumns',1,'AutoUpdate','off', ...
        'Units','normalized','Position',[0.10+0.49*(panel-1),0.015,0.35,0.19]);
    set(leg,'ItemTokenSize',[15,8]);
    stats = struct('b0',b0,'b1',b1,'selectedGains',selected, ...
        'rho',rho,'rhoMax',rhoMaximum,'oldEta1Min',oldMinimum, ...
        'oldEta1Max',oldMaximum,'oldEta2Min',oldEta2,'infima',infima);
    if panel == 1
        statistics.nominal = stats;
    else
        statistics.wide = stats;
    end
end
set(findall(fig,'-property','FontName'),'FontName','Times New Roman');
end
