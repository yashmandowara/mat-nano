function results = track_nanomotor(videoFile, options)
%TRACK_NANOMOTOR Track one nanomotor in a microscope video.
%   RESULTS = TRACK_NANOMOTOR(VIDEOFILE) shows the first frame, lets you drag
%   a box around a nanomotor, and follows it to the end of the video. RESULTS
%   is a table with one row per frame:
%
%     frame                    frame number in the video
%     time_s                   time since StartFrame
%     x_px, y_px               centroid (y increases downwards)
%     vx_px_s, vy_px_s         velocity components
%     speed_px_s               speed
%     angle_deg                rotation since the first tracked frame,
%                              anticlockwise positive as seen on screen
%     angular_velocity_deg_s   rate of rotation
%     valid                    false if the particle was not measured
%
%   Values that could not be measured are NaN.
%
%   RESULTS = TRACK_NANOMOTOR(VIDEOFILE, Name=Value) also accepts:
%
%     StartFrame      First frame to track (default 1)
%     EndFrame        Last frame to track (default Inf, the whole video)
%     InitialBox      [x y width height] in pixels; skips the interactive step
%     FrameRate       Frames per second; overrides the rate stored in the file
%     Sensitivity     Adaptive threshold sensitivity, 0 to 1 (default 0.58)
%     RotationMethod  "imregtform" (default), "iat" or "none"
%     BlankLevels     Frames with a mean gray level at or beyond these
%                     [dark bright] limits are skipped (default [2 253])
%     OutputFolder    Folder for results.csv and plots (default: not saved)
%
%   Example:
%     results = track_nanomotor("clip.avi", OutputFolder="results");
%
%   See also ESTIMATE_ROTATION, SEGMENT_PARTICLE, PLOT_RESULTS.

arguments
    videoFile (1,1) string {mustBeFile}
    options.StartFrame (1,1) double {mustBeInteger, mustBePositive} = 1
    options.EndFrame (1,1) double {mustBePositive} = Inf
    options.InitialBox double = []
    options.FrameRate double = []
    options.Sensitivity (1,1) double {mustBeInRange(options.Sensitivity, 0, 1)} = 0.58
    options.RotationMethod (1,1) string ...
        {mustBeMember(options.RotationMethod, ["imregtform", "iat", "none"])} = "imregtform"
    options.BlankLevels (1,2) double = [2 253]
    options.OutputFolder (1,1) string = ""
end

addpath(fullfile(fileparts(mfilename("fullpath")), "src"));

if options.RotationMethod == "iat" && isempty(which("iat_ecc"))
    error("track_nanomotor:missingIAT", ...
        "The Image Alignment Toolbox (IAT) is not on the MATLAB path. " + ...
        "Install it, or use RotationMethod=""imregtform"".");
end

video = VideoReader(videoFile);
lastFrame = min(options.EndFrame, video.NumFrames);
if options.StartFrame > lastFrame
    error("track_nanomotor:badFrameRange", ...
        "StartFrame (%d) is after the last frame (%d).", options.StartFrame, lastFrame);
end

frameRate = options.FrameRate;
if isempty(frameRate)
    frameRate = video.FrameRate;
end

frames = (options.StartFrame:lastFrame)';
nFrames = numel(frames);
position = nan(nFrames, 2);
angle = nan(nFrames, 1);

box = options.InitialBox;
referenceMask = [];
currentAngle = 0;
background = [];

for k = 1:nFrames
    frame = read(video, frames(k));
    gray = im2gray(frame);

    % Skip frames where the lamp whites out or blacks out the image.
    level = mean(gray, "all");
    if level <= options.BlankLevels(1) || level >= options.BlankLevels(2)
        continue
    end

    if isempty(box)
        box = select_box(frame);
    end
    if isempty(background)
        background = frame;
        box = round(box);
    end

    [mask, centroid] = segment_particle(crop_box(gray, box), options.Sensitivity);
    if isempty(centroid)
        continue
    end
    centre = box(1:2) + centroid - 1;
    if any(centre < 1) || any(centre > [size(gray, 2), size(gray, 1)])
        warning("track_nanomotor:leftFrame", ...
            "The particle left the image at frame %d.", frames(k));
        break
    end
    position(k, :) = centre;

    if options.RotationMethod ~= "none"
        if ~isempty(referenceMask)
            currentAngle = currentAngle + ...
                estimate_rotation(referenceMask, mask, options.RotationMethod);
        end
        referenceMask = mask;
        angle(k) = currentAngle;
    end

    % Centre the box on the particle for the next frame.
    box(1:2) = round(centre - (box(3:4) - 1) / 2);
end

if isempty(background)
    error("track_nanomotor:allBlank", "Every frame in the range is blank.");
end

velocity = differentiate(position, frameRate);
results = table(frames, (0:nFrames-1)' / frameRate, ...
    position(:, 1), position(:, 2), velocity(:, 1), velocity(:, 2), ...
    hypot(velocity(:, 1), velocity(:, 2)), angle, ...
    differentiate(angle, frameRate), ~isnan(position(:, 1)), ...
    'VariableNames', {'frame', 'time_s', 'x_px', 'y_px', 'vx_px_s', ...
    'vy_px_s', 'speed_px_s', 'angle_deg', 'angular_velocity_deg_s', 'valid'});

if options.OutputFolder ~= ""
    if ~isfolder(options.OutputFolder)
        mkdir(options.OutputFolder);
    end
    writetable(results, fullfile(options.OutputFolder, "results.csv"));
    fig = plot_results(results, background, Visible="off");
    exportgraphics(fig, fullfile(options.OutputFolder, "results.png"), Resolution=150);
    close(fig);
end
end

function box = select_box(frame)
% Ask the user to drag a box around the particle.
fig = figure(Name="Drag a box around the nanomotor");
closeFigure = onCleanup(@() close(fig(isvalid(fig))));
imshow(frame);
box = getrect(fig);
if any(box(3:4) < 5)
    error("track_nanomotor:noSelection", "No box was drawn.");
end
end
