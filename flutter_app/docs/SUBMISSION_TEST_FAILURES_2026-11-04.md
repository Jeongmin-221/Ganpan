# 기존 Flutter 실패 68건의 원인과 조치 — 2026-11-04

기준: `FULL_QA_UI_UX_2026-11-04.json`의 실제 실패 목록. 첫 예외의 증상(32 index, 13 no-element 등)과 근본 원인을 구분했다. 기존 테스트를 삭제하거나 skip하지 않았다. 현재 화면에서 도달할 수 있는 경로로 바꾸었으며, 과거 학습/퀴즈/복습 기능은 Settings → More practice에서 계속 검증한다.

| 근본 원인 | 건수 |
|---|---:|
| 현재 UI·탐색 계약 | 60 |
| 이미지 표현 계약 | 1 |
| 이전 번역 엔진 계약 | 2 |
| 타이머 생명주기 | 3 |
| 현재 현지화·카피 계약 | 2 |

실제 코드 결함도 별도로 수정했다: 종료 후 남던 음성 deadline, 긴 카테고리 제목/큰 글씨 단계 버튼/볼륨 행 overflow, 단계 전환 후 이전 스크롤 위치 유지, 저장한 번역의 출처 오표시 및 화면 재진입 갱신, 간판 TTS 오류 안내 누락. 이러한 기능 오류는 기대값만 바꿔 통과시키지 않았다.

