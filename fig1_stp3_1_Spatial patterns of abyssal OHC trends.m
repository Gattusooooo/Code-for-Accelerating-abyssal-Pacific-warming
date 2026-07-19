clear
clc
% SSP585 OHC
load('F:\Paper\OHC changed of L-POMC\新建文件夹\fig1_三种情景下大面OHC线性趋势\SSP585_OHC.mat');
max_val_585 = max((slope_ohc(:))); 
positive_values_585 = slope_ohc(slope_ohc > 0 & ~isnan(slope_ohc));
min_positive_585 = min(positive_values_585);
% SSP245
load('F:\Paper\OHC changed of L-POMC\新建文件夹\fig1_三种情景下大面OHC线性趋势\SSP245_OHC.mat');
max_val_245 = max((slope_ohc(:))); 
positive_values_245 = slope_ohc(slope_ohc > 0 & ~isnan(slope_ohc));
min_positive_245 = min(positive_values_245);
% SSP126 OHC线性趋势作图
load('F:\Paper\OHC changed of L-POMC\新建文件夹\fig1_三种情景下大面OHC线性趋势\SSP126_OHC.mat');
max_val_126 = max((slope_ohc(:))); 
positive_values_126 = slope_ohc(slope_ohc > 0 & ~isnan(slope_ohc));
min_positive_126 = min(positive_values_126);

max_val = max([max_val_585, max_val_245, max_val_126]);
min_positive = min([min_positive_245, min_positive_126, min_positive_585]);

% 完全保留你原来的色标加载和设置
max_val=max_val+1e8;
mycolor=mycolor2;
load('F:\Paper\OHC changed of L-POMC\Code\fig1\color_fig1.mat')
%% 画图：全球深海经向流速变化趋势图
clc
close all
% 3x2 布局，自动调整最后一张图居中，不用for循环
%% ---------- 物理尺寸(Nature 双栏)----------
W = 18.3;            % cm,双栏宽度
H = 16.5;            % cm,3 行布局高度(上限 17 cm)
fig = figure('Color','w');
% fig = figure('Color','w', ...
%     'Units','centimeters', ...
%     'Position',[2 2 W H]);        % 用厘米定位 = 所见即所得
% --------- 创建 3x2 网格 ---------
tl = tiledlayout(fig, 3,2,'TileSpacing','compact','Padding','compact');


% ===================== 路径定义与平滑处理 =====================
% lon_original = [170, 183, 195, 185, 192, 183, 175, 150];  
% lat_original = [-60, -55, -42, -35, -13, -3, 7, 13];
% ===================== 路径定义与平滑处理 =====================
lon_original = [170, 183, 195, 185, 192, 193, 180, 160, 150, 140];  
lat_original = [-60, -55, -42, -35, -13, -10, -5, 8, 12, 13];
% 三次样条插值生成平滑路径
t = 1:length(lon_original);
t_smooth = linspace(1, length(lon_original), 50);
lon_lpmoc = interp1(t, lon_original, t_smooth, 'pchip');
lat_lpmoc = interp1(t, lat_original, t_smooth, 'pchip');
%%%%%%%%%%%%%%%%%%%%%%%% Rute 3
% ===================== 路径定义与平滑处理 =====================
lon_original_3 = [160, 144, 152, 160, 168, 170, 182, 190, 195, 200];  
lat_original_3 = [8, 30, 36, 47, 52, 50, 48, 51, 51,51];
% 三次样条插值生成平滑路径
t = 1:length(lon_original_3);
t_smooth = linspace(1, length(lon_original_3), 30);
lon_lpmoc_3 = interp1(t, lon_original_3, t_smooth, 'pchip');
lat_lpmoc_3 = interp1(t, lat_original_3, t_smooth, 'pchip');
% ===================== 全局参数设置（所有调节都在这里） =====================
% 路径参数
line_alpha = 0.9; % 虚线透明度
line_color = [1 0.89 0.88 line_alpha]; % 虚线颜色(红色带透明度)
% line_color = [255/255 140/255 0 line_alpha]; % 虚线颜色(红色带透明度)
% line_color = [0.9 0.9 0.9 line_alpha]; % 虚线颜色(红色带透明度)
LineWidth = 3;
% 箭头方向参数
arrow_angle = 180; % 箭头角度：正东=0°，逆时针为正，正西=180°

