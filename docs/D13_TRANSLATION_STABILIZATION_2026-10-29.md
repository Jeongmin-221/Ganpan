# D13 통역 정확도 조사 · 3차 안정화

2026-10-29 · 기준: `8dbdc9a` (D01~D04 반영) · 범위: D13만

## 1. 판정 요약

**D13: BLOCKED — 현재 ML Kit 모델의 의미 오류가 재현되며, 허용된 현재 구조 안에서 해결하지 못했다.**

사례 A·B 모두 네이티브 번역 원본, 앱 어댑터, 실제 화면에서 같은 오역이 나왔다. 앱의 문장 전처리·후처리·언어 설정·현지화 표시가 의미를 바꾼 증거는 없다. 번역 방향도 올바르게 전달된다. 따라서 임의 치환이나 엔진 교체를 하지 않았으며, 실행 코드 수정으로 문제가 해결됐다고 보고하지 않는다.

실행 코드·패키지·UI·저장 형식은 변경하지 않았고 모델 교체·삭제·강제 재다운로드도 하지 않았다. D13 전용 소규모 코퍼스와 처리 경로 보호 테스트 2개를 추가했다. **모의 테스트 통과는 실제 번역 품질 PASS가 아니다.**

## 2. 현재 엔진과 처리 경로

### 엔진/플랫폼

| 항목 | 조사 결과 |
| --- | --- |
| Flutter 패키지 | `google_mlkit_translation 0.15.1`, `google_mlkit_commons 0.13.0` |
| Android 네이티브 라이브러리 | 플러그인이 사용하는 `com.google.mlkit:translate:17.0.3` |
| 실제 번역 | ML Kit `Translation.getClient(TranslatorOptions)` → `Translator.translate(text)` |
| 방향 | 같은 엔진/패키지로 EN→KO 및 KO→EN. source/target 언어를 서로 바꿈 |
| 기기/빌드 | Samsung SM-S938N, Android 16, 기존 D03·D04 debug APK. 이번 작업에서 앱 빌드·재설치·핫 리로드/재시작은 하지 않음 |
| 앱 지원 제한 | 앱의 `DeviceTranslationEngine.supported`는 Android만 허용. 플러그인의 다른 플랫폼 지원과 구분 |
| 모델 캐시 | `no_backup/com.google.mlkit.translate.models/en_ko/`, `translate_enko`와 `translate_koen` 방향별 리소스 확인 |

