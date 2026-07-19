clear
clc
name = {'BCC-CSM2-MR','CanESM5-1','CAS-ESM2-0', 'CMCC-CM2-SR5','CMCC-ESM2','CNRM-CM6-1','CNRM-ESM2-1','EC-Earth3-Veg-LR', 'FGOALS-f3-L', 'FGOALS-g3','GISS-E2-1-G','HadGEM3-GC31-LL','IPSL-CM6A-LR', 'MIROC6', 'MIROC-ES2H','MIROC-ES2L','UKESM1-0-LL', 'GISS-E2-2-G', 'NESM3'};
% generate_model_paths_thetao 产生nc文件路径, 导入;
paths_thetao = generate_model_paths_thetao(name);
paths_so = generate_model_paths_so(name);
paths_vo = generate_model_paths_vo(name);
% 正确路径
% path = 'G:\CMIP6\SSP585\yeargrid\thetao\thetao_year_CNRM-CM6-1_ssp585_r1i1p1f2_gn_201501-210012_grid.nc';
% ncinfo(path)
%%
clc
for i = 17:length(name)
ncfile_thetao = paths_thetao{i};
ncfile_so = paths_so{i};
ncfile_vo = paths_vo{i};
% 断面处温度盐度流速读取
% level = ncread(ncfile_thetao,'lev');
level = ncread(ncfile_thetao,'olevel');
lat = ncread(ncfile_thetao,'lat');
lon = ncread(ncfile_thetao,'lon');
% 数据范围 Lon 150-290, lat 10S
dividing_depth_ideal = 3500;
[~, ind_dividing_depth] = min(abs(level - dividing_depth_ideal));
level_down = level(ind_dividing_depth:end);
lon_YMJ = [120, 250];
blon = lon>=lon_YMJ(1)&lon<=lon_YMJ(2);
[~, blat] = min(abs(lat + 32.5));
st = [find(blon,1), blat, ind_dividing_depth, 1]; % start
len = [sum(blon),1,inf,inf]; % length
lon_real = lon(blon);
lat_real = lat(blat);
% 读取位温数据
thetao = ncread(ncfile_thetao,'thetao',st,len);
lon = lon_real;
% 消除维度为1的部分
thetao = squeeze(thetao);

% 读取流速数据
vo = ncread(ncfile_vo,'vo',st,len);
vo = squeeze(vo);
level = level_down;

% 读取盐度数据
so = ncread(ncfile_so,'so',st,len);
so = squeeze(so);

% 计算密度
% 压力计算 (1m ≈ 1dbar)
    pressure = level;
    % 计算海水密度 (kg/m³)
    for k = 1:size(vo,3) % 每一个时间点
        for j = 1:length(level) % 每一个深度
             % 提取当前经度点的温度和盐度
            T = thetao(:, j, k);  % [lon x lat]
            S = so(:, j, k);      % [lon x lat]
            rho(:, j, k) = sw_dens(S, T, pressure(j));
        end
    end
% 计算各分量
[heat_flux_dotT(i, :), heat_flux_dotv(i, :), heat_flux_dotrho(i, :)] = decomposition_heatFlux(lon, level, thetao, vo, rho);
end
%%
save('F:\Paper\OHC changed of L-POMC\Code\fig4_热输运变量分解归因\data\heat_flux_decomposition_126.mat', 'heat_flux_dotT', 'heat_flux_dotv', 'heat_flux_dotrho')