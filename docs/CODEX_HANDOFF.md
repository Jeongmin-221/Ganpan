# CODEX_HANDOFF · Ganpan · 2026-10-21

## 현재 작업 · 양방향 대화 통역기와 PRD 및 HTML

- 작업 시작 main / f971b2f, 깨끗한 작업 트리. 현재 브랜치 codex/conversation-interpreter.
- 448aac6: 최종 STT 이벤트와 명시적 종료, 대화 코어 체크포인트.
- 028339f: 대화형 UI/4언어/설정/비동기·음성 경합 보완, 전체 210개 테스트 통과.
- 후속 문서 및 HTML 커밋: PRD/구현 보고서/실제 Web 및 위젯 캡처/HTML UI와 회귀 테스트.
- 구현: 한국어/영어 고정 마이크, 원문/번역 말풍선, 실패 메시지 재시도, 자동 읽기와 중지, 키보드 패널, 복사/표현 저장, 확인 후 초기화. 기존 ML Kit/VoiceService/TravelStore 재사용.
- 데이터: 대화는 세션 메모리, 자동 읽기는 ganpan.interpreter.autoTts.v1. 기존 학습/단어장 스키마 보존. 4개 UI 언어는 번역 방향과 독립.
- 최신 사용자 후속 지시가 기존 HTML 보존/원격 push 금지를 이번 변경에 대해 대체함: HTML 통역 UI 추가, PRD 추가, GitHub push 명시 요청. 기존 기획서 원본은 계속 보존. APK 빌드 제외도 유지.
- PRD: Ganpan_대화통역기_PRD_v1.2.docx 및 docs/PRD_CONVERSATION_INTERPRETER_v1.2.md. Word로 5쪽 렌더링 후 페이지 확인. 기본 LibreOffice 렌더러 미설치 진단 후 설치된 Word로 PDF/PNG 검수.
- HTML: design/ganpan-source.html → node design/build.cjs → ganpan-design.html. UI 미리보기이며 마이크/번역은 비활성. 별도 설정 키, 기존 학습 기록 보존. 기존 Typecast 음성 0/20 pending 상태도 유지.
- 검증 상세 및 실행: docs/CONVERSATION_INTERPRETER.md. 기기 번역·STT·음성 청취는 NOT TESTED. adb devices 기기 없음.
- 브라우저: 초기 IAB 연결 실패 탭 접근 차단 후 사용자가 직접 Chrome에서 앱을 열어 검증 재개. 4언어 실제 렌더링/캡처, 입력·방향 전환 후 문장 보존, 자동 읽기 재실행 복원/원래 설정 복구 확인. HTML 4언어/입력/초기화/설정 복원·가로 넘침 없음 확인. HTML 캡처 API 시간 초과는 남음.
- 최종 자동 검증: flutter analyze No issues, flutter test 210개, Web JS build, npm --prefix design test 통과. Android 실기기 미검증.
- 다음: Android 실기기 절차를 실행해 실제 관찰만 기록. 이번 코드를 최종 배포/제출 검증 완료로 취급하지 않음.
- GitHub origin/codex/conversation-interpreter push 완료. 구현 028339f, PRD/HTML/보고서 840d82c. 마지막 인계 정리 커밋도 같은 브랜치로 push한다. main 원격 브랜치는 변경하지 않음. 최종 HEAD는 git log -1 및 git ls-remote로 확인. 강제 push·기존 커밋 재작성 없음.

다른 세션은 이 문서 → git status --short → git log -6 --oneline 순으로 확인한다. 완료/검증 범위와 기기 미검증을 구분한다.

## 1. 브랜치와 체크포인트

- 브랜치: main
- 작업 시작 HEAD: defd05bc481833bcc2340e5a91ba078075fbe001 (시작 작업 트리 깨끗함)
- 문서 작성 시 HEAD / 마지막 검증 구현: d1df018958d82856d449f6a00756e78337c02010
- 최종 HEAD는 이 문서·보고서·화면을 기록하는 후속 문서 커밋일 수 있으므로 git log -1로 확인한다.
- e5fc322: 작업 시작 인계 문서
- c0b4a97: ML Kit Android 통역, 양방향 입력/STT/복사/영어 TTS (저장은 다음 단계)
- e983dda: 저장 통역 단어장, 기존 26개 재사용 + 4개, Travel Vocabulary
- efa4be2: 전용 뜻/듣기/표현 학습, 오답/암기 상태
- d1df018: 화면 간 저장 병합·실패 캐시 복구, 출처 표시, 의존 플랫폼 정렬과 추가 테스트

## 2. 이번 목표와 현재 구현

우선순위 1~4의 코드 구현과 가능한 PC 검증을 진행했다. 기획/웹 프로토타입·기존 6분야/28단계·80% 기준·기존 저장/복습 시스템을 보존했다.

