# 여행 한국어 정보 구조 개편 · 2026-10-28

## 결과

실제 Flutter 앱의 하단 탭을 **학습 | 단어장 | 홈 | 간판 | 설정**으로 개편했다. 홈은 번역기·카메라 지원 안내·긴급 연락처를 우선하는 여행 도구 허브이고, 학습·단어장·간판은 동일한 카테고리 원본을 사용한다. 앱 이름, `ganpan` 패키지명, Android application ID, iOS 번들 식별자는 변경하지 않았다.

## 1. 기존 구조 분석

- Flutter 3.47.7 / Dart 3.13.5, Material 3, `Navigator` / `MaterialPageRoute` 기반이다. 기존 `SignHome`은 `IndexedStack`으로 Learn / Collection / Home / Interpreter / My를 유지했다.
- 상태는 `ChangeNotifier`인 `LearningStore`, `PathStore`, `TravelStore`, `LocaleController`, `VoiceService`가 담당한다. 새 상태 관리·라우팅 라이브러리를 도입하지 않았다.
- `content.dart`의 여행 단어 26개와 `travel_store.dart`의 추가 표현 4개가 여행 기본 표현 30개를 구성한다. `data/signs.dart`에는 간판 표현 10개가 있고, 이미지 6장을 공유한다.
- 기존 단어의 Restaurant / Transport / Stay 등의 분류, 간판의 Cafe / Food / Convenience / Street 등의 분류, 단계 학습의 6개 분야가 서로 달랐다.
- 기존 학습은 6개 분야·28개 스테이지의 문제풀이와 별도의 사진 덱·스와이프·Undo·학습 재개 기능이다. Collection, 복습, 여행 단어 연습, 저장한 번역도 구현되어 있었다.
- 사진은 실제 촬영본이 아닌 기존 AI 간판 예시다. 이 출처 표시를 유지했다.
- TTS/STT는 기기 서비스다. 한국어 음성 선택·속도·볼륨·오류 안내·화면 전환 및 백그라운드 중단을 재사용했다.
- 번역은 기존 Android ML Kit의 한국어↔영어 방식이다. 두 마이크, 키보드, 언어 방향 전환, 대화 결과, 복사·저장, 자동 읽기를 변경하지 않았다. Web/iOS 번역 미지원 안내도 유지했다.
- 카메라 촬영·OCR 구현과 카메라 권한 선언은 없다. 기존 웹 시연 문서도 카메라 인식이 연결되지 않았다고 명시한다.
- 긴급 도움에는 경찰 112, 소방·구급 119, 한국어 긴급 표현, 번호 확인 대화상자와 `tel:` 전화 앱 열기·실패 안내가 있었다.
- 영속 저장은 SharedPreferences다. 기존 자동화 검증은 Flutter 단위·위젯 테스트이며 웹·Android 빌드를 지원한다.

## 2. 실제 화면과 탐색

| 영역 | 동작 |
| --- | --- |
| 학습 | 공통 카테고리 → 단어 → 간판 → 간단한 문장 → 상황별 대화. 단계 칩으로 자유 이동 가능 |
| 단어장 | 공통 카테고리 → 해당 카테고리 안에서 검색 → 단어 상세·예문·로마자·TTS·암기/복습 표시 |
| 홈 | 번역기, 준비 중임을 명시한 카메라 안내, 이름과 번호가 보이는 긴급 도움, 보조 학습 바로가기 |
| 간판 | 공통 카테고리 → 이미지 카드 목록·검색 → 상세 → 해당 간판의 STEP 2로 직접 이동 |
| 설정 | 기존 설정 패널, 표시 언어·음성·로마자·기존 학습 설정·개인정보·앱 정보, 기존 학습 기록과 도구 진입점 |

새 카테고리 화면은 하단 탭 안에 각각 독립된 Navigator를 둔다. 탭 전환은 검색·목록 위치·상세 화면을 유지한다. Android 뒤로 가기는 현재 탐색 스택을 먼저 되돌리고, 카테고리 첫 화면에서 누르면 중앙 홈으로 돌아간다.

간판 학습은 `categoryId`와 `initialSignId`를 모두 전달한다. 간판 상세를 연 탭의 탐색 스택에 학습 화면을 쌓으므로 뒤로 가면 해당 상세와 이전 목록으로 돌아간다. 진입 시 STEP 2를 선택하고 해당 간판까지 스크롤한다.

