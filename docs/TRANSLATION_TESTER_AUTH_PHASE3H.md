# Traversation Phase 3H — 개발용 테스터 인증

2026-10-31 KST · 기준 `00207ee` · 구현 커밋 **`93a0f27f531c515836910adce06e370a67a3cdb8`**

**개발용 인증 클라이언트 구현·모의 검증 완료. 실제 홈서버 인증/HTTPS 연결과 실기기 검증은 NOT RUN이다.** Phase 3C의 서비스·토큰 인터페이스·대화 컨트롤러를 재사용했다. 서버 공개나 통역 화면 재디자인은 하지 않았다.

## 수정 파일과 구조

| 파일 | 변경 |
| --- | --- |
| [`tester_translation_token_provider.dart`](../flutter_app/lib/translation/tester_translation_token_provider.dart) | 기존 `TranslationTokenProvider` 구현. 플랫폼 보안 저장, 등록·삭제·거부 처리, 서버 주소별 격리, 읽기/변경 경합 보호 |
| [`translation_http_contract.dart`](../flutter_app/lib/translation/translation_http_contract.dart) | Bearer 헤더 정책과 교체 가능한 HTTP 오류 분류 정책 분리 |
| [`server_translation_service.dart`](../flutter_app/lib/translation/server_translation_service.dart) | 위 정책 연결, 요청에 사용한 토큰만 거부 처리, 다른 서버용 토큰 전송 차단, 추가 메타데이터 허용 |
| [`translation_configuration.dart`](../flutter_app/lib/translation/translation_configuration.dart) | Android debug용 보안 토큰 제공자를 기존 서버 팩터리에 연결. profile/release는 ML Kit 기본값 유지 |
| [`translation_service.dart`](../flutter_app/lib/translation/translation_service.dart), [`translation_messages.dart`](../flutter_app/lib/translation/translation_messages.dart) | 인증/저장소 오류 안내와 선택적 `translationSource` 결과 필드 추가 |
| [`tester_token_settings.dart`](../flutter_app/lib/widgets/tester_token_settings.dart), [`translation_mode_bar.dart`](../flutter_app/lib/widgets/translation_mode_bar.dart) | 기존 개발 모드 선택 영역에 테스터 인증 버튼과 작은 등록/삭제 대화상자 추가 |
| `pubspec.yaml`, `pubspec.lock` | `flutter_secure_storage 11.2.0` 추가. 기존 패키지 버전은 보존하고 해당 의존성 체인만 추가 |
| `android/app/src/main/AndroidManifest.xml`, `res/xml/tester_auth_*.xml` | 테스터 보안 저장소의 세 파일만 클라우드/기기 이전 백업에서 제외. 기존 학습·설정 백업은 유지 |
| `tool/conversation_messages.tsv`, `tool/traditional_zh.tsv`, `lib/l10n`의 관련 ARB/생성 파일, generation report | 문구 14개를 기존 파이프라인으로 추가. 기존 키/번역과 6개 UI 로케일 보존 |
| [`tester_translation_auth_test.dart`](../flutter_app/test/tester_translation_auth_test.dart), [`tester_token_settings_test.dart`](../flutter_app/test/tester_token_settings_test.dart) | 새 인증 단위·위젯 테스트 |

`ConversationController`, 기존 통역 화면 두 곳, `DeviceTranslationEngine`의 ML Kit 실행 경로, `VoiceService`, 학습/여행 저장소, 기존 로케일 설정 구현은 수정하지 않았다. 일반 입력·대화·저장 형식도 그대로다. 새 결과 메타데이터는 세션에만 보관한다.

## 인증과 보안 저장

