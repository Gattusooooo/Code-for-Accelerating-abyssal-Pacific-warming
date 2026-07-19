clear;  clc
% 设定经纬度范围
lat_min = -89.5;  % 最小纬度
lat_max = 89.5;   % 最大纬度
lon_min = 90;  % 最小经度
lon_max = 270;  % 最大经度
depth_threshold = 3500; % 深度阈值

% 打开 NetCDF 文件
% 读取thetao
ncfile = 'G:\CMIP6\SSP585\yeargrid\thetao\ensemble_mean_thetao_585.nc';  % 替换为你的 NetCDF 文件路径
ncinfo(ncfile);
ncdisp(ncfile);
% 读取纬度、经度和深度以确定范围
lon = ncread(ncfile, 'lon'); % 经度
lat = ncread(ncfile, 'lat'); % 纬度
depth = ncread(ncfile, 'lev'); % 深度
% depth = ncread(ncfile, 'olevel'); % 深度
 
% 将经度转换为 [0, 360] 范围
% lon(lon < 0) = lon(lon < 0) + 360;

% 确定索引范围
[~, lon_start] = min(abs(lon - lon_min)); % 最接近起始经度的索引
[~, lon_end] = min(abs(lon - lon_max)); % 最接近结束经度的索引
[~, lat_start] = min(abs(lat - lat_min)); % 最接近起始纬度的索引
[~, lat_end] = min(abs(lat - lat_max)); % 最接近结束纬度的索引
[~, depth_start] = min(abs(depth - depth_threshold)); % 最接近深度阈值的索引

% 确定读取步长和尺寸
lon_count = lon_end - lon_start + 1; % 经度数据点数量
lat_count = lat_end - lat_start + 1; % 纬度数据点数量
depth_count = length(depth) - depth_start + 1; % 深度数据点数量

% 按指定范围局部读取数据
start = [lon_start, lat_start, depth_start, 1]; % 起始点：经度、纬度、深度、时间
count = [lon_count, lat_count, depth_count, Inf]; % 读取范围：经度、纬度、深度、所有时间
stride = [1, 1, 1, 1]; % 步长（如需要跳点读取，可调整步长）

thetao_subset = ncread(ncfile, 'thetao', start, count, stride);

% 提取对应的经纬度和深度
lon_subset = lon(lon_start:lon_end);
lat_subset = lat(lat_start:lat_end);
depth_subset = depth(depth_start:end);

% 流速读取
thetao = thetao_subset;
lon = lon_subset;
lat = lat_subset;
level = depth_subset;

size(thetao)
% 盐度数据读取
path = 'G:\CMIP6\SSP585\yeargrid\so\ensemble_mean_so_585.nc';
so = ncread(path,'so',start, count, stride);
% 每个经纬度网格点沿深度积分的热含量计算程序
% 输入:
%   thetao - 海水温度数据 [lon x lat x level x time]
%   so - 海水盐度数据 [lon x lat x level x time]
%   lon - 经度向量
%   lat - 纬度向量
%   level - 深度向量 (单位: m)
% 输出:
%   grid_ohc - 每个网格点的热含量 (单位: J/m²)，维度为[lon x lat x time]
%   grid_ohc_mj - 每个网格点的热含量 (单位: MJ/m²)，便于阅读

% 常数定义
cp = 3990;          % 海水定压比热容 (J/(kg·K))

% 获取数据维度
[nlon, nlat, nlevel, ntime] = size(thetao);

% 计算各深度层的厚度 (垂直方向梯形积分)
dz = zeros(nlevel, 1);
for k = 1:nlevel
    if k == 1
        % 最上层厚度：从海面到第一层中点
        dz(k) = level(k) / 2;
    elseif k == nlevel
        % 最下层厚度：从上层中点到该层中点
        dz(k) = level(k) - (level(k-1) + level(k))/2;
    else
        % 中间层厚度：相邻两层中点之差
        dz(k) = (level(k) + level(k+1))/2 - (level(k-1) + level(k))/2;
    end
end

% 初始化结果数组
grid_ohc = zeros(nlon, nlat, ntime);       % 单位: J/m²
grid_ohc_mj = zeros(nlon, nlat, ntime);    % 单位: MJ/m² (1e6 J/m²)

