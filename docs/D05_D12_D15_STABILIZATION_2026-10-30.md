# Traversation 5차 안정화 — D05 · D12 · D15

검증일: 2026-10-30. 기준: `ac0f52e`. 구현·테스트 로컬 커밋: `18ea2a2f19e78869450cd28da6e14d8561f4b502`.

| 결함 | 판정 | 확인한 범위 |
| --- | --- | --- |
| D05 김밥 중국어 설명 | PASS | CN/TW/HK의 음식·간판·가게 주어 구분, 지역 명칭 유지, 원본→ARB→상세 연결 |
| D12 홍콩 계산 요청 | PASS | 네 관련 키의 요청 의미 통일, 학습·상세·기존 미리보기 연결, 다른 지역 유지 |
| D15 간판 이미지 불일치 | PASS | 커피·포장·계산의 기존 자산/표시 영역/접근성/연결 화면 일치 |

판정은 수정 범위의 단위·위젯 검증 결과다. **실기기 검증은 수행하지 않았다.** 전체 앱 QA 완료·출시 가능·원어민 최종 감수 판정이 아니다.

## 1. D05 수정 전후

대상은 `content_sign_gimbap_note`와 그 원본에 해당하는 기존 `m133`이다.

| 지역 | 수정 전 | 수정 후 |
| --- | --- | --- |
| CN | 用紫菜包着米饭和馅料，通常是快捷随意的餐馆。 | 紫菜包饭是用紫菜包裹米饭和馅料制成的韩国食物。写有「김밥」的招牌通常表示这是一家提供简餐的小店。 |
| TW | 用紫菜包著米飯和餡料，通常是快捷隨意的餐館。 | 韓式海苔飯捲是用海苔包裹米飯和餡料製成的韓國食物。寫著「김밥」的招牌通常表示這是一家提供簡餐的小店。 |
| HK | 用紫菜包着米飯和餡料，通常是快捷隨意的餐館。 | 紫菜包飯是用紫菜包裹米飯和餡料製成的韓國食物。寫着「김밥」的招牌通常表示這是一間供應簡餐的小店。 |

첫 문장의 주어는 각각 기존 음식 명칭인 `紫菜包饭 / 韓式海苔飯捲 / 紫菜包飯`이다. 둘째 문장은 `김밥`이라고 쓰인 간판이 보통 간단히 식사할 수 있는 가게를 나타낸다고 설명한다. 음식 자체가 식당이라는 기존 잘못된 연결을 제거했다. 한국어 학습 원문·간판 이름·로마자 및 EN/KO/JA 설명은 변경하지 않았다. 원어민 감수 없이 최종 번역 품질을 인증한 것은 아니다.

## 2. D12 수정 전후

| 대상 HK 키 | 수정 전 | 수정 후 |
| --- | --- | --- |
| `content_checkout_exampleMeaning` | 麻煩幫我付款。 | 麻煩結帳。 |
| `content_sign_checkout_exampleMeaning` | 麻煩幫我付款。 | 麻煩結帳。 |
| `m039` | 麻煩幫我付款。 | 麻煩結帳。 |
| `m143` | 麻煩幫我付款。 | 麻煩結帳。 |

`麻煩結帳。`는 점원에게 계산 처리를 부탁하는 요청으로 선택했다. `我想付款。`도 결제 의사를 나타내지만, 이번 한국어 원문 `계산해 주세요.`의 부탁 형식에 맞춰 전자를 사용했다. 상대방에게 대신 비용을 내 달라는 의미의 `幫我付款`는 대상 네 키에서 제거했다. 전체 중국어 문자열 일괄 치환은 하지 않았다.

식당·카페·쇼핑은 기존 `checkout`/`sign:checkout` 객체를 공유한다. 카테고리별 소속과 두 콘텐츠 키를 확인했으며, 실제 위젯으로 쇼핑 문장 학습·계산 간판 상세·기존 카드 미리보기의 한국어 원문/홍콩 뜻 연결을 확인했다. CN의 `我想结账。`, TW의 `麻煩幫我結帳。`와 다른 언어는 그대로다.

## 3. 번역 원본과 생성 결과 비교

- `tool/translations.tsv`의 133번 행에서 CN 열만 수정했다. 같은 행의 일본어·한국어 열은 유지했다.
- `tool/traditional_zh.tsv`의 `m133` TW/HK 열과 `m039`/`m143` HK 열만 수정했다.
- 기존 `generate_localization.py`와 `flutter gen-l10n`을 실행했다. 콘텐츠 키는 기존 영어 원문 매핑을 통해 생성되므로 새 현지화 시스템이나 수동 ARB 전용 보정은 없다.
- 재생성 후 기존 포맷을 적용했다. `message_catalog.dart`, `content_catalog.dart`, `ui_messages.dart`의 최종 내용은 변경되지 않았다.

작업 전 커밋과 **전체 ARB 키/값**을 비교해 변경 허용 목록 밖 차이가 없음을 확인했다.

