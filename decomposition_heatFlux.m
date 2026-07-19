function [heat_flux_dotT, heat_flux_dotv, heat_flux_dotrho] = decomposition_heatFlux(lon, level, thetao, vo, rho)
% 计算分量：以下是将三维数组 vo（维度为 [lon, depth, time]）分解为时间平均值和异常值的代码
% 假设 vo 是一个大小为 [lon, depth, time] 的三维数组
% 加载或定义 vo 变量
% 获取数据维度
[lon_dim, depth_dim, time_dim] = size(vo);
% 计算关于时间的均值
mean_vo = nanmean(vo, 3);
mean_thetao = nanmean(thetao, 3);
mean_rho = nanmean(rho, 3);
% 逐时间步计算平均值和异常值
    for t = 1:time_dim
        % 计算异常值：当前时间点的值 - 当前时间点的平均值
        anomaly_vo(:, :, t) = vo(:, :, t) - mean_vo;
    end
    
    for t = 1:time_dim
        % 计算异常值：当前时间点的值 - 当前时间点的平均值
        anomaly_thetao(:, :, t) = thetao(:, :, t) - mean_thetao;
    end
    
    for t = 1:time_dim
        % 计算异常值：当前时间点的值 - 当前时间点的平均值
        anomaly_rho(:, :, t) = rho(:, :, t) - mean_rho;
    end
% 断面热通量计算
lon = lon(:); % 经度数组，大小为 31×1
level = level(:); % 深度数组，大小为列向量
[Lon, Depth] = meshgrid(lon, level); % 创建经度和深度的二维网格

% 常数
cp = 3994; % 海水比热容，单位：J/(kg·°C)
% 计算单元面积（假设经度和深度的间隔是均匀的）
d_lon = diff(lon); % 经度间隔，单位：度
d_depth = diff(level); % 深度间隔，单位：m
deg2rad = pi / 180; % 角度到弧度的转换
earth_radius = 6371e3; % 地球半径，单位：m
dx = earth_radius * cosd(32.5) * deg2rad * d_lon(1); % 单元宽度（纬向距离），单位：m
% 对每个时间步长计算热通量
time_steps = size(thetao, 3); % 时间步长数
% 初始化热通量数组
% 初始化热通量
heat_flux_dotT = zeros(1, size(thetao, 3)); % 时间步数为thetao的第3维 
heat_flux_dotv = zeros(1, size(thetao, 3)); % 时间步数为thetao的第3维 
heat_flux_dotrho =  zeros(1, size(thetao, 3));
% 计算深度层之间的间距
d_depth = diff(level); % 计算相邻深度层之间的差值
d_depth = [d_depth; d_depth(end)]; % 将最后一个深度差值补充到末尾，以与level维度匹配

% 计算经度方向宽度（dx），单位：米
R = 6371000; % 地球半径，单位：米
lat = -32.5; % 纬度
dx = 2 * pi * R * cosd(lat) / 360 * diff(lon); % 每两个经度点之间的间距（米）
dx = [dx; dx(end)]; % 与经度维度对齐

% 逐时间步计算热通量
for t = 1:size(thetao, 3) % 遍历时间
    % 计算每个点的热通量密度（单位：W/m²）
    Q_dotT = anomaly_thetao(:, :, t) .* mean_vo .* mean_rho * cp; 
    Q_dotv = anomaly_vo(:, :, t) .* mean_thetao .* mean_rho * cp; 
    Q_dotrho = anomaly_rho(:, :, t) .* mean_vo .* mean_thetao .* cp; 
    % 遍历经度和深度累积热通量
    for j = 1:length(lon) % 经度方向
        for k = 1:length(level) % 深度方向
            % 检查当前点是否为 NaN
            if ~isnan(Q_dotT(j, k)) % 跳过 NaN 值
                % 单元面积：dx（经度方向宽度）和 d_depth（深度方向高度）
                cell_area = dx(j) * d_depth(k); % 单元面积，单位：m²
                % 热通量累积
                heat_flux_dotT(t) = heat_flux_dotT(t) + Q_dotT(j, k) * cell_area;
                heat_flux_dotv(t) = heat_flux_dotv(t) + Q_dotv(j, k) * cell_area;
                heat_flux_dotrho(t) = heat_flux_dotrho(t) + Q_dotrho(j, k) * cell_area;
            end
        end
    end
end


end