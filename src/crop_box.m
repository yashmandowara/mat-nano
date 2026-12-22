function crop = crop_box(image, box)
%CROP_BOX Crop [x y width height] from an image at a fixed output size.
%   Parts of the box outside the image repeat the nearest edge pixel, so
%   crops from different frames can always be compared.

rows = min(max(box(2) + (0:box(4)-1), 1), size(image, 1));
cols = min(max(box(1) + (0:box(3)-1), 1), size(image, 2));
crop = image(rows, cols);
end
