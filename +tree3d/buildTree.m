function treeData = buildTree(p)
% BUILDTREE 노드-라인-노드 재귀 분리 구조로 3D 트리 데이터 및 digraph 생성

    rng(p.randomSeed, 'twister');

    H      = p.treeHeight;
    R      = p.baseRadius;
    trunkH = H * p.trunkRatio;
    crownH = H - trunkH;

    estNodes   = 25000;
    nodes      = zeros(estNodes, 3);
    nodeLevel  = zeros(estNodes, 1); % 0: 기둥/뿌리, 1..splitDepth: 가지 깊이
    nodeIsLeaf = false(estNodes, 1);
    edges      = zeros(estNodes, 2);
    edgeLevel  = zeros(estNodes, 1);
    nCount     = 0;
    eCount     = 0;

    function id = addNode(pt, lvl, isLeaf)
        nCount = nCount + 1;
        if nCount > size(nodes, 1)
            grow       = size(nodes, 1);
            nodes      = [nodes; zeros(grow, 3)];
            nodeLevel  = [nodeLevel; zeros(grow, 1)];
            nodeIsLeaf = [nodeIsLeaf; false(grow, 1)];
        end
        nodes(nCount, :)   = pt;
        nodeLevel(nCount)  = lvl;
        nodeIsLeaf(nCount) = isLeaf;
        id = nCount;
    end

    function addEdge(parentId, childId, lvl)
        eCount = eCount + 1;
        if eCount > size(edges, 1)
            grow      = size(edges, 1);
            edges     = [edges; zeros(grow, 2)];
            edgeLevel = [edgeLevel; zeros(grow, 1)];
        end
        edges(eCount, :)  = [parentId, childId];
        edgeLevel(eCount) = lvl;
    end

    % Level 0: 뿌리 및 기둥 중심축
    rootId = addNode([0, 0, 0], 0, false);

    numRoots = 5;
    rootLen  = R * 0.24;
    for rIdx = 1:numRoots
        ang  = (rIdx - 1) * (2 * pi / numRoots) + 0.25 * (rand - 0.5);
        rMid = [0.45 * rootLen * cos(ang), 0.45 * rootLen * sin(ang), trunkH * 0.16];
        rPt  = [rootLen * cos(ang), rootLen * sin(ang), 0.02];
        mId   = addNode(rMid, 0, false);
        tipId = addNode(rPt, 0, false);
        addEdge(rootId, mId, 0);
        addEdge(mId, tipId, 0);
    end

    nBaseSeg    = 3;
    prevSpineId = rootId;
    spineCoords = [0, 0, 0];
    for s = 1:nBaseSeg
        z   = trunkH * (s / nBaseSeg);
        cId = addNode([0, 0, z], 0, false);
        addEdge(prevSpineId, cId, 0);
        prevSpineId = cId;
        spineCoords = [spineCoords; 0, 0, z];
    end

    % Level 1..splitDepth: 층별 1차 가지 및 재귀 분기
    layerZ       = linspace(trunkH, H * 0.96, p.numLayers);
    whorlNodeIds = zeros(p.numLayers, 1);
    goldenAngle  = 2.399963229728653;
    droopRad     = deg2rad(p.droopAngleDeg);
    splitRad     = deg2rad(p.splitAngleDeg);

    for L = 1:p.numLayers
        z = layerZ(L);
        if L == 1
            whorlId = prevSpineId;
        else
            whorlId = addNode([0, 0, z], 0, false);
            addEdge(prevSpineId, whorlId, 0);
            prevSpineId = whorlId;
            spineCoords = [spineCoords; 0, 0, z];
        end
        whorlNodeIds(L) = whorlId;

        t           = (z - trunkH) / max(crownH, 0.1);
        layerRadius = R * ((1 - 0.92 * t)^0.88) + 0.14;
        nBranches   = max(3, round(p.branchesPerLayer * (1 - 0.45 * t)));
        phaseOffset = L * goldenAngle;

        for b = 1:nBranches
            az         = phaseOffset + (b - 1) * (2 * pi / nBranches) + 0.22 * (rand - 0.5);
            bLen       = layerRadius * (0.86 + 0.28 * rand);
            localDroop = droopRad * (1 - 1.15 * t) + deg2rad(5 * (rand - 0.5));
            dir1       = [cos(az) * cos(localDroop), sin(az) * cos(localDroop), -sin(localDroop)];
            dir1       = dir1 / norm(dir1);

            midPt = [0, 0, z] + (0.52 * bLen) * dir1;
            midId = addNode(midPt, 1, false);
            addEdge(whorlId, midId, 1);

            tipDir  = dir1 + [0, 0, 0.16 + 0.12 * t];
            tipDir  = tipDir / norm(tipDir);
            tipPt   = midPt + (0.48 * bLen) * tipDir;
            tipId   = addNode(tipPt, 1, p.splitDepth <= 1);
            addEdge(midId, tipId, 1);

            if p.splitDepth >= 2
                splitBranchRecursive(midId, midPt, dir1, bLen * p.lengthDecay * 0.85, 2, t);
                splitBranchRecursive(tipId, tipPt, tipDir, bLen * p.lengthDecay, 2, t);
            end
        end
    end

    apexId = addNode([0, 0, H], 0, false);
    addEdge(prevSpineId, apexId, 0);
    spineCoords = [spineCoords; 0, 0, H];

    function splitBranchRecursive(parentId, parentPt, parentDir, segLen, depth, heightT)
        if depth > p.splitDepth || segLen < 0.08
            return;
        end

        % 부모 방향 벡터 기준 3D 직교 기저
        d = parentDir / norm(parentDir);
        if abs(d(3)) < 0.92
            ref = [0, 0, 1];
        else
            ref = [1, 0, 0];
        end
        u = cross(d, ref); u = u / norm(u);
        v = cross(d, u);   v = v / norm(v);

        B       = p.branchFactor;
        basePhi = rand * 2 * pi;

        for k = 1:B
            if B == 2
                phi = (k - 1) * pi + 0.35 * (rand - 0.5);
            else
                phi = basePhi + (k - 1) * (2 * pi / B) + 0.25 * (rand - 0.5);
            end

            theta       = splitRad * (0.78 + 0.44 * rand);
            childDir    = cos(theta) * d + sin(theta) * (cos(phi) * u + sin(phi) * v);
            childDir(3) = childDir(3) + 0.08 * heightT - 0.06 * (1 - heightT) * sin(droopRad);
            childDir    = childDir / norm(childDir);

            childLen = segLen * (0.82 + 0.36 * rand);
            childPt  = parentPt + childLen * childDir;
            if childPt(3) < 0.15
                childPt(3) = 0.15 + 0.1 * rand;
            end

            childId = addNode(childPt, depth, depth == p.splitDepth);
            addEdge(parentId, childId, depth);

            if depth < p.splitDepth
                splitBranchRecursive(childId, childPt, childDir, childLen * p.lengthDecay, depth + 1, heightT);
            end
        end
    end

    nodes      = nodes(1:nCount, :);
    nodeLevel  = nodeLevel(1:nCount);
    nodeIsLeaf = nodeIsLeaf(1:nCount);
    edges      = edges(1:eCount, :);
    edgeLevel  = edgeLevel(1:eCount);

    % 외곽 가지 노드 기반 오너먼트 배치
    candIdx = find(nodeLevel >= max(1, p.splitDepth - 1) & nodes(:, 3) > trunkH * 0.95 & nodes(:, 3) < H * 0.95);
    if ~isempty(candIdx) && p.ornamentDensity > 0
        radDist         = hypot(nodes(candIdx, 1), nodes(candIdx, 2));
        zNorm           = (nodes(candIdx, 3) - trunkH) / max(crownH, 0.1);
        envRad          = R * ((1 - 0.92 * zNorm).^0.88) + 0.14;
        outerCandidates = candIdx(radDist >= 0.48 * envRad);
        if isempty(outerCandidates)
            outerCandidates = candIdx;
        end

        perm        = outerCandidates(randperm(numel(outerCandidates)));
        targetCount = round(12 + 78 * p.ornamentDensity);
        minSpacing  = max(0.32, 0.14 * R * (1.25 - 0.55 * p.ornamentDensity));

        hookTops   = zeros(targetCount, 3);
        ornCenters = zeros(targetCount, 3);
        ornRadii   = zeros(targetCount, 1);
        ornColorId = zeros(targetCount, 1);
        picked     = 0;

        for idx = 1:numel(perm)
            if picked >= targetCount
                break;
            end
            pt = nodes(perm(idx), :);
            if picked > 0 && any(vecnorm(ornCenters(1:picked, :) - pt, 2, 2) < minSpacing)
                continue;
            end
            picked   = picked + 1;
            radScale = (0.09 + 0.045 * rand) * (H / 9.0);
            hookTops(picked, :)   = pt;
            ornCenters(picked, :) = pt - [0, 0, radScale * 1.35];
            ornRadii(picked)      = radScale;
            ornColorId(picked)    = mod(picked - 1, 4) + 1;
        end

        hookTops   = hookTops(1:picked, :);
        ornCenters = ornCenters(1:picked, :);
        ornRadii   = ornRadii(1:picked);
        ornColorId = ornColorId(1:picked);
    else
        hookTops   = zeros(0, 3);
        ornCenters = zeros(0, 3);
        ornRadii   = zeros(0, 1);
        ornColorId = zeros(0, 1);
    end

    % 나선형 전구 가랜드 좌표
    tG         = linspace(0.04, 0.92, 135).';
    turns      = max(4, round(p.numLayers * 0.52));
    thetaG     = 2 * pi * turns * tG;
    rG         = (R * ((1 - 0.92 * tG).^0.88) + 0.18) .* (1.03 + 0.04 * sin(6 * thetaG));
    zG         = trunkH + tG * crownH;
    garlandPts = [rG .* cos(thetaG), rG .* sin(thetaG), zG];

    treeData.Nodes        = nodes;
    treeData.NodeLevel    = nodeLevel;
    treeData.NodeIsLeaf   = nodeIsLeaf;
    treeData.Edges        = edges;
    treeData.EdgeLevel    = edgeLevel;
    treeData.Graph        = digraph(edges(:, 1), edges(:, 2));
    treeData.SpineCoords  = spineCoords;
    treeData.WhorlNodeIds = whorlNodeIds;
    treeData.Apex         = [0, 0, H];
    treeData.TrunkHeight  = trunkH;
    treeData.Ornaments    = struct( ...
        'HookTops', hookTops, ...
        'Centers',  ornCenters, ...
        'Radii',    ornRadii, ...
        'ColorId',  ornColorId);
    treeData.GarlandPts   = garlandPts;
end