홈과 설정도 탭 안에 AppBar를 두어, 다른 탭에서 레이아웃 높이가 바뀌면서 홈 스크롤 위치가 변하는 문제를 방지했다. 기존 SafeArea, 화면 최대 폭 680px, 큰 글자에서의 하단 탐색 대응을 유지했다.

## 3. 공통 카테고리와 데이터 관계

`data/travel_catalog.dart`의 `travelCategories`가 세 탭의 유일한 카테고리 원본이다. 화면 명칭은 기존 4개 언어 번역 체계를 거치며, 내부 ID는 번역하지 않는다.

| 내부 ID | 표시 분류 | 단어·표현 참조 | 간판 참조 |
| --- | --- | ---: | ---: |
| restaurant | 음식점/식당 | 7 | 5 |
| cafe | 카페 | 7 | 5 |
| transport | 교통 | 5 | 2 |
| shopping | 쇼핑 | 6 | 4 |
| stay | 숙박 | 4 | 0 |
| directions | 길찾기 | 9 | 4 |
| sightseeing | 관광 | 4 | 0 |
| everyday | 일상 표현 | 6 | 0 |

`travelMemberships`는 기존 콘텐츠 ID에서 여러 카테고리 ID를 참조하는 다대다 관계다. 예를 들어 `takeaway`와 `sign:takeaway`는 각각 음식점과 카페에서 같은 원본 객체를 참조한다. 원본 단어 30개·간판 표현 10개를 복제하거나 삭제하지 않았으므로 위 참조 수의 합은 원본 개수와 다르다.

문장은 해당 카테고리 단어의 기존 `example` / `translation`을 재사용하고 같은 문장은 중복 표시하지 않는다. 대화는 기존 예문 참조와 짧은 신규 문맥 발화를 조합한 8개 학습용 예시다. 실제 녹취로 표현하지 않으며, 별도 단어·간판 데이터로 복제하지 않는다. 역할과 뜻을 구분하고 발화별 한국어 TTS를 연결했다.

기존의 관광·일상 콘텐츠를 버리지 않기 위해 두 분류를 유지했다. 학교·은행·병원 등의 새 생활 영역이나 대량 콘텐츠는 추가하지 않았다.

## 4. 기존 기능과 저장 데이터 보호

다음 저장 키와 스키마를 변경하지 않았다. 새 읽기 학습에 강제 진도·퀴즈·점수를 추가하지 않았고 저장 마이그레이션이 필요하지 않다.

- `ganpan.learning.v1` / `ganpan.learning.v2`: 기존 카드·세션·복습·퀴즈·설정과 기존 이전 정책
- `ganpan.path.v1`: 기존 스테이지·해금·문제 진행·완료 기록
- `ganpan.travel.v1`: 저장 번역·여행 단어 암기 및 복습
- `ganpan.ui.locale.v1`: 표시 언어
- `ganpan.interpreter.autoTts.v1`: 통역 자동 읽기

단어 상세의 암기·복습 버튼은 기존 `TravelStore.mark()`와 원래 단어 ID를 사용한다. 임의의 즐겨찾기 스키마를 만들지 않았다. 저장 번역은 **단어장 → 저장한 번역·기존 단어 연습**에서 기존 화면 그대로 접근한다.

기존 스테이지는 학습의 **기존 단계 학습**, 기존 Collection/덱/퀴즈/세션은 단어장의 **기존 학습 모음** 또는 설정에서 접근한다. 복습·기록·기존 대시보드·발음 연습도 보존했다. 새 카테고리 학습에는 기존 문제 해금 조건을 적용하지 않는다.

없는 카테고리·잘못된 단어/간판 ID는 안내 화면으로 처리한다. 콘텐츠 유형이 비어 있어도 다른 학습 단계에 접근할 수 있다. `SignPhoto`는 누락 경로뿐 아니라 null 이미지도 대체 화면으로 처리한다.

## 5. 홈의 지원 범위

