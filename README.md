# 간판한글

## HY-C 정식 번역 통합 · 2026-11-03

정식 통역 화면은 **Hy-MT2 1.8B Q4_K_M + 확인된 terminology 지시(HY-C)**를 기기에서 실행합니다. 홈서버 번역·Pairing·토큰 설정을 제거했고, 기존 로컬 GGUF만 검증해 사용합니다. [통합·검증·휴대폰 최소 확인 안내](docs/HY_C_ON_DEVICE_INTEGRATION.md)를 참고하세요. 아래 과거 QA와 개발 기록은 당시 상태를 보존한 것입니다.

## 대화 통역기 개편

2026-10-21: 두 마이크와 대화 기록 중심의 Flutter Interpreter, 4개 언어 UI, 자동 읽기와 키보드 입력을 구현했습니다. [PRD v1.2](Ganpan_대화통역기_PRD_v1.2.docx), [검토용 Markdown](docs/PRD_CONVERSATION_INTERPRETER_v1.2.md), [구현과 검증](docs/CONVERSATION_INTERPRETER.md)을 참고하세요. 실제 Android 번역·음성은 NOT TESTED이며 APK를 새로 빌드하지 않았습니다.

HTML 시연 파일에도 Interpreter 진입점과 조작 가능한 UI 미리보기를 추가했습니다. HTML/Web에서는 실제 번역과 마이크가 비활성이며 가짜 결과를 만들지 않습니다. 아래 기존 기획 및 프로토타입 설명은 보존했습니다.

## Flutter 앱 · Phase 1–3

현재 개발 앱은 [`flutter_app/`](flutter_app/README.md)입니다. 간판 사진 학습을 메인으로 덱·스와이프·5초 Undo·학습 재개·예정 복습·퀴즈·진도·설정을 제공합니다. 기존 여행 단어 26개를 재사용한 30개 기본 표현과 저장 통역 단어장은 보조 기능입니다. 사진은 기존 AI 예시 자산이며, 번역은 Android ML Kit 온디바이스 방식이며 계정 동기화는 연결하지 않았습니다. Android 실기기 실행·음성 검증은 NOT TESTED입니다. 실행·설치 방법과 구체적인 검증 범위는 [앱 README](flutter_app/README.md)와 [검증 보고서](flutter_app/docs/VERIFICATION.md)를 참고하세요. 현재 UI는 Home/ Learn/Collection/Review/My와 6개 분야·28개 스테이지의 단계형 학습으로 개편했습니다. 최신 화면과 88개 테스트·검증 범위는 [통합 UI 보고서](flutter_app/docs/UNIFIED_UI.md)를 참고하세요. 아래는 보존한 기존 기획/웹 프로토타입 설명입니다.

2026-10-21: 통역·단어장·전용 여행 학습과 최신 Android debug APK를 추가했습니다. 141개 자동 테스트 통과, 실제 Android 번역/음성은 미검증입니다. [구현 보고서](docs/INTERPRETER.md)와 [Codex 인계 문서](docs/CODEX_HANDOFF.md)를 참고하세요.

한국을 방문했거나 방문할 외국인이 실제 간판 사진으로 생활 한국어를 익히는 모바일 앱 기획 프로젝트입니다. 사용자는 간판 카드를 보고 오른쪽으로 넘겨 이해함을, 왼쪽으로 넘겨 복습 필요를 표시합니다.

## 문서

- `간판한글_통합_PRD_SRS_v1.0.docx` — 최초 통합 PRD 및 SRS
- `간판한글_통합_PRD_SRS_v1.1.docx` — 화면 설계 상세 명세를 추가한 최신본

v1.1에는 기준 캔버스, 전역 내비게이션, 화면별 레이아웃과 상태, 스와이프 동작, 공통 컴포넌트, 영문 UI 문구, 전환 규칙, 화면 설계 검수 기준, 요구사항 추적표가 포함되어 있습니다.

## 인터랙티브 디자인

`ganpan-design.html`을 브라우저에서 열면 사진이 포함된 모바일 HTML 프로토타입을 사용할 수 있습니다. 서버나 설치가 필요하지 않습니다. 수정 가능한 원본, 빌드 명령, 사진 제작 기록은 `design/` 폴더에 있습니다.

한국어 음성은 Typecast 부끄를 사용하도록 연결했습니다. 현재 Typecast 계정의 음성 생성이 HTTP 403으로 차단되어 실제 음성은 준비되지 않았습니다. 제한 해제 후 생성·단일 HTML 포함 절차와 검수 기록은 `design/README.md` 및 `design/verification.md`를 참고하세요. API 키는 저장하지 않습니다.
