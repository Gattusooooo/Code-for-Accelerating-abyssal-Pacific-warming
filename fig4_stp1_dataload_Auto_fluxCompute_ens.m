clear
clc
name = {'BCC-CSM2-MR','CanESM5-1','CAS-ESM2-0', 'CMCC-CM2-SR5','CMCC-ESM2','CNRM-CM6-1','CNRM-ESM2-1','EC-Earth3-Veg-LR', 'FGOALS-f3-L', 'FGOALS-g3','GISS-E2-1-G','HadGEM3-GC31-LL','IPSL-CM6A-LR', 'MIROC6', 'MIROC-ES2H','MIROC-ES2L','UKESM1-0-LL', 'GISS-E2-2-G', 'NESM3'};
paths_vo = generate_model_paths_vo(name);
%%
clc
for i = 6:6%length(name)
ncfile_vo = paths_vo{i};
% 断面处温度盐度流速读取
level = ncread(ncfile_vo,'lev');
% level = ncread(ncfile_vo,'olevel');
lat = ncread(ncfile_vo,'lat');
lon = ncread(ncfile_vo,'lon');
% 数据范围 Lon 150-290, lat 10S
dividing_depth_ideal = 500;
[~, ind_dividing_depth] = min(abs(level - dividing_depth_ideal));
level_down = level(ind_dividing_depth);
lon_YMJ = [160, 180];
lat_YMJ = [-80, -70];
blon = lon>=lon_YMJ(1)&lon<=lon_YMJ(2);
blat = lat>=lat_YMJ(1)&lat<=lat_YMJ(2);
st = [find(blon,1), find(blat, 1), ind_dividing_depth, 1]; % start
len = [sum(blon), sum(blat), 1,inf]; % length
lon_real = lon(blon);
lon = lon_real;
lat_real = lat(blat);
lat = lat_real ;
% 读取位温数据
% 读取流速数据
wo = ncread(ncfile_vo,'wo',st,len);
wo = squeeze(wo);
level = level_down;

% [total_heat, grid_heat] = calculate_region_heat_content(thetao, so, lon, lat, level);
% wo_flux = squeeze(nanmean(wo, [1,2]));
[wo_flux, ~] = calculate_vertical_flux(lon, lat, wo);

% 存储 热输运量
storage_paths = generate_storage_paths_wo(name);
save(storage_paths{i}, 'wo_flux')
end