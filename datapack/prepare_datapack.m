%% Prepare Datapack (DP) for PNAS 2026 Figures
% This script prepares all precomputed data and variables from raw inputs,
% packages them into a single struct `DP`, saves `datapack/datapack.mat`,
% and cleans up workspace variables.
%
% Before running:
%   1. Clone BrainEigenmodes into `dependent/BrainEigenmodes` (or ensure it is present).
%   2. Clone BrainSpace into `dependent/BrainSpace` (or ensure it is present).
%   3. Download S255_tfMRI_ALLTASKS_raw_lh.mat and move it to ../dependent/BrainEigenmodes/data/empirical/
%   4. Download data/eigenmodes/our_connectome_eigenmodes.npy from https://github.com/sina-mansour/brain_eigenmodes.git and convert to txt and move to ../dependent/

clear; clc; close all;

%% 1. Resolve repository paths
repo_dir = fileparts(pwd);
datapack_dir = fullfile(repo_dir, 'datapack');
dependent_dir = fullfile(repo_dir, 'dependent');
pang_dir = fullfile(dependent_dir, 'BrainEigenmodes');

addpath(dependent_dir);
addpath(genpath(pang_dir));
addpath(genpath(fullfile(dependent_dir, 'BrainSpace')));

%% 2. Configure external input file paths
raw_paths.recon_accuracy     = fullfile(datapack_dir, 'reconstruction_accuracy.mat');
raw_paths.rot5000_spin       = fullfile(datapack_dir, 'HCPtasks_reconstruction_200modes_5000rotates.mat');
raw_paths.rot_spheres_spin   = fullfile(datapack_dir, 'HCPtasks_5000rotates_rotation_spheres-spin_seed1.mat');  % ./rotate_surf.m
raw_paths.rot_spheres_moran  = fullfile(datapack_dir, 'HCPtasks_5000rotates_rotation_spheres-moran_seed1.mat'); % ./rotate_surf.m
raw_paths.spin_vs_beta       = fullfile(datapack_dir, 'spin_vs_beta.mat');
raw_paths.tfmri_alltasks     = fullfile(pang_dir,'data','empirical','S255_tfMRI_ALLTASKS_raw_lh.mat');
raw_paths.connectome_modes   = fullfile(dependent_dir,'our_connectome_eigenmodes.txt');

% Template surface and mask paths (from BrainEigenmodes)
path_sphere   = fullfile(pang_dir, 'data', 'template_surfaces_volumes', 'fsLR_32k_sphere-lh.vtk');
path_inflated = fullfile(pang_dir, 'data', 'template_surfaces_volumes', 'fsLR_32k_inflated-lh.vtk');
path_surface  = fullfile(pang_dir, 'data', 'template_surfaces_volumes', 'fsLR_32k_midthickness-lh.vtk');

%% 3. Load template surface and cortical mask
cortex = dlmread(fullfile(pang_dir, 'data', 'template_surfaces_volumes', 'fsLR_32k_cortex-lh_mask.txt'));
cortex_ind = find(cortex);

[vertices, faces] = read_vtk(path_surface);
surface_midthickness.vertices = vertices';
surface_midthickness.faces = faces';

%% 4. Load empirical task fMRI data and compute group averages
load(raw_paths.tfmri_alltasks, 'zstat');
key_tasks = {'emotion_faces_shapes', 'gambling_punish_reward', 'language_math_story', ...
    'motor_cue_avg', 'relational_match_rel', 'social_tom_random', 'wm_2bk_0bk'};
all_tasks = fields(zstat);
zstat_avg = [];
for i_task = 1:length(all_tasks)
    task = all_tasks{i_task};
    zstat_avg.(task) = mean(zstat.(task), 2, 'omitnan');
end
clear zstat;

%% 5. Load eigenmodes, reconstruction accuracies, and rotations
if ~isfile(raw_paths.recon_accuracy)
    recon_accu;
end
load(raw_paths.recon_accuracy, ...
    'eigenmodes_n50', 'eigenmodes_n100', 'eigenmodes_n180', 'eigenmodes_n200', ...
    'recon_acc_n50', 'recon_acc_n100', 'recon_acc_n180', 'recon_acc_n200', 'eigenmodes_names');
