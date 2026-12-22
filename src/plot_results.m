function fig = plot_results(results, background, options)
%PLOT_RESULTS Plot the path, speed and rotation from TRACK_NANOMOTOR.
%   FIG = PLOT_RESULTS(RESULTS, BACKGROUND) draws the path over BACKGROUND,
%   which is usually a frame of the video.

arguments
    results table
    background
    options.Visible (1,1) string = "on"
end

fig = figure(Visible=options.Visible, Position=[100 100 1100 480], Color="w");
layout = tiledlayout(fig, 2, 2, TileSpacing="compact");

ax = nexttile(layout, 1, [2 1]);
imshow(background, Parent=ax);
hold(ax, "on");
plot(ax, results.x_px, results.y_px, "g-", LineWidth=1.5);
title(ax, "Path");

hasRotation = any(~isnan(results.angle_deg));
if hasRotation
    ax = nexttile(layout, 2);
else
    ax = nexttile(layout, 2, [2 1]);
end
plot(ax, results.time_s, results.speed_px_s);
grid(ax, "on");
ylabel(ax, "Speed (px/s)");

if hasRotation
    ax = nexttile(layout, 4);
    plot(ax, results.time_s, results.angle_deg);
    grid(ax, "on");
    ylabel(ax, "Rotation (deg)");
end
xlabel(ax, "Time (s)");
end
