function data_paths = generate_model_paths_thetao(name)
    % 仅生成所有模式的数据路径，不加载文件
    % 输入:
    %   name - 模式名称列表（cell数组，如{'CAS-ESM2-0', 'CMCC-ESM2', ...}）
    % 输出:
    %   data_paths - 所有模式的完整数据路径(cell数组)
    
    % 检查输入是否有效
    if ~iscell(name) || isempty(name)
        error('输入参数必须是非空的cell数组');
    end
    
    % 基础路径组成部分
    % base_path_prefix = 'G:\CMIP6\SSP585\yeargrid\thetao';
    % base_path_prefix = 'G:\CMIP6\SSP245\yeargrid\thetao';
    base_path_prefix = 'G:\CMIP6\SSP126\yeargrid\thetao';
    base_path_suffix = '\thetao_year_';
    % file_suffix = '_ssp585_r1i1p1f1_gn_201501-210012_grid.nc';
    % file_suffix = '_ssp245_r1i1p1f1_gn_201501-210012_grid.nc';
    file_suffix = '_ssp126_r1i1p1f1_gn_201501-210012_grid.nc';
    
    % 初始化路径存储变量
    num_models = length(name);
    data_paths = cell(num_models, 1);
    
    % 循环生成每个模式的完整路径
    for i = 1:num_models
        model_name = name{i};
        
        % 构建完整路径字符串
        data_paths{i} = [base_path_prefix, ...
                         base_path_suffix, ...
                         model_name, ...
                         file_suffix];
    end
    
    % 显示生成的路径信息
    disp('数据路径生成完成:');
    for i = 1:num_models
        disp([num2str(i), '. ', name{i}, ': ', data_paths{i}]);
    end
end