recon_acc_without_rotate_n200 = recon_acc_n200([44,19,41,11,47,3,30], :); % key tasks

% Rotations with 'spin' and 'moran' schemes
if ~isfile(raw_paths.rot_spheres_spin) || ~isfile(raw_paths.rot_spheres_moran)
    zstat_avg_key = struct();
    for i_key = 1:numel(key_tasks)
        zstat_avg_key.(key_tasks{i_key}) = zstat_avg.(key_tasks{i_key});
    end
end
if ~isfile(raw_paths.rot_spheres_spin)
    seed = 1;
    num_rotates = 5000;
    zstat_rotates = rotate_surf(zstat_avg_key, seed, 'spin', num_rotates);
    save(raw_paths.rot_spheres_spin,'seed','zstat_rotates','key_tasks','zstat_avg_key','-v7.3');
    spin = struct('zstat_avg', zstat_avg_key, 'zstat_rotates', zstat_rotates);
else
    spin  = load(raw_paths.rot_spheres_spin, 'zstat_avg', 'zstat_rotates');
end
if ~isfile(raw_paths.rot_spheres_moran)
    seed = 1;
    num_rotates = 5000;
    zstat_rotates = rotate_surf(zstat_avg_key, seed, 'moran', num_rotates);
    save(raw_paths.rot_spheres_moran,'seed','zstat_rotates','key_tasks','zstat_avg_key','-v7.3');
    moran = struct('zstat_avg', zstat_avg_key, 'zstat_rotates', zstat_rotates);
else
    moran = load(raw_paths.rot_spheres_moran, 'zstat_avg', 'zstat_rotates');
end

% Reconstruction accuracy with 5000 rotations ('spin')
if ~isfile(raw_paths.rot5000_spin)
    recon_accu_rotate5000;
    save(raw_paths.rot5000_spin,'recon_acc_n200_rot5000');
else
    load(raw_paths.rot5000_spin,'recon_acc_n200_rot5000');
end

