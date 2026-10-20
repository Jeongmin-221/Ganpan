# 대화 통역기 화면 기록

- before-web.png: 개편 전 실제 Web 통역 폼. 2026-10-21에 기존 실행 탭에서 캡처.
- widget-en-mock.png, widget-zh-mock.png, widget-ja-mock.png, widget-ko-mock.png: 390×844 Flutter 위젯 렌더러, 2배 픽셀 PNG. 테스트 대역의 Hello ↔ 안녕하세요 두 발화를 사용한 디자인 검토용 캡처. 실제 Android 번역/STT/TTS 동작 증거가 아님.
- web-en.png, web-zh.png, web-ja.png, web-ko.png, web-keyboard-ko.png: 사용자가 직접 연 Chrome의 실제 Web 화면. 번역 미지원 상태이며 번역 결과를 생성하지 않음.
- 초기 IAB 오류 페이지 접근은 차단되어 우회하지 않았음. 이후 사용자가 Chrome에서 앱을 열었다고 알려 준 뒤 해당 사용자 탭에서 검증을 재개함.
- HTML은 실제 브라우저 상호작용을 확인했으나 캡처 API 시간 초과로 이미지가 없음.

캡처 폰트는 Windows에 설치된 글꼴을 테스트에서만 로딩한다. 실제 앱의 디자인 시스템이나 폰트를 변경하지 않는다. 파일 형태와 원본 화면 크기가 달라 개편 전후의 동일 기기 픽셀 비교 자료로 취급하지 않는다.
