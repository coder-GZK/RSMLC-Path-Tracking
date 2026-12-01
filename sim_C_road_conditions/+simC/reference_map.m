function reference_map(x, y)
%REFERENCE_MAP Global reference trajectory in metres.
fig = figure('InvertHardcopy','off','Color',[1 1 1]);
ax = axes('Parent',fig);
plot(x,y,'DisplayName','Desired','Parent',ax,'LineWidth',1.5, ...
    'Color',[0 0 1]);
ylabel(ax,'Global Y (m)','FontWeight','bold','FontSize',8, ...
    'FontName','Times New Roman');
xlabel(ax,'Global X (m)','FontWeight','bold','FontSize',8, ...
    'FontName','Times New Roman');
box(ax,'on');
hold(ax,'off');
set(ax,'FontName','Times New Roman','FontWeight','bold');
set(fig,'Position',[589,393.8,264,163.2]);
end
