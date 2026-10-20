# 간판한글 · 중간고사 Flutter 앱

외국인 여행자를 위한 단어 암기 앱입니다. UI는 영어, 학습 대상은 한국어입니다.

## 조사 결과와 구현 선택

- 최초 저장소에는 Word PRD/SRS v1.0·v1.1, HTML 프로토타입 및 Typecast 생성 도구만 있었습니다. Flutter 소스는 없었습니다.
- 기존 구현: 간판 단어 10개, 학습·복습·진도·localStorage 저장, 미완성 Typecast 음성.
- 미구현: Flutter 앱, 단어 퀴즈, STT 비교, 통역, 긴급 도움.
- 기획서의 Flutter 목표 및 사용자가 확인한 **Flutter 제출 필수** 조건에 따라 `flutter_app/`에 독립적인 Flutter 앱을 추가했습니다. HTML을 WebView로 감싼 앱이 아니라 Dart/Material 위젯 앱입니다.
- 기존 10개 단어와 예문, 영문 UI 방향, 네이비·파랑 디자인을 재사용했습니다. 원본 HTML·기획서·Typecast 도구는 변경하지 않았습니다.
- 새 Flutter 앱 기록은 기존 웹 프로토타입의 localStorage와 별개입니다. 자동 가져오기·계정 동기화는 제공하지 않습니다.
- 환경: Windows, Flutter 3.47.7 stable, Dart 3.13.5. 의존성은 `pubspec.lock`에 고정됩니다.

## 실행

Flutter SDK가 PATH에 있다면:

```powershell
cd C:\Projects\Ganpan\flutter_app
flutter pub get
flutter devices
flutter run -d <Android-device-id>
```

이 컴퓨터에 준비한 SDK로 실행하려면:

```powershell
cd C:\Projects\Ganpan\flutter_app
& C:\Users\aruu1\.codex\tools\flutter\bin\flutter.bat run -d chrome
# USB 디버깅이 활성화된 Android 기기를 연결한 뒤
& C:\Users\aruu1\.codex\tools\flutter\bin\flutter.bat devices
& C:\Users\aruu1\.codex\tools\flutter\bin\flutter.bat run -d <device-id>
```

브라우저 시연도 **동일한 Flutter/Dart 코드**를 사용합니다. 모바일 제출물은 Android APK 또는 Flutter 소스입니다. iOS 빌드는 macOS/Xcode 및 서명 설정이 필요합니다.

```powershell
flutter analyze
flutter test
flutter build apk --debug
flutter build web
```

APK 경로: `build/app/outputs/flutter-apk/app-debug.apk` (수업 시연용 debug 서명).
웹 빌드 경로: `build/web/`. `index.html`을 직접 열지 말고 HTTP 서버로 실행하세요.

## 제공 기능

- 홈: 학습 시작, 암기 진도, 6개 상황, 복습·퀴즈·발음·통역·긴급 도움 진입.
- Restaurant / Transport / Stay / Shopping / Sightseeing / Everyday: 단어 26개, 영어 뜻·로마자·한국어 예문·영어 해석.
- 단어: 뜻 공개 → 듣기 → I know this / Review again → 다음 카드 → 완료. 완료한 단어마다 즉시 로컬 저장합니다. 나가면 단어 판정은 보존되지만 세션 위치는 다시 시작합니다.
- 복습: 실제 사용자가 표시한 단어만 포함. 초기 가짜 복습 데이터 없음. 암기 판정하면 복습 목록에서 제거.
- 퀴즈: 최대 10문항, 보기 4개, 중복 정답 방지, 1회 응답, 정오답 안내, 결과 저장, 오답만 재도전. 퀴즈 오답은 복습 목록에도 추가.
- 진행률: 현재 암기 단어 / 전체 단어, 카테고리별 진도, 최근 10회 퀴즈 표시. 최대 50회 결과 저장.
- TTS: `flutter_tts`의 기기 한국어 음성. 음성 미설치·재생 실패 안내. Typecast 부끄 음성과는 별개이며 생성 권한 차단을 우회한 것처럼 표시하지 않습니다.
- STT: 마이크 버튼을 눌렀을 때만 권한·지원 여부 확인. 한국어 문장과 인식 텍스트를 함께 표시하고 띄어쓰기·문장부호를 제외해 일치 여부 비교. **실제 발음 정확도 점수를 계산하지 않습니다.**
- 음성 입력: 한국어·영어 인식 언어 선택. 거부·미지원·언어 미설치·네트워크·인식 실패 안내. 기기 음성 제공자가 오디오를 처리할 수 있음을 UI에 명시.
- 긴급: 112 경찰, 119 소방·구급. 먼저 번호 확인 대화상자 → 사용자 확인 → `tel:` 다이얼러. 직접 전화를 걸지 않습니다. 다이얼러 미지원·오류 시 수동 번호 안내. 한국어 긴급 표현 6개와 듣기.
- 로컬 저장 읽기/쓰기 오류 안내, 모바일 스크롤 화면, 320px 레이아웃 처리.

## 통역 제한 및 API 조사

**실제 한국어↔영어 번역은 미구현**입니다. 음성 인식은 연결했지만 번역 결과는 만들지 않고 `Translation unavailable`로 표시합니다. 사용 가능한 API 키·백엔드가 저장소에 없으며 익명 공개 번역 서버에 사용자 음성을 보내지 않습니다.

DeepL은 인증된 번역 API를 제공하며, 공식 문서는 키 보호를 위해 요청을 자체 백엔드로 보내도록 안내합니다. 추후 추가 시 서버 환경변수에 키를 보관하고 입력 제한·타임아웃·응답 오류 처리를 포함해야 합니다. 현재 클라이언트에는 키 입력 UI나 비밀 키가 없습니다.

- API 보안 근거: https://support.deepl.com/hc/en-us/articles/9773914250012-About-DeepL-API
- STT 설정 근거: https://pub.dev/packages/speech_to_text
- TTS 설정 근거: https://pub.dev/packages/flutter_tts
- 긴급 번호: https://english.visitkorea.or.kr/svc/contents/contentsView.do?menuSn=177&vcontsId=248145

## 코드

- `lib/content.dart`: 단어·예문·퀴즈 보기·STT 문자 정규화
- `lib/learning_store.dart`: 저장·복원·학습 판정·퀴즈 기록
- `lib/voice_service.dart`: TTS/STT 지원·권한·오류·마이크 종료
- `lib/main.dart`: Flutter 화면과 내비게이션
- `test/widget_test.dart`: 데이터·저장·퀴즈·학습·오류 안내·모바일 위젯 테스트
- `docs/VERIFICATION.md`: 실제 검증 범위와 제출 전 기기 체크

## 3분 시연 순서

1. Home → Restaurant → 단어 뜻 공개 → 듣기 → Review again.
2. Home → Review → 같은 단어 확인 → 복습 후 I know this.
3. Home → Word quiz → 정답/오답 확인 → 결과 → Retry missed questions.
4. Progress에서 암기 수·퀴즈 기록 확인 → 앱 종료/재실행 후 복원 확인.
5. Pronunciation practice → 예문 듣기 → 마이크 → 인식 텍스트와 정답 비교.
6. Voice interpreter → 번역 미지원 안내 확인.
7. Emergency help → 112 또는 119 확인 창 표시 → **Cancel**. 시연 중 실제 긴급전화는 걸지 마세요.
