# 🎓 초보자를 위한 단계별 튜토리얼

**목표**: 가구 이미지를 3D 모델로 만들어서 3ds Max에 자동 배치하기

**소요 시간**: 약 15분 (처음 설정 포함)

---

## 📌 준비물 체크리스트

시작하기 전에 다음이 준비되어 있어야 합니다:

- [ ] 3ds Max 설치됨 (2021 버전 이상 권장)
- [ ] Python 설치됨 (3.8 이상)
- [ ] 프로젝트 파일 다운로드 완료
- [ ] 가구 이미지 파일 준비 (PNG, JPG 등)

---

## 🚀 PART 1: 첫 설정 (최초 1회만)

### Step 1-1: Python 패키지 설치

#### 📍 환경: 윈도우 명령 프롬프트 (cmd) 또는 PowerShell

**1. 명령 프롬프트 열기**
- 키보드에서 `Windows 키 + R` 누르기
- `cmd` 입력하고 Enter
- 검은색 창이 열립니다

**2. 프로젝트 폴더로 이동**
```bash
cd C:\Users\YourName\Downloads\프로젝트폴더
```
> 💡 **팁**: 폴더 경로가 다르다면 본인의 실제 경로로 바꾸세요
>
> 예: `cd C:\Users\홍길동\Desktop\furniture-project`

**3. Python 패키지 설치 명령어 입력**
```bash
pip install replicate requests pillow python-dotenv
```

**4. Enter 키 누르기**
- 설치가 진행됩니다 (1-2분 소요)
- "Successfully installed..." 메시지가 나오면 성공!

---

### Step 1-2: API 키 설정

#### 📍 환경: 텍스트 에디터 (메모장)

**1. Replicate API 키 받기**

a. 웹브라우저에서 https://replicate.com 접속
b. 오른쪽 상단 "Sign up" 클릭 (처음이면)
c. GitHub 계정으로 로그인
d. 상단 메뉴에서 "Account" 클릭
e. 왼쪽 메뉴에서 "API tokens" 클릭
f. "Create token" 버튼 클릭
g. `r8_xxxxxxxxxxxxxxxxxx` 형태의 토큰이 나타남 → **복사하기**

**2. .env 파일 만들기**

a. 프로젝트 폴더에서 `.env.example` 파일 찾기
b. `.env.example` 파일을 복사
c. 이름을 `.env`로 변경 (확장자명 `.example` 제거)
d. `.env` 파일을 메모장으로 열기 (우클릭 → 연결 프로그램 → 메모장)

**3. API 키 붙여넣기**

파일 내용 중 이 부분을 찾아서:
```
REPLICATE_API_TOKEN=your_replicate_token_here
```

복사한 토큰으로 교체:
```
REPLICATE_API_TOKEN=r8_실제로_복사한_토큰_붙여넣기
```

**4. 파일 저장**
- `Ctrl + S` 또는 파일 → 저장
- 메모장 닫기

> ⚠️ **중요**: `.env` 파일은 절대 다른 사람과 공유하면 안됩니다! (API 키가 들어있음)

---

### Step 1-3: 3ds Max 설정

#### 📍 환경: 3ds Max

**1. 3ds Max 실행**
- 바탕화면 또는 시작 메뉴에서 3ds Max 아이콘 더블클릭
- 프로그램이 열릴 때까지 기다리기

**2. MAXScript Listener 열기**
- 방법 1: 키보드에서 `F11` 키 누르기
- 방법 2: 상단 메뉴에서 `Scripting` → `MAXScript Listener` 클릭

**3. 핑크색/분홍색 창 확인**
- "MAXScript Listener" 제목의 창이 나타남
- 위쪽은 핑크색 (출력 영역)
- 아래쪽은 흰색 (입력 영역)

**4. 스크립트 로드**

아래 코드를 **복사**하세요 (경로를 본인 폴더로 수정):
```maxscript
-- 프로젝트 경로를 본인 컴퓨터 경로로 수정하세요!
filein "C:\\Users\\YourName\\Downloads\\프로젝트폴더\\maxscripts\\00_MasterSetup.ms"
```

