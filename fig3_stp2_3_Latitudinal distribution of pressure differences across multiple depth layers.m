% save('F:\Paper\OHC changed of L-POMC\Code\fig7-9合并\data\diff_delta_pre_10_lonmean_fig1.mat','diff_delta_pre_10_lonmean','depth','lat','level')
% clear
clc
lev_ind = 1;
load('F:\Paper\OHC changed of L-POMC\Code\fig7-9合并\data\diff_delta_pre_10_lonmean_fig1.mat')
diff_delta_pre_10_lonmean_part = diff_delta_pre_10_lonmean(:, lev_ind:end)./1000;
diff_delta_pre_10_lonmean_part(:, end) = NaN; 
depth_part = depth(lev_ind:end);
% 计算极值
max_val =  max((diff_delta_pre_10_lonmean_part(:))); 
min_val = min((diff_delta_pre_10_lonmean_part(:)));
%% 绘图
% 明确生成一组等值 levels，比如分成 20 段
numLevels = 10;
% levels_color = linspace(min_val, max_val, numLevels+1);  
levels_color = [linspace(min_val, -1500./1000, 30), linspace(-1500./1000, max_val, numLevels+1)];
% （+1 是因为 linspace(a,b,N) 生成 N 个点，分为 N-1 个区间）
%%
% —— 第三步：绘制等值面 —— 
clc
% === 图b（第2行左，tile3，比例可调）===
tile3 = nexttile(t, 3);
pos3 = tile3.Position;
delete(tile3);

scaleW_b = 0.9;
scaleH_b = 0.9;
centerX_b = pos3(1) + (pos3(3) - pos3(3)*scaleW_b)/2;
centerY_b = pos3(2) + (pos3(4) - pos3(4)*scaleH_b)/2;

ax1_2 = axes('Parent', fig, 'Position',[centerX_b centerY_b pos3(3)*scaleW_b pos3(4)*scaleH_b], 'Box', 'on');

contourf(lat, depth_part, diff_delta_pre_10_lonmean_part', levels_color, 'LineStyle','none', 'LineWidth', 1, 'LineColor', [0.5, 0.5, 0.5]) % [0.8, 0.8, 0.8]
% colormap(ax1_2, (slanCM('turbo', 1000)));
colormap(ax1_2, cptcmap('GMT_haxby'));  % 这里用一个发散型配色，方便区分正负%rain
set(gca, 'YDir', 'reverse');

caxis([min_val, max_val]);
% xlabel('Latitude','FontWeight','bold');
ylabel('Depth (km)', 'FontSize', 12,'FontName','Arial', 'FontWeight','normal');
title('\DeltaP_t(2100-2015)', 'FontName','Arial', 'FontWeight','normal');
set(gca,'FontSize', 12,'FontName','Normal');
box on; grid off;


% 仅修改色条宽度
% 只改宽度，位置、长度完全不动
% pos = hc.Position;    % 读取系统默认的位置和尺寸
% pos(3) = 0.03;        % 仅修改第3项：色条水平宽度；其余3个值完全保留默认
% hc.Position = pos;
hold on
% 如果你想进一步把 colorbar 上的刻度"反映回原始 Δρ"，就需要对每个 tick 做"exp 反运算"，
% 但题目没有要求，这里只展示 log 映射后的刻度。
% 
[c1, h1] = contour(lat,depth_part, diff_delta_pre_10_lonmean_part', [0 0], ...
             'LineColor', 'w', ...    % 白色等值线
             'LineWidth', 2);       % 线宽 1.2
ax = gca; % 获取当前坐标轴
ax.FontSize = 1; % 设置刻度的字体大小
% ax.FontWeight = 'normal'; % 设置刻度的字体粗细（可以为 'normal' 或 'bold'）
ax.FontName = 'Arial';
box on;
ax = gca; % 获取当前坐标轴
ax.LineWidth = 0.1; % 设置边框宽度，例如设置为 2
grid off;
ax.GridLineStyle = '--';
hold off
set(gca,'FontName', 'Arial', 'FontSize', 12)
% 设置x\y轴刻度（核心操作）
ax = gca;
ax.XTick = -60:20:20;  % 自定义刻度位置
ax.XTickLabel = {'60\circS','40\circS','20\circS','0\circ','20\circN'}; % 自定义标签
ax = gca;
ax.YTick = 1000:1000:5000;  % 自定义刻度位置
ax.YTickLabel = {'1','2','3','4','5'}; % 自定义标签
ylim([level(1), 5900])

% —— 第四步：添加 colorbar —— 
hc = colorbar(ax1_2, 'location','eastoutside');
hc.FontSize = 12;
hc.Label.String = '\DeltaP_t (Kbar)';
hc.Label.FontSize = 12;
hc.Label.FontName = 'Arial';
hc.Label.FontWeight = 'normal';
% ========== 刻度+标签整体移到右侧 ==========
% 垂直内置色条，刻度文字放到色条外侧（向右）
% hc.TickLabelLocation = 'outside';
% ↓ 所有绘图完成后，最后再改 colorbar 宽度，防止被重置
drawnow;                        % 强制渲染，锁定布局
% pos_hc = hc.Position;          % 读取当前位置（4个值：[left, bottom, width, height]）
% pos_hc(3) = 0.03;             % 只改宽度（第3项），值越小越细，按需调整
% hc.Position = pos_hc;          % 写回
% 添加左上角标注"a"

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
text(0, 1.077, 'b', ...
    'Units', 'Normalized', ...  % 归一化坐标（不受图大小影响）
    'FontSize', 17, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');
