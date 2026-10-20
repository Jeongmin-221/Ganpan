# Ganpan 다국어 UI 구현·검증

기준: 코드 체크포인트 `4f45857` (2026-10-21). 이번 작업에서는 APK를 빌드하지 않았다.

## 언어와 범위

| 표시 언어 | 앱 locale | 정적 ARB 메시지 | 적용 |
|---|---|---:|---|
| English | en | 569/569 | UI·학습 의미·안내·오류 |
| 简体中文 | zh-CN | 569/569 | UI·학습 의미·안내·오류 |
| 日本語 | ja | 569/569 | UI·학습 의미·안내·오류 |
| 한국어 | ko | 569/569 | UI·설명형 뜻·안내·오류 |

Home, Learn, Collection, Review, My, Settings, Interpreter, Travel Vocabulary, 덱 상세·미리보기, 사진 학습, 스테이지, 퀴즈, 결과·피드백, 긴급 도움, 음성 인식 비교를 연결했다. 별도 온보딩 화면은 기존 앱에 없다.

- 기기 기본 언어를 사용한다. en/zh/ja/ko 이외의 언어는 영어로 표시한다. 중국어 지역 변형도 간체 중국어로 통일한다.
- 사용자가 메뉴에서 선택하면 즉시 적용되고 `ganpan.ui.locale.v1`만 별도로 저장한다. 저장 실패는 안내한다. 언어 메뉴는 공통 앱 바에 한 번 표시한다. 작은 화면·큰 글꼴에서는 현재 언어 코드를 보여 준다.
- 기존 6분야·28스테이지, 간판 10개, 기본 여행 표현 30개를 유지한다. 한국어 학습 원문과 로마자 표기는 변경하지 않았다.
- 한국어 뜻은 설명형이다. 예: 약국 → 약을 판매하는 곳. 한국어 문장 완성 문제에서는 완성 문장에 해당하는 뜻을 숨기고 빈칸 안내를 표시한다.
- 채점은 콘텐츠 ID로 비교한다. 이전 영어/한국어 canonical 답안은 호환을 위해 보관하고, 스테이지·일반 퀴즈 JSON에는 `answerIds`를 추가했다. 이전 기록은 ID 필드 없이 읽을 수 있고, 새 ID가 원문과 불일치하면 복구 안내를 표시한다.
- 앱 언어와 학습 음성 언어는 별개다. 학습 TTS는 ko-KR, 통역기의 영어 TTS는 en-US다. STT/통역 엔진 언어는 기존 한국어↔영어를 유지한다. 사용자 입력·실제 번역 결과는 UI 번역 대상으로 처리하지 않는다.

## 번역 파일 유지보수

Flutter 공식 flutter_localizations + intl + gen_l10n을 사용한다. `lib/l10n/app_*.arb`가 검수 가능한 정적 번역 파일이며 `generated/`는 Flutter가 생성한다. 간체 중국어는 Flutter의 기본 중국어 delegate용 `app_zh.arb`로 관리하고 앱 지원 locale은 zh-CN으로 제한한다.

`UiMessages`와 공통 `LText`는 기존 화면의 const 구성과 canonical 데이터·저장 문자열을 유지하며 ARB 메시지를 조회한다. 동적 안내는 ARB 문자열 매개변수로 처리한다. 알 수 없는 원문은 원문을 유지한다. 따라서 새 화면 문구를 추가할 때는 카탈로그에도 반드시 추가해야 한다.

초기 추출 원문·번역은 `tool/english_inventory.json`, `tool/translations.tsv`, `tool/generate_localization.py`에 있다. 일괄 재생성은 ARB를 덮어쓰므로 번역 수정은 TSV/생성 도구와 함께 반영한다. 그다음 실행:

```powershell
cd C:\Projects\Ganpan\flutter_app
python -X utf8 tool/generate_localization.py
flutter gen-l10n
flutter analyze
flutter test
flutter run
```

새 ARB 키는 기존 키와 충돌하지 않게 추가한다. 기존 메시지 번호를 재배열하거나 원문 inventory를 다시 추출해 덮어쓰지 않는다. 영어는 데이터 호환을 위한 원문 조회에도 사용하므로 원문 변경 시 기존 저장 기록의 표시도 검토한다.

## 자동 검증

