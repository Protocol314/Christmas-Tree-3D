function drawTrunk(ax, trunkTopZ, rBottom, rTop, trunkColor)
% DRAWTRUNK 테이퍼 원뿔형 3D 나무기둥 렌더링

    zVec    = linspace(0, trunkTopZ, 18).';
    theta   = linspace(0, 2 * pi, 16);
    [TH, Z] = meshgrid(theta, zVec);

    t          = Z / max(trunkTopZ, 0.1);
    rProfile   = rBottom * (1 - t).^0.85 + rTop;
    barkRipple = 1 + 0.06 * sin(5 * TH + 2 * t);
    X          = rProfile .* barkRipple .* cos(TH);
    Y          = rProfile .* barkRipple .* sin(TH);

    surf(ax, X, Y, Z, ...
        'FaceColor', trunkColor, ...
        'EdgeColor', 'none', ...
        'FaceLighting', 'gouraud', ...
        'AmbientStrength', 0.45, ...
        'DiffuseStrength', 0.75, ...
        'SpecularStrength', 0.15);
end
