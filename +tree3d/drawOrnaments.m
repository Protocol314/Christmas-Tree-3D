function drawOrnaments(ax, centers, radii, colorIds, palette)
% DRAWORNAMENTS 오너먼트 구슬을 단일 병합 patch 렌더링

    [sx, sy, sz] = sphere(10);
    fvBase       = surf2patch(sx, sy, sz, 'triangles');
    baseV        = fvBase.vertices;
    baseF        = fvBase.faces;
    nV           = size(baseV, 1);
    nF           = size(baseF, 1);

    nO   = size(centers, 1);
    allV = zeros(nO * nV, 3);
    allF = zeros(nO * nF, 3);
    allC = zeros(nO * nV, 3);

    for k = 1:nO
        vStart = (k - 1) * nV + 1;
        vEnd   = k * nV;
        fStart = (k - 1) * nF + 1;
        fEnd   = k * nF;

        allV(vStart:vEnd, :) = baseV * radii(k) + centers(k, :);
        allF(fStart:fEnd, :) = baseF + (vStart - 1);
        allC(vStart:vEnd, :) = repmat(palette(colorIds(k), :), nV, 1);
    end

    patch(ax, ...
        'Vertices', allV, ...
        'Faces', allF, ...
        'FaceVertexCData', allC, ...
        'FaceColor', 'interp', ...
        'EdgeColor', 'none', ...
        'FaceLighting', 'gouraud', ...
        'AmbientStrength', 0.40, ...
        'DiffuseStrength', 0.80, ...
        'SpecularStrength', 0.95, ...
        'SpecularExponent', 28);
end
