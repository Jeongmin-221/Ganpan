# OCR 점검과 최종 발표용 APK — 2026-11-11

## 1. OCR 구현 상태 — 미구현

| 항목 | 상태 |
|---|---|
| OCR 엔진·라이브러리 | 없음 (`pubspec.yaml`, `pubspec.lock`에 OCR·텍스트 인식 패키지 없음) |
| 카메라 촬영 | 없음 (camera 패키지 없음) |
| 갤러리 이미지 선택 | 없음 (image_picker 등 없음) |
| 한국어 텍스트 인식 | 없음 |
| OCR 결과 화면, 번역·학습 연결 | 없음 |
| Android 카메라 권한 | 없음 (매니페스트 권한: `RECORD_AUDIO`, `INTERNET`) |
| Git 이력 | OCR 관련 코드가 커밋된 적 없음 (`git log -S`로 ocr, image_picker, text_recognition 검색) |
| 현재 화면 | 홈 → 여행 도구 → **간판 카메라 (준비 중)** → `ReferenceCamera` (`flutter_app/lib/reference/reference_tools.dart`): 카메라 프레임 일러스트, "준비 중" 배지, 간판 탭·통역기 바로가기 버튼 |

이번 작업 범위(새 엔진·모델 도입 제외)에 따라 OCR을 새로 만들지 않았다. 발표 자료는 기존과 같이 OCR을 "준비 중 / 다음 단계"로만 표기한다.

## 2. 실기기 점검 (SM-S938N, 최종 APK)

OCR 자체가 없어 인식 정확도, 촬영, 촬영 취소, 처리 중 뒤로 가기, 권한 거부는 **해당 없음(NOT APPLICABLE)**. 준비 중 화면의 안정성만 확인했다.

| 시나리오 | 결과 |
|---|---|
| 홈 → 간판 카메라 진입 | PASS — 준비 중 화면 표시 |
| 시스템 Back → 홈, 재진입 | PASS |
| 화면 안 Back 버튼 | PASS |
| 같은 위치 5회 빠른 탭 | PASS(크래시 없음) — 다음 탭이 새로 열린 화면의 버튼에 닿아 카메라 → 간판 탭 → 간판 상세로 이어짐. 일반적인 연속 입력이며 기능 오류는 아님(낮음) |
| 열기·닫기 5회 반복(250ms 간격) | PASS — 홈으로 복귀, 프로세스 유지 |
| 크래시 로그 / Flutter 예외 로그 | 0건 / 0건 |

## 3. 최종 발표용 APK

| 항목 | 값 |
|---|---|
| 커밋 | `22e936b` (UI 스트레스 수정 F01~F03 포함) |
| 빌드 | `flutter build apk --debug --target-platform android-arm64 --android-project-arg=hyAiPack=false` (ASCII 경로) |
| 파일 | `output/final-qa-2026-11-11/Traversation-final-22e936b-debug.apk` (로컬 전용, gitignore) |
| 크기 | 131,753,276 B |
| **SHA-256** | `cbba1efd5060bcaac935ef3e5bb78a9116461050681cacc058cadfe8c65d9d58` |
| 서명 | Android Debug 인증서 `2b9111b4…` — 기기 설치본과 동일 |
| 에셋 검사 | 230/230 (`tool/check_apk_assets.py`) |
| 필수 클래스 검사 | 24/24 (`tool/check_apk_packaging.py`, WorkManagerInitializer 포함) |
| 번역 모델 | APK에 미포함(`.gguf` 없음) |

첫 빌드는 같은 명령으로 성공 메시지가 나왔지만 **에셋 230개가 모두 빠져** 에셋 검사에서 불합격했다(이전 빌드 출력 재사용 문제). `build/app`만 지우고 다시 빌드한 결과가 위 APK다. 불합격 APK는 설치하지 않았다.

### 설치와 데이터 보존
- `adb install -r` 덮어쓰기. 삭제·`pm clear` 없음. 최초 설치일 2026-10-21 유지.
- 번역 모델 `Hy-MT2-1.8B-Q4_K_M.gguf` 1,133,080,448 B, 2026-11-04 그대로.
- 설치 직후 SharedPreferences가 설치 전 백업과 바이트 단위 동일.
- 화면 점검 후에도 완료·획득 기록 동일(카페 3/3 획득, 교통·쇼핑·숙박·일상 각 1장 완료). 단어장, 저장 표현, 북마크, 경로, 언어 설정 동일. 마지막 위치와 카테고리 테마만 탐색으로 바뀜.

## 4. 자동 검증

| 항목 | 결과 |
|---|---|
| 정적 분석 | 이전 커밋 기준 문제 없음. 이번에는 코드 변경 없음 |
| 전체 테스트 (`22e936b`) | 실패 24건: 이 세션 기준선의 기존 실패 19건 + UI 스트레스 수정 이후 실패 5건 |

추가 실패 5건은 앱 결함이 아니라 의도된 변경을 반영하지 못한 테스트다.

| 테스트 | 원인 |
|---|---|
| `learning_grid_test` home app swipes and arrows wrap | F02가 의도적으로 바꾼 동작(빠른 화살표 연타가 누적 이동). 테스트는 예전 "슬라이드 중 연타 무시"를 기대 |
| `ui_refresh_test` three-column photo grid | 간판 탭이 레슨과 같은 사진을 쓰도록 바뀌어(`a75e906`) 타일 안 `SignPhoto`를 찾지 못함 |
| `category_theme_test` original sign details | 같은 원인 — 간판 상세가 4단계 레슨 콘텐츠로 통합됨 |
| `content_stabilization_test` D05 | 간판 상세에서 예전 예문 문구를 찾음 |
| `reference_localization_test` D02 | 간판 상세의 예전 "간판" 라벨을 찾음 |

UI 스트레스 수정 문서(`docs/UI_STRESS_FIXES_2026-11-11.md`)에도 전체 테스트는 재실행하지 않았다고 기록되어 있다. 발표 시연에 영향이 없어 이번에는 테스트를 고치지 않았다.

## 5. 발표 시연

- 시연 가능: 학습 탭과 카테고리 이동, 3열 카드 그리드, 4단계 카드(간판 → 단어 → 회화 → 확인 문제), 카테고리 종합 테스트와 컬렉션, 간판 탭 38개, 오프라인 통역(이전 실기기 확인), SOS
- 시연하지 않음: OCR(미구현, 준비 중 화면만), Google Play AI Pack 다운로드(내부 테스트 트랙 미검증), 음성 입력과 실제 음성 재생(실기기 QA 미실시)
