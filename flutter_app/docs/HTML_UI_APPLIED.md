# 새 HTML UI 적용 · 2026-10-29

사용자가 제공한 `Korea Travel Korean — App UI.html`을 화면 기준으로 삼아 Flutter 앱의 기본 진입 화면을 교체했다. 이전 메인 UI를 새 디자인과 섞지 않고 별도 `lib/reference/`에서 구현했다. 원본 HTML은 읽기만 했다.

## 적용한 화면

- 홈: 원본의 파란 이어하기 카드, 4단계 아이콘, 실제 일일 학습/복습 수, 번역·스캔 도구, 8개 주제. 기록이 없으면 원본의 첫 방문 환영 카드.
- Learn: 340px 주제 카드, 원본 아이콘과 배경 도형, 가로 이동과 페이지 점, 4단계 흐름, 시작/이어하기.
- Lesson: 단어 → 간판 → 문장 → 대화. 원본 카드, 음성 버튼, 단계 아이콘과 하단 이동. 현재 카드·간판·단계·스크롤 위치 저장/복원.
- Words: 검색, 단일 아코디언, 실제 암기/복습 표시, 듣기. 추가 여행 표현의 상태도 기존 TravelStore에 저장한다.
- Signs: 가로 필터, 3열 간판 일러스트, 빈 카테고리 안내, 상세와 해당 간판 학습 연결.
- Settings: General / Voice / Learning / Info 목록. 6개 표시 언어, 로마자, 속도, 음량, 목표, 관심사, 통과 점수, 모션 감소, 기존 추가 연습 화면 연결.
- Translator: 언어 전환, 대화 카드, 재생/복사/직접 저장, 입력과 두 마이크. 기존 Android 번역 엔진을 사용하며 웹에는 지원 상태를 표시한다.
- Scan: 원본의 준비 중 일러스트와 간판/번역 이동.
- SOS: 원본의 빨간 헤더, 112/119 카드, 음성 표현, 전화 앱 열기 전 확인 창.

색상은 원본의 `#F3F6FA`, `#0E1A2B`, `#2457D6`, `#0B6E77`을 사용한다. 원본의 SVG 아이콘 경로를 재사용했다. Plus Jakarta Sans는 HTML에 포함된 폰트에서 추출했고, 원본이 사용하는 Noto Sans KR은 Google Fonts의 공식 원본에서 한글/라틴 글리프와 400/600/700/800 굵기를 추출했다. 두 폰트의 라이선스는 `assets/reference/`에 포함했다.

390px 기준 배치를 따르되 320px, 큰 글자, 실제 기기 폭과 스크롤에 맞게 반응한다. HTML의 예시 숫자·가상 대화 대신 기존 실제 학습 데이터와 번역 결과를 표시한다. 기존 단어·간판 데이터의 ID와 저장 키는 유지했다. 간판 이미지는 원본 UI처럼 텍스트와 벡터로 만든 예시 일러스트다.

## 원본 보존

원본의 작업 전후 SHA-256:

`ff841a6476ffc57efb9f6e73a6830bb4719a93464eba60686ce8ca58f702f826`

`assets/reference/source.json`에 출처와 해시를 기록했다. `tool/import_reference_assets.py`는 원본을 수정하지 않고 폰트와 아이콘을 추출한다. 한국어 폰트를 다시 추출하려면 `--korean-font`에 공식 `NotoSansKR[wght].ttf`를 지정하고 같은 폴더에 `OFL.txt`를 둔다. Python의 fonttools[woff]가 필요하다.

## 검증

- 새 UI 8개 시나리오와 기존 학습/경로/여행 저장/카탈로그/대화/번역/설정/대시보드 테스트: **94개 통과**.
- 새 UI 테스트: 첫 방문, 카드 이동과 재개, 검색/빈 결과, 일반 단어와 추가 표현 암기 저장, 간판 필터/저장/학습 연결, 목표/언어 저장, SOS 확인/취소, 스캔 이동, 실제 엔진 응답 저장, 6개 언어·320px·2배 글자, 이전 북마크 호환성.
- `flutter analyze --no-pub lib test`: **No issues found**.
- Android debug APK와 일반 JavaScript 웹 빌드: **통과**. APK는 `build/app/outputs/flutter-apk/app-debug.apk`다.
- Chromium 390×844에서 원본/적용 화면을 비교했고, 홈·학습·단어장·간판·설정·학습 카드 캡처를 `output/playwright/`에 저장했다. 최종 웹의 폰트/자산 manifest는 HTTP 200이며 브라우저 오류는 0개다.
- 이전 UI의 위젯 구조를 직접 찾는 전체 UI 테스트는 이번 검증 범위에 포함하지 않았다. 새 기본 화면의 동작은 `test/reference_ui_test.dart`에서 검증한다.
- 실제 Android 기기 설치·음성 청취·실제 마이크/번역·전화 앱 실행은 이번에 수행하지 않았다. 카메라/OCR은 원본과 같이 준비 중이다.

실행 환경은 `C:\Users\aruuu\.codex\tools\flutter-3.47.7\bin\flutter.bat`이다. 기본 PATH의 Flutter는 이전 버전이므로 위 실행 파일을 사용한다. Windows 한글 경로 문제를 피할 때는 기존 경로 별칭 `C:\Users\aruuu\.codex\tools\ganpan-travel-workspace\flutter_app`을 사용할 수 있다.

웹 빌드 뒤 `python tool/serve_web.py --port 8788`로 [미리보기](http://127.0.0.1:8788)를 연다. 빌드 로그와 원본/적용 화면 캡처는 저장소의 `output/`에 둔다. 원격 배포·push·실기기 설치는 하지 않았다.
