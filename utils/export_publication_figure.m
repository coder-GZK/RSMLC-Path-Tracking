function export_publication_figure(figureHandle, outputBase, resolution)
% Export a white-background PNG and an embedded-font vector PDF.
% The writable FOP cache is needed by exportgraphics in MATLAB R2020b.
if nargin < 3
    resolution = 600;
end
assert(isgraphics(figureHandle,'figure'));
% Publication files must not include interactive data-cursor annotations.
previousVisibility = get(figureHandle,'Visible');
previousUnits = get(figureHandle,'Units');
previousPosition = get(figureHandle,'Position');
set(figureHandle,'Visible','off');
restoreVisibility = onCleanup(@() restoreWindowVisibility( ...
    figureHandle,previousVisibility,previousUnits,previousPosition));
% Match the export canvas to its physical paper size, then restore the UI.
previousPaperUnits = get(figureHandle,'PaperUnits');
set(figureHandle,'PaperUnits','inches');
publicationBox = get(figureHandle,'PaperPosition');
set(figureHandle,'PaperUnits',previousPaperUnits,'Units','inches');
publicationPosition = get(figureHandle,'Position');
publicationPosition(3:4) = publicationBox(3:4);
set(figureHandle,'Position',publicationPosition);
cursorManager = datacursormode(figureHandle);
set(cursorManager,'Enable','off');
if ismethod(cursorManager,'removeAllDataCursors')
    removeAllDataCursors(cursorManager);
end
delete(findall(figureHandle,'Type','datatip'));
objects = findall(figureHandle);
for k = 1:numel(objects)
    if isgraphics(objects(k)) && isa(objects(k),'matlab.graphics.datatip.DataTip')
        delete(objects(k));
    end
end
set(figureHandle,'Color','white','InvertHardcopy','off');
set(findall(figureHandle,'-property','FontName'),'FontName','Times New Roman');
% TeX Greek commands otherwise select MATLAB's Computer Modern math font.
stringObjects = findall(figureHandle,'-property','String');
for k = 1:numel(stringObjects)
    label = get(stringObjects(k),'String');
    if ischar(label) || isstring(label) || iscellstr(label)
        label = strrep(label,'\eta',['{\it ',char(951),'}']);
        label = strrep(label,'\rho',['{\it ',char(961),'}']);
        label = strrep(label,'\mu',['{\it ',char(956),'}']);
        set(stringObjects(k),'String',label);
    end
end

drawnow;
pngFile = [outputBase,'.png'];
pdfFile = [outputBase,'.pdf'];
print(figureHandle,pngFile,'-dpng',sprintf('-r%d',resolution),'-opengl');

cacheRoot = tempname;
assert(mkdir(cacheRoot));
fontCacheDirectory = fullfile(cacheRoot,'.fop');
assert(mkdir(fontCacheDirectory));
javaRootBeforeExport = char(java.lang.System.getProperty('user.home'));
java.lang.System.setProperty('user.home',cacheRoot);
restoreCache = onCleanup(@() restoreFontCache( ...
    javaRootBeforeExport,cacheRoot,fontCacheDirectory));
exportgraphics(figureHandle,pdfFile,'ContentType','vector', ...
    'Resolution',resolution,'BackgroundColor','white');

pdfInfo = dir(pdfFile);
assert(~isempty(pdfInfo) && pdfInfo.bytes > 1024, ...
    'PublicationExport:InvalidPDF','PDF export is missing or incomplete.');
pdfStream = fopen(pdfFile,'rb');
assert(pdfStream >= 0);
closeStream = onCleanup(@() fclose(pdfStream));
assert(strcmp(char(fread(pdfStream,5,'*char').'),'%PDF-'), ...
    'PublicationExport:InvalidPDF','The exported file is not a PDF.');
pngInfo = imfinfo(pngFile);
fprintf('PNG: %s (%d x %d px, %d dpi)\n', ...
    pngFile,pngInfo.Width,pngInfo.Height,resolution);
fprintf('PDF: %s (vector, embedded fonts)\n',pdfFile);
end

function restoreFontCache(previousRoot,cacheRoot,fontCacheDirectory)
java.lang.System.setProperty('user.home',previousRoot);
cacheFile = fullfile(fontCacheDirectory,'fop-fonts.cache');
if isfile(cacheFile)
    delete(cacheFile);
end
if isfolder(fontCacheDirectory) && numel(dir(fontCacheDirectory)) == 2
    rmdir(fontCacheDirectory);
end
if isfolder(cacheRoot) && numel(dir(cacheRoot)) == 2
    rmdir(cacheRoot);
end
end

function restoreWindowVisibility(figureHandle,visibility,units,position)
if isgraphics(figureHandle,'figure')
    set(figureHandle,'Units',units,'Position',position,'Visible',visibility);
end
end
