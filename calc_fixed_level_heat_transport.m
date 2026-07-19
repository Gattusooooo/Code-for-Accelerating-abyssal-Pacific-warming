function [heat_transport, heat_flux] = calc_fixed_level_heat_transport(thetao, so, wo, lon, lat, level, thetao_ref)
    % 功能：计算固定深度层的垂向热输运（彻底修复维度索引问题）
    % 输入：
    %   thetao: 位温 (lon x lat x time, 单位: ℃)
    %   so: 盐度 (lon x lat x time, 单位: psu)
    %   wo: 垂向流速 (lon x lat x time, 单位: m/s，向上为正)
    %   lon: 经度向量 (1 x nlon, 单位: 度)
    %   lat: 纬度向量 (1 x nlat, 单位: 度)
    %   level: 指定深度 (标量，单位: 米)
    %   thetao_ref: 参考温度 (标量，单位: ℃)
    % 输出：
    %   heat_transport: 垂向热输运时间序列 (1 x ntime, 单位: W)
    %   heat_flux: 垂向热通量 (lon x lat x time, 单位: W/m²)
    
    %% 1. 基础参数设置
    R = 6371000;          % 地球半径 (米)
    rad = pi/180;         % 度转弧度
    cp = 4000;            % 海水定压比热容 (J/(kg·℃))，近似值
    
    [nlon, nlat, ntime] = size(thetao);
    fprintf('数据维度: %d(lon) x %d(lat) x %d(time)\n', nlon, nlat, ntime);
    
    %% 2. 计算水平网格面积
    [lon_grid, lat_grid] = meshgrid(lon, lat);  % nlat x nlon
    lon_grid = lon_grid';  % 转为 nlon x nlat
    lat_grid = lat_grid';  % 转为 nlon x nlat
    
    dlon = mean(diff(lon)) * rad;
    dlat = mean(diff(lat)) * rad;
    
    dx = R * cos(lat_grid * rad) * dlon;  % 东西向网格宽度 (m)
    dy = R * dlat * ones(nlon, nlat);      % 南北向网格宽度 (m)
    grid_area = dx .* dy;                   % 单个网格面积 (m²)
    
    %% 3. 计算该深度层的海水密度（彻底修复维度索引）
    % 压力计算（考虑纬度影响）
    pressure = nan(nlon, nlat);
    for j = 1:nlat
        pressure(:, j) = sw_pres(level, lat(j));  % 每个纬度点计算压力
    end
    
    % 初始化密度数组（保持正确维度：nlon x nlat x ntime）
    rho = nan(nlon, nlat, ntime);
    
    % 逐时间步计算密度（关键修复：先处理二维切片，再赋值回三维）
    for t = 1:ntime
        % 1. 提取当前时间步的二维切片
        S_slice = squeeze(so(:, :, t));    % 盐度二维切片 (nlon x nlat)
        T_slice = squeeze(thetao(:, :, t)); % 温度二维切片 (nlon x nlat)
        
        % 2. 找到有效网格的逻辑掩码（二维）
        valid_mask = ~isnan(S_slice) & ~isnan(T_slice) & ~isnan(pressure);
        
        if any(valid_mask(:))
            % 3. 提取有效数据（列向量）
            S_valid = S_slice(valid_mask);
            T_valid = T_slice(valid_mask);
            P_valid = pressure(valid_mask);
            
            % 4. 计算密度（列向量）
            rho_valid = sw_dens(S_valid, T_valid, P_valid);
            
            % 5. 先创建二维密度切片，再赋值
            rho_slice = nan(nlon, nlat);  % 初始化二维切片
            rho_slice(valid_mask) = rho_valid;  % 对二维切片赋值
            
            % 6. 将二维切片赋值给三维数组的对应时间步
            rho(:, :, t) = rho_slice;
        end
    end
    
    % 验证密度维度是否正确
    fprintf('计算的密度维度: %s\n', num2str(size(rho)));
    
    %% 4. 计算垂向热通量
    % if nargin < 7
    %     thetao_ref = 0;  % 默认参考温度
    % end
    heat_flux = rho .* cp .* (thetao - thetao_ref) .* wo;
    
    %% 5. 积分计算总热输运
    heat_transport = zeros(1, ntime);
    for t = 1:ntime
        flux_t = heat_flux(:, :, t);
        valid_mask = ~isnan(flux_t) & ~isnan(grid_area);
        heat_transport(t) = nansum(flux_t(valid_mask) .* grid_area(valid_mask));
    end
end