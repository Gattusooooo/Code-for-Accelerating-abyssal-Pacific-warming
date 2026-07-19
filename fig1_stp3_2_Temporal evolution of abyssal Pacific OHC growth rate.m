% clear 
clc
% close all
%% ==========================================================
% 定义所有模式名称
name = {'BCC-CSM2-MR','CanESM5-1','CAS-ESM2-0', 'CMCC-CM2-SR5','CMCC-ESM2','CNRM-CM6-1','CNRM-ESM2-1','EC-Earth3-Veg-LR', 'FGOALS-f3-L', 'FGOALS-g3','GISS-E2-1-G','HadGEM3-GC31-LL','IPSL-CM6A-LR', 'MIROC6', 'MIROC-ES2H','MIROC-ES2L','UKESM1-0-LL', 'GISS-E2-2-G', 'NESM3'};
% 先导入第一个模式的数据以确定维度
try
    first_data = load_total_heat_585(name{1});
    data_length = length(first_data);
    num_models = length(name);
    
    % 初始化二维数组 (行数=模式数量, 列数=数据长度)
    heat_data_ens_585 = zeros(num_models, data_length);
    heat_data_ens_585(1, :) = first_data;  % 存储第一个模式的数据
    
    % 批量导入剩余模式的数据
    for i = 2:num_models
        model_name = name{i};
        try
            data = load_total_heat_585(model_name);
            
            % 检查数据长度是否一致
            if length(data) ~= data_length
                error('数据长度不匹配，预期%d个元素，实际%d个', data_length, length(data));
            end
            
            heat_data_ens_585(i, :) = data;  % 按行存储每个模式的数据
            disp(['已成功导入第 ', num2str(i), '/', num2str(num_models), ' 个模式: ', model_name]);
        catch err
            warning('导入模式 %s 时出错: %s', model_name, err.message);
            % 出错时用NaN填充该行
            heat_data_ens_585(i, :) = NaN;
        end
    end
    
    % 显示导入结果
    disp(' ');
    disp('批量导入完成，二维数组信息:');
    disp(['数组维度: ', num2str(size(heat_data_ens_585))]);
    disp('各行对应的模式:');
    for i = 1:num_models
        disp(['第', num2str(i), '行: ', name{i}]);
    end
catch err
    error('初始化失败: %s', err.message);
end
% 单位转换为ZJ
heat_data_ens_585 = heat_data_ens_585./1e21;
% 滑动平均
% 定义滑动窗口大小（5年）
window_size = 5;

% 获取数据维度
[num_models, num_years] = size(heat_data_ens_585);

% 初始化滑动平均结果数组
heat_data_mov_585 = NaN(num_models, num_years);

% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    heat_data_mov_585(i, :) = movmean(heat_data_ens_585(i, :), window_size, 'Endpoints', 'fill');
end

% 计算距平（相对首年）
heat_data_delta_585 = zeros(num_models, num_years);
for i = 1:num_models
    heat_data_delta_585(i, :) = heat_data_ens_585(i, :) - heat_data_ens_585(i, 1);
end

% 1. 计算集合平均（对模式平均，保留时间序列）
ensemble_mean_585 = mean(heat_data_delta_585, 1);  % 1×86的平均序列
rate = ((ensemble_mean_585(end) - ensemble_mean_585(1))./86);
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(heat_data_delta_585);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    yearly_data = heat_data_delta_585(:, t);
    se = std(yearly_data) / sqrt(num_models);
    t_critical = tinv(1 - alpha/2, num_models - 1);
    ci_lower(t) = ensemble_mean_585(t) - t_critical * se;
    ci_upper(t) = ensemble_mean_585(t) + t_critical * se;
end

