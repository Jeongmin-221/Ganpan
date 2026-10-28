# 6개 로케일 적용 보고서 · 2026-10-28

기존 5개 탭과 8개 여행 카테고리를 유지하고, 영어 기준의 6개 표시 로케일을 적용했다. 전체 디자인·앱 이름·패키지 식별자·번역/TTS 엔진은 변경하지 않았다. UI 현황과 다음 디자인 방향은 [UI/UX 조사](UI_UX_AUDIT.md)에 정리했다.

## 1. 기존 시스템과 변경 범위

기존 시스템은 `tool/english_inventory.json`의 영어 문구, `translations.tsv`와 별도 기능 TSV, `generate_localization.py`, Flutter ARB/생성 Dart, `LText`/`ui()`로 구성되어 있었다. 영어·간체 중국어·일본어·한국어를 지원했지만, 중국어 선택/저장은 언어 코드 `zh`만 비교했고 최초 화면은 기기 언어를 따라갔다. 학습 뜻·설명도 대부분 영어 문자열 매칭으로 번역했다.

같은 생성 파이프라인을 확장했다. 새 런타임 번역 라이브러리·서버·외부 번역 API를 도입하지 않았다. 기존 영어 문구 매칭은 보존한 화면의 호환 경로로 유지하고, 새 코드와 학습 콘텐츠에는 안정적인 키를 연결했다.

## 2. 적용 로케일

| 표시/저장 ID | Flutter Locale | 표시 이름 |
| --- | --- | --- |
| en | `en` | English |
| ko-KR | `ko_KR` | 한국어 |
| zh-CN | `zh_Hans_CN` | 简体中文 |
| ja-JP | `ja_JP` | 日本語 |
| zh-TW | `zh_Hant_TW` | 繁體中文（台灣） |
| zh-HK | `zh_Hant_HK` | 繁體中文（香港） |

