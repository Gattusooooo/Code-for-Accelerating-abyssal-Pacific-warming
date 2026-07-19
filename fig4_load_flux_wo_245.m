function total_heat = load_flux_wo_245(model_name)
    % 加载指定模式的热含量数据
    % 输入: model_name - 模式名称，如'CAS-ESM2-0'或'IPSL-CM6A-LR'
    % 输出: total_heat - 从.mat文件中加载的变量
    
    % 基础路径
    base_path = 'F:\Paper\OHC changed of L-POMC\Code\fig_垂向流速\data\SSP245\';
    
    % 构建完整文件路径
    % 假设情景是SSP585，如有其他情景可修改此处或作为参数传入
    scenario = 'SSP245';
    filename = [scenario, '_', model_name, '_wo.mat'];
    full_path = fullfile(base_path, filename);
    
    % 检查文件是否存在
    if ~exist(full_path, 'file')
        error('文件不存在: %s', full_path);
    end
    
    % 导入数据
    try
        data = load(full_path);
        % 提取total_heat变量
        total_heat = data.wo_flux;
        disp(['成功导入数据: ', full_path]);
    catch err
        error('导入数据时出错: %s', err.message);
    end
end