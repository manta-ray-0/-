# Furniture Image to 3D Max Pipeline

자동화된 가구 이미지 → 3D 모델 → 3ds Max 배치 파이프라인

---

## 📚 문서 가이드 (처음 시작하시나요?)

| 문서 | 내용 | 추천 대상 |
|------|------|-----------|
| **[🎓 단계별 튜토리얼](TUTORIAL_STEP_BY_STEP.md)** | 처음부터 끝까지 상세 가이드 | **초보자 필독!** |
| **[⚡ 5분 빠른 시작](QUICKSTART.md)** | 핵심만 빠르게 | 경험자 |
| **[🎯 치트시트](CHEATSHEET.md)** | 자주 쓰는 명령어 모음 | 모든 사용자 |
| **[📊 비주얼 가이드](VISUAL_GUIDE.md)** | 다이어그램과 그림 | 시각적 학습 선호 |
| **[📖 README](README.md)** | 전체 기능 문서 (이 문서) | API 레퍼런스 필요시 |

> 💡 **추천 순서**: TUTORIAL_STEP_BY_STEP.md → CHEATSHEET.md (인쇄해서 책상에!) → 이 문서

---

## 📋 개요

이 프로젝트는 가구 이미지를 자동으로 3D 모델로 변환하고, 3ds Max의 그리드 공간에 배치하는 완전 자동화 파이프라인입니다.

### 워크플로우

```
1. ComfyUI
   ├─ 이미지 크롭
   ├─ 업스케일링
   └─ 배경 제거
        ↓
2. HunyuanGD-2 API
   └─ 2D 이미지 → 3D GLB 모델 변환
        ↓
3. 3ds Max (MAXScript)
   ├─ GLB 파일 자동 임포트
   ├─ 바운딩 박스 생성
   ├─ 그리드 바닥에 자동 배치
   └─ 충돌 감지 및 최적화
```

---

## 🚀 빠른 시작

### 1. 환경 설정

#### Python 환경

```bash
# Python 패키지 설치
pip install -r requirements.txt

# 환경 변수 설정
cp .env.example .env
# .env 파일을 열어 API 키 입력
```

#### 3ds Max 설정

3ds Max를 실행하고:

1. **F11** 키를 눌러 MAXScript Listener 열기
2. 다음 스크립트를 실행:

```maxscript
-- Grid 시스템 로드
filein "maxscripts/01_CreateGridFloor.ms"
filein "maxscripts/02_ImportGLBWithBoundingBox.ms"
filein "maxscripts/03_GridPlacementSystem.ms"

-- 그리드 생성
setupGridSystem gridSize:100 rows:20 cols:20
```

### 2. 이미지 처리 (Python)

```bash
cd python
python furniture_pipeline.py
```

또는 직접 사용:

```python
from furniture_pipeline import FurniturePipeline

# 파이프라인 초기화
pipeline = FurniturePipeline(output_dir="./output")

# 이미지 배치 처리
results = pipeline.process_furniture_batch(
    image_paths=["chair1.png", "table1.png"],
    use_comfyui=True,
    api_provider="replicate"
)

# 3ds Max 임포트 스크립트 생성
script_path = pipeline.generate_maxscript_import(results)
print(f"3ds Max에서 실행: {script_path}")
```

### 3. 3ds Max에서 임포트

생성된 `auto_import.ms` 스크립트를 3ds Max에서 실행:

```maxscript
filein "output/auto_import.ms"
```

자동으로:
- ✅ 모든 GLB 파일 임포트
- ✅ 바운딩 박스 생성
- ✅ 그리드에 자동 배치
- ✅ 충돌 없이 최적 배치

---

## 📁 프로젝트 구조

```
.
├── maxscripts/                      # 3ds Max 스크립트
│   ├── 01_CreateGridFloor.ms       # 그리드 바닥 생성
│   ├── 02_ImportGLBWithBoundingBox.ms  # GLB 임포트 + 바운딩 박스
│   └── 03_GridPlacementSystem.ms   # 그리드 배치 시스템
│
├── python/                          # Python 파이프라인
│   └── furniture_pipeline.py       # 메인 파이프라인 스크립트
│
├── output/                          # 출력 디렉토리
│   ├── processed_images/           # 전처리된 이미지
│   ├── glb_models/                 # 3D GLB 모델
│   ├── processing_manifest.json    # 처리 결과 매니페스트
│   └── auto_import.ms              # 자동 생성된 임포트 스크립트
│
├── .env.example                     # 환경 변수 템플릿
├── requirements.txt                 # Python 의존성
├── README.md                        # 이 문서
└── CLAUDE.md                        # AI 어시스턴트 가이드
```

