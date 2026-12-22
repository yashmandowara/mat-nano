%RUN_DEMO Track both demo clips and save the results in results/.
% Uses imregtform for rotation, so only the Image Processing Toolbox is needed.

root = fileparts(fileparts(mfilename("fullpath")));
addpath(root, fullfile(root, "examples"));
resultsFolder = fullfile(root, "results");
if ~isfolder(resultsFolder)
    mkdir(resultsFolder);
end

% A real microscope clip of a round Janus particle. Rotation is skipped
% because the outline of a round particle does not show it.
janus = track_nanomotor(fullfile(root, "data", "janus_particle.avi"), ...
    InitialBox=[311 411 80 80], RotationMethod="none", ...
    OutputFolder=fullfile(resultsFolder, "janus"));

% A generated clip of a rotating rod, with a known answer.
rodFile = fullfile(resultsFolder, "rotating_rod.avi");
truth = generate_rod_clip(rodFile);
rod = track_nanomotor(rodFile, InitialBox=[125 195 90 90], ...
    RotationMethod="imregtform", OutputFolder=fullfile(resultsFolder, "rod"));

fprintf("Janus particle: tracked in %d of %d frames\n", sum(janus.valid), height(janus));
fprintf("Rotating rod: final angle %.1f deg (true value %.1f)\n", ...
    rod.angle_deg(end), truth.angle_deg(end));