이 API는 기기 내 번역이며, 문장을 원격 번역 서버로 보내지 않고 번역할 수 있는 구조다. Google은 간단한 일상 번역을 대상으로 설명하며 용도별 품질 평가가 필요하다고 안내한다. 모델 다운로드용 네트워크와 번역 문장 처리 경로는 구분해야 한다. [Google ML Kit 번역 개요](https://developers.google.com/ml-kit/language/translation)

`TranslationCredit`의 Google Translate 배지는 출처 표시 및 사용자가 눌렀을 때 웹사이트를 여는 링크다. 앱의 번역 버튼이 Google Translate 웹/Cloud Translation API로 폴백하는 구조는 없다. 온라인 Google Translate 서비스와 앱의 ML Kit 오프라인 모델 품질이 같다고 가정하지 않았다. 네트워크 패킷 전수 감사는 수행하지 않았다.

### 실제 호출 경로

```text
ReferenceTranslator TextField / 확정된 음성 transcript
  → ReferenceTranslator.send / ConversationController.send
  → 앞뒤 공백 trim, 1~1000 길이 검사, 방향 고정
  → DeviceTranslationEngine.translate(text, fromKorean)
  → KO/EN 모델 존재 확인 (없으면 Wi-Fi 조건으로 다운로드)
  → OnDeviceTranslator(sourceLanguage, targetLanguage).translateText(text)
  → MethodChannel google_mlkit_on_device_translator
  → Kotlin TextTranslator: source/target 설정, downloadModelIfNeeded
  → ML Kit translator.translate(text)
  → success 문자열 그대로 반환
  → DeviceTranslationEngine: 앞뒤 공백 제거, 빈/null 결과 거부, close
  → ConversationController: 결과 검증/trim, TranslationResult에 보관
  → Rt(raw: true)로 표시 / TTS / 사용자가 누른 경우 복사·저장
```

- 새 통역 화면은 초기 typed 방향을 EN→KO로 지정한다. 공통 컨트롤러의 기본값과 혼동하지 않았다.
- 자동 언어 감지는 없다. 번역 방향은 화면 선택/교환 또는 음성 입력 버튼의 언어로 명시된다. 표시 언어 6개와 번역 언어 2개는 별개다.
- 길이는 Dart `String.length` 기준이다. 내부 공백·대소문자·구두점·이름·관용구를 바꾸는 앱 처리는 발견되지 않았다.
- 네이티브 Kotlin 플러그인도 전달받은 `text`를 그대로 번역 호출에 넣고 반환 문자열을 그대로 `result.success`로 전달한다. Dart 플러그인은 이를 문자열로 반환한다.
- `TranslationResult.ko/en`은 현재 방향에 따라 source/translated를 배치하는 getter이며 추가 번역/보정이 아니다.
- 결과의 `Rt(raw: true)`는 ARB/일반 문자열 패턴 번역을 우회한다. D01·D02의 현지화 처리가 자유입력 번역문에 개입하지 않는다.
- 복사 및 저장에는 실제 반환 결과가 전달된다. 저장은 명시적인 북마크 조작 때만 이루어진다.

조사 파일: `flutter_app/lib/translation/translation_service.dart`, `conversation_controller.dart`, `reference/reference_tools.dart`, `widgets/translation_credit.dart`, 설치된 플러그인의 `on_device_translator.dart`, Android `TextTranslator.kt`, `android/build.gradle`, 공통 `model_manager.dart`.

## 3. 실제 엔진 재현 방법과 개인정보 보호

기존 설치 debug 앱에 로컬 Flutter 디버거를 연결했다. 실제 네이티브 플러그인 호출과 앱 어댑터 호출을 **모의 객체 없이** 실행했다. 양쪽 모두 동일한 합성 QA 입력 11개를 사용했다.

1. 플러그인 `OnDeviceTranslator.translateText()`를 직접 호출하고 원본 반환값을 확인했다. 각 번역기를 finally에서 닫았다.
2. 같은 문장을 `DeviceTranslationEngine.translate()`에 전달해 반환값을 대조했다. 11개 모두 공백 정리 외에 차이가 없었다.
3. A·B는 실제 `ReferenceTranslator` 입력 컨트롤러에 정확한 원문을 넣고 화면의 전송 버튼을 눌렀다. 이는 물리 키보드/IME 타이핑 검증은 아니다. 앱의 실제 send→컨트롤러→엔진→화면 경로는 통과한다.
4. 화면에 보이는 원문·번역문, 컨트롤러의 결과, 직접 호출한 네이티브 결과를 대조했다. A·B 모두 일치했다.

화면 표시 언어는 한국어, 번역 방향은 EN→KO였다. 자동 읽기는 테스트 화면 메모리에서만 껐다가 복원했다. 저장된 자동 읽기 설정은 바꾸지 않았고 실제 TTS·마이크·클립보드·저장 버튼은 실행하지 않았다.

상용 앱에 로그나 진단 엔드포인트를 추가하지 않았다. 사용자 자유입력 전체를 수집하지 않았으며 지정된 문장/가상의 이름이 포함된 합성 코퍼스만 진단 출력으로 남겼다. 디버그 연결과 이번에 만든 ADB 포트 전달은 종료/제거했다. 앱은 홈으로 돌아갔다.

## 4. 수정 전후 대표 결과

실행 로직을 변경하지 않았으므로 아래의 “이번 결과”는 품질 개선 후 결과가 아니라 **원인 조사 후 현재 상태 재검증**이다.

| 사례 | 2026-10-29 기존 QA | 이번 네이티브 원본 | 이번 앱 어댑터·실제 화면 | 판정 |
| --- | --- | --- | --- | --- |
| A `Could I get this to go please?` | 제발 가려고 할 수 있을까요? | 제발 가려고 할 수 있을까요? | 동일 | 포장 요청 소실, 실패 유지 |
| B `I have a reservation under Kim.` | 나는 kim 밑에서 예약이있다. | 나는 kim 밑에서 예약이있다. | 동일 | 예약자 명의를 공간 관계로 해석, 실패 유지 |

기대 한국어와 글자 단위 일치 여부가 아니라 핵심 요청/관계가 보존되는지 평가했다. 두 결과는 단순 말투/띄어쓰기 문제를 넘어 핵심 의미가 바뀌므로 D13 해결로 볼 수 없다.

## 5. 소규모 실제 엔진 품질 확인

아래 11개는 의도적으로 고른 회귀 표본이다. 앱 전체 번역 정확도나 언어별 성능 통계로 일반화하지 않는다. “의미 유지”는 해당 표본의 핵심 의미에 대한 검토이며 원어민 감수 인증이 아니다. **11개 모두 네이티브와 앱 어댑터 출력은 동일했다.** 화면 대조는 A·B만 수행했다.

| ID | 입력 | 실제 네이티브/앱 엔진 출력 | 핵심 의미 검토 |
| --- | --- | --- | --- |
| A | Could I get this to go please? | 제발 가려고 할 수 있을까요? | 실패: 음식 포장 요청이 이동 의향으로 바뀜 |
| B | I have a reservation under Kim. | 나는 kim 밑에서 예약이있다. | 실패: 명의 관계가 물리적 밑으로 바뀜 |
| C | Could I have this as takeaway? | 이것을 테이크 아웃으로 가질 수 있을까요? | 포장 의도 유지, 표현은 어색함 |
| D | Two coffees to go, please. | 두 개의 커피, 제발. | 실패: 포장 조건 누락 |
| E | The reservation is under Park. | 예약은 공원 밑에 있습니다. | 실패: 이름 Park가 공원으로 바뀌고 명의 관계도 소실 |
| F | Could I have the bill, please? | 법안을 가질 수 있을까요? | 실패: 식당 계산서를 법안으로 해석 |
| G | Can you confirm my hotel reservation? | 내 호텔 예약을 확인할 수 있습니까? | 기존 호텔 예약 확인 의미 유지 |
| H | Where is the nearest subway station? | 가장 가까운 지하철역은 어디에 있습니까? | 가장 가까운 역의 위치 질문 유지 |
| I | 포장해 주세요. | Packed. | 실패: 포장 요청이 완료 상태 표현으로 바뀜 |
| J | My bag is under the table. | 내 가방이 테이블 아래에 있습니다. | 위치 의미 유지. under 전역 치환 금지의 대조군 |
| K | I need to go to Seoul Station. | 서울 역에 가야 해. | 이동 필요 의미 유지. to go 전역 치환 금지의 대조군 |

현재 모델의 문맥·다의어·고유명사 처리 한계라는 판단은 위 직접 재현과 코드 조사에 근거한 원인 분석이다. 내부 신경망의 어느 계층/학습 데이터가 원인인지는 진단하지 않았다.

## 6. 설정으로 개선 가능한지 및 수정하지 않은 이유

현재 래퍼 생성자는 source/target만 받는다. Android `TranslatorOptions.Builder`의 공개 설정은 source/target과 실행 executor 등이며, 확인한 API에는 도메인·용어집·고유명사 보존·문맥 프롬프트·후보 점수를 조절하는 품질 옵션이 없다. executor는 실행 방식이지 관용구 교정 설정이 아니다. [공식 TranslatorOptions.Builder](https://developers.google.com/android/reference/com/google/mlkit/nl/translate/TranslatorOptions.Builder)

방향/언어를 잘못 지정한 문제도 아니었다. 한국어·영어 모델이 존재하는 상태에서 재현됐고, 모델 누락/실패를 성공 번역으로 표시한 경우도 아니다. 모델 삭제·강제 재다운로드로 품질을 추측성 수정하지 않았다. SDK 버전과 다운로드된 모델의 콘텐츠 버전은 별개이므로 패키지 버전만으로 모든 기기의 출력이 동일하다고 보장하지 않는다.

다음 방식은 **구현하지 않았다**.

- A·B만 정답 한국어로 치환하거나 Kim/Park 등 특정 이름을 예외 처리.
- under 또는 to go를 전역 치환.
- 입력에 보이지 않는 문맥 문장을 임의로 추가하거나 결과를 규칙으로 재작성.
- 승인 없는 엔진/모델 교체, 외부/유료 API 도입, 새로운 품질 보정 아키텍처.
- 검수된 표현 추천/상황 선택 화면 신설.

현재 구조에서 일반 자유입력의 의미 보존을 보장하는 최소 코드 수정은 찾지 못했다. 검수된 여행 표현 선택이나 대체 엔진의 별도 평가(비용·개인정보·오프라인 지원 포함)는 승인 후 진행할 개선안이지 이번 수정 완료 항목이 아니다.

## 7. 변경·검증·기존 기능 영향

### 추가 파일

- `flutter_app/test/fixtures/d13_travel_cases.json`: 두 재현 문장, 여행 상황/표현 변형, 전역 치환을 막기 위한 대조군 합계 11개. 의미 기준만 기록하고 정답 문자열 완전 일치를 요구하지 않는다.
- `flutter_app/test/d13_translation_test.dart`: 테스트 2개. 실제 Android 메서드 채널을 모의 응답으로 대체해 입력/방향/원문/결과의 전달 계약, UI 표시·복사·명시적 저장·수동 TTS 방향을 검사한다. 일부러 오역 응답도 그대로 통과시키므로 품질 개선 테스트가 아니다.
- 이 보고서. `lib/`, Android 코드, pubspec, ARB, 저장 스키마, 에셋 및 기존 QA 자료는 변경하지 않았다.

### 결과

| 검증 | 결과/의미 |
| --- | --- |
| `flutter analyze --no-pub lib test` | 오류·경고 없음 |
| 신규 모의 계약 테스트 2개 | 통과. 실제 엔진 품질과 별도 |
| 기존 어댑터 방향/모델 다운로드, 입력 방향 고정, 두 마이크 확정/TTS 테스트 3개 | 통과. 총 관련 테스트 5개 |
| 실제 네이티브·앱 엔진 11개 문장 | 호출 성공 및 출력 일치. 핵심 의미 오류는 위 표처럼 남음 |
| 실제 화면 A·B | 오역 재현, 네이티브/어댑터/화면 결과 일치 |
| 앱 빌드/설치 반복 | 실행 코드 변경이 없어 수행하지 않음. 기존 설치 debug 앱 사용 |
| 사용자 데이터·설정 | 검증 전후 SharedPreferences XML 전체 SHA-256 동일 |

재현 테스트 명령: 프로젝트 문서의 Flutter `3.47.7`과 기존 ASCII 작업 경로 별칭을 사용한다.

```text
flutter analyze --no-pub lib test
flutter test --no-pub test/d13_translation_test.dart test/translation_test.dart test/conversation_test.dart --name "D13|device adapter downloads|typed direction is snapshotted|two microphones finalize"
```

위 자동 명령만 실행해서 실제 엔진의 품질을 평가할 수는 없다. 실제 품질 재검증은 같은 코퍼스를 기기의 직접 네이티브/앱 경로에 넣고 5절의 의미 기준으로 별도 대조해야 한다. 로컬 진단 스크립트와 합성 결과 JSON, 대표 스크린샷 2개는 `C:/Users/aruuu/.codex/visualizations/2026/10/29/d13-investigation/`에 보관했다. 디버거 인증 URL은 보고서/저장소에 넣지 않았다.

기존 5개 탭·통역 레이아웃·EN/KO 전환·원문/결과·음성/TTS·자동 읽기 설정·복사/저장·현지화·D01~D04 로직은 그대로다. 실제 기기에서 복사·저장·마이크·음성을 실행하지는 않았고 관련 연결은 모의 테스트로 확인했다. 전체 회귀·Playwright E2E·모든 언어 조합·반복 캡처·음성 청취·네트워크 전수 감사는 수행하지 않았다. 다른 QA 결함은 수정하지 않았다.

## 8. 증거 식별과 Git

| 항목 | 값 |
| --- | --- |
| 검증한 설치 APK SHA-256 | `7565C2B57DE88029804577AF496C9678C456986AC6CAC09393A1FE0653EBB3EB` |
| 검증 전후 사용자 prefs XML SHA-256 | `3EE82E48BD61DA2000BAAC80C6211B982C2F47F2ADC90508949A40336A8D1BC6` |
| EN→KO `translation_model.pb` SHA-256 | `f4eaa5efcd6a71c4daac73fcf3a98f4295783761b6d7a8a250a9b5f7de07b054` |
| KO→EN `translation_model.pb` SHA-256 | `d24e59db21afe1bc8564ed6d8e7e14a33bd7fca3f858e8e6c68350016a990226` |
| 기준 커밋 | `8dbdc9a` |
| 검증 코드 로컬 커밋 | `fdf3c430be931bd930c56292ed365c2110c6c8e2` |

모델 pb 해시는 해당 파일의 식별 보조 자료이며 전체 모델 팩의 해시/공식 릴리스 번호가 아니다. 문서는 검증 코드와 분리한 후속 로컬 커밋으로 저장한다. 원격 push·배포는 하지 않는다.

**최종 상태: BLOCKED. 실제 엔진과 화면에서 D13의 핵심 의미 손실이 남아 있다. 조사·회귀 계약 검증은 완료했지만, D13 해결·전체 QA 완료·출시 가능 상태로 판정하지 않는다.**
