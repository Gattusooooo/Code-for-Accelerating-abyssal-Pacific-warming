
g = 9.81;  % 重力加速度（m/s^2）

% 获取温度和盐度的维度
[lon_dim, lat_dim, level_dim, time_dim] = size(thetao);  % 获取数据的维度

% 初始化压强矩阵（lon x lat x time）
pressure = zeros(length(lon), length(lat), length(level), time_dim);

% 遍历所有的经度、纬度和时间节点

for i = 1:lon_dim
    for j = 1:lat_dim
        for t = 1:time_dim
            % 获取当前经纬度和时间下的温度（thetao）和盐度（so）
            temp = squeeze(thetao(i, j, :, t));  % 当前经纬度，所有深度的温度
            salt = squeeze(so(i, j, :, t));      % 当前经纬度，所有深度的盐度
            
            % 计算每个深度的密度
            density = sw_dens(salt, temp, level);  % 通过seawater工具包计算密度
            Density(i, j, :, t) = density ;
            % 进行梯形积分计算压强
            % 梯形积分公式：P = (rho_i + rho_(i+1)) * g * (z_(i+1) - z_i) / 2
            dz = diff(level);  % 深度差（每层之间的深度差）

            % 计算压强
            P = zeros(level_dim, 1);
            P(1) = 1*g*density(1);

            for k = 2:length(dz)
                P(k) = P(k-1) + 0.5 * (density(k-1) + density(k)) * g * dz(k-1);
            end
            
            % 存储结果
            pressure(i, j, :,  t) = P;
        end
    end
end

pressure = real(pressure);
% 显示结果
disp('海水压强计算完成');
%% 增补SSH效应带来的水柱积分

% 假设已经加载了thetao、so和zos变量
% thetao: lon x lat x level x time
% so: lon x lat x level x time
% zos: lon x lat x level x time（海表面高度）

% 设定常量
g = 9.81;  % 重力加速度（m/s^2）

% 获取温度、盐度和海表面高度的维度
[lon_dim, lat_dim, level_dim, time_dim] = size(thetao);  % 获取数据的维度

% 初始化压强矩阵（lon x lat x time）
pressure_ssh = zeros(length(lon), length(lat), (time_dim));

% 遍历所有的经度、纬度和时间节点
for t = 1:time_dim
    for i = 1:lon_dim
        for j = 1:lat_dim
            % 获取当前经纬度和时间下的温度（thetao）、盐度（so）和海表面高度（zos）
            temp = squeeze(thetao(i, j, :, t));  % 当前经纬度，所有深度的温度
            salt = squeeze(so(i, j, :, t));      % 当前经纬度，所有深度的盐度
            zos_val = zos(i, j, t);  % 当前经纬度和时间的海表面高度

            % 计算当前海表面高度（zos）对应的深度索引
            % 通过查找level中与海表面高度相对应的深度索引
            if zos_val > 0
                % 计算密度
                density = sw_dens(salt(1), temp(1), level(1));  % 计算密度

                % 进行梯形积分计算压强
                dz = zos_val; 

                % 计算压强（正值）

                P = density * g * dz;
            
                % 存储结果（正值）
                pressure_ssh(i, j, t) = P;
            end
            if zos_val < 0
                % 海表面高度小于0，计算从海表到海表高度的水柱压强（负值）
            
                % 截取从海面到zos_val深度的温盐数据
                temp_subset = temp(1);  % 截取对应深度范围的温度数据
                salt_subset = salt(1);  % 截取对应深度范围的盐度数据

                % 计算密度
                density = sw_dens(temp_subset, salt_subset, level(1));  % 计算密度

                % 进行梯形积分计算压强
                dz = abs(zos_val);  % 深度差（每层之间的深度差）

                % 确保密度和深度差的大小一致

                % 计算压强（负值）
                 P = -density * g * dz;

                % 存储结果（负值）
                pressure_ssh(i, j, t) = P;  % 将计算的压强值取负
 
            end
        end
    end
end
pressure_ssh =real(pressure_ssh);
% 显示结果
disp('海水压强计算完成，考虑了海表面高度对水柱的影响');
%% 叠加
for t = 1:time_dim
    for i = 1:lon_dim
        for j = 1:lat_dim
            Pressure(i, j, :, t) = pressure(i, j, :, t) + pressure_ssh(i, j, t);
        end
    end
end
%%
% —— 假设已经加载了 —— 
%   rho      -> 大小 [nlon, nlat, nlevel, ntime]
%   lon      -> 长度 nlon
%   lat      -> 长度 nlat
%   level    -> 长度 nlevel
%   time     -> 长度 ntime （假定每年一个时间步）

[nlon, nlat, nlevel, ntime] = size(so);

% 1. 选出“前十年”的索引
% 如果 ntime < 10，就把所有时间都当作“前十年”来平均
first10_count = min(10, ntime);
first10_idx   = 1 : first10_count;

% 2. 选出“最后十年”的索引
% 如果 ntime < 10，last10_idx 就跟 first10_idx 一样
if ntime >= 10
    last10_idx = (ntime - 9) : ntime;  
else
    last10_idx = 1 : ntime;
end

% 3. 针对“前十年”做平均（对 time 维度第4维 nanmean）
%    结果维度为 [nlon, nlat, nlevel]
pre_first10 = squeeze( nanmean( Pressure(:,:,:, first10_idx ), 4 ) );
% pre_first10 = squeeze( nanmean( Density(:,:,:, first10_idx ), 4 ) );
% 4. 针对“最后十年”做平均
%    结果维度为 [nlon, nlat, nlevel]
pre_last10  = squeeze( nanmean( Pressure(:,:,:, last10_idx ), 4 ) );
% pre_last10  = squeeze( nanmean( Density(:,:,:, last10_idx ), 4 ) );
% 5. 对这两个三维场分别在"经度”维度（第1维）上b做 nanmean
%    这样就得到两个 [nlat × nlevel] 的矩阵
pre_first10_lonmean = squeeze( nanmean( pre_first10, 1  ));  % → [1, nlat, nlevel] → squeeze→ [nlat, nlevel]
pre_last10_lonmean  = squeeze( nanmean( pre_last10,  1 ) );  % → [1, nlat, nlevel] → squeeze→ [nlat, nlevel]
% 最后十年与前十年的差
diff_delta_pre_10_lonmean = pre_last10_lonmean - pre_first10_lonmean; % rho_last10_lonmean - rho_first10_lonmean;
%%
save('F:\Paper\OHC changed of L-POMC\Code\fig8_特定深度压强随纬度变化\data\Pressure.mat', 'Pressure')
