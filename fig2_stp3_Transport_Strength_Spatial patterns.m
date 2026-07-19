% clear
clc
load('F:\Paper\OHC changed of L-POMC\Code\fig6_大面衰减范围\data\Cylindrical_trend_uo.mat')
% 20250731画图方法更改
% clc
% nexttile;
% 在第3行位置创建1行2列的子布局
bottom = tiledlayout(ti, 1, 2, ...  % ← 嵌套在主布局的第3行
    'TileSpacing', 'compact', ...
    'Padding', 'compact');
bottom.Layout.Tile = 3;  % 指定占据主布局的第3行

% 填充最后一行的两幅图
ax3 = nexttile(bottom);  % 左图

% 1. 投影
m_proj('Equidistant Cylindrical', 'lon', [100 270], 'lat', [-85 80]);

% 2. 海岸线（注意用 'res' 而不是 'resolution'）
m_coast('patch',[0.89 0.88 0.89], ... % 大陆填灰
        'edgecolor',[0.8 0.8 0.8], ...      % 海岸线黑边
        'linewidth',0.1);

hold on;

% 斜率量级
[Lon, Lat] = meshgrid(lon,lat);
max_val = max(abs(slope_uo(:))); 
cmin = -max_val; cmax = max_val;
caxis([cmin,cmax])
%
[c1, h] =  m_contourf(Lon, Lat, slope_uo', linspace(cmin, cmax, 500));  % 注意要转置 magnitude 以匹配经纬度矩阵
hold on;  % 保持当前图形，以便叠加绘制
set(h, 'EdgeColor', 'none');
% 过检的点用散点表示
% seismic
m_scatter(lon_points, lat_points,  1, 'k', 'filled','MarkerFaceAlpha', 0.2, 'MarkerEdgeAlpha', 0.3);
colormap((slanCM('seismic')));
% colormap(othercolor('BuDOr_12'));
% 4. 经纬度网格 & 坐标标签（保留你原有设置）
m_grid('linestyle','none',...
    'box','on', ...                    % 添加边框
    'linewidth',0.5, ...               % 网格线宽度
    'fontsize',13,'FontWeight','normal','fontname','Arial', ... 
    'xtick',0:40:360, ...              % 经度每 60° 一格
    'ytick',-80:40:90, ...             % 纬度每 30° 一格
    'linestyle','none' ); 

%
hc = colorbar('location', 'eastoutside');
set(gca,'tickdir','in','fontname','times')
% hc.Ticks = [-25, -20,-10,0,10, 20, 25]; 
% ylabel(hc, 'Linear trend (m^2/s  \cdot century^{-1})','FontSize',24,'FontName','Times New Roman','FontWeight','bold');
% title('Linear trend of Zonal velocity integral at 3500m under SSP585 Scenario','FontSize',24,'FontWeight','bold');
title('Zonal velocity integral','FontSize',13,'FontWeight','normal');
set(gca, 'FontName', 'Arial', 'FontSize', 13)
% 添加左上角标注"a"
text(0, 1.08, 'c', ...
    'Units', 'Normalized', ...  % 归一化坐标（不受图大小影响）
    'FontSize', 17, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');

%%
% clear
clc
load('F:\Paper\OHC changed of L-POMC\Code\fig6_大面衰减范围\data\Cylindrical_trend_vo.mat')
%% 20250731画图方法更改
ax4 = nexttile(bottom);  % 右图
% 1. 投影
m_proj('Equidistant Cylindrical', 'lon', [100 270], 'lat', [-85 80]);
% 2. 海岸线（注意用 'res' 而不是 'resolution'）
m_coast('patch',[0.89 0.88 0.89], ... % 大陆填灰
        'edgecolor',[0.9 0.9 0.9], ...      % 海岸线黑边
        'linewidth',0.1);
hold on;

% 斜率量级
[Lon, Lat] = meshgrid(lon,lat);
max_val = max(abs(slope_vo(:))); 
cmin = -max_val; cmax = max_val;
caxis([cmin,cmax])
%
[c1, h] =  m_contourf(Lon, Lat, slope_vo', linspace(cmin, cmax, 100));  % 注意要转置 magnitude 以匹配经纬度矩阵
hold on;  % 保持当前图形，以便叠加绘制
set(h, 'EdgeColor', 'none');
% 过检的点用散点表示
% seismic
m_scatter(lon_points, lat_points,  1, 'k', 'filled','MarkerFaceAlpha', 0.2, 'MarkerEdgeAlpha', 0.3);
colormap((slanCM('seismic')));
% colormap(othercolor('BuDOr_12'));
% 4. 经纬度网格 & 坐标标签
m_grid('linestyle','none',...
    'box','on', ...                    % 添加边框
    'linewidth',0.5, ...               % 网格线宽度
    'fontsize',13,'FontWeight','normal','fontname','Arial', ... 
    'xtick',0:40:360, ...              % 经度每 60° 一格
    'ytick',-80:40:90, ...             % 纬度每 30° 一格
    'linestyle','none' );      % hc = colorbar('location', 'eastoutside');
%
hc = colorbar('location', 'eastoutside');
set(gca,'tickdir','in', 'fontname','times')
ylabel(hc, 'Linear trend (m^2\cdots^{-1}\cdotcentury^{-1})','FontSize',13,'FontName','Arial','FontWeight','normal');
hc.Ticks = [-20:5:20];  % 设置刻度位置：从 -1 到 1，间隔 0.2
% title('Linear trend of Meridional velocity integral at 3500m under SSP585 Scenario','FontSize',24,'FontWeight','bold');
title('Meridional velocity integral','FontSize',13,'FontWeight','normal');

text(0, 1.08, 'd', ...
    'Units', 'Normalized', ...  % 归一化坐标（不受图大小影响）
    'FontSize', 17, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');
set(gca, 'FontName', 'Arial', 'FontSize', 13)
%%
exportgraphics(gcf,'F:\Paper\OHC changed of L-POMC\Code\fig2\fig2_v2.jpg','Resolution', 600)