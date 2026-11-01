# 전 화면 카테고리 풍경

## 구성 변경

기존 탭별 가로 배너와 상세 화면의 풍경 띠를 제거했다. `main.dart`에서 Navigator 뒤에 `CategoryCanvas` 하나를 배치하고 Scaffold를 투명하게 만들어, 배경이 상태 표시 영역부터 하단 내비게이션과 SafeArea까지 이어진다. 콘텐츠만 스크롤하며 배경은 고정된다.

`WorldScenery`는 화면 비율에 따라 다음 요소를 별도로 배치한다.

1. 원본에서 추출한 하늘의 해·구름
2. 산과 원경의 작은 건물
3. 카테고리별 주요 건물과 주변 환경
4. 화면 바닥으로 이어지는 길, 정원, 전경 식물
5. 가독성을 위한 UI 표면과 실제 콘텐츠

하늘·지면·길 색상도 원본에서 추출한다. 원본 풍경 전체를 `BoxFit.cover`로 확대하지 않는다. SVG는 각 레이어의 종횡비를 유지하고, 화면 높이로 원경·건물의 위치를 정한다. 길은 Flutter 벡터 페인팅으로 하단까지 연장하며 전경은 화면 바닥에 고정한다. 화면이 길어져도 건물 자체를 세로로 늘리지 않는다.

카테고리 변경은 장식 배경에만 220ms 크로스페이드를 적용한다. 애니메이션 감소 설정에서는 즉시 교체한다. 지속 애니메이션·패럴랙스·블러는 없다.

## 탭과 상세 화면

| 화면 | 적용 |
| --- | --- |
| 학습 | 이미지 카드 대신 투명한 스와이프 영역으로 전체 풍경을 드러낸다. 제목은 작은 밝은 표면에, 학습 단계와 Start/Resume은 읽기 쉬운 표면에 배치한다. 이전·다음과 페이지 인디케이터를 유지한다. |
| 홈 | 작은 풍경 배너를 없애 이어하기 카드를 줄였다. 활성 풍경 이름을 표시하고 카드 사이·바깥 여백에서 배경이 연결된다. |
| 단어장 | 검색창과 기존 아코디언·목록을 배경 위에 배치한다. 정보가 많은 목록은 96~97% 불투명 표면으로 보호한다. |
| 간판 | 3열 원본 사진 그리드를 유지한다. 사진 아래 글자도 같은 밝은 표면으로 감싸고, 그리드 간격으로 풍경을 드러낸다. |
| 설정 | 밝은 설정 카드와 작은 섹션 제목 표면으로 읽기·조작 영역을 보호한다. 카드 사이와 화면 가장자리에서 풍경이 이어진다. |
| 상세·관련 학습 | `RPage` 및 기존 `GanpanAppBar`의 배너를 제거했다. 공통 전역 배경을 사용하며 사진·학습 콘텐츠·라우팅·SOS 동작을 유지한다. 단어 하단 시트는 높은 불투명도로 정보를 보호한다. |

## 에셋

기존 `assets/learning_scenes/{id}.svg` 8개와 `tool/generate_learning_scenery.py`의 식물 벡터를 재사용했다. 원본 파일은 변경하지 않았다. 음식점 골목, 카페 거리, 교통 정류장, 쇼핑 거리, 숙소, 길찾기 골목, 관광 한옥, 일상 거리의 주요 구조물과 한국어 간판을 그대로 공유한다.

`tool/compose_scenery_layers.py`가 원본을 하늘·원경·주요 풍경·전경으로 나눈다. `assets/learning_scenes/layers/`에 32개 SVG(합계 159,220바이트)를 생성하고, `lib/theme/scenery_palette.dart`에 원본 색상을 기록한다. 탭마다 아트를 복제하지 않는다. 전경에는 기존 식물 벡터를 추가 배치해 세로 화면 하단과 연결했다. 새 로고·마스코트·외부 이미지·의존성은 추가하지 않았다.

재생성 명령(Flutter 프로젝트 폴더 기준):

```powershell
python -X utf8 tool/compose_scenery_layers.py
```

## 상태·데이터 보존

기존 `CategoryThemeController`, 카테고리 ID, `ganpan.visual.category.v1` 저장 키와 직렬 저장 방식을 유지했다. 테마 선택은 콘텐츠 필터와 독립적이다. `IndexedStack`을 유지하여 탭의 검색·필터·스크롤 상태가 보존된다. 학습 진도, 저장 데이터, 6개 로케일 리소스, 서비스·서버·인증 코드는 변경하지 않았다.

## UI UX Pro Max 활용

`.agents/skills/ui-ux-pro-max/SKILL.md`를 읽고 저장소 루트에서 다음 검색을 실행했다.

```powershell
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'immersive illustrated layered scenery' --domain style -n 2
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'background content contrast' --domain ux -n 2
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'responsive layout constraints' --stack flutter -n 2
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'layered scenery storytelling' --domain style -n 1
```

레이어를 통한 깊이감과 이야기 공간 구성, 콘텐츠 대비, LayoutBuilder 기반 반응형 배치를 적용했다. 검색의 Parallax Storytelling 제안은 레이어 구성에만 참고했다. 기존 아이보리·청록 색상과 폰트, 읽기 쉬운 모바일 UI를 우선하며 패럴랙스 동작은 적용하지 않았다. 스킬을 에셋 생성 도구로 취급하지 않았다.

## 검증과 한계

- `flutter analyze --no-pub`: 이슈 없음.
- `flutter test --no-pub test/category_theme_test.dart test/learning_scenery_test.dart test/ui_refresh_test.dart`: 9개 통과.
- 8개 카테고리의 32개 SVG가 Flutter SVG 로더에서 컴파일되는 것을 확인했다.
- 전체 화면 배경 범위, 스크롤 중 배경 고정, 탭 전환 시 같은 배경 객체 유지, 빠른 선택·복원·기존 저장 키 보존, 검색·필터·스크롤 상태, 상세 화면·원본 사진·TTS·SOS를 검증했다.
- 390px 세로, 320px 세로의 2배 글꼴, 844×390 가로에서 레이아웃 예외 없이 탭과 SOS를 조작했다. 320px에서도 8개 카테고리의 학습 버튼 접근을 확인했다.
- 실제 Flutter 렌더링으로 음식점 테마의 5개 탭 합성 미리보기 1장만 확인했다(`build/immersive-world-preview.png`). 임시 캡처용 테스트는 제거했다.

Windows Flutter 분석기의 한글 경로 처리 문제를 피하기 위해 동일 폴더를 가리키는 임시 ASCII junction에서 명령을 실행했다. 별도 복제나 worktree, SDK 수정은 없다.

가로 화면에서는 건물을 과도하게 확대하지 않아 중앙에 풍경이 모이고 좌우 여백이 넓어진다. 정보 밀도가 높은 단어장·설정은 읽기 표면이 풍경 일부를 가린다. 원본 8개 풍경은 모두 사용 가능하지만, 이번에는 8개 테마×5개 탭 전체 시각 회귀나 Android 실기기·ADB·Playwright·전체 E2E를 수행하지 않았다. 실제 기기별 시스템 바 표현은 추가 확인 범위다.