% 循环计算每个时间点
for t = 1:ntime
    fprintf('正在计算第 %d/%d 个时间点...\n', t, ntime);
    
    % 压力计算 (1m ≈ 1dbar)
    pressure = level;
    
    % 初始化当前时间点的热含量矩阵
    current_ohc = zeros(nlon, nlat);
    
    % 循环各深度层，累加垂直方向积分
    for k = 1:nlevel
        % 提取当前层的温度和盐度
        T = thetao(:, :, k, t);  % [lon x lat]
        S = so(:, :, k, t);      % [lon x lat]
        
        % 标记无效数据点 (含NaN)
        invalid = isnan(T) | isnan(S);
        
        % 计算海水密度 (kg/m³)
        rho = sw_dens(S, T, pressure(k));
        
        % 处理无效点
        rho(invalid) = 0;
        T(invalid) = 0;
        
        % 计算当前深度层对每个网格点的热含量贡献 (J/m²)
        % 公式: 贡献 = ρ * cp * T * dz (垂直方向单位面积积分)
        layer_contribution = rho .* cp .* T .* dz(k);
        
        % 累加至当前时间点的热含量矩阵
        current_ohc = current_ohc + layer_contribution;
    end
    
    % 存储结果
    grid_ohc(:, :, t) = current_ohc;
    grid_ohc_mj(:, :, t) = current_ohc / 1e6;  % 转换为MJ/m²
end

fprintf('\n计算完成！\n');
% fprintf('结果维度: [经度 x 纬度 x 时间]\n');
% fprintf('单位: grid_ohc (J/m²), grid_ohc_mj (MJ/m²)\n');
size(grid_ohc)
%
% 热含量时间序列线性趋势分析程序（最终修正版）
% 功能：对每个经纬度网格点的热含量时间序列进行线性回归，计算年变化率（斜率），
%       并通过95%显著性检验筛选显著变化区域
% 初始化存储线性回归结果的矩阵
dim_lon = length(lon);
dim_lat = length(lat);
dim_time  = size(grid_ohc, 3);
slope = nan(dim_lon, dim_lat); % 存储斜率
p_value = nan(dim_lon, dim_lat); % 存储显著性检验p值

% 对每个经纬度网格点的时间序列进行线性回归和显著性检测
for i = 1:dim_lon
    for j = 1:dim_lat
        % 获取当前网格点的积分结果
        series = squeeze(grid_ohc(i, j, :));
         series_mean = mean(series, 'omitmissing');
        % 如果存在足够多的非NaN数据点
        if sum(~isnan(series)) > 2
            % 对非NaN数据点进行线性回归
            valid_idx = ~isnan(series); % 有效数据点索引
            time_points = (1:dim_time)'; % 时间点
            X = [ones(sum(valid_idx), 1), time_points(valid_idx)]; % 构造回归模型矩阵
            [b, ~, ~, ~, stats] = regress(series(valid_idx), X);
            slope(i, j) = b(2); % 斜率
            p_value(i, j) = stats(3); % 显著性p值
        end
    end
end
slope = slope.*100;
slope_ohc = slope;
slope_ohc(slope_ohc==0) = nan;
% 消除局部地区的异常值
% slope_uo(:, 90:100) =0;
% 初始化 significance 为 NaN
significance = NaN(size(p_value));
% 对非 NaN 元素处理显著性
alpha  = 0.05;
is_valid = ~isnan(p_value);  % 找到非 NaN 元素
significance(is_valid & (p_value < alpha)) = 1; % 显著
significance(is_valid & (p_value >= alpha)) = 0; % 不显著
significance_ohc= significance;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% 对北极地区的slope及significance处理为nan
hanNan = 20;
slope_ohc(:, end-hanNan:end) = NaN;
significance_ohc(:, end-hanNan:end) = NaN;
%
% 获取 significance_vo 中为 1 的元素的坐标
[rows, cols] = find(significance_ohc == 1);
% 将行列索引转换为经纬度
lon_points = lon(rows);  % 对应经度
lat_points = lat(cols);  % 对应纬度
%%
save('F:\Paper\OHC changed of L-POMC\新建文件夹\SSP_热含量计算\SSP585_OHC.mat','lon','lat','slope_ohc','lon_points', 'lat_points');

