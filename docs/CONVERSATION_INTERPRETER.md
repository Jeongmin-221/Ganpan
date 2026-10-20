# 대화 통역기 구현과 검증

2026-10-21. 개발 및 디자인 검토용 기능 개편이다. 최종 제출이나 배포 검증을 의미하지 않는다.

## 구현

- 상단 입력 방향 전환, 자동 읽기 설정, 번역 정보, 확인 후 대화 초기화. 큰 소개 배너 제거.
- 하단 고정 한국어/영어 마이크. 해당 언어의 STT 최종 결과 → 반대 언어 ML Kit 번역 → 선택적으로 반대 언어 TTS.
- 녹음 중지는 stt.stop으로 최종 인식을 기다린다. 전체 중지는 취소한다. notListening이 최종 텍스트보다 먼저 오는 경우도 처리한다. 결과 없는 인식 종료는 5초 후 오류로 정리한다.
- 한국어/영어 원문을 다른 위치와 색으로 표시. 각 말풍선에 번역 읽기/중지, 복사, 표현 저장. 실패 원문은 남기고 같은 메시지에서 재시도.
- 키보드 패널의 방향과 작성 중 텍스트는 탭 전환 후 유지. 전송할 때 원문과 방향을 고정한다. 빈 입력과 1000자 초과는 번역하지 않는다.
- 늦은 번역은 초기화/화면 종료 후 복원하지 않는다. 탭 이탈, 다른 화면에서의 음성 중단, 자동 읽기 끄기 뒤 늦은 결과가 자동 재생하지 않는다. 자동 읽기 끄기는 진행 중인 녹음을 취소하지 않는다.
- 엔진 모델 검사/최초 Wi-Fi 다운로드/실패 안내/자원 해제 재사용. 영어 결과는 en-US, 한국어 결과와 학습용 음성은 ko-KR 유지.
- 기존 TravelStore 저장과 중복 방지 재사용. 학습 데이터와 기존 6개 분야/28개 스테이지는 변경하지 않음.
- 4개 표시 언어와 26개 추가 정적 UI 메시지. 사용자 원문/엔진 결과는 UI 현지화로 바꾸지 않음.

대화 목록은 현재 세션 메모리에만 보관한다. 앱을 재실행하면 사라지므로 필요한 표현은 직접 저장한다. 자동 읽기만 ganpan.interpreter.autoTts.v1에 별도 저장한다.

## 검증 결과

| 항목 | 실제 결과와 한계 |
| --- | --- |
| flutter analyze | No issues found |
| flutter test | 전체 210개 통과. 기존 181개 + 대화 코어 15개 + UI 14개 |
| 음성 및 번역 흐름 | 테스트 대역과 플러그인 채널 모킹으로 양방향/최종 결과/명시적 중지/콜백 재연결/마이크 종료 후 TTS를 검증. 실제 기기 성공을 뜻하지 않음 |
| UI 및 저장 | 자동 읽기 저장 복원, 초기화 취소/확인, 원문 보존과 재시도, 복사, 표현 저장과 중복, 기존 학습 기록 보존, 탭 이탈, 긴 대화 스크롤과 하단 접근 검증 |
| 레이아웃 및 언어 | 4언어 320×568, 2배 글꼴, 키보드 inset 260px 테스트. 원문과 ko/en 엔진 방향이 UI 언어와 독립임을 검증 |
| 캡처 | 4언어 실제 Web 화면과 요청한 390×844 뷰포트의 위젯 대화 화면 저장. 위젯은 390×844이며 Chrome 실제 캡처 치수는 브라우저 배율에 따라 다름. 번역/음성 테스트 대역이며 실기기 캡처가 아님 |
| Web | 최신 JavaScript 빌드 성공. 기존 flutter_tts WebAssembly dry-run 경고 3건은 남음. Wasm 빌드 완료를 주장하지 않음 |
| 브라우저 실검증 | 초기 IAB 연결 실패 탭 차단 뒤 사용자가 Chrome에서 직접 앱을 열어 재개. Flutter 4언어 실제 렌더링/캡처, 키보드 입력, 방향 전환 시 원문 유지, 자동 읽기 재실행 복원 확인. HTML 4언어 안내/입력/초기화/설정 복원, 가로 넘침 없음 확인. HTML 캡처는 API 시간 초과로 미확보 |
| HTML | 단일 파일 빌드 성공. 기존 Typecast 회귀와 새 4언어 UI/미지원 상태/입력 안전성/설정/학습 기록 보존 로직 테스트 통과. 기존 Typecast 자산 0/20 pending |
| Android | adb devices 연결 기기 없음. 실제 모델 다운로드/오프라인 번역/번역 품질/STT 권한·인식/TTS 청취는 NOT TESTED. APK 빌드하지 않음 |
| PRD | 추가 Word 문서 5쪽과 Markdown 원본. 기본 렌더러의 LibreOffice 미설치 확인 후 설치된 Word로 PDF 변환, 모든 페이지 PNG 육안 확인. QA용 PDF/PNG는 ignored이며 최종 파일은 DOCX |