%% 6. Rotation vs. Beta
if ~isfile(raw_paths.spin_vs_beta)
    % get geometric eigenmodes
    eigenmodes = eigenmodes_n200.Geometric;

    % At parcellated level
    parc_name = 'Glasser360';
    parc = dlmread(fullfile(pang_dir,'data','parcellations',sprintf('fsLR_32k_%s-%s.txt', parc_name, 'lh')));
    numRotation = 5000;

    % Rotation (Spin)
    corr_geom_beta_spin = [];
    corr_orig_rotate_spin = [];
    basis = eigenmodes(cortex_ind, :);
    parc_ctx = parc(cortex_ind);
    for nTask = 1:numel(key_tasks)
        corr_geom_beta_spin.(key_tasks{nTask}) = nan(numRotation,1);
        corr_orig_rotate_spin.(key_tasks{nTask}) = nan(numRotation,1);
        orig_task = spin.zstat_avg.(key_tasks{nTask});
        orig_task = orig_task(cortex_ind);
        recon_geom_beta = calc_eigendecomposition(orig_task, basis, 'matrix');
        for nRotation = 1:numRotation
            data_to_reconstruct = squeeze(spin.zstat_rotates.(key_tasks{nTask}){1,1}(:,1,nRotation));
            data_to_reconstruct = data_to_reconstruct(cortex_ind);
            nan_ind = isnan(data_to_reconstruct);
            recon_geom_beta_spin = calc_eigendecomposition(data_to_reconstruct(~nan_ind), basis(~nan_ind,:), 'matrix');
            corr_geom_beta_spin.(key_tasks{nTask})(nRotation,1) = corr(recon_geom_beta,recon_geom_beta_spin);
            % parcel-level correlation
            corr_orig_rotate_spin.(key_tasks{nTask})(nRotation,1) = corr(calc_parcellate(parc_ctx(~nan_ind),orig_task(~nan_ind)),calc_parcellate(parc_ctx(~nan_ind),data_to_reconstruct(~nan_ind)));
        end
    end
    corr_orig_rotate_spin_vertex_level = corr_orig_rotate_spin;
    corr_orig_rotate_spin_parcel_level = corr_orig_rotate_spin;
    save(raw_paths.spin_vs_beta,'corr_orig_rotate_spin_parcel_level','corr_geom_beta_spin');

    % Rotation (Moran)
    corr_geom_beta_moran = [];
    corr_orig_rotate_moran = [];
    for nTask = 1:numel(key_tasks)
        corr_geom_beta_moran.(key_tasks{nTask}) = nan(numRotation,1);
        corr_orig_rotate_moran.(key_tasks{nTask}) = nan(numRotation,1);
        orig_task = moran.zstat_avg.(key_tasks{nTask});
        orig_task = orig_task(cortex_ind);
        recon_geom_beta = calc_eigendecomposition(orig_task, basis, 'matrix');
        for nRotation = 1:numRotation
            data_to_reconstruct = squeeze(moran.zstat_rotates.(key_tasks{nTask})(:,1,nRotation));
            nan_ind = isnan(data_to_reconstruct);
            recon_geom_beta_spin = calc_eigendecomposition(data_to_reconstruct(~nan_ind), basis(~nan_ind,:), 'matrix');
            corr_geom_beta_moran.(key_tasks{nTask})(nRotation,1) = corr(recon_geom_beta,recon_geom_beta_spin);
            % parcel-level correlation
            corr_orig_rotate_moran.(key_tasks{nTask})(nRotation,1) = corr(calc_parcellate(parc_ctx(~nan_ind),orig_task(~nan_ind)),calc_parcellate(parc_ctx(~nan_ind),data_to_reconstruct(~nan_ind)));
        end
    end
    corr_orig_rotate_moran_parcel_level = corr_orig_rotate_moran;
    save(raw_paths.spin_vs_beta,'corr_orig_rotate_moran_parcel_level','corr_geom_beta_moran','-append')
else
    load(raw_paths.spin_vs_beta, ...
        'corr_geom_beta_spin', 'corr_orig_rotate_spin_parcel_level', ...
        'corr_geom_beta_moran', 'corr_orig_rotate_moran_parcel_level');
end

%% 7. Convert pictures to cortical surface data (Figure 1)
pic_data = [];
pic_orig = [];
pic_name = {'Mona_Lisa', 'Art_01', 'A_Bouquet', 'Hussars', 'Photo_01', 'Cat'};
pic_name_plot = {'Mona Lisa', 'Art', 'A Bouquet', 'Hussars', 'Photo', 'Cat'};
numPic = numel(pic_name);
for nPic = 1:numPic
    path_picture = fullfile(repo_dir, 'pictures', sprintf('%s.jpeg', pic_name{nPic}));
    [cdata, img] = convert_2dim_to_surface(path_picture, path_sphere, []);
    pic_data.(pic_name{nPic}) = cdata * 40 - 20;
    pic_orig.(pic_name{nPic}) = img * 40 - 20;
end

%% 8. Pre-calculation: Figure 1
hemisphere = 'lh';
num_modes = size(eigenmodes_n200.Geometric, 2);
data_to_reconstruct = pic_data;

% Reconstruction beta coefficients using 1 to num_modes eigenmodes
recon_beta = [];
for nPic = 1:numPic
    recon_beta.(pic_name{nPic}) = zeros(num_modes, num_modes);
    for mode = 1:num_modes
        basis = eigenmodes_n200.Geometric(cortex_ind, 1:mode);
        recon_beta.(pic_name{nPic})(1:mode, mode) = calc_eigendecomposition( ...
            data_to_reconstruct.(pic_name{nPic})(cortex_ind), basis, 'matrix');
    end
end

