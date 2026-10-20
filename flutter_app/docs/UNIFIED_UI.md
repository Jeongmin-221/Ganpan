# Home 분리 및 앱 전체 UI/UX 통합 개편

검증일: 2026-10-20. Flutter 초기 개발 앱의 UI 개선 결과이며, 최종 제출·배포 승인을 의미하지 않는다.

## 정보 구조와 구현

| 탭 | 역할과 실제 연결 |
| --- | --- |
| Home | 기본 진입. 선택 분야·현재 단계·진행률·직접 이어하기, 학습한 현재 분야 단어 최대 4개, 오늘 답변/통과 단계/복습 수, 복습 진입 |
| Learn | 기존 한국 마을 경로·6개 분야·28개 단계 유지. 외부에서 선택 분야가 바뀌면 해당 경로에 반영 |
| Collection | 분야 필터, 학습한 항목 필터, 사진 그리드와 단어 목록, 상태·상세·TTS. 미학습 항목은 해당 Learn 분야로 이동 |
| Review | 실제 예정·복습 표시 카드 요약, 분야·사진/단어·학습 상태 필터, 복습 시작·퀴즈·빈 상태 |
| My | 실제 단계/분야 진도, 완료 단계, 학습·퀴즈 이력, 설정·기존 도구·앱 정보 |

Home의 See all은 현재 분야 및 학습 완료 필터를 적용한 Collection으로 이동한다. Continue learning은 경로 화면을 한 번 더 누르게 하지 않고 해당 단계 문제로 진입하며, 진행 중 답변을 재개한다. 분야 완료 시 재학습을 제공한다. Collection의 Free practice decks는 기존 덱 상세, 미리보기, 사진 학습, 스와이프, 5초 Undo, 미완료 세션을 보존한 별도 경로다.

공통 CozyColors·ThemeData·CozySurface/Header/Section/Empty/Metric/FieldChips와 정적인 벡터 장식을 사용한다. 크림 배경, 파랑 브랜드, 민트·복숭아 보조색, 종이색 표면과 둥근 모서리를 통일했다. Learn의 마을 경로 배치는 유지했다. 상세 시트, 복습 학습의 단어/예문, 설정, 통계에도 같은 표면·타이포그래피를 적용했다. 별도 대형 이미지 자산이나 자동 애니메이션은 추가하지 않았다.

IndexedStack/PageStorage로 탭별 위치와 상태를 보존한다. 보조 탭에서 뒤로가면 Home으로 돌아온다. 넓은 화면은 콘텐츠와 내비게이션 폭을 제한하고, 큰 글꼴에서는 그리드 열 수와 하단 레이블 배치를 조정한다. 아이콘의 탭 의미는 접근성 정보에 유지한다.

## 실제 데이터와 호환성

- 학습 카드 ID, 기존 저장 키·버전, 단계 구성·80% 통과 기준, 해금 정책, 복습 예정일 계산은 유지했다.
- 단계 응답에 선택적 answerDates/finishedAt, 일반 퀴즈에 선택적 answerDates만 추가했다. 과거 JSON은 값이 없어도 읽힌다. 중복 응답은 날짜나 집계를 늘리지 않는다.
- Home 오늘 답변은 날짜가 있는 문제 응답 수, 오늘 단계는 당일 통과한 고유 단계 수다. My의 일별 활동은 기존 고유 카드 활동 기준이므로 서로 다른 단위다.
- 날짜가 없는 과거 답변·완료 기록의 시각을 추정하지 않는다. 해당 이력이 있으면 Home에 Dated answers only 안내를 표시한다. 기존 누적 진행률은 그대로 보존한다.
- Home 어휘는 현재 분야에서 실제 학습한 한국어만 보여주며 같은 문구를 중복 표시하지 않는다. Collection은 원래 카드 ID별 항목을 유지한다.
- 기획 DOCX, 웹 프로토타입, 사진 자산, 교육 콘텐츠, 음성 서비스 구현은 수정하지 않았다. 계정·가짜 XP·가짜 번역을 추가하지 않았다.

## 검증 결과