ensemble_mean_585(end);
final_year_error_585 = ci_upper(end) - ensemble_mean_585(end);
%% 245 PART
try
    first_data = load_total_heat_245(name{1});
    data_length = length(first_data);
    num_models = length(name);
    
    heat_data_ens_245 = zeros(num_models, data_length);
    heat_data_ens_245(1, :) = first_data;
    
    for i = 2:num_models
        model_name = name{i};
        try
            data = load_total_heat_245(model_name);
            if length(data) ~= data_length
                error('数据长度不匹配，预期%d个元素，实际%d个', data_length, length(data));
            end
            heat_data_ens_245(i, :) = data;
            disp(['已成功导入第 ', num2str(i), '/', num2str(num_models), ' 个模式: ', model_name]);
        catch err
            warning('导入模式 %s 时出错: %s', model_name, err.message);
            heat_data_ens_245(i, :) = NaN;
        end
    end
    
    disp(' ');
    disp('批量导入完成，二维数组信息:');
    disp(['数组维度: ', num2str(size(heat_data_ens_245))]);
    disp('各行对应的模式:');
    for i = 1:num_models
        disp(['第', num2str(i), '行: ', name{i}]);
    end
catch err
    error('初始化失败: %s', err.message);
end
% 单位转换为ZJ
heat_data_ens_245 = heat_data_ens_245./1e21;
% 滑动平均
window_size = 5;
[num_models, num_years] = size(heat_data_ens_245);
heat_data_mov_245 = NaN(num_models, num_years);

for i = 1:num_models
    heat_data_mov_245(i, :) = movmean(heat_data_ens_245(i, :), window_size, 'Endpoints', 'fill');
end

% 计算距平
heat_data_delta_245 = zeros(num_models, num_years);
for i = 1:num_models
    heat_data_delta_245(i, :) = heat_data_ens_245(i, :) - heat_data_ens_245(i, 1);
end
% 集合平均
ensemble_mean_245 = mean(heat_data_delta_245, 1);
% 95%置信区间
[num_models, num_years] = size(heat_data_delta_245);
ci_lower = zeros(1, num_years);
ci_upper = zeros(1, num_years);

for t = 1:num_years
    yearly_data = heat_data_delta_245(:, t);
    se = std(yearly_data) / sqrt(num_models);
    t_critical = tinv(1 - alpha/2, num_models - 1);
    ci_lower(t) = ensemble_mean_245(t) - t_critical * se;
    ci_upper(t) = ensemble_mean_245(t) + t_critical * se;
end

rate_245 = ((ensemble_mean_245(end) - ensemble_mean_245(1))./86)/1e21;
ensemble_mean_245(end);
final_year_error_245 = ci_upper(end) - ensemble_mean_245(end);
%% 126 PART
try
    first_data = load_total_heat_126(name{1});
    data_length = length(first_data);
    num_models = length(name);
    
    heat_data_ens_126 = zeros(num_models, data_length);
    heat_data_ens_126(1, :) = first_data;
    
    for i = 2:num_models
        model_name = name{i};
        try
            data = load_total_heat_126(model_name);
            if length(data) ~= data_length
                error('数据长度不匹配，预期%d个元素，实际%d个', data_length, length(data));
            end
            heat_data_ens_126(i, :) = data;
            disp(['已成功导入第 ', num2str(i), '/', num2str(num_models), ' 个模式: ', model_name]);
        catch err
            warning('导入模式 %s 时出错: %s', model_name, err.message);
            heat_data_ens_126(i, :) = NaN;
        end
    end
    
    disp(' ');
    disp('批量导入完成，二维数组信息:');
    disp(['数组维度: ', num2str(size(heat_data_ens_126))]);
    disp('各行对应的模式:');
    for i = 1:num_models
        disp(['第', num2str(i), '行: ', name{i}]);
    end
catch err
    error('初始化失败: %s', err.message);
end
% 单位转换为ZJ
heat_data_ens_126 = heat_data_ens_126./1e21;
% 滑动平均
window_size = 5;
[num_models, num_years] = size(heat_data_ens_126);
heat_data_mov_126 = NaN(num_models, num_years);

