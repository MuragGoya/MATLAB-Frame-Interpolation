function writeVideoFrames(F, outFile, fpsOut)
% WRITEVIDEOFRAMES  Export a 4D uint8 frame array to an MPEG-4 video file.
    vw = VideoWriter(outFile, 'MPEG-4');
    vw.FrameRate = fpsOut;
    open(vw);
    for m = 1:size(F, 4)
        writeVideo(vw, F(:,:,:,m));
    end
    close(vw);
end