| 항목 | 결과와 범위 |
| --- | --- |
| flutter analyze | 통과, No issues |
| flutter test | 88개 통과: 기존 73개 유지 + 데이터 6개 + 통합 UI 9개 |
| flutter build web | JS 빌드 성공. flutter_tts의 Wasm dry-run 호환 경고는 남아 있음 |
| 데이터 테스트 | 로컬 자정·중복 응답·이전 JSON·날짜 복원·분야 완료·누적/오늘 집계 분리 |
| UI 테스트 | 5탭/뒤로가기, 직접 이어하기, 필터·상세·TTS 호출, 미학습 분야 이동, 복습 저장, 완료 분야 재학습, 스크롤 보존 |
| 반응형 자동 검사 | 320×568, 360×800, 390×844, 430×932, 1280×960 및 글꼴 1배/2배. 모든 루트 탭과 설정, 넓은 화면 폭 제한 |
| 브라우저 실동작 | 5탭, Home 현재 단계 진입, See all 필터, 단어 상세, Review 진입·뜻 공개, 자유 학습 목록, 설정 변경 후 새로고침 복원 확인. 로마자 설정은 원래 켜짐으로 복구 |
| 브라우저 시각 검사 | 390×844 주요 화면, 320×568 5개 탭, 1280×960 Home/Collection/자유 학습. 넓은 화면 캡처는 논리 크기 1280×960 iframe을 브라우저에 맞춰 축소한 미리보기 |
| TTS | 실제 한국어 음성이 없는 환경의 오류 안내 확인. 성공 음성 재생은 미검증. 테스트의 TTS 호출은 mock |
| Android | adb 연결 기기 및 AVD 없음. 디버그 실행·하드웨어 뒤로가기·STT/마이크·햅틱·다이얼러 실기기 동작은 미검증 |

학습 판정·Undo·저장·퀴즈·오답 재도전 등은 기존 자동 회귀 테스트를 포함한다. 자동 테스트를 통과했다는 사실이 실제 기기의 음성·터치 품질 검증을 대신하지 않는다. 이번 작업에서 최종 APK 빌드 및 원격 push를 하지 않았다.

기존 APK SHA-256 보존 확인: `8cda639b651ece95bca7979b070e516709c008e8ecf5aca76fffe7be1e2c4028`.

## 화면 증거

모바일 캡처는 Flutter web을 해당 논리 크기 iframe에서 실행한 화면이다. Android 스크린샷이 아니다. 이전 화면은 변경 전 실제 열린 웹 앱을 캡처했으며 크기 차이 때문에 픽셀 단위 비교용은 아니다.

- 개편 전: [Learn](unified/before-learn.png), [Collection](unified/before-collection.png)
- 390×844: [Home](unified/home-390.png), [Learn](unified/learn-390.png), [Collection](unified/collection-390.png), [Review](unified/review-390.png), [My](unified/my-390.png)
- 연결 화면: [어휘 필터](unified/vocabulary-filter-390.png), [상세](unified/detail-390.png), [오늘 집계](unified/home-today-390.png), [직접 이어하기](unified/home-continue-stage-390.png), [복습 문제](unified/review-lesson-390.png), [설정](unified/settings-390.png), [설정 복원](unified/settings-restored-390.png), [TTS 미지원](unified/tts-unavailable-390.png)
- 320×568: [Home](unified/home-320.png), [Learn](unified/learn-320.png), [Collection](unified/collection-320.png), [Review](unified/review-320.png), [My](unified/my-320.png)
- 넓은 논리 화면 축소 미리보기: [Home](unified/home-wide.png), [Collection](unified/collection-wide.png), [자유 학습](unified/free-practice-wide.png)

## 변경 단위와 실행

- `ddf6760`: 실제 날짜 기록 기반 대시보드 집계 및 이전 저장 데이터 호환 테스트.
- `8c98dd9`: 공통 디자인 시스템, Home·5탭 통합, Collection/Review/My/설정/상세와 UI 회귀 테스트.
- 별도 문서 커밋: 이 보고서·README·화면 증거.

주요 파일은 lib/path/dashboard_facts.dart, lib/screens/home_dashboard.dart, sign_home.dart, collection_page.dart, learning_panels.dart, card_preview.dart, settings_panel.dart, lib/theme 및 lib/widgets/cozy_widgets.dart다. 저장 변경은 path_store.dart, models/learning.dart, learning_store.dart의 선택적 날짜 필드에 한정한다.

실행: flutter_app 디렉터리에서 `flutter pub get`, `flutter run -d chrome` 또는 연결된 Android 기기에 `flutter run -d <device-id>`. 현재 컴퓨터 Flutter 실행 파일은 `C:\Users\aruu1\.codex\tools\flutter\bin\flutter.bat`이다. 웹 확인 서버는 http://localhost:5180/ 에서 빌드 결과를 제공한다.

다음 기기 검토에서는 실제 한국어 TTS, STT 권한·미지원 처리, 제스처·햅틱, 시스템 뒤로가기, 긴급번호 확인 후 다이얼러 연결을 확인해야 한다. 이후 개발 범위는 사용자의 화면·기능 검토 결과에 따라 정한다.
