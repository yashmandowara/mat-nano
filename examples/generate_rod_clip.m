function truth = generate_rod_clip(videoFile)
%GENERATE_ROD_CLIP Make a test video of a rotating rod with a known answer.
%   TRUTH = GENERATE_ROD_CLIP(VIDEOFILE) writes a 10 s AVI and returns a table
%   with the true x_px, y_px and angle_deg of the rod in each frame. The rod
%   turns anticlockwise for 4 s, stops for 1 s, then turns back. Three frames
%   are fully white, like a lamp flash.

arguments
    videoFile (1,1) string
end

width = 640;
height = 480;
frameRate = 30;
turnRate = 90;                  % deg/s
nFrames = 10 * frameRate;
whiteFrames = 201:203;

time = (0:nFrames-1)' / frameRate;
x = 170 + 30 * time;
y = 240 + 80 * sin(2*pi*time/10);
angle = turnRate * (min(time, 4) - max(time - 5, 0));

[cols, rows] = meshgrid(1:width, 1:height);
background = 1 - 0.12 * (((cols - 320)/400).^2 + ((rows - 240)/300).^2);
colour = reshape([215 160 95], 1, 1, 3);
random = RandStream("twister", Seed=1);

writer = VideoWriter(videoFile, "Motion JPEG AVI");
writer.FrameRate = frameRate;
writer.Quality = 95;
open(writer);
closeWriter = onCleanup(@() close(writer));

for k = 1:nFrames
    % Coordinates along and across the rod, whose head is a wider disc.
    dx = cols - x(k);
    dy = rows - y(k);
    along = dx * cosd(angle(k)) - dy * sind(angle(k));
    across = dx * sind(angle(k)) + dy * cosd(angle(k));
    body = hypot(max(abs(along) - 20, 0), across) - 3.5;
    head = hypot(along - 20, across) - 6;
    rod = min(max(0.5 - min(body, head) / 2, 0), 1);

    frame = colour .* background .* (1 - 0.6 * rod);
    frame = frame + 2 * randn(random, height, width, 3);
    if ismember(k, whiteFrames)
        frame(:) = 255;
    end
    writeVideo(writer, uint8(frame));
end

truth = table(x, y, angle, 'VariableNames', {'x_px', 'y_px', 'angle_deg'});
end
