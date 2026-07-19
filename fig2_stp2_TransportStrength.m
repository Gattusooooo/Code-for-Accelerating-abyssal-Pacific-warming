clc
load('F:\Paper\OHC changed of L-POMC\Code\fig5_断面流量计算\data\flow_rate_585.mat')
%
% 滑动平均
% 定义滑动窗口大小（5年）
window_size = 1;
flow_rate_585 = flow_rate_585./1e6;
% 获取数据维度
[num_models, num_years] = size(flow_rate_585);

% 初始化滑动平均结果数组
flow_rate_585_mov = NaN(num_models, num_years);

% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    flow_rate_585_mov(i, :) = movmean(flow_rate_585(i, :), window_size, 'Endpoints', 'fill');
end

% 假设heat_data_delta是6×86的二维数组
% 行：18个模式，列：86年数据（时间序列）

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
flow_rate_585_mean = mean(flow_rate_585_mov, 1);  % 1×86的平均序列
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(flow_rate_585);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = flow_rate_585_mov(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = flow_rate_585_mean(t) - t_critical * se;
    ci_upper(t) = flow_rate_585_mean(t) + t_critical * se;
end
% 计算均值的回归
data = flow_rate_585_mean;
time = 1:length(flow_rate_585_mean); % 假设时间是从1到1980
p = polyfit(time, data, 1); % 进行线性回归，1表示线性（一次多项式）
% 线性回归结果
slope_polyfit = p(1)*100; % 回归斜率
intercept_polyfit = p(2); % 回归截距
% 生成拟合的直线
flow_rate_585_polyfit = polyval(p, time);
% 计算上下区间
final_error_pmoc_st = ci_lower(1) - flow_rate_585_mean(1);    % 误差 = 上限 - 均值（与"均值 - 下限"结果一致）
final_error_pmoc_end = ci_lower(end) - flow_rate_585_mean(end);   
%
% 3. 绘制结果
% close all
% figure('Position',[0,0,1980,10180])
% t = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
% nexttile% 第一张图：跨越第一行的两列
% ========== 第二行：跨满整行的单图 ==========
ax2 = nexttile(2);  % 占据第2行

% 定义年份（假设为1到86年，可替换为实际年份）
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [255, 34, 34]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');
hold on
% 绘制集合平均曲线
h1 = plot(years, flow_rate_585_mean, 'Color', [255, 34, 34]./255, ...
     'LineWidth', 2.5, 'DisplayName', 'SSP5-8.5');
hold on 
% 回归线
h1_1 = plot(years, flow_rate_585_polyfit, '--', 'Color', [255, 34, 34]./255, ...
     'LineWidth', 1.5);
hold on
ax = gca; % 获取当前坐标轴
ax.FontSize = 13; % 设置刻度的字体大小
ax.FontWeight = 'normal'; % 设置刻度的字体粗细（可以为 'normal' 或 'bold'）
ax.FontName = 'Microsoft YaHei UI';
% box on;
ax = gca; % 获取当前坐标轴
ax.LineWidth = 0.5; % 设置边框宽度，例如设置为 2
grid off;
% ax.Color = [0.9, 0.9, 0.9 0.9];
ax.GridLineStyle = "-";
% ax.XAxis.TickDirection = 'out'; % 仅X轴刻度朝外
% ax.YAxis.TickDirection = 'out'; % 仅Y轴刻度朝外
hold off
set(gca,'FontName', 'Times New Roman')

% 设置坐标轴和标签
xlabel('Year', 'FontWeight', 'normal','FontSize', 13,'FontName', 'Times New Roman', 'FontWeight', 'normal');
ylabel('L-PMOC transport (Sv)', 'FontWeight', 'normal','FontSize', 13,'FontName', 'Times New Roman', 'FontWeight', 'normal');
title('Transport Strength of L-PMOC', 'FontWeight', 'normal','FontSize', 13,'FontName', 'Times New Roman');
legend('Location', 'Best', 'FontSize', 13);
xlim([years(1), years(end)]);

% 1) 先每隔 25 年生成一组刻度
yearTicks = 2015 : 20 : 2100;  

% 2) 如果最后一个不是 2014，就追加它
% if yearTicks(end) ~= 2100
%     yearTicks(end+1) = 2100;
% end

% 3) 换算成索引位置
idxTicks = yearTicks - 2015 + 1;

% 4) 应用到轴
set(gca, ...
    'XTick',      idxTicks, ...
    'XTickLabel', arrayfun(@num2str, yearTicks, 'UniformOutput',false));
xtickangle(0);
hold on

