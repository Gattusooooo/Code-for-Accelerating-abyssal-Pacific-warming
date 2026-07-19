clear;  clc
%%
% 设定经纬度范围
lat_min = -60;  % 最小纬度
lat_max = 30;   % 最大纬度
lon_min = 120;  % 最小经度
lon_max = 210;  % 最大经度
depth_threshold = 0; % 深度阈值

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

% 读取 盐度
ncfile_2 = 'G:\CMIP6\SSP585\yeargrid\so\ensemble_mean_so_585.nc';  % 替换为你的 NetCDF 文件路径
so_subset = ncread(ncfile_2, 'so', start, count, stride);
so = so_subset;

% 读取海表面高度
% 按指定范围局部读取数据
ncfile_3 = 'F:\CMIP6\ssp585\zos\CMCC-ESM2\zos_year_CMCC-ESM2_ssp585_r1i1p1f1_gn_201501-210012_grid.nc';  % 替换为你的 NetCDF 文件路径
start = [lon_start, lat_start, 1]; % 起始点：经度、纬度、深度、时间
count = [lon_count, lat_count, Inf]; % 读取范围：经度、纬度、深度、所有时间
stride = [1, 1, 1]; % 步长（如需要跳点读取，可调整步长）
zos= ncread(ncfile_3, 'zos', start, count, stride);