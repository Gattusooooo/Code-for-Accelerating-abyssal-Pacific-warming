clear 
clc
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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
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

% heat_data_delta = zeros
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    heat_data_delta_585(i, :) = heat_data_ens_585(i, :) - heat_data_ens_585(i, 1);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 假设heat_data_delta是6×86的二维数组
% 行：18个模式，列：86年数据（时间序列）

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
ensemble_mean_585 = mean(heat_data_delta_585, 1);  % 1×86的平均序列
rate = ((ensemble_mean_585(end) - ensemble_mean_585(1))./86);
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(heat_data_delta_585);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = heat_data_delta_585(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = ensemble_mean_585(t) - t_critical * se;
    ci_upper(t) = ensemble_mean_585(t) + t_critical * se;
end
%
% 3. 绘制结果
close all
figure('Position',[0,0,1980,980])
% t = tiledlayout(1,2, 'TileSpacing','Compact');
t = tiledlayout(2,1);
nexttile
hold on; grid on;

% 定义年份（假设为1到86年，可替换为实际年份）
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [178, 34, 34]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

% 绘制集合平均曲线
h1 = plot(years, ensemble_mean_585, 'Color', [178, 34, 34]./255, ...
     'LineWidth', 3, 'DisplayName', 'SSP5-8.5');
ax = gca; % 获取当前坐标轴
ax.FontSize = 20; % 设置刻度的字体大小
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
xlabel('Year', 'FontWeight', 'normal','FontSize', 20,'FontName', 'Times New Roman', 'FontWeight', 'bold');
ylabel('OHC(ZJ)', 'FontWeight', 'normal','FontSize', 20,'FontName', 'Times New Roman', 'FontWeight', 'bold');
title('Pacific OHC below 3500 m', 'FontWeight', 'bold','FontSize', 20,'FontName', 'Times New Roman');
legend('Location', 'Best', 'FontSize', 12);
xlim([years(1), years(end)]);
% 添加图例
legend([h1], 'Location', 'best','FontWeight', 'normal','FontSize', 20,'FontName', 'Times New Roman'); % 只显示 h2 和 h4 的图例，图例分别为 "hh" 和 "is"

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

%% 245 PART
try
    first_data = load_total_heat_245(name{1});
    data_length = length(first_data);
    num_models = length(name);
    
    % 初始化二维数组 (行数=模式数量, 列数=数据长度)
    heat_data_ens_245 = zeros(num_models, data_length);
    heat_data_ens_245(1, :) = first_data;  % 存储第一个模式的数据
    
    % 批量导入剩余模式的数据
    for i = 2:num_models
        model_name = name{i};
        try
            data = load_total_heat_245(model_name);
            
            % 检查数据长度是否一致
            if length(data) ~= data_length
                error('数据长度不匹配，预期%d个元素，实际%d个', data_length, length(data));
            end
            
            heat_data_ens_245(i, :) = data;  % 按行存储每个模式的数据
            disp(['已成功导入第 ', num2str(i), '/', num2str(num_models), ' 个模式: ', model_name]);
        catch err
            warning('导入模式 %s 时出错: %s', model_name, err.message);
            % 出错时用NaN填充该行
            heat_data_ens_245(i, :) = NaN;
        end
    end
    
    % 显示导入结果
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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 单位转换为ZJ
heat_data_ens_245 = heat_data_ens_245./1e21;
% 滑动平均
% 定义滑动窗口大小（5年）
window_size = 5;

% 获取数据维度
[num_models, num_years] = size(heat_data_ens_245);

% 初始化滑动平均结果数组
heat_data_mov_245 = NaN(num_models, num_years);

% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    heat_data_mov_245(i, :) = movmean(heat_data_ens_245(i, :), window_size, 'Endpoints', 'fill');
end

% heat_data_delta = zeros
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    heat_data_delta_245(i, :) = heat_data_ens_245(i, :) - heat_data_ens_245(i, 1);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 假设heat_data_delta是6×86的二维数组
% 行：6个模式，列：86年数据（时间序列）

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
ensemble_mean_245 = mean(heat_data_delta_245, 1);  % 1×86的平均序列

% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(heat_data_delta_245);
% alpha = 0.1;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = heat_data_delta_245(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = ensemble_mean_245(t) - t_critical * se;
    ci_upper(t) = ensemble_mean_245(t) + t_critical * se;
end

% 3. 绘制结果
hold on; 
grid on;

% 定义年份（假设为1到86年，可替换为实际年份）
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
% 124, 205, 124
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [0, 205, 0]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

% 绘制集合平均曲线
h2 = plot(years, ensemble_mean_245, 'Color',[0, 205, 0]./255, ...
     'LineWidth', 3, 'DisplayName', 'SSP2-4.5');

% 添加图例
legend([h2], 'Location', 'best','FontWeight', 'normal','FontSize', 30,'FontName', 'Times New Roman'); % 只显示 h2 和 h4 的图例，图例分别为 "hh" 和 "is"
hold on

rate_245 = ((ensemble_mean_245(end) - ensemble_mean_245(1))./86)/1e21
% ylim([0 22])
%% 126 PART
try
    first_data = load_total_heat_126(name{1});
    data_length = length(first_data);
    num_models = length(name);
    
    % 初始化二维数组 (行数=模式数量, 列数=数据长度)
    heat_data_ens_126 = zeros(num_models, data_length);
    heat_data_ens_126(1, :) = first_data;  % 存储第一个模式的数据
    
    % 批量导入剩余模式的数据
    for i = 2:num_models
        model_name = name{i};
        try
            data = load_total_heat_126(model_name);
            
            % 检查数据长度是否一致
            if length(data) ~= data_length
                error('数据长度不匹配，预期%d个元素，实际%d个', data_length, length(data));
            end
            
            heat_data_ens_126(i, :) = data;  % 按行存储每个模式的数据
            disp(['已成功导入第 ', num2str(i), '/', num2str(num_models), ' 个模式: ', model_name]);
        catch err
            warning('导入模式 %s 时出错: %s', model_name, err.message);
            % 出错时用NaN填充该行
            heat_data_ens_126(i, :) = NaN;
        end
    end
    
    % 显示导入结果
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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 单位转换为ZJ
heat_data_ens_126 = heat_data_ens_126./1e21;
% 滑动平均
% 定义滑动窗口大小（5年）
window_size = 5;

% 获取数据维度
[num_models, num_years] = size(heat_data_ens_126);

% 初始化滑动平均结果数组
heat_data_mov_126 = NaN(num_models, num_years);

% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    heat_data_mov_126(i, :) = movmean(heat_data_ens_126(i, :), window_size, 'Endpoints', 'fill');
end

% heat_data_delta = zeros
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    heat_data_delta_126(i, :) = heat_data_ens_126(i, :) - heat_data_ens_126(i, 1);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 假设heat_data_delta是6×86的二维数组
% 行：6个模式，列：86年数据（时间序列）

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
ensemble_mean_126 = mean(heat_data_delta_126, 1);  % 1×86的平均序列

% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(heat_data_delta_126);
% alpha = 0.1;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = heat_data_delta_126(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = ensemble_mean_126(t) - t_critical * se;
    ci_upper(t) = ensemble_mean_126(t) + t_critical * se;
end

% 3. 绘制结果
hold on; 
grid on;

% 定义年份（假设为1到86年，可替换为实际年份）
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
% 100, 149, 237
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [100, 149, 237]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

% 绘制集合平均曲线
h3 = plot(years, ensemble_mean_126, 'Color', [100, 149, 237]./255, ...
     'LineWidth', 3, 'DisplayName', 'SSP1-2.6');

% 添加图例
legend([h1, h2, h3], 'Location', 'best','FontWeight', 'normal','FontSize', 20,'FontName', 'Times New Roman'); % 只显示 h2 和 h4 的图例，图例分别为 "hh" 和 "is"

ylim([0 46])
rate_126 = ((ensemble_mean_126(end) - ensemble_mean_126(1))./86)
%% 画图部分
% exportgraphics(gcf,'F:\CMIP6\data\20250725热含量计算（改进）\fig\OHC_ens.jpg','Resolution',900)
%% diff 一阶导数
% 假设原始数组已存在：heat_data_ens_585 (18×86)

% ------------ 步骤1：计算年份维度的一阶差分（18×85） ------------
diff_heat_data_ens_585 = diff(heat_data_ens_585, 1, 2);
diff_heat_data_ens_585 = [diff_heat_data_ens_585, NaN(size(heat_data_ens_585,1),1)];
diff_heat_data_ens_585(:,end) = diff_heat_data_ens_585(:,end-1);
%%
% 对每个模式分别计算5年滑动平均
window_size = 3;
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    diff_heat_data_ens_585_mov(i, :) = movmean(diff_heat_data_ens_585(i, :), window_size);
end

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
diff_ensemble_mean_585 = mean(diff_heat_data_ens_585_mov, 1);  % 1×86的平均序列
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(diff_heat_data_ens_585_mov);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = diff_heat_data_ens_585_mov(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = diff_ensemble_mean_585(t) - t_critical * se;
    ci_upper(t) = diff_ensemble_mean_585(t) + t_critical * se;
end
%
% 3. 绘制结果
% close all
% figure('Position',[0,0,1980,10180])
nexttile
hold on; grid on;

% 定义年份（假设为1到86年，可替换为实际年份）
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [178, 34, 34]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

% 绘制集合平均曲线
h1 = plot(years, diff_ensemble_mean_585, 'Color', [178, 34, 34]./255, ...
     'LineWidth', 3, 'DisplayName', 'SSP5-8.5');
ax = gca; % 获取当前坐标轴
ax.FontSize = 20; % 设置刻度的字体大小
ax.FontWeight = 'normal'; % 设置刻度的字体粗细（可以为 'normal' 或 'bold'）
ax.FontName = 'Microsoft YaHei UI';
box on;
ax = gca; % 获取当前坐标轴
ax.LineWidth = 0.5; % 设置边框宽度，例如设置为 2
grid on;
% ax.Color = [0.9, 0.9, 0.9 0.9];
ax.GridLineStyle = '-';
hold off
set(gca,'FontName', 'Times New Roman')

% % 设置坐标轴和标签
xlabel('Year', 'FontWeight', 'normal','FontSize', 20,'FontName', 'Times New Roman', 'FontWeight', 'bold');
ylabel('OHC Change Rate (ZJ/yr)', 'FontWeight', 'normal','FontSize', 20,'FontName', 'Times New Roman', 'FontWeight', 'bold');
title('Pacific OHC Growth Rate below 3500 m', 'FontWeight', 'bold','FontSize', 20,'FontName', 'Times New Roman');
legend('Location', 'Best', 'FontSize', 10);
xlim([years(1), years(end)]);
% 添加图例
legend([h1], 'Location', 'best','FontWeight', 'normal','FontSize', 12,'FontName', 'Times New Roman'); % 只显示 h2 和 h4 的图例，图例分别为 "hh" 和 "is"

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
%% 245 PART
% ------------ 步骤1：计算年份维度的一阶差分（18×85） ------------
diff_heat_data_ens_245 = diff(heat_data_ens_245, 1, 2);
diff_heat_data_ens_245 = [diff_heat_data_ens_245, NaN(size(heat_data_ens_245,1),1)];
diff_heat_data_ens_245(:,end) = diff_heat_data_ens_245(:,end-1);
%%
window_size = 3;
% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    diff_heat_data_ens_245_mov(i, :) = movmean(diff_heat_data_ens_245(i, :), window_size);
end

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
diff_ensemble_mean_245 = mean(diff_heat_data_ens_245_mov, 1);  % 1×86的平均序列
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(diff_heat_data_ens_245_mov);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = diff_heat_data_ens_245_mov(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = diff_ensemble_mean_245(t) - t_critical * se;
    ci_upper(t) = diff_ensemble_mean_245(t) + t_critical * se;
end
%
% 3. 绘制结果

% 填充置信区间（使用蓝色，透明度0.3）
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [0, 205, 0]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

% 绘制集合平均曲线
h2 = plot(years, diff_ensemble_mean_245, 'Color', [0, 205, 0]./255, ...
     'LineWidth', 3, 'DisplayName', 'SSP2-4.5');
hold on
%% 126 PART
% ------------ 步骤1：计算年份维度的一阶差分（18×85） ------------
diff_heat_data_ens_126 = diff(heat_data_ens_126, 1, 2);
diff_heat_data_ens_126 = [diff_heat_data_ens_126, NaN(size(heat_data_ens_126,1),1)];
diff_heat_data_ens_126(:,end) = diff_heat_data_ens_126(:,end-1);
%%
window_size = 3;
% 对每个模式分别计算5年滑动平均
for i = 1:num_models
    % 使用movmean计算滑动平均
    % 'Endpoints'参数设置为'fill'，用NaN填充首尾不足窗口长度的部分
    diff_heat_data_ens_126_mov(i, :) = movmean(diff_heat_data_ens_126(i, :), window_size);
end

% 1. 计算6个模式的集合平均（对模式进行平均，保留时间序列）
diff_ensemble_mean_126 = mean(diff_heat_data_ens_126_mov, 1);  % 1×86的平均序列
% 2. 计算每个时间点的95%置信区间（基于t分布）
[num_models, num_years] = size(diff_heat_data_ens_126_mov);
alpha = 0.05;  % 95%置信水平
ci_lower = zeros(1, num_years);  % 置信区间下限
ci_upper = zeros(1, num_years);  % 置信区间上限

for t = 1:num_years
    % 提取所有模式在第t年的数据
    yearly_data = diff_heat_data_ens_126_mov(:, t);
    
    % 计算标准误差 (SE = 标准差 / √样本量)
    se = std(yearly_data) / sqrt(num_models);
    
    % 计算t分布临界值（自由度 = 模式数量 - 1）
    t_critical = tinv(1 - alpha/2, num_models - 1);
    
    % 计算该时间点的置信区间
    ci_lower(t) = diff_ensemble_mean_126(t) - t_critical * se;
    ci_upper(t) = diff_ensemble_mean_126(t) + t_critical * se;
end
%
% 3. 绘制结果
years = 1:num_years;  % 若有实际年份，如1950:2035，可直接替换

% 填充置信区间（使用蓝色，透明度0.3）
fill([years, fliplr(years)], [ci_lower, fliplr(ci_upper)], [100, 149, 237]./255, ...
     'FaceAlpha', 0.2, 'EdgeColor', 'none', 'DisplayName', '95%置信区间');

% 绘制集合平均曲线
h3 = plot(years, diff_ensemble_mean_126, 'Color', [100, 149, 237]./255, ...
     'LineWidth', 3, 'DisplayName', 'SSP1-2.6');
ylim([0.04,0.82])
legend([h1, h2, h3], 'Location', 'best','FontWeight', 'normal','FontSize', 20,'FontName', 'Times New Roman'); % 只显示 h2 和 h4 的图例，图例分别为 "hh" 和 "is"
%%
% exportgraphics(gcf,'F:\Paper\OHC changed of L-POMC\Code\fig2_三种情景下32S以北区域OHC\OHC_growth.jpg','Resolution',900)