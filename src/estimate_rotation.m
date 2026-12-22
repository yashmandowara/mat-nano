function angle = estimate_rotation(referenceMask, mask, method)
%ESTIMATE_ROTATION Signed rotation between two masks of the same particle.
%   ANGLE = ESTIMATE_ROTATION(REFERENCEMASK, MASK, METHOD) returns the angle in
%   degrees that turns REFERENCEMASK into MASK, anticlockwise positive as seen
%   on screen. METHOD is "iat" (ECC alignment from the Image Alignment
%   Toolbox) or "imregtform" (Image Processing Toolbox).

reference = 255 * imgaussfilt(double(referenceMask), 1);
current = 255 * imgaussfilt(double(mask), 1);

switch method
    case "iat"
        par = struct('transform', 'euclidean', 'levels', 2, 'iterations', 15);
        % The IAT warp maps reference coordinates to current coordinates.
        warp = iat_ecc(current, reference, par);
        direction = warp(1:2, 1)';
    case "imregtform"
        [optimizer, metric] = imregconfig("monomodal");
        optimizer.MaximumIterations = 200;
        tform = imregtform(reference, current, "rigid", optimizer, metric, ...
            PyramidLevels=2);
        direction = transformPointsForward(tform, [1 0]) - ...
            transformPointsForward(tform, [0 0]);
    otherwise
        error("estimate_rotation:unknownMethod", "Unknown method ""%s"".", method);
end

% atan2d keeps the direction of rotation, which acos would lose. The minus
% sign is needed because image y coordinates increase downwards.
angle = -atan2d(direction(2), direction(1));
end
