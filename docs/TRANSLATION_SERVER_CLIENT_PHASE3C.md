# Traversation — Phase 3C 자체 번역 서버 클라이언트

2026-10-31 KST · 기준 `2f22e3b` · 구현 커밋 **`70eea088f222e3365a8bfe767cca6acb6df43266`**

**모의 API 계약을 기준으로 클라이언트 구현·검증 완료. 실제 서버 연결과 Phase 3A 계약 검증은 NOT RUN이다.** 기본 빌드의 ML Kit 동작을 유지하고 개발 설정으로 서버 번역을 선택할 수 있게 했다. 서버 공개·배포·실기기 검증은 수행하지 않았다.

## 1. 기존 프로젝트 조사와 보존 범위

| 항목 | 확인한 기존 구조 / 이번 처리 |
| --- | --- |
| 현재 통역 UI | `reference/reference_tools.dart`의 `ReferenceTranslator`. EN→KO 초기 입력 방향, 대화 말풍선·직접 입력·두 마이크·복사·수동 저장을 유지 |
| 기존 통역 페이지 | `screens/interpreter_page.dart`도 같은 서비스를 사용. KO→EN 초기 방향, 키보드 패널·자동 읽기·다시 시도·초기화 유지 |
| 상태 관리 | 두 화면의 `ConversationController` 재사용. 대화는 세션 메모리에 보관하고 저장은 기존 버튼으로만 수행 |
| ML Kit | 기존 `TranslationEngine` / `DeviceTranslationEngine` 재사용. 모델 확인/다운로드·번역·translator close 경로 유지. 패키지 `google_mlkit_translation 0.15.1` 유지 |
| STT/TTS | `VoiceService`와 기존 확정 transcript·언어별 TTS 경로 유지. 해당 실행 파일은 수정하지 않음 |
| 기존 온라인 처리 | 자유 번역용 공통 API 클라이언트나 서버 환경 설정은 발견하지 못함. URL launcher 등 기존 외부 링크는 번역 API와 별개 |
| HTTP 의존성 | 이미 lock에 있던 `http 1.6.0`을 직접 의존성으로 승격. 버전 변경이나 무관한 업그레이드 없음 |
| 설정/로케일 | 기존 `LocaleController`, TSV→ARB→gen-l10n 파이프라인과 6개 UI 로케일 유지. 새 상태/모드 문구 21개 추가 |
| 저장 데이터 | `ganpan.learning.v1/v2`, `ganpan.travel.v1`, `ganpan.ui.locale.v1`, `ganpan.interpreter.autoTts.v1`의 구조/키 유지. 서버 모드 선택은 저장하지 않음 |
| 여행 표현 | 기존 여행 표현·저장 통역·학습 기능 및 데이터 파일을 수정하지 않음 |

## 2. 번역 서비스 구조와 수정 파일

기존 `TranslationEngine`의 문자열 반환 계약을 유지했다. 선택적 확장인 `ManagedTranslationEngine`은 결과 메타데이터, 취소, 리소스 해제를 제공한다. `translateWithMetadata`가 기존 엔진의 결과도 공통 `TranslationResult`로 감싸므로 기존 ML Kit 구현과 모의 엔진을 재작성하지 않았다.

`TraversationServerTranslationService`가 HTTPS·인증 제공자·직렬화·응답 검증·타임아웃·오류 분류를 담당한다. 화면에는 HTTP 코드가 없다. `ConversationController`는 한 번에 한 요청만 받고, 세대 번호와 메시지 소속을 확인해 취소/초기화/화면 종료/모드 변경 후 오래된 응답을 무시한다. 취소된 과거 요청의 finally가 새 요청의 busy 상태를 해제하지 않도록 했다.

