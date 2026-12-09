function csScores = computeCosineSimilarity(F_interp, F_actual)
% COMPUTECOSINESIMILARITY  Frame-by-frame Cosine Similarity between two video arrays.
    M = min(size(F_interp, 4), size(F_actual, 4));
    csScores = zeros(M, 1);
    for m = 1:M
        a = double(reshape(F_interp(:,:,:,m), [], 1));
        b = double(reshape(F_actual(:,:,:,m), [], 1));
        denom = norm(a) * norm(b);
        if denom == 0
            csScores(m) = double(all(a == b));
        else
            csScores(m) = dot(a, b) / denom;
        end
    end
end