> 💡 **경로 수정 예제**:
> - 만약 프로젝트가 `C:\Users\홍길동\Desktop\furniture-project` 에 있다면:
> ```maxscript
> filein "C:\\Users\\홍길동\\Desktop\\furniture-project\\maxscripts\\00_MasterSetup.ms"
> ```
> - **주의**: 역슬래시 `\`를 2개씩 써야 합니다! (`\\`)

**5. 붙여넣기 및 실행**
- MAXScript Listener 창의 **아래쪽 흰색 영역**에 붙여넣기
- `Ctrl + E` 키 누르기 (또는 Enter)

**6. 대화상자 확인**
- "Furniture System Setup" 제목의 새 창이 나타남
- 여러 설정 옵션이 보임

**7. 그리드 생성**
- `Cell Size`: `100` (기본값 유지)
- `Rows`: `20` (기본값 유지)
- `Columns`: `20` (기본값 유지)
- 체크박스 3개 모두 체크된 상태 유지
- **"Create Grid System" 버튼 클릭**

**8. 성공 확인**
- 뷰포트(화면)에 격자 무늬 바닥이 나타남
- MAXScript Listener에 "✓ Grid created successfully!" 메시지

**완료!** 🎉 설정이 끝났습니다!

---

## 🎨 PART 2: 실제 사용하기

### 시나리오 A: 이미 GLB 3D 파일이 있는 경우

#### 📍 환경: 3ds Max (MAXScript Listener)

**1. GLB 파일 준비**
- GLB 파일을 알기 쉬운 폴더에 모으기
- 예: `C:\Users\YourName\Documents\3D_Models\chair.glb`

**2. MAXScript Listener에서 아래 코드 입력**

**방법 1: 파일 하나만 임포트**
```maxscript
-- 경로를 본인의 GLB 파일 경로로 수정
furnitureObj = importGLBWithBoundingBox "C:\\Users\\YourName\\Documents\\3D_Models\\chair.glb" furnitureName:"Chair1"
```
- 붙여넣기
- `Ctrl + E` 눌러서 실행

**3. 자동 배치**
```maxscript
autoPlaceFurniture furnitureObj
```
- `Ctrl + E` 눌러서 실행
- 의자가 자동으로 그리드에 배치됩니다!

**방법 2: 폴더 전체 임포트 (대화상자 사용)**
```maxscript
importGLBBatchDialog()
```
- `Ctrl + E` 실행
- 폴더 선택 대화상자가 나타남
- GLB 파일들이 있는 폴더 선택
- 모든 파일이 자동으로 임포트되고 배치됨!

---

### 시나리오 B: 이미지 파일만 있는 경우 (2D → 3D 변환)

#### 📍 환경: 명령 프롬프트 (cmd)

**1. 가구 이미지 준비**
- 배경이 제거된 가구 이미지 준비
- 예: `chair1.png`, `table1.png`, `sofa1.png`
- `furniture_images` 폴더에 넣기

**2. Python 스크립트 작성**

a. 프로젝트 폴더의 `python` 폴더로 이동
b. 메모장으로 새 파일 만들기
c. 이름: `my_convert.py`
d. 아래 내용 복사해서 붙여넣기:

```python
from furniture_pipeline import FurniturePipeline

# 파이프라인 시작
pipeline = FurniturePipeline(output_dir="../output")

# 이미지 파일 경로 (본인 파일명으로 수정!)
image_files = [
    "../furniture_images/chair1.png",
    "../furniture_images/table1.png",
    "../furniture_images/sofa1.png"
]

print("이미지를 3D로 변환 중입니다...")
print("API 처리 시간이 필요하므로 3-5분 정도 걸릴 수 있습니다.")

# 이미지 → 3D 변환
results = pipeline.process_furniture_batch(
    image_paths=image_files,
    use_comfyui=False,
    api_provider="replicate"
)

if results:
    # 3ds Max 임포트 스크립트 생성
    script_path = pipeline.generate_maxscript_import(results)

    print("\n" + "="*60)
    print("✓ 변환 완료!")
    print("="*60)
    print(f"\n3ds Max에서 다음 명령어를 실행하세요:")
    print(f'filein "{script_path}"')
    print("\n(위 명령어를 복사해서 3ds Max MAXScript Listener에 붙여넣기)")
