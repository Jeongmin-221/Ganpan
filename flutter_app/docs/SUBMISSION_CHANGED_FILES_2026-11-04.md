# 실제 변경 파일 — 2026-11-04

이번 통합 커밋의 코드·데이터·에셋·테스트 목록이다. 원래 작업 중이던 통역 화면/그에 연결된 테스트 및 AI 번역 표기 리소스는 현재 UI와 이번 출처·반응형 수정의 의존 관계를 확인하여 함께 유지했다. 기존 README 세 파일과 다른 untracked 프로젝트/자료는 커밋에서 제외했다. APK, GGUF, 비공개 로그와 장치 데이터도 포함하지 않았다.

## 앱 코드 및 생성 현지화

- `flutter_app/lib/data/expanded_content.dart`
- `flutter_app/lib/data/expanded_dialogues.dart`
- `flutter_app/lib/data/signs.dart`
- `flutter_app/lib/data/travel_catalog.dart`
- `flutter_app/lib/l10n/app_en.arb`
- `flutter_app/lib/l10n/app_ja.arb`
- `flutter_app/lib/l10n/app_ja_JP.arb`
- `flutter_app/lib/l10n/app_ko.arb`
- `flutter_app/lib/l10n/app_ko_KR.arb`
- `flutter_app/lib/l10n/app_zh.arb`
- `flutter_app/lib/l10n/app_zh_Hans.arb`
- `flutter_app/lib/l10n/app_zh_Hans_CN.arb`
- `flutter_app/lib/l10n/app_zh_Hant.arb`
- `flutter_app/lib/l10n/app_zh_Hant_HK.arb`
- `flutter_app/lib/l10n/app_zh_Hant_TW.arb`
- `flutter_app/lib/l10n/content_catalog.dart`
- `flutter_app/lib/l10n/generated/app_localizations.dart`
- `flutter_app/lib/l10n/generated/app_localizations_en.dart`
- `flutter_app/lib/l10n/generated/app_localizations_ja.dart`
- `flutter_app/lib/l10n/generated/app_localizations_ko.dart`
- `flutter_app/lib/l10n/generated/app_localizations_zh.dart`
- `flutter_app/lib/l10n/message_catalog.dart`
- `flutter_app/lib/l10n/ui_messages.dart`
- `flutter_app/lib/reading/reading_position.dart`
- `flutter_app/lib/reference/reference_catalog.dart`
- `flutter_app/lib/reference/reference_home.dart`
- `flutter_app/lib/reference/reference_lesson.dart`
- `flutter_app/lib/reference/reference_saved.dart`
- `flutter_app/lib/reference/reference_settings.dart`
- `flutter_app/lib/reference/reference_tools.dart`
- `flutter_app/lib/reference/reference_widgets.dart`
- `flutter_app/lib/screens/category_pages.dart`
- `flutter_app/lib/screens/interpreter_page.dart`
- `flutter_app/lib/screens/privacy_about_page.dart`
- `flutter_app/lib/screens/travel_practice_page.dart`
- `flutter_app/lib/screens/travel_vocabulary_page.dart`
- `flutter_app/lib/translation/conversation_controller.dart`
- `flutter_app/lib/travel/travel_store.dart`
- `flutter_app/lib/widgets/sign_photo.dart`
- `flutter_app/lib/widgets/translation_credit.dart`
- `flutter_app/lib/widgets/translation_mode_bar.dart`

## 에셋

