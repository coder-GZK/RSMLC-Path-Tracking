function [figureHandle, statistics] = residual_energy(trial, epsBound, visibility, layout)
% Plot Figure 6 from the Section 5.1 sampled RSMLC trajectory.
% An empty epsBound rounds up the peak |s| after band entry in steps of 1e-5.
if nargin < 2
    epsBound = [];
end
if nargin < 3
    visibility = get(groot,'DefaultFigureVisible');
end
if nargin < 4
    layout = 'horizontal';
end
layout = validatestring(layout,{'stacked','horizontal','single-column-horizontal'});
h = trial.t(1);
if isfield(trial,'b0') && ~isempty(trial.b0)
    b0 = trial.b0;
else
    b0 = .99*trial.b;
end
eta1 = trial.params(7);
eta2 = trial.params(8);
assert(isscalar(b0) && isfinite(b0) && b0 > 0 && b0 <= trial.b, ...
    'ResidualEnergy:InputGainBound','Require 0 < b0 <= b.');
assert(eta2 >= eta1 && eta1 > 0, ...
    'ResidualEnergy:GainOrdering','Require eta2 >= eta1 > 0.');
% Coupled gain conditions (26)--(27); no upper input-gain bound is used.
rhoMax = min(b0*(eta1+eta2)-1, 1+b0*(eta2-eta1));
assert(rhoMax > 0,'ResidualEnergy:ResidualMargin','The gains have no positive residual margin.');

crossing = abs(trial.sPrev) < trial.epsS & abs(trial.s) >= trial.epsS;
eligible = crossing & abs(trial.q) > 1e-12;
eventTime = trial.t(eligible);
ratio = (trial.G(eligible) - trial.q(eligible))./abs(trial.q(eligible));
eventPasses = nnz(ratio <= rhoMax);
eventRate = NaN;
if ~isempty(ratio)
    eventRate = 100*eventPasses/numel(ratio);
end

t = [0, trial.t];
duration = t(end);
energy = 0.5*[trial.sPrev(1), trial.s].^2;
firstBand = find(abs(trial.s) < trial.epsS, 1);
postBandPeak = NaN;
if ~isempty(firstBand) && firstBand < numel(trial.s)
    postBandPeak = max(abs(trial.s(firstBand+1:end)));
end
if isempty(epsBound)
    roundingStep = 1e-5;
    epsBound = NaN;
    if isfinite(postBandPeak)
        epsBound = roundingStep*max(1,ceil(postBandPeak/roundingStep));
    end
end
caseLabel = sprintf('V_x = %g m/s, eta_1 = %g, eta_2 = %g', trial.params(1),eta1,eta2);
window = round(1/h);
windowEnd = (window+1):numel(energy);
envelope = max(0.8*energy(windowEnd-window), 0.5*epsBound^2);
if ~isfinite(epsBound)
    envelope(:) = NaN;
end
windowPasses = nnz(energy(windowEnd) <= envelope);
windowRate = NaN;
if ~isempty(windowEnd) && isfinite(epsBound)
    windowRate = 100*windowPasses/numel(windowEnd);
end
deadzoneEnergy = 0.5*trial.epsS^2;

fprintf('\nFigure 6 uses %s (eps_s = %.1e).\n', caseLabel, trial.epsS);
fprintf('(a) Satisfaction rate: %d/%d (%.2f%%); rho_max = %.12g.\n', ...
    eventPasses, numel(ratio), eventRate, rhoMax);
updateTime = 't_{k+1}';
if trial.gateUsesCurrentS
    updateTime = 't_k';
end
fprintf('    %d threshold crossings; plotted r_k at crossing t_k. The update is enabled at %s.\n', ...
    nnz(crossing), updateTime);
if ~isempty(ratio)
    fprintf('    Event residual min %.12g; max %.12g.\n', min(ratio), max(ratio));
end
fprintf('(b) Envelope satisfaction rate: %d/%d (%.2f%%).\n', ...
    windowPasses, numel(windowEnd), windowRate);
fprintf('    Post-entry peak |s| = %.12g, eps_s_bound = %.8g, envelope floor = %.8g, deadzone energy = %.8g.\n', ...
    postBandPeak, epsBound, 0.5*epsBound^2, deadzoneEnergy);
firstViolation = find(energy(windowEnd) > envelope,1);
if ~isempty(firstViolation)
    fprintf('    First failed window ends at %.3f s. Peak V/V_env = %.12g.\n', ...
        t(windowEnd(firstViolation)), max(energy(windowEnd)./envelope));
end
statistics = struct('rhoMax',rhoMax,'b0',b0,'eta1',eta1,'eta2',eta2, ...
    'residualCondition',29,'gainConditions',[26,27], ...
    'eventTimes',eventTime,'eventRatios',ratio, ...
    'crossingCount',nnz(crossing),'eventPasses',eventPasses,'eventCount',numel(ratio), ...
    'eventRate',eventRate,'epsS',trial.epsS,'epsBound',epsBound, ...
    'postEntryMaxS',postBandPeak,'windowPasses',windowPasses, ...
    'windowCount',numel(windowEnd),'windowRate',windowRate);
active = abs(trial.s) >= trial.epsS & abs(trial.q) > 1e-12;
allRatios = (trial.G-trial.q)./abs(trial.q);
statistics.activeTimes = trial.t(active);
statistics.activeRatios = allRatios(active);
statistics.maxReactivationRatio = max(ratio);
statistics.maxSteadyRatio = max(allRatios(active & trial.t >= 1));
spikes = active & allRatios > 1.2;
statistics.initialSpikeInterval_s = [min(trial.t(spikes)), max(trial.t(spikes))];

