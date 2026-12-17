# Temporal Video Frame Interpolation Using Piecewise Linear, Cubic Spline, and Newton's Polynomial Interpolation

## Project Description
This project evaluates and compares three numerical interpolation techniques—Piecewise Linear Interpolation, Cubic Spline Interpolation (not-a-knot), and Newton's Polynomial Interpolation—for temporal video frame interpolation. Each pixel and color channel is treated as a scalar function of time sampled at discrete input frame timestamps. Two 16 fps training clips of differing image qualities (`16fps_KungFu.mp4` and `16fps_Naruto.mp4`) are upsampled to 24 fps and evaluated against their corresponding 24 fps ground-truth testing clips using Cosine Similarity. Based on the highest overall mean Cosine Similarity score, the best-performing technique is then used to generate 60 fps demonstration versions of both clips.

## Requirements
The project uses MATLAB (R2025b or compatible release) with built-in video and image processing support:
- MATLAB (base installation with `VideoReader`, `VideoWriter`, and sparse linear algebra)
- Image Processing Toolbox (for `imshow` frame visualization)

## Repository Structure
The repository contains the main MATLAB Live Script along with modular helper functions:
- `Frame_Interp_Teset.mlx` — Main MATLAB Live Script for importing clips, running all interpolation methods, computing Cosine Similarity scores, displaying side-by-side frame comparisons, and generating 60 fps outputs.
- `interpolateVideoFrames.m` — Dispatcher function that constructs input/output time grids and invokes the selected interpolation method.
- `piecewiseLinearVideo.m` — Vectorized piecewise linear temporal frame interpolation.
- `cubicSplineVideo.m` — Sparse, batched not-a-knot cubic spline temporal frame interpolation.
- `newtonPolyVideo.m` — Local Newton's polynomial interpolation using divided differences and nested evaluation.
- `computeCosineSimilarity.m` — Computes frame-by-frame Cosine Similarity between interpolated and ground-truth video arrays.
- `writeVideoFrames.m` — Exports a 4D `uint8` frame array to an MPEG-4 (`.mp4`) video file.

## Dataset
Two video clips of differing image qualities are used, each provided at two frame rates (16 fps for training/input and 24 fps for ground-truth testing). Place the four video files in the root project folder:
- `16fps_KungFu.mp4` (training clip)
- `16fps_Naruto.mp4` (training clip)
- `24fps_KungFu.mp4` (testing clip)
- `24fps_Naruto.mp4` (testing clip)

## How to Run
1. Clone or download the repository and ensure all `.m` function files and `.mp4` video clips are in the same working directory.
2. Open `Frame_Interp_Teset.mlx` in MATLAB.
3. Run all sections of the Live Script sequentially.
4. Review the printed Cosine Similarity table, conclusion summary, and side-by-side frame figures, and record qualitative notes in the **Visual Observations** section.
5. Check the working directory for the exported 60 fps demonstration videos (`60fps_KungFu_<method>.mp4` and `60fps_Naruto_<method>.mp4`).

## Experimental Configuration
The following parameters are used in the frame interpolation experiments:
- Training frame rate (`fpsTrain`): 16 fps
- Testing frame rate (`fpsTest`): 24 fps
- Demonstration frame rate (`fpsDemo`): 60 fps
- Newton's polynomial local degree (`newtonDegree`): 3 (4-frame sliding window)
- Cubic spline pixel batch size: 20,000 pixels per solve
- Output clamping: Rounded and clamped to `[0, 255]` (`uint8`)

For evaluation, each 16 fps training clip is interpolated to match the exact frame count and 24 fps timestamps of its corresponding testing clip. For the side-by-side visual comparison, a midpoint frame that is strictly interpolated (`mod(idx - 1, 3) ~= 0`, excluding shared 16 fps keyframes) is selected for each clip.

## Interpolation Methods

### Piecewise Linear Interpolation
Interpolates each output frame as a linear blend of its two adjacent input frames on `[t_k, t_{k+1}]`. It guarantees no overshoot or ringing between frames, though fast motion can appear ghosted or double-exposed.

### Cubic Spline Interpolation
Constructs a global not-a-knot cubic spline across the temporal sequence of each pixel/channel using a sparse linear system and batched solves. It enforces continuous first and second temporal derivatives across the clip for smooth transitions.

### Newton's Polynomial Interpolation
Computes divided differences over a local 4-frame sliding window (`degree = 3`) centered on each target timestamp and evaluates the resulting polynomial via nested multiplication. Using a local window avoids Runge's phenomenon and numerical instability on long video sequences.

## Evaluation Metrics
Interpolation performance is evaluated quantitatively and qualitatively using:
- **Frame-by-Frame Cosine Similarity:** Each interpolated frame and its corresponding actual 24 fps frame are flattened into vectors and compared via $\cos(\theta) = \frac{\mathbf{a} \cdot \mathbf{b}}{\|\mathbf{a}\|_2 \|\mathbf{b}\|_2}$.
- **Mean Cosine Similarity:** Averaged across all frames for each clip (`KungFu` and `Naruto`) and combined into an overall mean score.
- **Side-by-Side Visual Inspection:** Displays the actual 24 fps frame alongside all three interpolated frames for qualitative assessment of sharpness, motion artifacts, and color fidelity.

The best-performing interpolation technique is selected based on the highest overall mean Cosine Similarity across both clips.

## 60 fps Demonstration
Using the highest-scoring interpolation technique determined during evaluation, the notebook upsamples both 16 fps training clips to 60 fps and exports them as MPEG-4 files (`60fps_KungFu_<method>.mp4` and `60fps_Naruto_<method>.mp4`) to demonstrate high-frame-rate playback.

All experimental parameters, video processing procedures, interpolation methods, and evaluation calculations are documented in the notebook.
