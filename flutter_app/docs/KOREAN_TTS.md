# 한국어 TTS 통합 및 검증

2026-10-20 · 구현 커밋 `19fd090`. 기존 디자인과 단계형 학습 구조를 유지한 음성 기능 개선이다. 실제 Android 음성 출력은 **NOT TESTED**다.

## 기존 상태와 확인된 문제

기존 의존성은 flutter_tts 4.2.5, speech_to_text 7.5.0이며 이를 재사용했다. VoiceService.say가 ko-KR 지원 확인 → 언어 설정 → 속도 → speak를 호출하고 있었다. 따라서 모든 버튼의 호출이 빠진 문제는 아니었다. 앱이 사용하는 기기 엔진 초기화는 패키지가 담당하며 별도의 공개 initialize 메서드는 없다. 언어·음성 조회와 설정을 await한 후 speak하도록 유지·보강했다. API·서버·유료 음성을 추가하지 않았다.

확인한 개선점:

- 빈 문자열 처리, 한국어 음성 열거/선택, 설정 반환값 오류 처리가 부족했다.
- busy 중 새로운 재생 요청을 버렸고, STT cancel 실패가 TTS stop을 막을 수 있었다.
- 기존 speaking 상태가 초기 준비와 실제 요청 상태를 구분하지 못했고 일부 실패에서 activeText가 남았다.
- 탭 이동·일반 라우트 이동의 중단 처리가 일관되지 않았다.
- 간판 단계와 문장 완성 단계에 음성 버튼이 없었다. 듣기 단계는 음성 실패 시 답안 확인이 막혔다.
- 웹 패키지는 속도를 SpeechSynthesis의 rate로 직접 전달한다. 기존 모바일 기준 .42를 그대로 보내면 웹 기본 속도 1보다 크게 느려진다.
- 브라우저에서 첫 요청은 한국어 음성 미지원으로 반환했으나 나중 재시도는 재생 시작/완료 이벤트를 반환했다. 음성 데이터가 영구 미설치라고 단정할 수 없으며 초기 음성 목록 로딩 가능성을 고려했다.