- 통역: Google ML Kit 온디바이스 Android 번역. 한국어↔영어, 텍스트/기존 STT 입력, 전환, 결과 읽기/복사/직접 저장. 최초 Wi-Fi 모델 다운로드. Web/기타 플랫폼은 미지원이며 가짜 결과를 만들지 않음.
- TTS: 기존 VoiceService.say는 ko-KR 유지. sayEnglish는 en-US, 요청마다 언어 설정. 기존 한국어 회귀 테스트 통과. 실제 기기 음성 청취는 미검증.
- 단어장: ganpan.travel.v1 새 키. 한국어/영어·날짜·암기/복습 상태, 중복 방지. 저장 거부/손상/미래 버전 보호. 앱 내 여러 인스턴스 저장을 직렬화하고 최신 캐시를 병합. 기존 LearningStore 키는 변경하지 않음.
- 기본 30개: words의 기존 26개 객체/ID + travel_store.dart의 4개. 기존 교육과정에는 새 항목을 넣지 않음.
- 전용 학습: 뜻, 한국어 듣기와 명시적 텍스트 대안, 표현 선택, 피드백, 틀린 항목만 재시도, 암기 표시·개별 결과 저장. 새 여행 연습의 중간 문항 위치 재개는 구현 범위 밖. 기존 단계/사진/퀴즈 재개는 유지.
- 진입: My → Your toolkit → Interpreter / Travel Vocabulary. Settings와 단어장에서도 통역 진입. 이전 여행 카테고리 학습은 Original category practice에 보존.
- 출처: 공식 Google 배지와 About 설명/링크. iOS 의존성 최소 타깃 15.5만 정렬했으며 iOS 번역은 활성화하지 않았고 빌드 미검증.

## 3. 실제 검증

- flutter analyze: No issues.
- flutter test: 141개 통과. 기존 114 + translation 11 + travel store/UI 9 + travel practice 7.
- Web JS build 성공. 기존 flutter_tts Wasm dry-run 경고는 남음.
- Android assembleDebug 성공. APK 패키지 확인: com.ganpan.ganpan, min SDK 24, target/compile 36, 세 ABI 포함.
- APK: C:\Projects\Ganpan\flutter_app\build\app\outputs\flutter-apk\app-debug.apk
- APK SHA-256: 43b8e62cdeca2a114a2db99430b152d6ab415bc9fd47d27babd199dd3ef0fe8a
- 이전 APK 보존: flutter_app/build/checkpoints/app-debug-before-20261021.apk
- 브라우저 최소 QA: Web 미지원/결과 미생성, My 진입점, 30개 목록/뜻 문제 진입. 사용자 데이터를 임의로 저장·채점하지 않음.
- adb devices 및 AVD 목록: Android 기기/에뮬레이터 없음.
- NOT TESTED: 실제 Android 설치/실행, 모델 다운로드·번역 정확도·오프라인 동작, 한국어/영어 음성 청취, STT/권한·기기 백그라운드/뒤로가기. mock 성공 및 APK 빌드를 런타임 성공으로 간주하지 말 것.

## 4. 진행 중인 변경과 제한

- 미완성 소스 작업 없음. 최종 문서/화면을 문서 체크포인트로 보존한다. 다음 세션은 반드시 Git 상태를 다시 확인한다.
- build 파일과 빌드/테스트 로그는 ignored이므로 다른 체크아웃에서는 다시 생성해야 한다.
- 새 여행 학습 상태는 Travel Vocabulary에 독립 표시되며 기존 My/단계 통계에 합산하지 않음. 새 여행 복습은 필요 여부 관리이며 기존 예정일 SRS와 별도.
- 현재 Flutter에서 flutter_tts의 KGP 미래 호환성 경고가 있지만 Android 빌드 성공. 무관한 패키지 업그레이드/포크는 하지 않았음.
- Windows에서 iOS/Xcode 검증 불가. 통역을 iOS에 열기 전 별도 플랫폼 검증 필요.

## 5. 다음 작업 순서

1. docs/INTERPRETER.md에서 구현·파일·검증 확인.
2. Android 기기가 연결되면 docs/ANDROID_DEVICE_TEST.md를 실행하고 실제 관찰만 기록. 기존 데이터 제거/초기화 금지.
3. 특히 최초 Wi-Fi 다운로드 후 오프라인 **텍스트** 번역, 양방향 TTS 청취, 영어 재생 뒤 한국어 학습 복귀, STT 충돌/권한, 저장/중복/재실행을 확인.
4. 기기 결과와 사용자의 기능/디자인 검토에 맞춰 다음 범위 결정. 아직 최종 제출/release 단계 아님.