- **번역기:** 홈에서 기존 `InterpreterPage`를 연다. 원래 Android 한국어↔영어 모델·입력·출력·음성·저장을 재사용한다.
- **카메라:** 홈에 **카메라 · 준비 중**으로 표시한다. 누르면 촬영·인식 미지원 안내와 기존 간판 도감·수동 번역 진입점을 제공한다. 새 촬영·OCR·사진 저장·카메라 권한 요청은 이번에 구현하지 않았다. 가짜 촬영 결과를 만들지 않는다.
- **긴급 도움:** 기존 두 연락처를 `emergencyContacts`로 공유한다. 홈과 상세가 같은 명칭·번호를 사용한다. 실제 전화 앱 열기는 기존 확인 대화상자 이후에만 시도하고, 실패하면 수동 번호 안내를 표시한다. 자동 테스트는 전화 앱 연결을 mock 처리하여 실제 전화하지 않았다.

## 6. 주요 파일

- `lib/data/travel_catalog.dart`: 공통 분류·참조·예문·대화
- `lib/screens/category_pages.dart`: 카테고리 탐색, 단어/간판 상세, 4단계 읽기 학습
- `lib/screens/travel_tools_home.dart`: 여행 도구 허브·카메라 지원 안내
- `lib/screens/sign_home.dart`: 5개 탭, 탭별 탐색 스택·뒤로 가기·기존 기능 연결
- `lib/widgets/travel_content.dart`: 분류 시각 정의·공통 화면·단어·음성 상태
- `lib/widgets/sign_photo.dart`: null/누락 이미지 대응
- `lib/screens/emergency_page.dart`: 기존 연락처를 홈과 공유
- `tool/travel_messages.tsv`, 기존 생성기·ARB·생성 Dart: 새 문구의 4개 언어 번역, 한국어 탭명 ‘학습’
- `test/category_navigation_test.dart`, `test/travel_catalog_test.dart`: 새 구조 회귀 테스트
- 기존 UI 테스트: 바뀐 탭·보조 화면 진입점에 맞게 갱신
- `tool/serve_web.py`: Windows의 JS MIME 설정과 관계없이 로컬 웹 실행

## 7. 검증 결과

| 검증 | 결과 |
| --- | --- |
| 전체 `flutter test --no-pub` | **239개 통과** |
| `flutter analyze lib test` | **No issues found** |
| `flutter build web --no-web-resources-cdn` | **통과** |
| Android debug APK 빌드 | **통과** · 설치/실기기 실행은 미검증 |
| `git diff --check` | **통과** |
| 실제 Chromium, 390×844 한국어 화면 | 홈·카메라 지원 안내·번역기 미지원 안내·긴급번호 확인/취소·카테고리·간판 목록/상세·정확한 간판 학습 위치·TTS 완료 이벤트 확인 |
| 실제 Android/iOS 설치·음성 청취 | **미검증** |

핵심 회귀 검증은 탭 순서·공통 분류·카테고리 검색·단어 상세·발화별 TTS·간판 직접 학습·탭 복귀·시스템 뒤로 가기·저장 데이터 보존·잘못된 ID·null/누락 이미지·빈 학습 단계·홈 도구를 포함한다. 새 상세/학습 화면은 4개 언어 각각 320px·2배 글자에서 확인했다. 루트 화면은 320×568 / 390×844 / 1280×960 및 큰 글자·안전 영역에서도 검사했다.

기존 UI 테스트는 의도적으로 바뀐 탭과 보조 화면 진입점을 따라가도록 갱신했다. 기존 QA 회귀 테스트의 오래된 fixture도 학습 전 퀴즈 생성, 자동 번역되는 임시 제목, 현지화된 뒤로 버튼 탐색에 맞게 수정했다. 저장·음성·번역·단계 학습 구현을 이 테스트들에 맞춰 변경하지 않았다.

프로젝트 전체 `flutter analyze`에는 이번 수정 전부터 있던 `tool/qa_p1_p2_check.dart`의 상대 lib import 안내 4개가 있다. 관련 없는 도구 파일은 수정하지 않았고 앱/테스트 범위를 별도로 통과시켰다. 웹 빌드의 Wasm 사전 검사에는 기존 `flutter_tts`의 JS interop 경고가 있으나 일반 JavaScript 웹 빌드는 성공했다. Wasm 빌드를 검증했다고 주장하지 않는다.

스크린샷과 실행 로그는 저장소의 `output/playwright/` 아래에 보관한다. 브라우저의 음성 완료 이벤트는 실제 휴대폰의 음질·정확도 청취 검증을 뜻하지 않는다.

