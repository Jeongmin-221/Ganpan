# Traversation UI 스트레스 결함 수정 — 2026-11-11

대상은 [UI 스트레스 QA](UI_STRESS_QA_2026-11-11.md)의 F01(P1), F02(P2), F03(P2) 세 건이다. 이전 이미지 통합 QA와 구분한다. **세 결함은 위젯 재현·회귀 검증에서 PASS다. 실기기 업데이트 및 수정 후 확인은 NOT TESTED다.**

## 결함별 결과

| 결함 | 기존 원인 | 수정 | 재현·회귀 검증 | 결과 |
|---|---|---|---|---|
| F01 / P1 계산대 빨간 화면 | 기존 `DialogueLine.example`은 `id == null`. 계산대 회화 두 줄에서 같은 `sign-detail-line-null` 키 생성 | 기존 명시적 ID는 유지. ID가 없으면 회화 ID·wordId·행 인덱스로 결정적 키 생성. 음성 버튼에도 적용 | 수정 전 Duplicate keys 실패. 수정 후 계산대 표시, 38개 카드 상세의 행·음성 키, 6개 언어 재진입·빠른 Back 통과 | **PASS — 위젯** |
| F02 / P2 화살표 이동 취소 | 화살표가 PageView 내부에 있어 후속 pointer down이 Scrollable의 hold를 만들며 앞선 animateToPage를 취소. 버튼 위치도 이동 | 같은 디자인의 화살표를 PageView와 형제인 고정 영역으로 이동. 기존 누적 목적지 사용. 애니메이션 요청 번호로 오래된 완료 콜백 배제 | 수정 전 오른쪽 10회 뒤 index 0, 기대 2로 실패. 수정 후 좌우 5·10회, 교차 입력·양끝 순환·스와이프 중 입력·탭 이탈, 내부 페이지·표시·카드 목록 일치 | **PASS — 위젯** |
| F03 / P2 학습 시작 입력 관통 | 시작과 다음 버튼 위치가 겹치고, 기존 진입 방어는 route 애니메이션 동안만 적용 | 출발 화면의 최근 터치 위치를 학습 route에 전달. 같은 위치에서 이어지는 반복 입력만 hit test 단계에서 흡수. 중복 진입 및 비동기 종료 후 잘못된 이동 방어 | 수정 전 200ms 간격 10회 입력으로 복습이 끝나 레슨이 사라짐. 수정 후 5·10회 연타, 완료 카드, 저장된 미완료 단계, Back 중 취소·재진입, 접근성 활성화 통과 | **PASS — 위젯** |

원본 QA 자료는 수정하지 않았다. 이전 실기기 재현 결과는 원본 보고서의 결과이며, 이번 수정 APK의 실기기 PASS로 재사용하지 않았다.

## 구현 범위와 입력 정책

### F01

`reference_catalog.dart`의 회화 행·음성 키에서 nullable ID를 그대로 문자열로 쓰던 부분을 수정했다. 명시적 `line.id`가 있는 행의 기존 키 의미는 유지한다. `UniqueKey`, 무작위 값, 예외 무시는 사용하지 않았다. 콘텐츠 ID나 저장 데이터는 바꾸지 않았다.

38개 카드는 각각 실제 간판 목록에서 선택하고, 상세를 스크롤하고, 행 및 음성 위젯 키의 유일성과 예상 개수를 검사한 뒤 Back으로 돌아왔다. `ErrorWidget` 없음과 `tester.takeException() == null`을 명시적으로 검사했다. 수정 전 데이터에서 동일 원인은 계산대 1개였으며 다른 37개에서 추가 충돌은 발견되지 않았다.

### F02

현재 카테고리 인덱스·8개 순환·PageController와 스와이프는 유지했다. 화살표를 PageView의 Scrollable 바깥으로 옮겨 터치가 진행 중인 페이지 애니메이션을 취소하지 않게 했다. 유효한 화살표 입력마다 `target`에 이동량을 누적하며 가장 최근 애니메이션만 해당 목적지를 해제한다. 직접 드래그는 기존처럼 화살표 이동을 인계받는다.

기존 색상·아이콘·버튼·배경 일러스트는 그대로다. 일반 높이에서 화살표와 시작 버튼은 페이지 아래 고정 영역에 놓인다. 높이가 부족한 경우 시작 버튼은 기존 compact 처리대로 스크롤 내용 위쪽에 있고 화살표는 고정된다. 320×640dp, 글자 배율 2.0에서도 화살표와 시작 버튼의 접근 및 카드 목록 진입을 확인했다. 완전한 픽셀 동일성 검사는 수행하지 않았다.