ylim([1, 8.5])
text(0, 1.08, 'b', ...
    'Units', 'Normalized', ...  % 归一化坐标（不受图大小影响）
    'FontSize', 17, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');
%% SSP245
clc
load('F:\Paper\OHC changed of L-POMC\Code\fig5_断面流量计算\data\flow_rate_245.mat')
%
% 滑动平均
% 定义滑动窗口大小（5年）
window_size = 1;
flow_rate_245 = flow_rate_245./1e6;
% 获取数据维度
[num_models, num_years] = size(flow_rate_245);

% 初始化滑动平均结果数组
flow_rate_245_mov = NaN(num_models, num_years);

% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    flow_rate_245_mov(i, :) = movmean(flow_rate_245(i, :), window_size, 'Endpoints', 'fill');
end

% 假设heat_data_delta是6×86的二维数组
% 行：18个模式，列：86年数据（时间序列）

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
flow_rate_245_mean = mean(flow_rate_245_mov, 1);  % 1×86的平均序列
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(flow_rate_245);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = flow_rate_245_mov(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = flow_rate_245_mean(t) - t_critical * se;
    ci_upper(t) = flow_rate_245_mean(t) + t_critical * se;
end
% 计算均值的回归
data = flow_rate_245_mean;
time = 1:length(flow_rate_245_mean); % 假设时间是从1到1980
p = polyfit(time, data, 1); % 进行线性回归，1表示线性（一次多项式）
% 线性回归结果
slope_polyfit = p(1)*100; % 回归斜率
intercept_polyfit = p(2); % 回归截距
% 生成拟合的直线
flow_rate_585_polyfit = polyval(p, time);
% 计算上下区间
final_error_pmoc_st = ci_lower(1) - flow_rate_245_mean(1);    % 误差 = 上限 - 均值（与"均值 - 下限"结果一致）
final_error_pmoc_end = ci_lower(end) - flow_rate_245_mean(end);   
%
% 3. 绘制结果
% close all
% figure('Position',[0,0,1980,10180])
% nexttile
hold on; grid off;

% 定义年份（假设为1到86年，可替换为实际年份）
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [0, 205, 0]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

% 绘制集合平均曲线
h2 = plot(years, flow_rate_245_mean, 'Color', [0, 205, 0]./255, ...
     'LineWidth', 2.5, 'DisplayName', 'SSP2-4.5');
% 回归线
h2_1 = plot(years, flow_rate_585_polyfit, '--', 'Color', [0, 205, 0]./255, ...
     'LineWidth', 1.5);
hold on
%% SSP126
 clc
load('F:\Paper\OHC changed of L-POMC\Code\fig5_断面流量计算\data\flow_rate_126.mat')
%
% 滑动平均
% 定义滑动窗口大小（5年）
window_size = 1;
flow_rate_126 = flow_rate_126./1e6;
% 获取数据维度
[num_models, num_years] = size(flow_rate_126);

% 初始化滑动平均结果数组
flow_rate_126_mov = NaN(num_models, num_years);

% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    flow_rate_126_mov(i, :) = movmean(flow_rate_126(i, :), window_size, 'Endpoints', 'fill');
end

% 假设heat_data_delta是6×86的二维数组
% 行：18个模式，列：86年数据（时间序列）

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
flow_rate_126_mean = mean(flow_rate_126_mov, 1);  % 1×86的平均序列
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(flow_rate_126);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = flow_rate_126_mov(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = flow_rate_126_mean(t) - t_critical * se;
    ci_upper(t) = flow_rate_126_mean(t) + t_critical * se;
end
% 计算均值的回归
data = flow_rate_126_mean;
time = 1:length(flow_rate_126_mean); % 假设时间是从1到1980
p = polyfit(time, data, 1); % 进行线性回归，1表示线性（一次多项式）
% 线性回归结果
slope_polyfit = p(1)*100; % 回归斜率
intercept_polyfit = p(2); % 回归截距
% 生成拟合的直线
flow_rate_126_polyfit = polyval(p, time);
% 计算上下区间
final_error_pmoc_st = ci_lower(1) - flow_rate_126_mean(1);    % 误差 = 上限 - 均值（与"均值 - 下限"结果一致）
final_error_pmoc_end = ci_lower(end) - flow_rate_126_mean(end);   
%
% 3. 绘制结果
% close all
% figure('Position',[0,0,1980,10180])
% nexttile
% hold on; grid on;

% 定义年份（假设为1到86年，可替换为实际年份）
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [100, 149, 237]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

% 绘制集合平均曲线
h3 = plot(years, flow_rate_126_mean, 'Color', [100, 149, 237]./255, ...
     'LineWidth', 2.5, 'DisplayName', 'SSP1-2.6');
% 回归线
h3_1 = plot(years, flow_rate_126_polyfit, '--', 'Color', [100, 149, 237]./255, ...
     'LineWidth', 1.5);
hold on
% 添加图例
legend([h1, h2, h3], 'Location', 'best','FontWeight', 'normal','FontSize', 13,'FontName', 'Arial', 'Box', 'off'); % 只显示 h2 和 h4 的图例，图例分别为 "hh" 和 "is"
set(gca, 'FontName', 'Arial', 'FontSize', 13)




