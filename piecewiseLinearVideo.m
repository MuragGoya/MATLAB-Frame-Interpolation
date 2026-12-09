function Fout = piecewiseLinearVideo(F, tIn, tOut)
% PIECEWISELINEARVIDEO  Vectorized piecewise linear interpolation (from frame_interp.m / plinterp.m).
    [H, W, C, N] = size(F);
    M = numel(tOut);
    Fout = zeros(H, W, C, M, 'uint8');
    dt = tIn(2) - tIn(1);

    for m = 1:M
        s = (tOut(m) - tIn(1)) / dt;
        k = floor(s + 1e-9) + 1;
        k = min(max(k, 1), N - 1);
        alpha = min(max(s - (k - 1), 0), 1);

        Zk  = double(F(:,:,:,k));
        Zk1 = double(F(:,:,:,k+1));
        G   = (1 - alpha) * Zk + alpha * Zk1;
        Fout(:,:,:,m) = uint8(min(max(round(G), 0), 255));
    end
end