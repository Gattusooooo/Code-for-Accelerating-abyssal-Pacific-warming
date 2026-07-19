clear
clc
name = {'BCC-CSM2-MR','CanESM5-1','CAS-ESM2-0', 'CMCC-CM2-SR5','CMCC-ESM2','CNRM-CM6-1','CNRM-ESM2-1','EC-Earth3-Veg-LR', 'FGOALS-f3-L', 'FGOALS-g3','GISS-E2-1-G','HadGEM3-GC31-LL','IPSL-CM6A-LR', 'MIROC6', 'MIROC-ES2H','MIROC-ES2L','UKESM1-0-LL', 'GISS-E2-2-G', 'NESM3'};
% generate_model_paths_thetao 产生nc文件路径, 导入;
paths_thetao = generate_model_paths_thetao(name);
paths_so = generate_model_paths_so(name);
% 正确路径
% ncinfo(path)
%%
clc
for i = 1:length(name)
% i = 1;
ncfile_thetao = paths_thetao{i};
ncfile_so = paths_so{i};
%
clc
% 设定经纬度范围
lat_min = -80;  % 最小纬度
lat_max = 60;   % 最大纬度
lon_min = 120;  % 最小经度
lon_max = 250;  % 最大经度
depth_threshold = 3500; % 深度阈值
%
ncinfo(ncfile_thetao);
% ncdisp(ncfile_thetao);
% 读取纬度、经度和深度以确定范围
lon = ncread(ncfile_thetao, 'lon'); % 经度
lat = ncread(ncfile_thetao, 'lat'); % 纬度
% depth = ncread(ncfile_thetao, 'lev'); % 深度
depth = ncread(ncfile_thetao, 'olevel'); % 深度
 
% 将经度转换为 [0, 360] 范围
% lon(lon < 0) = lon(lon < 0) + 360;

% 确定索引范围qq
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

thetao_subset = ncread(ncfile_thetao, 'thetao', start, count, stride);

% 提取对应的经纬度和深度
lon_subset = lon(lon_start:lon_end);
lat_subset = lat(lat_start:lat_end);
depth_subset = depth(depth_start:end);

% 流速读取
thetao = thetao_subset;
lon = lon_subset;
lat = lat_subset;
level = depth_subset;

% 读取 盐度
so_subset = ncread(ncfile_so, 'so', start, count, stride);
so = so_subset;

% 计算指定区域的海洋热含量（三维积分）
% 输入:
%   thetao - 海水位温 (lon×lat×level×time)
%   so - 盐度 (lon×lat×level×time)
%   lon - 经度向量
%   lat - 纬度向量
%   level - 深度向量 (单位: 米)
%   lon_range - 经度范围 [min_lon, max_lon] (可选)
%   lat_range - 纬度范围 [min_lat, max_lat] (可选)
% 输出:
%   total_heat - 总热含量 (时间序列)
%   grid_heat - 每个网格点的热含量贡献 (lon×lat×time)

[total_heat, grid_heat] = calculate_region_heat_content(thetao, so, lon, lat, level);
% 存储
storage_paths = generate_storage_paths(name);
% storage_paths = storage_paths{1};
save(storage_paths{i}, 'total_heat')
end