% Reconstruction accuracy at parcellated and vertex levels
parc_name = 'Glasser360';
parc = dlmread(fullfile(pang_dir, 'data', 'parcellations', sprintf('fsLR_32k_%s-%s.txt', parc_name, hemisphere)));
recon_corr_parc   = [];
recon_corr_vertex = [];
for nPic = 1:numPic
    recon_corr_parc.(pic_name{nPic}) = zeros(1, num_modes);
    recon_corr_vertex.(pic_name{nPic}) = zeros(1, num_modes);
    for mode = 1:num_modes
        recon_temp = eigenmodes_n200.Geometric(:, 1:mode) * recon_beta.(pic_name{nPic})(1:mode, mode);
        recon_corr_parc.(pic_name{nPic})(mode) = corr( ...
            calc_parcellate(parc, data_to_reconstruct.(pic_name{nPic})), ...
            calc_parcellate(parc, recon_temp));
        recon_corr_vertex.(pic_name{nPic})(mode) = corr( ...
            data_to_reconstruct.(pic_name{nPic})(cortex_ind), ...
            recon_temp(cortex_ind));
    end
end

temp_fitted     = [];
temp_acc        = [];
temp_acc_vertex = [];
for nPic = 1:numPic
    recon_temp = eigenmodes_n200.Geometric * recon_beta.(pic_name{nPic})(:, 200);
    temp_fitted.(pic_name{nPic}) = recon_temp;
    temp_acc.(pic_name{nPic}) = corr( ...
        calc_parcellate(parc, data_to_reconstruct.(pic_name{nPic})), ...
        calc_parcellate(parc, recon_temp));
    temp_acc_vertex.(pic_name{nPic}) = corr( ...
        data_to_reconstruct.(pic_name{nPic})(cortex_ind), ...
        recon_temp(cortex_ind));
end

baseNums = [50, 100, 200];
all_pic_acc_vec = nan(numPic, 3, numel(baseNums));
all_pic_acc_vec_vertex = nan(numPic, 3, numel(baseNums));
for nPic = 1:numPic
    all_pic_acc_vec(nPic, 1, :) = recon_corr_parc.(pic_name{nPic})(1, baseNums);
    all_pic_acc_vec_vertex(nPic, 1, :) = recon_corr_vertex.(pic_name{nPic})(1, baseNums);

    % Schaefer 100 (n=50)
    basis = eigenmodes_n50.Schaefer_mask(cortex_ind, :);
    temp_recon_beta = calc_eigendecomposition(data_to_reconstruct.(pic_name{nPic})(cortex_ind), basis, 'matrix');
    recon_temp = eigenmodes_n50.Schaefer_mask * temp_recon_beta;
    all_pic_acc_vec(nPic, 2, 1) = corr(calc_parcellate(parc, data_to_reconstruct.(pic_name{nPic})), calc_parcellate(parc, recon_temp));
    all_pic_acc_vec_vertex(nPic, 2, 1) = corr(data_to_reconstruct.(pic_name{nPic})(cortex_ind), recon_temp(cortex_ind));

    % Schaefer 200 (n=100)
    basis = eigenmodes_n100.Schaefer_mask(cortex_ind, :);
    temp_recon_beta = calc_eigendecomposition(data_to_reconstruct.(pic_name{nPic})(cortex_ind), basis, 'matrix');
    recon_temp = eigenmodes_n100.Schaefer_mask * temp_recon_beta;
    all_pic_acc_vec(nPic, 2, 2) = corr(calc_parcellate(parc, data_to_reconstruct.(pic_name{nPic})), calc_parcellate(parc, recon_temp));
    all_pic_acc_vec_vertex(nPic, 2, 2) = corr(data_to_reconstruct.(pic_name{nPic})(cortex_ind), recon_temp(cortex_ind));

    % Schaefer 400 (n=200)
    basis = eigenmodes_n200.Schaefer_mask(cortex_ind, :);
    temp_recon_beta = calc_eigendecomposition(data_to_reconstruct.(pic_name{nPic})(cortex_ind), basis, 'matrix');
    recon_temp = eigenmodes_n200.Schaefer_mask * temp_recon_beta;
    all_pic_acc_vec(nPic, 2, 3) = corr(calc_parcellate(parc, data_to_reconstruct.(pic_name{nPic})), calc_parcellate(parc, recon_temp));
    all_pic_acc_vec_vertex(nPic, 2, 3) = corr(data_to_reconstruct.(pic_name{nPic})(cortex_ind), recon_temp(cortex_ind));

    % Schaefer+Connectome (n=50)
    basis = eigenmodes_n50.Schaefer_Connectome(cortex_ind, :);
    temp_recon_beta = calc_eigendecomposition(data_to_reconstruct.(pic_name{nPic})(cortex_ind), basis, 'matrix');
    recon_temp = eigenmodes_n50.Schaefer_Connectome * temp_recon_beta;
    all_pic_acc_vec(nPic, 3, 1) = corr(calc_parcellate(parc, data_to_reconstruct.(pic_name{nPic})), calc_parcellate(parc, recon_temp));
    all_pic_acc_vec_vertex(nPic, 3, 1) = corr(data_to_reconstruct.(pic_name{nPic})(cortex_ind), recon_temp(cortex_ind));

    % Schaefer+Connectome 200 (n=100)
    basis = eigenmodes_n100.Schaefer_Connectome(cortex_ind, :);
    temp_recon_beta = calc_eigendecomposition(data_to_reconstruct.(pic_name{nPic})(cortex_ind), basis, 'matrix');
    recon_temp = eigenmodes_n100.Schaefer_Connectome * temp_recon_beta;
    all_pic_acc_vec(nPic, 3, 2) = corr(calc_parcellate(parc, data_to_reconstruct.(pic_name{nPic})), calc_parcellate(parc, recon_temp));
    all_pic_acc_vec_vertex(nPic, 3, 2) = corr(data_to_reconstruct.(pic_name{nPic})(cortex_ind), recon_temp(cortex_ind));

    % Schaefer+Connectome 400 (n=200)
    basis = eigenmodes_n200.Schaefer_Connectome(cortex_ind, :);
    temp_recon_beta = calc_eigendecomposition(data_to_reconstruct.(pic_name{nPic})(cortex_ind), basis, 'matrix');
    recon_temp = eigenmodes_n200.Schaefer_Connectome * temp_recon_beta;
    all_pic_acc_vec(nPic, 3, 3) = corr(calc_parcellate(parc, data_to_reconstruct.(pic_name{nPic})), calc_parcellate(parc, recon_temp));
    all_pic_acc_vec_vertex(nPic, 3, 3) = corr(data_to_reconstruct.(pic_name{nPic})(cortex_ind), recon_temp(cortex_ind));