%% SSP245
clear;  clc
% 设定经纬度范围
lat_min = -89.5;  % 最小纬度
lat_max = 89.5;   % 最大纬度
lon_min = 90;  % 最小经度
lon_max = 270;  % 最大经度
depth_threshold = 3500; % 深度阈值

% 打开 NetCDF 文件
% 读取thetao
ncfile = 'G:\CMIP6\SSP245\yeargrid\thetao\ensemble_mean_thetao_245.nc';  % 替换为你的 NetCDF 文件路径
ncinfo(ncfile);
ncdisp(ncfile);
% 读取纬度、经度和深度以确定范围
lon = ncread(ncfile, 'lon'); % 经度
lat = ncread(ncfile, 'lat'); % 纬度
depth = ncread(ncfile, 'lev'); % 深度
% depth = ncread(ncfile, 'olevel'); % 深度
 
% 将经度转换为 [0, 360] 范围
% lon(lon < 0) = lon(lon < 0) + 360;

% 确定索引范围
[~, lon_start] = min(abs(lon - lon_min)); % 最接近起始经度的索引
[~, lon_end] = min(abs(lon - lon_max)); % 最接近结束经度的索引
[~, lat_start] = min(abs(lat - lat_min)); % 最接近起始纬度的索引
[~, lat_end] = min(abs(lat - lat_max)); % 最接近结束纬度的索引
[~, depth_start] = min(abs(depth - depth_threshold)); % 最接近深度阈值的索引

% 确定读取步长和尺寸
lon_count = lon_end - lon_start + 1; % 经度数据点数量
lat_count = lat_end - lat_start + 1; % 纬度数据点数量
depth_count = length(depth) - depth_start + 1; % 深度数据点数量

% 按指定范围局部读取数据
start = [lon_start, lat_start, depth_start, 1]; % 起始点：经度、纬度、深度、时间
count = [lon_count, lat_count, depth_count, Inf]; % 读取范围：经度、纬度、深度、所有时间
stride = [1, 1, 1, 1]; % 步长（如需要跳点读取，可调整步长）

thetao_subset = ncread(ncfile, 'thetao', start, count, stride);

% 提取对应的经纬度和深度
lon_subset = lon(lon_start:lon_end);
lat_subset = lat(lat_start:lat_end);
depth_subset = depth(depth_start:end);

% 流速读取
thetao = thetao_subset;
lon = lon_subset;
lat = lat_subset;
level = depth_subset;

size(thetao)
% 盐度数据读取
path = 'G:\CMIP6\SSP245\yeargrid\so\ensemble_mean_so_245.nc';
so = ncread(path,'so',start, count, stride);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 每个经纬度网格点沿深度积分的热含量计算程序
% 输入:
%   thetao - 海水温度数据 [lon x lat x level x time]
%   so - 海水盐度数据 [lon x lat x level x time]
%   lon - 经度向量
%   lat - 纬度向量
%   level - 深度向量 (单位: m)
% 输出:
%   grid_ohc - 每个网格点的热含量 (单位: J/m²)，维度为[lon x lat x time]
%   grid_ohc_mj - 每个网格点的热含量 (单位: MJ/m²)，便于阅读

% 常数定义
cp = 3990;          % 海水定压比热容 (J/(kg·K))

% 获取数据维度
[nlon, nlat, nlevel, ntime] = size(thetao);

% 计算各深度层的厚度 (垂直方向梯形积分)
dz = zeros(nlevel, 1);
for k = 1:nlevel
    if k == 1
        % 最上层厚度：从海面到第一层中点
        dz(k) = level(k) / 2;
    elseif k == nlevel
        % 最下层厚度：从上层中点到该层中点
        dz(k) = level(k) - (level(k-1) + level(k))/2;
    else
        % 中间层厚度：相邻两层中点之差
        dz(k) = (level(k) + level(k+1))/2 - (level(k-1) + level(k))/2;
    end
end

% 初始化结果数组
grid_ohc = zeros(nlon, nlat, ntime);       % 单位: J/m²
grid_ohc_mj = zeros(nlon, nlat, ntime);    % 单位: MJ/m² (1e6 J/m²)

