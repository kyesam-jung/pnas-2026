function [cdata, img_bw] = convert_2dim_to_surface(path_picture,path_sphere,filter_size)
%CONVERT_2DIM_TO_SURFACE projects 2-dimensional image intensities on a brain surface
%
%   CONVERT_2DIM_TO_SURFACE(path_picture,path_sphere)
%
%       path_picture    - image file (jpg, jpeg have been tested)
%       path_sphere     - spherical mesh file (vtk or sphere by freesurfer)
%
%       cdata           - intensity between 0 and 1 on the vertices of the surface
%
%   Please do `addpath` with '$FREESURFER/matlab' for reading surface files (read_surf)
%   Or please add 'BrainEigenmodes/functions_matlab' for reading vtk format (read_vtk) that Pang et al., 2023 provided.
%
% See also read_vtk, read_surf
% Kyesam Jung, 6 September 2024

% Load mesh files
% ---------------
if strcmp(path_sphere(end-2:end),'vtk')
    [vertex,~] = read_vtk(path_sphere);
elseif strcmp(path_sphere(end-5:end),'sphere')
    [vertex,~] = read_surf(path_sphere);
end

% Load a 2D image
% ---------------
img = imread(path_picture);
img_bw = rgb2gray(img); img_bw = double(img_bw);
img_bw = img_bw ./ max(img_bw(:));
if ~isempty(filter_size)
    k = round(size(img_bw,1)*filter_size);
    if mod(k,2) == 0
        k = k + 1;
    end
    H = gaussianKernel2D(k/8,k);
    img_bw = conv2(double(img_bw),H,'same');
end

% Convert xyz to r,(t)heta,(p)hi
% -------------------------------------------------------------------------

% On the sphere
% -------------
V = vertex';
x = V(:,1);
y = V(:,2);
z = V(:,3);
R = round(mean(sqrt(x.^2 + y.^2 + z.^2)));
r = R;                  % Radius
t = atan2(y, x)+pi()*0.0;    % Azimuthal angle
p = acos(z / R)-pi()*0.0;    % Polar angle
d = r.*p;               % Arc distance from the pole

% On the picture
% --------------
d_max    = r*pi()*1.01;
x_2d     = d .* cos(t) + d_max;
y_2d     = d .* sin(t) + d_max;
sz       = size(img_bw);
min_sz   = min(sz);
xy_2d_o  = min_sz/2 + 0.03;
x_2d_fit = x_2d ./ d_max .* xy_2d_o;
y_2d_fit = y_2d ./ d_max .* xy_2d_o;

% Get cdata from the 2D picture
% -----------------------------
lv = size(V,1);
new_cdata = nan(lv,1);
for nV = 1:lv
    x1 = floor(x_2d_fit(nV));
    x2 = ceil(x_2d_fit(nV));
    y1 = floor(y_2d_fit(nV));
    y2 = ceil(y_2d_fit(nV));
    f11 = img_bw(min_sz-y1+1,x1+1);
    f12 = img_bw(min_sz-y1+1,x2+1);
    f21 = img_bw(min_sz-y2+1,x1+1);
    f22 = img_bw(min_sz-y2+1,x2+1);

    % Bilinear interpolation (matrix form)
    % ------------------------------------
    % https://en.wikipedia.org/wiki/Bilinear_interpolation
    f_xy = [f11, f12, f21, f22] * [x2*y2, -y2, -x2, 1;-x2*y1, y1, x2, -1;-x1*y2, y2, x1, -1;x1*y1, -y1, -x1, 1] * [1;x_2d_fit(nV);y_2d_fit(nV);x_2d_fit(nV)*y_2d_fit(nV)] / ((x2-x1)*(y2-y1));

    new_cdata(nV,1) = f_xy;
end
cdata = new_cdata;
end
function kernel = gaussianKernel2D(sigma, kernelSize)
% gaussianKernel2D generates a 2D Gaussian kernel for smoothing
%
% Inputs:
%   sigma: Standard deviation of the Gaussian (controls the spread)
%   kernelSize: Size of the kernel (should be an odd integer for symmetry)
%
% Output:
%   kernel: A 2D Gaussian kernel matrix

% Ensure the kernel size is odd for symmetry
if mod(kernelSize, 2) == 0
    error('Kernel size must be an odd integer.');
end

% Define the range of the kernel (centered at 0)
halfSize = (kernelSize - 1) / 2;
[X, Y] = meshgrid(-halfSize:halfSize, -halfSize:halfSize);

% Calculate the 2D Gaussian function
exponent = -(X.^2 + Y.^2) / (2 * sigma^2);
kernel = exp(exponent);

% Normalize the kernel to ensure the sum is 1 (preserves image brightness)
kernel = kernel / sum(kernel(:));
end