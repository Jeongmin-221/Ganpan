# Traversation — 간판 사진8장 및 간판 탭 콘텐츠 통합 QA

2026-11-11 · 브랜치 `codex/main-tabs-redesign` · 시작 HEAD `adbee5499c74d922b3b1f24aad9c6ddaa9567904`.

**판정: 이미지·Flutter 통합·개발 검증 PASS / Android 실기기 NOT TESTED.**
기기 목록이 마지막 확인까지 비어 있어 APK 설치·실기기 스모크·실제 TTS 청취는 수행하지 않았다.
전체 앱 QA나 출시 가능 판정은 아니다.

## 1. 이미지 결과

6개 임시 일러스트 대상과2개 가독성 개선 대상, 총8장 모두 Codex 내장 `image_gen.imagegen`으로 새로 제작했다.
별도 API키·외부 이미지 다운로드·유료 서비스는 사용하지 않았다. 가상의 AI 실사풍 예시이며 실제 촬영 기록으로 표시하지 않는다.

|학습 항목|확인한 핵심 한국어|Flutter 적용 경로|용량|판정|
|---|---|---|---:|---|
|분식|동네 분식|`assets/photos/sign-snack-shop-v2.jpg`|120113 B|PASS|
|셀프|물 · 반찬은 셀프|`assets/photos/sign-self-service-v2.jpg`|122167 B|PASS|
|카페|골목 카페|`assets/photos/sign-cafe-v2.jpg`|127607 B|PASS|
|버스 정류장|버스 정류장|`assets/photos/sign-bus-stop-v2.jpg`|120293 B|PASS|
|매표소|매표소|`assets/photos/sign-ticket-office-v2.jpg`|135202 B|PASS|
|엘리베이터|엘리베이터|`assets/photos/sign-elevator-v2.jpg`|111322 B|PASS|
|지하철|지하철|`assets/photos/sign-subway-v2.jpg`|119650 B|PASS|
|환승|환승|`assets/photos/sign-transfer-v2.jpg`|115133 B|PASS|

- 원본8장(1448×1086, 합계21,269,465 B)을 실제로 열어 표기·의미·시설 맥락을 확인했다.
- 최적화JPEG8장(800×600,4:3)과400×300/110×82검토 시트도 열어 확인했다. 글자 보정·배지로 오류를 숨기는 처리는 하지 않았다.
- 작은 썸네일에서는 장면 식별을 검사했다. 버스 정류장처럼 긴 글자는 상세 이미지에서 판독하는 기준이며,110px폭에서 모든 글자가 읽힌다고 주장하지 않는다.
- 추가 Flutter 이미지 자산: **971,487 B(약0.93MiB)**. 이전98개 사진은 작업 시작 SHA-256과 전부 일치한다.
- 기존 `assets/photos/sign-*.jpg`와 SVG, 실제 사진의 촬영자·라이선스 정보를 삭제/덮어쓰기하지 않았다.
- 새 원본은 `output/imagegen/traversation/originals/sign-*-v2.png`에 보존한다. Codex의 최초 생성 파일도 그대로 두었다. 원본PNG는 Flutter에셋에 포함하지 않는다.
- 프롬프트 사양·원본/자산해시·검수 기록: `flutter_app/docs/SIGN_PHOTO_REFRESH_2026-11-11.json`.
  프롬프트는 각 내장 생성 호출의 장면·정확한 문구·구도·금지 조건을 보존한 정규화 사양으로 기록했다.

## 2. 원인과 통합 방식

이전 간판 상세는 `SignPhoto(card:word)`를 직접 호출하여 `Word.image`의 과거SVG/그래픽을 사용했다.
썸네일은 이미 `signLessonPhoto`를 보았지만 교체 판정6장에서는 그림으로 돌아갔다.
상세 본문도 현재 카드의 관련 단어·회화가 아니라 과거 개별 예문을 표시했다.

수정한 경로:

1. `signCurriculum`의38개 카드는 ID·카테고리·단어·회화·확인 문제 정의를 유지한다.
2.8장만  `PhotoReview.verified`로 갱신하고 기존 공통 `signLessonPhotoOverrides`에 `refreshedSignPhotos`를 연결했다.
3. 간판 조회는 `integratedSignCard(catalog,signId)`로 학습과 같은 `IntegratedCard`/`CardLesson`을 찾는다.
4. 학습·간판 썸네일·상세가 같은 `CardPicture`/`cardPhoto()`를 사용한다. 학습·조회별 이미지 매핑을 따로 만들지 않았다.
5. 상세는 사진(4:3) → 한국어·의미·장소 설명 → 관련 단어 → 화자별 실전 회화 순서다. 단어·회화는 평평한 행으로 배치해 카드 중첩을 줄였다.
6. 하단 학습 버튼은 선택한 간판ID를 기존 `ReferenceHome.lesson`에 전달한다. 기존 카드 그리드와 정확한4단계 레슨으로 이동하며, 완료 카드는 기존 복습 정책을 따른다.
7. 상세 조회·스크롤·TTS는 학습 완료/단계/보상/북마크를 기록하지 않는다. 명시적인 저장 버튼은 이전 저장 기능을 유지한다.