% 箭头大小与形状参数
arrow_total_length = 5; % 箭头总长度(度)
arrow_width_ratio = 0.4; % 箭头宽度/长度比例，越大箭头越胖
% 推荐值：0.5=细长箭头，0.6=标准箭头，0.8=胖箭头

% 箭头样式参数
arrow_fill = 'on'; % 是否填充：'on'=实心，'off'=空心
arrow_face_color = [1 0.89 0.88]; % 填充颜色
arrow_edge_color = [1 0.89 0.88]; % 边框颜色
arrow_edge_width = 1.8; % 边框宽度
arrow_alpha = 0.95; % 箭头透明度(与虚线保持一致)

% AABW标注参数
aabw_lon = 214; % 标注经度
aabw_lat = 5; % 标注纬度
aabw_text = 'L-PMOC';
aabw_fontsize = 20;
aabw_fontname = 'Arial';
aabw_fontweight = 'bold';
aabw_color = [0 1 0.8];
% aabw_color = [0.9 0.9 0.9];

% ========== 【新增：AABW 半透明白色底衬参数】 ==========
bg_lon_ext = 20;     % 背景左右宽度（经度延伸度数，按需调大小）
bg_lat_ext = 4;     % 背景上下高度（纬度延伸度数，按需调大小）
bg_face_color = [1 1 1];  % 背景颜色：纯白色
bg_face_alpha = 0.3;      % 背景透明度 0~1：0.2~0.4 = 微弱衬托（推荐0.3）
bg_edge_alpha = 0;        % 背景边框完全透明（隐藏边框，期刊常用）

% ===================== 箭头绘制函数（无需修改） =====================
draw_arrow_manual = @(lon_end, lat_end, arrow_angle) ...
    local_draw_arrow(lon_end, lat_end, arrow_angle, arrow_total_length, ...
        arrow_width_ratio, arrow_fill, arrow_face_color, arrow_edge_color, ...
        arrow_edge_width, arrow_alpha);
%% L-PMOC rute 2
% ===================== 路径定义与平滑处理 =====================
lon_original_2 = [185, 174, 170, 165, 160, 152];  
lat_original_2 = [-5, 10, 30, 35, 30, 36];

% 三次样条插值生成平滑路径
t = 1:length(lon_original_2);
t_smooth = linspace(1, length(lon_original_2), 50);
lon_lpmoc_2 = interp1(t, lon_original_2, t_smooth, 'pchip');
lat_lpmoc_2 = interp1(t, lat_original_2, t_smooth, 'pchip');

% 三次样条插值生成平滑路径
t = 1:length(lon_original_2);
t_smooth = linspace(1, length(lon_original_2), 50);
lon_lpmoc_2 = interp1(t, lon_original_2, t_smooth, 'pchip');
lat_lpmoc_2 = interp1(t, lat_original_2, t_smooth, 'pchip');
%%%%%%%%%%%%%%% Rute 4
lon_original_4 = [175, 180, 190, 195, 200, 205, 210];  
lat_original_4 = [10, 15, 13, 12, 11, 10, 10];
t = 1:length(lon_original_4);
t_smooth = linspace(1, length(lon_original_4), 50);
lon_lpmoc_4 = interp1(t, lon_original_4, t_smooth, 'pchip');
lat_lpmoc_4 = interp1(t, lat_original_4, t_smooth, 'pchip');
% 路径参数
%%%%%%%%%%%%%%% Rute 5
lon_original_5 = [170, 175, 190, 210, 220];  
lat_original_5 = [32, 40, 35, 30, 30];
t = 1:length(lon_original_5);
t_smooth = linspace(1, length(lon_original_5), 50);
lon_lpmoc_5 = interp1(t, lon_original_5, t_smooth, 'pchip');
lat_lpmoc_5 = interp1(t, lat_original_5, t_smooth, 'pchip');
line_alpha = 0.8; % 虚线透明度
line_color = [1 0.89 0.88 line_alpha]; % 虚线颜色(红色带透明度)
% line_color = [255/255 140/255 0 line_alpha]; % 虚线颜色(红色带透明度)
% line_color = [0.9 0.9 0.9 line_alpha]; % 虚线颜色(红色带透明度)
LineWidth = 4;
% 箭头方向参数
arrow_angle = 180; % 箭头角度：正东=0°，逆时针为正，正西=180°

