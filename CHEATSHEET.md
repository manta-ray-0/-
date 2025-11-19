# 🎯 빠른 참조 치트시트

한눈에 보는 명령어 모음 - 복사해서 바로 사용하세요!

---

## 📋 체크리스트 (처음 설정할 때)

```
[ ] Python 설치 확인: python --version
[ ] 패키지 설치: pip install replicate requests pillow python-dotenv
[ ] .env 파일 생성 및 API 키 입력
[ ] 3ds Max 실행
[ ] F11 눌러서 MAXScript Listener 열기
[ ] Master Setup 스크립트 로드
[ ] 그리드 생성 확인
```

---

## 🖥️ 명령 프롬프트 (Windows)

### 프로젝트 폴더로 이동
```bash
cd C:\Users\YourName\Downloads\프로젝트폴더
```

### Python 패키지 설치 (최초 1회)
```bash
pip install replicate requests pillow python-dotenv
```

### Python 스크립트 실행
```bash
cd python
python my_convert.py
```

---

## 🎨 3ds Max - MAXScript Listener

### 💡 항상 기억: 복사 후 Ctrl+E 눌러서 실행!

---

### 🚀 초기 설정

#### Master Setup 로드 (처음 1회)
```maxscript
filein "C:\\Users\\YourName\\프로젝트\\maxscripts\\00_MasterSetup.ms"
```

#### 그리드 생성 (처음 1회)
```maxscript
setupGridSystem gridSize:100 rows:20 cols:20
```

---

### 📦 GLB 파일 임포트

#### 파일 하나 임포트
```maxscript
obj = importGLBWithBoundingBox "C:\\models\\chair.glb" furnitureName:"Chair1"
```

#### 대화상자로 파일 선택
```maxscript
importGLBDialog()
```

#### 폴더 전체 임포트
```maxscript
importGLBBatchDialog()
```

#### 코드로 폴더 임포트
```maxscript
objs = importGLBBatch "C:\\models"
```

---

### 📍 가구 배치

#### 자동 배치 (빈 공간 자동 찾기)
```maxscript
autoPlaceFurniture obj
```

#### 여러 가구 한번에 자동 배치
```maxscript
autoPlaceMultipleFurniture objs
```

#### 특정 위치에 수동 배치
```maxscript
placeFurnitureAtGrid obj 5 3 rotation:0
```
> 5행, 3열에 배치 (회전 없음)

#### 회전해서 배치
```maxscript
placeFurnitureAtGrid obj 5 3 rotation:45
placeFurnitureAtGrid obj 5 3 rotation:90
placeFurnitureAtGrid obj 5 3 rotation:180
```

#### 가구 이동
```maxscript
moveFurnitureToGrid obj 10 8 rotation:90
```

---

### 📊 통계 및 시각화

#### 그리드 통계 보기
```maxscript
getGridStatistics()
```

#### 점유 상태 시각화
```maxscript
visualizeGridOccupancy()
```

---

### 👁️ 표시 제어

#### 바운딩 박스 숨기기
```maxscript
toggleBoundingBoxes show:false
```

#### 바운딩 박스 보이기
```maxscript
toggleBoundingBoxes show:true
```

---

### 🗑️ 삭제 및 초기화

#### 선택한 객체 삭제
```maxscript
delete selection
```

#### 그리드 초기화 (가구 유지)
```maxscript
clearGrid deleteObjects:false
```

#### 그리드 + 모든 가구 삭제
```maxscript
clearGrid deleteObjects:true
```
> ⚠️ 주의: 모든 가구가 삭제됩니다!

---

### 🔧 유틸리티

#### 선택한 객체 크기 조절
```maxscript
scale selection [2.0, 2.0, 2.0]  -- 2배로
scale selection [0.5, 0.5, 0.5]  -- 절반으로
```

#### 선택한 객체 이동
```maxscript
move selection [0, 0, 50]  -- Z축으로 50 이동
```

#### 전체 화면 맞추기
```maxscript
max tool zoomextents all
```

#### 선택 항목 화면 맞추기
```maxscript
max tool zoomextents sel
```

---

## 🐍 Python 스크립트

### 기본 템플릿 (복사해서 사용)

```python
from furniture_pipeline import FurniturePipeline

# 파이프라인 시작
pipeline = FurniturePipeline(output_dir="../output")

# 이미지 → 3D 변환
results = pipeline.process_furniture_batch(
    image_paths=["chair.png", "table.png"],
    use_comfyui=False,
    api_provider="replicate"
)

# 3ds Max 스크립트 생성
if results:
    script = pipeline.generate_maxscript_import(results)
    print(f'3ds Max에서 실행: filein "{script}"')
```

---

## 🎯 자주 쓰는 워크플로우

### 워크플로우 1: 빠른 GLB 임포트
```maxscript
-- 1. 그리드 생성 (처음만)
setupGridSystem()

-- 2. 파일 선택 대화상자
importGLBBatchDialog()

-- 3. 끝! (자동 배치됨)
```

---