- `flutter analyze`: 오류·경고 없음.
- `flutter test`: **159개 통과**. 기존 141개 회귀 테스트 + 새 다국어 18개.
- 4개 ARB의 메시지 키 완전 일치.
- 기기 언어 초기값·미지원 언어 fallback·4개 메뉴 선택·재생성 시 설정 복원·별도 저장 키.
- 각 언어에서 6분야·28스테이지 및 여행 표현의 선택지 중복 없음·정답 ID가 하나만 존재함.
- 학습 의미·예문 뜻·간판 상황/설명 카탈로그 포함. 한국어 의미가 한국어 문제 원문과 같지 않음.
- 학습 도중 언어 변경 후 선택 답안·제출 결과 보존. 기존 canonical 답안 복원 및 새 ID 메타데이터 복원.
- 언어 설정 변경 후 한국어/영어 TTS의 ko-KR/en-US 호출 유지(모의 플러그인).
- 각 언어의 주요 5개 탭: 320px에서 1배·2배 글꼴, 레이아웃 예외 없음.
- 각 언어의 설정·통역·여행 단어장·긴급 도움·음성 비교·덱 상세·사진 학습·여행 표현 학습·문장 스테이지: 320px, 2배 글꼴, 레이아웃 예외 없음.
- 한국어 빈칸 문제에 완성된 정답 문장이 미리 노출되지 않음.

## 번역 누락과 한계

등록한 UI/학습 메시지의 ARB 누락: **0개**. 초기에 추출한 항목 중 37개는 `tool/localization_exclusions.json`에 별도 기록했다. 내부 진단·상태 검사 문자열 31개, 로마자 3개, 분해해서 각각 번역하는 합성 표현 3개다. 학습 대상 한국어, 로마자, 브랜드명, 사용자 저장 번역 원문은 번역 누락에 포함하지 않는다.

번역은 정적 초안이며 중국어·일본어 원어민의 언어 품질 검수는 수행하지 않았다. 자동 검증은 선택지 중복·동일 정답·카탈로그/레이아웃을 확인하며 문화적 자연스러움을 보증하지 않는다.

실제 Android/iOS 기기에서 TTS 음성 출력·STT 마이크·시스템 글꼴 크기·오프라인 글꼴·ML Kit 번역은 이번에 실행하지 않았다. 플러그인 호출 테스트를 실제 음성 출력 성공으로 보지 않는다. 통역 Web 미지원 안내는 유지된다. Web 빌드의 flutter_tts 기존 Wasm 호환 경고는 일반 JavaScript 빌드 성공과 별도로 남아 있다.

## 브라우저 화면 검증

`flutter build web` 성공. http://localhost:5180/ 실제 렌더링에서 4개 언어 전환과 5개 탭을 확인했다. 각 언어의 현재 탭 선택 상태를 확인하고 총 20장의 PNG 및 접근성 텍스트를 저장했다. 중국어·일본어 글리프와 줄바꿈을 실제 화면에서 확인했다. 브라우저 캡처 크기는 594×884이며 320px·큰 글꼴 검증은 위 Flutter 위젯 테스트로 수행했다.

브라우저 재로드 후 한국어 선택과 기존 학습 기록(완료 스테이지 1개, 수집 5개)이 유지되는 것을 확인했다. 학습 판정이나 복습 데이터를 변경하지 않고 표시 언어만 변경했다.

| 언어 | Home | Learn | Collection | Review | My |
|---|---|---|---|---|---|

| English | [Home](screenshots/localization/en-home.png) | [Learn](screenshots/localization/en-learn.png) | [Collection](screenshots/localization/en-collection.png) | [Review](screenshots/localization/en-review.png) | [My](screenshots/localization/en-my.png) |
| 简体中文 | [Home](screenshots/localization/zh-CN-home.png) | [Learn](screenshots/localization/zh-CN-learn.png) | [Collection](screenshots/localization/zh-CN-collection.png) | [Review](screenshots/localization/zh-CN-review.png) | [My](screenshots/localization/zh-CN-my.png) |
| 日本語 | [Home](screenshots/localization/ja-home.png) | [Learn](screenshots/localization/ja-learn.png) | [Collection](screenshots/localization/ja-collection.png) | [Review](screenshots/localization/ja-review.png) | [My](screenshots/localization/ja-my.png) |
| 한국어 | [Home](screenshots/localization/ko-home.png) | [Learn](screenshots/localization/ko-learn.png) | [Collection](screenshots/localization/ko-collection.png) | [Review](screenshots/localization/ko-review.png) | [My](screenshots/localization/ko-my.png) |

![4개 언어 주요 화면 비교](screenshots/localization/overview.jpg)
