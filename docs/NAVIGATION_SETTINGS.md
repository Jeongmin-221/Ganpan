# 하단 내비게이션 개편·My 설정 확장 검증

2026-10-21. 기준 `e731f20` → 모델 `a17a997`, UI `0772e3d`.

## 구현

- 하단 탭: **Learn / Collection / Home / Interpreter / My**. 최초 선택은 중앙 Home(index 2). 브랜드 파랑·둥근 배경으로 가볍게 강조하고 reduce motion 설정을 존중한다. 320px 및 큰 글꼴에서는 아이콘과 현재 탭의 별도 라벨을 사용해 긴 Interpreter/일본어 라벨 충돌을 방지한다.
- 기존 InterpreterPage/Google ML Kit 엔진을 탭에 재사용했다. 탭 이동에도 입력·번역 방향·결과·스크롤을 보존한다. 탭을 나갈 때 키보드와 음성을 정리한다. 공통 앱 바와 언어 메뉴는 하나다. 앱 표시 언어는 기존 한국어↔영어 통역 방향과 무관하다. Web 미지원 안내는 유지한다.
- Review 탭만 제거했다. Home의 오늘 복습 카드와 Collection의 복습 요약·버튼에서 ReviewPage로 이동한다. Collection에는 기존 ReviewPanel의 목록·필터도 펼쳐서 사용할 수 있다. 예정일/판정/오답 로직을 복제하지 않았다. 복습 완료는 복습 화면으로, 뒤로가기는 Home 또는 Collection으로 돌아간다. 자유 학습의 기존 완료 동작은 유지한다.
- My Learning: 완료 스테이지, 분야별 진행률, 기존 학습 기록·통계·도구를 유지한다.
- Learning Settings: 합격 기준, 기존 로마자/목표/관심 분야/동작 줄이기.
- Audio Settings: 음량·기존 속도·한국어/영어 미리듣기.
- Language: 공통 LocaleController의 4개 언어를 My에서도 직접 선택한다.
- Privacy & About: 오프라인 정책 초안, 데이터 관리 설명과 확인 대화상자가 있는 기존 초기화, 실제 앱 패키지 버전, Flutter 오픈소스 라이선스 화면.

## 합격 기준·저장 호환성

기존 별도 종합 시험은 없으며 각 분야 마지막 mixed **Field checkpoint**에만 새 기준을 적용한다. 선택지는 60/70/80/90/100%, 기본80이다. 일반 sign/word/listening/sentence 스테이지는80%를 유지한다.

`ganpan.learning.v2.settings.examPassPercent`를 저장하고 새 StageAttempt 생성 시 `passPercent` 스냅샷을 `ganpan.path.v1`에 저장한다. 진행 중 시도는 설정 변경을 따라 바뀌지 않는다. 과거 필드 없는 시도는80%로 복원한다. 완료 집합을 제거하거나 해금 상태를 다시 잠그지 않는다. `정답수 × 100 >= 문제수 × 기준`으로 소수 반올림 없는 판정을 한다. 시도 중·결과 화면에 해당 시도의 기준을 표시한다.

새 `settings.volume`은0~1(기본1)이며 기존 속도 등과 함께 저장한다. 잘못된 신규 설정은 기본값으로 처리하고 기존 학습 기록을 폐기하지 않는다. 기존 키·콘텐츠 ID·6분야·28스테이지·한국어 원문은 보존한다. 작업 과정에서 실제 사용자 학습 기록의 초기화나 판정을 수행하지 않았다.

## TTS 검증 범위

현재 설치된 flutter_tts 4.2.5의 `setVolume` 구현을 확인했다. Android는 발화용 KEY_PARAM_VOLUME, Web은 SpeechSynthesisUtterance.volume을 사용한다. 시스템 미디어 음량 변경 코드는 추가하지 않았다. 발화 중 조절은 새 음량으로 처음부터 다시 읽어 즉시 반영한다. 한국어/영어에 동일한 앱 음량을 전달한다. 언어별 음성을 고르는 과정에서 영어 요청에도 한국어 음성을 선택하던 조건을 locale 기준으로 바로잡았다.

플러그인이 거부·예외를 반환하면 음량 제어 성공으로 표시하지 않고 재생을 멈추고 재시도 안내를 한다. 음량 조절 경로에서 STT 취소·마이크 설정 변경을 호출하지 않는다. 모의 플러그인으로 호출·실패를 검증했으며 **Android 실기기 실제 음량·TTS 출력은 NOT TESTED**다.

