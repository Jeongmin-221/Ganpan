# 학습 카테고리 여행 풍경 · 2026-11-01

학습 탭의 작은 중앙 오브젝트를 화면 폭을 채우는 여행 풍경으로 교체했다.
풍경 아래 흰색 영역에 기존 현지화 제목과 한국어 표현을 배치한다.
가로 스와이프, 이전/다음, 인디케이터, 4개 학습 단계와 Start/Resume는 유지한다.

## 조사와 디자인 선택

`.agents/skills/ui-ux-pro-max/SKILL.md`를 다시 읽고 아래 명령을 실행했다.

```powershell
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'illustrated learning interface playful education' --design-system -p Traversation
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'storybook illustration layered scenery' --domain style -n 3
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'travel immersive category selection' --domain ux -n 3
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'carousel swipe' --domain ux -n 3
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'svg assets responsive' --stack flutter -n 3
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'flat illustration' --domain style -n 2
```

- 교육 앱 추천의 부드러운 형태와 친근한 색감을 참고했다. 마케팅용 구성,
  아동용 글꼴, 두꺼운 그림자는 채택하지 않았다.
- `Parallax Storytelling`의 배경·중경·전경 구도를 정적인 SVG에 적용했다.
  지속 애니메이션·블러·패럴랙스 효과는 추가하지 않았다.
- 여행 카테고리 탐색 UX 검색과 `carousel swipe` 재검색에는 정확한 결과가
  없었다. 기존 스킬의 버튼 대안·모션 축소 지침과 기존 동작을 유지했다.
- Flutter 검색의 LayoutBuilder 가이드에 따라 화면 폭에서 풍경 높이를 정한다.
  제목은 자연스럽게 줄바꿈하며, 큰 글꼴에서는 전체 학습 화면을 스크롤한다.
- 스킬은 디자인 판단에 사용했다. SVG 아트 자체는 별도로 직접 제작했다.

## 에셋과 장면

`design/`의 간판 사진 아틀라스, `assets/signs/`, 기존 `VillageScene`을 조사했다.
기존 자료에는 완성된 8개 여행 풍경이 없어 학습 탭 전용 SVG 8개를 새로 제작했다.
홈에서 사용하는 기존 `CategoryScene`과 마을 아트는 그대로 유지한다.

| 기존 카테고리 ID | 풍경 구성 |
|---|---|
| restaurant | 김밥집·국숫집, 먼 동네, 좁아지는 골목, 전구줄, 메뉴판, 화분 |
| cafe | 2층 카페·꽃집, 나무, 야외 테이블과 커피잔, 자전거 |
| transport | 역, 유리 정류장, 버스, 도로 차선, 벤치와 주변 동네 |
| shopping | 시장·상점, 과일 가판대, 차양과 천 장식, 입구 안내판 |
| stay | 숙소·게스트하우스, 창가와 발코니, 여행 가방, 가로등과 정원 |
| directions | 갈라지는 길, 방향 표지판, 동네 지도, 안내소, 가로수 |
| sightseeing | 한옥 대문·담장·기와, 안쪽 마당, 산, 꽃나무와 돌계단 |
| everyday | 동네 가게·책방, 벤치, 게시판, 자전거와 작은 정원 |

실행 에셋: `assets/learning_scenes/*.svg` · 720×640, 총 약 136 KiB.
편집 가능한 제작 원본: `tool/generate_learning_scenery.py`.
SVG에는 원경·거리·주제별 건물·전경 식물 그룹이 있다.
간판은 기존 OFL 글꼴 `NotoSansKR-700.ttf`의 글자 윤곽으로 저장해 SVG의
외부 글꼴·네트워크 의존성을 없앴다. 원본 스크립트에서 문구·색·구도를 수정한다.

```powershell
cd flutter_app
python -X utf8 tool/generate_learning_scenery.py
```

제작 도구에만 기존 설치된 fontTools가 필요하다. Flutter 의존성은 추가하지 않았다.
로고·마스코트·이모지·외부 이미지는 추가하지 않았다.

## 빠른 검증과 범위

- `flutter analyze --no-pub`: 오류 없음. SDK의 한글 경로 LSP 오류를 피하기
  위해 같은 체크아웃의 임시 영문 경로를 사용했다.
- 소수 테스트 3개: 8개 SVG의 실제 Flutter 컴파일, 390px 일반 글꼴 및
  320px 2배 글꼴의 8개 카테고리 탐색/Start 접근, 기존 스와이프·학습 재개 통과.
- 실제 Flutter 렌더링으로 장면 모음과 학습 화면을 시각 확인했다.
- 학습 탭과 에셋 등록만 변경했다. 저장 키·데이터·라우팅·TTS·6개 로케일,
  다른 탭과 서버 코드는 수정하지 않았다.
- 8개 풍경 모두 구현했다. 필수 추가 아트는 남아 있지 않다.
  실기기·ADB·Playwright·전체 QA는 수행하지 않았다.

로컬 미리보기: `build/learning-scenery-contact.png`, `build/learning-scenery-screen.png`.