---

## 🛠️ 상세 사용법

### MAXScript 함수 레퍼런스

#### 1. Grid Floor System (`01_CreateGridFloor.ms`)

```maxscript
-- 그리드 생성
createGridFloor()  -- 기본 20x20 그리드

-- 커스텀 그리드
config = GridConfig gridSize:50 gridRows:10 gridCols:10
createGridFloor config:config

-- 좌표 변환
worldPos = gridCoordsToWorld 5 3 gridSize:100  -- [row, col] → [x, y, z]
gridPos = worldCoordsToGrid [250, 350, 0] gridSize:100  -- [x, y, z] → [row, col]
```

#### 2. GLB Import System (`02_ImportGLBWithBoundingBox.ms`)

```maxscript
-- 단일 파일 임포트
furnitureObj = importGLBWithBoundingBox "C:\\models\\chair.glb" furnitureName:"ModernChair"

-- 배치 임포트
furnitureArray = importGLBBatch "C:\\models" pattern:"*.glb"

-- 대화형 임포트
importGLBDialog()         -- 단일 파일
importGLBBatchDialog()    -- 폴더 선택

-- 바운딩 박스 토글
toggleBoundingBoxes show:true   -- 바운딩 박스 표시
toggleBoundingBoxes show:false  -- 바운딩 박스 숨기기
```

#### 3. Grid Placement System (`03_GridPlacementSystem.ms`)

```maxscript
-- 그리드 시스템 설정
setupGridSystem gridSize:100 rows:20 cols:20

-- 수동 배치
placeFurnitureAtGrid furnitureObj 5 3 rotation:0

-- 자동 배치 (빈 공간 찾기)
autoPlaceFurniture furnitureObj startRow:1 startCol:1 rotation:45

-- 여러 가구 자동 배치
furnitureArray = importGLBBatch "C:\\models"
autoPlaceMultipleFurniture furnitureArray

-- 가구 이동
moveFurnitureToGrid furnitureObj 10 8 rotation:90

-- 가구 제거
removeFurnitureFromGrid furnitureObj

-- 통계 및 시각화
getGridStatistics()        -- 그리드 점유율 통계
visualizeGridOccupancy()   -- 점유 셀 시각화

-- 그리드 초기화
clearGrid deleteObjects:false  -- 점유 데이터만 초기화
clearGrid deleteObjects:true   -- 모든 가구 삭제
```

### Python API 레퍼런스

```python
from furniture_pipeline import FurniturePipeline

pipeline = FurniturePipeline(
    output_dir="./output",
    comfyui_url="http://127.0.0.1:8188",
    replicate_api_token="your_token"
)

# ComfyUI 이미지 처리
processed = pipeline.process_image_comfyui("chair.png")

# 2D → 3D 변환 (Replicate)
glb_path = pipeline.image_to_3d_replicate("chair_processed.png", "ModernChair")

# 2D → 3D 변환 (Hugging Face)
glb_path = pipeline.image_to_3d_huggingface("chair_processed.png", "ModernChair")

# 배치 처리
results = pipeline.process_furniture_batch(
    image_paths=["chair.png", "table.png"],
    use_comfyui=True,
    api_provider="replicate"
)

# MAXScript 생성
script = pipeline.generate_maxscript_import(results)
```

---

## ⚙️ 설정

### Grid 설정

그리드 크기와 해상도를 조정하려면:

```maxscript
-- 작은 가구용 (고해상도)
setupGridSystem gridSize:50 rows:40 cols:40

-- 큰 가구용 (저해상도)
setupGridSystem gridSize:200 rows:10 cols:10

-- 추천: 중간 크기
setupGridSystem gridSize:100 rows:20 cols:20
```

### API 설정

#### Replicate (추천)

