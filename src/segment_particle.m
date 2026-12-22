function [mask, centroid] = segment_particle(gray, sensitivity)
%SEGMENT_PARTICLE Find the largest particle in a grayscale image.
%   [MASK, CENTROID] = SEGMENT_PARTICLE(GRAY, SENSITIVITY) returns a logical
%   mask of the largest connected object and its [x y] centroid in pixels.
%   Both bright and dark regions count, because a nanomotor often has a dark
%   body with a bright edge. CENTROID is empty if nothing is found.

bright = imbinarize(gray, "adaptive", Sensitivity=sensitivity);
dark = imbinarize(imcomplement(gray), "adaptive", Sensitivity=sensitivity);
mask = imfill(bright | dark, "holes");
mask = bwareafilt(mask, 1, 4);

centroid = [];
if any(mask, "all")
    stats = regionprops(mask, "Centroid");
    centroid = stats.Centroid;
end
end
