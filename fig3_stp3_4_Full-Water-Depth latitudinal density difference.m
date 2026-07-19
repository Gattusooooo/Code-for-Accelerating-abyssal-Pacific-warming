clc
%% ===================== 加载所有数据 =====================
% 前三幅图数据
load('F:\Paper\OHC changed of L-POMC\Code\fig10_压力变化分解\data\data_fig.mat');
% 第四幅图数据
load('F:\Paper\OHC changed of L-POMC\Code\fig11_高低纬度增暖差异\data\diff_delta_thetao_10_lonmean.mat');
load('F:\Paper\OHC changed of L-POMC\Code\fig11_高低纬度增暖差异\data\avg_temp_shallow.mat');

%% ===================== 统一参数设置 =====================
% 前三幅图的极值（密度/温度/盐度）
max_val_rho = max(abs(data_rho(:))); 
max_val_temp = max(abs(data_temp(:))); 
max_val_sal = max(abs(data_sal(:))); 
max_val_rho_sal_temp = max([max_val_rho , max_val_temp, max_val_sal]);
max_val_rho_sal_temp = 0.2;
min_val_rho_sal_temp = -max_val_rho_sal_temp;
% 前三幅图的等高线级数
levels_color_rho_sal_temp = [linspace(-0.3, -0.1, 10), linspace(-0.1, 0, 15), linspace(0, 0.05, 15), linspace(0.05, 0.3, 1)];  

% 第四幅图的极值（温度变化）
max_val_temp_diff = max(abs(diff_delta_thetao_10_lonmean(:))); 
min_val_temp_diff = -max_val_temp_diff;
% 第四幅图的等高线级数
numLevels_temp_diff = 10000;
levels_color_temp_diff = linspace(min_val_temp_diff, max_val_temp_diff, numLevels_temp_diff+1);  

%% ========== 后4张图：2×2分配，各占tile4/5/6，比例可调 ==========