개별 HTTP 중단 신호는 `http 1.6.0`의 [`AbortableRequest.abortTrigger`](https://pub.dev/documentation/http/1.6.0/http/AbortableRequest-class.html)를 사용한다. 클라이언트가 취소 신호를 처리하는 것과 서버 추론 작업의 중단은 별개다.

| 파일 | 변경 |
| --- | --- |
| [`translation_service.dart`](../flutter_app/lib/translation/translation_service.dart) | 기존 인터페이스 유지, 선택적 관리 계약, 결과 origin/engine/verified/latencyMs, 안전한 오류 타입과 공통 호출 추가 |
| [`server_translation_service.dart`](../flutter_app/lib/translation/server_translation_service.dart) | 서버 서비스 및 교체 가능한 토큰 제공자 구현 |
| [`translation_configuration.dart`](../flutter_app/lib/translation/translation_configuration.dart) | 개발 설정을 한 곳에서 읽고 엔진 생성 |
| [`translation_messages.dart`](../flutter_app/lib/translation/translation_messages.dart) | 오류 코드→현지화 가능한 안내 문구 매핑 |
| [`conversation_controller.dart`](../flutter_app/lib/translation/conversation_controller.dart) | 공통 결과 연결, 명시적 모드 전환, 취소·수명 주기 처리, 오류/결과 상태 유지 |
| [`reference_tools.dart`](../flutter_app/lib/reference/reference_tools.dart) | 현재 통역 화면 연결, 실패 시 입력 복원, 서버 상태/검수 표기, 엔진에 맞는 출처 표시 |
| [`interpreter_page.dart`](../flutter_app/lib/screens/interpreter_page.dart) | 기존 통역 페이지에 같은 동작 연결 |
| [`translation_mode_bar.dart`](../flutter_app/lib/widgets/translation_mode_bar.dart) | 개발 모드 선택, 전송 안내·기기 번역 정확도 주의·취소 버튼·서버 검수 라벨 |
| [`translation_credit.dart`](../flutter_app/lib/widgets/translation_credit.dart) | 서버 모드 정보창을 분리. 서버 결과에 Google 출처를 붙이지 않음 |
| `pubspec.yaml`, `pubspec.lock` | 기존 HTTP 버전을 직접 의존성으로 명시 |
| `tool/conversation_messages.tsv`, `tool/traditional_zh.tsv` | 새 UI 문구의 영어 원문 및 5개 언어/지역 번역 |
| `lib/l10n/app_*.arb`, `generated/app_localizations*.dart`, `message_catalog.dart`, `ui_messages.dart`, `tool/localization_generation_report.json` | 기존 생성 파이프라인에 따른 산출물 갱신. 기존 키/콘텐츠 번역은 유지 |
| [`server_translation_test.dart`](../flutter_app/test/server_translation_test.dart), [`server_translation_ui_test.dart`](../flutter_app/test/server_translation_ui_test.dart) | HTTP 모의 단위/위젯 검증 |

UI 로케일과 번역 언어는 독립적이다. 현재 화면의 두 방향은 한국어↔영어로 유지한다. 서비스의 언어 코드 검사는 `ko→en`, `en→ko`만 허용하며 일본어·중국어·같은 언어 방향 등은 HTTP 요청 전에 거부한다.

## 3. API 계약과 아직 확인하지 못한 사항

현재 저장소에서 Phase 3A 서버 구현/실제 API 규격 문서를 찾지 못했다. 따라서 아래는 **사용자가 제시한 규격에 따른 클라이언트 계약**이며 실제 서버와 대조해야 한다. 서버의 1회 모델 로딩, 동시 처리 1개+대기 1개, 대기 제한 30초는 사용자 제공 정보이며 이번에 확인하지 않았다.

HTTPS base URL 뒤에 `translate`를 붙여 POST한다. base URL의 선택적 경로 접두사도 보존한다. 요청 본문은 다음 세 필드만 보낸다.

```json
{"text":"Could I get this to go please?","source_lang":"en","target_lang":"ko"}
```

`Content-Type: application/json; charset=utf-8`, `Accept: application/json`을 사용한다. 현재 응답 성공 기준은 **HTTP 200**과 아래 네 필드다.

```json
{"translation":"포장해서 가져가도 될까요?","engine":"translategemma-4b-q4","verified":false,"latency_ms":2200}
```

`translation`과 `engine`은 비어 있지 않은 문자열, `verified`는 bool, `latency_ms`는 음수가 아닌 유한한 숫자여야 한다. 잘못된 JSON·빈 번역·잘못된 타입·필드 누락은 유효한 번역으로 표시하지 않는다. 응답 본문은 64 KiB까지 읽고, 입력은 기존 1–1000자 범위를 유지한다. 추가 응답 필드는 무시한다.

| HTTP/클라이언트 조건 | 현재 클라이언트 분류 |
| --- | --- |
| 429, 503 | 서버 혼잡 |
| 408, 504, 클라이언트 전체 제한 시간 초과 | 타임아웃 |
| 401 | 인증 필요/만료, 토큰 제공자의 invalidate 호출 |
| 403 | 인증 실패 |
| 기타 non-200, 리다이렉트 | 요청 처리 실패 |
| 연결/TLS/전송 오류 | 서버 연결 실패 |
| 유효하지 않은 성공 응답 | 응답 형식 오류 |

**이 상태 코드는 서버가 실제로 사용한다고 확인한 값이 아니라 임시 클라이언트 분류 정책이다.** 서버가 다른 상태나 오류 envelope를 사용하면 명시적으로 계약을 맞춰야 한다. 특히 503의 의미, 인증/만료 코드, 검증 실패 코드와 latency/verified 필수 여부를 확인해야 한다. 원문을 되돌려 담을 수 있는 서버 오류 본문은 표시하거나 로깅하지 않는다. 상태가 이미 확인된 오류 응답은 연결 정리 완료를 기다리느라 다른 오류로 바꾸지 않는다.

`GET /health`의 실제 응답 규격도 확인하지 못했으므로 임의로 해석하거나 자동 호출하지 않는다. 사용자가 번역을 요청할 때만 POST한다. 자동 재시도·주기적 health 요청·클라이언트 대기열은 추가하지 않았다.

## 4. 서버 주소 설정과 개발/서비스 분리

개발 빌드에서 다음 두 설정을 지정한다. 아래 주소는 **연결을 확인하지 않은 예시**다. 이 문서의 설정으로 앱을 실행하거나 서버에 접속하지 않았다.

```text
--dart-define=TRANSLATION_SERVER_ENABLED=true
--dart-define=TRANSLATION_API_BASE_URL=https://translate.jungmin.site
```

기본 `TRANSLATION_SERVER_ENABLED=false`이면 기존 기기 내 번역을 사용한다. 활성화하면 화면에서 서버/기기 번역을 선택할 수 있고 최초 선택은 서버다. 전환은 세션에만 적용한다. **release 빌드는 개발 flag와 관계없이 기본 팩터리가 ML Kit를 선택한다.** 향후 정식 서비스 노출은 별도 작업이다.

서버 URL 기본값은 빈 문자열이다. 빈 값, HTTP, URL 내 계정 정보·query·fragment는 거부한다. 미설정 상태에서는 HTTP 요청을 보내지 않고 안내하며 원문을 유지한다. 인증 정보는 URL/코드/dart-define 설정에 넣지 않는다. HTTPS 검증을 우회하거나 인증서 오류를 허용하는 코드도 추가하지 않았다.

## 5. 인증 확장과 개인정보

서버 인증 구현 상태는 **UNKNOWN / 계약 확인 필요**다. 현재 기본 제공자는 익명이며 임의 공통 비밀키가 없다. `TranslationTokenProvider.accessToken()`과 `invalidate()`를 분리하여 향후 서버 발급 세션 제공자를 주입할 수 있다. 제공자가 토큰을 반환한 경우에만 `Authorization: Bearer ...`를 보낸다. Bearer 지원 역시 향후 서버와 합의할 클라이언트 확장 방식이다.

제공자는 토큰 발급/갱신을 accessToken 내부에서 수행하고, 만료·갱신 실패를 서로 다른 오류로 알릴 수 있다. 클라이언트는 이를 구분해 안내한다. 401 이후 POST를 자동 재전송하지 않는다. 로그인 화면, 토큰 발급/재발급 API, 안전한 토큰 저장소는 서버 인증 규격 확정 후 구현해야 하며 이번에 만들지 않았다.

새 코드에는 번역 원문·결과·인증 정보 로깅이나 분석 전송을 추가하지 않았다. 사용자에게 전송 전에 서버 모드임을 표시한다. 오류 메시지에는 원문, URL, 토큰, 서버 오류 본문을 넣지 않는다. 실제 사용자 대화의 서버 저장 기능도 구현하지 않았다. 서버 측 보관/로깅 정책은 별도 확인이 필요하다.

## 6. 온라인·오프라인과 상태 표시

- 서버 선택 시에만 네트워크 번역한다. 처리 중에도 UI 이벤트 루프를 막지 않으며 한 화면/서비스당 요청 하나만 받는다.
- 서버 모드 전환/취소/초기화/종료 시 HTTP abort 신호를 보내고 늦은 응답을 버린다. 서버 내부의 이미 시작된 추론을 취소한다는 보장은 없다. 서버 취소 endpoint는 확인되지 않았다.
- 실패/혼잡/타임아웃/취소 시 원문을 대화에 유지하고 재시도할 수 있다. 직접 입력한 문장은 실패 시 입력란이 비어 있고 해당 메시지가 아직 남아 있으면 복원한다. 새로 편집한 입력은 덮어쓰지 않는다.
- 서버 실패 시 ML Kit로 자동 대체하지 않는다. 개발 모드 선택에서 기기 내 번역을 명시적으로 선택할 수 있으며 정확도 주의를 표시한다. 기존 오프라인 여행 표현과 저장/학습 기능은 보존한다.
- `verified=false`는 미검수 서버 기계 번역으로 표시한다. true도 “서버가 검증 완료로 표시”한 상태로만 안내하며 검수된 오프라인 표현 목록에 자동 편입하지 않는다.
- engine/verified/latency는 현재 결과의 세션 메타데이터다. 기존 수동 저장은 ko/en 문자열 형식을 유지하며 새 메타데이터를 저장 스키마에 추가하지 않았다.

화면은 전송 대기, 응답 대기 중 번역 진행, 완료, 연결 실패, 혼잡, 미설정, 지원 언어 오류를 안내한다. **대기는 클라이언트가 전송을 준비하는 단계이며, 진행은 HTTP 응답을 기다리는 단계다.** 동기식 `/translate` 응답만으로 서버 대기열과 실제 모델 추론 시작을 구분할 수 없으므로 그 상태를 추정해 표시하지 않는다.

기본 전체 제한 시간은 **45초**로 인증 제공자·요청·응답 수신을 포함한다. 사용자 제공 서버 대기 제한 30초와 같은 값으로 두지 않았으며 추론/네트워크에 추가 여유를 둔 개발 기본값이다. 대기+추론의 실제 최악 시간을 확인한 뒤 조정해야 한다. 서버가 처리 중일 수 있어 실패 후 자동 재시도는 하지 않는다.

## 7. 검증 결과

환경: Windows, **Flutter 3.47.7 / Dart 3.13.5**, 기존 설치 SDK 사용. PATH의 이전 Flutter 대신 `C:/Users/aruuu/.codex/tools/flutter-3.47.7`을 지정했다. 의존성은 offline pub get으로 기존 HTTP 버전을 직접 의존성으로 바꿨다. 드라이버/서버/Android SDK 변경은 없다.

한글 작업 경로에서 분석 서버의 LSP 파싱 오류가 발생하여 `C:/Users/aruuu/.codex/workspace-links/traversation` junction을 사용했다. 같은 기존 저장소를 가리키며 프로젝트를 복제하지 않았다.

| 검증 | 실제 결과 |
| --- | --- |
| `flutter analyze --no-pub lib test/server_translation_test.dart test/server_translation_ui_test.dart` | **No issues found** |
| 신규 서버 단위/위젯 + 기존 translation/conversation/D13 테스트 5개 파일 | **48개 통과**, 개발 flag 전용 1개는 기본 빌드에서 skip |
| 개발 flag 전용 모드 전환/취소 위젯 테스트 | 별도 flag 실행에서 **1개 통과** |
| 기존 통역 UI의 320px·2배 글꼴·IME·미지원 상태 | 6개 UI 로케일 선택 검증 **6개 통과** |
| 최종 미설정 입력/마이크 안내 변경 | 해당 위젯 테스트 재실행 통과 |
| 현지화 audit | 947 keys, 6 locales, **errors 0 / fallbacks 0** |
| `git diff --check` | 통과 |
| 실제 서버 POST/health/TLS/인증/큐 계약 | **NOT RUN** |
| 실제 번역 품질 및 D13 개선 | **NOT RUN**. 모의 결과 통과는 품질 PASS가 아님 |
| Android/ADB/에뮬레이터/APK/실기기 스크린샷/Playwright/전체 회귀/서버 부하 | **NOT RUN** |

합계 **관련 테스트 55개 통과**(48+1+6, 같은 테스트 재실행은 중복 집계하지 않음). 신규 파일은 단위 10개·위젯 6개이며 기본 빌드에서 skip한 개발 flag 테스트도 별도 실행했다. 모든 서버 요청은 모의 클라이언트를 사용했다. 실제 네트워크 취소나 서버 모델 중단의 검증으로 해석하지 않는다. 기존 ML Kit 검증도 모의 네이티브 채널 계약이며 실제 온디바이스 품질 검증은 아니다.

재현 명령은 `flutter_app`에서 위 SDK를 사용한다.

```text
flutter analyze --no-pub lib test/server_translation_test.dart test/server_translation_ui_test.dart
flutter test --no-pub test/server_translation_test.dart test/server_translation_ui_test.dart test/translation_test.dart test/conversation_test.dart test/d13_translation_test.dart
flutter test --no-pub test/server_translation_ui_test.dart --dart-define=TRANSLATION_SERVER_ENABLED=true --dart-define=TRANSLATION_API_BASE_URL=https://example.invalid --plain-name "development choice cancels pending work and preserves existing conversation"
flutter test --no-pub test/conversation_ui_test.dart --name "unsupported controls"
python tool/check_localization.py
```

## 8. 실제 서버 연결 전 필요한 사항

1. Phase 3A 실제 OpenAPI/구현을 받아 요청 필드, 성공 응답 필수 필드, 모든 오류 상태/envelope를 대조한다. 현재 429/503/401 등의 분류는 계약 확인 전 정책이다.
2. 실제 HTTPS 주소·인증서·경로를 확인하고, 서버 인증 유무 및 세션 발급/갱신/실패 규격을 확정한다. 공통 키를 앱에 고정하는 방식은 사용하지 않는다.
3. 서버 대기 30초와 추론 최대 시간, 클라이언트 연결 종료 후 서버 작업 지속 여부를 확인한다. 필요하면 별도 취소/idempotency 계약을 검토한다.
4. 서버의 원문/결과 로그·보관 정책과 verified 의미를 확인한다. Web을 사용할 경우 CORS도 별도로 확인한다.
5. 승인된 후속 범위에서 실제 계약 연결과 실기기 네트워크/STT/TTS를 검증한다. 이번 단계에서 해당 검증을 대신하거나 배포하지 않는다.

## 9. Git

구현·모의 검증 코드와 생성 리소스 로컬 커밋: **`70eea088f222e3365a8bfe767cca6acb6df43266`**. 이 보고서는 후속 문서 커밋으로 기록한다.

기존 사용자 변경인 루트 README, `docs/ANDROID_DEVICE_TEST.md`, `flutter_app/README.md` 및 작업 시작 전의 미추적 산출물을 수정/커밋하지 않았다. 관련 파일만 선택적으로 stage했다. reset/clean/stash/rebase/force push, 원격 push, 공개 서버/앱 배포는 수행하지 않았다.
