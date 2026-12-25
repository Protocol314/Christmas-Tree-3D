classdef colorUtils
% COLORUTILS RGB 색상 밝기 보정 및 색상환 회전

    methods (Static)
        function cOut = brighten(cIn, amount)
            cOut = min(1, max(0, cIn + amount * (1 - cIn)));
        end

        function cOut = shiftHue(cIn, deltaHue)
            hsv    = rgb2hsv(cIn);
            hsv(1) = mod(hsv(1) + deltaHue, 1);
            hsv(2) = min(1, max(0.45, hsv(2)));
            hsv(3) = min(1, max(0.55, hsv(3)));
            cOut   = hsv2rgb(hsv);
        end
    end
end
