% clear
clc
load('F:\Paper\OHC changed of L-POMC\Code\fig7-9合并\data\diff_delta_pre_10_lonmean_fig1.mat')
load('F:\Paper\OHC changed of L-POMC\Code\fig_三种情景的压力梯度随时间变化\data\Pressure_585.mat')
load('F:\Paper\OHC changed of L-POMC\Code\fig9_压力梯度变化\data\Pressure.mat')
%%
% 设定经纬度范围
lat_min_high = -60;  % 最小纬度
lat_max_high = -30;   % 最大纬度

lat_min_low = 0;  % 最小纬度
lat_max_low= 20;   % 最大纬度

% 确定索引范围
[~, lat_start_high] = min(abs(lat - lat_min_high)); % 最接近起始经度的索引
[~, lat_end_high] = min(abs(lat - lat_max_high)); % 最接近结束经度的索引

[~, lat_start_low] = min(abs(lat - lat_min_low)); % 最接近起始经度的索引
[~, lat_end_low] = min(abs(lat - lat_max_low)); % 最接近结束经度的索引

Pressure_high = Pressure(:, lat_start_high: lat_end_high, :, :);
Pressure_low = Pressure(:, lat_start_low: lat_end_low, :, :);

size(Pressure_high)
size(Pressure_low )

Pressure_high = squeeze(nanmean(Pressure_high, 1)); % lon上进行平均
Pressure_low = squeeze(nanmean(Pressure_low, 1)); % lon上进行平均


Pressure_high = squeeze(nanmean(Pressure_high, 1)); % lat上进行平均
Pressure_low = squeeze(nanmean(Pressure_low, 1)); % lat上进行平均

for i=1:size(Pressure_high, 1)
    Pressure_high(i, :) = movmean(Pressure_high(i, :), 30);
end

for i=1:size(Pressure_low, 1)
    Pressure_low(i, :) = movmean(Pressure_low(i, :), 30);
end

Pressure_diff = Pressure_high- Pressure_low; % 高纬度地区-低纬度地区
Pressure_diff(end, :) = NaN;
%% PLOT
% —— 第三步：绘制等值面 —— 
clc
close all
% 创建白色背景窗口（固定尺寸确保布局稳定）
fig = figure;
% set(fig, 'Units', 'centimeters');
% set(fig, 'Position', [2, 2, 18.3, 7]);   % 双栏宽 18.3，高 7
% % 若将来可能用 print 导出，就让 Paper 与之一致；用 exportgraphics 可省略这三行
% set(fig, 'PaperUnits', 'centimeters');
% set(fig, 'PaperPosition', [0, 0, 18.3, 7]);
% set(fig, 'PaperSize', [18.3, 7]);
% ========== 核心：3行1列主布局（嵌套实现混合列数）==========
t = tiledlayout(fig, 3, 2, ...
    'TileSpacing', 'compact', ...
    'Padding', 'compact');

