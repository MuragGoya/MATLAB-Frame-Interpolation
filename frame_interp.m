function frame_interp(inFile, outFile, fpsIn, fpsOut)
% UPSAMPLEVIDEO  Temporal interpolation of a video (e.g. 12 fps -> 24 fps).
%
%   upsampleVideo('in.mp4','out.mp4',12,24)
%
% Each pixel/channel is treated as a scalar function of time sampled at the
% input frame instants t_k = (k-1)/fpsIn. A piecewise linear interpolant
% (the 1D analogue of the bilinear patch L_ij in the ocean-volume project)
% is evaluated at the output instants t'_m = (m-1)/fpsOut.

    if nargin < 3, fpsIn  = 12; end
    if nargin < 4, fpsOut = 24; end

    % ---- 1. Import video: F is H x W x 3 x N, uint8 -------------------
    v = VideoReader(inFile);
    F = read(v);
    [~, ~, ~, N] = size(F);
    if N < 2
        error('Need at least two frames to interpolate.');
    end

    % ---- 2. Time grids -------------------------------------------------
    tIn  = (0:N-1) / fpsIn;                 % known sample times
    M    = round(N * fpsOut / fpsIn);       % output frames (2N for 12->24)
    tOut = (0:M-1) / fpsOut;                % new sample times
    % The last output time(s) lie beyond tIn(end); the interpolation
    % function holds the last frame there so duration is preserved.

    % ---- 3. Interpolate each output frame and write it -----------------
    vw = VideoWriter(outFile, 'MPEG-4');
    vw.FrameRate = fpsOut;                  % otherwise video plays at half length
    open(vw);
    for m = 1:M
        G = piecewiseLinearInterp(F, tIn, tOut(m));   % double, H x W x 3
        G = uint8(min(max(round(G), 0), 255));        % round, clamp, back to uint8
        writeVideo(vw, G);
    end
    close(vw);
end


function G = piecewiseLinearInterp(F, tIn, t)
% Evaluate the piecewise linear interpolant of the frame sequence F
% (H x W x C x N, sampled at uniformly spaced times tIn) at one time t.
%
%   On [t_k, t_{k+1}]:  L_k(t) = (1-alpha) Z_k + alpha Z_{k+1},
%   alpha = (t - t_k)/dt,   applied to every pixel and channel at once.

    N  = size(F, 4);
    dt = tIn(2) - tIn(1);

    s = (t - tIn(1)) / dt;                  % position in units of frame spacing
    k = floor(s + 1e-9) + 1;                % interval index (tolerance for rounding)
    k = min(max(k, 1), N-1);                % clamp to a valid interval
    alpha = min(max(s - (k-1), 0), 1);      % clamp: holds first/last frame outside range

    Zk  = double(F(:,:,:,k));               % convert BEFORE arithmetic (uint8 saturates)
    Zk1 = double(F(:,:,:,k+1));
    G   = (1 - alpha) * Zk + alpha * Zk1;
end