font = 'Times New Roman';
blue = [0.065,0.315,0.650];
red = [0.780,0.160,0.165];
green = [0.925,0.957,0.931];
black = [0.13,0.13,0.13];
markerSize = 12;
tickCount = 6;
energyTicks = 10.^(-12:2:0);
switch layout
    case {'horizontal','single-column-horizontal'}
        % Wide two-panel artwork, with the 960:340 publication aspect ratio.
        paperSize = (174/25.4)*[1,340/960];
        residualPosition = [];
        energyPosition = [];
        markerSize = 8;
    otherwise
        paperSize = [3.55,4.65];
        residualPosition = [0.17,0.58,0.795,0.38];
        energyPosition = [0.17,0.105,0.795,0.38];
end
figureHandle = figure('Visible','off','Units','inches','Position',[2,2,paperSize], ...
    'Color','white','InvertHardcopy','off','PaperUnits','inches','PaperSize',paperSize, ...
    'PaperPositionMode','manual','PaperPosition',[0,0,paperSize], ...
    'Renderer','painters', ...
    'Name','Figure 6 - RSMLC verification','NumberTitle','off','Tag','SimulationAResidualEnergy');
page = axes(figureHandle,'Position',[0,0,1,1],'Visible','off', ...
    'XLim',[0,1],'YLim',[0,1]);
patch(page,[0,1,1,0],[0,0,1,1],'white','EdgeColor','none');
if strcmp(layout,'stacked')
    axesParent = figureHandle;
else
    axesParent = tiledlayout(figureHandle,1,2,'TileSpacing','compact','Padding','compact');
    axesParent.OuterPosition = [0,0.09,1,0.91];
end
rhoLabel = ['{\it ',char(961),'}_{max}'];

axA = paperAxes(axesParent,residualPosition,font,duration,tickCount);
set(axA,'Tag','ResidualRatioAxes');
yBottom = min(-0.25,0.25*floor((min([0,ratio])-0.08)/0.25));
ySpan = max([rhoMax,ratio])-yBottom;
yTop = max([rhoMax,ratio])+max(0.55,0.30*ySpan);
patch(axA,[0,duration,duration,0],[yBottom,yBottom,rhoMax,rhoMax],green, ...
    'EdgeColor','none','HandleVisibility','off');
scatter(axA,eventTime,ratio,markerSize,blue,'filled');
plot(axA,[0,duration],[rhoMax,rhoMax],'--','Color',red,'LineWidth',1.1);
% The selected residual margin is a plotting reference, not a controller gain.
selectedRho = 1.2;
plot(axA,[0,duration],[selectedRho,selectedRho],':', ...
    'Color',[0.45,0.45,0.45],'LineWidth',1.1);
ylim(axA,[yBottom,yTop]);
ylabel(axA,'Residual ratio {\itr}_k','Interpreter','tex', ...
    'FontName',font,'FontWeight','normal','FontSize',11);
text(axA,0.97,0.94,sprintf('%s = %.4f',rhoLabel,rhoMax), ...
    'Units','normalized','HorizontalAlignment','right','VerticalAlignment','top', ...
    'FontName',font,'FontSize',11,'FontWeight','normal','Color',red,'Interpreter','tex');
text(axA,0.97,0.66,sprintf('%s = %.2f',['{\it ',char(961),'}'],selectedRho), ...
    'Units','normalized','HorizontalAlignment','right','VerticalAlignment','top', ...
    'FontName',font,'FontSize',11,'Color',[0.35,0.35,0.35],'Interpreter','tex');
addPanelLetter(axA,'(a)',font);

axB = paperAxes(axesParent,energyPosition,font,duration,tickCount);
set(axB,'Tag','EnergyEnvelopeAxes');
actual = semilogy(axB,t,max(energy,1e-16),'-','Color',blue,'LineWidth',0.85);
bound = semilogy(axB,t(windowEnd),envelope,'--','Color',red,'LineWidth',1.15);
deadzone = semilogy(axB,[0,duration],[deadzoneEnergy,deadzoneEnergy],'-.', ...
    'Color',black,'LineWidth',0.8);
set(axB,'YScale','log','YLim',[1e-12,10],'YTick',energyTicks, ...
    'YGrid','on','YMinorGrid','off','YMinorTick','off','GridAlpha',0.11);
ylabel(axB,'Lyapunov energy {\itV(t)}','Interpreter','tex', ...
    'FontName',font,'FontWeight','normal','FontSize',11);
energyLegend = legend(axB,[actual,bound,deadzone], ...
    {'Actual energy','1 s envelope','Deadzone'}, ...
    'Location','northeast','NumColumns',1,'FontName',font, ...
    'FontSize',10,'FontWeight','normal','Color','none','Box','off','AutoUpdate','off');
set(energyLegend,'ItemTokenSize',[18,9]);
addPanelLetter(axB,'(b)',font);
set(figureHandle,'Visible',visibility);
end

function ax = paperAxes(parent,position,font,duration,tickCount)
if isa(parent,'matlab.graphics.layout.TiledChartLayout')
    ax = nexttile(parent);
else
    ax = axes(parent,'Units','normalized','Position',position);
end
set(ax,'Color','white', ...
    'FontName',font,'FontSize',11,'FontWeight','normal','LineWidth',1, ...
    'Box','on','Layer','top','XColor','black','YColor','black','TickDir','in', ...
    'XLim',[0,duration],'XTick',linspace(0,duration,tickCount));
hold(ax,'on');
xlabel(ax,'Time (s)','FontName',font,'FontWeight','normal','FontSize',11);
end

function addPanelLetter(ax,letter,font)
text(ax,0.5,-0.26,letter,'Units','normalized','HorizontalAlignment','center', ...
    'VerticalAlignment','top','FontName',font,'FontSize',11,'FontWeight','normal', ...
    'Clipping','off','Tag','Case1PanelLetter');
end