%% ========== 第一行：显式创建2个独立坐标轴（无循环）==========
% row1 = tiledlayout(t, 3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
% row1.Layout.Tile = 1;
% 
% % === 左图（第1行-图1）===
% ax1_1 = nexttile(row1);
tile1 = nexttile(1);
pos1 = tile1.Position;
delete(tile1);

tile2 = nexttile(2);
pos2 = tile2.Position;
delete(tile2);

totalWidth = pos1(3) + pos2(3);
scaleW = 0.9;
scaleH = 0.9;
centerX = pos1(1) + (totalWidth - totalWidth*scaleW)/2;
centerY = pos1(2) + (pos1(4) - pos1(4)*scaleH)/2;

ax1 = axes('Parent', fig, 'Position',[centerX centerY totalWidth*scaleW+0.05 pos1(4)*scaleH], 'Box', 'on');

% figure
time = 1:86;
level_part = level(89:end);
Pressure_diff_part = Pressure_diff(89:end, :);

% ===================== 修改1：转换单位为Kbar =====================
Pressure_diff_part = Pressure_diff_part / 1000; % bar → Kbar
% ==============================================================

imagescnan(time, level_part,  Pressure_diff_part);
% colormap((slanCM('hsv', 200)));  % 这里用一个发散型配色，方便区分正负
% colormap(ax1, (slanCM('plasma', 10)));  % 这里用一个发散型配色，方便区分正负%rain
colormap(ax1, (cptcmap('GMT_no_green')));  % 这里用一个发散型配色，方便区分正负%rain
cmin = min(Pressure_diff_part, [], 'all'); 
cmax = max(Pressure_diff_part, [], 'all');
caxis([cmin,cmax])
hold on
% ========== 核心：生成与16级色阶完全对齐的等值线层级 ==========
n_color = 16;                  % 颜色分级数
levels = linspace(cmin, cmax, n_color + 1);  % 16个色块 → 17个分界边界值
% 若不需要最外侧贴边的两条等值线，可取消下一行注释，只保留内部分界线
% levels = levels(2:end-1);    

% 绘制等值线，与颜色分界严格重合
contour(ax1, time, level_part, Pressure_diff_part, levels, ...
    'Color', [120 120 120]./255, ...         % 等值线颜色，黑色百搭不抢色
    'LineWidth', 0.5,'LineStyle','-.', ...     % 学术图常用线宽 0.3~0.7
    'ShowText', 'off');       % 不需要标数值就关闭，需要改为 'on'
% ===================== 修改2：调整等值线间隔（适配Kbar单位） =====================
gap = 0.1; % 原来的20bar对应现在的0.02Kbar，改为0.1Kbar间隔更美观
% ==============================================================================

% original_levels = cmin: gap: cmax; % 适配Kbar的等值线级别
% int_levels = unique(round(original_levels*10)/10); % 保留一位小数，避免太密
% [c1, h1] = contour(time, level_part,  Pressure_diff_part, int_levels);
% set(h1,'LineStyle','-.', 'LineWidth', 1, 'LineColor', [120 120 120]./255);
% clabel(c1, h1, 'FontSize', 24, 'FontName','Times New Roman', 'Color', 'k','LabelSpacing', 1200); % LabelSpacing 控制标签间距（单位：点）
hc = colorbar('location','eastoutside');
% set(gca, 'YDir', 'reverse');
% caxis([min_val, max_val]);
% xlabel('Years','FontSize',12,'FontName','Arial', 'FontWeight','normal');
ylabel('Depth (km)', 'FontSize',12,'FontName','Arial', 'FontWeight','normal');
title('Temporal evolution of the meridional pressure difference \DeltaP_y (30-60\circS - 0-20\circN)', 'FontName','Arial', 'FontWeight','normal', 'FontSize',12);
set(gca,'FontSize', 12,'FontName','Arial');
box on; grid off;

ax = gca;
ax.YTick = 1000:1000:5000;  % 自定义刻度位置
ax.YTickLabel = {'1','2','3','4','5'}; % 自定义标签
ylim([level(1), 5900])

% —— 第四步：添加 colorbar —— 
hc = colorbar('location','eastoutside');
set(hc, 'FontSize', 12)

% ===================== 修改3：修改colorbar单位标签 =====================
hc.Label.String = '\DeltaP_y (Kbar)'; % 把bar改为Kbar
% ======================================================================
hc.Label.FontSize = 12;
hc.Label.FontWeight ='normal';

hold on
% 如果你想进一步把 colorbar 上的刻度"反映回原始 Δρ"，就需要对每个 tick 做"exp 反运算"，
% 但题目没有要求，这里只展示 log 映射后的刻度。
ax = gca; % 获取当前坐标轴
ax.FontSize = 12; % 设置刻度的字体大小
% ax.FontWeight = 'normal'; % 设置刻度的字体粗细（可以为 'normal' 或 'bold'）
ax.FontName = 'Arial';
box on;
ax = gca; % 获取当前坐标轴
ax.LineWidth = 0.1; % 设置边框宽度，例如设置为 2
grid off;
ax.GridLineStyle = '-.';
hold off
set(gca,'FontName', 'Arial')
%
ylim([min(level_part(1), 3500), 5500]);  % 确保范围包含3500
% yticks([3500:500:5500, 5700]);           % 保持原始刻度位置
% yticklabels({'3500', '4000', '4500', '5000', '5500', '5700'});  % 元胞数组修正标签
% 添加左上角标注"a"
text(0, 1.077, 'a', ...
    'Units', 'Normalized', ...  % 归一化坐标（不受图大小影响）
    'FontSize', 17, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');
% 年份刻度
% 年份刻度：保留2015，跳过2020，从2030开始每10年一个整十刻度，至2100结束
yearTicks = [2015, 2030:10:2100];
% 索引计算逻辑与原代码完全一致，数据对应关系不变
idxTicks = yearTicks - 2015 + 1;
set(gca, 'XTick', idxTicks, 'XTickLabel', arrayfun(@num2str, yearTicks, 'UniformOutput',false));
xtickangle(0);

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
%%
% exportgraphics(gcf,'F:\Paper\OHC changed of L-PMOC\Code\fig7-9合并\fig\fig7-9_v7_Kbar.jpg','Resolution', 600)