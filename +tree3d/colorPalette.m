function pal = colorPalette(presetName)
% COLORPALETTE 프리셋 색상 팔레트 반환

    switch presetName
        case 'Winter Frost'
            pal.foliageColor   = [0.16, 0.44, 0.56];
            pal.tipColor       = [0.78, 0.93, 1.00];
            pal.trunkColor     = [0.36, 0.28, 0.24];
            pal.starColor      = [0.88, 0.96, 1.00];
            pal.ornamentAccent = [0.22, 0.58, 0.98];
            pal.garlandColor   = [0.75, 0.92, 1.00];
            pal.bgColor        = [0.03, 0.06, 0.13];

        case 'Cyber Neon'
            pal.foliageColor   = [0.00, 0.58, 0.48];
            pal.tipColor       = [0.15, 0.98, 0.85];
            pal.trunkColor     = [0.28, 0.18, 0.36];
            pal.starColor      = [1.00, 0.90, 0.15];
            pal.ornamentAccent = [0.98, 0.14, 0.68];
            pal.garlandColor   = [0.98, 0.40, 0.95];
            pal.bgColor        = [0.04, 0.02, 0.09];

        case 'Warm Nordic'
            pal.foliageColor   = [0.16, 0.36, 0.27];
            pal.tipColor       = [0.56, 0.72, 0.56];
            pal.trunkColor     = [0.42, 0.25, 0.14];
            pal.starColor      = [0.96, 0.82, 0.54];
            pal.ornamentAccent = [0.76, 0.20, 0.22];
            pal.garlandColor   = [1.00, 0.86, 0.60];
            pal.bgColor        = [0.07, 0.06, 0.08];

        case 'Sakura Pink'
            pal.foliageColor   = [0.76, 0.36, 0.52];
            pal.tipColor       = [1.00, 0.82, 0.90];
            pal.trunkColor     = [0.40, 0.24, 0.22];
            pal.starColor      = [1.00, 0.88, 0.62];
            pal.ornamentAccent = [0.96, 0.68, 0.78];
            pal.garlandColor   = [1.00, 0.92, 0.78];
            pal.bgColor        = [0.08, 0.04, 0.09];

        otherwise
            pal.foliageColor   = [0.06, 0.38, 0.18];
            pal.tipColor       = [0.32, 0.76, 0.40];
            pal.trunkColor     = [0.40, 0.23, 0.11];
            pal.starColor      = [1.00, 0.84, 0.16];
            pal.ornamentAccent = [0.88, 0.12, 0.16];
            pal.garlandColor   = [1.00, 0.88, 0.46];
            pal.bgColor        = [0.04, 0.06, 0.11];
    end
end