Flutter: C:\Users\aruu1\.codex\tools\flutter\bin\flutter.bat. 명령은 flutter_app에서 실행. Android SDK 36/JDK21이 준비되어 있음.

안전 규칙: 원격 push 없음. reset/clean/stash/rebase/force push 금지. 기획서·웹·기존 데이터 보존. 기능별 관련 테스트 후 로컬 체크포인트, 불가피한 미검증은 명시.

## 새 작업 시작 · 4개 언어 UI (2026-10-21)
- 기준 HEAD 548313e. 기존 기능 및 저장 데이터 보존. 최종 APK 빌드 없음.
- 진행: UI/콘텐츠 문자열 목록 조사. English, zh-CN, ja, ko 공식 gen_l10n/ARB 및 별도 언어 설정 키 구현 예정.
- 중요: 기존 답안 원문을 호환용으로 유지하고 콘텐츠 ID 판정을 추가해야 함. 한국어 뜻은 설명형, 한국어 문장 문제 정답 노출 방지.
- 다음: ID 호환 테스트 → 공식 Localization/공통 선택기 → 전체 UI·정적 콘텐츠 번역 → 언어/저장/레이아웃 테스트·화면 캡처.
- 현재 미검증 변경: flutter_app/tool/localization_inventory.py 및 조사 산출물. 아직 다국어 기능 구현 완료 아님.

### 4개 언어 · 구현 체크포인트
- 공식 flutter_localizations/intl/gen_l10n + 4개 ARB, 공통 언어 메뉴, 별도 ganpan.ui.locale.v1 설정 키 구현.
- 561개 정적 메시지(템플릿 포함). 한국어 학습 원문·로마자·사용자 통역 결과는 보존. 한국어 뜻은 설명형.
- 스테이지/일반 퀴즈/여행 퀴즈는 콘텐츠 ID로 채점. 기존 canonical 답안은 호환 목적으로 유지하며 새 JSON에는 answerIds도 기록.
- flutter analyze 통과, 기존 flutter test 141개 통과, 다국어 신규 10개 통과(4언어 선택지 중복/6분야28스테이지/320px 2배 글꼴/기록 호환).
- 진행 중: 실제 언어 메뉴 전환 및 진행 중 스테이지·음성 locale 테스트, 브라우저 화면 검증. 최종 APK 빌드하지 않음.
- 누락/제한 검토 중: 동적 합성 문구와 접근성 안내, 실제 중국어·일본어 화면 캡처. 기기 음성 출력 및 Android 실기기 미검증.

### 4개 언어 · 코드 검증 완료 체크포인트
- 정적 메시지 569개 × 4언어. flutter analyze 경고/오류 없음. flutter test 총 159개 통과(기존 141 + 신규 18).
- 실제 메뉴 4언어 전환·기기 언어 초기값·저장 복원·진행 중 답안·TTS ko-KR/en-US 호출·전체 ARB 키 일치·보조 9화면 320px 2배 글꼴 검증 포함.
- 남은 작업: 최신 웹 빌드 및 각 언어 5개 탭 브라우저 캡처, 검증 보고서. Android 실기기 음성 미검증, 최종 APK 미빌드.

### 4개 언어 · 완료 및 이어받기
- 코드 커밋: `4f45857` (main). 이번 다국어 작업의 코드 변경은 analyze 통과·전체 159 테스트 통과 상태로 커밋됨.
- 최종 Web JavaScript 빌드 성공. 기존 flutter_tts 패키지의 Wasm dry-run 경고는 남아 있으며 일반 Web 실행은 성공.
- 4언어 × Home/Learn/Collection/Review/My 실제 브라우저 화면 20장과 AX 텍스트: docs/screenshots/localization/. 언어 재로드 복원 및 기존 기록 유지 확인.
- 보고서: docs/LOCALIZATION.md. 정적 메시지 569개/언어, ARB 키 누락 0개. 미번역 내부/로마자/분해 합성 항목 37개는 tool/localization_exclusions.json에 구분.
- 이번 요청 구현·테스트 완료. Android/iOS 실기기 음성·마이크·폰트 확대 및 중국어/일본어 원어민 검수는 별도 확인 필요. 최종 APK를 빌드하지 않았고 원격 push 없음.
- 후속 작업 시: 이 문서·LOCALIZATION.md·git status 확인. 번역 추가/수정은 TSV/생성 도구와 ARB를 함께 유지한 뒤 flutter gen-l10n, analyze, test. 기존 메시지 번호·콘텐츠 ID·학습 키를 바꾸지 말 것.