for i = 1:num_models
    heat_data_mov_126(i, :) = movmean(heat_data_ens_126(i, :), window_size, 'Endpoints', 'fill');
end

% 计算距平
heat_data_delta_126 = zeros(num_models, num_years);
for i = 1:num_models
    heat_data_delta_126(i, :) = heat_data_ens_126(i, :) - heat_data_ens_126(i, 1);
end
% 集合平均
ensemble_mean_126 = mean(heat_data_delta_126, 1);
% 95%置信区间
[num_models, num_years] = size(heat_data_delta_126);
ci_lower = zeros(1, num_years);
ci_upper = zeros(1, num_years);

for t = 1:num_years
    yearly_data = heat_data_delta_126(:, t);
    se = std(yearly_data) / sqrt(num_models);
    t_critical = tinv(1 - alpha/2, num_models - 1);
    ci_lower(t) = ensemble_mean_126(t) - t_critical * se;
    ci_upper(t) = ensemble_mean_126(t) + t_critical * se;
end
ensemble_mean_126(end);
final_year_error_126 = ci_upper(end) - ensemble_mean_126(end);

%% 画图部分
%% diff 一阶导数
% SSP5-8.5 一阶差分+滑动平均
diff_heat_data_ens_585 = diff(heat_data_ens_585, 1, 2).*100;
diff_heat_data_ens_585 = [diff_heat_data_ens_585, NaN(size(heat_data_ens_585,1),1)];
diff_heat_data_ens_585(:,end) = diff_heat_data_ens_585(:,end-1);

window_size = 3;
diff_heat_data_ens_585_mov = zeros(num_models, num_years);
for i = 1:num_models
    diff_heat_data_ens_585_mov(i, :) = movmean(diff_heat_data_ens_585(i, :), window_size);
end

diff_ensemble_mean_585 = mean(diff_heat_data_ens_585_mov, 1);
times_585 = diff_ensemble_mean_585(end)/diff_ensemble_mean_585(1);

[num_models, num_years] = size(diff_heat_data_ens_585_mov);
alpha = 0.05;
ci_lower = zeros(1, num_years);
ci_upper = zeros(1, num_years);
for t = 1:num_years
    yearly_data = diff_heat_data_ens_585_mov(:, t);
    se = std(yearly_data) / sqrt(num_models);
    t_critical = tinv(1 - alpha/2, num_models - 1);
    ci_lower(t) = diff_ensemble_mean_585(t) - t_critical * se;
    ci_upper(t) = diff_ensemble_mean_585(t) + t_critical * se;
end


% ========== SSP5-8.5 绘图 ==========
%% 画图部分
% 创建图形窗口
% figure;
%%
%% === 画第3张图（第2行，独占整行）===
tile3 = nexttile(3);
pos3 = tile3.Position;
delete(tile3);

tile4 = nexttile(4);
pos4 = tile4.Position;
delete(tile4);

totalWidth = pos3(3) + pos4(3);
scaleW = 0.99;
scaleH = 0.9;
centerX = pos3(1) + (totalWidth - totalWidth*scaleW)/2;
centerY = pos3(2) + (pos3(4) - pos3(4)*scaleH)/2;

ax3 = axes('Position',[centerX centerY totalWidth*scaleW+0.05 pos3(4)*scaleH]);

%% ===== 区间两侧：短竖杠 + 向内箭头 【全局参数，按需微调】=====
%%
% nexttile(outerLayout);
hold on; grid off;
years = 1:num_years;  

% 填充置信区间
h_ci_585 = fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [255, 0, 0]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');
uistack(h_ci_585, 'bottom');  % ← 把阴影压到最底层
% 绘制集合平均曲线
h1 = plot(years, diff_ensemble_mean_585, 'Color', [255, 0, 0]./255, ...
     'LineWidth', 3, 'DisplayName', 'SSP5-8.5');

