%% 3. 定义函数：对单个情景数据进行分段纬度平均
function [depth_vec, temp_vec] = process_data(data_matrix, lat, level, segments)
    depth_vec = []; % 存储最终的深度序列
    temp_vec = [];  % 存储最终的温度差序列
    
    for i = 1:size(segments, 1)
        % --- 3.1 获取当前段的范围 ---
        d1 = segments(i, 1); % 深度起始
        d2 = segments(i, 2); % 深度结束
        lat1 = segments(i, 3); % 纬度南界 (如-79)
        lat2 = segments(i, 4); % 纬度北界 (如-63)
        
        % --- 3.2 找到当前深度段的索引 ---
        idx_depth = find(level >= d1 & level <= d2);
        if isempty(idx_depth), continue; end % 如果该段无数据则跳过
        
        % --- 3.3 找到当前纬度带的索引 ---
        idx_lat = find(lat >= lat1 & lat <= lat2);
        if isempty(idx_lat), continue; end % 如果该纬度带无数据则跳过
        
        % --- 3.4 提取数据并计算纬度平均 ---
        % data_matrix 维度是 lat × level
        sub_data = data_matrix(idx_lat, idx_depth); 
        mean_temp = nanmean(sub_data, 1); % 对第一维(纬度)求平均，得到 1×n_depth
        
        % --- 3.5 拼接结果 ---
        depth_vec = [depth_vec; level(idx_depth)];
        temp_vec = [temp_vec; mean_temp'];
    end
end