## 8. 실기기에서 확인할 사항

자동 검증과 브라우저 확인으로 실제 Android/iOS 검증을 대신하지 않는다.

1. Android에서 앱 설치/업데이트 후 기존 설정·스테이지·저장 번역이 남아 있는지 확인한다. 실제 설치본의 서명 호환성은 별도 확인이 필요하다.
2. 기기 한국어 TTS 음성·속도·볼륨·스피커 출력과 앱 전환 시 중단을 청취한다.
3. Android의 번역 모델 최초 다운로드, 오프라인 한국어↔영어 번역, 마이크 권한·인식 결과·결과 저장을 확인한다.
4. 제스처/시스템 뒤로 가기, 디스플레이 컷아웃, 키보드, 큰 글자에서 탐색한다.
5. 긴급번호 확인에서 취소가 안전하게 작동하는지 확인한다. 이번 검증에서는 실제 긴급전화 연결을 수행하지 않았다.
6. iOS 빌드·서명·기기 실행은 Windows에서 검증하지 않았다. 기존 번역 엔진도 iOS는 지원하지 않는다.

카메라 촬영·인식, 신규 실사진 확보, 새 학습 진도 저장은 미구현 범위다. 0개인 간판 분류에는 기존 예시를 임의 생성해 채우지 않았다.

## 9. 로컬 실행

설치된 SDK: `C:\Users\aruuu\.codex\tools\flutter-3.47.7\bin\flutter.bat`.

프로젝트의 `flutter_app` 폴더에서:

```powershell
# Flutter로 개발 실행
& 'C:\Users\aruuu\.codex\tools\flutter-3.47.7\bin\flutter.bat' run -d chrome

# 이미 빌드된 웹 시연본 실행
python tool/serve_web.py
```

웹 주소는 `http://127.0.0.1:8788`이다. 서버는 127.0.0.1에만 바인딩한다. 원격 push·배포는 수행하지 않았다.

Android 개발/시연용 APK는 `build/app/outputs/flutter-apk/app-debug.apk`다. 용량은 208,997,755바이트이며 SHA-256은 `9ba2edaeab129ced112534073a70b56f751cc41005090c842fd453c3e37735d8`이다. 기기에 설치하지 않았고 release 배포용 파일을 만들지 않았다.

Windows 한글 경로에서 `flutter analyze`의 LSP 초기화 오류가 발생하여, 파일을 이동하지 않고 `subst R:` 경로 별칭을 사용해 검사·웹 빌드했다. Android는 R:와 Pub 캐시의 C:가 달라 Kotlin 캐시 오류가 발생했으므로, 같은 C: 드라이브의 경로 별칭 `C:\Users\aruuu\.codex\tools\ganpan-travel-workspace`에서 아래 명령으로 성공했다. 두 별칭 모두 원래 저장소를 가리키며 별도 체크아웃이 아니다. 빌드 옵션을 프로젝트 설정 파일에 영구 추가하지 않았다.

```powershell
Set-Location 'C:\Users\aruuu\.codex\tools\ganpan-travel-workspace\flutter_app'
& 'C:\Users\aruuu\.codex\tools\flutter-3.47.7\bin\flutter.bat' build apk --debug --no-pub --android-project-arg=kotlin.incremental=false --android-project-arg=android.overridePathCheck=true
```

## 10. Git 상태

- 시작 브랜치: `codex/conversation-interpreter`, 기준 HEAD `1a276cd`.
- 작업 브랜치: `codex/travel-category-structure`.
- 구현 체크포인트: `973c5ab` — `refactor: share travel categories and add travel tools hub`.
- 문서 체크포인트는 이 보고서와 앱 README만 포함한다. 최종 해시는 `git log -1`로 확인할 수 있다.
- 루트 `README.md`, `docs/ANDROID_DEVICE_TEST.md`의 기존 수정과 QA/지시문/tts-lab 등의 기존 미추적 파일은 변경하거나 커밋하지 않았다. 이번 작업 파일은 Flutter 앱 안에서만 커밋했다.
- 앱 이름·식별자·원본 콘텐츠·이미지·저장 구현·음성 엔진·번역 엔진 파일은 그대로 유지했다. `reset`, `clean`, `stash`, `rebase`, force push, 원격 push, 배포는 사용하지 않았다.
