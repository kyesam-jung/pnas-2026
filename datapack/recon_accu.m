%% Calculate reconstruction accuracy

clear; clc; close all;

%% 1. Resolve repository and external data paths
repo_dir = fileparts(pwd);
datapack_dir  = fullfile(repo_dir, 'datapack');
dependent_dir = fullfile(repo_dir, 'dependent');
pang_dir      = fullfile(dependent_dir, 'BrainEigenmodes');

addpath(dependent_dir);
addpath(genpath(pang_dir));

%% 2. Load parcellations and cortical mask (as in prepare_datapack.m)
parcellation_dir   = fullfile(pang_dir, 'data', 'parcellations');
parcellation_files = dir(fullfile(parcellation_dir, '*-lh.txt'));
parcellations = [];
for i = 1:length(parcellation_files)
    name = parcellation_files(i).name;
    [~, name_short, ~] = fileparts(name);
    name_short = strsplit(name_short, '_');
    name_short = name_short{end};
    name_short = strsplit(name_short, '-');
    name_short = name_short{1};
    parcellations.(name_short) = int16(dlmread(fullfile(parcellation_dir, name)));
end
parcellations.cortex = logical(dlmread(fullfile(pang_dir, 'data', 'template_surfaces_volumes', 'fsLR_32k_cortex-lh_mask.txt')));

parcellation_eval = 'Glasser360';

%% 3. Load Pang et al. (2023) eigenmodes (200 modes)
base_eigenmodes = [];
base_eigenmodes.Geometric = dlmread(fullfile(pang_dir, 'data', 'results', 'basis_geometric_midthickness-lh_evec_200.txt'));
temp = load(fullfile(pang_dir, 'data', 'results', 'basis_connectome_midthickness-lh_evec_200.mat'), 'eig_vec');
base_eigenmodes.Connectome = temp.eig_vec;
temp = load(fullfile(pang_dir, 'data', 'results', 'basis_connectome_density_matched_midthickness-lh_evec_200.mat'), 'eig_vec');
base_eigenmodes.Connectome_DM = temp.eig_vec;
temp = load(fullfile(pang_dir, 'data', 'results', 'basis_connectome_EDR_midthickness-lh_evec_200.mat'), 'eig_vec');
base_eigenmodes.EDR = temp.eig_vec;
clear temp;

base_emode_names = fields(base_eigenmodes);

%% 4. Load empirical structural connectome and task fMRI data
load(fullfile(pang_dir, 'data', 'empirical', 'S255_high-resolution_group_average_connectome_cortex_nomedial-lh.mat'), 'avgSC_L');
avgSC_L = log(avgSC_L + 1);

load(fullfile(pang_dir, 'data', 'empirical', 'S255_tfMRI_ALLTASKS_raw_lh.mat'), 'zstat');
all_tasks = fields(zstat);
zstat_avg = [];
for i_task = 1:length(all_tasks)
    task = all_tasks{i_task};
    zstat_avg.(task) = mean(zstat.(task), 2, 'omitnan');
end
clear zstat;

%% 5. Compute reconstruction accuracy for n = 200, 180, 100, 50
configs = { ...
    200, 'Schaefer', 'eigenmodes_n200', 'recon_acc_n200'; ...
    180, 'Glasser',  'eigenmodes_n180', 'recon_acc_n180'; ...
    100, 'Schaefer', 'eigenmodes_n100', 'recon_acc_n100'; ...
     50, 'Schaefer', 'eigenmodes_n50',  'recon_acc_n50'  ...
};

for c = 1:size(configs, 1)
    num_modes          = configs{c, 1};
    parcellation_mode_in = configs{c, 2};
    emode_var          = configs{c, 3};
    acc_var            = configs{c, 4};

    fprintf('[+] Running num_modes = %d, parcellation = %s\n', num_modes, parcellation_mode_in);

    % Truncate base eigenmodes to num_modes
    eigenmodes = [];
    for i_emode = 1:length(base_emode_names)
        emode = base_emode_names{i_emode};
        eigenmodes.(emode) = base_eigenmodes.(emode)(:, 1:num_modes);
    end

    % Resolve parcellation scheme for parcel-informed basis vectors
    if strcmp(parcellation_mode_in, 'Schaefer')
        parc_name = sprintf('Schaefer%d', num_modes * 2);
        parc = parcellations.(parc_name);
    elseif strcmp(parcellation_mode_in, 'Glasser')
        parc = parcellations.Glasser360 - 180;
        parc(isnan(parc)) = 0;
    end

    % Build parcel masks and parcel-informed connectome basis
    u_parcels = unique(parc);
    u_parcels(u_parcels <= 0) = [];
    temp_mask = zeros(length(parc), length(u_parcels));
    for i = 1:length(u_parcels)
        temp_mask(parc == u_parcels(i), i) = 1;
    end

    temp_Connectome = zeros(size(temp_mask));
    parc_ctx = parc(parcellations.cortex);
    for i = 1:size(temp_mask, 2)
        temp_Connectome(parcellations.cortex, i) = mean(avgSC_L(parc_ctx == i, :), 'omitnan')';
        temp_Connectome(parc == i, i) = max(temp_Connectome(parc == i, i));
    end

    eigenmodes.(sprintf('%s_mask', parcellation_mode_in))       = temp_mask;
    eigenmodes.(sprintf('%s_Connectome', parcellation_mode_in)) = temp_Connectome;
    clear temp_mask temp_Connectome;

    % Evaluate reconstruction accuracy across all 47 HCP tasks
    eigenmodes_names = fields(eigenmodes);
    recon_acc = nan(length(all_tasks), length(eigenmodes_names));
    eval_parc = parcellations.(parcellation_eval);
    for i_task = 1:length(all_tasks)
        task = all_tasks{i_task};
        fprintf(1, '  task %d/%d: %s\n', i_task, length(all_tasks), task);
        task_avg = zstat_avg.(task);
        ctx = parcellations.cortex & ~isnan(task_avg);
        yparc = mean_parcel_cortex(task_avg, eval_parc, ctx);
        for i_emode = 1:length(eigenmodes_names)
            emode = eigenmodes_names{i_emode};
            X = eigenmodes.(emode);
            lm = fitlm(X(ctx, :), task_avg(ctx));
            fitted = nan(length(task_avg), 1);
            fitted(ctx) = lm.Fitted;
            fparc = mean_parcel_cortex(fitted, eval_parc, ctx);
            recon_acc(i_task, i_emode) = corr(yparc, fparc, 'Rows', 'complete');
        end
    end

    eval(sprintf('%s = eigenmodes;', emode_var));
    eval(sprintf('%s = recon_acc;', acc_var));
end

%% 6. Save results
out_file = fullfile(datapack_dir, 'reconstruction_accuracy.mat');
save(out_file, ...
    'eigenmodes_n200', 'eigenmodes_n180', 'eigenmodes_n100', 'eigenmodes_n50', ...
    'recon_acc_n200',  'recon_acc_n180',  'recon_acc_n100',  'recon_acc_n50', ...
    'eigenmodes_names');
fprintf('Saved recalculated reconstruction accuracy to: %s\n', out_file);