% 循环计算每个时间点
for t = 1:ntime
    fprintf('正在计算第 %d/%d 个时间点...\n', t, ntime);
    
    % 压力计算 (1m ≈ 1dbar)
    pressure = level;
    
    % 初始化当前时间点的热含量矩阵
    current_ohc = zeros(nlon, nlat);
    
    % 循环各深度层，累加垂直方向积分
    for k = 1:nlevel
        % 提取当前层的温度和盐度
        T = thetao(:, :, k, t);  % [lon x lat]
        S = so(:, :, k, t);      % [lon x lat]
        
        % 标记无效数据点 (含NaN)
        invalid = isnan(T) | isnan(S);
        
        % 计算海水密度 (kg/m³)
        rho = sw_dens(S, T, pressure(k));
        
        % 处理无效点
        rho(invalid) = 0;
        T(invalid) = 0;
        
        % 计算当前深度层对每个网格点的热含量贡献 (J/m²)
        % 公式: 贡献 = ρ * cp * T * dz (垂直方向单位面积积分)
        layer_contribution = rho .* cp .* T .* dz(k);
        
        % 累加至当前时间点的热含量矩阵
        current_ohc = current_ohc + layer_contribution;
    end
    
    % 存储结果
    grid_ohc(:, :, t) = current_ohc;
    grid_ohc_mj(:, :, t) = current_ohc / 1e6;  % 转换为MJ/m²
end

fprintf('\n计算完成！\n');
% fprintf('结果维度: [经度 x 纬度 x 时间]\n');
% fprintf('单位: grid_ohc (J/m²), grid_ohc_mj (MJ/m²)\n');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
size(grid_ohc)
%
% 热含量时间序列线性趋势分析程序（最终修正版）
% 功能：对每个经纬度网格点的热含量时间序列进行线性回归，计算年变化率（斜率），
%       并通过95%显著性检验筛选显著变化区域
% 初始化存储线性回归结果的矩阵
dim_lon = length(lon);
dim_lat = length(lat);
dim_time  = size(grid_ohc, 3);
slope = nan(dim_lon, dim_lat); % 存储斜率
p_value = nan(dim_lon, dim_lat); % 存储显著性检验p值

% 对每个经纬度网格点的时间序列进行线性回归和显著性检测
for i = 1:dim_lon
    for j = 1:dim_lat
        % 获取当前网格点的积分结果
        series = squeeze(grid_ohc(i, j, :));
         series_mean = mean(series, 'omitmissing');
        % 如果存在足够多的非NaN数据点
        if sum(~isnan(series)) > 2
            % 对非NaN数据点进行线性回归
            valid_idx = ~isnan(series); % 有效数据点索引
            time_points = (1:dim_time)'; % 时间点
            X = [ones(sum(valid_idx), 1), time_points(valid_idx)]; % 构造回归模型矩阵
            [b, ~, ~, ~, stats] = regress(series(valid_idx), X);
            slope(i, j) = b(2); % 斜率
            p_value(i, j) = stats(3); % 显著性p值
        end
    end
end
slope = slope.*100;
slope_ohc = slope;
slope_ohc(slope_ohc==0) = nan;
% 消除局部地区的异常值
% slope_uo(:, 90:100) =0;
% 初始化 significance 为 NaN
significance = NaN(size(p_value));
% 对非 NaN 元素处理显著性
alpha  = 0.05;
is_valid = ~isnan(p_value);  % 找到非 NaN 元素
significance(is_valid & (p_value < alpha)) = 1; % 显著
significance(is_valid & (p_value >= alpha)) = 0; % 不显著
significance_ohc= significance;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% 对北极地区的slope及significance处理为nan
hanNan = 20;
slope_ohc(:, end-hanNan:end) = NaN;
significance_ohc(:, end-hanNan:end) = NaN;
%
% 获取 significance_vo 中为 1 的元素的坐标
[rows, cols] = find(significance_ohc == 1);
% 将行列索引转换为经纬度
lon_points = lon(rows);  % 对应经度
lat_points = lat(cols);  % 对应纬度
%%
save('F:\Paper\OHC changed of L-POMC\新建文件夹\SSP_热含量计算\SSP245_OHC.mat','lon','lat','slope_ohc','lon_points', 'lat_points');