### 워크플로우 2: 수동 배치
```maxscript
-- 1. 임포트
table = importGLBWithBoundingBox "C:\\models\\table.glb"
chair1 = importGLBWithBoundingBox "C:\\models\\chair.glb" furnitureName:"Chair1"
chair2 = importGLBWithBoundingBox "C:\\models\\chair.glb" furnitureName:"Chair2"

-- 2. 배치
placeFurnitureAtGrid table 10 10 rotation:0
placeFurnitureAtGrid chair1 9 10 rotation:0
placeFurnitureAtGrid chair2 11 10 rotation:180

-- 3. 확인
getGridStatistics()
```

---

### 워크플로우 3: 이미지 → 3D → 배치 (완전 자동)

#### Python에서:
```bash
cd python
python my_convert.py
```

#### 출력된 명령어 복사 → 3ds Max에서:
```maxscript
filein "C:\\프로젝트\\output\\auto_import.ms"
```

---

## 🔥 고급 팁

### 반복 작업 자동화

자주 쓰는 명령어를 파일로 저장:

**파일명**: `my_workflow.ms`
```maxscript
-- 내가 자주 쓰는 워크플로우
setupGridSystem gridSize:100 rows:20 cols:20
importGLBBatchDialog()
getGridStatistics()
visualizeGridOccupancy()
```

**실행**:
```maxscript
filein "C:\\내폴더\\my_workflow.ms"
```

---

### 그리드 크기별 추천

| 가구 크기 | Grid Size | Rows x Cols | 용도 |
|----------|-----------|-------------|------|
| 작은 소품 | 50 | 30 x 30 | 인테리어 소품, 장식품 |
| 일반 가구 | 100 | 20 x 20 | 의자, 탁자 (기본값) |
| 큰 가구 | 200 | 10 x 10 | 소파, 침대, 수납장 |

```maxscript
-- 예시
setupGridSystem gridSize:50 rows:30 cols:30   -- 작은 소품용
setupGridSystem gridSize:100 rows:20 cols:20  -- 일반 가구 (추천)
setupGridSystem gridSize:200 rows:10 cols:10  -- 큰 가구용
```

---

## 📐 좌표 시스템 이해

```
그리드 좌표: [row, col]
- row: 행 (Y축, 앞/뒤)
- col: 열 (X축, 좌/우)

예시:
[1, 1]   = 왼쪽 아래 구석
[10, 10] = 중앙
[20, 20] = 오른쪽 위 구석 (20x20 그리드 기준)
```

```maxscript
-- 예제: 테이블을 중앙에, 의자 4개를 주변에
placeFurnitureAtGrid table 10 10 rotation:0      -- 중앙
placeFurnitureAtGrid chair1 9 10 rotation:0      -- 아래
placeFurnitureAtGrid chair2 11 10 rotation:180   -- 위
placeFurnitureAtGrid chair3 10 9 rotation:90     -- 왼쪽
placeFurnitureAtGrid chair4 10 11 rotation:270   -- 오른쪽
```

---

## 🆘 긴급 문제 해결

### 모든 것이 엉망이 되었을 때
```maxscript
-- 1. 모든 객체 삭제
delete objects

-- 2. 처음부터 다시
filein "C:\\경로\\maxscripts\\00_MasterSetup.ms"
setupGridSystem()
```

### 프로그램이 느려졌을 때
```maxscript
-- 그리드 라인 숨기기
hide $GridLine*

-- 바운딩 박스 숨기기
toggleBoundingBoxes show:false
```

### 실수로 명령어를 실행했을 때
```maxscript
-- Undo (Ctrl+Z도 가능)
undo
```

---

## 🔗 빠른 링크

| 문서 | 설명 |
|------|------|
| TUTORIAL_STEP_BY_STEP.md | 초보자 완전 가이드 |
| QUICKSTART.md | 5분 빠른 시작 |
| README.md | 전체 기능 문서 |
| python/example_usage.py | Python 예제 코드 |

---

## 📱 인쇄용 (A4 1장)

```
┌─────────────────────────────────────────────┐
│  3ds Max 가구 배치 핵심 명령어              │
├─────────────────────────────────────────────┤
│                                             │
│  🚀 시작                                     │
│  setupGridSystem()                          │
│                                             │
│  📦 임포트                                   │
│  importGLBDialog()                          │
│  importGLBBatchDialog()                     │
│                                             │
│  📍 배치                                     │
│  autoPlaceFurniture obj                     │
│  placeFurnitureAtGrid obj 5 3 rotation:0    │
│                                             │
│  📊 정보                                     │
│  getGridStatistics()                        │
│  visualizeGridOccupancy()                   │
│                                             │
│  👁️ 표시                                     │
│  toggleBoundingBoxes show:false             │
│                                             │
│  🗑️ 초기화                                   │
│  clearGrid deleteObjects:true               │
│                                             │
│  💡 모든 명령어 실행: Ctrl+E                  │
└─────────────────────────────────────────────┘
```

---

**치트시트 버전**: 1.0
**마지막 업데이트**: 2025-11-19

**이 문서를 프린트해서 책상에 붙여두세요!** 📌