else:
    print("✗ 변환 실패. API 키 설정을 확인하세요.")
```

e. `Ctrl + S` 저장

**3. 명령 프롬프트에서 실행**
```bash
cd C:\Users\YourName\Downloads\프로젝트폴더\python
python my_convert.py
```
- Enter 키 누르기
- 변환 진행 (3-5분 소요, 파일 개수에 따라 다름)

**4. 완료 메시지 확인**
```
✓ 변환 완료!
3ds Max에서 다음 명령어를 실행하세요:
filein "C:\...\output\auto_import.ms"
```

**5. 출력된 명령어 복사**
- `filein "C:\...\output\auto_import.ms"` 부분 전체 복사

**6. 3ds Max로 전환**
- MAXScript Listener 창의 흰색 입력 영역에 붙여넣기
- `Ctrl + E` 실행

**7. 자동 임포트 완료!**
- 모든 가구가 자동으로 그리드에 배치됨! 🎉

---

## 🛠️ PART 3: 유용한 명령어 모음

### 자주 사용하는 MAXScript 명령어

#### 📍 환경: 3ds Max (MAXScript Listener)

이 명령어들을 복사해서 MAXScript Listener에 붙여넣고 `Ctrl + E` 누르면 됩니다.

**1. 그리드 통계 보기**
```maxscript
getGridStatistics()
```
→ 그리드 점유율, 남은 공간 등 표시

**2. 점유 상황 시각화**
```maxscript
visualizeGridOccupancy()
```
→ 사용 중인 셀이 빨간색으로 표시됨

**3. 바운딩 박스 숨기기**
```maxscript
toggleBoundingBoxes show:false
```

**4. 바운딩 박스 다시 보이기**
```maxscript
toggleBoundingBoxes show:true
```

**5. 그리드 초기화 (가구는 유지)**
```maxscript
clearGrid deleteObjects:false
```

**6. 그리드 및 모든 가구 삭제**
```maxscript
clearGrid deleteObjects:true
```
> ⚠️ 주의: 모든 가구가 삭제됩니다!

**7. 특정 위치에 수동 배치**
```maxscript
-- 먼저 가구 임포트
chair = importGLBWithBoundingBox "C:\\models\\chair.glb"

-- 그리드 좌표 [5행, 3열]에 배치
placeFurnitureAtGrid chair 5 3 rotation:0

-- rotation:45 로 하면 45도 회전
placeFurnitureAtGrid chair 5 3 rotation:45
```

---

## 🎯 PART 4: 실전 예제

### 예제 1: 회의실 만들기

**목표**: 테이블 1개 + 의자 4개 배치

#### 📍 환경: 3ds Max

**1. 테이블 임포트 및 중앙 배치**
```maxscript
table = importGLBWithBoundingBox "C:\\models\\table.glb"
placeFurnitureAtGrid table 10 10 rotation:0
```

**2. 의자 4개 테이블 주변 배치**
```maxscript
chair1 = importGLBWithBoundingBox "C:\\models\\chair.glb" furnitureName:"Chair1"
placeFurnitureAtGrid chair1 9 10 rotation:0

chair2 = importGLBWithBoundingBox "C:\\models\\chair.glb" furnitureName:"Chair2"
placeFurnitureAtGrid chair2 11 10 rotation:180

chair3 = importGLBWithBoundingBox "C:\\models\\chair.glb" furnitureName:"Chair3"
placeFurnitureAtGrid chair3 10 9 rotation:90

