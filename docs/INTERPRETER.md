# Ganpan · 통역 및 여행 단어장 구현 보고서

2026-10-21. Flutter 초기 개발 앱의 기능 확장 기록이며 최종 제출·배포 검증을 의미하지 않는다.

## 구현 상태

| 범위 | 구현 |
| --- | --- |
| 통역 | 한국어 ↔ 영어 텍스트 입력, 언어 전환, 기존 STT 음성 입력과 명시적 텍스트 채택, 결과 읽기·복사·직접 저장, 로딩·모델 다운로드·오류 처리 |
| 번역 엔진 | google_mlkit_translation 0.15.1 / Google ML Kit Android 온디바이스 번역. 최초 Wi-Fi 모델 다운로드 후 기기에서 번역. API 키·유료 서버·가짜 번역 없음 |
| 지원 플랫폼 | 번역은 Android에서 활성화. Web·Windows·iOS 등은 미지원 안내와 비활성 번역 버튼. 텍스트 입력과 지원되는 기기 음성 도구는 유지 |
| 통역 단어장 | 한국어/영어 정규 방향, 저장일, 암기·복습 상태. 정규화한 동일 쌍 중복 방지. Travel Vocabulary에서 확인 |
| 기본 콘텐츠 | 기존 26개 Word 객체·ID를 재사용하고 새 표현 4개 추가. 별도 여행 단어장 총 30개, 기존 6분야·28단계 콘텐츠는 변경하지 않음 |
| 전용 학습 | 뜻 맞히기, 한국어 듣기, 영어 뜻에 맞는 한국어 예문 선택, 피드백, 오답만 재시도, 직접 암기 표시, 개별 응답/정답 수 저장 |
| TTS | 기존 say는 계속 ko-KR. 통역 영어 결과는 sayEnglish의 en-US. 요청마다 언어·기기 음성을 새로 설정해 이후 한국어 학습으로 복귀 |

접근: My → Your toolkit → Interpreter / Travel Vocabulary. Settings → Interpreter, Travel Vocabulary → Open interpreter에서도 연결된다. 기존 여행 카테고리·PhotoLesson·QuizPage는 Original category practice에 보존했다.

듣기는 한국어 원문을 자동으로 공개하지 않는다. 음성 요청 이후 답을 선택하거나, 사용자가 Show text instead of audio를 눌러 명시적 대안을 사용한다. 정답 확인 후 뜻과 예문이 공개된다. TTS를 눌렀다는 이유만으로 암기·복습 완료 처리하지 않는다.

## 설계와 데이터 보호

- TranslationEngine 어댑터와 TranslationController로 기기 API·상태를 분리했다. 원문과 번역 방향을 결과에 함께 보관해 저장/읽기 대상을 뒤바꾸지 않는다.
- 모델 다운로드/번역 실패 시 이전 결과를 지우고 재시도를 안내한다. 빈 입력/1000자 초과는 실행하지 않는다. 언어 전환·입력 수정·화면 종료 이후 늦게 도착한 결과는 화면에 반영하지 않는다. 준비/번역 요청은 3분 후 오류 처리한다. ML Kit 모델 다운로드 자체는 SDK에서 계속될 수 있다.
- OnDeviceTranslator는 번역 성공·실패 모두 close한다. 음성 입력은 기존 VoiceService.listen을 사용하며 TTS/STT 충돌 방지와 인식 문자 비교 정책을 보존했다.
- 저장 키는 새 `ganpan.travel.v1`이다. 기존 LearningStore/PathStore 키·스키마·복습 예정일·80% 통과 기준을 수정하지 않았다.
- 여러 화면의 TravelStore가 앱 내 공유 쓰기 큐와 최신 레코드로 병합한다. 저장이 거부되면 메모리 상태와 SharedPreferences 캐시를 복구한다. 손상·잘못된 타입·미래 버전 레코드는 덮어쓰지 않는다.
- 기존 기본 단어의 초기 암기/복습 표시는 기존 marks에서 읽되, 새 여행 연습 결과는 별도 키에 저장한다. 새 진도는 Travel Vocabulary에서 표시하며 기존 Home/My 통계·단계 진도에 합산하지 않는다.
- 오답이면 여행 복습 필요, 정답이면 복습 필요 해제. 암기 완료는 직접 표시한다. 기존 예정일 복습 알고리즘에는 영향을 주지 않는다.
- 새 여행 연습은 개별 결과를 영구 저장하지만 현재 문항 위치까지 세션 재개하지는 않는다. 기존 단계/사진/퀴즈의 세션 재개는 유지한다.
- Google 공식 출처 배지를 결과와 저장 표현에 사용하고 설명/링크를 제공한다. 원본 출처는 flutter_app/assets/translation/README.md에 기록했다.

주요 파일:

- flutter_app/lib/translation/translation_service.dart
- flutter_app/lib/screens/interpreter_page.dart
- flutter_app/lib/travel/travel_store.dart, travel_exercise.dart
- flutter_app/lib/screens/travel_vocabulary_page.dart, travel_practice_page.dart
- flutter_app/lib/voice_service.dart (영어 요청 추가), screens/voice_page.dart, sign_home.dart, settings_panel.dart
- flutter_app/lib/widgets/translation_credit.dart, assets/translation/google-translate.png
- pubspec.yaml/lock 및 관련 테스트 3개 파일. 이전 통역 미지원 화면 테스트는 새 입력/결과 미생성 확인으로 갱신했다.