1. https://replicate.com 가입
2. API 토큰 생성
3. `.env` 파일에 추가:
   ```
   REPLICATE_API_TOKEN=r8_xxxxxxxxxxxxx
   ```

#### Hugging Face (대안)

1. https://huggingface.co 가입
2. Access Token 생성
3. `.env` 파일에 추가:
   ```
   HUGGINGFACE_TOKEN=hf_xxxxxxxxxxxxx
   ```

---

## 🔧 문제 해결

### GLB 임포트 실패

**문제**: "Failed to import GLB file"

**해결책**:
1. 3ds Max 2021 이상 버전 사용 확인
2. glTF 플러그인 설치:
   - `Scripting` → `Run Script` → glTF exporter/importer 설치
3. 또는 수동으로 GLB를 FBX로 변환 후 임포트

### ComfyUI 연결 실패

**문제**: ComfyUI 서버에 연결 불가

**해결책**:
1. ComfyUI가 실행 중인지 확인
2. URL이 정확한지 확인 (기본: `http://127.0.0.1:8188`)
3. 방화벽 설정 확인

### API 할당량 초과

**문제**: "API rate limit exceeded"

**해결책**:
1. API 요청 간 지연 추가:
   ```python
   import time
   time.sleep(2)  # 2초 대기
   ```
2. 배치 크기 줄이기
3. API 플랜 업그레이드

### 그리드 배치 실패

**문제**: "No available space on grid"

**해결책**:
1. 그리드 크기 증가:
   ```maxscript
   setupGridSystem gridSize:100 rows:30 cols:30
   ```
2. 또는 그리드 초기화:
   ```maxscript
   clearGrid()
   ```

---

## 📊 성능 최적화

### 배치 처리 최적화

```python
# 병렬 처리 (고급 사용자)
from concurrent.futures import ThreadPoolExecutor

def process_parallel(image_paths, pipeline):
    with ThreadPoolExecutor(max_workers=4) as executor:
        futures = [
            executor.submit(pipeline.image_to_3d_replicate, img, Path(img).stem)
            for img in image_paths
        ]
        results = [f.result() for f in futures]
    return results
```

### 3ds Max 성능

```maxscript
-- 뷰포트 업데이트 일시 중지 (대량 임포트 시)
suspendEditing()

-- 임포트 작업...

-- 뷰포트 업데이트 재개
resumeEditing()
```

---

## 🎯 예제 워크플로우

### 예제 1: 10개 의자 자동 배치

```python
# Python
pipeline = FurniturePipeline()
chair_images = [f"chair_{i}.png" for i in range(1, 11)]
results = pipeline.process_furniture_batch(chair_images)
pipeline.generate_maxscript_import(results)
```

```maxscript
-- 3ds Max
filein "output/auto_import.ms"
-- 모든 의자가 자동으로 그리드에 배치됨!
```

### 예제 2: 커스텀 배치

```maxscript
-- 특정 위치에 가구 배치
setupGridSystem()
chair1 = importGLBWithBoundingBox "chair1.glb"
chair2 = importGLBWithBoundingBox "chair2.glb"
table = importGLBWithBoundingBox "table.glb"

-- 테이블 중앙 배치
placeFurnitureAtGrid table 10 10 rotation:0

-- 의자들을 테이블 주변에 배치
placeFurnitureAtGrid chair1 9 9 rotation:45
placeFurnitureAtGrid chair2 9 11 rotation:135
```

---

## 🤝 기여

이슈나 개선 사항이 있다면:
1. GitHub Issues에 보고
2. Pull Request 제출
3. 문서 개선 제안

---

## 📝 라이선스

이 프로젝트는 교육 및 연구 목적으로 제공됩니다.

---

## 🙏 Credits

- **HunyuanGD-2**: Tencent의 2D → 3D 변환 모델
- **ComfyUI**: 이미지 전처리 워크플로우
- **3ds Max**: Autodesk의 3D 모델링 소프트웨어

---

## 📞 지원

질문이나 도움이 필요하시면:
- GitHub Discussions
- 이메일: [your-email]
- 문서: 이 README와 CLAUDE.md 참조

---

**Happy 3D Modeling! 🎨🪑🏠**
