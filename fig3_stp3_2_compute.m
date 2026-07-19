% 计算密度
% 定义维度信息
[nlon, nlat, nlevel, ntime] = size(so);
density = zeros(size(so));  % 初始化密度场
temp_component = zeros(size(so)); % 温度项
sal_component = zeros(size(so));  % 盐度项

% 创建三维网格坐标
[Lon, Lat, Level] = ndgrid(lon, lat, level);

% 计算压力场（考虑纬度影响）
Pressure = sw_pres(Level, Lat); % 单位：dbar

% 循环处理每个时间步
for t = 1:ntime
    % 获取当前时间步数据
    current_so = so(:,:,:,t);
    current_thetao = thetao(:,:,:,t);
    
    % 计算完整密度
    density(:,:,:,t) = sw_dens(current_so, current_thetao, Pressure);
    
    % 分离温度项（固定盐度为35 psu）
    temp_component(:,:,:,t) = sw_dens(35*ones(size(current_so)), current_thetao, Pressure);
    
    % 分离盐度项（固定温度为4℃）
    sal_component(:,:,:,t) = sw_dens(current_so, 4*ones(size(current_thetao)), Pressure);
end

%%
% 增强版密度分解（包含相互作用项）
delta_rho_temp = density - sal_component;    % 纯温度影响
delta_rho_sal = density - temp_component;    % 纯盐度影响 
delta_rho_interaction = density - (temp_component + sal_component); % 相互作用项

% 验证分解结果（应接近0）
verification = abs(nanmean(density(:) - (temp_component(:) + sal_component(:) + delta_rho_interaction(:))));
disp(['分解验证误差：', num2str(verification)]);
%%
% —— 假设已经加载了 —— 
%   rho      -> 大小 [nlon, nlat, nlevel, ntime]
%   lon      -> 长度 nlon
%   lat      -> 长度 nlat
%   level    -> 长度 nlevel
%   time     -> 长度 ntime （假定每年一个时间步）

[nlon, nlat, nlevel, ntime] = size(density);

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
rho_first10 = squeeze( nanmean( density(:,:,:, first10_idx ), 4 ) );
delta_rho_temp_first10 = squeeze( nanmean( delta_rho_temp(:,:,:, first10_idx ), 4 ) );
delta_rho_sal_first10 = squeeze( nanmean( delta_rho_sal(:,:,:, first10_idx ), 4 ) );
delta_rho_interaction_first10 = squeeze( nanmean( delta_rho_interaction(:,:,:, first10_idx ), 4 ) );
% 4. 针对“最后十年”做平均
%    结果维度为 [nlon, nlat, nlevel]
rho_last10  = squeeze( nanmean( density(:,:,:, last10_idx ), 4 ) );
delta_rho_temp_last10 = squeeze( nanmean( delta_rho_temp(:,:,:, last10_idx ), 4 ) );
delta_rho_sal_last10= squeeze( nanmean( delta_rho_sal(:,:,:, last10_idx ), 4 ) );
delta_rho_interaction_last10 = squeeze( nanmean( delta_rho_interaction(:,:,:, last10_idx ), 4 ) );
% 5. 对这两个三维场分别在“经度”维度（第1维）上做 nanmean
%    这样就得到两个 [nlat × nlevel] 的矩阵
rho_first10_lonmean = squeeze( nanmean( rho_first10, 1 ) );  % → [1, nlat, nlevel] → squeeze→ [nlat, nlevel]
rho_last10_lonmean  = squeeze( nanmean( rho_last10,  1 ) );  % → [1, nlat, nlevel] → squeeze→ [nlat, nlevel]

delta_rho_temp_first10_lonmean = squeeze( nanmean( delta_rho_temp_first10 , 1 ) );  % → [1, nlat, nlevel] → squeeze→ [nlat, nlevel]
delta_rho_temp_last10_lonmean  = squeeze( nanmean( delta_rho_temp_last10,  1 ) );  % → [1, nlat, nlevel] → squeeze→ [nlat, nlevel]

delta_rho_sal_first10_lonmean = squeeze( nanmean( delta_rho_sal_first10 , 1 ) );  % → [1, nlat, nlevel] → squeeze→ [nlat, nlevel]
delta_rho_sal_last10_lonmean  = squeeze( nanmean( delta_rho_sal_last10,  1 ) );  % → [1, nlat, nlevel] → squeeze→ [nlat, nlevel]

delta_rho_interaction_first10_lonmean = squeeze( nanmean( delta_rho_interaction_first10 , 1 ) );  % → [1, nlat, nlevel] → squeeze→ [nlat, nlevel]
delta_rho_interaction_last10_lonmean  = squeeze( nanmean( delta_rho_interaction_last10,  1 ) );  % → [1, nlat, nlevel] → squeeze→ [nlat, nlevel]
% 最后十年与前十年的差
diff_rho_10_lonmean = rho_last10_lonmean - rho_first10_lonmean;
diff_delta_rho_temp_10_lonmean = delta_rho_temp_last10_lonmean - delta_rho_temp_first10_lonmean; 
diff_delta_rho_sal_10_lonmean = delta_rho_sal_last10_lonmean - delta_rho_sal_first10_lonmean; 
diff_delta_rho_interaction_10_lonmean = delta_rho_interaction_last10_lonmean - delta_rho_interaction_first10_lonmean; 