기획서·기존 웹 프로토타입·기존 간판/단계 콘텐츠·기존 학습 저장 구현을 변경하지 않았다.

## 검증 결과

| 항목 | 결과 / 한계 |
| --- | --- |
| flutter analyze | PASS · No issues |
| flutter test | PASS · 141개: 기존 114개 + 통역 11개 + 저장/UI 9개 + 여행 학습 7개 |
| 관련 테스트 | 먼저 각 단계의 테스트를 실행한 후 체크포인트. 최종 통합 상태에서 전체 회귀 통과 |
| Android debug APK | PASS · assembleDebug 성공. 컴파일·패키징 검증이며 설치/실행 검증이 아님 |
| APK 메타데이터 | com.ganpan.ganpan, v1.0.0 (1), min SDK 24, target/compile SDK 36, arm64-v8a/armeabi-v7a/x86_64 |
| Flutter Web | JS 빌드 성공. 기존 flutter_tts Wasm dry-run 경고는 남음. ML Kit 번역 미지원 UI 실제 확인 |
| 브라우저 최소 확인 | My 진입점, Web 통역 미지원·버튼 비활성·결과 미생성, 기본 30개 목록 및 뜻 문제 진입. 저장/정답을 임의 입력하지 않음 |
| 자동 테스트 내용 | 방향/정규 결과, 모델 다운로드·실패/close, 비동기 결과 폐기, 한국어/영어 TTS 요청, STT 텍스트 채택·복사, 저장·중복·복원·동시 인스턴스 병합·저장 거부 캐시 복구·기존 키 보존·손상 보호, 정답/오답·재시도·암기·듣기 비노출·320px 2배 글꼴 |
| 실제 Android | NOT TESTED · 연결 기기/AVD 없음. 모델 다운로드·번역 품질·오프라인 실행·TTS 청취·STT 권한/인식·시스템 뒤로가기/백그라운드 전환은 기기 검증 필요 |
| iOS | 번역은 비활성. 패키지의 최소 요구에 맞춰 배포 타깃 15.0→15.5만 정렬. Windows 환경에서 iOS 빌드/실행은 미검증 |

Native ML Kit 및 음성 테스트는 플랫폼 채널 mock이다. 해당 테스트와 APK 빌드를 실제 번역/청취 성공으로 기록하지 않는다. TTS의 KGP 사용에 관한 Flutter 미래 호환성 경고가 있으나 현재 빌드는 성공했다. 이번 작업에서 무관한 플러그인 업그레이드/포크를 하지 않았다.

## 최신 Android debug APK

경로: `C:\Projects\Ganpan\flutter_app\build\app\outputs\flutter-apk\app-debug.apk`

SHA-256: `43b8e62cdeca2a114a2db99430b152d6ab415bc9fd47d27babd199dd3ef0fe8a`

디버그 테스트용이며 최종 제출/release APK가 아니다. build 폴더는 Git에서 제외되므로 다른 체크아웃에서는 다시 빌드해야 한다. 이전 APK는 `flutter_app/build/checkpoints/app-debug-before-20261021.apk`에 보존했다.

실행/검증 명령은 flutter_app에서:

```powershell
& C:\Users\aruu1\.codex\tools\flutter\bin\flutter.bat analyze
& C:\Users\aruu1\.codex\tools\flutter\bin\flutter.bat test
& C:\Users\aruu1\.codex\tools\flutter\bin\flutter.bat run -d <Android-device-id>
& C:\Users\aruu1\.codex\tools\flutter\bin\flutter.bat build apk --debug
```

## 체크포인트와 다음 작업

- e5fc322: 시작 상태·순서 인계 문서
- c0b4a97: Android 통역·영어 TTS 연결
- e983dda: 통역 단어장·30개 기본 표현
- efa4be2: 전용 여행 표현 학습
- d1df018: 저장 경합/실패 보호·플랫폼 구성·출처 표시와 추가 검증

원격 push·reset/clean/stash/rebase/force push를 하지 않았다. 다음 세션은 [CODEX_HANDOFF.md](CODEX_HANDOFF.md)와 Git 상태를 먼저 확인한다. 우선 남은 작업은 [Android 실기기 테스트 절차](ANDROID_DEVICE_TEST.md)의 실제 실행이다. 하드웨어 검증 결과와 사용자의 디자인/기능 검토 이후 다음 범위를 정한다.

화면 증거: [Web 미지원](../flutter_app/docs/interpreter/web-unavailable.png), [Travel Vocabulary](../flutter_app/docs/interpreter/travel-vocabulary.png), [전용 뜻 문제](../flutter_app/docs/interpreter/travel-practice.png). 실제 Flutter web 캡처이며 Android 캡처가 아니다.

## 확인한 원문 문서

- [ML Kit Android 번역 API 및 SDK 요구](https://developers.google.com/ml-kit/language/translation/android)
- [Flutter 브리지 패키지와 모델 관리 API](https://pub.dev/packages/google_mlkit_translation)
- [ML Kit 번역 출처 지침](https://developers.google.com/ml-kit/language/translation/translation-terms), [Google 출처 배지 지침](https://docs.cloud.google.com/translate/attribution)
