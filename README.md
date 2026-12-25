# 3D Christmas Tree (MATLAB R2026b)

노드-라인-노드(Node-Line-Node) 재귀 트리 분리 구조를 기반으로 구현한 MATLAB R2026b용 3D 크리스마스트리 프로젝트입니다. 추가 툴박스 없이 기본 MATLAB 그래픽스와 `digraph`만으로 실행됩니다.

## 폴더 구조

```text
ChristmasTree3D/
├── README.md                # 프로젝트 안내
├── christmas_tree_3d.m      # 진입점 및 인터랙티브 파라미터/색상 GUI
└── +tree3d/                 # 네임스페이스 패키지
    ├── defaultParams.m      # 기본 파라미터 구조체
    ├── colorPalette.m       # 5종 색상 테마 프리셋
    ├── buildTree.m          # 노드-라인-노드 트리 분리 구조 및 digraph 생성
    ├── renderTree.m         # 전체 3D 씬 렌더링 오케스트레이션
    ├── drawTrunk.m          # 3D 입체 테이퍼 나무기둥
    ├── drawOrnaments.m      # 병합 patch 기반 오너먼트 구슬
    ├── drawTopStar.m        # 꼭대기 3D 5각별
    ├── drawBaseDecor.m      # 눈 바닥 및 선물 상자
    └── colorUtils.m         # 색상 밝기/색상환 유틸리티 (Static)
```

## 실행 방법

1. 압축을 풀고 MATLAB의 현재 작업 폴더를 `Christmas-Tree-3D`로 이동합니다.
2. 명령 창에서 아래 명령을 실행합니다.

```matlab
% 기본 인터랙티브 GUI 실행
christmas_tree_3d()

% 생성된 트리 데이터(Nodes, Edges, Graph 등) 반환
treeData = christmas_tree_3d();

% 초기 파라미터를 지정해 실행
p = struct('treeHeight', 11, 'splitDepth', 4, 'colorPreset', 'Winter Frost');
treeData = christmas_tree_3d(p);
```

## 주요 기능

- **노드-라인-노드 트리 분리 구조**: 뿌리·기둥 중심축(Level 0)에서 층별 1차 가지(Level 1)와 재귀 분기 가지(Level 2~4)를 생성하고 `digraph`로 위상을 저장합니다.
- **실시간 파라미터 변환**: 높이, 반경, 기둥 비율, 층 수, 분리 깊이, 분기 수, 분기 각도, 처짐, 길이 감쇠율, 오너먼트 밀도, 별 크기, 노드 크기를 슬라이더로 즉시 조정할 수 있습니다.
- **색상 테마 및 개별 컬러**: 5가지 프리셋(`Classic Christmas`, `Winter Frost`, `Cyber Neon`, `Warm Nordic`, `Sakura Pink`)과 5종 개별 컬러 피커를 지원합니다.
- **장식 및 뷰 제어**: 외곽 가지 노드에 매달린 3D 오너먼트, 나선형 전구 가랜드, 선물 상자, 눈 바닥, 눈송이 파티클, 360° 자동 회전 기능을 제공합니다.
