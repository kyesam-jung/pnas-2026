clc;
clear;
close all;
% Before running:
% Clone BrainEigenmodes (https://github.com/NSBLab/BrainEigenmodes.git) into `dependent/BrainEigenmodes` (or ensure it is present).

%% Setup paths and load datapack (DP)
repo_dir = fileparts(pwd);
datapack_dir = fullfile(repo_dir, 'datapack');
dependent_dir = fullfile(repo_dir, 'dependent');
pang_dir = fullfile(dependent_dir, 'BrainEigenmodes');

addpath(dependent_dir);
addpath(genpath(pang_dir));

datapack_file = fullfile(repo_dir, 'datapack', 'datapack.mat');
if ~isfile(datapack_file)
    run(fullfile(repo_dir, 'datapack', 'prepare_datapack.m'));
else
    load(datapack_file, 'DP');
end

% Template surface paths
path_sphere   = fullfile(pang_dir, 'data', 'template_surfaces_volumes', 'fsLR_32k_sphere-lh.vtk');
path_surface  = fullfile(pang_dir, 'data', 'template_surfaces_volumes', 'fsLR_32k_midthickness-lh.vtk');
path_inflated = fullfile(pang_dir, 'data', 'template_surfaces_volumes', 'fsLR_32k_inflated-lh.vtk');

% Deploy shared geometry and masks
surface_midthickness = DP.common.surface_midthickness;
cortex               = DP.common.cortex;
cortex_ind           = DP.common.cortex_ind;
parcellation         = DP.common.parcellation;
num_vertices         = length(cortex);

%% deploy variables in Figure 1
pic_name        = DP.fig1.pic_name;
pic_name_plot   = DP.fig1.pic_name_plot;
numPic          = DP.fig1.numPic;
pic_orig        = DP.fig1.pic_orig;
pic_data        = DP.fig1.pic_data;
temp_fitted     = DP.fig1.temp_fitted;
temp_acc        = DP.fig1.temp_acc;
recon_corr_parc = DP.fig1.recon_corr_parc;
all_pic_acc_vec = DP.fig1.all_pic_acc_vec;

[vertex, face] = read_vtk(path_inflated);
inflated_lh.vertices = vertex';
inflated_lh.faces = face';

[vertex, face] = read_vtk(path_surface);
surface_lh.vertices = vertex';
surface_lh.faces = face';
clear vertex face

%% generate Figure 1a
cmap2 = bone(480);cmap2 = [0.5,0.5,0.5;cmap2(41:440,:)];
cmap  = cmap2;

fig= figure(1);clf;set(gcf,'Color','w','Position',[1,1,1000,500],'Name','');
for nPic = 1:numel(pic_name)

    ax = axes(fig);
    ax.Units = 'normalized';
    ax.Position = [0.09+(nPic-1)*0.15,0.70,0.12,0.24];
    imagesc(pic_orig.(pic_name{nPic}));
    caxis(ax,[-21,21]);
    colormap(ax,cmap);
    axis(ax,'image');
    axis(ax,'off');

    ax = axes(fig);
    ax.Units = 'normalized';
    ax.Position = [0.11+(nPic-1)*0.15,0.51,0.08,0.16];
    patch(ax, 'Vertices', inflated_lh.vertices, 'Faces', inflated_lh.faces, 'FaceVertexCData', pic_data.(pic_name{nPic}), 'EdgeColor', 'none', 'FaceColor', 'interp');
    caxis(ax,[-21,21]);
    colormap(ax,cmap);
    material(ax,'dull');
    axis(ax,'vis3d');
    axis(ax,'off');
    axis(ax,'image');
    view(ax,270,0);
    camlight(ax,'headlight')

    ax = axes(fig);
    ax.Units = 'normalized';
    ax.Position = [0.11+(nPic-1)*0.15,0.33,0.08,0.16];
    patch(ax, 'Vertices', surface_lh.vertices, 'Faces', surface_lh.faces, 'FaceVertexCData', pic_data.(pic_name{nPic}), 'EdgeColor', 'none', 'FaceColor', 'interp');
    caxis(ax,[-21,21]);
    colormap(ax,cmap);
    material(ax,'dull');
    axis(ax,'vis3d');
    axis(ax,'off');
    axis(ax,'image');
    view(ax,270,0);
    camlight(ax,'headlight')

    ax = axes(fig);
    ax.Units = 'normalized';
    ax.Position = [0.11+(nPic-1)*0.15,0.15,0.08,0.16];
    patch(ax, 'Vertices', surface_lh.vertices, 'Faces', surface_lh.faces, 'FaceVertexCData', temp_fitted.(pic_name{nPic}), 'EdgeColor', 'none', 'FaceColor', 'interp');
    caxis(ax,[-21,21]);
    colormap(ax,cmap);
    material(ax,'dull');
    axis(ax,'vis3d');
    axis(ax,'off');
    axis(ax,'image');
    view(ax,270,0);
    camlight(ax,'headlight')

    ax = axes(fig);
    ax.Units = 'normalized';
    ax.Position =  [0.15+(nPic-1)*0.15,0.23-0.16,0.01,0.01];
    xlim(ax,[-1,1]);ylim(ax,[-1,1]);axis(ax,'off');
    text(ax,0,0,sprintf('%.4f',temp_acc.(pic_name{nPic})),'FontSize',20,'FontWeight','n','Rotation',00,'HorizontalAlignment','center','VerticalAlignment','middle');
end

ax = axes(fig);
ax.Units = 'normalized';
ax.Position =  [0.04,0.23,0.01,0.01];
xlim(ax,[-1,1]);ylim(ax,[-1,1]);axis(ax,'off');
text(ax,0,0,sprintf('Recon.'),'FontSize',20,'FontWeight','n','Rotation',00,'HorizontalAlignment','center','VerticalAlignment','middle');
ax = axes(fig);
ax.Units = 'normalized';
ax.Position =  [0.04,0.23+0.18,0.01,0.01];
xlim(ax,[-1,1]);ylim(ax,[-1,1]);axis(ax,'off');
text(ax,0,0,sprintf('Cortical'),'FontSize',20,'FontWeight','n','Rotation',00,'HorizontalAlignment','center','VerticalAlignment','middle');
ax = axes(fig);
ax.Units = 'normalized';
ax.Position =  [0.04,0.23+0.36,0.01,0.01];
xlim(ax,[-1,1]);ylim(ax,[-1,1]);axis(ax,'off');
text(ax,0,0,sprintf('Inflated'),'FontSize',20,'FontWeight','n','Rotation',00,'HorizontalAlignment','center','VerticalAlignment','middle');
ax = axes(fig);
ax.Units = 'normalized';
ax.Position =  [0.04,0.23+0.58,0.01,0.01];
xlim(ax,[-1,1]);ylim(ax,[-1,1]);axis(ax,'off');
text(ax,0,0,sprintf('Original'),'FontSize',20,'FontWeight','n','Rotation',00,'HorizontalAlignment','center','VerticalAlignment','middle');

ax = axes(fig);
ax.Units = 'normalized';
ax.Position =  [0.04,0.23-0.16,0.01,0.01];
xlim(ax,[-1,1]);ylim(ax,[-1,1]);axis(ax,'off');
text(ax,0,0,sprintf('Accuracy'),'FontSize',20,'FontWeight','n','Rotation',00,'HorizontalAlignment','center','VerticalAlignment','middle');

% Save
set(fig,'Resize','on','PaperPositionMode','auto','PaperUnits','points','PaperSize',fig.Position([3,4]) + 1);drawnow;
% exportgraphics(fig, './figure_1a.pdf', 'ContentType', 'image', 'Resolution', 600, 'BackgroundColor', 'white');

%% generate Figure 1b
cmap1 = lines(7);
cmap2 = cbrewer('qual', 'Set1', 8, 'pchip');
colors = [cmap1(4,:); cmap2(3,:); cmap1(6,:); cmap2(1,:); cmap1(3,:); cmap2(7,:); cmap2(8,:); 0 0 0];
cmap = lines(10);

fig= figure(2);clf;set(gcf,'Color','w','Position',[1,1,1000,500],'Name','');

ax = axes(fig);
ax.Units = 'normalized';
hold(ax,'on');
line(ax,[50,50],[0,1],'LineStyle',':','Color','k','LineWidth',1.5);
line(ax,[100,100],[0,1],'LineStyle',':','Color','k','LineWidth',1.5);
line(ax,[200,200],[0,1],'LineStyle',':','Color','k','LineWidth',1.5);

hp = nan(numPic,1);
for n = 1:numel(pic_name)
    hp(n) = plot(ax,1:200,recon_corr_parc.(pic_name{n}),'Color',cmap(n,:),'LineWidth',2,'LineStyle','-');
end
hl = legend(ax,hp,pic_name_plot,'Interpreter','none','Location','southeast','box','off');
xlim(ax,[0,201]);
ylim(ax,[0,1.0]);
ax.Position = [0.07,0.14,0.35,0.72];
set(ax,'FontSize',20,'FontWeight','normal');
xlabel(ax,'Number of modes','FontSize',20,'FontWeight','normal');
ylabel(ax,'Reconstruction accuracy (parcel)','FontSize',20,'FontWeight','normal');
title(ax,'Non-biological patterns','FontSize',20,'FontWeight','normal');

ax = axes(fig);
ax.Units = 'normalized';
hold(ax,'on');
hb1 = bar(ax,[1:numel(pic_name)]-0.2,squeeze(all_pic_acc_vec(:,1,1)),'BarWidth',0.2,'FaceColor',[1,1,1]*0.8);
hb2 = bar(ax,[1:numel(pic_name)]-0.0,squeeze(all_pic_acc_vec(:,2,1)),'BarWidth',0.2,'FaceColor',[1,1,1]*0.5);
hb3 = bar(ax,[1:numel(pic_name)]+0.2,squeeze(all_pic_acc_vec(:,3,1)),'BarWidth',0.2,'FaceColor',[1,1,1]*0.2);
xlim(ax,[0.3,numel(pic_name)+0.7]);
ylim(ax,[0.7,1.0]);
set(ax,'FontSize',16,'FontWeight','normal','YTick',0:0.1:1,'XTickLabel','');
grid(ax,'on');
ax.Position = [0.48,0.66,0.50,0.20];
title(ax,'Reconstruction accuracy (50 modes)','FontSize',20,'FontWeight','normal');

ax = axes(fig);
ax.Units = 'normalized';
hold(ax,'on');
hb1 = bar(ax,[1:numel(pic_name)]-0.2,squeeze(all_pic_acc_vec(:,1,2)),'BarWidth',0.2,'FaceColor',[1,1,1]*0.8);
hb2 = bar(ax,[1:numel(pic_name)]-0.0,squeeze(all_pic_acc_vec(:,2,2)),'BarWidth',0.2,'FaceColor',[1,1,1]*0.5);
hb3 = bar(ax,[1:numel(pic_name)]+0.2,squeeze(all_pic_acc_vec(:,3,2)),'BarWidth',0.2,'FaceColor',[1,1,1]*0.2);
xlim(ax,[0.3,numel(pic_name)+0.7]);
ylim(ax,[0.7,1.0]);
set(ax,'FontSize',16,'FontWeight','normal','YTick',0:0.1:1,'XTickLabel','');
grid(ax,'on');
ax.Position = [0.48,0.35+0.04,0.50,0.20];
title(ax,'Reconstruction accuracy (100 modes)','FontSize',20,'FontWeight','normal');

ax = axes(fig);
ax.Units = 'normalized';
hold(ax,'on');
hb1 = bar(ax,[1:numel(pic_name)]-0.2,squeeze(all_pic_acc_vec(:,1,3)),'BarWidth',0.2,'FaceColor',[1,1,1]*0.8);
hb2 = bar(ax,[1:numel(pic_name)]-0.0,squeeze(all_pic_acc_vec(:,2,3)),'BarWidth',0.2,'FaceColor',[1,1,1]*0.5);
hb3 = bar(ax,[1:numel(pic_name)]+0.2,squeeze(all_pic_acc_vec(:,3,3)),'BarWidth',0.2,'FaceColor',[1,1,1]*0.2);
xlim(ax,[0.3,numel(pic_name)+0.7]);
ylim(ax,[0.7,1.0]);
set(ax,'FontSize',16,'FontWeight','normal','YTick',0:0.1:1,'XTick',1:numel(pic_name),'XTickLabel',pic_name_plot,'TickLabelInterpreter','none','XTickLabelRotation',0);
grid(ax,'on');
hl = legend([hb1,hb2,hb3],{'Geometric','Parcel','Parcel+Connectome'},'FontSize',16,'FontWeight','normal','Orientation','horizontal','Location','north','Box','on');
hl.Position = [0.53,0.02,hl.Position(3:4)];
ax.Position = [0.48,0.08+0.04,0.50,0.20];
title(ax,'Reconstruction accuracy (200 modes)','FontSize',20,'FontWeight','normal');

% Save
set(fig,'Resize','on','PaperPositionMode','auto','PaperUnits','points','PaperSize',fig.Position([3,4]) + 1);drawnow;
% exportgraphics(fig, './figure_1b.pdf', 'ContentType', 'image', 'Resolution', 600, 'BackgroundColor', 'white');

%% deploy variables in Figure 2
recon_acc_n200                = DP.fig2.recon_acc_n200;
recon_acc_n100                = DP.fig2.recon_acc_n100;
recon_acc_n50                 = DP.fig2.recon_acc_n50;
recon_acc_without_rotate_n200 = DP.fig2.recon_acc_without_rotate_n200;
recon_acc_n200_rot5000        = DP.fig2.recon_acc_n200_rot5000;
zstat_avg_spin                = DP.fig2.zstat_avg_spin;

%% generate Figure 2
% Mode labels
% -----------
str_modes = {'Geometric','Connectome',sprintf('Connectome (density matched)'),'EDR','Parcel','Parcel + Connectome'};

% Colormap
% --------
cmap1 = lines(7);
cmap2 = cbrewer('qual', 'Set1', 8, 'pchip');
colors = [cmap1(4,:); cmap2(3,:); cmap1(6,:); cmap2(1,:); cmap1(3,:); cmap2(7,:); cmap2(8,:); 0 0 0];
colors2 = [0.5,0.5,0.5; cmap1([4,5,1:3,6:7],:)];

% Blank figure
% ------------
sfig = figure(3);clf;set(gcf,'Color','w','Position',[1,1,1000,500],'Name','');

% --------------------------
% a: Reconstruction accuracy
% --------------------------
annotation(sfig, 'textbox', [0.01, 0.99, 0.01, 0.01], 'string', 'a', 'edgecolor', 'none','fontsize', 20, 'fontweight', 'b', 'horizontalalignment', 'center')
ax1 = axes(sfig);
ax1.Units = 'normalized';
hold on
for nEig = 1:size(recon_acc_n200,2)
    Y = recon_acc_n200(:,nEig);
    [X] = plot_violin_scatter(Y,nEig,17,0.5,0);
    scatter(ax1,X,Y,10,'Marker','o','MarkerFaceColor',colors2(nEig,:),'MarkerEdgeColor','none','MarkerFaceAlpha',0.6);
    hbp = boxplot(ax1,Y,'Positions',nEig,'Orientation','vertical','Width',0.3,'Colors',colors2(nEig,:)*0.5,'outliersize',1.0,'symbol','');
    set(hbp,{'linew'},{2});set(hbp(6),'Color',colors2(nEig,:)*0.5);

    % Label
    text(nEig,0.68,str_modes{nEig},'FontSize',12,'FontWeight','n','HorizontalAlignment','right','Rotation',90);
end
X0 = nEig;
for nEig = [1,5,6]
    X0 = X0 + 1;
    Y = recon_acc_n100(:,nEig);
    [X] = plot_violin_scatter(Y,X0,17,0.5,0);
    scatter(ax1,X,Y,10,'Marker','o','MarkerFaceColor',colors2(nEig,:),'MarkerEdgeColor','none','MarkerFaceAlpha',0.6);
    hbp = boxplot(ax1,Y,'Positions',X0,'Orientation','vertical','Width',0.3,'Colors',colors2(nEig,:)*0.5,'outliersize',1.0,'symbol','');
    set(hbp,{'linew'},{2});set(hbp(6),'Color',colors2(nEig,:)*0.5);

    % Label
    text(ax1,X0,0.68,str_modes{nEig},'FontSize',12,'FontWeight','n','HorizontalAlignment','right','Rotation',90);
end
for nEig = [1,5,6]
    X0 = X0 + 1;
    Y = recon_acc_n50(:,nEig);
    [X] = plot_violin_scatter(Y,X0,17,0.5,0);
    scatter(ax1,X,Y,10,'Marker','o','MarkerFaceColor',colors2(nEig,:),'MarkerEdgeColor','none','MarkerFaceAlpha',0.6);
    hbp = boxplot(ax1,Y,'Positions',X0,'Orientation','vertical','Width',0.3,'Colors',colors2(nEig,:)*0.5,'outliersize',1.0,'symbol','');
    set(hbp,{'linew'},{2});set(hbp(6),'Color',colors2(nEig,:)*0.5);

    % Label
    text(ax1,X0,0.68,str_modes{nEig},'FontSize',12,'FontWeight','n','HorizontalAlignment','right','Rotation',90);
end
xlim([0.5,X0+0.5]);
ylim([0.68,1]);
set(ax1,'FontSize',12,'FontWeight','n','XColor','w','box','off');
ax1.Box = 'off';
ylabel('Reconstruction accuracy')
line(ax1,[6.5,6.5],[0.72,0.98],'Color','k','LineStyle',':')
line(ax1,[9.5,9.5],[0.72,0.98],'Color','k','LineStyle',':')
text(ax1,3.5,0.71,'200 modes','HorizontalAlignment','center','FontSize',12,'FontWeight','n');
text(ax1,8,0.71,'100 modes','HorizontalAlignment','center','FontSize',12,'FontWeight','n');
text(ax1,11,0.71,'50 modes','HorizontalAlignment','center','FontSize',12,'FontWeight','n');
ax1.Position = [0.06,0.38,0.28,0.34];

% effect sizes
clc
n_cmp = 5;
n_mul_cmp = n_cmp * 3;
fprintf('%s\n','n200');
ES_COHEN_200 = nan(n_cmp,1);
SIDAK_P_200  = nan(n_cmp,1);
BONF_P_200  = nan(n_cmp,1);
TSTAT_T_200  = nan(n_cmp,1);
Y0 = recon_acc_n200(:,1);
for nMode = 1:n_cmp
    YX = recon_acc_n200(:,nMode+1);
    diff_Y = Y0 - YX;
    [h, p_val, ci, stats] = ttest(Y0,YX,'Tail','both');
    p_sidak = 1 - (1 - p_val)^n_mul_cmp;
    p_bonf  = min(p_val*n_mul_cmp,1);
    mean_diff = mean(Y0) - mean(YX);

    % Pooled standard deviation
    n0 = length(Y0);
    nx = length(YX);
    std_pooled = sqrt(((n0-1)*std(Y0)^2 + (nx-1)*std(YX)^2) / (n0+nx-2));
    std_diff  = std(diff_Y);
    cohen_d = mean_diff / std_pooled;

    ES_COHEN_200(nMode,1) = cohen_d;
    SIDAK_P_200(nMode,1)  = p_sidak;
    BONF_P_200(nMode,1)  = p_bonf;
    TSTAT_T_200(nMode,1)  = stats.tstat;
    fprintf('%0.2f   (%s)\n',ES_COHEN_200(nMode,1),str_modes{nMode+1});
end
fprintf('%s\n','n100');
ES_COHEN_100 = nan(n_cmp,1);
SIDAK_P_100  = nan(n_cmp,1);
BONF_P_100  = nan(n_cmp,1);
TSTAT_T_100  = nan(n_cmp,1);
Y0 = recon_acc_n100(:,1);
for nMode = 1:n_cmp
    YX = recon_acc_n100(:,nMode+1);
    diff_Y = Y0 - YX;
    [h, p_val, ci, stats] = ttest(Y0,YX,'Tail','both');
    p_sidak = 1 - (1 - p_val)^n_mul_cmp;
    p_bonf  = min(p_val*n_mul_cmp,1);
    mean_diff = mean(Y0) - mean(YX);

    % Pooled standard deviation
    n0 = length(Y0);
    nx = length(YX);
    std_pooled = sqrt(((n0-1)*std(Y0)^2 + (nx-1)*std(YX)^2) / (n0+nx-2));
    std_diff  = std(diff_Y);
    cohen_d = mean_diff / std_pooled;

    ES_COHEN_100(nMode,1) = cohen_d;
    SIDAK_P_100(nMode,1)  = p_sidak;
    BONF_P_100(nMode,1)  = p_bonf;
    TSTAT_T_100(nMode,1)  = stats.tstat;
    fprintf('%0.2f   (%s)\n',ES_COHEN_100(nMode,1),str_modes{nMode+1});
end
fprintf('%s\n','n50');
ES_COHEN_50 = nan(n_cmp,1);
SIDAK_P_50  = nan(n_cmp,1);
BONF_P_50  = nan(n_cmp,1);
TSTAT_T_50  = nan(n_cmp,1);
Y0 = recon_acc_n50(:,1);
for nMode = 1:n_cmp
    YX = recon_acc_n50(:,nMode+1);
    diff_Y = Y0 - YX;
    [h, p_val, ci, stats] = ttest(Y0,YX,'Tail','both');
    p_sidak = 1 - (1 - p_val)^n_mul_cmp;
    p_bonf  = min(p_val*n_mul_cmp,1);
    mean_diff = mean(Y0) - mean(YX);

    % Pooled standard deviation
    n0 = length(Y0);
    nx = length(YX);
    std_pooled = sqrt(((n0-1)*std(Y0)^2 + (nx-1)*std(YX)^2) / (n0+nx-2));
    std_diff  = std(diff_Y);
    cohen_d = mean_diff / std_pooled;

    ES_COHEN_50(nMode,1) = cohen_d;
    SIDAK_P_50(nMode,1)  = p_sidak;
    BONF_P_50(nMode,1)  = p_bonf;
    TSTAT_T_50(nMode,1)  = stats.tstat;
    fprintf('%0.2f   (%s)\n',ES_COHEN_50(nMode,1),str_modes{nMode+1});
end

ax_es_b = axes(sfig);
ax_es_b.Units = 'normalized';
hold(ax_es_b,'on');
grid(ax_es_b,'on');
set(ax_es_b,'FontSize',12,'FontWeight','n','XColor','w','box','off','YTick',-4:1:4);
ylabel(ax_es_b,sprintf('Effect size\n(vs. Geometric)'),'Position',[-0.4,0.0,0]);
X0 = 1;
% n200
for nMode = 2:n_cmp+1
    X0 = X0 + 1;
    hb = bar(ax_es_b,X0,ES_COHEN_200(nMode-1,1),'EdgeColor','k');
    hb.FaceColor = colors2(nMode,:);
    hb.BarWidth = 0.5;
    if BONF_P_200(nMode-1) < 0.05
        scatter(ax_es_b,X0,ES_COHEN_200(nMode-1,1)+0.2,30,'Marker','hexagram','MarkerEdgeColor','k','MarkerFaceColor','k');
    end
end
% n100
X0 = X0 + 1;
for nMode = [5,6]
    X0 = X0 + 1;
    hb = bar(ax_es_b,X0,ES_COHEN_100(nMode-1,1),'EdgeColor','k');
    hb.FaceColor = colors2(nMode,:);
    hb.BarWidth = 0.5;
    if BONF_P_100(nMode-1) < 0.05
        if ES_COHEN_100(nMode-1,1) > 0
            scatter(ax_es_b,X0,ES_COHEN_100(nMode-1,1)+0.3,30,'Marker','hexagram','MarkerEdgeColor','k','MarkerFaceColor','k');
        else
            scatter(ax_es_b,X0,ES_COHEN_100(nMode-1,1)-0.3,30,'Marker','hexagram','MarkerEdgeColor','k','MarkerFaceColor','k');
        end
    end
end
% n50
X0 = X0 + 1;
for nMode = [5,6]
    X0 = X0 + 1;
    hb = bar(ax_es_b,X0,ES_COHEN_50(nMode-1,1),'EdgeColor','k');
    hb.FaceColor = colors2(nMode,:);
    hb.BarWidth = 0.5;
    if BONF_P_50(nMode-1) < 0.05
        if ES_COHEN_50(nMode-1,1) > 0
            scatter(ax_es_b,X0,ES_COHEN_50(nMode-1,1)+0.3,30,'Marker','hexagram','MarkerEdgeColor','k','MarkerFaceColor','k');
        else
            scatter(ax_es_b,X0,ES_COHEN_50(nMode-1,1)-0.3,30,'Marker','hexagram','MarkerEdgeColor','k','MarkerFaceColor','k');
        end
    end
end
ax_es_b.Position = [0.06,0.76,0.28,0.18];
xlim(ax_es_b,[0.5,12.5]);
ylim(ax_es_b,[-2.01,2.01]);
line(ax_es_b,[6.5,6.5],[-2,2],'Color','k','LineStyle',':')
line(ax_es_b,[9.5,9.5],[-2,2],'Color','k','LineStyle',':')
text(ax_es_b,1.1,-0.6,'Corrected \itp\rm < 0.05 (Bonferroni)');
scatter(ax_es_b,0.9,-0.63,30,'Marker','hexagram','MarkerEdgeColor','k','MarkerFaceColor','k');
line(ax_es_b,[1,1]*9.75,[0.2,1.2],'Color',[1,1,1]*0.5,'LineWidth',1);
line(ax_es_b,[9.60,9.75,9.90],[1.0,1.2,1.0],'Color',[1,1,1]*0.5,'LineWidth',1);
text(ax_es_b,8.5,1.6,'Geometric > Other','Color',[1,1,1]*0.5);
line(ax_es_b,[1,1]*9.75,[-0.2,-1.2],'Color',[1,1,1]*0.5,'LineWidth',1);
line(ax_es_b,[9.60,9.75,9.90],[-1.0,-1.2,-1.0],'Color',[1,1,1]*0.5,'LineWidth',1);
text(ax_es_b,8.5,-1.6,'Geometric < Other','Color',[1,1,1]*0.5);

% ---------------------------------------------------------------------------
% b: Reconstruction accuracy with rotated task activity maps (5000 rotations)
% ---------------------------------------------------------------------------
annotation(sfig, 'textbox', [0.37, 0.99, 0.01, 0.01], 'string', 'b', 'edgecolor', 'none','fontsize', 20, 'fontweight', 'b', 'horizontalalignment', 'center')
ES = nan(7,4);
BONF_P = nan(7,4);

% Task labels
% -----------
str_tasks = {'emotion_faces_shapes','gambling_punish_reward','language_math_story','motor_cue_avg','relational_match_rel','social_tom_random','wm_2bk_0bk'};
str_tasks_fig = {'Emotion','Gambling','Language','Motor','Relational','Social',sprintf('Working\nmemory')};
ax4 = axes(sfig);
ax4.Units = 'normalized';
hold on
for nTask = 1:7
    X0 = 0;
    for nMode = [1,2,5,6]
        X0 = X0 + 1;
        X1 = nTask-0.24+(X0-1)*0.16;
        val_no_rot = recon_acc_without_rotate_n200(nTask,nMode);
        eval(sprintf('val_rot    = recon_acc_n200_rot5000.%s(:,nMode);',str_tasks{nTask}));
        [X] = plot_violin_scatter(val_rot,X1,40,0.1,0);
        scatter(ax4,X,val_rot,5,'Marker','o','MarkerFaceColor',colors2(nMode,:),'MarkerEdgeColor','none','MarkerFaceAlpha',0.1);
        hbp1 = boxplot(ax4,val_rot,'Positions',X1,'Orientation','vertical','Width',0.07,'Colors',colors2(nMode,:)*0.0,'outliersize',1.5,'symbol','');
        set(hbp1,{'linew'},{1.5});set(hbp1(6),'Color',colors2(nMode,:)*0.0);
        line([X1-0.1,X1+0.1],[1,1]*val_no_rot,'Color',colors2(3,:)*0.8,'LineWidth',2,'LineStyle','-');
        [h,p,s] = ttest(val_rot,val_no_rot,'Tail','both');
        p = min(p * 7 * 4, 1); % Bonferroni
        m_diff = mean(val_rot - val_no_rot);
        s_diff = std(val_rot - val_no_rot);
        e = m_diff / s_diff;
        ES(nTask,X0) = e;
        BONF_P(nTask,X0) = p;
        m = max(val_rot);
    end

    % Task name
    text(nTask,0.79,str_tasks_fig{nTask},'FontSize',12,'FontWeight','n','HorizontalAlignment','center');
end
xlim([0.5,7.5]);
ylim([0.80,1]);
set(ax4,'FontSize',12,'FontWeight','n','XColor','w','box','off','YTick',0.8:0.05:1);
ax4.Box = 'off';
ylabel(ax4,'Reconstruction accuracy');
dy = 0.01;
scatter(ax4,3.10,0.815+dy*5,20,'Marker','o','MarkerFaceColor',colors2(1,:),'MarkerEdgeColor','none','MarkerFaceAlpha',1.0);
scatter(ax4,3.10,0.815+dy*4,20,'Marker','o','MarkerFaceColor',colors2(2,:),'MarkerEdgeColor','none','MarkerFaceAlpha',1.0);
scatter(ax4,3.10,0.815+dy*3,20,'Marker','o','MarkerFaceColor',colors2(5,:),'MarkerEdgeColor','none','MarkerFaceAlpha',1.0);
scatter(ax4,3.10,0.815+dy*2,20,'Marker','o','MarkerFaceColor',colors2(6,:),'MarkerEdgeColor','none','MarkerFaceAlpha',1.0);
line(ax4,[3.12,3.18]-0.05,[1,1]*0.815+dy*1,'Color',colors2(3,:)*0.8,'LineWidth',2,'LineStyle','-');
text(ax4,3.15,0.815+dy*5,'Geometric','FontSize',10,'FontWeight','n','HorizontalAlignment','left');
text(ax4,3.15,0.815+dy*4,'Connectome','FontSize',10,'FontWeight','n','HorizontalAlignment','left');
text(ax4,3.15,0.815+dy*3,'Parcel','FontSize',10,'FontWeight','n','HorizontalAlignment','left');
text(ax4,3.15,0.815+dy*2,'Parcel + Connectome','FontSize',10,'FontWeight','n','HorizontalAlignment','left');
text(ax4,3.15,0.815+dy*1,'Original','HorizontalAlignment','left','FontSize',10,'FontWeight','n')
text(ax4,2.00,0.815+dy*-0.2,'All: significant difference from original (Bonferroni corrected \itp\rm < 0.05)','HorizontalAlignment','left','FontSize',10,'FontWeight','n','Color',[1,1,1]*0.5);
ax4.Position = [0.42,0.14,0.56,0.56];

% Effect size (between geometric eigenmodes vs. other modes) - paired t-test
clc
n_mul_cmp = 21;
ES_COHEN = nan(7,3);
SIDAK_P  = nan(7,3);
BONF_Pc  = nan(7,3);
TSTAT_T  = nan(7,3);
fprintf('%s, %s, %s (key tasks)\n',str_modes{2},str_modes{5},str_modes{6})
for nTask = 1:7
    Y0 = recon_acc_n200_rot5000.(str_tasks{nTask})(:,1);
    Y1 = recon_acc_n200_rot5000.(str_tasks{nTask})(:,2);
    Y2 = recon_acc_n200_rot5000.(str_tasks{nTask})(:,5);
    Y3 = recon_acc_n200_rot5000.(str_tasks{nTask})(:,6);
    for nTest = 1:3
        eval(sprintf('YX = Y%i;',nTest));
        diff_Y = Y0 - YX;
        [h, p_val, ci, stats] = ttest(Y0,YX,'Tail','both');
        p_sidak = 1 - (1 - p_val)^n_mul_cmp;
        p_bonf  = min(p_val*n_mul_cmp,1);
        mean_diff = mean(Y0) - mean(YX);

        % Pooled standard deviation
        n0 = length(Y0);
        nx = length(YX);
        std_pooled = sqrt(((n0-1)*std(Y0)^2 + (nx-1)*std(YX)^2) / (n0+nx-2));
        std_diff  = std(diff_Y);
        cohen_d = mean_diff / std_pooled;

        ES_COHEN(nTask,nTest) = cohen_d;
        SIDAK_P(nTask,nTest)  = p_sidak;
        BONF_Pc(nTask,nTest)  = p_bonf;
        TSTAT_T(nTask,nTest)  = stats.tstat;
    end
    fprintf('%0.2f, %0.2f, %0.2f                        (%s)\n',ES_COHEN(nTask,1),ES_COHEN(nTask,2),ES_COHEN(nTask,3),str_tasks{nTask});
end
temp_cmap = colors2([1,2,5,6],:);

% effect sizes
ax_es = axes(sfig);
ax_es.Units = 'normalized';
hold(ax_es,'on');
grid(ax_es,'on');
set(ax_es,'FontSize',12,'FontWeight','n','XColor','w','box','off','YTick',0:2:6);
ylabel(ax_es,sprintf('Effect size\n(vs. Geometric)'),'Position',[0.25,3.0,0]);
for nMode = 2:4
    hb = bar(ax_es,(1:7)-0.24+(nMode-1)*0.16,ES_COHEN(:,nMode-1));
    hb.FaceColor = temp_cmap(nMode,:);
    hb.BarWidth = 0.1;
    for nTask = 1:7
        if BONF_Pc(nTask,nMode-1) < 0.05
            scatter(ax_es,nTask-0.24+(nMode-1)*0.16,ES_COHEN(nTask,nMode-1)+0.3,40,'Marker','hexagram','MarkerEdgeColor','k','MarkerFaceColor','k');
        end
    end
end
xlim(ax_es,[0.5,7.5]);
ylim(ax_es,[0,6.01]);
text(ax_es,3.6,5.5,'Corrected \itp\rm < 0.05 (Bonferroni)');
scatter(ax_es,3.55,5.50,30,'Marker','hexagram','MarkerEdgeColor','k','MarkerFaceColor','k');
ax_es.Position = [0.42,0.76,0.56,0.18];

% Plot brains
% -----------
ax4_brain1 = axes(sfig);
ax4_brain1.Units = 'normalized';
ax4_brain1.Position = [0.085+0.36,0.02,0.03,0.06];
cdata = zstat_avg_spin.emotion_faces_shapes;
patch(ax4_brain1, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata, 'EdgeColor', 'none', 'FaceColor', 'interp');
colormap(ax4_brain1,bluewhitered);
material(ax4_brain1,'dull');
axis(ax4_brain1,'vis3d');
axis(ax4_brain1,'off');
axis(ax4_brain1,'image');
view(ax4_brain1,270,0);
camlight(ax4_brain1,'headlight')

ax4_brain2 = axes(sfig);
ax4_brain2.Units = 'normalized';
ax4_brain2.Position = [0.085+0.08*1+0.36,0.02,0.03,0.06];
cdata = zstat_avg_spin.gambling_punish_reward;
patch(ax4_brain2, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata, 'EdgeColor', 'none', 'FaceColor', 'interp');
colormap(ax4_brain2,bluewhitered);
material(ax4_brain2,'dull');
axis(ax4_brain2,'vis3d');
axis(ax4_brain2,'off');
axis(ax4_brain2,'image');
view(ax4_brain2,270,0);
camlight(ax4_brain2,'headlight')

ax4_brain3 = axes(sfig);
ax4_brain3.Units = 'normalized';
ax4_brain3.Position = [0.085+0.08*2+0.36,0.02,0.03,0.06];
cdata = zstat_avg_spin.language_math_story;
patch(ax4_brain3, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata, 'EdgeColor', 'none', 'FaceColor', 'interp');
colormap(ax4_brain3,bluewhitered);
material(ax4_brain3,'dull');
axis(ax4_brain3,'vis3d');
axis(ax4_brain3,'off');
axis(ax4_brain3,'image');
view(ax4_brain3,270,0);
camlight(ax4_brain3,'headlight')

ax4_brain4 = axes(sfig);
ax4_brain4.Units = 'normalized';
ax4_brain4.Position = [0.085+0.08*3+0.36,0.02,0.03,0.06];
cdata = zstat_avg_spin.motor_cue_avg;
patch(ax4_brain4, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata, 'EdgeColor', 'none', 'FaceColor', 'interp');
colormap(ax4_brain4,bluewhitered);
material(ax4_brain4,'dull');
axis(ax4_brain4,'vis3d');
axis(ax4_brain4,'off');
axis(ax4_brain4,'image');
view(ax4_brain4,270,0);
camlight(ax4_brain4,'headlight')

ax4_brain5 = axes(sfig);
ax4_brain5.Units = 'normalized';
ax4_brain5.Position = [0.085+0.08*4+0.36,0.02,0.03,0.06];
cdata = zstat_avg_spin.relational_match_rel;
patch(ax4_brain5, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata, 'EdgeColor', 'none', 'FaceColor', 'interp');
colormap(ax4_brain5,bluewhitered);
material(ax4_brain5,'dull');
axis(ax4_brain5,'vis3d');
axis(ax4_brain5,'off');
axis(ax4_brain5,'image');
view(ax4_brain5,270,0);
camlight(ax4_brain5,'headlight')

ax4_brain6 = axes(sfig);
ax4_brain6.Units = 'normalized';
ax4_brain6.Position = [0.085+0.08*5+0.36,0.02,0.03,0.06];
cdata = zstat_avg_spin.social_tom_random;
patch(ax4_brain6, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata, 'EdgeColor', 'none', 'FaceColor', 'interp');
colormap(ax4_brain6,bluewhitered);
material(ax4_brain6,'dull');
axis(ax4_brain6,'vis3d');
axis(ax4_brain6,'off');
axis(ax4_brain6,'image');
view(ax4_brain6,270,0);
camlight(ax4_brain6,'headlight')

ax4_brain7 = axes(sfig);
ax4_brain7.Units = 'normalized';
ax4_brain7.Position = [0.085+0.08*6+0.36,0.02,0.03,0.06];
cdata = zstat_avg_spin.wm_2bk_0bk;
patch(ax4_brain7, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata, 'EdgeColor', 'none', 'FaceColor', 'interp');
colormap(ax4_brain7,bluewhitered);
material(ax4_brain7,'dull');
axis(ax4_brain7,'vis3d');
axis(ax4_brain7,'off');
axis(ax4_brain7,'image');
view(ax4_brain7,270,0);
camlight(ax4_brain7,'headlight')

% Save
set(sfig,'Resize','on','PaperPositionMode','auto','PaperUnits','points','PaperSize',sfig.Position([3,4]) + 1);drawnow;
% exportgraphics(sfig, 'figure2.pdf', 'ContentType', 'image', 'Resolution', 900, 'BackgroundColor', 'white');

%% deploy variables in Figure 3
key_tasks                           = DP.fig3.key_tasks;
corr_geom_beta_spin                 = DP.fig3.corr_geom_beta_spin;
corr_orig_rotate_spin_parcel_level  = DP.fig3.corr_orig_rotate_spin_parcel_level;
corr_geom_beta_moran                = DP.fig3.corr_geom_beta_moran;
corr_orig_rotate_moran_parcel_level = DP.fig3.corr_orig_rotate_moran_parcel_level;
zstat_avg                           = DP.fig3.zstat_avg;
MM_MAP_SPIN                         = DP.fig3.MM_MAP_SPIN;
MM_MAP_MORAN                        = DP.fig3.MM_MAP_MORAN;

%% generate Figure 3
str_tasks_fig = {'Emotion','Gambling','Language','Motor','Relational','Social','Working memory'};

% Colormap
% --------
cmap1 = lines(7);
cmap2 = cbrewer('qual', 'Set1', 8, 'pchip');
colors = [cmap2(7,:); cmap1(6,:); cmap1(3,:); cmap2(3,:); cmap2(8,:); cmap1(4,:); cmap2(1,:); 0 0 0];

% Blank figure
% ------------
fig = figure(4);clf;set(gcf,'Color','w','Position',[1,1,1000,500],'Name','');

% Panel a -----------------------------------------------------------------
ax = axes(fig);
ax.Units = 'normalized';
ax.Position = [0.07,0.1,0.3,0.5];
hold(ax,'on');
movY = 0.0;
for nTask = [2,5]
    x = corr_geom_beta_spin.(key_tasks{nTask})';
    y = corr_orig_rotate_spin_parcel_level.(key_tasks{nTask})';
    line(ax,[-1,1],[0,0],'Color','k','LineStyle',':','LineWidth',1);
    line(ax,[0,0],[-1,1],'Color','k','LineStyle',':','LineWidth',1);
    scatter(ax,x,y,10,'Marker','o','MarkerEdgeColor','none','MarkerFaceColor',colors(nTask,:),'MarkerFaceAlpha',0.2)

    lm = fitlm(x, y);
    B = lm.Coefficients.Estimate;
    line(ax,[-1,1],B(1)+B(2)*([-1,1]),'Color',colors(nTask,:)*0.8,'LineWidth',1);
    r = corr(x',y','type','Pearson');
    text(ax,-0.95,0.96-movY,sprintf('Pearson r = %.03f',r),'Color',colors(nTask,:),'HorizontalAlignment','left','FontSize',16,'FontWeight','normal');
    r = corr(x',y','type','Spearman');
    text(ax,-0.95,0.82-movY,sprintf('Spearman r = %.03f',r),'Color',colors(nTask,:),'HorizontalAlignment','left','FontSize',16,'FontWeight','normal');
    movY = movY + 0.34;

    idx_max = find(max(y)==y);
    idx_min = find(min(y)==y);
    idx = [idx_min,idx_max];
    scatter(ax,x(idx),y(idx),150,'Marker','o','MarkerEdgeColor',colors(nTask,:)*0.7,'MarkerFaceColor','none','LineWidth',2)
    text(ax,x(idx_min)+0.001,y(idx_min)+0.013,'-','Color',colors(nTask,:)*0.7,'FontSize',20,'HorizontalAlignment','center','VerticalAlignment','middle');
    text(ax,x(idx_max)+0.001,y(idx_max)+0.013,'+','Color',colors(nTask,:)*0.7,'FontSize',16,'HorizontalAlignment','center','VerticalAlignment','middle');
    MM_IDX.(key_tasks{nTask}) = idx;
end
xlim(ax,[-1,1]);
ylim(ax,[-1.0,1.0]);
xlabel(ax,'Correlation between \beta values','FontSize',16,'FontWeight','normal');
ylabel(ax,'Correlation with rotated maps','FontSize',16,'FontWeight','normal');
set(ax,'FontSize',16,'FontWeight','normal','YTick',-1.0:0.2:1);

% Histograms
ax = axes(fig); % <------------------ Right panel
ax.Units = 'normalized';
ax.Position = [0.38,0.1,0.07,0.5];
hold(ax,'on');
for nTask = [2,5]
    y = corr_orig_rotate_spin_parcel_level.(key_tasks{nTask})';
    [N,EDGES] = histcounts(y,-1:0.1/4:1);
    BINS = EDGES(2:end)-(EDGES(2) - EDGES(1))/2;
    barh(ax,BINS,N,'FaceColor',colors(nTask,:)*0.5,'EdgeColor','none','FaceAlpha',0.4);
    Xq = BINS;
    Vq = movmean(N,5);
    plot(ax,Vq,Xq,'-r','Color',colors(nTask,:));
end
axis(ax,'off');
ylim(ax,[-1,1]);
ax = axes(fig); % <------------------ Upper panel
ax.Units = 'normalized';
ax.Position = [0.07,0.62,0.3,0.1];
hold(ax,'on');
for nTask = [2,5]
    x = corr_geom_beta_spin.(key_tasks{nTask})';
    [N,EDGES] = histcounts(x,-1:0.1/4:1);
    BINS = EDGES(2:end)-(EDGES(2) - EDGES(1))/2;
    bar(ax,BINS,N,'FaceColor',colors(nTask,:)*0.5,'EdgeColor','none','FaceAlpha',0.4);
    Xq = BINS;
    Vq = movmean(N,5);
    plot(ax,Xq,Vq,'-r','Color',colors(nTask,:));
end
axis(ax,'off');
xlim(ax,[-1,1]);

% Brain patterns
movX = 0.0;
for nTask = [2,5]
    % Brain patterns (original)
    ax1 = axes(fig);
    ax1.Units = 'normalized';
    ax1.Position = [0.03 + movX,0.77-0.04,0.08,0.16];
    hold(ax1,'on');
    cdata = zstat_avg.(key_tasks{nTask});
    cdata(isnan(cdata)) = 0;
    patch(ax1, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata,'EdgeColor', 'none', 'FaceColor', 'interp');
    view([-90 0]);
    camlight('headlight')
    material dull
    colormap(ax1, bluewhitered);
    axis off
    axis image
    text(ax1,0,40,100,'Original','Color',colors(nTask,:)*0.7,'FontSize',14,'HorizontalAlignment','left','VerticalAlignment','middle');
    % Brain patterns (min corr)
    ax1 = axes(fig);
    ax1.Units = 'normalized';
    ax1.Position = [0.12 + movX,0.70-0.04,0.08,0.16];
    hold(ax1,'on');
    cdata = MM_MAP_SPIN.(key_tasks{nTask})(:,1);
    cdata(isnan(cdata)) = 0;
    patch(ax1, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata,'EdgeColor', 'none', 'FaceColor', 'interp');
    view([-90 0]);
    camlight('headlight')
    material dull
    colormap(ax1, bluewhitered);
    axis off
    axis image
    scatter3(ax1,0,43,80,150,'Marker','o','MarkerEdgeColor',colors(nTask,:)*0.7,'MarkerFaceColor','none','LineWidth',2)
    text(ax1,0,50,85-0.04,'-','Color',colors(nTask,:)*0.7,'FontSize',20,'HorizontalAlignment','left','VerticalAlignment','middle');
    % Brain patterns (max corr)
    ax1 = axes(fig);
    ax1.Units = 'normalized';
    ax1.Position = [0.12 + movX,0.84-0.04,0.08,0.16];
    hold(ax1,'on');
    cdata = MM_MAP_SPIN.(key_tasks{nTask})(:,2);
    cdata(isnan(cdata)) = 0;
    patch(ax1, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata,'EdgeColor', 'none', 'FaceColor', 'interp');
    view([-90 0]);
    camlight('headlight')
    material dull
    colormap(ax1, bluewhitered);
    axis off
    axis image
    scatter3(ax1,0,43,80,150,'Marker','o','MarkerEdgeColor',colors(nTask,:)*0.7,'MarkerFaceColor','none','LineWidth',2)
    text(ax1,0,53,84-0.04,'+','Color',colors(nTask,:)*0.7,'FontSize',16,'HorizontalAlignment','left','VerticalAlignment','middle');
    ax1_text = axes(fig);
    ax1_text.Units = 'normalized';
    axis(ax1_text,'off');
    ax1_text.Position = [0.075 + movX,0.98,0.01,0.01];
    text(ax1_text,0.01,0.01,str_tasks_fig{nTask},'Color',colors(nTask,:)*0.7,'FontSize',16,'HorizontalAlignment','left','VerticalAlignment','middle');
    movX = movX + 0.22;
end

% Panel b -----------------------------------------------------------------
ax = axes(fig);
ax.Units = 'normalized';
ax.Position = [0.57,0.1,0.3,0.5];
hold(ax,'on');
movY = 0.0;
for nTask = [2,5]
    x = corr_geom_beta_moran.(key_tasks{nTask})';
    y = corr_orig_rotate_moran_parcel_level.(key_tasks{nTask})';
    line(ax,[-1,1],[0,0],'Color','k','LineStyle',':','LineWidth',1);
    line(ax,[0,0],[-1,1],'Color','k','LineStyle',':','LineWidth',1);
    scatter(ax,x,y,10,'Marker','o','MarkerEdgeColor','none','MarkerFaceColor',colors(nTask,:),'MarkerFaceAlpha',0.2)

    lm = fitlm(x, y);
    B = lm.Coefficients.Estimate;
    line(ax,[-1,1],B(1)+B(2)*([-1,1]),'Color',colors(nTask,:)*0.8,'LineWidth',1);
    r = corr(x',y','type','Pearson');
    text(ax,-0.95,0.96-movY,sprintf('Pearson r = %.03f',r),'Color',colors(nTask,:),'HorizontalAlignment','left','FontSize',16,'FontWeight','normal');
    r = corr(x',y','type','Spearman');
    text(ax,-0.95,0.82-movY,sprintf('Spearman r = %.03f',r),'Color',colors(nTask,:),'HorizontalAlignment','left','FontSize',16,'FontWeight','normal');
    movY = movY + 0.34;

    idx_max = find(max(y)==y);
    idx_min = find(min(y)==y);
    idx = [idx_min,idx_max];
    scatter(ax,x(idx),y(idx),150,'Marker','o','MarkerEdgeColor',colors(nTask,:)*0.7,'MarkerFaceColor','none','LineWidth',2)
    text(ax,x(idx_min)+0.001,y(idx_min)+0.013,'-','Color',colors(nTask,:)*0.7,'FontSize',20,'HorizontalAlignment','center','VerticalAlignment','middle');
    text(ax,x(idx_max)+0.001,y(idx_max)+0.013,'+','Color',colors(nTask,:)*0.7,'FontSize',16,'HorizontalAlignment','center','VerticalAlignment','middle');
    MM_IDX.(key_tasks{nTask}) = idx;
end
xlim(ax,[-1,1]);
ylim(ax,[-1.0,1.0]);
xlabel(ax,'Correlation between \beta values','FontSize',16,'FontWeight','normal');
ylabel(ax,'Correlation with rotated maps','FontSize',16,'FontWeight','normal');
set(ax,'FontSize',16,'FontWeight','normal','YTick',-1.0:0.2:1);

% Histograms
ax = axes(fig); % <------------------ Right panel
ax.Units = 'normalized';
ax.Position = [0.38+0.5,0.1,0.07,0.5];
hold(ax,'on');
for nTask = [2,5]
    y = corr_orig_rotate_moran_parcel_level.(key_tasks{nTask})';
    [N,EDGES] = histcounts(y,-1:0.1/4:1);
    BINS = EDGES(2:end)-(EDGES(2) - EDGES(1))/2;
    barh(ax,BINS,N,'FaceColor',colors(nTask,:)*0.5,'EdgeColor','none','FaceAlpha',0.4);
    Xq = BINS;
    Vq = movmean(N,5);
    plot(ax,Vq,Xq,'-r','Color',colors(nTask,:));
end
axis(ax,'off');
ylim(ax,[-1,1]);
ax = axes(fig); % <------------------ Upper panel
ax.Units = 'normalized';
ax.Position = [0.07+0.5,0.62,0.3,0.1];
hold(ax,'on');
for nTask = [2,5]
    x = corr_geom_beta_moran.(key_tasks{nTask})';
    [N,EDGES] = histcounts(x,-1:0.1/4:1);
    BINS = EDGES(2:end)-(EDGES(2) - EDGES(1))/2;
    bar(ax,BINS,N,'FaceColor',colors(nTask,:)*0.5,'EdgeColor','none','FaceAlpha',0.4);
    Xq = BINS;
    Vq = movmean(N,5);
    plot(ax,Xq,Vq,'-r','Color',colors(nTask,:));
end
axis(ax,'off');
xlim(ax,[-1,1]);

% Brain patterns
movX = 0.0;
for nTask = [2,5]
    % Brain patterns (original)
    ax1 = axes(fig);
    ax1.Units = 'normalized';
    ax1.Position = [0.03 + movX + 0.5,0.77-0.04,0.08,0.16];
    hold(ax1,'on');
    cdata = zstat_avg.(key_tasks{nTask});
    cdata(isnan(cdata)) = 0;
    patch(ax1, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata,'EdgeColor', 'none', 'FaceColor', 'interp');
    view([-90 0]);
    camlight('headlight')
    material dull
    colormap(ax1, bluewhitered);
    axis off
    axis image
    text(ax1,0,40,100,'Original','Color',colors(nTask,:)*0.7,'FontSize',14,'HorizontalAlignment','left','VerticalAlignment','middle');
    % Brain patterns (min corr)
    ax1 = axes(fig);
    ax1.Units = 'normalized';
    ax1.Position = [0.12 + movX + 0.5,0.70-0.04,0.08,0.16];
    hold(ax1,'on');
    cdata = MM_MAP_MORAN.(key_tasks{nTask})(:,1);
    cdata(isnan(cdata)) = 0;
    patch(ax1, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata,'EdgeColor', 'none', 'FaceColor', 'interp');
    view([-90 0]);
    camlight('headlight')
    material dull
    colormap(ax1, bluewhitered);
    axis off
    axis image
    scatter3(ax1,0,43,80,150,'Marker','o','MarkerEdgeColor',colors(nTask,:)*0.7,'MarkerFaceColor','none','LineWidth',2)
    text(ax1,0,50,85-0.04,'-','Color',colors(nTask,:)*0.7,'FontSize',20,'HorizontalAlignment','left','VerticalAlignment','middle');
    % Brain patterns (max corr)
    ax1 = axes(fig);
    ax1.Units = 'normalized';
    ax1.Position = [0.12 + movX + 0.5,0.84-0.04,0.08,0.16];
    hold(ax1,'on');
    cdata = MM_MAP_MORAN.(key_tasks{nTask})(:,2);
    cdata(isnan(cdata)) = 0;
    patch(ax1, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata,'EdgeColor', 'none', 'FaceColor', 'interp');
    view([-90 0]);
    camlight('headlight')
    material dull
    colormap(ax1, bluewhitered);
    axis off
    axis image
    scatter3(ax1,0,43,80,150,'Marker','o','MarkerEdgeColor',colors(nTask,:)*0.7,'MarkerFaceColor','none','LineWidth',2)
    text(ax1,0,53,84-0.04,'+','Color',colors(nTask,:)*0.7,'FontSize',16,'HorizontalAlignment','left','VerticalAlignment','middle');
    ax1_text = axes(fig);
    ax1_text.Units = 'normalized';
    axis(ax1_text,'off');
    ax1_text.Position = [0.575 + movX,0.98,0.01,0.01];
    text(ax1_text,0.01,0.01,str_tasks_fig{nTask},'Color',colors(nTask,:)*0.7,'FontSize',16,'HorizontalAlignment','left','VerticalAlignment','middle');
    movX = movX + 0.22;
end

ax = axes();ax.Units = 'normalized';xlim(ax,[-1,1]);ylim(ax,[-1,1]);axis(ax,'off');
ax.Position = [0.02,0.98,0.001,0.001];
text(ax,1,1,'a','FontSize',20,'FontWeight','bold','HorizontalAlignment','center');

ax = axes();ax.Units = 'normalized';xlim(ax,[-1,1]);ylim(ax,[-1,1]);axis(ax,'off');
ax.Position = [0.52,0.98,0.001,0.001];
text(ax,1,1,'b','FontSize',20,'FontWeight','bold','HorizontalAlignment','center');

% Save
set(fig,'Resize','on','PaperPositionMode','auto','PaperUnits','points','PaperSize',fig.Position([3,4]) + 1);drawnow;
% exportgraphics(fig, './figure3.pdf', 'ContentType', 'image', 'Resolution', 900, 'BackgroundColor', 'white');

%% deploy variables in Figure 4
eigenmodes_names = DP.fig4.eigenmodes_names;
use_tasks        = DP.fig4.use_tasks;
Data             = DP.fig4.Data;

% Pre-calculation
clc
nParcels  = sum(unique(parcellation) > 0);
nVertices = sum(cortex==1);
nTasks = length(use_tasks);
num_modes = 200;
eval(sprintf('recon_err           = Data.recon_err_vertex_%imodes;',num_modes));
eval(sprintf('eigenmodes_leverage = Data.eigenmodes_leverage_%imodes;',num_modes));
CoV = nan(length(eigenmodes_names),3);
CoV_parcel = nan(length(eigenmodes_names),3);
for i_emode = 1:length(eigenmodes_names)
    emode = eigenmodes_names{i_emode};
    error_by_task = nan(length(cortex),nTasks);
    for i_task = 1:nTasks
        task = use_tasks{i_task};
        error_by_task(:,i_task) = recon_err.(task)(:,i_emode);
    end
    mean_sq_error  = mean(error_by_task.^2, 2, 'omitnan');
    variance_signed_error = var(error_by_task, 1, 2, 'omitnan');
    [r_var, p_var] = corr(1 - eigenmodes_leverage.(emode)(cortex,1), variance_signed_error(cortex==1), 'Rows', 'complete', 'Type', 'Pearson');
    r = corr(mean_sq_error(cortex==1),(1-eigenmodes_leverage.(emode)(cortex,1)),'Type','Pearson');
    cv_lev = std(eigenmodes_leverage.(emode)(cortex,1))/mean(eigenmodes_leverage.(emode)(cortex,1));
    cv_err = std(mean_sq_error(cortex==1))/mean(mean_sq_error(cortex==1));
    fprintf('+ %s\n',emode)
    CoV(i_emode,:) = [r,cv_lev,cv_err];
    fprintf('Vertex: corr(MSE,1-leverage) = %.03f, CoV (leverage) = %.03f, CoV (MSE) %.03f, corr(VSE,1-leverage) = %.03f\n',r,cv_lev,cv_err,r_var);

    error_by_task = nan(nParcels,nTasks);
    for i_task = 1:nTasks
        task = use_tasks{i_task};
        error_by_task(:,i_task) = mean_parcel_cortex(recon_err.(task)(:,i_emode), parcellation, cortex);
    end
    mean_sq_error  = mean(error_by_task.^2, 2, 'omitnan');
    variance_signed_error = var(error_by_task, 1, 2, 'omitnan');
    leverage_parcel = mean_parcel_cortex(eigenmodes_leverage.(emode), parcellation, cortex);
    [r_var, p_var] = corr(1 - leverage_parcel, variance_signed_error, 'Rows', 'complete', 'Type', 'Pearson');
    r = corr(mean_sq_error,(1-leverage_parcel),'Type','Pearson');
    cv_lev = std(leverage_parcel)/mean(leverage_parcel);
    cv_err = std(mean_sq_error)/mean(mean_sq_error);
    CoV_parcel(i_emode,:) = [r,cv_lev,cv_err];
    fprintf('Parcel: corr(MSE,1-leverage) = %.03f, CoV (leverage) = %.03f, CoV (MSE) %.03f, corr(VSE,1-leverage) = %.03f\n\n',r,cv_lev,cv_err,r_var);
end

scaler = 10;
lev_parcel = nan(nParcels,length(eigenmodes_names));
circle_x   = nan(nParcels,length(eigenmodes_names));
circle_y   = nan(nParcels,length(eigenmodes_names));
for i_emode = 1:length(eigenmodes_names)
    emode = eigenmodes_names{i_emode};
    lev = eigenmodes_leverage.(emode)(cortex,1);
    fprintf('+ %s\n',emode);
    fprintf('Vertex: min(leverage) = %.03f, mean(leverage) = %.03f, max(leverage) = %.03f\n',min(lev),mean(lev),max(lev));
    lev = mean_parcel_cortex(eigenmodes_leverage.(emode), parcellation, cortex);
    fprintf('Parcel: min(leverage) = %.03f, mean(leverage) = %.03f, max(leverage) = %.03f\n\n',min(lev),mean(lev),max(lev));
    lev_parcel(:,i_emode) = lev;
    for nParcel = 1:numel(lev)
        rad = (pi / 180 * (360/numel(lev))*nParcel);
        circle_x(nParcel,i_emode) = lev(nParcel) * cos(rad) * scaler;
        circle_y(nParcel,i_emode) = lev(nParcel) * sin(rad) * scaler;
    end
end

%% generate Figure 4
nParcels  = sum(unique(parcellation) > 0);
nVertices = sum(cortex==1);
nTasks = length(use_tasks);

clc
str_modes = {'Geometric','Connectome',sprintf('Connectome (density matched)'),'EDR','Connectome SM'};
num_modes = [200];

% Colormap
cmap1 = lines(7);
cmap2 = cbrewer('qual', 'Set1', 8, 'pchip');
colors = [cmap1(4,:); cmap2(3,:); cmap1(6,:); cmap2(1,:); cmap1(3,:); cmap2(7,:); cmap2(8,:); 0 0 0];
colors2 = [0.5,0.5,0.5; cmap1([4,5,1:3,6:7],:)];
bin_size = 0.01/400;
cmap = pink(500); cmap = [1,1,1;cmap(end-50:-1:1,:)];

% hist range
hist_lim = nan(numel(num_modes),5,2);

% corr all
corr_all = nan(numel(num_modes),5);
nFig = 1;
% get data: err and eigenmodes_leverage
eval(sprintf('err                 = Data.err_vertex_%imodes;',num_modes(nFig)));
eval(sprintf('eigenmodes_leverage = Data.eigenmodes_leverage_%imodes;',num_modes(nFig)));
eval(sprintf('recon_err           = Data.recon_err_vertex_%imodes;',num_modes(nFig)));
eigenmodes_names = fields(err);
xbin = 0:0.03/50:0.03;
ybin = 0:5/50:5.0;
bin_maps = [];
for nMode = 1:length(eigenmodes_names)
    emode = eigenmodes_names{nMode};
    X = err.(emode)(:,1);
    Y = abs(err.(emode)(:,2));
    temp_map = zeros(numel(xbin)-1,numel(ybin)-1);
    for nx = 1:numel(xbin)-1
        lgc_x = X >= xbin(nx) & X < xbin(nx+1);
        for ny = 1:numel(ybin)-1
            lgc_y = Y(lgc_x) >= ybin(ny) & Y(lgc_x) < ybin(ny+1);
            temp_map(nx,ny) = sum(lgc_y);
        end
    end
    bin_maps.(emode) = temp_map;
end

sfig = figure(5);clf;set(gcf,'Color','w','Position',[1,1,1000,500],'Name',sprintf('Leverage with %i modes',num_modes(nFig)));

for nPlot = 1:5
    sfax1 = axes(sfig);
    sfax1.Units = 'normalized';
    if nPlot == 1
        temp_map = bin_maps.Geometric';
        annotation(sfig, 'textbox', [0.01, 0.99, 0.01, 0.01], 'string', 'a', 'edgecolor', 'none','fontsize', 20, 'fontweight', 'b', 'horizontalalignment', 'center')
    elseif nPlot == 2
        temp_map = bin_maps.Connectome';
        annotation(sfig, 'textbox', [0.01+(nPlot-1)*0.25, 0.99, 0.01, 0.01], 'string', 'b', 'edgecolor', 'none','fontsize', 20, 'fontweight', 'b', 'horizontalalignment', 'center')
    elseif nPlot == 3
        temp_map = bin_maps.Connectome_DM';
        annotation(sfig, 'textbox', [0.01+(nPlot-1)*0.25, 0.99, 0.01, 0.01], 'string', 'c', 'edgecolor', 'none','fontsize', 20, 'fontweight', 'b', 'horizontalalignment', 'center')
    elseif nPlot == 4
        temp_map = bin_maps.EDR';
        annotation(sfig, 'textbox', [0.01, 0.99-0.5, 0.01, 0.01], 'string', 'd', 'edgecolor', 'none','fontsize', 20, 'fontweight', 'b', 'horizontalalignment', 'center')
    elseif nPlot == 5
        temp_map = bin_maps.ConnectomeEigenmodes';
        annotation(sfig, 'textbox', [0.01+0.25, 0.99-0.5, 0.01, 0.01], 'string', 'e', 'edgecolor', 'none','fontsize', 20, 'fontweight', 'b', 'horizontalalignment', 'center')
    end
    temp_map = temp_map/max(temp_map(:));
    imagesc(sfax1,temp_map);colormap(sfax1,cmap);axis(sfax1,'image','xy');
    hcb = colorbar(sfax1);
    if any(nPlot==[3,5])
        hcb.Label.String = sprintf('%s','Bin counts (normalized)');
    end
    set(sfax1,'XTick',1,'XTickLabel','')
    set(sfax1,'YTick',(11:10:length(ybin))-0.5,'YTickLabel',ybin(11:10:length(ybin)))
    if any(nPlot==[1,4])
        ylabel(sfax1,'Absolute error');
    end
    set(sfax1,'FontSize',10,'FontWeight','n');
    title(str_modes{nPlot},'FontSize',10,'FontWeight','n')

    error_by_task = nan(nParcels,nTasks);
    for i_task = 1:nTasks
        task = use_tasks{i_task};
        error_by_task(:,i_task) = mean_parcel_cortex(recon_err.(task)(:,nPlot), parcellation, cortex);
    end
    mean_sq_error  = mean(error_by_task.^2, 2, 'omitnan');
    leverage_parcel = mean_parcel_cortex(eigenmodes_leverage.(eigenmodes_names{nPlot}), parcellation, cortex);
    r = corr(mean_sq_error,(1-leverage_parcel),'Type','Pearson');

    text(sfax1,16,20,sprintf('CV (modes) = %.03f\nCV (MSE) = %.03f\nr = %.03f',CoV(nPlot,2),CoV(nPlot,3),r),'FontSize',10,'FontWeight','n');
    corr_all(nFig,nPlot) = r;
    if nPlot < 4
        sfax1.Position = [0.04+(nPlot-1)*0.25,0.65,0.15,0.3];
    elseif nPlot == 4
        sfax1.Position = [0.04,0.65-0.5,0.15,0.3];
    elseif nPlot == 5
        sfax1.Position = [0.04+0.25,0.65-0.5,0.15,0.3];
    end

    sfax1_brain = axes(sfig);
    sfax1_brain.Units = 'normalized';
    cdata = eigenmodes_leverage.(eigenmodes_names{nPlot});
    patch(sfax1_brain, 'Vertices', surface_midthickness.vertices, 'Faces', surface_midthickness.faces, 'FaceVertexCData', cdata, 'EdgeColor', 'none', 'FaceColor', 'interp');
    colormap(sfax1_brain,cmap);
    caxis(sfax1_brain,xbin([1,end]));
    material(sfax1_brain,'dull');
    axis(sfax1_brain,'vis3d');
    axis(sfax1_brain,'off');
    axis(sfax1_brain,'image');
    view(sfax1_brain,270,0);
    camlight(sfax1_brain,'headlight');
    if nPlot < 4
        sfax1_brain.Position = [0.11+(nPlot-1)*0.25,0.81,0.06,0.12];
    elseif nPlot == 4
        sfax1_brain.Position = [0.11,0.81-0.5,0.06,0.12];
    elseif nPlot == 5
        sfax1_brain.Position = [0.11+0.25,0.81-0.5,0.06,0.12];
    end

    sfax1_hist = axes(sfig);
    sfax1_hist.Units = 'normalized';
    Y = eigenmodes_leverage.(eigenmodes_names{nPlot});
    [N,EDGES] = histcounts(Y,xbin);
    BINS = EDGES(2:end)-(EDGES(2) - EDGES(1))/2;
    h = bar(sfax1_hist,BINS(2:end),N(2:end),'FaceColor',colors2(nPlot,:)*0.5,'EdgeColor','none','FaceAlpha',0.3);
    hold(sfax1_hist,'on');
    set(sfax1_hist,'YColor','w','box','on');
    ylim(sfax1_hist,[0,max(N)*1.1]);
    xlim(sfax1_hist,xbin([1,end]));
    xlabel(sfax1_hist,'Leverage');
    if nPlot < 4
        sfax1_hist.Position = [0.04+(nPlot-1)*0.25,0.58,0.15,0.06];
    elseif nPlot == 4
        sfax1_hist.Position = [0.04,0.58-0.5,0.15,0.06];
    elseif nPlot == 5
        sfax1_hist.Position = [0.04+0.25,0.58-0.5,0.15,0.06];
    end
end

% panel f -----------------------------------------------------------------
annotation(sfig, 'textbox', [0.01+0.25*2, 0.99-0.5, 0.01, 0.01], 'string', 'f', 'edgecolor', 'none','fontsize', 20, 'fontweight', 'b', 'horizontalalignment', 'center')
cmap_line = lines(length(eigenmodes_names));
ax = axes(sfig);
ax.Units = 'normalized';
hold(ax,'on');
h = nan(length(eigenmodes_names),1);
for i_emode = length(eigenmodes_names):-1:1
    y = lev_parcel(:,i_emode);
    y = sortrows(y,'descend');
    if i_emode == 1
        h(i_emode) = plot(1:nParcel,y,'Color',[colors2(i_emode,:)*0,0.6],'LineWidth',2,'LineStyle','-.');
    else
        h(i_emode) = plot(1:nParcel,y,'Color',[colors2(i_emode,:),0.6],'LineWidth',2);
    end
end
ylim(ax,[0,0.03]);
xlim(ax,[1,nParcel]);
hl = legend(h,str_modes,'Interpreter','none','FontSize',10,'box','off');
hl.Position = [0.57,0.31,hl.Position([3,4])];
set(ax,'FontSize',10,'FontWeight','normal','XTick',[0,60:60:180],'YTick',0:0.01:0.03);
xlabel(ax,'Parcels (descending order)');
ylabel(ax,'Leverage scores');
ax.Position = [0.05+2*0.25,0.65-0.5-0.05,0.18,0.3+0.05];

% Save
set(sfig,'Resize','on','PaperPositionMode','auto','PaperUnits','points','PaperSize',sfig.Position([3,4]) + 1);drawnow;
% exportgraphics(sfig, './figure5.pdf', 'ContentType', 'image', 'Resolution', 900, 'BackgroundColor', 'white');