ax = gca;
ax.FontSize = 12;
ax.FontWeight = 'normal';
ax.FontName = 'Microsoft YaHei UI';
box on;
ax.LineWidth = 0.5;
ax.GridLineStyle = '-';
set(gca,'FontName', 'Times New Roman')

% =========================================================================

xlabel('Year', 'FontWeight', 'normal','FontSize', 12,'FontName', 'Times New Roman', 'FontWeight', 'normal');
ylabel('OHC growth rate (ZJ/century)', 'FontWeight', 'normal','FontSize', 12,'FontName', 'Times New Roman', 'FontWeight', 'normal');
title('Temporal evolution of abyssal Pacific OHC growth rate', 'FontWeight', 'normal','FontSize', 12,'FontName', 'Arial');
legend('Location', 'Best', 'FontSize', 10);
xlim([years(1), years(end)]);
% legend([h1], 'Location', 'best','FontWeight', 'normal','FontSize', 12,'FontName', 'Times New Roman');

% 年份刻度
% 年份刻度：保留2015，跳过2020，从2030开始每10年一个整十刻度，至2100结束
yearTicks = [2015, 2030:10:2100];
% 索引计算逻辑与原代码完全一致，数据对应关系不变
idxTicks = yearTicks - 2015 + 1;
set(gca, 'XTick', idxTicks, 'XTickLabel', arrayfun(@num2str, yearTicks, 'UniformOutput',false));
xtickangle(0);
% ========== 新增：强制坐标轴刻度、轴线在所有图形最上层 ==========
set(gca, 'Layer', 'top');

diff_ensemble_mean_585(1);
diff_ensemble_mean_585(end);
Err_st_585 = ci_upper(1) - diff_ensemble_mean_585(1);
Err_end_585 = ci_upper(end) - diff_ensemble_mean_585(end);

%% SSP2-4.5 一阶差分+滑动平均
diff_heat_data_ens_245 = diff(heat_data_ens_245, 1, 2).*100;
diff_heat_data_ens_245 = [diff_heat_data_ens_245, NaN(size(heat_data_ens_245,1),1)];
diff_heat_data_ens_245(:,end) = diff_heat_data_ens_245(:,end-1);

diff_heat_data_ens_245_mov = zeros(num_models, num_years);
for i = 1:num_models
    diff_heat_data_ens_245_mov(i, :) = movmean(diff_heat_data_ens_245(i, :), window_size);
end

diff_ensemble_mean_245 = mean(diff_heat_data_ens_245_mov, 1);
times_245 = diff_ensemble_mean_245(end)/diff_ensemble_mean_245(1);

[num_models, num_years] = size(diff_heat_data_ens_245_mov);
ci_lower = zeros(1, num_years);
ci_upper = zeros(1, num_years);
for t = 1:num_years
    yearly_data = diff_heat_data_ens_245_mov(:, t);
    se = std(yearly_data) / sqrt(num_models);
    t_critical = tinv(1 - alpha/2, num_models - 1);
    ci_lower(t) = diff_ensemble_mean_245(t) - t_critical * se;
    ci_upper(t) = diff_ensemble_mean_245(t) + t_critical * se;
end

% ========== SSP2-4.5 绘图 ==========
hold on
% [247, 148, 30 ] / 255  [0, 205, 0]./255
% 填充置信区间
h_ci_245 = fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [0, 205, 0]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');
uistack(h_ci_245, 'bottom');  % ← 把阴影压到最底层
% 绘制集合平均曲线
h2 = plot(years, diff_ensemble_mean_245, 'Color', [0, 205, 0]./255, ...
     'LineWidth', 3, 'DisplayName', 'SSP2-4.5');

% ===================== 分界竖线：2070(t=56) + 2080(t=66) =====================
% xline(56, '-k', 'LineWidth', 2.5);
% xline(66, '-k', 'LineWidth', 2.5);
% =========================================================================

