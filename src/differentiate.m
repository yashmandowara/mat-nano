function rate = differentiate(values, frameRate)
%DIFFERENTIATE Time derivative of each column of regularly sampled values.
%   RATE = DIFFERENTIATE(VALUES, FRAMERATE) uses a five-point central
%   difference, falling back to simpler differences within two samples of an
%   end. A NaN sample gives NaN in every rate that depends on it.

n = size(values, 1);
rate = nan(size(values));
if n < 2
    return
end

rate(1, :) = values(2, :) - values(1, :);
rate(n, :) = values(n, :) - values(n-1, :);
for k = 2:n-1
    if k > 2 && k < n - 1
        rate(k, :) = (values(k-2, :) - 8*values(k-1, :) ...
            + 8*values(k+1, :) - values(k+2, :)) / 12;
    else
        rate(k, :) = (values(k+1, :) - values(k-1, :)) / 2;
    end
end
rate = rate * frameRate;
end