## 新 작업 · 하단 내비게이션과 My 설정 (2026-10-21)
- 기준 main/e731f20, 시작 시 작업 트리 깨끗함. 원격 push/최종 APK 빌드 없음.
- 목표: Learn/Collection/Home/Interpreter/My, Home 기본 중앙, Home·Collection Review 경로, My 학습·음성·언어·개인정보/앱 정보.
- 체크포인트(mixed)가 기존 종합 시험. 일반 단계 80% 유지. 새 시도별 기준 스냅샷으로 이전 합격/해금 보존.
- 현재: package_info_plus 추가(실제 앱 메타데이터). TTS setVolume 기존 플러그인 구현 확인 중. 개인정보 초안은 실제 로컬 저장/온라인 음성 가능성/ML Kit 진단 정책을 반영할 예정.
- 다음: 설정·시도 기준·음성 볼륨 모델 및 테스트 → 탭·Review·My UI와 4언어 → 전체 테스트·웹 검증·캡처·로컬 커밋.

### 설정 모델 체크포인트
- volume 기본 1.0·0~1, examPassPercent 기본80·60/70/80/90/100을 기존 settings에 추가. 이전 키·데이터 보존.
- 새 mixed 체크포인트 시도에 기준 스냅샷 저장. 이전 시도는80, 진행 중 시도·기존 완료/해금 유지.
- VoiceService.setOutputVolume: 한국어/영어 공통 setVolume, 재생 중 변경은 처음부터 재요청. 제어 실패 시 재생 중지 안내. 마이크 취소하지 않음. 영어 발화 시 음성 목록도 en-US로 선택하도록 수정.
- 관련 모델·TTS·PathStore 테스트 48개 통과, flutter analyze 통과.
- UI 변경은 아직 미커밋: 내비게이션·복습 경로·설정·정책 화면·신규 번역·기존 테스트의 새 경로 갱신. 마지막 신규 IA 표적 테스트18개 통과. 추가 UI 검증·전체 회귀·웹 실행이 남음.

### 내비게이션·My UI 체크포인트
- Learn/Collection/Home/Interpreter/My, 기본 Home index2. 중앙 Home은 브랜드 파랑의 둥근 배경·선택 애니메이션. 320px/큰 글꼴은 현재 화면 라벨+아이콘 내비게이션.
- 기존 InterpreterPage를 embedded 형태로 재사용. 입력·번역 방향·스크롤 유지, 공통 언어 메뉴 1개. 학습 음성/통역 대상 언어 독립.
- Home/Collection → ReviewPage가 기존 ReviewPanel·스테이지 오답 로직 재사용. Collection에는 복습 요약·진입 버튼·펼칠 수 있는 복습 목록/필터. 복습에서 연 PhotoLesson은 호출 화면으로 복귀하고 다른 학습의 기존 완료 동작은 유지.
- My에 학습·시험 기준·음량/속도·언어·개인정보·데이터관리·실제 앱 버전(package_info_plus)·라이선스. 정책은 4언어 오프라인 초안이며 운영자/연락처를 임의 생성하지 않음.
- 정적 메시지 608개/언어(신규39). flutter analyze 통과, 전체 flutter test 179개 통과(기존159 유지·새IA경로로 갱신 + 신규20), 테스트 터치 경고 없음.
- 다음: 최신 Web 빌드·실제 탭5화면/설정/정책/앱버전 캡처·검증 보고서. Android 실기기 음성·ML Kit NOT TESTED. APK 미빌드·push 없음.

### 이번 작업 완료 · 내비게이션/설정
- 모델 커밋 a17a997, UI 커밋 0772e3d. 이후 My 언어 선택과 연속 음량/음소거 검증2개를 더 추가했다.
- 최종 flutter analyze: No issues found. 전체 flutter test **181개 통과**(기존159+신규22), 터치 경고 없음. 최신 Web 빌드 성공.
- 브라우저: 중앙 Home·5탭·Home/Collection Review 왕복·Collection 복습 필터·설정/정책/정보/라이선스 확인. 실제 버전1.0.0(1). 주요5장594×884 및 보조7장, 테스트 로그는 docs/screenshots/navigation-settings/.
- 보고서 docs/NAVIGATION_SETTINGS.md: 변경·정책 출처/배포 전 확인·구현과 미검증 범위·실행법. Android 실기기 TTS/STT/ML Kit는 NOT TESTED, 최종 APK 미빌드, 원격 push 없음.
- 기존 기획서·웹 프로토타입·학습 콘텐츠6분야28스테이지와 사용자 학습 기록 보존. 실제 브라우저에서 학습 판정/초기화 수행하지 않음.
- 이어받기: 이 문서/보고서/git status 먼저 확인. 정책은 운영자·연락처·법률·스토어 고지·플랫폼 백업·실기기 삭제 절차·번역 검토 전 초안임. 다음 기능은 사용자가 정한 범위만 진행.