중국어의 문자 체계와 국가를 함께 지정해 대만·홍콩을 간체로 합치지 않는다. 이는 [Flutter의 지역·문자 체계 구분 방식](https://docs.flutter.dev/ui/internationalization#advanced-locale-definition)에 맞췄다. 선택지는 정확히 6개이며, 생성된 기본 언어·문자 체계 ARB는 Flutter와 기존 도구의 상속/호환 리소스다.

기존 `ganpan.ui.locale.v1` 키를 유지한다. 저장된 `ko`, `ja`, `zh`는 각각 ko-KR, ja-JP, zh-CN으로 읽으며 읽기만으로 원본 값을 덮어쓰지 않는다. 새 선택부터 지역 ID를 저장한다. 기존 BCP-47/밑줄 태그도 처리한다. 언어를 저장한 적이 없거나 값이 잘못되어 있으면 기기 언어와 관계없이 영어가 기본값이다.

설정과 상단 메뉴에서 즉시 변경할 수 있고, 선택 표시는 언어 코드가 아닌 전체 로케일을 비교한다. 모바일 상단에는 EN/KR/CN/JP/TW/HK를 표시해 긴 지역 이름이 AppBar를 밀지 않도록 했다.

## 3. 영어 기준 리소스 구조

- 영어 ARB가 **843개 키**의 기준이다. 한국어도 별도 번역 리소스다.
- 기존 TSV 3개 언어 열을 보존했다. `traditional_zh.tsv`는 키별 TW/HK 두 열을 독립적으로 편집한다.
- `content_localization.json`은 **63개 콘텐츠 ID의 131개 번역 필드**를 영어 기준으로 연결한다. 원본 한국어 문장·발음을 이 파일에서 생성하지 않는다.
- 생성 결과는 같은 `AppLocalizations` 클래스에서 제공한다. `messagesByKey`, `englishMessagesByKey`, `contentMessageKeys`는 생성된 연결표이며 별도 번역 체계가 아니다.
- `uiKey()`는 안정적인 ARB 키를 사용한다. 카테고리 수량과 학습 단계 표시는 변수를 가진 리소스로 표시한다.

기존 화면의 모든 문구를 한 번에 다시 쓰지는 않았다. 기존 `UiMessages`와 영어 매칭 호환 계층을 유지해 퀴즈·학습 기록·오류 안내의 회귀 위험을 줄였다. 이후 새 화면은 `uiKey()` 또는 생성 getter를 사용하면 된다.

## 4. 한국어 원문과 뜻·설명 분리

`Word.ko`, `Word.example`, `DialogueLine.ko`와 원래 단어/간판 ID를 유지했다. 학습 화면은 원문을 `Text`로 표시하고 그대로 TTS에 전달한다. 뜻·예문 뜻·간판 상황/설명은 `contentText()`가 콘텐츠 ID/필드에서 ARB 키를 찾는다.

예를 들어 `takeaway`의 한국어는 모든 언어에서 **포장**이다. 뜻은 TW의 **外帶**, HK의 **外賣**처럼 독립적으로 표시한다. `menu`는 TW에서 **菜單**, HK에서 **餐牌**로 표시한다. 대화의 기존 예문 참조도 원래 단어 ID를 재사용하며, 새 문맥 발화에는 안정적인 ID를 추가했다.

한국어 UI에서는 원문 아래 뜻에 별도 ‘뜻’ 표시를 두어 학습 대상과 설명을 구분한다. 사용자 저장 번역은 다시 번역하지 않고 저장한 문구 그대로 표시한다. 기존 카드 미리보기·사진 학습·여행 단어/발음 연습의 뜻 표시도 같은 ID 연결을 재사용한다.

## 5. 누락·오류·검수

[기계 판독 감사 결과](LOCALIZATION_AUDIT.json)는 6개 로케일 각각 843개 키, 누락/추가/중복/플레이스홀더 오류 0개, 영어 대체 사용 0개를 기록한다. 직접 작성한 정적 LText 문구의 미등록 항목도 0개다. 정적 미사용 후보는 **28개**다. 기존 동적 문구/퀴즈가 사용할 수 있으므로 자동 삭제하지 않았다.

생성기는 중복 TSV/JSON 키와 잘못된 변수 번호, 필수 변수 누락을 거부한다. 번역 값이 비면 영어로 생성하고 해당 키를 보고서에 기록한다. 기존 영어 복수형 명사를 주입하는 m309/m349의 p1만 언어별로 생략할 수 있으며 의미를 가진 개수 p0는 필수다.

런타임에서 잘못된 키·빈 값·잘못된 인수로 화면이 종료되지 않게 처리한다. 알려진 영어 원문 또는 ‘Content unavailable’로 표시하고, 디버그 환경에서는 한 번씩 누락 진단을 남긴다.

**리소스 완전성 검사는 번역 품질 인증이 아니다.** TW/HK 초안은 OpenCC 0.1.7의 전통자/지역 용어 변환으로 기존 CN 번역을 재사용한 뒤, 메뉴·外帶/外賣·약국·편의점·주차·학습/설정 등 주요 용어와 관련 설명을 조정했다. 원어민 검수는 수행하지 않았다. [검수 대기 범위](TRANSLATION_REVIEW.md)에 우선순위와 유지 절차를 남겼다.

## 6. TTS·번역기·저장 보호

UI 언어와 관계없이 한국어 학습은 `ko-KR`, 기존 영어 음성 미리보기/통역 출력은 원래 영어 음성을 사용한다. 홍콩 광둥어 음성 등 새 엔진은 추가하지 않았다.

번역기는 기존 Android ML Kit 한국어↔영어 그대로다. 번역 정보 화면에도 표시 언어를 바꿔도 번역 언어가 바뀌지 않는다는 안내를 추가했다. Web 번역 미지원 안내도 유지한다.

`ganpan.learning.v1/v2`, `ganpan.path.v1`, `ganpan.travel.v1`, 음성·자동 읽기 설정과 데이터 스키마를 변경하지 않았다. 6개 언어를 순서대로 선택해도 같은 간판 ID·카테고리·학습 단계와 기존 저장 레코드가 유지되는 것을 검사했다.

## 7. 검증과 실행

- Flutter 전체 테스트: **258개 통과**. 기존 테스트는 유지하면서 6개 로케일 정책에 맞게 갱신했다.
- Python 리소스 검증 테스트: **3개 통과**.
- 앱/테스트 정적 분석: **No issues found**.
- 영어 기준 누락·변수·중복·미사용 후보 감사: **오류 0개**, 미사용 후보 28개 보고.
- TSV/콘텐츠 원본에서 생성기를 다시 실행해 모든 ARB/Dart 리소스의 해시가 동일함을 확인했다. 손상된 언어 설정 값도 영어로 안전하게 여는 회귀 검증을 포함한다.
- 웹 및 Android debug 빌드: **통과**.
- 320px·2배 글자에서 6개 로케일의 학습·상세·설정·기존 보조 화면을 검사했다.
- 실제 Chromium 모바일 캡처 **21장**과 조사 결과는 [스크린샷 목록](UI_UX_AUDIT.md)에 연결한다. 홈 6개 로케일, 주요 콘텐츠 화면, 320×740 홍콩 간판 상세와 한국어 ‘뜻’ 구분을 포함한다.

```powershell
python tool/generate_localization.py
flutter gen-l10n
python tool/check_localization.py --report docs/LOCALIZATION_AUDIT.json
python tool/test_localization_resources.py
flutter test --no-pub --concurrency=2
flutter analyze --no-pub lib test
python tool/serve_web.py
```

로컬 주소: `http://127.0.0.1:8788`. 이 컴퓨터에서는 기존 보고서의 Flutter 3.47.7 경로를 사용했다. 한글 경로의 분석기 문제는 R: 별칭, Android 빌드는 같은 C: 드라이브 별칭과 기존의 실행 시 옵션으로 우회했다. 프로젝트에 빌드 우회 옵션을 영구 추가하지 않았다.

최신 APK: `build/app/outputs/flutter-apk/app-debug.apk`. SHA-256: `dcc3f857cd0366a871752c4c642e791e2e11b4b4bbfcc4c1ca7f01dd56214593`.

일반 JavaScript 웹 빌드는 통과했으며, 기존 flutter_tts의 Wasm dry-run 경고와 Android KGP 전환 경고는 남아 있다. Wasm 빌드나 플러그인 업그레이드는 이번 범위에 포함하지 않았다. 프로젝트 전체 분석의 기존 `tool/qa_p1_p2_check.dart` import 관련 info 4개와 별도로 앱/테스트 범위 분석은 오류·경고 없이 통과했다.

## 8. 실기기 미검증

Android 설치/업데이트 후 기존 기록 보존, 실제 한국어 음성의 청취 품질·기기 음성 설치·마이크 권한·오프라인 번역 모델·전화 앱 연동·시스템 제스처·키보드를 확인해야 한다. 실제 긴급전화는 걸지 않았다. iOS 빌드·네이티브 언어 메타데이터·서명·기기 동작은 Windows에서 검증하지 않았다. 번체 지역 문구의 원어민 검수도 남아 있다.

## 9. 주요 변경 파일

`lib/l10n/localization.dart`, `content_localization.dart`, 생성 연결표/ARB/Dart, `tool/generate_localization.py`, `traditional_zh.tsv`, `content_localization.json`, `localization_resources.py`, `check_localization.py`, `test_localization_resources.py`, `test/six_locales_test.dart`, 언어 설정과 기존 학습 뜻 표시 화면을 수정했다. 원본 단어/간판 데이터·이미지·음성/번역 엔진·저장 구현·앱 식별자는 그대로다.

## 10. Git

시작 HEAD는 `c342be4`, 작업 브랜치는 `codex/six-locales-ui-audit`다. 구현 체크포인트는 `df3fb54`이며, 이번 조사 자료는 후속 문서 커밋에 포함한다. 기존 루트 README/Android QA 문서 수정과 기존 미추적 QA/tts-lab 파일은 보존한다. 사용자의 후속 요청에 따라 검증된 작업 브랜치를 GitHub origin에 푸시한다. 배포·reset·clean·stash·rebase·force push는 수행하지 않는다. 최종 커밋과 원격 반영 상태는 완료 메시지에서 확인한다.
