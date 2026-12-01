function export_figure(fig,outputBase)
%EXPORT_FIGURE Match the PDF canvas and 300 dpi PNG to the figure size.
previousUnits = get(fig,'Units');
set(fig,'Units','inches');
figurePosition = get(fig,'Position');
paperSize = figurePosition(3:4);
set(fig,'Units',previousUnits,'PaperUnits','inches','PaperSize',paperSize, ...
    'PaperPositionMode','manual','PaperPosition',[0,0,paperSize]);
export_publication_figure(fig,outputBase,300);
end
