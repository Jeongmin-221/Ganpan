# 개발용 연결 코드 인증 클라이언트 — 2026-11-01

**클라이언트 구현 및 모의 검증 완료. 실제 서버 계약 전체 호환성은 NOT VERIFIED, 실제 HTTPS·Android E2E는 NOT RUN.** 서버는 별도 환경에서 구현·모의 검증을 마쳤으나 운영 적용은 아직 안 됐다는 사용자 제공 상태를 기준으로 한다. 서버 원문 문서 `traversation-translation-bench/docs/TRANSLATION_PAIRING_AUTH.md`는 현재 저장소에서 읽을 수 없었다.

## API 계약: 확인된 부분과 임시 부분

| 항목 | 클라이언트 처리 | 확인 범위 |
|---|---|---|
| 교환 | HTTPS POST `/pair/exchange`, JSON `code`: ASCII 숫자 8자리 **문자열**. 선행 0 보존 | 사용자 제공 확정 내용 |
| 코드 수명/횟수 | 서버 발급 후 5분, 일회용. 클라이언트가 수명·소비 여부를 추정하거나 자동 재시도하지 않음 | 서버 동작은 사용자 제공 내용, 실제 요청 미실행 |
| 토큰 수명 | 서버 정책은 24시간이라고 전달받았으나, 앱은 반환된 `expires_at`만 사용 | 24시간을 로컬에서 계산하는 fallback 없음 |
| 만료 필드 | `expires_at`: 초 단위 Unix timestamp 숫자, 유한·양수·미래 시각 검증. 문자열·bool·누락·과거값 거부 | 필드명·단위·타입은 사용자 제공 확정 내용 |
| 토큰 필드/성공 코드 | **임시 fixture:** HTTP 200, `access_token`: 유효한 opaque 문자열, 선택적 `token_type`은 있으면 `Bearer` | **실제 필드명·성공 상태 코드 미확정 / NOT VERIFIED** |
| 폐기 | HTTPS POST `/pair/revoke`, 현재 `Authorization: Bearer …`, 응답 `revoked`가 bool true여야 확인 성공 | 경로·헤더·응답 필드는 사용자 제공 확정 내용 |
| 폐기 성공 코드/본문 | **임시 fixture:** HTTP 200, `{"revoked":true}`. 현재 요청 본문 없음. 204·401을 폐기 완료라고 간주하지 않음 | 실제 성공 코드·요청 본문 요구사항 대조 필요 |
| 오류 | **임시 fixture 분류:** 교환 400/401/409/410은 잘못됨·만료·사용된 코드, 429는 잠시 대기, 503은 사용 불가, 408/504는 timeout. 폐기의 인증 거부는 폐기 미확인 | **실제 HTTP 코드·오류 JSON 미확정 / NOT VERIFIED** |

임시 항목은 `lib/translation/pairing_client.dart`의 `ProvisionalPairingWireContract` 한 곳에 격리했다. `PairingWireContract`를 교체·주입하면 UI나 저장소를 바꾸지 않고 실제 성공 필드·상태·오류 계약을 반영할 수 있다. 서로 다른 토큰 필드를 추측해 동시에 수용하지 않는다. 응답 불일치는 성공으로 표시하지 않는다.

서버 문서 확보 후 **토큰 필드명/타입, 성공 상태 코드, 폐기 요청 본문, 잘못된·만료·사용된 코드 및 제한/폐기 실패의 HTTP 코드·오류 envelope, 이미 만료/폐기된 토큰의 해제 재시도 규칙**을 대조해야 한다.

## UI 및 수명 주기

- 기존 테스터 버튼을 **번역 서버 연결**로 변경했다. 기존 테마·글꼴·Material 버튼/팝업을 상속하며 카테고리 풍경, SOS, 메인 5개 탭, 통역 결과 화면은 수정하지 않았다. UI UX Pro Max의 폼·접근성·비동기 피드백 지침을 적용했다.
- 숫자 키보드, 숫자만 입력, 최대 8자리, 붙여넣기 허용. 정확히 8자리일 때만 연결 버튼 활성화. 입력 중 서버 요청 없음. 연결 중 버튼 비활성화와 진행 표시, 컨트롤러/HTTP 계층 중복 방지.
- 연결 후 연결 상태·서버가 준 실제 만료 일시(기기 현지 날짜/시각)·연결 해제 버튼을 표시한다. 토큰 입력란·원문·표시/복사 기능은 제공하지 않는다. 코드도 제출·닫기·백그라운드 전환 시 비운다.
- Android **debug + 서버 기능 flag + 유효한 HTTPS 주소**의 기존 진입 조건을 유지했다. profile/release 기본 ML Kit 경로와 서버 기능 OFF 동작을 바꾸지 않았다. 릴리스 APK 검증은 수행하지 않았다.
- 기존 raw 토큰은 호환 가능하게 읽되 UI에는 만료 정보가 없는 이전 인증으로 구분하고, 해제 후 코드 연결을 안내한다. 긴 토큰을 새로 입력하는 UI는 제거했다.

## 보안 저장과 해제 일관성

