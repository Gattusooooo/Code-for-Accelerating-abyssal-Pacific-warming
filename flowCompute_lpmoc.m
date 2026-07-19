% 流量计算程序
function flow_rate = flowCompute_lpmoc(data,longitude,latitude,depth)
% 假设已有的变量
% data: 深度 * 经度 * 时间的三维流速数据
% depth: 深度向的数组，单位为米，例如 depth = [0; 10; 20; ...] 要求是一个列向量
% longitude: 经度向的数组，单位为度，例如 longitude = [120, 120.5, 121, ...] 要求是一个行向量
% latitude: 断面纬度，单位为度

% 地球半径（米）
earth_radius = 6371000;

% 计算经度间距（单位为米）
lon_diff = diff(longitude) * pi / 180 * earth_radius * cosd(latitude);  % 转换为米
lon_diff = [lon_diff, lon_diff(end)];  % 补齐到与 longitude 相同长度
lon_diff_matrix = repmat(lon_diff, length(depth), 1);
% 计算深度间距（单位为米）
depth_diff = diff(depth);  
depth_diff = [depth_diff; depth_diff(end)];  % 补齐到与 depth 相同长度
depth_diff_matrix = repmat(depth_diff, 1, length(longitude));
% 创建一个存储流量的数组，大小为时间长度
flow_rate = zeros(1, size(data, 3));

% 遍历每个时间点，计算流量
for t = 1:size(data, 3)
    % 提取当前时间点的断面数据
    velocity_slice = data(:, :, t);
    
    % 排除 NaN 值，计算有效流速区域的流量
    valid_flow = nansum(velocity_slice .* depth_diff_matrix .* lon_diff_matrix, 'all');
    
    % 存储流量
    flow_rate(t) = valid_flow;
end
end