카테고리별 데이터 대조: **식당4·카페3·교통7·쇼핑5·숙소3·길찾기5·관광5·일상6=38**.
제외된 커피·김밥·포장·조식 등이 독립 간판 카드로 다시 나타나지 않는 것도 확인했다.

## 3. 다국어와 TTS

- en/ko-KR/ja-JP/zh-CN/zh-TW/zh-HK 모두 기존 ARB와 콘텐츠 키를 재사용했다. 학습 원문·지역별 번역은 수정하지 않았다.
-38개 전체의 간판 의미·장소 설명/노트·관련 단어 의미·회화 제목/문장 키를6개 언어에서 검사했다. 누락을 영어로 숨기는 신규 처리는 추가하지 않았다.
- 카페 상세를6개 언어로 위젯 검사했다. 한국어 원문과 현재 언어의 번역, 기존 화자 라벨을 사용한다.
- AI이미지 표기는 기존 `rSignPhotoCaption`으로 현지화했다. 실제 사진은 기존 author·license표기와 설정의 라이선스 등록을 유지한다.
- 간판·단어·회화 문장 듣기는 기존 `voice.say(한국어)`를 재사용한다. Back/학습 이동 시 기존 오디오를 정지한다.
-320dp·글자배율2.0에서 대표 엘리베이터 상세의 스크롤/버튼/48dp최소영역과 듣기 버튼3회씩 연속 호출을 검사했다.
- 음성 호출 테스트는 모의Voice를 사용했다. 실제 엔진 발화·소리·억양은 **NOT TESTED**. 기존 번역의 원어민 감수를 새로 완료했다고 주장하지 않는다.

## 4. 개발 검증

|검사|결과|근거|
|---|---|---|
|Flutter앱 정적 분석|PASS|`flutter analyze --no-pub`,No issues found|
|신규 조회·콘텐츠 연결|PASS|`sign_browse_integration_test.dart`12개|
|커리큘럼/이전 기록 보존|PASS|`sign_curriculum_test.dart`12개|
|카드별 확인 문제|PASS|`card_quiz_test.dart`5개: 정답·오답·재시도·완료·재실행|
|이미지 파일/라이선스/연결|PASS|`card_photos_test.dart`9개|
|종합 테스트/저장/컬렉션|PASS|`integrated_learning_test.dart`8개+`lesson_cards_ui_test.dart`8개|
|관련 테스트 합계|PASS|고유54개,최종 결과 모두 성공|
|6개 언어 리소스|PASS|1479키×6언어,오류0·원본fallback0|
|이미지 원본 보존|PASS|기존98개 사진해시 동일|
|최종APK에셋|PASS|`check_apk_assets.py`:230개,누락0|
|최종APK필수클래스|PASS|`check_apk_packaging.py`:24개,누락0. WorkManagerInitializer/AI Delivery 포함|
|APK모델 중복|PASS|`.gguf`항목0개|
|`git diff --check`|PASS|공백오류0|
|실기기 설치·실행·8장 표시|NOT TESTED|ADB devices에서 연결기기없음|

알려진 기존18개 전체 실패를 재검증/수정하는 작업은 하지 않았다. 위54개가 이번 변경 범위의 결과이며 전체 테스트 통과를 의미하지 않는다.
첫 신규 이동 테스트2개는1단계 화면에서4단계 현재 위젯을 기대하는 잘못된 검증이었다.1단계 진입 후 세 번 진행해4단계 도달과미완료 상태를 확인하도록 고쳤으며 앱의 학습 로직은 바꾸지 않았다.

## 5. APK 검사에서 발견한 빌드 출력 문제

- 첫 증분 빌드 명령은 성공했지만 실제 APK에는 기존 에셋 대부분이 빠졌다(에셋 항목 11개). 해당 APK는 **부적합**으로 판정했고 설치하지 않았다.
- 매니페스트/dex 검사는 첫 결과도 24/24였다. 과거 WorkManagerInitializer 누락과 구분되는 Flutter 에셋 번들 문제다.
- 실패한 생성 출력만 `flutter_app/build/app-rejected-sign-refresh-20261111/`로 이름을 바꿔 보존한 뒤 같은 명령으로 재빌드했다. 소스·다른 프로젝트·기기 저장 데이터는 변경하지 않았다.
- 최종 명령: `flutter build apk --debug --no-pub --target-platform android-arm64 --android-project-arg=hyAiPack=false`.
- 최종 APK: `flutter_app/build/app/outputs/flutter-apk/app-debug.apk`, **131,744,772 B**.
- SHA-256: `0fb47672db4641abd07abd7c40d37a5e7e822b07199c2e90739353b9f3ae0483`.
- 상세 검사 기록: `output/sign-integration-2026-11-11/apk-assets.json`, `apk-packaging.json`, `apk-final.json`.
- `flutter_tts`의 Kotlin Gradle Plugin 호환성 경고는 남았다. 빌드는 성공했으며 이번 범위에서 패키지나 Gradle 설정은 바꾸지 않았다.