%% SSP126
clear;  clc
% 设定经纬度范围
lat_min = -89.5;  % 最小纬度
lat_max = 89.5;   % 最大纬度
lon_min = 90;  % 最小经度
lon_max = 270;  % 最大经度
depth_threshold = 3500; % 深度阈值

% 打开 NetCDF 文件
% 读取thetao
ncfile = 'G:\CMIP6\SSP126\yeargrid\thetao\ensemble_mean_thetao_126.nc';  % 替换为你的 NetCDF 文件路径
ncinfo(ncfile);
ncdisp(ncfile);
% 读取纬度、经度和深度以确定范围
lon = ncread(ncfile, 'lon'); % 经度
lat = ncread(ncfile, 'lat'); % 纬度
depth = ncread(ncfile, 'lev'); % 深度
% depth = ncread(ncfile, 'olevel'); % 深度
 
% 将经度转换为 [0, 360] 范围
% lon(lon < 0) = lon(lon < 0) + 360;

% 确定索引范围
[~, lon_start] = min(abs(lon - lon_min)); % 最接近起始经度的索引
[~, lon_end] = min(abs(lon - lon_max)); % 最接近结束经度的索引
[~, lat_start] = min(abs(lat - lat_min)); % 最接近起始纬度的索引
[~, lat_end] = min(abs(lat - lat_max)); % 最接近结束纬度的索引
[~, depth_start] = min(abs(depth - depth_threshold)); % 最接近深度阈值的索引

% 确定读取步长和尺寸
lon_count = lon_end - lon_start + 1; % 经度数据点数量
lat_count = lat_end - lat_start + 1; % 纬度数据点数量
depth_count = length(depth) - depth_start + 1; % 深度数据点数量

% 按指定范围局部读取数据
start = [lon_start, lat_start, depth_start, 1]; % 起始点：经度、纬度、深度、时间
count = [lon_count, lat_count, depth_count, Inf]; % 读取范围：经度、纬度、深度、所有时间
stride = [1, 1, 1, 1]; % 步长（如需要跳点读取，可调整步长）

thetao_subset = ncread(ncfile, 'thetao', start, count, stride);

% 提取对应的经纬度和深度
lon_subset = lon(lon_start:lon_end);
lat_subset = lat(lat_start:lat_end);
depth_subset = depth(depth_start:end);

% 流速读取
thetao = thetao_subset;
lon = lon_subset;
lat = lat_subset;
level = depth_subset;

size(thetao)
% 盐度数据读取
path = 'G:\CMIP6\SSP126\yeargrid\so\ensemble_mean_so_126.nc';
so = ncread(path,'so',start, count, stride);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 每个经纬度网格点沿深度积分的热含量计算程序
% 输入:
%   thetao - 海水温度数据 [lon x lat x level x time]
%   so - 海水盐度数据 [lon x lat x level x time]
%   lon - 经度向量
%   lat - 纬度向量
%   level - 深度向量 (单位: m)
% 输出:
%   grid_ohc - 每个网格点的热含量 (单位: J/m²)，维度为[lon x lat x time]
%   grid_ohc_mj - 每个网格点的热含量 (单位: MJ/m²)，便于阅读

% 常数定义
cp = 3990;          % 海水定压比热容 (J/(kg·K))

% 获取数据维度
[nlon, nlat, nlevel, ntime] = size(thetao);

% 计算各深度层的厚度 (垂直方向梯形积分)
dz = zeros(nlevel, 1);
for k = 1:nlevel
    if k == 1
        % 最上层厚度：从海面到第一层中点
        dz(k) = level(k) / 2;
    elseif k == nlevel
        % 最下层厚度：从上层中点到该层中点
        dz(k) = level(k) - (level(k-1) + level(k))/2;
    else
        % 中间层厚度：相邻两层中点之差
        dz(k) = (level(k) + level(k+1))/2 - (level(k-1) + level(k))/2;
    end
end

% 初始化结果数组
grid_ohc = zeros(nlon, nlat, ntime);       % 单位: J/m²
grid_ohc_mj = zeros(nlon, nlat, ntime);    % 单位: MJ/m² (1e6 J/m²)