end

%% 9. Pre-calculation: Figure 3 (min/max correlation rotated maps)
MM_IDX_SPIN  = [];
MM_MAP_SPIN  = [];
MM_IDX_MORAN = [];
MM_MAP_MORAN = [];
for nTask = 1:numel(key_tasks)
    % Spin
    y = corr_orig_rotate_spin_parcel_level.(key_tasks{nTask})';
    idx_max = find(max(y) == y);
    idx_min = find(min(y) == y);
    idx = [idx_min, idx_max];
    MM_IDX_SPIN.(key_tasks{nTask}) = idx;
    cdata_min = squeeze(spin.zstat_rotates.(key_tasks{nTask}){1,1}(:, 1, idx(1)));
    cdata_max = squeeze(spin.zstat_rotates.(key_tasks{nTask}){1,1}(:, 1, idx(2)));
    MM_MAP_SPIN.(key_tasks{nTask}) = [cdata_min, cdata_max];

    % Moran
    y = corr_orig_rotate_moran_parcel_level.(key_tasks{nTask})';
    idx_max = find(max(y) == y);
    idx_min = find(min(y) == y);
    idx = [idx_min, idx_max];
    MM_IDX_MORAN.(key_tasks{nTask}) = idx;
    cdata_min = zeros(size(surface_midthickness.vertices, 1), 1);
    cdata_min(cortex_ind) = squeeze(moran.zstat_rotates.(key_tasks{nTask})(:, 1, idx(1)));
    cdata_max = zeros(size(surface_midthickness.vertices, 1), 1);
    cdata_max(cortex_ind) = squeeze(moran.zstat_rotates.(key_tasks{nTask})(:, 1, idx(2)));
    MM_MAP_MORAN.(key_tasks{nTask}) = [cdata_min, cdata_max];