## 6. 실제 기기와 사용자 데이터

마지막 ADB 확인까지 연결된 기기가 없어 설치·실행·기기 스크린샷·실제 저장 데이터 비교를 수행하지 않았다.
`adb uninstall`, `pm clear`, 모델 삭제, 저장소 초기화, 기기 설정 변경은 실행하지 않았다.

기기 연결 후 남은 최소 확인:

1. 기존 앱 서명·기록·모델 존재를 확인하고, 검사 통과 APK를 `adb install -r`로만 업데이트한다. 서명이 다르면 삭제하지 말고 중단한다.
2. 간판 → 카페 → 새 사진·관련 단어·회화 → 학습 버튼 → 카페 4단계 레슨을 확인한다.
3. 미니 테스트 1회와 새 8장의 표시를 짧게 확인한다. 기존 완료 기록·모델 보존을 비교한다.
4. 실제 TTS 청취를 확인한다. 통역·서버·전체 앱 회귀 QA는 이번 범위에 포함하지 않는다.

## 7. 시각 검토 자료

- `output/sign-integration-2026-11-11/index.html`: 8장 전후 표, 상세 화면 미리보기, 전체 38개 연결표.
- `new-photos-review.jpg`: 신규 8장의 400×300 및 110×82 비교.
- `thumbnail-square-review.jpg`: 간판 탭과 같은 가운데 채움 방식의 110×110 썸네일 8장. 직접 열어 장면 식별과 핵심 글자 잘림 여부를 확인했다.
- `old-new-photos.jpg`: 이전 원본 사진 자산과 신규 사진 비교. **교체 전 앱은 일부를 그림으로 대체했으므로 앱 전후 스크린샷이 아니다.**
- `widget-cafe-detail-top.png`, `widget-cafe-detail-dialogue.png`: 실제 GanpanApp 컴포넌트·폰트로 렌더한 384×832 위젯 미리보기. **실기기 캡처가 아니다.** 렌더한 후 직접 열어 검토했다.
- `content-links.json`: 38개 카드 ID·사진·단어·회화 ID 대조표. 실제 공통 데이터의 일치는 자동 테스트에서 검증했다.
- 원본·시각 자료·로그는 큰 파일의 중복 커밋을 피하기 위해 기존 gitignore 영역에 보존한다.

## 8. 변경 파일과 Git

이미지·데이터·최적화:

- `flutter_app/assets/photos/sign-*-v2.jpg` 8개
- `flutter_app/lib/data/refreshed_sign_photos.dart`, `sign_curriculum.dart`
- `flutter_app/tool/manage_ai_card_photos.py`: 기존 JPEG 최적화 재사용 및 원본을 보존하는 교체 모드
- `flutter_app/docs/SIGN_PHOTO_REFRESH_2026-11-11.json`, `CARD_PHOTO_STATUS.json`, `AI_CARD_PHOTO_REPORT.md`
- `docs/SIGN_CURRICULUM.md`

조회·표시·검증:

- `flutter_app/lib/reading/integrated_cards.dart`
- `flutter_app/lib/reference/reference_catalog.dart`, `reference_integrated_card.dart`
- `flutter_app/test/sign_browse_integration_test.dart`, `sign_curriculum_test.dart`, `card_photos_test.dart`
- 이 보고서 `docs/SIGN_TAB_INTEGRATION_2026-11-11.md`

로컬 커밋:

- 이미지 8장과 공유 매핑: `ad7773c`
- 간판 탭 통합 및 관련 테스트: `a75e906`
- 이 보고서와 추가 썸네일 검수 기록은 후속 문서 커밋으로 저장한다. 자기 커밋 해시는 본문에 삽입하지 않는다.

기존 미커밋 파일 4개는 작업 시작 시 SHA-256과 일치하며 스테이징하지 않았다.

- `docs/ANDROID_DEVICE_TEST.md`
- `flutter_app/README.md`
- `flutter_app/test/path_ui_test.dart`
- `flutter_app/test/unified_ui_test.dart`

기존 `.agents/`, `QA 결과/`, `tts-lab/`, 디자인·QA 메모, `check_apk_assets.py`·`test_apk_assets.py` 등 untracked 자료도 보존하고 커밋하지 않았다. 검사에 재사용한 `check_apk_assets.py`는 이번에 새로 만든 파일이 아니다.
원격 push·배포·브랜치 변경·reset·clean·stash·rebase·force push는 하지 않았다.