| 리소스 | 달라진 키 |
| --- | --- |
| EN, KO/KO-KR, JA/JA-JP | 0개 |
| CN 계열 `zh / zh_Hans / zh_Hans_CN` | 각각 `m133`, `content_sign_gimbap_note`만 |
| TW 및 기본 번체 `zh_Hant_TW / zh_Hant` | 각각 `m133`, `content_sign_gimbap_note`만 |
| HK `zh_Hant_HK` | 위 D05 두 키 + D12 네 키만 |

## 4. D15 원인과 매핑 전후

`Word.id → Word.image → SignPhoto`가 기존 사진 카드·퀴즈·보조 상세·사진 학습에서 사용된다. `QuizPage`는 저장 세션의 ID를 `cardFor`로 복원해 같은 객체를 전달한다. 현재 신규 간판 상세/학습은 사진 대신 `ReferenceSignArt(word)`로 해당 한국어를 표시한다.

원본 자산 `sign-0.jpg`와 `sign-3.jpg`를 직접 열어 확인했다. 포장과 계산 글자는 각각 아래쪽 실제 안내판에 **이미 존재**한다. 문제는 항목별 초점 없이 전체 장면을 재사용한 데 있다. 카드의 `cover + topCenter`는 아래 안내판을 잘라 내고 커피/편의점 큰 간판만 보여 준다. 퀴즈의 전체 장면에서도 작은 학습 글자보다 다른 큰 간판이 두드러진다.

이미지 경로를 임의로 교체하지 않고 `signPhotoRegions`라는 **화면 표시 전용 영역 정보**를 두 항목에 추가했다. `Word` 필드·ID·분류와 저장 구조는 그대로다. 좌표는 기존 512×512 원본의 `(left, top, width, height)` 픽셀이다.

| 학습 ID | 기존 경로/표시 | 수정 후 경로/표시 |
| --- | --- | --- |
| `sign:coffee` 커피 | `assets/signs/sign-0.jpg`, 기존 전체 장면/호출부 fit | 그대로 유지. 위쪽 커피 글자가 정상 표시됨 |
| `sign:takeaway` 포장 | `assets/signs/sign-0.jpg`, 전체 장면/위쪽 커피 강조 | 같은 파일의 `(145, 370, 120, 80)` 포장 안내판 영역 |
| `sign:checkout` 계산 | `assets/signs/sign-3.jpg`, 전체 장면/위쪽 편의점 강조 | 같은 파일의 `(290, 300, 140, 90)` 계산 안내판 영역 |

`SignPhoto`는 지정 영역에 기존 호출부의 fit/alignment를 적용한다. 원래 프레임 크기·카드 모양·라벨·동작은 유지하며 학습 대상과 다른 큰 간판은 표시 영역 밖으로 제외한다. 정답 배지만 붙여 불일치를 숨기는 방식이 아니다. 자산 경로가 영역 정보와 다르면 해당 영역을 적용하지 않는다.

접근성에는 기존 현지화 설명 `AI sign example. Korean text: …`를 유지하고, 잘린 원본 대신 표시 프레임을 이미지 노드로 제공한다. 이미지가 로드되지 않으면 기존 전체 크기의 안내/한국어 fallback을 유지한다.

## 5. 연결 확인과 자산 한계

- 사진 카드: 커피·포장·계산 타일이 같은 학습 객체를 전달한다. 배지를 끈 169×118 카드 비율에서도 실제 글자 영역이 모두 보인다.
- 퀴즈: 세 ID의 기존 세션 객체가 같은 `SignPhoto`로 이어지고 정답 ID가 유지된다. 340×200 `contain` 비율에서도 글자 영역이 보인다.
- 기존 간판 상세: 세 ID가 동일한 사진 경로/영역으로 연결된다.
- 신규 간판 상세·학습: 기존 일러스트는 원래부터 `word.ko`를 직접 표시한다. 세 항목의 일러스트 원문/접근성 이름과 대표 포장 학습 연결을 확인했고 디자인은 수정하지 않았다.
- 위젯 미리보기 3장도 직접 열어 커피·포장·계산 글자를 확인했다. `output/d05-d12-d15-2026-10-30/`의 로컬 검증 산출물이며 앱 에셋/커밋에는 포함하지 않는다. 실기기 캡처가 아니다.

대상 세 항목에서 자산 부족으로 미수정한 항목은 없다. 다만 원본의 아래 안내판 해상도가 작아 크게 표시하면 선명도 한계가 있다. 기존 AI 생성 예시라는 표시도 유지한다. 새 이미지 제작·외부 다운로드·자산 파일 변경은 하지 않았고, 다른 간판 전체의 이미지 감사/OCR은 수행하지 않았다.

## 6. 변경 파일

