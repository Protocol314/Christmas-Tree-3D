function drawTopStar(ax, apexPt, starSize, starColor)
% DRAWTOPSTAR 꼭대기 3D 별 및 연결 스템 렌더링

    rOuter   = starSize * 0.72;
    rInner   = rOuter * 0.40;
    depthY   = rOuter * 0.30;
    centerZ  = apexPt(3) + rOuter * 0.72;
    centerPt = [apexPt(1), apexPt(2), centerZ];

    plot3(ax, [apexPt(1), centerPt(1)], [apexPt(2), centerPt(2)], [apexPt(3), centerZ - rInner], ...
        '-', 'Color', tree3d.colorUtils.brighten(starColor, 0.1), 'LineWidth', 2.8);

    angles = pi/2 + (0:9) * (2 * pi / 10);
    ringV  = zeros(10, 3);
    for k = 1:10
        if mod(k, 2) == 1
            r = rOuter;
        else
            r = rInner;
        end
        ringV(k, :) = [r * cos(angles(k)), 0, centerZ + r * sin(angles(k))];
    end

    V = [ringV; 0, +depthY, centerZ; 0, -depthY, centerZ];
    F = zeros(20, 3);
    for k = 1:10
        kNext        = mod(k, 10) + 1;
        F(k, :)      = [11, k, kNext];
        F(10 + k, :) = [12, kNext, k];
    end

    rotAng = deg2rad(25);
    Rz     = [cos(rotAng), -sin(rotAng), 0; sin(rotAng), cos(rotAng), 0; 0, 0, 1];
    Vrot   = (V - centerPt) * Rz.' + centerPt;

    patch(ax, ...
        'Vertices', Vrot, ...
        'Faces', F, ...
        'FaceColor', starColor, ...
        'EdgeColor', tree3d.colorUtils.brighten(starColor, 0.35), ...
        'LineWidth', 0.9, ...
        'FaceLighting', 'gouraud', ...
        'AmbientStrength', 0.65, ...
        'DiffuseStrength', 0.90, ...
        'SpecularStrength', 1.00, ...
        'SpecularExponent', 20);

    scatter3(ax, centerPt(1), centerPt(2), centerPt(3), ...
        260 * starSize, 'filled', 'MarkerFaceColor', tree3d.colorUtils.brighten(starColor, 0.3), ...
        'MarkerEdgeColor', 'none', 'MarkerFaceAlpha', 0.25);
    scatter3(ax, centerPt(1), centerPt(2), centerPt(3), ...
        48 * starSize, 'filled', 'MarkerFaceColor', [1, 1, 0.95], ...
        'MarkerEdgeColor', 'none', 'MarkerFaceAlpha', 0.90);
end