% 箭头大小与形状参数
arrow_total_length = 5; % 箭头总长度(度)
arrow_width_ratio = 0.4; % 箭头宽度/长度比例，越大箭头越胖
% 推荐值：0.5=细长箭头，0.6=标准箭头，0.8=胖箭头

% 箭头样式参数
arrow_fill = 'on'; % 是否填充：'on'=实心，'off'=空心
arrow_face_color = [1 0.89 0.88]; % 填充颜色
arrow_edge_color = [1 0.89 0.88]; % 边框颜色
arrow_edge_width = 1.8; % 边框宽度
arrow_alpha = 0.95; % 箭头透明度(与虚线保持一致)

%%
% --------- 前四张图 ---------
ax1 = nexttile(1);
% 1. 投影
m_proj('Equidistant Cylindrical', 'lon', [100 270], 'lat', [-85 80]);

% 2. 海岸线
m_coast('patch',[0.89 0.88 0.89], ... % 大陆填灰
        'edgecolor',[0.8 0.8 0.8], ...      % 海岸线黑边
        'linewidth',0.1);

hold on;
caxis([min_positive , max_val])

[Lon, Lat] = meshgrid(lon,lat);
[c1, h] =  m_contourf(Lon, Lat, slope_ohc', linspace(min_positive, max_val, 1000)); 
set(h, 'EdgeColor', 'none');
%% ===================== 绘制路径 =====================
m_line(lon_lpmoc, lat_lpmoc, 'LineStyle','-.', 'Color', line_color, 'LineWidth', 2, 'LineSmoothing','on');
hold on
m_line(lon_lpmoc_2, lat_lpmoc_2, 'LineStyle','-.', 'Color', line_color, 'LineWidth', 2, 'LineSmoothing','on');
m_line(lon_lpmoc_3, lat_lpmoc_3, 'LineStyle','-.', 'Color', line_color, 'LineWidth', 2, 'LineSmoothing','on');
m_line(lon_lpmoc_4, lat_lpmoc_4, 'LineStyle','-.', 'Color', line_color, 'LineWidth', 2, 'LineSmoothing','on');
m_line(lon_lpmoc_5, lat_lpmoc_5, 'LineStyle','-.', 'Color', line_color, 'LineWidth', 2, 'LineSmoothing','on');
% ===================== 绘制箭头 =====================
draw_arrow_manual(lon_original(end), lat_original(end), arrow_angle);
draw_arrow_manual(lon_original_3(end), lat_original_3(end), 0);
draw_arrow_manual(lon_original_4(end), lat_original_4(end), 0);
draw_arrow_manual(lon_original_5(end), lat_original_5(end), 0);
%%
% 完全保留你原来的colormap
% colormap(mycolor);
colormap(slanCM('viridis'));
% colormap(color_fig1)

% 4. 经纬度网格 & 坐标标签
m_grid('linestyle','none',...
    'box','on', ...                    % 添加边框
    'linewidth',0.5, ...               % 网格线宽度
    'fontsize',12,'FontWeight','bold','fontname','Arial', ... 
    'xtick',0:40:360, ...              % 经度每 40° 一格
    'ytick',-80:40:90, ...             % 纬度每 40° 一格
    'linestyle','none' );           

% 坐标轴&标签适配
set(gca,'tickdir','in','fontsize',12,'fontname','times')
title('SSP5-8.5 Scenario','FontSize',12,'FontWeight','normal');

% 添加左上角标注"a"
text(0, 1.07, 'a', ...
    'Units', 'Normalized', ...  % 归一化坐标（不受图大小影响）
    'FontSize', 15, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');
set(gca, 'FontName', 'Arial')
hold off
%%
clc
% SSP126 OHC线性趋势作图
load('F:\Paper\OHC changed of L-POMC\新建文件夹\fig1_三种情景下大面OHC线性趋势\SSP126_OHC.mat');
ax2 = nexttile(2);
% 1. 投影
m_proj('Equidistant Cylindrical', 'lon', [100 270], 'lat', [-85 80]);

% 2. 海岸线
m_coast('patch',[0.89 0.88 0.89], ... % 大陆填灰
        'edgecolor',[0.9 0.9 0.9], ...      % 海岸线黑边
        'linewidth',0.1);
hold on;

caxis([min_positive , max_val])

[Lon, Lat] = meshgrid(lon,lat);
[c1, h] =  m_contourf(Lon, Lat, slope_ohc', linspace(min_positive, max_val, 1000)); 
set(h, 'EdgeColor', 'none');

% ===================== 绘制路径 =====================
m_line(lon_lpmoc, lat_lpmoc, 'LineStyle','-.', 'Color', line_color, 'LineWidth', 2, 'LineSmoothing','on');
hold on
m_line(lon_lpmoc_2, lat_lpmoc_2, 'LineStyle','-.', 'Color', line_color, 'LineWidth', 2, 'LineSmoothing','on');
m_line(lon_lpmoc_3, lat_lpmoc_3, 'LineStyle','-.', 'Color', line_color, 'LineWidth', 2, 'LineSmoothing','on');
m_line(lon_lpmoc_4, lat_lpmoc_4, 'LineStyle','-.', 'Color', line_color, 'LineWidth', 2, 'LineSmoothing','on');
m_line(lon_lpmoc_5, lat_lpmoc_5, 'LineStyle','-.', 'Color', line_color, 'LineWidth', 2, 'LineSmoothing','on');
draw_arrow_manual(lon_original(end), lat_original(end), arrow_angle);
draw_arrow_manual(lon_original_3(end), lat_original_3(end), 0);
draw_arrow_manual(lon_original_4(end), lat_original_4(end), 0);
draw_arrow_manual(lon_original_5(end), lat_original_5(end), 0);

% 完全保留你原来的colormap
% colormap(mycolor);
colormap(color_fig1)
% colormap(ax1, (cptcmap('GMT_no_green')));  % 这里用一个发散型配色，方便区分正负%rain
% colormap(slanCM('viridis'));
% 4. 经纬度网格 & 坐标标签
m_grid('linestyle','none',...
    'box','on', ...                    % 添加边框
    'linewidth',0.5, ...               % 网格线宽度
    'fontsize',12,'FontWeight','bold','fontname','Arial', ... 
    'xtick',0:40:360, ...              % 经度每 40° 一格
    'ytick',-80:40:90, ...             % 纬度每 40° 一格
    'linestyle','none' );      

% 坐标轴&标签适配
set(gca,'tickdir','in','fontsize',12,'fontname','times')
title('SSP1-2.6 Scenario','FontSize',12,'FontWeight','normal');
% 添加左上角标注"c"
text(0, 1.07, 'b', ...
    'Units', 'Normalized', ...
    'FontSize', 15, ...
    'FontWeight', 'bold', ...
    'FontName', 'Arial', ...
    'HorizontalAlignment', 'left', ...
    'VerticalAlignment', 'top');

set(gca, 'FontName', 'Arial')
hc = colorbar('location', 'eastoutside','FontSize',12);
ylabel(hc, 'Abyssal OHC trend (J\cdotm^{-2}\cdotcentury^{-1})','FontSize',12,'FontName','Arial','FontWeight','normal');

set(gca, 'FontName', 'Arial')
%%
% exportgraphics(gcf,'F:\Paper\OHC changed of L-POMC\新建文件夹\fig1_三种情景下大面OHC线性趋势\fig1_OHC_area.jpg','Resolution',1500)