- 원본: `flutter_app/tool/translations.tsv`, `flutter_app/tool/traditional_zh.tsv`
- 생성 ARB: `flutter_app/lib/l10n/`의 `app_zh.arb`, `app_zh_Hans.arb`, `app_zh_Hans_CN.arb`, `app_zh_Hant.arb`, `app_zh_Hant_HK.arb`, `app_zh_Hant_TW.arb`
- 생성 Dart: `flutter_app/lib/l10n/generated/app_localizations_zh.dart`
- 표시 영역/공통 사진: `flutter_app/lib/data/signs.dart`, `flutter_app/lib/widgets/sign_photo.dart`
- 관련 테스트: `flutter_app/test/content_stabilization_test.dart`
- 보고서: `docs/D05_D12_D15_STABILIZATION_2026-10-30.md`

## 7. 최소 검증 결과

| 검사 | 결과 |
| --- | --- |
| 변경 Dart 파일 4개 Flutter 정적 분석 | 오류·경고·안내 0건 |
| 신규 단위·위젯 테스트 | 5개 통과: 지역 리소스/원문, 콘텐츠 연결, 실제 자산 표시 영역/접근성, 화면별 세 ID, 이미지 실패 fallback |
| 기존 이미지 오류 회귀 | 1개 통과 (`mobile_test.dart`의 해당 테스트만) |
| 기존 퀴즈 응답·결과·재실행 회귀 | 1개 통과 (`learning_system_test.dart`의 해당 테스트만) |
| 기존 현지화 검사 도구 테스트 | Python 3개 통과 |
| `check_localization.py` | 영어 키 915, 언어 6, 오류 0, fallback 0, 기존 unused 후보 37 |
| 정상 리소스/원문/자산 비교 | 대상 외 ARB 차이 0, 기존 `signCards` Word 정의 전체 동일, 원문·카테고리·모델·저장소·이미지 파일 diff 없음 |
| Dart 포맷 / `git diff --check` | 통과 |

총 Dart 테스트 **7개**, Python 검사 도구 테스트 **3개**가 통과했다. 위젯 기하 검사는 이미지가 실제 디코딩된 상태에서 원본 글자 영역을 화면 좌표로 변환해 프레임 안에 있는지 확인하며, 포장/계산에서는 위쪽의 다른 큰 간판이 프레임 밖인지도 확인한다. OCR 또는 원어민 감수의 대체 결과는 아니다.

재현의 주요 명령(`flutter_app`에서 실행):

```text
python tool/generate_localization.py
flutter gen-l10n
dart format lib/l10n/message_catalog.dart lib/l10n/content_catalog.dart lib/l10n/ui_messages.dart
flutter analyze --no-pub lib/data/signs.dart lib/widgets/sign_photo.dart lib/l10n/generated/app_localizations_zh.dart test/content_stabilization_test.dart
flutter test --no-pub test/content_stabilization_test.dart
python tool/test_localization_resources.py
python tool/check_localization.py
git diff --check
```

SDK는 기존 Flutter 3.47.7을 사용했다. 최초 정적 분석 실행은 한글 경로의 분석기 JSON 처리 오류로 시작에 실패해, 현재 저장소를 가리키는 **기존 junction**에서 동일 범위 분석을 재시도해 통과했다. 별도 프로젝트 사본/새 경로 별칭/새 패키지/의존성 설치는 만들지 않았다.

## 8. 기존 기능·저장 구조 영향

기존 Word 정의를 작업 전과 비교해 전체 동일함을 확인했다. 이미지 존재 여부로 정해지는 간판 분류, 카테고리, 한국어 원문, 퀴즈 정답 ID/판정, 학습·복습·읽기 위치 저장 구조는 바꾸지 않았다. 테스트는 격리된 모의 SharedPreferences를 사용하며 실제 사용자 저장 데이터를 조사·변경·초기화하지 않았다.

5개 탭·테마·레이아웃·에셋·통역 엔진·긴급 도움 로직은 그대로다. D01~D04 및 D08/D11/D14 안정화 커밋과 D13 조사 자료를 보존했다. D13은 기존 **BLOCKED** 상태를 유지한다.

## 9. 남은 문제·미검증

실기기 연결/ADB/기기 탐색/설치/기기 저장 데이터 조사/실기기 스크린샷/에뮬레이터/Android 빌드는 **모두 수행하지 않았다**. 실제 기기 렌더링과 TalkBack은 미검증이다. 원어민 감수, 모든 언어·화면 조합, 전체 앱 회귀, 대규모 캡처, 다른 이미지 전체 감사도 하지 않았다.

D06·D07·D09·D10 및 E01~E05는 수정하지 않았고 다른 결함의 해결 판정도 하지 않는다. 이번 작업 이후 추가 UI 개선이나 다음 단계 작업을 시작하지 않는다.

## 10. Git 결과

구현·테스트: **`18ea2a2f19e78869450cd28da6e14d8561f4b502`** — `fix(content): clarify Chinese notes and focus matching sign text`.

이 문서는 구현 커밋을 식별할 수 있도록 별도 문서 커밋으로 저장한다. 작업 전 README/QA 자료 등의 사용자 dirty 파일은 수정·스테이징·커밋하지 않았다. reset/clean/stash/rebase/force push, 원격 push와 배포는 수행하지 않았다.