diff_ensemble_mean_245(1);
diff_ensemble_mean_245(end);
Err_st_245 = ci_upper(1) - diff_ensemble_mean_245(1);
Err_end_245 = ci_upper(end) - diff_ensemble_mean_245(end);

%% SSP1-2.6 一阶差分+滑动平均
diff_heat_data_ens_126 = diff(heat_data_ens_126, 1, 2).*100;
diff_heat_data_ens_126 = [diff_heat_data_ens_126, NaN(size(heat_data_ens_126,1),1)];
diff_heat_data_ens_126(:,end) = diff_heat_data_ens_126(:,end-1);

diff_heat_data_ens_126_mov = zeros(num_models, num_years);
for i = 1:num_models
    diff_heat_data_ens_126_mov(i, :) = movmean(diff_heat_data_ens_126(i, :), window_size);
end

diff_ensemble_mean_126 = mean(diff_heat_data_ens_126_mov, 1);
times_126 = diff_ensemble_mean_126(end)/diff_ensemble_mean_126(1);

[num_models, num_years] = size(diff_heat_data_ens_126_mov);
ci_lower = zeros(1, num_years);
ci_upper = zeros(1, num_years);
for t = 1:num_years
    yearly_data = diff_heat_data_ens_126_mov(:, t);
    se = std(yearly_data) / sqrt(num_models);
    t_critical = tinv(1 - alpha/2, num_models - 1);
    ci_lower(t) = diff_ensemble_mean_126(t) - t_critical * se;
    ci_upper(t) = diff_ensemble_mean_126(t) + t_critical * se;
end

% ========== SSP1-2.6 绘图 ==========
years = 1:num_years;
% 填充置信区间 % [100, 149, 237]
h_ci_126 = fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [100, 149, 237]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');
uistack(h_ci_126, 'bottom');  % ← 把阴影压到最底层
% 绘制集合平均曲线
h3 = plot(years, diff_ensemble_mean_126, 'Color', [100, 149, 237]./255, ...
     'LineWidth', 3, 'DisplayName', 'SSP1-2.6');

% 两条分界竖线：统一灰色
% xline(56, '-', 'Color', [0.99, 0.99, 0.99], 'LineWidth', 1);
% xline(66, '-', 'Color', [0.97, 0.97, 0.97], 'LineWidth', 1);

% =========================================================================
% 第一处：Advective Lag Phase 分成两行
% 严格保持您的原始坐标 (0.2, 0.1) 和所有属性
% 第一处文字
% 第一处：Advective Lag Phase 分成两行（绝对稳定）
text(0.54, 0.1, {'Advective', 'Lag Phase'}, ...
    'Units','normalized','FontName','Arial',...
    'FontSize', 12,'FontWeight','normal','Color','k',...
    'HorizontalAlignment','center',...
    'VerticalAlignment','middle');

% 第二处：Paradox Point 分成两行（绝对稳定）
text(0.70, 0.1, {'Paradox', 'Window'}, ...
    'Units','normalized','FontName','Arial',...
    'FontSize',12,'FontWeight','normal','Color', 'k',...
    'HorizontalAlignment','center',...
    'VerticalAlignment','middle');

% 第三处：Thermal Invasion Phase 分成两行（绝对稳定）
text(0.88, 0.1, {'Thermal', 'Invasion', 'Phase'}, ...
    'Units','normalized','FontName','Arial',...
    'FontSize',12,'FontWeight','normal','Color','k',...
    'HorizontalAlignment','center',...
    'VerticalAlignment','middle');