chair4 = importGLBWithBoundingBox "C:\\models\\chair.glb" furnitureName:"Chair4"
placeFurnitureAtGrid chair4 10 11 rotation:270
```

**완성!** 테이블 주변에 의자 4개가 배치됩니다.

---

### 예제 2: 쇼룸 자동 배치

**목표**: 10개 가구 자동 배치

#### 📍 환경: 3ds Max

```maxscript
-- 폴더 선택 대화상자 열기
importGLBBatchDialog()
```

**→ 폴더 선택 창이 나타남**
1. GLB 파일이 있는 폴더 선택
2. "폴더 선택" 버튼 클릭
3. 자동으로 모든 가구가 그리드에 배치됨!

---

## ❓ 문제 해결 가이드

### 문제 1: "Failed to import GLB file"

**증상**: GLB 파일을 임포트할 수 없다는 에러

**해결 방법**:
1. 3ds Max 버전 확인 (2021 이상 필요)
2. 또는 GLB를 FBX로 변환해서 임포트
   - https://products.aspose.app/3d/conversion/glb-to-fbx 에서 온라인 변환 가능

---

### 문제 2: "API token not configured"

**증상**: Python 실행 시 API 토큰 에러

**해결 방법**:
1. `.env` 파일이 프로젝트 폴더에 있는지 확인
2. `.env` 파일을 열어서 `REPLICATE_API_TOKEN=r8_xxx...` 형태로 입력되어 있는지 확인
3. API 토큰이 유효한지 Replicate 웹사이트에서 확인

---

### 문제 3: 경로 오류 ("File not found")

**증상**: 파일을 찾을 수 없다는 에러

**해결 방법**:
1. 경로에 역슬래시 `\\` 2개씩 사용했는지 확인
   - ✅ 올바름: `"C:\\Users\\홍길동\\file.glb"`
   - ❌ 틀림: `"C:\Users\홍길동\file.glb"`
2. 파일이 실제로 그 위치에 있는지 탐색기로 확인

---

### 문제 4: MAXScript 명령어가 작동하지 않음

**증상**: 명령어 실행 시 에러 메시지

**해결 방법**:
1. 먼저 Master Setup을 실행했는지 확인
   ```maxscript
   filein "C:\\경로\\maxscripts\\00_MasterSetup.ms"
   ```
2. 그리드를 먼저 생성했는지 확인
   ```maxscript
   setupGridSystem()
   ```

---

### 문제 5: Python 명령어가 작동하지 않음

**증상**: `python: command not found` 또는 `'python'은(는) 내부 또는 외부 명령...`

**해결 방법**:
1. Python이 설치되어 있는지 확인
   ```bash
   python --version
   ```
2. 안 나온다면 Python 설치: https://www.python.org/downloads/
3. 설치 시 "Add Python to PATH" 체크박스 꼭 선택!

---

## 💡 프로 팁

### 팁 1: 단축키 만들기 (3ds Max)

자주 쓰는 명령어를 단축키로 등록:
1. 3ds Max 상단 메뉴: `Customize` → `Customize User Interface`
2. `Keyboard` 탭 선택
3. 원하는 명령어에 단축키 할당

---

### 팁 2: 작업 저장

**MAXScript를 파일로 저장**:
1. 자주 쓰는 명령어 조합을 `.ms` 파일로 저장
2. 예: `my_workflow.ms`
3. 다음에 `filein "my_workflow.ms"` 로 한 번에 실행

---

### 팁 3: 배치 크기 조절

가구가 너무 크거나 작을 때:
```maxscript
-- 선택한 가구 크기 50%로
scale selection [0.5, 0.5, 0.5]

-- 선택한 가구 크기 200%로
scale selection [2.0, 2.0, 2.0]
```

---

## 🎊 축하합니다!

이제 다음을 할 수 있게 되었습니다:
- ✅ 3ds Max에서 그리드 바닥 생성
- ✅ GLB 파일 자동 임포트
- ✅ 가구를 그리드에 자동/수동 배치
- ✅ 이미지를 3D 모델로 변환 (Python)
- ✅ 여러 가구를 한 번에 처리

---

## 📚 다음 학습

더 고급 기능을 원한다면:
1. **README.md** - 전체 기능 API 레퍼런스
2. **python/example_usage.py** - 더 많은 Python 예제
3. ComfyUI 워크플로우 연동하기

---

## 🆘 도움이 필요하신가요?

막히는 부분이 있다면:
1. 이 문서의 "문제 해결 가이드" 섹션 확인
2. README.md의 "Troubleshooting" 섹션 확인
3. GitHub Issues에 질문 남기기

---

**마지막 업데이트**: 2025-11-19
**작성자**: AI Assistant

**Happy 3D Modeling! 🎨🪑🏠**
