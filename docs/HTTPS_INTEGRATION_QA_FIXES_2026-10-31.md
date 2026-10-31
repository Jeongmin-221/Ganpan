# HTTPS 통합 QA 수정 — 2026-10-31

범위: 현지화 생성물 누락, 번역 전 음성 중지 대기, 테스터 보안 저장소 대기. 실제 서버 요청·토큰 사용·Android 빌드/실기기·ADB·배포는 수행하지 않았다.

## 현지화

- 시작 시 Git 추적 중인 `flutter_app/lib/l10n/generated/app_localizations{,_en,_ja,_ko,_zh}.dart` 5개가 작업 트리에서 삭제돼 있었다. ARB, `l10n.yaml`, `pubspec.yaml`의 `generate: true`, 6개 UI 로케일 구성은 정상이었다.
- `docs/LOCALIZATION.md`의 기존 TSV → ARB → `flutter gen-l10n` 절차를 확인했다. 우선 현재 ARB에서 `flutter gen-l10n`만 실행했으며 **5개 모두 HEAD와 동일하게 재생성**됐다. 삭제를 실행한 명령/주체는 저장소 기록으로 확인할 수 없어 SDK 업데이트 탓으로 단정하지 않았다.
- 이후 이번 저장소 복구 안내에 필요한 `testerTokenStorageError` 한 문구만 기존 TSV 원본에서 6개 로케일에 수정하고, 기존 생성 절차와 Dart 포맷을 적용했다. ARB 키 집합·나머지 번역·생성 Dart API·로케일 선택기는 유지했다.
- 재생성 직후 분석에는 기존 `tool/qa_p1_p2_check.dart`의 상대 import 4개에 대한 info 진단이 남았다. 사용자 추가 승인에 따라 해당 4줄만 동일한 `package:ganpan/...` import로 변경했다.

## 음성 중지와 번역 준비

- `VoiceService`의 네이티브 중지에 8초 제한을 적용하고, 실패 여부를 호출자가 확인하도록 했다. 오래된 중지 완료는 기존 음성 세대 검사로 현재 상태를 갱신하지 않는다.
- `ConversationController.stopAudio`에는 10초 제한과 오디오 작업 세대 검사를 적용했다. 번역 준비를 `try/finally` 안으로 옮겨 실패 시 원문을 유지하면서 busy/pending을 해제하고, 기존 현지화된 음성 실패 안내를 표시한다. 실패한 준비 뒤에는 HTTP 요청이나 TTS 재생을 시작하지 않는다.
- HTTP 서비스의 **45초 제한은 변경하지 않았다**. 중복 전송 차단, 명시 취소, 화면 종료 시 오래된 결과 무시, ML Kit 선택 정책은 유지했다.

## 보안 저장소

- 각 네이티브 저장·조회·삭제·존재 확인에 8초 제한을 적용했다. Dart 대기열은 안전한 오류로 끝나므로 토큰 UI의 finally가 실행되고 버튼이 다시 활성화된다. 저장소 오류 시 입력란을 비운다.
- `Future.timeout`이 실제 네이티브 작업을 취소했다고 간주하지 않는다. 타임아웃된 실제 Future를 추적하고, 해당 제공자의 후속 읽기/쓰기/무효화를 차단한다. 늦은 완료는 완료 표시만 바꾸며 등록 성공이나 삭제 성공으로 상태를 바꾸지 않는다.
- **재확인:** 진행 중인 원래 작업이 완료된 후 사용자가 기존 **토큰 삭제**를 다시 누른다. 해당 서버의 키만 삭제하고 존재 확인이 false인 경우에만 오류 격리를 해제한다. 그 후 토큰을 재등록한다. 원래 작업이 미완료이거나 삭제 확인에 실패하면 성공을 표시하지 않는다.
- 네이티브 작업이 영구 미응답이면 안전한 오류 상태가 유지된다. 미완료 작업과 새 작업을 겹쳐 실행하여 성공을 꾸미지 않는다. 앱은 제공자를 캐시하므로 대화상자를 닫았다 열어도 격리가 우회되지 않는다.
- HTTPS audience별 키, 새 토큰을 오래된 401이 삭제하지 않는 비교, 비밀정보 미기록, Android debug 제한을 유지했다.

## 검증

Flutter 3.47.9 / Dart 3.13.7. 패키지 업데이트 없음. 모든 HTTP·네이티브 저장소/음성 호출은 모의 환경에서 검증했다. 타임아웃은 가상 시간과 제어 가능한 Future를 사용했다.

```powershell
flutter analyze --no-pub
flutter test --no-pub test/tester_translation_auth_test.dart test/tester_token_settings_test.dart test/translation_preparation_timeout_test.dart --dart-define=TRANSLATION_SERVER_ENABLED=true --dart-define=TRANSLATION_API_BASE_URL=https://translate.jungmin.site
flutter test --no-pub test/server_translation_test.dart test/conversation_test.dart
```

- 인증 단위·토큰 설정 위젯·음성 중지 회귀: 20개 통과. 새 회귀는 조회/존재 확인의 무응답, 늦은 저장·삭제, 잘못된 삭제 성공 응답, UI 복구, 음성 중지 실패/재시도/취소/종료를 포함한다.
- 기존 서버·대화 흐름: 29개 통과. STT → 번역 → TTS 정상 흐름과 오래된 응답/인증 실패 보호를 포함한다.
- `flutter analyze --no-pub`: **No issues found**, 오류/경고/info **0개**. 관련 테스트 합계 **49개 통과**. 검사를 비활성화하거나 제외 범위를 늘리지 않았다.

## 변경 파일

- 런타임 6개: `lib/voice_service.dart`, `lib/translation/conversation_controller.dart`, `tester_translation_token_provider.dart`, `translation_service.dart`, `translation_messages.dart`, `lib/widgets/tester_token_settings.dart` (모두 `flutter_app/` 기준, translation 파일은 같은 디렉터리).
- 현지화 20개: `tool/conversation_messages.tsv`, `tool/traditional_zh.tsv`, `lib/l10n/app_*.arb` 11개, `generated/app_localizations*.dart` 5개, `message_catalog.dart`, `ui_messages.dart`.
- 테스트 3개: `test/tester_translation_auth_test.dart`, `test/tester_token_settings_test.dart`, 새 `test/translation_preparation_timeout_test.dart`.
- 사용자 추가 승인된 `tool/qa_p1_p2_check.dart` import 4줄과 이 보고서. 의존성·서버·Flutter UI 구조 변경 없음.
- 기존 사용자 수정 문서 `README.md`, `docs/ANDROID_DEVICE_TEST.md`, `flutter_app/README.md` 및 기존 미추적 파일은 체크포인트에 포함하지 않는다. 커밋 해시는 완료 응답에 기록한다.

## 실기기 QA 범위

실제 Android Keystore 동작·암호화/삭제/재시작, 네이티브 TTS/STT, HTTPS 인증 양방향 번역, 실제 만료/폐기 오류 계약은 별도 실기기 통합 QA 대상이다. 모의 통과를 실제 서버 연결 또는 번역 품질 PASS로 취급하지 않는다. 서버 설정·프로세스·Caddy는 변경하지 않았다.