### F03

`NavigationInputScope`는 포인터의 최근 출발 위치만 메모리에 보관한다. `RouteEntryBoundary`는 새 학습 화면의 같은 위치에 이어지는 입력이 자식 버튼의 recognizer에 전달되기 전에 흡수한다.

- Flutter의 `kDoubleTapTimeout`(현재 300ms)과 `kDoubleTapSlop`(현재 100dp)을 반복 입력 구분 기준으로 사용한다.
- 같은 위치의 pointer down마다 반복 구간이 연장되므로, 고정 진입 지연이 끝난 뒤 남은 연타가 다음으로 전달되지 않는다.
- 해당 간격 동안 새 입력이 없거나 다른 위치를 누르면 반복 구간이 종료된다. 화면 전체를 일정 시간 비활성화하지 않는다.
- Back·키보드·접근성 의미 동작은 차단하지 않는다. 접근성 tap이 실제 다음 단계로 이동하는 회귀 테스트도 포함했다.
- route detach/dispose에서 타이머를 정리하며 재빌드가 반복 입력 보호를 다시 시작하지 않는다.
- 간판 상세의 시작 요청이 처리 중이면 중복 호출을 막는다. 음성 종료를 기다리던 중 원래 route가 닫혔으면 새 학습 화면을 열지 않는다. 그리드의 비동기 진입에도 같은 현재 route 검사를 적용했다.

구별 정책의 한계: 같은 위치를 위 간격 이내에 다시 누르는 행위는 이전 입력의 연속으로 취급한다. 새 화면을 향한 의도적인 빠른 같은 위치 터치도 그 반복 구간에서는 흡수될 수 있다. 입력이 끊기거나 다른 위치를 누르면 즉시 정상 사용이 가능하다. `Future.delayed()`로 화면 전체를 임의 시간 잠그는 방식은 사용하지 않았다.

## 검증

| 항목 | 결과 | 근거 |
|---|---|---|
| 수정 전 세 결함 재현 | 3/3 실패 확인 | [수정 전 로그](../output/ui-stress-fixes-2026-11-11/before-tests.jsonl) — 중복 키, index 0/2 불일치, 레슨 이탈 |
| 신규 회귀 테스트 | **18개 PASS** | `test/ui_stress_fixes_test.dart` |
| 기존 관련 테스트 | **29개 PASS** | 간판 연결, 카테고리 전환, 레슨 카드 UI, 카드 확인 문제 |
| 최종 선택 회귀 | **47개 PASS** | [최종 실행](../output/ui-stress-fixes-2026-11-11/final-selected-tests.jsonl) |
| Flutter 전체 정적 분석 | **PASS** | `flutter analyze --no-pub` → No issues found |
| Android Debug 빌드 | **PASS / 1회** | arm64, 기존 `hyAiPack=false` 설정 재사용 |
| APK 에셋 검사 | **PASS** | 230개, 누락 0 |
| APK 패키징 검사 | **PASS** | 24개 필수 클래스, 누락 0 |
| 실기기 업데이트 | **NOT TESTED** | 설치 명령 실행 시 `device 'R3CY808GKJK' not found` |
| 수정 APK의 실기기 재현 | **NOT TESTED** | ADB 연결 없음, 이전 실기기 결과로 대체하지 않음 |
| Git diff 검사 | **PASS** | `git diff --check` |

최종 선택 명령:

```text
flutter test --no-pub test/ui_stress_fixes_test.dart test/sign_browse_integration_test.dart test/category_transition_regression_test.dart test/lesson_cards_ui_test.dart test/card_quiz_test.dart --reporter json
flutter analyze --no-pub
flutter build apk --debug --no-pub --target-platform android-arm64 --android-project-arg=hyAiPack=false
```

APK: `flutter_app/build/app/outputs/flutter-apk/app-debug.apk`, 165,551,355 bytes. SHA-256: `5e6789b2b55248caaa6f95e3850088b5b6693c7644cf1cb20c4c69b42c683646`.

### 신규 회귀 테스트 18개

| 범위 | 개수 | 확인 내용 |
|---|---:|---|
| F01 | 3 | 계산대 실제 문구 표시 / 38개 상세의 행·음성 키 / 6개 언어와 빠른 재진입·Back |
| F02 | 6 | 오른쪽 10회 / 오른쪽 5회 / 왼쪽 5회 / 왼쪽 10회 / 교차·순환·스와이프·탭 이동 / 좁은 화면·큰 글자 |
| F03 | 9 | 완료 카드 복습 10회 / 5회·10회 시작 후 정상 해제 2개 / 미완료 저장 단계 복원 / 진입 중 Back·재진입 / 음성 종료 전 Back / 접근성 tap / 확인 문제·완료 중복 / 종합 시험 마지막 응답·획득 중복 |