API·플랫폼 차이는 설치된 패키지 소스 및 [flutter_tts 공식 문서](https://pub.dev/packages/flutter_tts)를 확인했다.

## 공통 서비스 구조

VoiceService의 기존 say / stop / listen / rate 인터페이스를 유지했다. 모든 화면이 같은 서비스 인스턴스를 사용한다.

1. 입력 정리 및 빈 입력 처리. 같은 활성 문구를 다시 누르면 중단한다.
2. 세대 번호로 이전 요청을 무효화한다. 엔진 준비는 직렬 처리하되 마지막 요청만 실행한다.
3. 활성 STT를 취소하고 이전 TTS를 중단한다. TTS만 사용할 때 마이크 초기화나 권한 요청은 하지 않는다.
4. ko-KR 지원을 확인한다. 웹의 첫 음성 목록 지연은 250ms 간격으로 최대 3회 추가 조회한다.
5. ko-KR 설정 후 기기가 반환한 한국어 음성을 조회한다. 미설치 표시 음성을 제외하고, 오프라인 음성과 품질을 우선한다. 고정 엔진·Voice ID를 요구하지 않는다. 열거/선택 미지원 시 지원 확인된 한국어 기본 음성을 사용한다.
6. 기존 저장 속도를 적용한다. 네이티브는 .2–.65 범위, 웹은 저장값/.42를 .5–1.6 범위로 매핑한다. 기존 저장 키·스키마는 바꾸지 않았다. Slow=.30, Normal=.42, Fast=.58이며 기존 세부 슬라이더도 유지한다. 실제 청취 속도/자연스러움은 기기별 확인이 필요하다.
7. Android QUEUE_FLUSH를 사용하고 재생 시작·완료·취소·오류 콜백으로 상태를 갱신한다. 실패 시 준비/재생 표시를 해제한다. 플랫폼 준비 호출은 8초 제한, 완료 이벤트 누락 시 60초 후 재생을 중단하고 재시도를 안내한다.
8. STT 시작은 TTS 중단을 먼저 await하고 이전 TTS 콜백을 무효화한다. 반대 방향도 이전 STT 응답을 무효화한다.

공통 KoreanAudioButton은 실제 서비스 상태로 준비/중단 아이콘·라벨을 바꾼다. 타이머 애니메이션으로 재생을 흉내 내지 않는다. 오류 안내에는 한국어 데이터 설치·엔진 활성화·재시도·미디어 볼륨 확인을 제시한다.

VoiceNavigationObserver가 push/pop/replace와 모달 이동 시 즉시 중단한다. 관리되는 화면은 늦게 dispose될 때 새 화면의 음성을 다시 중단하지 않는다. 별도 호스트에 표시된 화면은 기존 종료 시 중단을 유지한다. 앱 비활성화/백그라운드에서 중단하고, 루트 종료 시 서비스와 타이머를 정리한다. 전체 UI 구조는 바꾸지 않았다.

## 화면별 연결

| 화면 | 재생 대상 및 보호 규칙 |
| --- | --- |
| Home | My Vocabulary의 해당 한국어 단어. 상세 진입 없이 요청·중단 상태 표시 |
| Learn 간판·단어 | 현재 문제 card.ko. 영어 뜻이나 사진 전체 OCR을 전달하지 않음 |
| Learn 듣기 | 문제 card.ko와 영어 정답 선택지가 동일 데이터에서 파생. 원문 자동 공개 없음. 명시적 Show text 대안, 오류 후 재시도, 확인 후 원문+뜻, 다음 문제에서 중단·상태 초기화 |
| Learn 문장 완성 | 정답 확인 이후 card.example을 공개하고 읽기 버튼 제공. 확인 전 완성 문장 버튼 없음 |
| Collection 상세 | 단어/간판 문구와 예문 별도 버튼. 예문이 비면 예문 영역·버튼 생략 |
| Review·자유 학습·여행 단어 | 기존 PhotoLesson의 단어와 공개된 한국어 예문. 재생만으로 판정·복습 완료·진도 저장하지 않음 |
| 발음 연습 | 목표 예문 듣기 → TTS 중단 후 STT 시작 → 기존 인식 문자 비교 유지. 발음 정확도 점수라고 표현하지 않음 |
| Settings | Slow/Normal/Fast, 기존 세부 속도, “안녕하세요. 반갑습니다.” 미리듣기, 기존 설정 저장 |

긴급 표현의 기존 TTS도 같은 서비스를 계속 사용한다. 일반 퀴즈 답안 처리·오답 재도전·단계 해금·복습 예정일은 변경하지 않았다.

## Android 확인

기존 AndroidManifest.xml에는 Android 11+ TTS_SERVICE 조회, RecognitionService 조회, RECORD_AUDIO, INTERNET이 이미 있다. TTS에 필요한 queries가 있으므로 Manifest·Gradle·SDK 설정·권한은 추가 변경하지 않았다. 마이크 권한은 기존 STT 용도이며 일반 TTS에서 요청하지 않는다. SDK/Kotlin 설정은 기존 프로젝트 구성을 보존했다.

`adb devices`: 연결 기기 없음. `avdmanager list avd`: AVD 없음. 새 에뮬레이터나 시스템 음성을 임의 설치하지 않았고 Android 디버그 실행·빌드를 하지 않았다.

## 검증 결과

| 검증 | 결과 |
| --- | --- |
| flutter analyze | PASS · No issues |
| flutter test | PASS · 114개 (기존 88개 보존 + TTS 26개) |
| flutter build web | JS 빌드 성공. 패키지의 기존 Wasm dry-run 경고는 남음. Wasm 지원 완료로 취급하지 않음 |
| 실제 브라우저 | Home 요청/중단 아이콘, 미지원 안내, Settings 미리듣기 시작·완료 이벤트, Slow 선택 후 새로고침 복원, Normal 원상 복구 확인 |
| 실제 Android 음성 | NOT TESTED · 기기/AVD 없음 |
| 실제 음성 청취/품질 | NOT TESTED · 브라우저 완료 이벤트를 실제 청취 성공으로 간주하지 않음 |
| 실제 STT·기기 생명주기·엔진별 속도 | NOT TESTED · 자동 테스트에서 호출 순서와 상태만 검증 |

새 테스트 `test/tts_integration_test.dart`에는 한국어 초기화·언어 거부·음성 선택/기본값·단어/예문 원문·빈 입력·연속 요청·이전 재생 중단·오래된 콜백·완료/취소/실패·빠른 완료 이벤트·속도 매핑·설정 저장/복원·STT 전환·dispose·Home/Collection/Review/Learn/발음 연습 연결·듣기 정답 노출 방지·텍스트 대안·문제 이동·완료 콜백 누락·라우트 교체 후 이전 화면 정리 충돌 검증이 포함된다. 기존 백그라운드 중단·저장 복원·작은 화면/2배 글꼴·퀴즈/Undo 회귀 테스트도 통과했다. 모두 플랫폼 mock 또는 위젯 테스트이며 실제 소리를 출력한 증거가 아니다. 웹 초기 목록 재조회 자체는 kIsWeb 분기이므로 네이티브 mock 테스트의 커버리지와 구분한다.

화면 증거는 실제 Flutter web 브라우저 캡처다. Android 캡처가 아니다.

- [초기 Home 미지원 안내](tts/home-unavailable.png)
- [Home 요청 상태](tts/home-request.png)
- [Slow 미리듣기 완료 이벤트](tts/settings-preview.png)
- [새로고침 후 Slow 복원](tts/settings-restored-slow.png)
- [Normal 복구 후 최종 빌드 완료 상태](tts/settings-normal-result.png)

## 수정 파일과 보존 범위

- 서비스: lib/voice_service.dart, lib/voice_navigation.dart
- 공통 버튼: lib/widgets/korean_audio_button.dart
- 루트 연결: lib/main.dart, lib/screens/sign_home.dart
- 화면: lib/path/stage_lesson.dart, lib/screens/home_dashboard.dart, card_preview.dart, photo_lesson.dart, voice_page.dart, settings_panel.dart
- 테스트: test/tts_integration_test.dart
- 문서: 이 보고서, README, 화면 증거

6개 분야·28개 스테이지·80% 통과 기준·학습/복습 저장·진도 계산·콘텐츠·기획서·웹 프로토타입을 수정하지 않았다. 기존 테스트를 삭제하거나 완화하지 않았다. 원격 push·파괴적 Git 명령·최종 APK 빌드를 하지 않았다.

기존 APK SHA-256 동일: `8cda639b651ece95bca7979b070e516709c008e8ecf5aca76fffe7be1e2c4028`.

로컬 구현 커밋: `19fd090` (서비스·화면 통합·26개 테스트). 문서와 화면 증거는 별도 로컬 커밋으로 보존한다.

## 실행과 기기에서 남은 확인

flutter_app에서 `flutter pub get`, `flutter run -d <Android-device-id>` 또는 `flutter run -d chrome`. 현재 PC Flutter는 `C:\Users\aruu1\.codex\tools\flutter\bin\flutter.bat`이다.

Android 기기에 한국어 TTS 데이터를 설치/활성화한 뒤 My → Settings → Preview Korean voice에서 실제 청취, Slow/Normal/Fast 비교, 재시작 설정 유지, Home·Collection·Review·듣기 단계 재생을 확인해야 한다. 음성 도중 다른 화면/백그라운드/마이크로 전환해 소리가 끊기는지도 직접 확인해야 한다. 한국어 데이터 제거·엔진 비활성화 시 오류 안내, 권한이 없는 STT 전환도 기기에서 확인해야 한다.
