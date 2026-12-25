function varargout = christmas_tree_3d(userParams)
% CHRISTMAS_TREE_3D 노드-라인-노드 트리 분리 구조 3D 크리스마스트리

    params = tree3d.defaultParams();
    if nargin >= 1 && isstruct(userParams)
        if isfield(userParams, 'colorPreset')
            pal = tree3d.colorPalette(userParams.colorPreset);
            palFields = fieldnames(pal);
            for k = 1:numel(palFields)
                params.(palFields{k}) = pal.(palFields{k});
            end
        end
        fNames = fieldnames(userParams);
        for k = 1:numel(fNames)
            if isfield(params, fNames{k})
                params.(fNames{k}) = userParams.(fNames{k});
            end
        end
    end

    state.params     = params;
    state.treeData   = struct();
    state.rotTimer   = [];
    state.isRotating = false;
    state.ui         = struct();

    fig = uifigure( ...
        'Name', '3D Christmas Tree', ...
        'Position', [80, 60, 1280, 800], ...
        'Color', [0.06, 0.08, 0.12], ...
        'CloseRequestFcn', @onCloseFigure);

    mainGrid = uigridlayout(fig, [1, 2]);
    mainGrid.ColumnWidth     = {'1x', 350};
    mainGrid.RowHeight       = {'1x'};
    mainGrid.Padding         = [10, 10, 10, 10];
    mainGrid.ColumnSpacing   = 12;
    mainGrid.BackgroundColor = [0.06, 0.08, 0.12];

    % 3D 뷰포트
    viewPanel = uipanel(mainGrid, ...
        'BorderType', 'none', ...
        'BackgroundColor', [0.04, 0.06, 0.10]);
    viewGrid = uigridlayout(viewPanel, [2, 1]);
    viewGrid.RowHeight       = {'1x', 30};
    viewGrid.Padding         = [4, 4, 4, 4];
    viewGrid.BackgroundColor = [0.04, 0.06, 0.10];

    ax = uiaxes(viewGrid);
    ax.BackgroundColor = [0.04, 0.06, 0.11];
    ax.Color           = [0.04, 0.06, 0.11];
    ax.XColor          = [0.45, 0.55, 0.70];
    ax.YColor          = [0.45, 0.55, 0.70];
    ax.ZColor          = [0.45, 0.55, 0.70];
    ax.GridColor       = [0.22, 0.28, 0.40];
    ax.GridAlpha       = 0.25;
    view(ax, 38, 18);
    enableDefaultInteractivity(ax);

    state.ui.statusLabel = uilabel(viewGrid, ...
        'Text', '트리 생성 준비 중...', ...
        'FontColor', [0.78, 0.86, 0.96], ...
        'FontSize', 12, ...
        'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left');

    % 파라미터 및 색상 제어 패널
    ctrlPanel = uipanel(mainGrid, ...
        'Title', '트리 구조 파라미터 및 색상 설정', ...
        'ForegroundColor', [0.92, 0.95, 1.0], ...
        'BackgroundColor', [0.10, 0.13, 0.19], ...
        'FontWeight', 'bold', ...
        'FontSize', 13);

    ctrlGrid = uigridlayout(ctrlPanel, [31, 2]);
    ctrlGrid.ColumnWidth     = {'1x', 110};
    ctrlGrid.RowHeight       = repmat({32}, 1, 31);
    ctrlGrid.RowSpacing      = 5;
    ctrlGrid.ColumnSpacing   = 8;
    ctrlGrid.Padding         = [10, 10, 14, 10];
    ctrlGrid.Scrollable      = 'on';
    ctrlGrid.BackgroundColor = [0.10, 0.13, 0.19];

    row = 1;

    addSectionHeader(ctrlGrid, row, '색상 테마 및 개별 컬러'); row = row + 1;

    addLabel(ctrlGrid, row, '색상 프리셋');
    state.ui.presetDrop = uidropdown(ctrlGrid, ...
        'Items', {'Classic Christmas', 'Winter Frost', 'Cyber Neon', 'Warm Nordic', 'Sakura Pink'}, ...
        'Value', params.colorPreset, ...
        'ValueChangedFcn', @onPresetChanged);
    state.ui.presetDrop.Layout.Row    = row;
    state.ui.presetDrop.Layout.Column = 2;
    row = row + 1;

    state.ui.foliagePicker  = addColorRow(ctrlGrid, row, '트리 잎 기본색', params.foliageColor, 'foliageColor'); row = row + 1;
    state.ui.tipPicker      = addColorRow(ctrlGrid, row, '가지 끝(노드)색', params.tipColor, 'tipColor'); row = row + 1;
    state.ui.trunkPicker    = addColorRow(ctrlGrid, row, '나무 기둥색', params.trunkColor, 'trunkColor'); row = row + 1;
    state.ui.starPicker     = addColorRow(ctrlGrid, row, '꼭대기 별색', params.starColor, 'starColor'); row = row + 1;
    state.ui.ornamentPicker = addColorRow(ctrlGrid, row, '오너먼트 강조색', params.ornamentAccent, 'ornamentAccent'); row = row + 1;

    addSectionHeader(ctrlGrid, row, '노드-라인-노드 트리 분리 구조'); row = row + 1;

    [state.ui.sHeight, state.ui.lHeight] = addSliderRow(ctrlGrid, row, '트리 높이 (m)', [4, 14], params.treeHeight, 'treeHeight', '%.1f'); row = row + 1;
    [state.ui.sRadius, state.ui.lRadius] = addSliderRow(ctrlGrid, row, '하단 반경 (m)', [1.5, 6.0], params.baseRadius, 'baseRadius', '%.2f'); row = row + 1;
    [state.ui.sTrunkR, state.ui.lTrunkR] = addSliderRow(ctrlGrid, row, '기둥 높이 비율', [0.08, 0.35], params.trunkRatio, 'trunkRatio', '%.2f'); row = row + 1;
    [state.ui.sLayers, state.ui.lLayers] = addSliderRow(ctrlGrid, row, '가지 층 수', [5, 16], params.numLayers, 'numLayers', '%d', true); row = row + 1;
    [state.ui.sBrPerL, state.ui.lBrPerL] = addSliderRow(ctrlGrid, row, '층당 1차 가지', [4, 10], params.branchesPerLayer, 'branchesPerLayer', '%d', true); row = row + 1;
    [state.ui.sDepth,  state.ui.lDepth]  = addSliderRow(ctrlGrid, row, '분리 깊이 (Depth)', [2, 4], params.splitDepth, 'splitDepth', '%d', true); row = row + 1;
    [state.ui.sFactor, state.ui.lFactor] = addSliderRow(ctrlGrid, row, '분기 수 (Split)', [2, 3], params.branchFactor, 'branchFactor', '%d', true); row = row + 1;
    [state.ui.sAngle,  state.ui.lAngle]  = addSliderRow(ctrlGrid, row, '분기 각도 (°)', [15, 60], params.splitAngleDeg, 'splitAngleDeg', '%.0f°'); row = row + 1;
    [state.ui.sDroop,  state.ui.lDroop]  = addSliderRow(ctrlGrid, row, '가지 처짐 (°)', [-15, 45], params.droopAngleDeg, 'droopAngleDeg', '%.0f°'); row = row + 1;
    [state.ui.sDecay,  state.ui.lDecay]  = addSliderRow(ctrlGrid, row, '길이 감쇠율', [0.40, 0.80], params.lengthDecay, 'lengthDecay', '%.2f'); row = row + 1;

    addSectionHeader(ctrlGrid, row, '장식 / 별 / 노드 시각화'); row = row + 1;

    [state.ui.sOrnDens, state.ui.lOrnDens] = addSliderRow(ctrlGrid, row, '오너먼트 밀도', [0, 1], params.ornamentDensity, 'ornamentDensity', '%.2f'); row = row + 1;
    [state.ui.sStarSz,  state.ui.lStarSz]  = addSliderRow(ctrlGrid, row, '꼭대기 별 크기', [0.3, 1.8], params.starSize, 'starSize', '%.2f'); row = row + 1;
    [state.ui.sNodeSz,  state.ui.lNodeSz]  = addSliderRow(ctrlGrid, row, '노드 마커 크기', [4, 40], params.nodeMarkerSize, 'nodeMarkerSize', '%.0f'); row = row + 1;

    state.ui.cbShowNodes = addCheckRow(ctrlGrid, row, '트리 노드(점) 표시', params.showNodes, 'showNodes'); row = row + 1;
    state.ui.cbShowTrunk = addCheckRow(ctrlGrid, row, '3D 입체 기둥 셰이딩', params.showTrunkMesh, 'showTrunkMesh'); row = row + 1;
    state.ui.cbGarland   = addCheckRow(ctrlGrid, row, '나선형 전구 가랜드', params.showGarland, 'showGarland'); row = row + 1;
    state.ui.cbGifts     = addCheckRow(ctrlGrid, row, '선물 상자 & 눈 바닥', params.showBaseDecor, 'showBaseDecor'); row = row + 1;
    state.ui.cbSnow      = addCheckRow(ctrlGrid, row, '눈송이 파티클 표시', params.showSnow, 'showSnow'); row = row + 1;

    addSectionHeader(ctrlGrid, row, '동작 제어'); row = row + 1;

    btnSeed = uibutton(ctrlGrid, ...
        'Text', '랜덤 시드 변경', ...
        'BackgroundColor', [0.18, 0.34, 0.56], ...
        'FontColor', [1, 1, 1], ...
        'FontWeight', 'bold', ...
        'ButtonPushedFcn', @onNewSeed);
    btnSeed.Layout.Row    = row;
    btnSeed.Layout.Column = [1, 2];
    row = row + 1;

    state.ui.btnRotate = uibutton(ctrlGrid, ...
        'Text', '360° 자동 회전 시작', ...
        'BackgroundColor', [0.16, 0.48, 0.36], ...
        'FontColor', [1, 1, 1], ...
        'FontWeight', 'bold', ...
        'ButtonPushedFcn', @onToggleRotate);
    state.ui.btnRotate.Layout.Row    = row;
    state.ui.btnRotate.Layout.Column = [1, 2];
    row = row + 1;

    btnReset = uibutton(ctrlGrid, ...
        'Text', '파라미터 초기화', ...
        'BackgroundColor', [0.36, 0.22, 0.24], ...
        'FontColor', [1, 1, 1], ...
        'FontWeight', 'bold', ...
        'ButtonPushedFcn', @onResetParams);
    btnReset.Layout.Row    = row;
    btnReset.Layout.Column = [1, 2];

    rebuildAndRender(true);

    if nargout > 0
        varargout{1} = state.treeData;
    end

    %% UI 헬퍼 및 콜백
    function addSectionHeader(grid, r, titleText)
        lbl = uilabel(grid, ...
            'Text', ['■  ', titleText], ...
            'FontColor', [0.98, 0.84, 0.42], ...
            'FontWeight', 'bold', ...
            'FontSize', 12);
        lbl.Layout.Row    = r;
        lbl.Layout.Column = [1, 2];
    end

    function lbl = addLabel(grid, r, txt)
        lbl = uilabel(grid, ...
            'Text', txt, ...
            'FontColor', [0.88, 0.91, 0.96], ...
            'FontSize', 11);
        lbl.Layout.Row    = r;
        lbl.Layout.Column = 1;
    end

    function [sld, valLbl] = addSliderRow(grid, r, labelText, limits, initVal, fieldName, fmtStr, isInt)
        if nargin < 8
            isInt = false;
        end
        subGrid = uigridlayout(grid, [1, 2]);
        subGrid.Layout.Row      = r;
        subGrid.Layout.Column   = [1, 2];
        subGrid.ColumnWidth     = {118, '1x'};
        subGrid.Padding         = [0, 0, 0, 0];
        subGrid.ColumnSpacing   = 6;
        subGrid.BackgroundColor = [0.10, 0.13, 0.19];

        valLbl = uilabel(subGrid, ...
            'Text', sprintf('%s: %s', labelText, sprintf(fmtStr, initVal)), ...
            'FontColor', [0.88, 0.91, 0.96], ...
            'FontSize', 10.5);
        valLbl.Layout.Row    = 1;
        valLbl.Layout.Column = 1;

        sld = uislider(subGrid, ...
            'Limits', limits, ...
            'Value', initVal, ...
            'MajorTicks', [], ...
            'MinorTicks', [], ...
            'ValueChangingFcn', @(~, evt) onSliderChanging(valLbl, labelText, fmtStr, evt.Value, isInt), ...
            'ValueChangedFcn', @(src, evt) onSliderChanged(src, valLbl, labelText, fmtStr, fieldName, evt.Value, isInt));
        sld.Layout.Row    = 1;
        sld.Layout.Column = 2;
    end

    function onSliderChanging(valLbl, labelText, fmtStr, rawVal, isInt)
        if isInt
            v = round(rawVal);
        else
            v = rawVal;
        end
        valLbl.Text = sprintf('%s: %s', labelText, sprintf(fmtStr, v));
    end

    function onSliderChanged(src, valLbl, labelText, fmtStr, fieldName, rawVal, isInt)
        if isInt
            v = round(rawVal);
            src.Value = v;
        else
            v = rawVal;
        end
        valLbl.Text = sprintf('%s: %s', labelText, sprintf(fmtStr, v));
        state.params.(fieldName) = v;
        rebuildAndRender(false);
    end

    function picker = addColorRow(grid, r, labelText, initColor, fieldName)
        addLabel(grid, r, labelText);
        if exist('uicolorpicker', 'file') || exist('uicolorpicker', 'builtin')
            picker = uicolorpicker(grid, ...
                'Value', initColor, ...
                'ValueChangedFcn', @(~, evt) onColorChanged(fieldName, evt.Value));
        else
            picker = uibutton(grid, ...
                'Text', '', ...
                'BackgroundColor', initColor, ...
                'ButtonPushedFcn', @(src, ~) onFallbackColorPick(src, fieldName));
        end
        picker.Layout.Row    = r;
        picker.Layout.Column = 2;
    end

    function onColorChanged(fieldName, newColor)
        state.params.(fieldName) = newColor;
        rebuildAndRender(false);
    end

    function onFallbackColorPick(btn, fieldName)
        c = uisetcolor(state.params.(fieldName), '색상 선택');
        if numel(c) == 3
            btn.BackgroundColor = c;
            state.params.(fieldName) = c;
            rebuildAndRender(false);
        end
    end

    function cb = addCheckRow(grid, r, labelText, initVal, fieldName)
        cb = uicheckbox(grid, ...
            'Text', labelText, ...
            'Value', initVal, ...
            'FontColor', [0.88, 0.91, 0.96], ...
            'FontSize', 11, ...
            'ValueChangedFcn', @(~, evt) onCheckChanged(fieldName, evt.Value));
        cb.Layout.Row    = r;
        cb.Layout.Column = [1, 2];
    end

    function onCheckChanged(fieldName, val)
        state.params.(fieldName) = logical(val);
        rebuildAndRender(false);
    end

    function onPresetChanged(~, evt)
        presetName = evt.Value;
        state.params.colorPreset = presetName;
        pal = tree3d.colorPalette(presetName);
        state.params.foliageColor   = pal.foliageColor;
        state.params.tipColor       = pal.tipColor;
        state.params.trunkColor     = pal.trunkColor;
        state.params.starColor      = pal.starColor;
        state.params.ornamentAccent = pal.ornamentAccent;
        state.params.garlandColor   = pal.garlandColor;
        state.params.bgColor        = pal.bgColor;

        syncColorPickers();
        rebuildAndRender(false);
    end

    function syncColorPickers()
        setPickerValue(state.ui.foliagePicker,  state.params.foliageColor);
        setPickerValue(state.ui.tipPicker,      state.params.tipColor);
        setPickerValue(state.ui.trunkPicker,    state.params.trunkColor);
        setPickerValue(state.ui.starPicker,     state.params.starColor);
        setPickerValue(state.ui.ornamentPicker, state.params.ornamentAccent);
    end

    function setPickerValue(ctrl, rgb)
        if isprop(ctrl, 'Value')
            ctrl.Value = rgb;
        elseif isprop(ctrl, 'BackgroundColor')
            ctrl.BackgroundColor = rgb;
        end
    end

    function onNewSeed(~, ~)
        state.params.randomSeed = randi([1, 99999]);
        rebuildAndRender(false);
    end

    function onToggleRotate(~, ~)
        if state.isRotating
            stopRotationTimer();
            state.ui.btnRotate.Text = '360° 자동 회전 시작';
            state.ui.btnRotate.BackgroundColor = [0.16, 0.48, 0.36];
        else
            state.isRotating = true;
            state.ui.btnRotate.Text = '자동 회전 정지';
            state.ui.btnRotate.BackgroundColor = [0.68, 0.42, 0.14];
            state.rotTimer = timer( ...
                'ExecutionMode', 'fixedSpacing', ...
                'Period', 0.04, ...
                'TimerFcn', @onRotateStep);
            start(state.rotTimer);
        end
    end

    function onRotateStep(~, ~)
        if ~isvalid(fig) || ~isvalid(ax)
            stopRotationTimer();
            return;
        end
        [az, el] = view(ax);
        view(ax, mod(az + 1.4, 360), el);
    end

    function stopRotationTimer()
        state.isRotating = false;
        if ~isempty(state.rotTimer) && isvalid(state.rotTimer)
            stop(state.rotTimer);
            delete(state.rotTimer);
        end
        state.rotTimer = [];
    end

    function onResetParams(~, ~)
        state.params = tree3d.defaultParams();
        state.ui.presetDrop.Value = state.params.colorPreset;
        syncColorPickers();

        updateSliderControl(state.ui.sHeight,  state.ui.lHeight,  '트리 높이 (m)',    '%.1f',  state.params.treeHeight);
        updateSliderControl(state.ui.sRadius,  state.ui.lRadius,  '하단 반경 (m)',    '%.2f',  state.params.baseRadius);
        updateSliderControl(state.ui.sTrunkR,  state.ui.lTrunkR,  '기둥 높이 비율',   '%.2f',  state.params.trunkRatio);
        updateSliderControl(state.ui.sLayers,  state.ui.lLayers,  '가지 층 수',       '%d',    state.params.numLayers);
        updateSliderControl(state.ui.sBrPerL,  state.ui.lBrPerL,  '층당 1차 가지',    '%d',    state.params.branchesPerLayer);
        updateSliderControl(state.ui.sDepth,   state.ui.lDepth,   '분리 깊이 (Depth)','%d',    state.params.splitDepth);
        updateSliderControl(state.ui.sFactor,  state.ui.lFactor,  '분기 수 (Split)',  '%d',    state.params.branchFactor);
        updateSliderControl(state.ui.sAngle,   state.ui.lAngle,   '분기 각도 (°)',    '%.0f°', state.params.splitAngleDeg);
        updateSliderControl(state.ui.sDroop,   state.ui.lDroop,   '가지 처짐 (°)',    '%.0f°', state.params.droopAngleDeg);
        updateSliderControl(state.ui.sDecay,   state.ui.lDecay,   '길이 감쇠율',      '%.2f',  state.params.lengthDecay);
        updateSliderControl(state.ui.sOrnDens, state.ui.lOrnDens, '오너먼트 밀도',    '%.2f',  state.params.ornamentDensity);
        updateSliderControl(state.ui.sStarSz,  state.ui.lStarSz,  '꼭대기 별 크기',   '%.2f',  state.params.starSize);
        updateSliderControl(state.ui.sNodeSz,  state.ui.lNodeSz,  '노드 마커 크기',   '%.0f',  state.params.nodeMarkerSize);

        state.ui.cbShowNodes.Value = state.params.showNodes;
        state.ui.cbShowTrunk.Value = state.params.showTrunkMesh;
        state.ui.cbGarland.Value   = state.params.showGarland;
        state.ui.cbGifts.Value     = state.params.showBaseDecor;
        state.ui.cbSnow.Value      = state.params.showSnow;

        rebuildAndRender(true);
    end

    function updateSliderControl(sld, lbl, txt, fmtStr, val)
        sld.Value = val;
        lbl.Text  = sprintf('%s: %s', txt, sprintf(fmtStr, val));
    end

    function onCloseFigure(src, ~)
        stopRotationTimer();
        delete(src);
    end

    function rebuildAndRender(resetView)
        [az, el] = view(ax);
        state.treeData = tree3d.buildTree(state.params);
        tree3d.renderTree(ax, state.treeData, state.params);

        if resetView
            view(ax, 38, 18);
        else
            view(ax, az, el);
        end

        td = state.treeData;
        state.ui.statusLabel.Text = sprintf( ...
            '노드: %d개  |  엣지(라인): %d개  |  최대 깊이: %d  |  오너먼트: %d개  |  시드: #%d', ...
            size(td.Nodes, 1), size(td.Edges, 1), state.params.splitDepth, ...
            size(td.Ornaments.Centers, 1), state.params.randomSeed);
    end
end
