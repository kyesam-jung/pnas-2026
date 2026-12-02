# PNAS 2026 Code Repository

MATLAB code for reproducing the analyses and figures of the PNAS 2026 paper:

> **Paper:** https://doi.org/10.1073/pnas.2609630123

---

## Repository Structure

- `figure/pnas_figures.m` — Loads `datapack/datapack.mat`, deploys figure-specific variables, and generates **Figures 1–4**.
- `datapack/prepare_datapack.m` — Builds `datapack/datapack.mat` (`DP` struct) from raw/intermediate data, calling helper scripts when precomputed files are absent:
  - `datapack/recon_accu.m` — Computes reconstruction accuracies across 50, 100, 180, and 200 modes.
  - `datapack/rotate_surf.m` — Generates `'spin'` and `'moran'` cortical surface rotations.
  - `datapack/recon_accu_rotate5000.m` — Computes 5,000-rotation reconstruction accuracies (`recon_acc_n200_rot5000`).
- `dependent/` — Helper functions (`calculate_leverage.m`, `convert_2dim_to_surface.m`, `fitlm_cortex.m`, `mean_parcel_cortex.m`, `plot_violin_scatter.m`) and external toolboxes (`BrainEigenmodes/`, `BrainSpace/`).
- `pictures/` — Input 2D images used in Figure 1 (cannot be provided here due to conditional copyright).

---

## Quick Start: Generate Figures (`pnas_figures.m`)

If `datapack/datapack.mat` is already present, you can generate all figures directly without any raw HCP data.

### Prerequisites
1. **MATLAB** (tested on R2024b).
2. **`BrainEigenmodes`** cloned into `dependent/BrainEigenmodes/`:
   ```bash
   git clone https://github.com/NSBLab/BrainEigenmodes.git dependent/BrainEigenmodes
   ```

### Steps
1. Open [figure/pnas_figures.m](figure/pnas_figures.m) in MATLAB (or run it directly from the repository root or `figure/`).
2. Run the setup cell **`%% Setup paths and load datapack (DP)`** — this adds `dependent/` and `dependent/BrainEigenmodes` to the MATLAB path, loads `datapack/datapack.mat`, and reads the template surfaces (`fsLR_32k_inflated-lh.vtk`, `fsLR_32k_midthickness-lh.vtk`).
3. Run each figure's **deploy** and **generate** sections in order:
   - **Figure 1**: `%% deploy variables in Figure 1` → `%% generate Figure 1a` → `%% generate Figure 1b`
   - **Figure 2**: `%% deploy variables in Figure 2` → `%% generate Figure 2`
   - **Figure 3**: `%% deploy variables in Figure 3` → `%% generate Figure 3`
   - **Figure 4**: `%% deploy variables in Figure 4` → `%% generate Figure 4`

*(If `datapack/datapack.mat` is missing, `pnas_figures.m` automatically invokes `datapack/prepare_datapack.m`.)*

---

## Advanced Run: Rebuild `datapack.mat` (`prepare_datapack.m`)

Use [datapack/prepare_datapack.m](datapack/prepare_datapack.m) if you want to recompute intermediate results and regenerate `datapack/datapack.mat` from raw inputs.

### Additional Prerequisites
1. **Clone `BrainSpace`** into `dependent/BrainSpace/`:
   ```bash
   git clone https://github.com/MICA-MNI/BrainSpace.git dependent/BrainSpace
   ```
2. **HCP Task fMRI & Connectome Data** (from [BrainEigenmodes](https://github.com/NSBLab/BrainEigenmodes)):
   - Place `S255_tfMRI_ALLTASKS_raw_lh.mat` in `dependent/BrainEigenmodes/data/empirical/`.
   - If recomputing `recon_accu.m` from scratch, also ensure `S255_high-resolution_group_average_connectome_cortex_nomedial-lh.mat` and `basis_connectome_*.mat` are available in `dependent/BrainEigenmodes/data/`.
3. **Connectome Eigenmodes**:
   - Download `data/eigenmodes/our_connectome_eigenmodes.npy` from https://github.com/sina-mansour/brain_eigenmodes.git, convert it to plain text, and place it at `dependent/our_connectome_eigenmodes.txt`.

### Pipeline Overview
Running `datapack/prepare_datapack.m` executes Sections 1–11:
1. **Sections 1–4**: Resolves paths, loads `fsLR_32k` template surfaces/masks, and computes group-average HCP task maps (`zstat_avg`).
2. **Section 5**: Loads precomputed `reconstruction_accuracy.mat`, 5,000 spin/Moran rotations, and `HCPtasks_reconstruction_200modes_5000rotates.mat` — or automatically runs `recon_accu`, `rotate_surf`, and `recon_accu_rotate5000` if those `.mat` files are absent.
3. **Section 6**: Computes or loads `datapack/spin_vs_beta.mat` (spin/Moran geometric beta correlations vs. parcel-level map correlations).
4. **Sections 7–8**: Projects 2D images from `pictures/` onto the cortical sphere (`convert_2dim_to_surface`) and precomputes Figure 1 reconstruction accuracies.
5. **Section 9**: Extracts min/max correlation rotated maps (`MM_MAP_SPIN`, `MM_MAP_MORAN`) for Figure 3.
6. **Section 10**: Computes mode leverage (`calculate_leverage`) and vertex/parcel reconstruction errors (`fitlm_cortex`, `mean_parcel_cortex`) for Figure 4.
7. **Section 11**: Packages `DP` (`DP.common`, `DP.fig1`–`DP.fig4`), saves `datapack/datapack.mat` (`-v7.3`), and clears temporary workspace variables.