% 面板标签 d
text(0, 1.07, 'c', ...
    'Units', 'Normalized', ...
    'FontSize', 15, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');

% Y轴范围与刻度
ylim([0.04*100, 0.82*100]);
ax = gca;
ax.YTick = [0.04, 0.1, 0.3, 0.5, 0.7, 0.82].*100;

diff_ensemble_mean_126(1);
diff_ensemble_mean_126(end);
Err_st_126 = ci_upper(1) - diff_ensemble_mean_126(1);
Err_end_126 = ci_upper(end) - diff_ensemble_mean_126(end);

set(gca, 'FontName', 'Arial')
%% ==========================================
%%
hold on;
grid off;

% --- 新增：绘制2070-2080灰色透明方块 ---
% 定义时间索引 (根据你的xline(56)和xline(66)推断)
% PHASE 2
start_idx = 56; 
end_idx = 67; 

% 获取当前坐标轴的Y轴范围，或者手动设定一个覆盖全图的范围
% 方法1：如果此时还没有数据，可以手动设定Y轴范围（推荐，因为你的Y轴范围是固定的）
% 根据你最后的设置 ylim([0.04*100, 0.82*100])，我们可以设定一个稍微大一点的范围
y_bottom = 0.02 * 100; % 略低于你的下限
y_top = 0.9 * 100;     % 略高于你的上限

% 绘制灰色方块
% [x1, x2, x3, x4], [y1, y2, y3, y4]
fill_x = [start_idx, end_idx, end_idx, start_idx];
fill_y = [y_bottom, y_bottom, y_top, y_top];

% 绘制填充矩形 5[255, 255, 240]./255
h_gray_box = fill(fill_x, fill_y, [224, 255, 255]./255, ... % 灰色 [R,G,B]
       'FaceAlpha', 0.99, ...      % 透明度，0.3表示较透明
       'EdgeColor', 'none', ...  % 去掉边缘线，使其更美观
       'DisplayName', '2070-2080 Focus'); % 图例名称

% 保持图层在最下层，确保曲线在方块上方
uistack(h_gray_box, 'bottom'); 

% 定义时间索引 (根据你的xline(56)和xline(66)推断)
% PHASE 1
% start_idx = 1; 
% end_idx = 56; 
% % 绘制灰色方块
% % [x1, x2, x3, x4], [y1, y2, y3, y4]
% fill_x = [start_idx, end_idx, end_idx, start_idx];
% fill_y = [y_bottom, y_bottom, y_top, y_top];
% 
% % 绘制填充矩形
% h_gray_box_2 = fill(fill_x, fill_y, [0.98, 0.98, 0.98], ... % 灰色 [R,G,B]
%        'FaceAlpha', 0.7, ...      % 透明度，0.3表示较透明
%        'EdgeColor', 'none', ...  % 去掉边缘线，使其更美观
%        'DisplayName', '2070-2080 Focus'); % 图例名称
% 
% % 保持图层在最下层，确保曲线在方块上方
% uistack(h_gray_box, 'bottom'); 
% % PHASE 3
start_idx = 67; 
end_idx = 86; 
% 绘制灰色方块
% [x1, x2, x3, x4], [y1, y2, y3, y4]
fill_x = [start_idx, end_idx, end_idx, start_idx];
fill_y = [y_bottom, y_bottom, y_top, y_top];

% 绘制填充矩形
h_gray_box_2 = fill(fill_x, fill_y, [255, 255, 240]./255, ... % 灰色 [R,G,B]
       'FaceAlpha', 0.99, ...      % 透明度，0.3表示较透明
       'EdgeColor', 'none', ...  % 去掉边缘线，使其更美观
       'DisplayName', '2070-2080 Focus'); % 图例名称

% 保持图层在最下层，确保曲线在方块上方
uistack(h_gray_box, 'bottom'); 
uistack(h_gray_box_2, 'bottom'); 
% --- 新增结束 ---
 legend([h1, h2, h3], 'Location', 'best','FontWeight', 'normal','FontSize', 12,'FontName', 'Arial', 'Box','off');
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
%% 导出图片（按需开启）
% exportgraphics(gcf,'F:\Paper\OHC changed of L-POMC\Code\fig1-2尝试合并\fig1-2_v4.jpg','Resolution',600)