| 번호 | 기존 실패 사례 | 원인 | 조치 |
|---:|---|---|---|
| 1 | `category_navigation_test.dart` — five tab order and shared categories agree with the same source | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 2 | `category_navigation_test.dart` — vocabulary search stays in category, details play real TTS and save old IDs | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 3 | `category_navigation_test.dart` — sign detail goes to exact sign in step 2 and Back restores detail and list | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 4 | `category_navigation_test.dart` — reading steps are freely selectable and missing photos do not block sentences or dialogue | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 5 | `category_navigation_test.dart` — browsing the new structure preserves settings, stages and saved phrases byte for byte | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 6 | `category_navigation_test.dart` — unsupported Korean audio reports the real service failure | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 7 | `category_navigation_test.dart` — en reading and detail routes fit 320px at 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 8 | `category_navigation_test.dart` — ko-KR reading and detail routes fit 320px at 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 9 | `content_stabilization_test.dart` — D15 collection, quiz, detail and learning keep the same three sign IDs | 이미지 표현 계약 | 실제 공유 SignPhoto와 에셋/의미 라벨, 원본 ID를 확인. 이미지 속 글자를 별도 Text 위젯으로 가정하지 않음. |
| 10 | `category_navigation_test.dart` — zh-CN reading and detail routes fit 320px at 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 11 | `category_navigation_test.dart` — ja-JP reading and detail routes fit 320px at 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 12 | `category_navigation_test.dart` — zh-TW reading and detail routes fit 320px at 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 13 | `category_navigation_test.dart` — zh-HK reading and detail routes fit 320px at 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 14 | `d13_translation_test.dart` — D13 mock contract: corpus reaches ML Kit unchanged and results are not semantically rewritten | 이전 번역 엔진 계약 | 제거된 ML Kit 채널 대신 실제 HY-C 래퍼와 기록용 런타임으로 원문·방향·원시 응답 전달 확인. 모델 품질 판정 아님. |
| 15 | `d13_translation_test.dart` — D13 UI contract: original, raw result, copy, explicit save and direction remain intact | 이전 번역 엔진 계약 | 제거된 ML Kit 채널 대신 실제 HY-C 래퍼와 기록용 런타임으로 원문·방향·원시 응답 전달 확인. 모델 품질 판정 아님. |
| 16 | `localization_test.dart` — en five tabs fit 320 at 2x and preserve records | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 17 | `localization_test.dart` — ko-KR five tabs fit 320 at 2x and preserve records | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 18 | `main_tabs_redesign_test.dart` — carousel swipes and explicit controls select the actual shared category | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 19 | `localization_test.dart` — zh-CN five tabs fit 320 at 2x and preserve records | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 20 | `main_tabs_redesign_test.dart` — accordion opens only one category and word audio and marks use original IDs | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 21 | `localization_test.dart` — ja-JP five tabs fit 320 at 2x and preserve records | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 22 | `main_tabs_redesign_test.dart` — home resumes a real reading position across app restart without fabricating progress | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 23 | `localization_test.dart` — zh-TW five tabs fit 320 at 2x and preserve records | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 24 | `main_tabs_redesign_test.dart` — resuming a sign lesson at offset zero stays at the top instead of jumping to the old anchor | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 25 | `localization_test.dart` — zh-HK five tabs fit 320 at 2x and preserve records | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 26 | `main_tabs_redesign_test.dart` — shared SOS returns to each tab and exact reading/detail route; cancelling never dials | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 27 | `localization_test.dart` — device locale, all six menu choices, override and tab state survive | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 28 | `main_tabs_redesign_test.dart` — en sign grid keeps three columns at 320px and 2x text | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 29 | `localization_test.dart` — changing language mid-stage preserves selected and submitted answers | 타이머 생명주기 | VoiceService 종료 시 실행 중 deadline 취소, 화면 이탈 정리에 새 deadline을 만들지 않음. |
| 30 | `main_tabs_redesign_test.dart` — ko-KR sign grid keeps three columns at 320px and 2x text | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 31 | `main_tabs_redesign_test.dart` — zh-CN sign grid keeps three columns at 320px and 2x text | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 32 | `main_tabs_redesign_test.dart` — ja-JP sign grid keeps three columns at 320px and 2x text | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 33 | `main_tabs_redesign_test.dart` — zh-TW sign grid keeps three columns at 320px and 2x text | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 34 | `main_tabs_redesign_test.dart` — zh-HK sign grid keeps three columns at 320px and 2x text | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 35 | `native_ui_test.dart` — home has five destinations and Learn retains locked stages | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 36 | `native_ui_test.dart` — tab changes retain path scroll and Android Back returns to Home | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 37 | `native_ui_test.dart` — Collection routes to free deck preview and Back keeps selected tab | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 38 | `mobile_test.dart` — home offers resume and restored lesson opens at saved card | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 39 | `native_ui_test.dart` — My opens settings without losing learning data or My selection | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 40 | `native_ui_test.dart` — category search stays selected across tab navigation | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 41 | `mobile_test.dart` — full ten-card lesson completes and returns to root home | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 42 | `native_ui_test.dart` — review completion returns through Collection Review route and keeps saved state | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 43 | `navigation_settings_ui_test.dart` — travel hub opens the existing interpreter; draft and direction survive UI updates | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 44 | `navigation_settings_ui_test.dart` — Home and Collection open the same Review route and return without modifying progress | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 45 | `navigation_settings_ui_test.dart` — My volume and checkpoint controls persist and share the interpreter voice | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 46 | `navigation_settings_ui_test.dart` — en My sections, offline policy, metadata and licenses at 320 and 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 47 | `navigation_settings_ui_test.dart` — ko-KR My sections, offline policy, metadata and licenses at 320 and 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 48 | `navigation_settings_ui_test.dart` — zh-CN My sections, offline policy, metadata and licenses at 320 and 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 49 | `p3_copy_stabilization_test.dart` — D07/D09 home code, full AX name, settings, persistence and narrow fallback | 현재 현지화·카피 계약 | 현재 홈/모델 준비 상태와 실제 ID 기반 현지화 확인. 추가 콘텐츠에 맞는 실제 개수·경로 확인. |
| 50 | `navigation_settings_ui_test.dart` — ja-JP My sections, offline policy, metadata and licenses at 320 and 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 51 | `navigation_settings_ui_test.dart` — zh-TW My sections, offline policy, metadata and licenses at 320 and 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 52 | `navigation_settings_ui_test.dart` — zh-HK My sections, offline policy, metadata and licenses at 320 and 2x | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 53 | `navigation_settings_ui_test.dart` — data reset cancellation preserves user data | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 54 | `navigation_settings_ui_test.dart` — My language setting updates the whole app and persists without leaving My | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 55 | `path_ui_test.dart` — Collection learned photos, words and field filter retain old records at 2x | 타이머 생명주기 | VoiceService 종료 시 실행 중 deadline 취소, 화면 이탈 정리에 새 deadline을 만들지 않음. |
| 56 | `reference_localization_test.dart` — D02 Korean category templates, sign details and translator hints are wired | 현재 현지화·카피 계약 | 현재 홈/모델 준비 상태와 실제 ID 기반 현지화 확인. 추가 콘텐츠에 맞는 실제 개수·경로 확인. |
| 57 | `six_locales_test.dart` — English is the first-run UI even on a Japanese device | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 58 | `six_locales_test.dart` — changing all six languages keeps the exact sign, step, Korean original and saved records | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 59 | `tts_integration_test.dart` — Home playback state and tab navigation stop the shared engine | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 60 | `unified_ui_test.dart` — Home prioritizes learning and keeps compact honest travel tools | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 61 | `unified_ui_test.dart` — Home interpreter keeps keyboard, direction and the existing unsupported-platform message | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 62 | `unified_ui_test.dart` — camera status route returns Home and its browse action opens Signs | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 63 | `unified_ui_test.dart` — emergency flow requires confirmation, cancellation never opens the dialer, failure is honest | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 64 | `unified_ui_test.dart` — Home category shortcut opens its reading lesson immediately | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 65 | `village_ui_test.dart` — reduced motion settles without repeating animation or changing saved data | 타이머 생명주기 | VoiceService 종료 시 실행 중 deadline 취소, 화면 이탈 정리에 새 deadline을 만들지 않음. |
| 66 | `unified_ui_test.dart` — legacy dashboard still continues the saved stage through Settings | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 67 | `widget_test.dart` — speech, emergency and progress screens fit 320px | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
| 68 | `unified_ui_test.dart` — Home scroll survives tab changes and stored learning progress is preserved | 현재 UI·탐색 계약 | 실제 5개 reference 탭, 인라인 설정/단어장, 보존된 More practice 경로, 3단계 학습과 실제 스크롤·TTS·선택 semantics를 사용. |
