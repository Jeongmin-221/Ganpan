# 간판한글 인터랙티브 디자인

프로젝트 루트의 `ganpan-design.html`을 브라우저에서 열면 됩니다. 사진, 스타일, 동작을 모두 포함한 단일 HTML 파일이며 서버·인터넷·별도 설치가 필요하지 않습니다. 한국어 음성은 Typecast **부끄**로 설정했습니다. 현재 API 계정의 생성 권한 차단으로 음성 파일은 아직 생성되지 않았으며, Listen을 누르면 준비되지 않았다는 안내가 나타납니다. 기존 브라우저 TTS나 다른 캐릭터로 대체하지 않습니다.

## 포함한 화면과 동작

- 홈, 6단계 온보딩, 주제별 덱 상세
- 10장 간판 학습, 좌우 스와이프, 버튼과 키보드 판정
- 뜻·발음·예문 공개, 음성 재생, 사진 확대 및 핀치
- 5초 Undo, 중단 세션 저장·재개, 학습 결과
- 복습 목록·주제 필터, 실제 로컬 기록에 따른 진도
- 일일 목표, 로마자, 글자 크기, 모션·햅틱 설정
- 신고 입력 검증·로컬 저장, 오프라인 및 사진 오류 상태 미리보기

데스크톱에서는 왼쪽 패널로 화면을 선택하고 오른쪽 패널로 예외 상태를 확인할 수 있습니다. 720px 이하에서는 앱 화면만 나타납니다. 첫 실행은 디자인 검토를 위해 홈을 보여 줍니다. 온보딩은 왼쪽 패널 또는 Settings의 Replay introduction에서 시작합니다.

초기 복습 3장은 예시 데이터입니다. 로그인·서버 동기화·신고 접수·푸시 알림은 연결하지 않았으며 해당 화면에 데모임을 표시합니다. 학습과 신고 기록은 `ganpan-design-v1` 로컬 저장소 키에만 저장됩니다.

## 수정 및 빌드

`ganpan-source.html`에서 HTML·CSS·JavaScript를 수정한 다음 `node design/build.cjs`를 실행하면 독립 실행 파일을 다시 생성합니다.

## Typecast 음성

공식 문서: <https://typecast.ai/docs/llms.txt>, <https://typecast.ai/docs/sdk/javascript>.

`typecast-config.json`에 캐릭터 부끄의 API ID `tc_699d27d2f197c861791ac91b`, 모델 `ssfm-v30`, 한국어 `kor`, MP3 출력, 학습용 0.9배 속도를 고정했습니다. 요청하신 attribution `source=api-page`, `generated_by=codex`는 이 파일에 영속 저장되며, 공식 SDK의 `source`와 `generatedBy` 옵션으로 모든 API 요청에 전달됩니다.

단어 10개와 예문 10개를 빌드 전에 생성하고 최종 HTML에 MP3 데이터로 포함합니다. 재생 시 API·서버·한국어 시스템 음성이 필요하지 않습니다. 동일 문장·설정은 요청 해시로 캐시하며, 중단된 생성은 재실행 시 이어집니다. 한 번에 한 음성만 재생하고, 재생 중 버튼을 다시 누르면 정지합니다. 화면 이동·카드 전환·모달 닫기에서도 정지합니다.

### 생성 및 검증

프로젝트 루트에서 다음 순서로 실행합니다. API 키는 터미널 프로세스 환경변수로만 전달하고, 실제 값을 HTML·소스·커밋에 넣지 마세요.

```powershell
npm.cmd --prefix design ci
# TYPECAST_API_KEY 환경변수를 안전한 터미널/시크릿 관리에서 설정한 뒤 실행
npm.cmd --prefix design run audio
# 20개 음성이 모두 있어야 성공하는 빌드
node design/build.cjs --require-audio
npm.cmd --prefix design test
```

생성 자산은 `assets/audio/*.mp3`, 텍스트·설정·무결성 해시는 `assets/audio/manifest.json`에 저장합니다. 빌드 시 캐릭터/attribution 일치 여부, 요청 해시, MP3 헤더 및 파일 SHA-256을 확인합니다. 일반 빌드는 음성이 없으면 명시적인 pending 상태로 만들고, `--require-audio` 빌드는 누락된 음성이 있으면 실패합니다. API 키나 계정 식별자는 자산에 기록하지 않습니다.

### 현재 차단 사항

2026-10-07 확인: 캐릭터 목록/상세 조회는 성공했지만 음성 생성은 HTTP 403, `UNUSUAL_ACTIVITY_DETECTED`로 거부되었습니다. 구독 조회에서 잔여 크레딧이 확인되어 단순 크레딧 소진이 아닙니다. 선택 캐릭터·출력 옵션을 제외한 최소 한국어 생성 요청도 동일하게 거부되었습니다. 계정 제한 해제는 API 콘솔 또는 Typecast 지원에서 확인해야 합니다. 플랜 변경이나 결제는 자동으로 수행하지 않습니다.

## 사진

`assets/signboard-atlas.png`는 내장 image_gen 도구로 생성한 6개 장면의 단일 사진 에셋입니다. 실제 장소나 사업자의 촬영 사진이 아니며 화면에 AI 예시임을 표시합니다. 단어 텍스트와 설명은 디자인 검토용 샘플입니다. 배포 앱에는 실제 사진과 언어 검수가 필요합니다.

최종 생성 프롬프트는 `assets/prompt.txt`에 보관합니다. 프롬프트 요약은 “서울 동네의 카페·김밥집·약국·편의점·지하철 출구·주차 간판을 정확한 한글과 자연광으로 촬영한 듯한 3×2 동일 크기 사진 격자, 인물·브랜드·전화번호 없음”입니다.


## 대화 통역기 UI 미리보기 추가

2026-10-21: 하단 Interpreter 또는 데스크톱 왼쪽 대화 통역기에서 새 화면에 접근합니다. 두 마이크, 언어 방향 전환, 자동 읽기 설정, 접을 수 있는 키보드 입력, 입력 초기화 확인을 제공합니다. 이 화면은 4개 표시 언어를 지원하지만 기존 학습 HTML의 다른 화면은 기존 영어 UI를 유지합니다.

HTML은 Android ML Kit 번역 엔진을 실행할 수 없습니다. 마이크와 번역 버튼은 비활성이며 원문이나 번역 결과를 꾸며내지 않습니다. 앱 표시 언어와 자동 읽기 선택은 ganpan.design.interpreter.settings.v1에 저장하고, 작성 중인 문장은 메모리에만 유지합니다. ganpan-design-v1의 학습 기록과 기존 Typecast 자산은 보존합니다.

`npm.cmd --prefix design test`는 기존 음성 회귀 테스트와 새 test-interpreter.cjs를 함께 실행합니다. 최신 모바일 Flutter 동작과 제한은 ../docs/CONVERSATION_INTERPRETER.md를 참고하세요.