end
clear moran spin;

%% 10. Pre-calculation: Figure 4 (leverage vs. reconstruction error)
connectome_eigenmodes = readmatrix(raw_paths.connectome_modes);
cortex_connectome_eigenmodes = zeros(size(cortex, 1), 200);
cortex_connectome_eigenmodes(cortex_ind, 1:200) = connectome_eigenmodes(:, 1:200);
eigenmodes_n200.ConnectomeEigenmodes = cortex_connectome_eigenmodes;
eigenmodes_n200 = rmfield(eigenmodes_n200, 'Schaefer_mask');
eigenmodes_n200 = rmfield(eigenmodes_n200, 'Schaefer_Connectome');
eigenmodes_names = fields(eigenmodes_n200);

parcellation_dir = fullfile(pang_dir, 'data', 'parcellations');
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

parcellation = parcellations.Glasser360;
cortex_mask  = parcellations.cortex;
use_tasks    = all_tasks;
Data = [];

for num_modes = 200
    eigenmodes = [];
    eigenmodes_leverage = [];
    fprintf('[+] Number of modes: %i\n', num_modes);

    for i_emode = 1:length(eigenmodes_names)
        emode = eigenmodes_names{i_emode};
        fprintf('    Eigenmode: %s\n', emode);
        Phi = eigenmodes_n200.(emode)(:, 1:num_modes);
        [leverage, ~, ~] = calculate_leverage(Phi);
        eigenmodes.(emode) = Phi;
        eigenmodes_leverage.(emode) = leverage;
    end

    % Original task maps
    recon_err = [];
    for i_task = 1:length(use_tasks)
        task = use_tasks{i_task};
        fprintf(1, 'task %d/%d: %s\n', i_task, length(use_tasks), task);
        task_avg = zstat_avg.(task);
        recon_err.(task) = zeros(size(eigenmodes.(eigenmodes_names{1}), 1), length(eigenmodes_names));
        for i_emode = 1:length(eigenmodes_names)
            emode = eigenmodes_names{i_emode};
            [~, fitted, ~] = fitlm_cortex(eigenmodes.(emode), task_avg, cortex_mask, parcellation);
            recon_err.(task)(:, i_emode) = task_avg - fitted;
        end
    end

    % error and correlations
    err_vertex = [];
    err_parcel = [];
    corrs_vertex  = [];
    corrs_parcel  = [];
    for i_emode = 1:length(eigenmodes_names)
        emode = eigenmodes_names{i_emode};
        err_vertex.(emode) = zeros(sum(cortex_mask == 1), 2);
        err_vertex.(emode)(:, 1) = eigenmodes_leverage.(emode)(cortex_mask == 1, 1);

        lev_parcel_tmp = mean_parcel_cortex(eigenmodes_leverage.(emode), parcellation, cortex_mask);
        err_parcel.(emode) = zeros(numel(lev_parcel_tmp), 2);
        err_parcel.(emode)(:, 1) = lev_parcel_tmp;

        corrs_vertex.(emode) = nan(1, length(use_tasks));
        corrs_parcel.(emode) = nan(1, length(use_tasks));
        for i_task = 1:length(use_tasks)
            task = use_tasks{i_task};
            err_i_vertex = recon_err.(task)(cortex_mask == 1, i_emode);
            err_vertex.(emode)(:, 2) = err_vertex.(emode)(:, 2) + err_i_vertex;
            corrs_vertex.(emode)(i_task) = corr(err_vertex.(emode)(:, 1), abs(err_i_vertex), 'Rows', 'complete');

            err_i_parcel = mean_parcel_cortex(recon_err.(task)(:, i_emode), parcellation, cortex_mask);
            err_parcel.(emode)(:, 2) = err_parcel.(emode)(:, 2) + err_i_parcel;
            corrs_parcel.(emode)(i_task) = corr(err_parcel.(emode)(:, 1), abs(err_i_parcel), 'Rows', 'complete');
        end
        err_vertex.(emode)(:, 2) = err_vertex.(emode)(:, 2) ./ length(use_tasks);
        err_parcel.(emode)(:, 2) = err_parcel.(emode)(:, 2) ./ length(use_tasks);
        cr_vertex = corr(err_vertex.(emode)(:, 1), abs(err_vertex.(emode)(:, 2)), 'Rows', 'complete');
        fprintf(1, 'Mode (vertex level): %s, Corr: %.4f\n', emode, cr_vertex);
        cr_parcel = corr(err_parcel.(emode)(:, 1), abs(err_parcel.(emode)(:, 2)), 'Rows', 'complete');
        fprintf(1, 'Mode (parcel level): %s, Corr: %.4f\n', emode, cr_parcel);
    end

    Data.(sprintf('err_vertex_%imodes', num_modes))          = err_vertex;
    Data.(sprintf('corrs_vertex_%imodes', num_modes))        = corrs_vertex;
    Data.(sprintf('err_parcel_%imodes', num_modes))          = err_parcel;
    Data.(sprintf('corrs_parcel_%imodes', num_modes))        = corrs_parcel;
    Data.(sprintf('recon_err_vertex_%imodes', num_modes))    = recon_err;
    Data.(sprintf('eigenmodes_leverage_%imodes', num_modes)) = eigenmodes_leverage;
