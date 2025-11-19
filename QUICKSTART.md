# 🚀 빠른 시작 가이드

3ds Max 가구 배치 자동화를 **5분 안에** 시작하세요!

---

## 📋 준비물

- [x] 3ds Max (2021 이상 권장)
- [x] Python 3.8+
- [x] 가구 이미지 파일들
- [ ] Replicate API 키 (또는 Hugging Face 토큰)

---

## ⚡ 초고속 설정 (5분)

### 1단계: 프로젝트 다운로드 (30초)

```bash
# Git clone 또는 ZIP 다운로드
git clone <repository-url>
cd <project-folder>
```

### 2단계: Python 설정 (1분)

```bash
# 패키지 설치
pip install replicate requests pillow python-dotenv

# API 키 설정
cp .env.example .env
# .env 파일을 열고 REPLICATE_API_TOKEN 입력
```

**API 키 받기:**
- Replicate: https://replicate.com/account/api-tokens (무료 크레딧 제공)
- 또는 Hugging Face: https://huggingface.co/settings/tokens

### 3단계: 3ds Max 설정 (2분)

3ds Max 실행 후:

1. **F11** 눌러서 MAXScript Listener 열기
2. 아래 코드 복사 → 붙여넣기 → Ctrl+E 실행:

```maxscript
-- 스크립트 로드 (경로를 본인의 프로젝트 폴더로 수정)
filein "C:\\Users\\YourName\\project\\maxscripts\\01_CreateGridFloor.ms"
filein "C:\\Users\\YourName\\project\\maxscripts\\02_ImportGLBWithBoundingBox.ms"
filein "C:\\Users\\YourName\\project\\maxscripts\\03_GridPlacementSystem.ms"

-- 그리드 생성
setupGridSystem gridSize:100 rows:20 cols:20

print "✓ Setup complete! Ready to import furniture."
```

**성공!** 뷰포트에 20x20 그리드가 나타났다면 성공입니다! ✨

### 4단계: 테스트 실행 (1분)

#### 옵션 A: Python으로 3D 생성

```bash
cd python
python example_usage.py
```

코드에서 이미지 경로만 수정하면 됩니다.

#### 옵션 B: 이미 GLB 파일이 있다면

3ds Max에서 바로 실행:

```maxscript
-- GLB 파일 임포트
furnitureObj = importGLBWithBoundingBox "C:\\models\\chair.glb" furnitureName:"Chair"

-- 그리드에 자동 배치
autoPlaceFurniture furnitureObj

-- 완료!
print "✓ Furniture placed!"
```

---

## 🎯 첫 번째 프로젝트: 5개 의자 배치

### 1. 이미지 준비

```
project/
└── furniture_images/
    ├── chair1.png
    ├── chair2.png
    ├── chair3.png
    ├── chair4.png
    └── chair5.png
```

### 2. Python 스크립트 실행

`quick_test.py` 파일 생성:

```python
from furniture_pipeline import FurniturePipeline

# 파이프라인 초기화
pipeline = FurniturePipeline(output_dir="./output")

# 이미지 → 3D 변환
images = [f"furniture_images/chair{i}.png" for i in range(1, 6)]

results = pipeline.process_furniture_batch(
    image_paths=images,
    use_comfyui=False,  # ComfyUI 없이 바로 변환
    api_provider="replicate"
)

# 3ds Max 스크립트 생성
if results:
    script = pipeline.generate_maxscript_import(results)
    print(f"\n✓ Done! Run in 3ds Max:\n  filein \"{script}\"")
```

실행:

```bash
python quick_test.py
```

### 3. 3ds Max에서 임포트

생성된 스크립트 경로가 출력됩니다. 3ds Max에서:

```maxscript
filein "C:\\project\\output\\auto_import.ms"
```

**완료!** 🎉 5개 의자가 자동으로 그리드에 배치됩니다!

---

## 🔥 즉시 사용 가능한 명령어

### 3ds Max 명령어 치트시트

```maxscript
-- 그리드 생성
setupGridSystem()

-- GLB 파일 하나 임포트
obj = importGLBWithBoundingBox "chair.glb"

-- 폴더의 모든 GLB 임포트
objs = importGLBBatch "C:\\models"

-- 자동 배치
autoPlaceMultipleFurniture objs

-- 통계 보기
getGridStatistics()

-- 점유 현황 시각화
visualizeGridOccupancy()

-- 바운딩 박스 숨기기/보기
toggleBoundingBoxes show:false
toggleBoundingBoxes show:true

-- 그리드 초기화
clearGrid()
```

### Python 명령어 치트시트

```python
from furniture_pipeline import FurniturePipeline

p = FurniturePipeline()

# 단일 이미지 → GLB
glb = p.image_to_3d_replicate("chair.png", "MyChair")

# 배치 처리
results = p.process_furniture_batch(["img1.png", "img2.png"])

# MAXScript 생성
script = p.generate_maxscript_import(results)
```

---

## ❓ 문제 해결

### "Failed to import GLB"

**원인**: 3ds Max 버전이 오래되었거나 glTF 플러그인 없음

**해결**:
1. 3ds Max 2021 이상 사용
2. 또는: https://github.com/BabylonJS/Exporters 에서 glTF 플러그인 설치

### "API token not configured"

**원인**: .env 파일에 API 키가 없음

**해결**:
```bash
# .env 파일 수정
REPLICATE_API_TOKEN=r8_your_token_here
```

### "No module named 'replicate'"

**원인**: Python 패키지 미설치

**해결**:
```bash
pip install replicate requests pillow
```

### "Grid already exists"

**원인**: 그리드가 이미 생성되어 있음

**해결**:
```maxscript
delete objects  -- 모든 객체 삭제 (주의!)
-- 또는
clearGrid deleteObjects:true  -- 그리드만 삭제
```

---

## 🎓 다음 단계

빠른 시작을 완료했다면:

1. **README.md** - 전체 문서 읽기
2. **python/example_usage.py** - 더 많은 예제 확인
3. **maxscripts/** - MAXScript 함수 레퍼런스
4. **ComfyUI 연동** - 이미지 전처리 자동화

---

## 💡 프로 팁

### 더 빠른 워크플로우

```maxscript
-- 매크로 만들기 (3ds Max)
macroScript FurnitureImport category:"Custom Tools"
(
    importGLBBatchDialog()
)

-- 이제 단축키로 실행 가능!
```

### 배치 크기 조정

```python
# 한 번에 많이 처리하지 말고 나눠서:
for batch in chunks(all_images, 10):  # 10개씩
    results = pipeline.process_furniture_batch(batch)
    time.sleep(5)  # API 과부하 방지
```

### 그리드 크기 최적화

```maxscript
-- 가구 크기에 맞게 조정
setupGridSystem gridSize:50 rows:30 cols:30   -- 작은 가구
setupGridSystem gridSize:100 rows:20 cols:20  -- 중간 가구 (기본)
setupGridSystem gridSize:200 rows:10 cols:10  -- 큰 가구
```

---

## 📞 도움이 필요하신가요?

- 📖 **전체 문서**: README.md
- 🐛 **버그 리포트**: GitHub Issues
- 💬 **질문**: Discussions
- 📧 **이메일**: [your-email]

---

**이제 시작할 준비가 되었습니다! 즐거운 3D 모델링 되세요! 🎨**
