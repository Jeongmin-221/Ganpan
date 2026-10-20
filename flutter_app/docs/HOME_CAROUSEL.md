# Home Today’s Lesson carousel · 2026-10-20

## 변경 범위

홈 대표 학습 카드만 변경. 기존 기획서·웹 프로토타입·학습 상태·저장·학습 스와이프는 수정하지 않았습니다. Android APK 빌드 없음. 웹 실행 확인을 위한 JavaScript 웹 빌드만 수행했습니다.

- 기존 `signDecks`에서 대표 사진이 겹치지 않는 덱을 순서대로 선택합니다. 첫날 통합 덱과 Cafe는 대표 사진이 같아 한 번만 표시되며, 현재 총 5페이지입니다. 별도의 중복 콘텐츠를 만들지 않았습니다.
- 사진은 홈 대표 카드에 한해 `BoxFit.cover` / top-center. 비율을 유지하면서 크롭하고, 22px 둥근 카드로 클리핑합니다. 다른 `SignPhoto` 사용처의 기본 contain은 그대로입니다.
- 홈 대표 카드만 좌우 8px, 나머지 홈 구성과 다른 탭은 기존 20px 여백 유지.
- 사진·네이비 설명 패널·버튼이 하나의 PageView 페이지로 이동. 덱 이름/설명/카드 수/예상 시간은 기존 데이터에서 계산합니다. Start learning은 현재 덱의 카드와 이름을 기존 PhotoLesson에 전달합니다.
- 수동·유한 PageView. 자동 재생/무한 반복 없음. 페이지 컨트롤러 수명 정리, 현재 페이지 인디케이터, 1페이지이면 인디케이터 생략.
- 카드 높이는 가장 긴 덱의 텍스트와 시스템 글꼴 배율로 계산하여 잘림을 방지합니다.

## 검증

- `flutter analyze`: No issues found.
- `flutter test`: 47개 PASS. 기존 40개와 신규 7개. 기존 홈 테스트의 세로 Scrollable을 명시하여 가로 PageView와 구분했습니다.
- 신규 테스트: cover/가로폭/clip, 사진·설명·Start target/indicator 동기화, 고유 사진·페이지 경계·자동 전환 없음, 1/0페이지, 320/390/428px 및 1/1.5/2배 글꼴, 실제 홈에서 선택 덱 진입과 학습 화면 contain 보존, 빠른 가로 fling/세로 스크롤 독립성.
- `flutter build web`: JavaScript 빌드 성공. 기존 flutter_tts Wasm 호환 경고는 동일하며 Wasm을 빌드하지 않았습니다.
- localhost:5180 실제 웹 화면에서 cover 이미지 전체 폭, 네이비 패널·인디케이터, 가로 이동 후 약국 사진/설명 일치, 해당 버튼에서 약국 2-card 학습 진입 확인. 학습 화면은 기존 contain 유지 확인.
- 이미지 오류의 한글 대체 UI는 공통 SignPhoto의 기존 처리와 테스트를 유지합니다. 로컬 512px JPEG와 cacheWidth 768, PageView.builder 지연 생성 사용. 실제 Android 프레임/메모리 프로파일링은 NOT TESTED입니다.
- Android 기기 터치 검증은 NOT TESTED. 터치 제스처는 Flutter 위젯 테스트, 실제 실행은 브라우저 가로 스크롤 입력으로 확인했습니다.
- 기존 APK SHA-256: `8cda639b651ece95bca7979b070e516709c008e8ecf5aca76fffe7be1e2c4028` 유지. 이번 UI 변경이 기존 APK에 포함되었다고 주장하지 않습니다.

## 파일

- lib/widgets/lesson_carousel.dart: 홈 전용 캐러셀.
- lib/screens/sign_home.dart: 기존 대표 카드 교체, 기존 다른 구성의 여백 유지.
- lib/widgets/sign_photo.dart: fit/alignment 옵션 추가 (기본값 변경 없음).
- test/lesson_carousel_test.dart: 새 검증 7개.
- test/mobile_test.dart: 기존 테스트의 세로 스크롤 대상 명시.
- 본 기록과 실행 스크린샷.