- 기존 `TranslationTokenProvider`와 `flutter_secure_storage` 전용 namespace, HTTPS audience별 키를 재사용한다. 토큰·실제 만료 시각·해제 대기 여부를 **동일 키의 단일 버전 2 JSON 값**으로 저장한다. 내부 `expires_at_ms`는 밀리초, 서버의 `expires_at`은 초다. 기존 키/백업 제외 설정을 변경하지 않았다.
- 앱 재생성 시 저장값을 읽어 상태와 만료를 복원한다. 만료 시 토큰을 반환하지 않으며 새 코드 연결을 안내한다. 자동 갱신은 구현하지 않았다. 기존 번역 POST 필드/응답 파싱/Bearer 전달은 그대로다.
- 해제는 즉시 기기 내 사용을 막고, **해제 대기 상태의 영속 저장을 완료한 뒤** 서버 폐기를 요청한다. 그 뒤 네트워크/서버 요청이 실패하면 토큰을 재사용하지 않고 해제 재시도를 위한 보안 저장값을 유지한다. 확인된 이 대기 상태는 제공자 재생성 후에도 유지된다. 선행 저장 자체를 확인하지 못하면 서버 요청을 시작하지 않고 안전한 저장소 오류로 처리하며, 영속적인 사용 중단이 완료됐다고 주장하지 않는다.
- 서버 확인과 기기 내 삭제·존재 확인이 모두 끝나야 전체 해제 성공으로 표시한다. 서버만 성공했으면 기기 정리 미확인으로 구분한다. 명시적 **이 기기 인증정보만 지우기**는 서버 폐기를 확인하지 않았다는 경고와 결과를 별도로 표시한다.
- 네이티브 호출당 8초 timeout, 기존 대기열 격리·늦은 완료 추적을 유지했다. HTTP 교환/폐기는 15초 전체 제한(본문 포함), 기존 번역 요청은 45초다. `Future.timeout`을 네이티브 취소로 취급하지 않는다. 미완료 작업과 새 저장/삭제를 겹쳐 실행하지 않는다.
- 팝업 종료 후 교환 응답은 저장하지 않는다. 저장이 이미 시작됐다면 완료되어도 현재 제공자에서 자동 활성화하지 않고 안전한 저장소 오류 상태로 격리하여 완료 후 검증된 기기 정리를 요구한다. 대화상자 재열기는 앱의 캐시된 동일 제공자를 사용한다. 미확인 네이티브 작업 중 강제 프로세스 종료/재시작까지 안전하게 복구됐다고 모의 결과만으로 보장하지 않는다. 오래된 401과 폐기 완료는 저장된 **실제 토큰 값**을 비교하여 교체된 인증을 삭제하지 않는다.
- 클라이언트 취소가 서버의 코드 소비/토큰 발급을 취소한다고 보장하지 않는다. 교환 또는 저장 실패 뒤에는 새 코드가 필요할 수 있다. 실제 네이티브 저장·프로세스 중단/복원 동작은 별도 실기기 QA 대상이다.
- 토큰·코드·원문을 로깅/분석/일반 설정/소스/dart-define에 저장하지 않는다. 오류는 정해진 안전한 메시지만 표시하며 서버 오류 본문을 노출하지 않는다.

## 변경 파일

- 새 `lib/translation/pairing_client.dart`: HTTPS·취소·timeout·본문 제한·계약 어댑터.
- 새 `lib/translation/tester_pairing_controller.dart`: 연결/복원/만료/해제/실패/기기 정리 상태 관리.
- `lib/translation/tester_translation_token_provider.dart`: 단일 보안 레코드, 영속 해제 대기, 기존 보호 로직 재사용.
- `lib/translation/translation_messages.dart`, `lib/widgets/tester_token_settings.dart`: 코드 연결 안내 및 기존 인증 팝업 교체.
- `tool/conversation_messages.tsv`, `tool/traditional_zh.tsv` 및 현지화 생성물: 29개 메시지를 기존 6개 로케일 파이프라인으로 추가. 기존 ARB 항목은 그대로 유지.
- 새 `test/pairing_test.dart`, 변경 `test/tester_token_settings_test.dart`. 기존 저장소 보호 테스트는 유지했다.

## 빠른 검증

Flutter 3.47.9 / Dart 3.13.7. 의존성 변경 없음.

```powershell
python -X utf8 tool/generate_localization.py
flutter gen-l10n
flutter analyze --no-pub
python -X utf8 tool/check_localization.py
flutter test --no-pub test/pairing_test.dart test/tester_translation_auth_test.dart test/tester_token_settings_test.dart --dart-define=TRANSLATION_SERVER_ENABLED=true --dart-define=TRANSLATION_API_BASE_URL=https://translate.jungmin.site
flutter test --no-pub test/server_translation_test.dart
```

- 정적 분석: 진단 0개.
- 연결/보안 저장소/위젯 32개 + 기존 번역 클라이언트 10개: **42개 통과**. 모의 네트워크·가상 시간·제어 가능한 Future 사용. 실제 비밀정보 없음.
- 현지화: 995개 영어 키, 6개 로케일, 오류 0·영어 fallback 0. 기존 항목을 바꾸지 않고 29개 키만 추가했음을 비교했다. unused 후보는 보수적 정적 보고이며 자동 삭제하지 않았다.
- 실제 서버 계약 전체 대조·HTTPS·Android/ADB·네이티브 저장소·STT/TTS·번역 품질·전체 E2E·스크린샷·부하·배포는 **NOT RUN**. 서버/Caddy/모델 변경 없음.

관련 변경만 로컬 체크포인트로 기록하며 사용자 수정 문서 3개와 기존 미추적 파일은 포함하지 않는다. 커밋 해시는 완료 응답에 기록한다.
