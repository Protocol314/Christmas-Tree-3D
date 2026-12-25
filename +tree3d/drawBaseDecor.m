function drawBaseDecor(ax, baseR, p)
% DRAWBASEDECOR 눈 바닥 및 하단 선물 상자 렌더링

    drawSnowBase(ax, baseR * 1.28);

    boxSpecs = [
        0.48 * baseR,  0.22 * baseR, 0.42, 0.42, 0.38,  0.35;
       -0.44 * baseR,  0.32 * baseR, 0.50, 0.36, 0.34, -0.45;
       -0.28 * baseR, -0.46 * baseR, 0.38, 0.38, 0.46,  0.80;
        0.34 * baseR, -0.40 * baseR, 0.46, 0.40, 0.32, -0.25
    ];
    boxColors = [
        p.ornamentAccent;
        tree3d.colorUtils.shiftHue(p.ornamentAccent, 0.55);
        p.starColor * 0.85;
        tree3d.colorUtils.brighten(p.foliageColor, 0.25)
    ];

    for k = 1:size(boxSpecs, 1)
        drawSingleGiftBox(ax, [boxSpecs(k, 1), boxSpecs(k, 2), 0.01], ...
            boxSpecs(k, 3:5), boxSpecs(k, 6), boxColors(k, :), p.starColor);
    end
end

function drawSnowBase(ax, radius)
    theta    = linspace(0, 2 * pi, 48);
    r        = linspace(0, radius, 12);
    [TH, RR] = meshgrid(theta, r);
    X        = RR .* cos(TH);
    Y        = RR .* sin(TH);
    Z        = 0.08 * exp(-(RR / (radius * 0.65)).^2) - 0.04;

    surf(ax, X, Y, Z, ...
        'FaceColor', [0.88, 0.93, 0.99], ...
        'EdgeColor', 'none', ...
        'FaceAlpha', 0.90, ...
        'FaceLighting', 'gouraud', ...
        'AmbientStrength', 0.55, ...
        'DiffuseStrength', 0.70, ...
        'SpecularStrength', 0.30);
end

function drawSingleGiftBox(ax, baseCenter, sz, yaw, boxColor, ribbonColor)
    wx = sz(1) / 2;
    wy = sz(2) / 2;
    wz = sz(3);

    V = [
        -wx, -wy, 0;
         wx, -wy, 0;
         wx,  wy, 0;
        -wx,  wy, 0;
        -wx, -wy, wz;
         wx, -wy, wz;
         wx,  wy, wz;
        -wx,  wy, wz
    ];
    F = [
        1, 2, 3, 4;
        5, 6, 7, 8;
        1, 2, 6, 5;
        2, 3, 7, 6;
        3, 4, 8, 7;
        4, 1, 5, 8
    ];
    Rz   = [cos(yaw), -sin(yaw), 0; sin(yaw), cos(yaw), 0; 0, 0, 1];
    Vrot = V * Rz.' + baseCenter;

    patch(ax, ...
        'Vertices', Vrot, ...
        'Faces', F, ...
        'FaceColor', boxColor, ...
        'EdgeColor', boxColor * 0.65, ...
        'LineWidth', 0.6, ...
        'FaceLighting', 'gouraud', ...
        'SpecularStrength', 0.35);

    r1 = [-wx, 0, wz + 0.01; wx, 0, wz + 0.01] * Rz.' + baseCenter;
    r2 = [0, -wy, wz + 0.01; 0, wy, wz + 0.01] * Rz.' + baseCenter;
    plot3(ax, r1(:, 1), r1(:, 2), r1(:, 3), '-', 'Color', ribbonColor, 'LineWidth', 2.6);
    plot3(ax, r2(:, 1), r2(:, 2), r2(:, 3), '-', 'Color', ribbonColor, 'LineWidth', 2.6);
end
