# 카테고리 풍경 전역 공유 · 2026-11-01

선행 작업 `3e2ee07`의 SVG 8개를 그대로 재사용한다. 에셋 복제·재제작,
패키지 추가, 콘텐츠 필터 변경, 저장 데이터 마이그레이션은 하지 않았다.

## 디자인 근거

UI UX Pro Max의 기존 디자인 방향을 유지하며 다음 검색을 실제 실행했다.

```powershell
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'illustrated mobile educational' --domain style -n 2
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'contextual theming consistent system' --domain ux -n 2
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'state preservation' --domain ux -n 2
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'layered background visual hierarchy' --domain ux -n 2
python -X utf8 .agents/skills/ui-ux-pro-max/scripts/search.py 'responsive state preservation' --stack flutter -n 3
```

Material 3의 색조 표면, 충분한 텍스트 대비, Flutter LayoutBuilder·공유 상태
지침을 적용했다. Contextual theming 검색에는 직접 맞는 항목이 없어 기존
상태 보존 지침과 Flutter 공유 상태 검색을 기준으로 판단했다. 아이보리·청록
브랜드와 48dp 조작 영역을 유지하고, 복잡한 풍경 위에 본문을 겹치지 않는다.

## 상태와 공통 데이터

- `theme/category_theme.dart`: 기존 `travelCategories`를 참조하는
  `CategoryVisuals`가 카테고리·SVG 경로·대표색·보조색·배경색의 공통 원본이다.
  기존 `R`의 색상 배열도 이 데이터를 참조한다.
- `CategoryThemeController`는 기존 SharedPreferences에
  `ganpan.visual.category.v1` 하나만 별도로 저장한다. 학습 위치·진도·검색·필터와
  별개이며, 잘못되거나 사라진 ID는 첫 카테고리 음식점으로 안전하게 복원한다.
  유효하지 않은 원래 값은 명시적 선택 전까지 덮어쓰지 않는다.
- 화면 선택은 즉시 반영하고 저장은 직렬화한다. 빠른 연속 선택의 마지막 값이
  유지되며 저장 실패는 마지막 요청에만 표시한다. 기존 번역 문구로 재시도한다.
- `CategoryThemeScope`는 Navigator 바깥의 InheritedNotifier다. MaterialApp과
  라우트를 다시 만들지 않고 배경을 사용하는 위젯에 변경을 전달한다.
- 메인 화면은 IndexedStack을 유지한다. 배경 변경 시 다른 탭의 State,
  검색 입력·필터·스크롤 위치를 교체하거나 초기화하지 않는다.

## 화면 적용

`widgets/category_scenery.dart`의 `SceneryUse`에 크롭 위치·높이·농도를 모았다.
`LearningScenery`는 같은 SVG를 전체 또는 크롭된 뷰로 그린다.

| 화면 | 같은 풍경을 사용하는 방식 |
|---|---|
| 학습 | 전체 풍경 PageView. 카테고리 변경을 공통 상태에 저장 |
| 단어장 | 76dp 상단 거리·건물 부분. 검색과 단어 목록은 별도 불투명 영역 |
| 홈 | 이어하기 카드의 132dp 풍경. 활성 풍경 표시와 실제 읽던 학습을 구분 |
| 간판 | 60dp 상단 원경·건물 부분. 기존 3열 사진과 필터 유지 |
| 설정 | 84dp 차분한 풍경 부분. 설정 그룹은 흰색 표면 유지 |
| 상세 | RPage·단어 시트·기존 GanpanAppBar에 48dp 공통 풍경과 배경색 적용 |

학습·간판 상세와 관련 연습 화면의 원본 사진·학습 내용은 유지한다.
SOS는 풍경 바깥의 기존 헤더 영역에 있으며, 같은 긴급 도움 라우트와 전화
확인 절차를 사용한다. 긴급 도움의 전용 강조색과 연락처는 유지한다.

풍경 전환만 200ms 교차 페이드하며, 애니메이션 감소 설정에서는 즉시 전환한다.
지속 애니메이션·블러·회전·패럴랙스는 추가하지 않았다.

## 빠른 개발 검증

- `flutter analyze --no-pub`: 오류 없음.
- 선택한 테스트 9개: 잘못된 ID fallback·기존 키 보존, 지연 저장의 직렬화와
  재시도, 5개 탭 동기화·검색/필터/스크롤 유지·재시작 복원, 상세 및 이전
  연습 앱 바·SOS, SVG 8개 컴파일, 320dp/2배 글꼴·가로 화면, 학습 재개,
  전화 앱 열기 전 확인 절차를 검증했다.
- 현지화 생성 및 정적 검사: 966개 키, 6개 로케일, 누락·오류·fallback 0개.
- 대표 교통 풍경의 홈·단어장·간판·설정만 한 장의 Flutter 미리보기로 확인:
  `build/shared-scenery-preview.png`.
- 분석은 SDK의 한글 경로 LSP 문제를 피하기 위해 같은 체크아웃의 임시 영문
  junction에서 실행했다. 복제·worktree·SDK 변경은 없다.

기존 학습·단어·간판 데이터, TTS/STT, 통역·서버·테스터 인증 코드는 변경하지
않았다. 기존 8개 아트는 모두 재사용 가능하며 필수 추가 아트는 없다.
실기기·ADB·Playwright·전체 E2E·전체 로케일 회귀·서버 QA는 수행하지 않았다.
새 크롭의 모든 카테고리×화면 조합에 대한 전체 시각 QA도 수행하지 않았다.