참고: [flutter_tts 공식 패키지](https://pub.dev/packages/flutter_tts), 설치된 플러그인 소스. 앱 버전은 [package_info_plus](https://pub.dev/packages/package_info_plus)를 통해 실행 패키지 메타데이터를 읽는다.

## 개인정보 초안과 배포 전 확인

앱 내부 정책은 ARB에 포함되어 인터넷 없이 읽는다. 현재 로컬 기록·설정·저장한 표현·클립보드·음성 제공자·번역·모델·복구 사본을 설명한다. 전체 삭제와 부분 초기화를 구분하고 플랫폼 백업/모델의 별도 관리 가능성을 안내한다. 임의의 운영자·담당자 연락처를 만들지 않았다. 법률·번역 검토 전인 **초안**으로 명시한다.

조사 근거:

- 현재 앱의 LearningStore/PathStore/TravelStore, VoiceService, TranslationEngine, Android 권한 및 iOS 권한 설명.
- [Android SpeechRecognizer 공식 문서](https://developer.android.com/reference/android/speech/SpeechRecognizer).
- [ML Kit 데이터 공개 안내](https://developers.google.com/ml-kit/android-data-disclosure).
- [ML Kit 번역 공식 문서](https://developers.google.com/ml-kit/language/translation/android).

정식 배포 전 확인할 사항:

1. 운영자·실제 연락처·적용 국가/법률 및 법률 검토.
2. 실제 배포 SDK 버전과 음성 제공자의 정책·고지, 스토어 개인정보/Data safety 표시.
3. 기기·클라우드 백업, 데이터 보유·삭제·복구 사본 정책과 실제 동작.
4. 번역 모델과 앱 데이터 삭제 절차를 실기기에서 확인.
5. 영어·중국어·일본어·한국어 정책 문안 및 번역의 정식 검수.

## 자동 검증

- `flutter analyze`: **No issues found**.
- `flutter test`: **181개 통과**, 터치 미적중 경고 없음. 기존159개를 삭제하지 않고 새 IA의 탭·Review 진입/복귀·지연 생성된 스크롤 항목에 맞게 갱신했으며 신규22개를 추가했다.
- 새 테스트: My에서 언어 직접 변경·음량 연속 변경/음소거, 탭 정확한 순서·기본 중앙 Home·Interpreter 입력/방향 유지·Home/Collection Review 왕복·My 컨트롤 실제 저장과 공통 음성 연결·복원·설정 경계값·기존 완료/해금·구형 시도 호환·음량 미지원·마이크 독립·취소한 초기화·실제 메타데이터 연결.
- 60~100% 모두에 대해 기존 전체 스테이지의 가능한 정답 수를 검사해 경계값 검증.
- 4개 언어의 신규 설정/정책/메타데이터/라이선스:320px·2배 글꼴 렌더링 및 이동 검증. 기존 주요5탭 1배/2배·다중 모바일 화면·저장·학습·퀴즈·TTS 회귀 테스트 유지.
- 정적 ARB 메시지 **608개 × 4언어**, 키 누락 없음(신규39개). 한국어 학습 원문 유지. 번역 문안 원어민 검수는 수행하지 않았다.

## 실제 실행·미검증

`flutter build web` 성공. http://localhost:5180/에서 실제 렌더링과 탭 이동을 확인했다. Home→Review→Home, Collection→Review→Collection, Collection 복습 목록/필터 펼치기, Settings→정책→설정 및 앱 정보→라이선스 왕복을 확인했다. 앱 정보는 실제 `1.0.0 (1)`을 표시했다. 실제 브라우저에서 학습 판정·통역 요청·마이크/음성 재생·데이터 초기화를 수행하지 않았다.

동일한 **594×884** 크기의 주요 화면5장과 보조 화면7장을 저장했다. 320px와2배 글꼴은 위 위젯 테스트로 확인했다.

| Home | Learn | Collection | Interpreter | My |
|---|---|---|---|---|
| [화면](screenshots/navigation-settings/home.png) | [화면](screenshots/navigation-settings/learn.png) | [화면](screenshots/navigation-settings/collection.png) | [화면](screenshots/navigation-settings/interpreter.png) | [화면](screenshots/navigation-settings/my.png) |

[학습·음성 설정](screenshots/navigation-settings/settings.png) · [언어·개인정보 설정](screenshots/navigation-settings/privacy-settings.png) · [정책 초안](screenshots/navigation-settings/privacy.png) · [앱 정보/버전](screenshots/navigation-settings/about.png) · [라이선스](screenshots/navigation-settings/licenses.png) · [복습 화면](screenshots/navigation-settings/review.png) · [Collection 복습 필터](screenshots/navigation-settings/collection-review.png)

![주요 5개 화면](screenshots/navigation-settings/overview.jpg)

최종 [flutter test 로그](screenshots/navigation-settings/flutter-test.txt)를 보관했다. **Android 실기기 TTS·STT·ML Kit 번역은 NOT TESTED**. 최종 APK는 빌드하지 않았다. 기존 flutter_tts의 Wasm dry-run 경고는 일반 Web JavaScript 빌드와 구분한다.

실행:

```powershell
cd C:\Projects\Ganpan\flutter_app
flutter pub get
flutter run
```

모델과 UI는 위 두 로컬 커밋에 기록했다. 원격 push·파괴적 Git 명령·기획서/웹 프로토타입 변경 없음.
