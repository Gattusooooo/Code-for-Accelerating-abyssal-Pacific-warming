%% 深度区间内
% ———— 1. 用户只需在这里改成自己想要的深度范围 lev1、lev2 ————
lev1 = 100;    % 下边界深度（单位：m），例如 300
lev2 = 6000;   % 上边界深度（单位：m），例如 1000
% 注意 lev1 < lev2，并且都在 level 向量的范围之内。

% ———— 2. 找到 level 向量中落在 [lev1, lev2] 范围内的所有索引 ————
idx_range = find( level >= lev1 & level <= lev2 );
% 检查是否非空
if isempty(idx_range)
    error('在 level 向量中未找到任何落在 [%g, %g] m 之间的深度。', lev1, lev2);
end

% （可选）显示一下选中的深度区间
fprintf('选中了 level(%d:%d) 共 %d 个层，实际深度范围 [%g, %g] m。\n', ...
        idx_range(1), idx_range(end), numel(idx_range), level(idx_range(1)), level(idx_range(end)));

% ———— 3. 提取“前十年”和“最后十年”在该深度区间内的密度剖面矩阵 ————
%   维度：[nlat × numel(idx_range)]
diff_rho_10_lonmean_range = diff_rho_10_lonmean(:, idx_range);
diff_delta_rho_temp_10_lonmean_range = diff_delta_rho_temp_10_lonmean(:, idx_range);
diff_delta_rho_sal_10_lonmean_range = diff_delta_rho_sal_10_lonmean (:, idx_range);
diff_delta_rho_interaction_10_lonmean_range = diff_delta_rho_interaction_10_lonmean(:, idx_range);

% 下面这行把 raw_data 中的每个元素 x 映射成 sign(x)*log10(abs(x)+eps)：
% data_rho = sign(diff_rho_10_lonmean_range) .* (log(abs(diff_rho_10_lonmean_range) + 1));
% data_temp = sign(diff_delta_rho_temp_10_lonmean_range) .* (log(abs(diff_delta_rho_temp_10_lonmean_range) + 1));
% data_sal = sign(diff_delta_rho_sal_10_lonmean_range) .* (log(abs(diff_delta_rho_sal_10_lonmean_range) + 1));
data_rho = diff_rho_10_lonmean_range;
data_temp = diff_delta_rho_temp_10_lonmean_range;
data_sal = diff_delta_rho_sal_10_lonmean_range;