% ---------- 图c：tile4（第2行右）----------
tile4 = nexttile(t, 4);
pos4 = tile4.Position;
delete(tile4);
scaleW_c = 0.92; scaleH_c = 0.9;
centerX_c = pos4(1) + (pos4(3) - pos4(3)*scaleW_c)/2;
centerY_c = pos4(2) + (pos4(4) - pos4(4)*scaleH_c)/2;
ax2_1 = axes('Parent', fig, 'Position',[centerX_c centerY_c pos4(3)*scaleW_c pos4(4)*scaleH_c], 'Box', 'on');
%%
% 截断超出范围的数据
data_rho(data_rho>=max_val_rho_sal_temp)=max_val_rho_sal_temp;
data_rho(data_rho<=min_val_rho_sal_temp)=min_val_rho_sal_temp;
% 绘制等值面
contourf(lat, level(idx_range), data_rho', levels_color_rho_sal_temp, 'LineStyle','none', 'LineWidth', 0.5);
% 关键：给当前子图单独设置配色（不再全局生效）
ax2_1 = gca;
colormap(ax2_1, flipud(slanCM('fusion'))); % 仅作用于ax3
set(ax2_1, 'YDir', 'reverse');
% Y轴刻度
ax2_1.YTick = 1000:1000:5000;  
ax2_1.YTickLabel = {'1','2','3','4','5'};
% 颜色范围
caxis(ax2_1, [min_val_rho_sal_temp, max_val_rho_sal_temp]);
% 标签与标题
% xlabel(ax1, 'Lat', 'FontWeight', 'bold');
% ylabel(ax2_1, 'Depth (km)', 'FontWeight', 'normal');
title(ax2_1, '\Delta\rho_{2100-2015}', 'FontWeight', 'normal');
% 字体与样式
set(ax2_1,'FontSize', 12,'FontName','Times New Roman');
ax2_1.LineWidth = 0.5;
ax2_1.FontSize = 12;
ax2_1.FontName = 'Normal';
ax2_1.Box = 'on';
% ax1.Grid = 'off';
ax2_1.GridLineStyle = '--';
% X轴刻度
ax2_1.XTick = -60:20:0;  
ax2_1.XTickLabel = {'60\circS','40\circS','20\circS','0\circ'};
% 范围
ylim(ax2_1, [level(idx_range(1)), 5700])
set(ax2_1,'FontSize', 7, 'FontName', 'Arial')
% 隐藏Y轴标签
% ax2_2.YTickLabel = [];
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
% 添加左上角标注"a"
text(0, 1.077, 'c', ...
    'Units', 'Normalized', ...  % 归一化坐标（不受图大小影响）
    'FontSize', 17, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');

% 添加colorbar（仅作用于当前子图）
hc2 = colorbar(ax2_1, 'location','eastoutside');
% hc3.FontWeight = 'bold';
hc2.Label.String = 'kg\cdot m^{-3}';
hc2.Limits = [min_val_rho_sal_temp, max_val_rho_sal_temp];
hc2.Ticks = [-0.3, -0.2, -0.1, 0, 0.1, 0.2, 0.3];
set(ax2_1,'FontSize', 12, 'FontName', 'Arial')
%% --------------------- 子图2：温度变化 ---------------------
% === 图d：tile5（第3行左）===
tile5 = nexttile(t, 5);
pos5 = tile5.Position;
delete(tile5);
scaleW_d = 0.9; scaleH_d = 0.9;
centerX_d = pos5(1) + (pos5(3) - pos5(3)*scaleW_d)/2;
centerY_d = pos5(2) + (pos5(4) - pos5(4)*scaleH_d)/2;
ax2_2 = axes('Parent', fig, 'Position',[centerX_d centerY_d pos5(3)*scaleW_d pos5(4)*scaleH_d], 'Box', 'on');
% 截断超出范围的数据
data_temp(data_temp>=max_val_rho_sal_temp)=max_val_rho_sal_temp;
data_temp(data_temp<=min_val_rho_sal_temp)=min_val_rho_sal_temp;
% 绘制等值面
contourf(lat, level(idx_range), data_temp', levels_color_rho_sal_temp, 'LineStyle','none', 'LineWidth', 0.5);
% 关键：给当前子图单独设置配色
ax2_2 = gca;
colormap(ax2_2, flipud(slanCM('fusion'))); % 仅作用于ax2
set(ax2_2, 'YDir', 'reverse');
% 颜色范围
caxis(ax2_2, [min_val_rho_sal_temp, max_val_rho_sal_temp]);
% 标签与标题
% xlabel(ax2, 'Lat', 'FontWeight', 'bold');
title(ax2_2, '\Delta\rho_{T,{2100-2015}}', 'FontWeight', 'Normal');
% 隐藏Y轴标签
% ax2_2.YTickLabel = [];
% 绘制0等值线
hold on
[c1, h1] = contour(lat, level(idx_range), data_temp', [0 0], ...
             'LineColor', 'k', 'LineWidth', 0.1);
hold off
% Y轴刻度
ax2_2.YTick = 1000:1000:5000;  
ax2_2.YTickLabel = {'1','2','3','4','5'};
% 字体与样式
set(ax2_2,'FontSize', 12,'FontName','Arial');
ax2_2.LineWidth = 0.5;
ax2_2.FontSize = 12;
ax2_2.FontName = 'Arial';
ax2_2.Box = 'on';
% ax2.Grid = 'off';
ax2_2.GridLineStyle = '--';
% X轴刻度
ax2_2.XTick = -60:20:0;  
ax2_2.XTickLabel = {'60\circS','40\circS','20\circS','0\circ'};
% 范围
ylim(ax2_2, [level(idx_range(1)), 5700])
set(ax2_2,'FontSize', 12, 'FontName', 'Arial')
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
% 添加左上角标注"a"
text(0, 1.077, 'd', ...
    'Units', 'Normalized', ...  % 归一化坐标（不受图大小影响）
    'FontSize', 12, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');
%% --------------------- 子图3：盐度变化 ---------------------
% === 图e：tile6（第3行右）===
tile6 = nexttile(t, 6);
pos6 = tile6.Position;
delete(tile6);
scaleW_e = 0.9; scaleH_e = 0.9;
centerX_e = pos6(1) + (pos6(3) - pos6(3)*scaleW_e)/2;
centerY_e = pos6(2) + (pos6(4) - pos6(4)*scaleH_e)/2;
ax2_3 = axes('Parent', fig, 'Position',[centerX_e centerY_e pos6(3)*scaleW_e pos6(4)*scaleH_e], 'Box', 'on');
% 截断超出范围的数据
data_sal(data_sal>=max_val_rho_sal_temp)=max_val_rho_sal_temp;
data_sal(data_sal<=min_val_rho_sal_temp)=min_val_rho_sal_temp;
% 绘制等值面
contourf(lat, level(idx_range), data_sal', levels_color_rho_sal_temp, 'LineStyle','none', 'LineWidth', 0.5);
% 关键：给当前子图单独设置配色
ax2_3 = gca;
colormap(ax2_3, flipud(slanCM('fusion'))); % 仅作用于ax3
set(ax2_3, 'YDir', 'reverse');
% 颜色范围
caxis(ax2_3, [min_val_rho_sal_temp, max_val_rho_sal_temp]);
% 标签与标题
% xlabel(ax3, 'Lat', 'FontWeight', 'bold');
title(ax2_3, '\Delta\rho_{S,{2100-2015}}', 'FontWeight', 'normal');
% 隐藏Y轴标签
ax2_3.YTick = 1000:1000:5000;
% 字体与样式
set(ax2_3,'FontSize',12,'FontName','Times New Roman');
ax2_3.LineWidth = 0.5;
ax2_3.FontSize = 12;
ax2_3.FontName = 'Arial';
ax2_3.Box = 'on';
% ax3.Grid = 'off';
ax2_3.GridLineStyle = '--';
% X轴刻度
ax2_3.XTick = -60:20:0;  
ax2_3.XTickLabel = {'60\circS','40\circS','20\circS','0\circ'};
% 范围
ylim(ax2_3, [level(idx_range(1)), 5700])
% Y轴刻度
ax2_3.YTick = 1000:1000:5000;  
ax2_3.YTickLabel = {'1','2','3','4','5'};
set(ax2_3,'FontSize', 12, 'FontName', 'Arial')
% ylabel(ax2_3, 'Depth (km)', 'FontWeight', 'normal');
% 隐藏Y轴标签
% ax2_3.YTickLabel = [];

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
% 添加左上角标注"a"
text(0, 1.077, 'e', ...
    'Units', 'Normalized', ...  % 归一化坐标（不受图大小影响）
    'FontSize', 17, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');

%%
exportgraphics(gcf, 'F:\Paper\OHC changed of L-POMC\Code\fig3_v2\res\fig3_v14.png', 'Resolution', 400);
% exportgraphics(gcf, 'F:\Paper\OHC changed of L-POMC\Code\fig3_v2\res\fig_pdf_v5.pdf', 'ContentType','vector')   % 矢量，最稳