end

%% 11. Assemble Datapack (DP), save datapack.mat, and clean scratch
DP = struct();

% Shared geometry & masks
DP.common.surface_midthickness = surface_midthickness;
DP.common.cortex               = cortex_mask;
DP.common.cortex_ind           = cortex_ind;
DP.common.parcellation         = parcellation;

% Figure 1
DP.fig1.pic_name        = pic_name;
DP.fig1.pic_name_plot   = pic_name_plot;
DP.fig1.numPic          = numPic;
DP.fig1.pic_orig        = pic_orig;
DP.fig1.pic_data        = pic_data;
DP.fig1.temp_fitted     = temp_fitted;
DP.fig1.temp_acc        = temp_acc;
DP.fig1.recon_corr_parc = recon_corr_parc;
DP.fig1.all_pic_acc_vec = all_pic_acc_vec;

% Figure 2
DP.fig2.recon_acc_n200                = recon_acc_n200;
DP.fig2.recon_acc_n100                = recon_acc_n100;
DP.fig2.recon_acc_n50                 = recon_acc_n50;
DP.fig2.recon_acc_without_rotate_n200 = recon_acc_without_rotate_n200;
DP.fig2.recon_acc_n200_rot5000        = recon_acc_n200_rot5000;
DP.fig2.zstat_avg_spin                = zstat_avg;

% Figure 3
DP.fig3.key_tasks                           = key_tasks;
DP.fig3.corr_geom_beta_spin                 = corr_geom_beta_spin;
DP.fig3.corr_orig_rotate_spin_parcel_level  = corr_orig_rotate_spin_parcel_level;
DP.fig3.corr_geom_beta_moran                = corr_geom_beta_moran;
DP.fig3.corr_orig_rotate_moran_parcel_level = corr_orig_rotate_moran_parcel_level;
DP.fig3.zstat_avg                           = zstat_avg;
DP.fig3.MM_MAP_SPIN                         = MM_MAP_SPIN;
DP.fig3.MM_MAP_MORAN                        = MM_MAP_MORAN;

% Figure 4
DP.fig4.eigenmodes_names = eigenmodes_names;
DP.fig4.use_tasks        = use_tasks;
DP.fig4.Data             = struct( ...
    'err_vertex_200modes',          Data.err_vertex_200modes, ...
    'eigenmodes_leverage_200modes', Data.eigenmodes_leverage_200modes, ...
    'recon_err_vertex_200modes',    Data.recon_err_vertex_200modes);

datapack_file = fullfile(datapack_dir, 'datapack.mat');
save(datapack_file, 'DP', '-v7.3');
fprintf('Saved datapack to: %s\n', datapack_file);

% Clean unnecessary workspace variables
clearvars -except DP datapack_file;