## 실행과 재검증

Flutter 명령은 flutter_app에서 실행한다.

```powershell
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
```

Web은 UI와 미지원 상태만 확인할 수 있다. Android 기기가 연결되면 flutter run으로 개발 실행하고 아래 절차를 수행한다. 기존 APK는 이번 변경을 포함하지 않으므로 최신 기능 검증에 사용하지 않는다.

HTML은 저장소 루트의 ganpan-design.html을 연다. 소스를 바꾸면 다음을 실행한다.

```powershell
node design/build.cjs
npm.cmd --prefix design test
```

위젯 캡처 재생성은 Windows에서 설치된 맑은 고딕/중국어/일본어 폰트와 build/web/assets/fonts/MaterialIcons-Regular.otf를 사용한다. 일반 테스트에서는 해당 폰트나 캡처 경로를 요구하지 않는다.

```powershell
flutter test test/conversation_ui_test.dart --dart-define=CAPTURE_INTERPRETER=true --plain-name "raw conversation text"
```

PRD의 편집 원본은 PRD_CONVERSATION_INTERPRETER_v1.2.md이며 build_interpreter_prd.py로 DOCX를 재생성할 수 있다. Python docx 패키지가 필요하다. 재생성 후 Word 또는 LibreOffice로 페이지를 렌더링해 검토한다.

Chrome 반응형 override를 요청했으나 실제 CSS 폭은 브라우저 배율에 따라 차이가 있었다. HTML 소형 화면에서 측정한 CSS 폭은 338px이고 가로 스크롤 폭도 338px이었다. 정확한 320px와 2배 글꼴 및 IME는 위젯 테스트 결과로 구분한다. 검증 후 원래 한국어 UI/자동 읽기 켜짐을 복원하고 임시 브라우저 크기를 해제했다. 학습 답안을 제출하거나 기록을 초기화하지 않았다.

## Android 실기기 확인 순서

1. 기존 사용자 데이터를 삭제하지 않고 개발 앱을 실행한다. 자동 읽기 기본값과 저장/복원을 확인한다.
2. 한국어 마이크 → 말하기 → 녹음 중지 → 영어 번역 의미와 실제 영어 음성을 확인한다. 이어 영어 마이크에서 반대 흐름을 확인한다.
3. 마이크 권한 거부, 미설치 인식 언어, 무음, 모델 미설치/다운로드 실패, TTS 음성 미설치 오류를 확인한다. 실패 원문의 재시도와 읽기 수동 중지를 확인한다.
4. 재생 중 마이크 누르기, 녹음 중 자동 읽기 끄기, 번역 중 탭 전환/대화 초기화, 빠른 연속 입력을 확인한다. STT/TTS가 겹치거나 화면 이탈 후 음성이 되살아나면 실패다.
5. 모델 준비 뒤 오프라인 텍스트 번역, 복사 붙여넣기, 같은 표현 중복 저장, Travel Vocabulary 확인과 재실행, 영어 TTS 후 한국어 학습 복귀를 확인한다.
6. 기기·Android 버전·TTS/STT 엔진·날짜와 실제 관찰을 기록한다. 미실행 항목에 PASS를 쓰지 않는다.

## 주요 파일

- lib/translation/conversation_controller.dart: 고정 방향 메시지와 비동기/음성 경합 제어.
- lib/screens/interpreter_page.dart: 대화 화면과 저장/키보드/자동 읽기 설정.
- lib/voice_service.dart: 최종 인식 이벤트, 명시적 녹음 종료, 반복 초기화 콜백 재연결.
- lib/screens/sign_home.dart: Interpreter 탭 활성 상태만 전달.
- tool/conversation_messages.tsv 및 ARB/gen_l10n 생성물: 4개 언어 정적 문구.
- test/conversation_test.dart, conversation_ui_test.dart 및 기존 번역/저장/내비게이션 테스트: 관련 흐름 회귀.
- design/ganpan-source.html, ganpan-design.html: 별도 HTML UI 미리보기. 기존 학습 HTML을 전면 복제/재작성하지 않음.

중국어/일본어 통역 엔진 확장, 전체 대화 영구 저장, 상시 인식, 계정 동기화, 배포 빌드는 포함하지 않았다.
