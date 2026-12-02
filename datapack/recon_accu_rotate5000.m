%% Recalculate 5000-rotation reconstruction accuracy (`recon_rotateadd`)

if ~exist('parc', 'var')
    parc = int16(dlmread(fullfile(pang_dir, 'data', 'parcellations', 'fsLR_32k_Glasser360-lh.txt')));
end

eigenmodes = eigenmodes_n200;
for i_mode = 1:length(eigenmodes_names)
    emode = eigenmodes_names{i_mode};
    eigenmodes.(emode) = double(eigenmodes.(emode));
end

if ~exist('num_rotates', 'var')
    num_rotates = size(spin.zstat_rotates.(key_tasks{1}){1,1}, 3);
end

num_modes = length(eigenmodes_names);
recon_rotateadd = [];

for i_task = 1:length(key_tasks)
    task = key_tasks{i_task};
    fprintf(1, 'task %d/%d: %s\n', i_task, length(key_tasks), task);
    task_avg = spin.zstat_avg.(task);
    task_rotates = spin.zstat_rotates.(task);
    if iscell(task_rotates)
        assert(numel(task_rotates) == 1);
        task_rotates = task_rotates{1};
    end

    recon_ra = nan(num_rotates, num_modes);
    for i_rot = 1:num_rotates
        task_rand = task_rotates(:, :, i_rot);
        if size(task_rand, 1) == 29696
            tmp_task_rand = nan(size(task_avg));
            tmp_task_rand(cortex) = task_rand;
            task_rand = tmp_task_rand;
        end
        task_avg_rand = task_avg + task_rand;

        ctx = cortex & ~isnan(task_avg_rand);
        yparc = mean_parcel_cortex(task_avg_rand, parc, ctx);

        for i_mode = 1:num_modes
            emode = eigenmodes_names{i_mode};
            X = eigenmodes.(emode);
            lm = fitlm(X(ctx, :), task_avg_rand(ctx));
            fitted = nan(length(task_avg_rand), 1);
            fitted(ctx) = lm.Fitted;
            fparc = mean_parcel_cortex(fitted, parc, ctx);
            [rho, ~] = corr(yparc, fparc, 'Rows', 'complete');
            recon_ra(i_rot, i_mode) = rho;
        end
    end
    recon_rotateadd.(task) = recon_ra;
end

recon_acc_n200_rot5000 = recon_rotateadd;
