%% CMIP6 SeniorMIP Pacific abyssal OHC decomposition
clc
%% ---------------------- 1. Data ----------------------
scenarios = {'SSP5-8.5', 'SSP2-4.5', 'SSP1-2.6'};
components = {'\partialOHC/\partialt', 'Q_{L-PMOC}', 'Q_{others}'};

mean_vals = [
    29.24, 19.75, 9.49;
    26.87, 19.29, 7.58;
    22.56, 15.81, 6.75
];

ci_vals = [
    14.33, 12.07, 3.82;
    11.78, 11.06, 3.75;
     9.49,  7.94, 4.10
];

contribution_rates = [67.55, 71.79, 70.94];
contribution_ci    = [13.81, 19.17, 16.51];

%% ---------------------- 2. Figure style ----------------------
%% === 画第4张图（第3行，独占整行）===
tile5 = nexttile(tl, 5);
pos5 = tile5.Position;
delete(tile5);

tile6 = nexttile(tl, 6);
pos6 = tile6.Position;
delete(tile6);

totalWidth = pos5(3) + pos6(3);
scaleW = 1.0;
scaleH = 0.9;
centerX = pos5(1) + (totalWidth - totalWidth*scaleW)/2;
centerY = pos5(2) + (pos5(4) - pos5(4)*scaleH)/2;

ax4 = axes('Parent', fig, 'Position',[centerX centerY totalWidth*scaleW pos5(4)*scaleH]);
% ... 在 ax4 上绘制第4张图的内容（即原来第5张图的代码）...
% ax = axes(fig);
hold(ax4, 'on');

set(ax4, ...
    'FontName','Arial', ...
    'FontSize',12, ...
    'LineWidth',0.5, ...
    'TickDir','In', ...
    'TickLength',[0.015 0.015], ...
    'Box','on', ...
    'Layer','top', ...
    'XColor',[0.15 0.15 0.15], ...
    'YColor',[0.15 0.15 0.15]);

%% ---------------------- 3. Nature-like colours ----------------------
% Muted, colour-blind-friendly palette
col_total = [0.58, 0.82, 0.86];   % muted blue
col_lpmoc = [0.88, 0.42, 0.42];   % muted vermilion
col_other = [0.58, 0.58, 0.58];   % muted green
col_line  = [1 0.55 0];   % muted purple

x = 1:numel(scenarios);
bar_width = 0.25;

%% ---------------------- 4. Left axis: grouped bars ----------------------
%% ---------------------- 4. Left axis: grouped bars ----------------------
yyaxis(ax4, 'left')   % ← 指定 ax4

b1 = bar(ax4, x - bar_width, mean_vals(:,1), bar_width, ...
    'FaceColor',col_total, 'EdgeColor','none');
b2 = bar(ax4, x, mean_vals(:,2), bar_width, ...
    'FaceColor',col_lpmoc, 'EdgeColor','none');
b3 = bar(ax4, x + bar_width, mean_vals(:,3), bar_width, ...
    'FaceColor',col_other, 'EdgeColor','none');

b1.FaceAlpha = 0.6;
b2.FaceAlpha = 0.6;
b3.FaceAlpha = 0.6;

errorbar(ax4, x - bar_width, mean_vals(:,1), ci_vals(:,1), ...
    'LineStyle','none', 'Color',[0.15 0.15 0.15], ...
    'LineWidth',0.8, 'CapSize',4);
errorbar(ax4, x, mean_vals(:,2), ci_vals(:,2), ...
    'LineStyle','none', 'Color',[0.15 0.15 0.15], ...
    'LineWidth',0.8, 'CapSize',4);
errorbar(ax4, x + bar_width, mean_vals(:,3), ci_vals(:,3), ...
    'LineStyle','none', 'Color',[0.15 0.15 0.15], ...
    'LineWidth',0.8, 'CapSize',4);

ylabel(ax4, 'Heat transport trend (10^{20} J yr^{-1})', ...
    'FontName','Arial', 'FontSize',12);
ylim(ax4, [0 50]);
yticks(ax4, 0:10:50);
ax4.YColor = [0.15 0.15 0.15];

%% ---------------------- 5. Right axis: contribution rate ----------------------
yyaxis(ax4, 'right')   % ← 指定 ax4

p = errorbar(ax4, x, contribution_rates, contribution_ci, ...
    'o-', ...
    'Color',col_line, ...
    'MarkerFaceColor',col_line, ...
    'MarkerEdgeColor','w', ...
    'MarkerSize',5.5, ...
    'LineWidth',2.2, ...
    'CapSize',4);

ylabel(ax4, 'L-PMOC contribution Rate(%)', ...
    'FontName','Arial', 'FontSize',12);
ylim(ax4, [0 100]);
yticks(ax4, 0:20:100);
ax4.YColor = col_line;

%% ---------------------- 6. X axis and layout ----------------------
xlim(ax4, [0.5 3.5]);
xticks(ax4, x);
xticklabels(ax4, scenarios);

yyaxis(ax4, 'left')   % ← 指定 ax4
grid(ax4, 'off');
ax4.GridLineStyle = '-';
ax4.GridAlpha = 0.12;
ax4.MinorGridAlpha = 0;
ax4.XGrid = 'off';

%% ---------------------- 7. Legend ----------------------
lgd = legend(ax4, [b1, b2, b3, p], ...
    {'\partialOHC/\partialt', 'H_{L-PMOC}', 'H_{others}', 'contribution'}, ...
    'Location','best', 'Box','off', ...
    'FontName','Arial', 'FontSize',10, 'Interpreter','tex');

%% ---------------------- 8. Annotations ----------------------
yyaxis(ax4, 'right')   % ← 指定 ax4
for i = 1:numel(x)
    text(ax4, x(i), contribution_rates(i) + contribution_ci(i) + 4, ...
        sprintf('%.1f%%', contribution_rates(i)), ...
        'HorizontalAlignment','center', ...
        'FontName','Arial', 'FontSize',12, 'Color',col_line);
end

text(ax4, 0, 1.08, 'd', ...
    'Units','Normalized', ...
    'FontSize',15, 'FontWeight','bold', 'FontName','Arial', ...
    'HorizontalAlignment','left', 'VerticalAlignment','top');

%% 关闭默认边框（彻底消除顶部、右侧的刻度线）
box off;

% 刻度向外 + 自定义刻度长度（第一个数值越大刻度越长，默认约0.01）
set(gca, 'TickDir', 'out');
set(gca, 'TickLength', [0.005, 0.01]);

% 手动绘制顶部、右侧边框，模拟完整外框且不带刻度
x_lim = xlim;
y_lim = ylim;
% 顶部边框
line(x_lim, [y_lim(2), y_lim(2)], ...
    'Color', 'k', 'LineWidth', 0.5, 'HandleVisibility', 'off');
% 右侧边框
line([x_lim(2), x_lim(2)], y_lim, ...
    'Color', 'k', 'LineWidth', 0.5, 'HandleVisibility', 'off');
title('Heat budget attribution and L-PMOC weakening contribution to accelerated abyssal heat uptake', 'FontWeight', 'normal','FontSize', 12,'FontName', 'Arial')
%% 导出图片（按需开启）
