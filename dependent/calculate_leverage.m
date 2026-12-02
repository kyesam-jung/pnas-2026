function [leverage, effectiveRank, P] = calculate_leverage(Phi, tolerance)
%CALCULATE_LEVERAGE Calculate vertex-wise statistical leverage scores.
%
%   [leverage, effectiveRank, P] = calculate_leverage(Phi)
%   [leverage, effectiveRank, P] = calculate_leverage(Phi, tolerance)
%
% INPUT
%   Phi        : N-by-K matrix containing K retained eigenmodes across
%                N cortical vertices. Each column is one eigenmode.
%
%   tolerance  : Optional singular-value tolerance used to determine the
%                numerical rank of Phi. If omitted, MATLAB's standard
%                rank tolerance is used.
%
% OUTPUT
%   leverage     : N-by-1 vector of vertex-wise leverage scores.
%
%   effectiveRank: Numerical rank of Phi. For K linearly independent
%                  modes, this should equal K.
%
%   P            : N-by-N orthogonal projection matrix onto the column
%                  space of Phi. This output is optional and can require
%                  substantial memory for cortical surface data.
%
% THEORY
%   For a no-intercept least-squares reconstruction:
%
%       betaHat = pinv(Phi) * y
%       yHat    = Phi * betaHat
%               = P * y
%
%   where:
%
%       P = Phi * pinv(Phi)
%
%   The leverage score at vertex i is:
%
%       leverage(i) = P(i,i)
%
%   Using the SVD Phi = U*S*V', an orthonormal basis for the column space
%   is given by the retained columns of U. Therefore:
%
%       leverage(i) = sum(U(i,1:r).^2)
%
%   where r is the numerical rank of Phi.
%
%   The leverage scores should satisfy:
%
%       sum(leverage) = effectiveRank
%
% EXAMPLE
%   Phi = geometric_modes(:,1:200);
%   [h, r] = calculate_leverage(Phi);
%
%   fprintf('Effective rank: %d\n', r);
%   fprintf('Sum of leverage: %.12f\n', sum(h));
%
%   figure;
%   histogram(h, 50);
%   xlabel('Leverage score');
%   ylabel('Number of vertices');

    arguments
        Phi (:,:) double
        tolerance (1,1) double = NaN
    end

    if isempty(Phi)
        error('Phi must be a non-empty N-by-K mode matrix.');
    end

    if any(~isfinite(Phi(:)))
        error('Phi contains NaN or Inf values.');
    end

    % Economy-size SVD.
    [U, S, ~] = svd(Phi, 'econ');
    singularValues = diag(S);

    % Determine the numerical rank.
    if isempty(singularValues)
        effectiveRank = 0;
        leverage = zeros(size(Phi, 1), 1);

        if nargout >= 3
            P = zeros(size(Phi, 1), size(Phi, 1));
        end
        return;
    end

    if isnan(tolerance)
        tolerance = max(size(Phi)) * eps(max(singularValues));
    end

    if tolerance < 0
        error('calculate_leverage:mustBeNonnegative', 'Value must be nonnegative.');
    end

    effectiveRank = sum(singularValues > tolerance);

    % Orthonormal basis for the numerically independent column space.
    Q = U(:, 1:effectiveRank);

    % Diagonal of the projection matrix P = Q*Q'.
    % This avoids explicitly constructing the potentially very large P.
    leverage = sum(Q.^2, 2);

    % Construct the full projection matrix only when requested.
    if nargout >= 3
        P = Q * Q';
    end

    % Numerical diagnostic.
    leverageSum = sum(leverage);
    expectedSum = effectiveRank;

    fprintf('Number of supplied modes : %d\n', size(Phi, 2));
    fprintf('Effective numerical rank : %d\n', effectiveRank);
    fprintf('Sum of leverage scores   : %.12f\n', leverageSum);
    fprintf('Expected sum             : %d\n', expectedSum);
    fprintf('Absolute discrepancy     : %.3e\n', ...
        abs(leverageSum - expectedSum));
end
