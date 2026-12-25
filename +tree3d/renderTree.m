function renderTree(ax, td, p)
% RENDERTREE 트리 구조체를 3D 축에 렌더링

    cla(ax);
    hold(ax, 'on');
    ax.Color                        = p.bgColor;
    ax.Parent.BackgroundColor       = p.bgColor;
    ax.Parent.Parent.BackgroundColor = p.bgColor;

    H = p.treeHeight;
    R = p.baseRadius;

    if p.showBaseDecor
        tree3d.drawBaseDecor(ax, R, p);
    end

    if p.showTrunkMesh
        tree3d.drawTrunk(ax, H * 0.94, R * 0.105, 0.035, p.trunkColor);
    end

    drawEdgesByLevel(ax, td.Nodes, td.Edges, td.EdgeLevel == 0, p.trunkColor, 3.6);

    maxLvl = max(1, p.splitDepth);
    for lvl = 1:maxLvl
        mask = (td.EdgeLevel == lvl);
        if ~any(mask)
            continue;
        end
        alpha = (lvl - 1) / max(1, maxLvl - 1);
        c     = (1 - alpha) * p.foliageColor + alpha * p.tipColor;
        lw    = max(0.85, 2.7 - 0.58 * (lvl - 1));
        drawEdgesByLevel(ax, td.Nodes, td.Edges, mask, c, lw);
    end

    if p.showNodes
        m0 = (td.NodeLevel == 0);
        scatter3(ax, td.Nodes(m0, 1), td.Nodes(m0, 2), td.Nodes(m0, 3), ...
            p.nodeMarkerSize * 1.4, 'filled', ...
            'MarkerFaceColor', tree3d.colorUtils.brighten(p.trunkColor, 0.25), ...
            'MarkerEdgeColor', [0.15, 0.10, 0.06], 'LineWidth', 0.4);

        for lvl = 1:maxLvl
            m = (td.NodeLevel == lvl);
            if ~any(m)
                continue;
            end
            alpha = (lvl - 1) / max(1, maxLvl - 1);
            c     = tree3d.colorUtils.brighten((1 - alpha) * p.foliageColor + alpha * p.tipColor, 0.18);
            sz    = max(4, p.nodeMarkerSize * (1.0 - 0.16 * (lvl - 1)));
            scatter3(ax, td.Nodes(m, 1), td.Nodes(m, 2), td.Nodes(m, 3), ...
                sz, 'filled', 'MarkerFaceColor', c, 'MarkerEdgeColor', 'none', 'MarkerFaceAlpha', 0.85);
        end
    end

    if p.showGarland && ~isempty(td.GarlandPts)
        gp             = td.GarlandPts;
        garlandLineCol = 0.65 * p.garlandColor + 0.35 * p.bgColor;
        plot3(ax, gp(:, 1), gp(:, 2), gp(:, 3), '-', 'Color', garlandLineCol, 'LineWidth', 1.3);

        bulbIdx = 1:3:size(gp, 1);
        scatter3(ax, gp(bulbIdx, 1), gp(bulbIdx, 2), gp(bulbIdx, 3), ...
            72, 'filled', 'MarkerFaceColor', p.garlandColor, 'MarkerEdgeColor', 'none', 'MarkerFaceAlpha', 0.28);
        scatter3(ax, gp(bulbIdx, 1), gp(bulbIdx, 2), gp(bulbIdx, 3), ...
            18, 'filled', 'MarkerFaceColor', [1.0, 0.99, 0.92], 'MarkerEdgeColor', 'none', 'MarkerFaceAlpha', 0.98);
    end

    orn = td.Ornaments;
    if ~isempty(orn.Centers)
        nO = size(orn.Centers, 1);
        hx = [orn.HookTops(:, 1), orn.Centers(:, 1), nan(nO, 1)].';
        hy = [orn.HookTops(:, 2), orn.Centers(:, 2), nan(nO, 1)].';
        hz = [orn.HookTops(:, 3), orn.Centers(:, 3), nan(nO, 1)].';
        plot3(ax, hx(:), hy(:), hz(:), '-', 'Color', [0.85, 0.78, 0.48], 'LineWidth', 1.0);

        ornPalette = [
            p.ornamentAccent;
            p.starColor;
            [0.92, 0.95, 1.00];
            tree3d.colorUtils.shiftHue(p.ornamentAccent, 0.38)
        ];
        tree3d.drawOrnaments(ax, orn.Centers, orn.Radii, orn.ColorId, ornPalette);
    end

    tree3d.drawTopStar(ax, td.Apex, p.starSize, p.starColor);

    if p.showSnow
        rng(p.randomSeed + 777, 'twister');
        nSnow = 180;
        sR    = R * 1.65 * sqrt(rand(nSnow, 1));
        sAng  = 2 * pi * rand(nSnow, 1);
        sZ    = (H + p.starSize * 1.4) * rand(nSnow, 1);
        sSz   = 6 + 18 * rand(nSnow, 1);
        scatter3(ax, sR .* cos(sAng), sR .* sin(sAng), sZ, ...
            sSz, 'filled', 'MarkerFaceColor', [0.90, 0.96, 1.0], 'MarkerEdgeColor', 'none', 'MarkerFaceAlpha', 0.45);
    end

    light(ax, 'Position', [R * 2.5, -R * 2.0, H * 1.5], 'Style', 'infinite', 'Color', [1.0, 0.97, 0.90]);
    light(ax, 'Position', [-R * 2.2, R * 2.2, H * 0.7], 'Style', 'infinite', 'Color', [0.55, 0.70, 1.0]);
    lighting(ax, 'gouraud');

    axis(ax, 'equal');
    limXY = max(R * 1.45, 2.5);
    xlim(ax, [-limXY, limXY]);
    ylim(ax, [-limXY, limXY]);
    zlim(ax, [-0.15, H + p.starSize * 1.75]);
    grid(ax, 'on');
    box(ax, 'off');
    xlabel(ax, 'X (m)');
    ylabel(ax, 'Y (m)');
    zlabel(ax, 'Z (m)');
    title(ax, '3D Node-Line-Node Christmas Tree', 'Color', [0.94, 0.96, 1.0], 'FontSize', 14);

    hold(ax, 'off');
end

function drawEdgesByLevel(ax, nodes, edges, mask, rgbColor, lineWidth)
    if ~any(mask)
        return;
    end
    eSub = edges(mask, :);
    p1   = nodes(eSub(:, 1), :);
    p2   = nodes(eSub(:, 2), :);
    nSeg = size(p1, 1);

    X = [p1(:, 1), p2(:, 1), nan(nSeg, 1)].';
    Y = [p1(:, 2), p2(:, 2), nan(nSeg, 1)].';
    Z = [p1(:, 3), p2(:, 3), nan(nSeg, 1)].';

    plot3(ax, X(:), Y(:), Z(:), '-', 'Color', rgbColor, 'LineWidth', lineWidth);
end