% 循环计算每个时间点
for t = 1:ntime
    fprintf('正在计算第 %d/%d 个时间点...\n', t, ntime);
    
    % 压力计算 (1m ≈ 1dbar)
    pressure = level;
    
    % 初始化当前时间点的热含量矩阵
    current_ohc = zeros(nlon, nlat);
    
    % 循环各深度层，累加垂直方向积分
    for k = 1:nlevel
        % 提取当前层的温度和盐度
        T = thetao(:, :, k, t);  % [lon x lat]
        S = so(:, :, k, t);      % [lon x lat]
        
        % 标记无效数据点 (含NaN)
        invalid = isnan(T) | isnan(S);
        
        % 计算海水密度 (kg/m³)
        rho = sw_dens(S, T, pressure(k));
        
        % 处理无效点
        rho(invalid) = 0;
        T(invalid) = 0;
        
        % 计算当前深度层对每个网格点的热含量贡献 (J/m²)
        % 公式: 贡献 = ρ * cp * T * dz (垂直方向单位面积积分)
        layer_contribution = rho .* cp .* T .* dz(k);
        
        % 累加至当前时间点的热含量矩阵
        current_ohc = current_ohc + layer_contribution;
    end
    
    % 存储结果
    grid_ohc(:, :, t) = current_ohc;
    grid_ohc_mj(:, :, t) = current_ohc / 1e6;  % 转换为MJ/m²
end

fprintf('\n计算完成！\n');
% fprintf('结果维度: [经度 x 纬度 x 时间]\n');
% fprintf('单位: grid_ohc (J/m²), grid_ohc_mj (MJ/m²)\n');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
size(grid_ohc)
%
% 热含量时间序列线性趋势分析程序（最终修正版）
% 功能：对每个经纬度网格点的热含量时间序列进行线性回归，计算年变化率（斜率），
%       并通过95%显著性检验筛选显著变化区域
% 初始化存储线性回归结果的矩阵
dim_lon = length(lon);
dim_lat = length(lat);
dim_time  = size(grid_ohc, 3);
slope = nan(dim_lon, dim_lat); % 存储斜率
p_value = nan(dim_lon, dim_lat); % 存储显著性检验p值

% 对每个经纬度网格点的时间序列进行线性回归和显著性检测
for i = 1:dim_lon
    for j = 1:dim_lat
        % 获取当前网格点的积分结果
        series = squeeze(grid_ohc(i, j, :));
         series_mean = mean(series, 'omitmissing');
        % 如果存在足够多的非NaN数据点
        if sum(~isnan(series)) > 2
            % 对非NaN数据点进行线性回归
            valid_idx = ~isnan(series); % 有效数据点索引
            time_points = (1:dim_time)'; % 时间点
            X = [ones(sum(valid_idx), 1), time_points(valid_idx)]; % 构造回归模型矩阵
            [b, ~, ~, ~, stats] = regress(series(valid_idx), X);
            slope(i, j) = b(2); % 斜率
            p_value(i, j) = stats(3); % 显著性p值
        end
    end
end
slope = slope.*100;
slope_ohc = slope;
slope_ohc(slope_ohc==0) = nan;
% 消除局部地区的异常值
% slope_uo(:, 90:100) =0;
% 初始化 significance 为 NaN
significance = NaN(size(p_value));
% 对非 NaN 元素处理显著性
alpha  = 0.05;
is_valid = ~isnan(p_value);  % 找到非 NaN 元素
significance(is_valid & (p_value < alpha)) = 1; % 显著
significance(is_valid & (p_value >= alpha)) = 0; % 不显著
significance_ohc= significance;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% 对北极地区的slope及significance处理为nan
hanNan = 20;
slope_ohc(:, end-hanNan:end) = NaN;
significance_ohc(:, end-hanNan:end) = NaN;
%
% 获取 significance_vo 中为 1 的元素的坐标
[rows, cols] = find(significance_ohc == 1);
% 将行列索引转换为经纬度
lon_points = lon(rows);  % 对应经度
lat_points = lat(cols);  % 对应纬度
%%
save('F:\Paper\OHC changed of L-POMC\新建文件夹\SSP_热含量计算\SSP126_OHC.mat','lon','lat','slope_ohc','lon_points', 'lat_points');