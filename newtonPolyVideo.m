function Fout = newtonPolyVideo(F, tIn, tOut, degree)
% NEWTONPOLYVIDEO  Local Newton's Polynomial Interpolation via divided differences.
% Adapted from Newton's Polynomial Interpolation (Berkeley Python Numerical Methods).
    [H, W, C, N] = size(F);
    M = numel(tOut);
    numPts = min(degree + 1, N);
    numPixels = H * W * C;
    Fout = zeros(H, W, C, M, 'uint8');
    dt = tIn(2) - tIn(1);

    for m = 1:M
        tClamped = min(max(tOut(m), tIn(1)), tIn(end));
        k = floor((tClamped - tIn(1)) / dt + 1e-9) + 1;
        k = min(max(k, 1), N - 1);

        % Select local sliding window of numPts frames centered around interval k
        startIdx = k - floor((numPts - 1) / 2);
        startIdx = min(max(startIdx, 1), N - numPts + 1);
        idx = startIdx:(startIdx + numPts - 1);
        xData = tIn(idx);

        % Extract pixel values for the window: numPts x numPixels
        Y = zeros(numPts, numPixels);
        for q = 1:numPts
            frameQ = double(F(:,:,:,idx(q)));
            Y(q, :) = frameQ(:).';
        end

        % Divided differences table (top row gives coefficients a_0, a_1, ..., a_{numPts-1})
        dd = Y;
        a = zeros(numPts, numPixels);
        a(1, :) = dd(1, :);
        for j = 2:numPts
            for i = 1:(numPts - j + 1)
                dd(i, :) = (dd(i+1, :) - dd(i, :)) / (xData(i + j - 1) - xData(i));
            end
            a(j, :) = dd(1, :);
        end

        % Evaluate Newton polynomial at tClamped using nested multiplication
        p = a(numPts, :);
        for r = 1:(numPts - 1)
            p = a(numPts - r, :) + (tClamped - xData(numPts - r)) * p;
        end

        Fout(:,:,:,m) = reshape(uint8(min(max(round(p), 0), 255)), H, W, C);
    end
end