- `flutter_app/assets/signs/expanded/admission-ticket.svg`
- `flutter_app/assets/signs/expanded/boarding.svg`
- `flutter_app/assets/signs/expanded/breakfast.svg`
- `flutter_app/assets/signs/expanded/bus-stop.svg`
- `flutter_app/assets/signs/expanded/cafe.svg`
- `flutter_app/assets/signs/expanded/card-payment.svg`
- `flutter_app/assets/signs/expanded/card-top-up.svg`
- `flutter_app/assets/signs/expanded/cashier.svg`
- `flutter_app/assets/signs/expanded/check-in.svg`
- `flutter_app/assets/signs/expanded/check-out.svg`
- `flutter_app/assets/signs/expanded/closed.svg`
- `flutter_app/assets/signs/expanded/construction.svg`
- `flutter_app/assets/signs/expanded/crosswalk.svg`
- `flutter_app/assets/signs/expanded/decaf.svg`
- `flutter_app/assets/signs/expanded/dine-in.svg`
- `flutter_app/assets/signs/expanded/discount.svg`
- `flutter_app/assets/signs/expanded/elevator.svg`
- `flutter_app/assets/signs/expanded/emergency-exit.svg`
- `flutter_app/assets/signs/expanded/emergency-stairs.svg`
- `flutter_app/assets/signs/expanded/entrance.svg`
- `flutter_app/assets/signs/expanded/exchange.svg`
- `flutter_app/assets/signs/expanded/exhibition.svg`
- `flutter_app/assets/signs/expanded/front-desk.svg`
- `flutter_app/assets/signs/expanded/guest-room.svg`
- `flutter_app/assets/signs/expanded/hospital.svg`
- `flutter_app/assets/signs/expanded/hotel.svg`
- `flutter_app/assets/signs/expanded/information.svg`
- `flutter_app/assets/signs/expanded/lost-property.svg`
- `flutter_app/assets/signs/expanded/men.svg`
- `flutter_app/assets/signs/expanded/museum.svg`
- `flutter_app/assets/signs/expanded/no-photos.svg`
- `flutter_app/assets/signs/expanded/no-smoking.svg`
- `flutter_app/assets/signs/expanded/non-smoking-room.svg`
- `flutter_app/assets/signs/expanded/occupied.svg`
- `flutter_app/assets/signs/expanded/opening-hours.svg`
- `flutter_app/assets/signs/expanded/order-counter.svg`
- `flutter_app/assets/signs/expanded/order.svg`
- `flutter_app/assets/signs/expanded/park.svg`
- `flutter_app/assets/signs/expanded/photos-allowed.svg`
- `flutter_app/assets/signs/expanded/pickup.svg`
- `flutter_app/assets/signs/expanded/platform.svg`
- `flutter_app/assets/signs/expanded/police-station.svg`
- `flutter_app/assets/signs/expanded/refund.svg`
- `flutter_app/assets/signs/expanded/restaurant.svg`
- `flutter_app/assets/signs/expanded/restroom.svg`
- `flutter_app/assets/signs/expanded/self-service.svg`
- `flutter_app/assets/signs/expanded/snack-shop.svg`
- `flutter_app/assets/signs/expanded/subway.svg`
- `flutter_app/assets/signs/expanded/takeout.svg`
- `flutter_app/assets/signs/expanded/tax-free.svg`
- `flutter_app/assets/signs/expanded/taxi-stand.svg`
- `flutter_app/assets/signs/expanded/this-way.svg`
- `flutter_app/assets/signs/expanded/ticket-office.svg`
- `flutter_app/assets/signs/expanded/tourist-information.svg`
- `flutter_app/assets/signs/expanded/transfer.svg`
- `flutter_app/assets/signs/expanded/underpass.svg`
- `flutter_app/assets/signs/expanded/wifi.svg`
- `flutter_app/assets/signs/expanded/women.svg`

## 테스트

- `flutter_app/test/category_navigation_test.dart`
- `flutter_app/test/content_stabilization_test.dart`
- `flutter_app/test/d13_translation_test.dart`
- `flutter_app/test/fixtures/legacy_content_snapshot.json`
- `flutter_app/test/hy_c_integration_test.dart`
- `flutter_app/test/localization_test.dart`
- `flutter_app/test/main_tabs_redesign_test.dart`
- `flutter_app/test/mobile_test.dart`
- `flutter_app/test/native_ui_test.dart`
- `flutter_app/test/navigation_settings_ui_test.dart`
- `flutter_app/test/p3_copy_stabilization_test.dart`
- `flutter_app/test/reference_learning_controls_test.dart`
- `flutter_app/test/reference_localization_test.dart`
- `flutter_app/test/reference_mobile_layout_test.dart`
- `flutter_app/test/reference_ui_test.dart`
- `flutter_app/test/six_locales_test.dart`
- `flutter_app/test/submission_content_test.dart`
- `flutter_app/test/submission_ui_test.dart`
- `flutter_app/test/support/travel_navigation.dart`
- `flutter_app/test/travel_catalog_test.dart`
- `flutter_app/test/travel_store_test.dart`
- `flutter_app/test/tts_integration_test.dart`
- `flutter_app/test/unified_ui_test.dart`
- `flutter_app/test/widget_test.dart`

## 콘텐츠 원본 및 생성 도구

- `flutter_app/tool/conversation_messages.tsv`
- `flutter_app/tool/expanded_content_localization.json`
- `flutter_app/tool/expanded_dialogues.json`
- `flutter_app/tool/expanded_sign_assets.json`
- `flutter_app/tool/expanded_signs.tsv`
- `flutter_app/tool/expanded_vocabulary.tsv`
- `flutter_app/tool/generate_expanded_content.py`
- `flutter_app/tool/generate_localization.py`
- `flutter_app/tool/localization_generation_report.json`
- `flutter_app/tool/submission_messages.tsv`
- `flutter_app/tool/submission_preview_test.dart`
- `flutter_app/tool/traditional_zh.tsv`

## 검증 문서

- `flutter_app/docs/SUBMISSION_READINESS_2026-11-04.md`
- `flutter_app/docs/SUBMISSION_TEST_FAILURES_2026-11-04.md`
- `flutter_app/docs/SUBMISSION_VALIDATION_2026-11-04.json`

## 패키지 설정

- `flutter_app/pubspec.yaml`

이 목록 자체: `flutter_app/docs/SUBMISSION_CHANGED_FILES_2026-11-04.md`.