- 앱 팩터리는 Android **debug** 빌드에서 개발 flag가 켜졌을 때 보안 제공자를 사용한다. 토큰이 없으면 번역 요청을 보내지 않고 등록을 안내한다. 다른 플랫폼에 일반 저장소 대체 경로를 추가하지 않았다.
- `flutter_secure_storage`의 Android 옵션으로 전용 namespace `traversation_tester_auth`와 `resetOnError=false`를 지정했다. Android Keystore로 키를 보호하고 암호화된 전용 저장소를 사용하도록 구성했다. 일반 학습 SharedPreferences에 토큰을 넣지 않는다. [패키지 공식 문서](https://pub.dev/packages/flutter_secure_storage/versions/11.2.0)
- 토큰은 정규화한 HTTPS base URL별 키로 분리한다. 다른 서버/경로용 제공자를 잘못 연결해도 전송을 거부한다. 설정 URL에는 토큰·계정·query를 넣을 수 없다.
- 등록창은 항상 빈 입력란으로 열고 입력을 가린다. 자동 교정·제안·IME 개인 학습을 끄며 붙여넣기는 허용한다. 저장·삭제·닫기·백그라운드 전환에서 입력 버퍼를 지운다. 화면에는 등록 유무만 표시하고 토큰을 재출력하지 않는다.
- 저장 완료는 **기기에 저장됐다는 뜻**이다. 화면에도 서버 인증 검증 전임을 명시한다. 토큰의 JWT 내용이나 임의 시각으로 만료를 추정하지 않고 서버 발급 값을 불투명 문자열로 취급한다.
- 삭제는 해당 서버의 토큰 한 개만 대상으로 한다. 삭제/저장소 실패 시 성공으로 표시하지 않고 현재 프로세스의 재사용을 차단한다. 실제 삭제가 실패하면 사용자 재시도가 필요하다. 기기에서 삭제하는 동작은 서버 측 폐기와 별개다.
- 거부 응답이 왔을 때 요청 당시 토큰과 현재 보안 저장소 값을 대조한다. 그 사이 교체된 새 토큰은 삭제하지 않는다. 토큰 읽기 중 삭제/교체가 발생해도 이전 값을 반환하지 않는다.
- 보안 저장소 호출 실패에서 평문/메모리 저장으로 대체하지 않는다. 토큰을 소스·dart-define·Git·로그·분석 도구에 넣지 않는다. 테스트 값은 전부 명백한 합성 문자열이다.

백업 제외는 debug에서 저장한 토큰이 이후 release 앱 업데이트에서도 이전되지 않도록 main 설정에 적용했다. 일반 사용자 데이터는 제외하지 않았다. [Android 백업 제외 규칙](https://developer.android.com/identity/data/autobackup#IncludingFiles)

## 토큰 등록 방법

개발 빌드의 기존 설정 두 개를 사용한다. **아래 주소는 이번 작업에서 연결/인증서 검증하지 않았다.**

```text
--dart-define=TRANSLATION_SERVER_ENABLED=true
--dart-define=TRANSLATION_API_BASE_URL=https://translate.jungmin.site
```

기존 통역 화면의 개발 선택 영역에서 **테스터 인증 → 개인 서버 토큰 붙여넣기 → 토큰 저장**을 선택한다. `Bearer ` 접두사는 입력하지 않는다. 같은 창의 **토큰 삭제**로 삭제한다. 설정창을 열 때 진행 중인 번역·마이크/읽기를 중지하며 기존 원문·대화는 유지한다.

발급과 재발급/폐기는 서버 관리자 절차로 수행한다. 이번에는 로그인·회원가입·토큰 발급 API·자동 갱신 API를 만들지 않았다. 서버 실패나 인증 실패에서 ML Kit로 자동 전환하지 않는다. 기존 명시적 기기 번역 선택과 정확도 안내는 유지한다.

## API 계약: 구현과 미확인 범위

요청은 기존 HTTPS `POST /translate`의 `text`, `source_lang`, `target_lang` 세 필드이며 `ko↔en`만 허용한다. 기존 timeout 45초, 중복 방지, 취소/오래된 응답 무시를 유지했다.

| 항목 | 현재 클라이언트 / 확인 상태 |
| --- | --- |
| 필수 성공 필드 | `translation`, `engine`, `verified`, `latency_ms` 파싱. 사용자 제공 계약에 따른 모의 검증 |
| `latency_ms` | 음수가 아닌 유한한 `num`. **2200.125 소수점 보존 테스트 통과** |
| `translation_source` | 추가 필드를 허용. 문자열이면 선택적 세션 메타데이터로 보존하며, 다른 추가 필드도 기존처럼 허용 |
| 인증 헤더 | 기존 **`Authorization: Bearer <token>`** 구조 유지. 서버의 실제 요구 형식과 최종 호환성은 **미검증** |
| 401 | Phase 3C의 임시 정책 유지: 인증 만료/거부로 분류하고 사용한 토큰만 무효화. 실제 서버 코드와의 일치는 **미검증** |
| 403 | 기존 인증 실패 분류 유지. 토큰을 자동 삭제하지 않음. 실제 폐기/권한 오류 의미는 **미검증** |
| 429/503, 408/504 | 각각 기존 혼잡/타임아웃 분류를 유지한 임시 정책. 서버의 실제 사용 코드·503 의미는 **미검증** |
| 오류 envelope | 실제 형식을 모른다. 본문을 UI/로그로 전달하거나 임의 필드로 해석하지 않음 |
| HTTPS/실제 인증/큐 동작 | **NOT RUN** |

정책 이름도 `ProvisionalTranslationHttpErrorPolicy`로 명시했다. `TranslationHttpErrorPolicy`와 `TranslationAuthorizationPolicy`를 주입하여 서버 계약에 맞출 수 있다. 테스트의 **498 폐기 코드는 정책 교체를 확인하는 임의 fixture이며 서버 코드가 아니다**. HTTP POST의 자동 재시도도 추가하지 않았다.

사용자가 알려준 Ubuntu 저장소는 `/home/jeongmin/traversation-translation-bench/`이다. 현재 Flutter 환경에서는 다음 파일을 직접 읽지 못했다.

```text
docs/TRANSLATION_AUTH_HTTP_PHASE3F.md
docs/TRANSLATION_PUBLIC_API_PREPARATION.md
docs/TRANSLATION_API_PHASE3B.md
docs/TRANSLATION_HTTPS_PHASE3E.md
translation_api/server.py
scripts/verify_translation_auth_http_phase3f.py
results/translation-auth-http-phase3f/host-runs/20261031T015743Z-b61a4b76/http-results.json
```

**Phase 3F의 Ubuntu 호스트 HTTP 검증 PASS는 사용자 제공 이력이다.** 이 작업에서 원시 결과를 읽거나 재검증하지 않았으며, 이를 Flutter HTTPS 통합 PASS로 옮기지 않았다. 서버에 임의 접속하지 않았다.

서버 측에서 추가 확인할 항목:

1. Bearer 형식·허용 토큰 문자/길이, 토큰 발급·만료·폐기·재발급 절차.
2. 누락/잘못된/만료/폐기 토큰과 권한 부족의 정확한 HTTP 코드 및 오류 JSON. 어떤 응답이 로컬 토큰 삭제를 의미하는지.
3. 혼잡·대기 제한·추론 제한·서비스 비가용의 정확한 코드, Retry-After, 오류 본문 규격.
4. 실제 성공 응답과 `translation_source` 값/타입, verified 의미, latency 단위와 필수 여부.
5. HTTPS 호스트/인증서 체인·프록시 경로, 연결 종료 후 추론 지속 여부와 필요 시 중복 방지 계약.
6. 서버·프록시 로그의 Authorization/원문/결과 처리 정책. 클라이언트가 토큰을 숨겨도 서버 정책은 별도로 확인해야 한다.

## 검증 결과

Windows · Flutter **3.47.7** / Dart **3.13.5** · `flutter_secure_storage 11.2.0`.

| 검증 | 결과 |
| --- | --- |
| `flutter analyze --no-pub lib test/tester_translation_auth_test.dart test/tester_token_settings_test.dart` | **No issues found** |
| 새 인증 단위 8개 + 기존 서버 클라이언트 단위 10개 | **18개 통과** |
| 가린 입력/재열기/삭제, 좁은 화면·IME, 오류 안내/백그라운드 입력 제거 | **위젯 2개 통과** |
| 개발 flag에서 기존 모드 선택 영역의 인증 버튼 연결 | **위젯 1개 별도 통과**. 기본 실행의 skip 항목을 flag 실행으로 검증 |
| 기존 ML Kit 모델/방향/호출/close 모의 계약 | **1개 통과** |
| 현지화 audit | 961 keys · 6 locales · **errors 0 / fallbacks 0**. 기존 ARB 값 보존 대조 |
| 백업 XML | 문법·manifest 참조·세 namespace 파일만 제외하는지 정적 확인 |
| 기존 저장/음성/대화 구현 | 변경 없음 확인. 기존 의존성 버전도 보존 대조 |
| `git diff --check` | 통과 |
| 실제 Android Keystore 암호화/복원/삭제, 플러그인 Android 빌드·manifest merge, 실기기 | **NOT RUN** |
| 실제 서버 요청·HTTPS·인증·번역 품질·부하 | **NOT RUN** |

관련 테스트는 **총 22개 통과**이며 반복 실행은 중복 집계하지 않았다. 서버는 모의 HTTP 클라이언트, 보안 저장소는 모의 플랫폼 채널/테스트 전용 저장소로 검증했다. 암호화 옵션 전달과 오류 경로를 검증했으며, 실제 장비에서 암호화가 실행됐다는 판정은 아니다. Playwright·대규모 회귀·Android 연결/ADB/설치/스크린샷은 실행하지 않았다.

## HTTPS 이후 최종 통합 QA 절차

1. 서버 담당자가 위 계약 자료와 비밀정보를 제거한 실제 응답을 확인한다. 인증/오류 정책을 해당 규격에 맞추고 실제 HTTPS 인증서와 경로를 검증한다.
2. 별도로 승인한 Android 최종 QA에서 위 개발 설정으로 빌드/설치한다. 개인 토큰은 서버 관리자에게 발급받아 **앱의 인증창에만** 등록한다. 명령줄·소스·스크린샷·로그에 남기지 않는다.
3. EN→KO/KO→EN 번역, 소수점 지연/검수 상태, 마이크·TTS·명시적 저장·원문 보존을 확인한다. D13의 의미 품질은 별도로 검토하며 HTTP 성공만으로 PASS하지 않는다.
4. 앱 재실행 후 토큰 유지와 미노출, 로컬 삭제, 관리자 만료/폐기 이후 거부·재등록을 확인한다. Keystore 저장과 백업 제외도 실제 장비에서 확인한다.
5. 통제된 실패 조건에서 연결 실패·타임아웃·혼잡 안내, 자동 ML Kit 전환 부재, 기존 대화 유지와 취소를 확인한다. 대규모 부하 시험과 구분한다.

## Git

구현 로컬 커밋: **`93a0f27f531c515836910adce06e370a67a3cdb8`**. 이 보고서는 후속 문서 커밋으로 보관한다.

기존 README 3개와 미추적 사용자 산출물·설치 스킬은 보존했다. 관련 파일만 커밋했고 push·배포 및 reset/clean/stash/rebase/force push는 수행하지 않았다.
