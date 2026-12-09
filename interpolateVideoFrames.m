function Fout = interpolateVideoFrames(F, fpsIn, fpsOut, method, M_out, newtonDegree)
% INTERPOLATEVIDEOFRAMES  Temporal frame interpolation using the chosen method.
    N = size(F, 4);
    if N < 2
        error('Need at least two frames to interpolate.');
    end
    tIn = (0:N-1) / fpsIn;
    if nargin < 5 || isempty(M_out)
        M_out = round(N * fpsOut / fpsIn);
    end
    if nargin < 6 || isempty(newtonDegree)
        newtonDegree = 3;
    end
    tOut = (0:M_out-1) / fpsOut;

    switch lower(string(method))
        case "linear"
            Fout = piecewiseLinearVideo(F, tIn, tOut);
        case "spline"
            Fout = cubicSplineVideo(F, tIn, tOut);
        case "newton"
            Fout = newtonPolyVideo(F, tIn, tOut, newtonDegree);
        otherwise
            error('Unknown interpolation method: %s', method);
    end
end