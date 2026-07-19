function [volume_flux, area_matrix] = calculate_vertical_flux(lon_real, lat_real, wo)
% 计算垂向体积通量（流量）
% 输入:
%   lon_real - 实际经度向量
%   lat_real - 实际纬度向量
%   wo       - 垂向流速数据 (lon × lat × time)
%   level_down - 深度值（仅用于显示，可选）
% 输出:
%   volume_flux - 逐时间步的体积通量 (m³/s)
%   area_matrix - 网格面积矩阵 (m²)

    % 地球参数
    R = 6371000; 
    
    % 计算网格间隔
    dlon = mean(diff(lon_real));
    dlat = mean(diff(lat_real));
    
    % 生成网格
    [Lon, Lat] = meshgrid(lon_real, lat_real);
    
    % 计算每个网格面积 (m²)
    area_matrix = R^2 * deg2rad(dlon) * deg2rad(dlat) * cos(deg2rad(Lat));
    area_matrix = area_matrix'; % 转置以匹配 wo 的 lon×lat 维度
    
    % 计算通量
    num_time = size(wo, 3);
    volume_flux = zeros(num_time, 1);
    
    for t = 1:num_time
        volume_flux(t) = sum(sum(wo(:,:,t) .* area_matrix, 'omitnan'), 'omitnan');
    end
end