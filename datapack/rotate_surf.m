function surf_rotates = rotate_surf(surf, seed, method, num_rotates)
% ROTATE_SURF Rotate cortical surface data using spin or Moran null models.
%   surf_rotates = rotate_surf(surf, seed, method)
%   surf_rotates = rotate_surf(surf, seed, method, num_rotates)
%
% Inputs:
%   surf        : N x 1 vertex vector (e.g., zstat_avg.(task)) or struct of
%                 N x 1 vertex vectors (e.g., zstat_avg)
%   seed        : random seed (default: 1)
%   method      : 'spin' or 'moran'
%   num_rotates : number of rotations (default: 10)
%
% Output:
%   surf_rotates: rotated data (N x 1 x num_rotates for 'spin',
%                 N_cortex x 1 x num_rotates for 'moran'), or struct matching
%                 input fields.

if ~exist('seed', 'var') || isempty(seed)
    seed = 1;
end
if ~exist('method', 'var') || isempty(method)
    error('method must be ''spin'' or ''moran''.');
end
if ~exist('num_rotates', 'var') || isempty(num_rotates)
    num_rotates = 10;
end

method = lower(method);
if ~ismember(method, {'spin', 'moran'})
    error('Unknown method: %s. Must be ''spin'' or ''moran''.', method);
end

% Resolve repository paths (works from any working directory)
repo_dir = fileparts(pwd);
dependent_dir = fullfile(repo_dir, 'dependent');
pang_dir      = fullfile(dependent_dir, 'BrainEigenmodes');
brainspace_dir = fullfile(dependent_dir, 'BrainSpace', 'matlab');

if ~exist('spin_permutations', 'file')
    addpath(genpath(brainspace_dir));
end

% Load Conte69 left-hemisphere sphere
[sphere_lh, ~] = load_conte69('spheres');

% Load cortical mask and MEM if using Moran spectral randomization
if strcmp(method, 'moran')
    cortex_mask = logical(dlmread(fullfile(pang_dir, 'data', 'template_surfaces_volumes', 'fsLR_32k_cortex-lh_mask.txt')));
    mem_file = fullfile(this_dir, 'MEM_spheres.mat');
    if isfile(mem_file)
        load(mem_file, 'MEM');
    else
        MEM = compute_mem(sphere_lh, 'mask', ~cortex_mask, 'n_ring', 1e4, 'distance_metric', 'geodesic');
    end
end

% Perform rotations
if isstruct(surf)
    task_names = fields(surf);
    surf_rotates = [];
    for i_task = 1:length(task_names)
        task = task_names{i_task};
        rng(seed);
        if strcmp(method, 'spin')
            rot = spin_permutations(surf.(task), sphere_lh, num_rotates);
            surf_rotates.(task) = rot{1, 1};
        else
            surf_rotates.(task) = moran_randomization(surf.(task)(cortex_mask), ...
                MEM, num_rotates, 'procedure', 'singleton');
        end
    end
else
    rng(seed);
    if strcmp(method, 'spin')
        rot = spin_permutations(surf, sphere_lh, num_rotates);
        surf_rotates = rot{1, 1};
    else
        surf_rotates = moran_randomization(surf(cortex_mask), ...
            MEM, num_rotates, 'procedure', 'singleton');
    end
end
end
