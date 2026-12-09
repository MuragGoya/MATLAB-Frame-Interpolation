function Fout = cubicSplineVideo(F, tIn, tOut)
% CUBICSPLINEVIDEO  Sparse vectorized not-a-knot cubic spline interpolation (from spinterp.m).
    [H, W, C, N] = size(F);
    M = numel(tOut);
    if N < 4
        Fout = piecewiseLinearVideo(F, tIn, tOut);
        return;
    end

    tIn = tIn(:);
    n = N - 1;
    h = diff(tIn);

    % Assemble the not-a-knot cubic spline system from spinterp.m using sparse matrices
    Z = sparse(n, n);
    I = speye(n);
    E = I(1:n-1, :);
    J = I - spdiags(ones(n, 1), 1, n, n);
    Hmat  = spdiags(h,    0, n, n);
    Hmat2 = spdiags(h.^2, 0, n, n);
    Hmat3 = spdiags(h.^3, 0, n, n);

    AL = [I, Z, Z, Z];
    AR = [I, Hmat, Hmat2, Hmat3];
    A1 = E * [Z, J, 2*Hmat, 3*Hmat2];
    A2 = E * [Z, Z, J, 3*Hmat];

    nakL = sparse([1, 1], [3*n+1, 3*n+2], [1, -1], 1, 4*n);
    nakR = sparse([1, 1], [4*n-1, 4*n],   [1, -1], 1, 4*n);

    A  = [AL; AR; A1; A2; nakL; nakR];
    dA = decomposition(A);

    % Precompute interval index and local offset dx for every output frame
    dt = tIn(2) - tIn(1);
    tClamped = min(max(tOut, tIn(1)), tIn(end));
    kList  = min(max(floor((tClamped - tIn(1)) / dt + 1e-9) + 1, 1), n);
    dxList = tClamped - tIn(kList)';

    % Reshape frames to (N x numPixels) and solve in batches to keep memory low
    numPixels = H * W * C;
    Fflat = permute(reshape(F, numPixels, N), [2, 1]);
    FoutFlat = zeros(numPixels, M, 'uint8');

    batchSize = 20000;
    for pStart = 1:batchSize:numPixels
        pEnd = min(pStart + batchSize - 1, numPixels);
        Y = double(Fflat(:, pStart:pEnd));
        B = size(Y, 2);

        V = [Y(1:n, :); Y(2:n+1, :); zeros(2*n, B)];
        Zcoef = dA \ V;

        a = Zcoef(1:n, :);
        b = Zcoef(n+1:2*n, :);
        c = Zcoef(2*n+1:3*n, :);
        d = Zcoef(3*n+1:4*n, :);

        for m = 1:M
            k  = kList(m);
            dx = dxList(m);
            val = ((d(k, :) * dx + c(k, :)) * dx + b(k, :)) * dx + a(k, :);
            FoutFlat(pStart:pEnd, m) = uint8(min(max(round(val(:)), 0), 255));
        end
    end

    Fout = reshape(FoutFlat, H, W, C, M);
end