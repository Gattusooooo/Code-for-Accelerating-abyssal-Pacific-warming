clear 
clc
% 定义所有模式名称
name = {'BCC-CSM2-MR','CanESM5-1','CAS-ESM2-0', 'CMCC-CM2-SR5','CMCC-ESM2','CNRM-CM6-1','CNRM-ESM2-1','EC-Earth3-Veg-LR', 'FGOALS-f3-L', 'FGOALS-g3','GISS-E2-1-G','HadGEM3-GC31-LL','IPSL-CM6A-LR', 'MIROC6', 'MIROC-ES2H','MIROC-ES2L','UKESM1-0-LL', 'GISS-E2-2-G', 'NESM3'};
% 先导入第一个模式的数据以确定维度
try
    first_data = load_flux_heat_585(name{1});
    data_length = length(first_data);
    num_models = length(name);
    
    % 初始化二维数组 (行数=模式数量, 列数=数据长度)
    flux_data_ens_585 = zeros(num_models, data_length);
    flux_data_ens_585(1, :) = first_data;  % 存储第一个模式的数据
    
    % 批量导入剩余模式的数据
    for i = 2:num_models
        model_name = name{i};
        try
            data = load_flux_heat_585(model_name);
            
            % 检查数据长度是否一致
            if length(data) ~= data_length
                error('数据长度不匹配，预期%d个元素，实际%d个', data_length, length(data));
            end
            
            flux_data_ens_585(i, :) = data;  % 按行存储每个模式的数据
            disp(['已成功导入第 ', num2str(i), '/', num2str(num_models), ' 个模式: ', model_name]);
        catch err
            warning('导入模式 %s 时出错: %s', model_name, err.message);
            % 出错时用NaN填充该行
            flux_data_ens_585(i, :) = NaN;
        end
    end
    
    % 显示导入结果
    disp(' ');
    disp('批量导入完成，二维数组信息:');
    disp(['数组维度: ', num2str(size(flux_data_ens_585))]);
    disp('各行对应的模式:');
    for i = 1:num_models
        disp(['第', num2str(i), '行: ', name{i}]);
    end
catch err
    error('初始化失败: %s', err.message);
end

% === 输出结果: 通过断面的 相对 热输运量 ===
% fprintf('86 年累计通过断面的热量：%.3e J\n', total_Q86);
seconds_per_year = 365 * 24 * 3600;  % 每年秒数（不计闰年）
flux_ens_ref_585 = flux_data_ens_585.* seconds_per_year;    % 单位：J
% 单位转换为ZJ
flux_ens_ref_585 = flux_ens_ref_585./1e21; % 单位：ZJ
%%
% 滑动平均
% 定义滑动窗口大小（5年）
window_size = 1;

% 获取数据维度
[num_models, num_years] = size(flux_ens_ref_585);

% 初始化滑动平均结果数组
flux_ens_ref_585_mov = NaN(num_models, num_years);

% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    flux_ens_ref_585_mov(i, :) = movmean(flux_ens_ref_585(i, :), window_size, 'Endpoints', 'fill').*100;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 假设heat_data_delta是6×86的二维数组
% 行：18个模式，列：86年数据（时间序列）

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
ensemble_mean_flux_585 = mean(flux_ens_ref_585_mov, 1);  % 1×86的平均序列
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(flux_ens_ref_585);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = flux_ens_ref_585_mov(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = ensemble_mean_flux_585(t) - t_critical * se;
    ci_upper(t) = ensemble_mean_flux_585(t) + t_critical * se;
end
% 计算均值的回归
data = ensemble_mean_flux_585;
time = 1:length(ensemble_mean_flux_585); % 假设时间是从1到1980
p = polyfit(time, data, 1); % 进行线性回归，1表示线性（一次多项式）
% 线性回归结果
slope_polyfit = p(1)*100; % 回归斜率
intercept_polyfit = p(2); % 回归截距
% 生成拟合的直线
ensemble_mean_flux_585_polyfit = polyval(p, time);
% 计算上下区间
ensemble_mean_flux_585(1)
ensemble_mean_flux_585(end)
final_error_pmoc_st = ci_lower(1) - ensemble_mean_flux_585(1);    % 误差 = 上限 - 均值（与"均值 - 下限"结果一致）
final_error_pmoc_end = ci_lower(end) - ensemble_mean_flux_585(end);   
%% 3. 绘制结果
close all
% figure('Position',[0,0,1000,500])
% t = tiledlayout(1,3, 'TileSpacing','Compact');
% tiledlayout(3, 1, 'TileSpacing','compact', 'Padding', 'Compact');
% t = tiledlayout(2,1);
% ========== 核心：3行1列主布局（前两行单图，最后一行需特殊处理）==========
% 创建白色背景的固定尺寸窗口（避免手动拉伸影响布局）
fig = figure('Color', 'w', 'Position', [100, 100, 900, 800]);
ti = tiledlayout(fig, 3, 1, ...  % ← 3行1列基础结构
    'TileSpacing', 'compact', ...
    'Padding', 'compact');
ax1 = nexttile(1);  % 占据第1行
hold on; grid on;

% 定义年份（假设为1到86年，可替换为实际年份）
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [255, 34, 34]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

hold on
% 绘制集合平均曲线
h1_lpmoc = plot(years, ensemble_mean_flux_585, 'Color', [255, 34, 34]./255, ...
     'LineWidth', 2.5, 'DisplayName', 'SSP5-8.5');
hold on
% 回归曲线
plot(years, ensemble_mean_flux_585_polyfit, '--', 'Color', [255, 34, 34]./255, ...
     'LineWidth', 1.5, 'DisplayName', 'Q_{L-PMOC}');
hold on
ax = gca; % 获取当前坐标轴
ax.FontSize = 13; % 设置刻度的字体大小
ax.FontWeight = 'normal'; % 设置刻度的字体粗细（可以为 'normal' 或 'bold'）
ax.FontName = 'Microsoft YaHei UI';
box on;
ax = gca; % 获取当前坐标轴
ax.LineWidth = 0.5; % 设置边框宽度，例如设置为 2
grid on;
% ax.Color = [0.9, 0.9, 0.9 0.9];
ax.GridLineStyle = "-";
% ax.XAxis.TickDirection = 'out'; % 仅X轴刻度朝外
% ax.YAxis.TickDirection = 'out'; % 仅Y轴刻度朝外
hold off
set(gca,'FontName', 'Times New Roman')

% % 设置坐标轴和标签
xlabel('Year', 'FontWeight', 'normal','FontSize', 13,'FontName', 'Times New Roman', 'FontWeight', 'normal');
ylabel('Cooling Capacity (ZJ/century)', 'FontWeight', 'normal','FontSize', 13,'FontName', 'Times New Roman', 'FontWeight', 'normal');
title('Cooling Capacity of L-PMOC (H_{L-PMOC})', 'FontWeight', 'normal','FontSize', 13,'FontName', 'Times New Roman');
legend('Location', 'Best', 'FontSize', 13);
xlim([years(1), years(end)]);
% 添加图例
% legend([h1_lpmoc], 'Location', 'best','FontWeight', 'normal','FontSize', 20,'FontName', 'Times New Roman'); % 只显示 h2 和 h4 的图例，图例分别为 "hh" 和 "is"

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
% 添加零刻线
plot(years, zeros(size(years)), 'k--', 'LineWidth', 2);
hold on

% 添加左上角标注"a"
text(0, 1.08, 'a', ...
    'Units', 'Normalized', ...  % 归一化坐标（不受图大小影响）
    'FontSize', 17, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');
%% SSP245
% clear 
clc
% 定义所有模式名称
name = {'BCC-CSM2-MR','CanESM5-1','CAS-ESM2-0', 'CMCC-CM2-SR5','CMCC-ESM2','CNRM-CM6-1','CNRM-ESM2-1','EC-Earth3-Veg-LR', 'FGOALS-f3-L', 'FGOALS-g3','GISS-E2-1-G','HadGEM3-GC31-LL','IPSL-CM6A-LR', 'MIROC6', 'MIROC-ES2H','MIROC-ES2L','UKESM1-0-LL', 'GISS-E2-2-G', 'NESM3'};
% 先导入第一个模式的数据以确定维度
try
    first_data = load_flux_heat_245(name{1});
    data_length = length(first_data);
    num_models = length(name);
    
    % 初始化二维数组 (行数=模式数量, 列数=数据长度)
    flux_data_ens_245 = zeros(num_models, data_length);
    flux_data_ens_245(1, :) = first_data;  % 存储第一个模式的数据
    
    % 批量导入剩余模式的数据
    for i = 2:num_models
        model_name = name{i};
        try
            data = load_flux_heat_245(model_name);
            
            % 检查数据长度是否一致
            if length(data) ~= data_length
                error('数据长度不匹配，预期%d个元素，实际%d个', data_length, length(data));
            end
            
            flux_data_ens_245(i, :) = data;  % 按行存储每个模式的数据
            disp(['已成功导入第 ', num2str(i), '/', num2str(num_models), ' 个模式: ', model_name]);
        catch err
            warning('导入模式 %s 时出错: %s', model_name, err.message);
            % 出错时用NaN填充该行
            flux_data_ens_245(i, :) = NaN;
        end
    end
    
    % 显示导入结果
    disp(' ');
    disp('批量导入完成，二维数组信息:');
    disp(['数组维度: ', num2str(size(flux_data_ens_245))]);
    disp('各行对应的模式:');
    for i = 1:num_models
        disp(['第', num2str(i), '行: ', name{i}]);
    end
catch err
    error('初始化失败: %s', err.message);
end

% === 输出结果: 通过断面的 相对 热输运量 ===
% fprintf('86 年累计通过断面的热量：%.3e J\n', total_Q86);
seconds_per_year = 365 * 24 * 3600;  % 每年秒数（不计闰年）
flux_ens_ref_245 = flux_data_ens_245.* seconds_per_year;    % 单位：J
% 单位转换为ZJ
flux_ens_ref_245 = flux_ens_ref_245./1e21; % 单位：ZJ
%
% 滑动平均
% 定义滑动窗口大小（5年）
window_size = 1;

% 获取数据维度
[num_models, num_years] = size(flux_ens_ref_245);

% 初始化滑动平均结果数组
flux_ens_ref_245_mov = NaN(num_models, num_years);

% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    flux_ens_ref_245_mov(i, :) = movmean(flux_ens_ref_245(i, :), window_size, 'Endpoints', 'fill').*100;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 假设heat_data_delta是6×86的二维数组
% 行：18个模式，列：86年数据（时间序列）

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
ensemble_mean_flux_245 = mean(flux_ens_ref_245_mov, 1);  % 1×86的平均序列
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(flux_ens_ref_245);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = flux_ens_ref_245_mov(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = ensemble_mean_flux_245(t) - t_critical * se;
    ci_upper(t) = ensemble_mean_flux_245(t) + t_critical * se;
end
% 计算均值的回归
data = ensemble_mean_flux_245;
time = 1:length(ensemble_mean_flux_245); % 假设时间是从1到1980
p = polyfit(time, data, 1); % 进行线性回归，1表示线性（一次多项式）
% 线性回归结果
slope_polyfit = p(1)*100; % 回归斜率
intercept_polyfit = p(2); % 回归截距
% 生成拟合的直线
ensemble_mean_flux_245_polyfit = polyval(p, time);
% 计算上下区间
ensemble_mean_flux_245(1)
ensemble_mean_flux_245(end)
final_error_pmoc_st = ci_lower(1) - ensemble_mean_flux_245(1);    % 误差 = 上限 - 均值（与"均值 - 下限"结果一致）
final_error_pmoc_end = ci_lower(end) - ensemble_mean_flux_245(end);   
% 3. 绘制结果
% close all
% figure('Position',[0,0,1980,980])
% t = tiledlayout(1,2, 'TileSpacing','Compact');
% t = tiledlayout(2,1);
% nexttile
hold on; grid off;

% 定义年份（假设为1到86年，可替换为实际年份）
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [100, 100, 255]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

hold on
% 绘制集合平均曲线
h2_lpmoc = plot(years, ensemble_mean_flux_245, 'Color', [100, 149, 237]./255, ...
     'LineWidth', 2.5, 'DisplayName', 'SSP2-4.5');
hold on
% 回归曲线
plot(years, ensemble_mean_flux_245_polyfit, '--', 'Color', [100, 149, 237]./255, ...
     'LineWidth', 1.5, 'DisplayName', 'Q_{L-PMOC}');
%% SSP126
% clear 
clc
% 定义所有模式名称
name = {'BCC-CSM2-MR','CanESM5-1','CAS-ESM2-0', 'CMCC-CM2-SR5','CMCC-ESM2','CNRM-CM6-1','CNRM-ESM2-1','EC-Earth3-Veg-LR', 'FGOALS-f3-L', 'FGOALS-g3','GISS-E2-1-G','HadGEM3-GC31-LL','IPSL-CM6A-LR', 'MIROC6', 'MIROC-ES2H','MIROC-ES2L','UKESM1-0-LL', 'GISS-E2-2-G', 'NESM3'};% 先导入第一个模式的数据以确定维度
try
    first_data = load_flux_heat_126(name{1});
    data_length = length(first_data);
    num_models = length(name);
    
    % 初始化二维数组 (行数=模式数量, 列数=数据长度)
    flux_data_ens_126 = zeros(num_models, data_length);
    flux_data_ens_126(1, :) = first_data;  % 存储第一个模式的数据
    
    % 批量导入剩余模式的数据
    for i = 2:num_models
        model_name = name{i};
        try
            data = load_flux_heat_126(model_name);
            
            % 检查数据长度是否一致
            if length(data) ~= data_length
                error('数据长度不匹配，预期%d个元素，实际%d个', data_length, length(data));
            end
            
            flux_data_ens_126(i, :) = data;  % 按行存储每个模式的数据
            disp(['已成功导入第 ', num2str(i), '/', num2str(num_models), ' 个模式: ', model_name]);
        catch err
            warning('导入模式 %s 时出错: %s', model_name, err.message);
            % 出错时用NaN填充该行
            flux_data_ens_126(i, :) = NaN;
        end
    end
    
    % 显示导入结果
    disp(' ');
    disp('批量导入完成，二维数组信息:');
    disp(['数组维度: ', num2str(size(flux_data_ens_126))]);
    disp('各行对应的模式:');
    for i = 1:num_models
        disp(['第', num2str(i), '行: ', name{i}]);
    end
catch err
    error('初始化失败: %s', err.message);
end

% === 输出结果: 通过断面的 相对 热输运量 ===
% fprintf('86 年累计通过断面的热量：%.3e J\n', total_Q86);
seconds_per_year = 365 * 24 * 3600;  % 每年秒数（不计闰年）
flux_ens_ref_126 = flux_data_ens_126.* seconds_per_year;    % 单位：J
% 单位转换为ZJ
flux_ens_ref_126 = flux_ens_ref_126./1e21; % 单位：ZJ
%
% 滑动平均
% 定义滑动窗口大小（5年）
window_size = 1;

% 获取数据维度
[num_models, num_years] = size(flux_ens_ref_126);

% 初始化滑动平均结果数组
flux_ens_ref_126_mov = NaN(num_models, num_years);

% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    flux_ens_ref_126_mov(i, :) = movmean(flux_ens_ref_126(i, :), window_size, 'Endpoints', 'fill').*100;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 假设heat_data_delta是6×86的二维数组
% 行：18个模式，列：86年数据（时间序列）

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
ensemble_mean_flux_126 = mean(flux_ens_ref_126_mov, 1);  % 1×86的平均序列
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(flux_ens_ref_126);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = flux_ens_ref_126_mov(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = ensemble_mean_flux_126(t) - t_critical * se;
    ci_upper(t) = ensemble_mean_flux_126(t) + t_critical * se;
end
% 计算均值的回归
data = ensemble_mean_flux_126;
time = 1:length(ensemble_mean_flux_126); % 假设时间是从1到1980
p = polyfit(time, data, 1); % 进行线性回归，1表示线性（一次多项式）
% 线性回归结果
slope_polyfit = p(1)*100; % 回归斜率
intercept_polyfit = p(2); % 回归截距
% 生成拟合的直线
ensemble_mean_flux_126_polyfit = polyval(p, time);
% 计算上下区间
ensemble_mean_flux_126(1)
ensemble_mean_flux_126(end)
final_error_pmoc_st = ci_lower(1) - ensemble_mean_flux_126(1);    % 误差 = 上限 - 均值（与"均值 - 下限"结果一致）
final_error_pmoc_end = ci_lower(end) - ensemble_mean_flux_126(end);   
% 3. 绘制结果
% close all
% figure('Position',[0,0,1980,980])
% t = tiledlayout(1,2, 'TileSpacing','Compact');
% t = tiledlayout(2,1);
% nexttile
hold on; grid off;

% 定义年份（假设为1到86年，可替换为实际年份）
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [0, 205, 0]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

hold on
% 绘制集合平均曲线
h3_lpmoc = plot(years, ensemble_mean_flux_126, 'Color', [0, 205, 0]./255, ...
     'LineWidth', 2.5, 'DisplayName', 'SSP1-2.6');
hold on
% 回归曲线
plot(years, ensemble_mean_flux_126_polyfit, '--', 'Color', [0, 205, 0]./255, ...
     'LineWidth', 1.5, 'DisplayName', 'Q_{L-PMOC}');
legend([h1_lpmoc, h2_lpmoc, h3_lpmoc], 'Box','off', 'FontSize', 13)
ylim([-40, 2])
set(gca, 'FontName', 'Arial', 'FontSize', 13)