기존 4단계 순서·확인 문제 오답 처리·최종 완료 및 종합 시험 재시도·획득 검증도 관련 기존 테스트에서 통과했다. 신규 F03 테스트는 마지막 종합 시험 응답 연타가 획득 동작까지 자동 실행하지 않는지, 획득 연타가 카드 획득을 중복 생성하지 않는지도 확인했다.

선택 테스트에서는 새로운 Flutter assertion·ErrorWidget·dispose 이후 예외가 없었다. 초기 검증 스크립트의 import 위치, TTS 모의 응답 종료 시점, SemanticsHandle 정리 오류는 테스트 코드에서 고친 뒤 최종 재실행했다. 이 도구 오류들은 앱 회귀 결함 수에 포함하지 않았다.

전달받은 전체 테스트 실패 18개와 이번 결과를 구분한다. 이번에는 전체 앱 테스트를 다시 실행하지 않았으며 그 18개의 현재 상태를 재판정하거나 수정하지 않았다. 위 47개는 변경 범위에 맞춰 선택한 검사다.

## 데이터·기존 변경 보존

- 저장소·설정·모델·번역 엔진 코드·38개 콘텐츠·이미지·4단계 완료 규칙은 변경하지 않았다. 추가한 터치 정보는 메모리에만 존재한다.
- 저장된 부분 완료 및 이미 완료한 기록으로 시작하는 위젯 테스트에서 기존 기록을 유지하고, 새 완료·획득이 중복되지 않음을 검사했다.
- 기기가 연결돼 있던 작업 시작 시 환경과 저장값·모델 해시를 읽기 전용으로 보존했다. 설치 전에 연결이 끊겼으며 앱 삭제·초기화·모델 변경·실기기 학습 조작은 수행하지 않았다. 업데이트 후 데이터 보존 확인은 아직 수행하지 못했다.
- 작업 시작 시 파일 995개의 SHA-256을 기록했다. 기존 파일 중 변경된 것은 이 수정 대상 소스 5개뿐이다. `README.md`, `docs/ANDROID_DEVICE_TEST.md`, `flutter_app/README.md`, `path_ui_test.dart`, `unified_ui_test.dart`, 이전 QA 스크립트·보고서 및 기존 untracked 파일은 보존했다.
- 원격 push, reset, clean, stash, rebase, force push 없음. 기존 사용자 dirty 파일을 stage하거나 커밋하지 않았다.

작업 공간 근거: [보존 검사](../output/ui-stress-fixes-2026-11-11/workspace-preservation.json). 로그·APK 정보: [요약](../output/ui-stress-fixes-2026-11-11/summary.json). 이 근거 디렉터리는 Git에서 제외되는 로컬 자료다.

## 수정 파일·커밋

| 파일 | 역할 |
|---|---|
| `flutter_app/lib/reference/reference_catalog.dart` | 상세 키, 시작 중복 요청, 고정 카테고리 조작, 애니메이션 요청 구분 |
| `flutter_app/lib/widgets/route_entry_boundary.dart` | 출발 포인터 위치 추적·학습 진입 반복 입력 필터 |
| `flutter_app/lib/main.dart` | Navigator를 포함하는 입력 위치 scope |
| `flutter_app/lib/reference/reference_home.dart` | 상세·이어하기의 출발 위치를 레슨에 전달 |
| `flutter_app/lib/reference/reference_lesson_grid.dart` | 카드 선택 위치 전달·비동기 진입 취소 |
| `flutter_app/lib/reference/reference_lesson.dart` | 학습 route에 입력 필터 적용 |
| `flutter_app/test/ui_stress_fixes_test.dart` | 신규 18개 회귀 테스트 |

수정·테스트 로컬 커밋: **`050a2cc54b683bb02b26a157b9d476a905138ce8`** (`Fix sign detail keys and rapid learning navigation`). 이 보고서는 별도 문서 커밋으로 기록한다.

## 남은 확인

갤럭시 재연결 후 동일 APK를 데이터 유지 업데이트하고 계산대 상세·카테고리 5/10회 연타·완료 카드 학습 시작 10회만 짧게 재현해야 한다. 설치가 되지 않았으므로 현재 휴대폰에는 수정 전 앱이 남아 있다. 이번 결과는 위젯·정적 분석·빌드 단계의 세 결함 수정 확인이며 전체 앱 QA 또는 출시 가능 판정이 아니다.
