# Ganpan Phase 1–3 작업 계획

기준 HEAD: e255e4949396234d685209c6072dcfc545e2a411 / main / clean working tree.
원본 PRD/SRS 및 design/ 전체는 수정하지 않는다. 사용자 승인 범위는 Phase 1–3 전체이며 유료 서비스·키 발급·원격 push는 제외.

## 조사 및 결정 (구현 전)
- v1.1 우선, 이번 지시의 5초 Undo가 본문 일부 3초보다 우선.
- 사진 기반 학습 메인, 26개 여행 단어는 별도 보조 화면.
- 기존 atlas(1536×1024, 3×2)를 512px JPEG 6개로 분할. 신규 외부 사진 없음. AI 예시 표시. 10개 학습 문구 모두 원본에서 확인.
- 사진 10카드 / Cafe, Food, Shopping, Convenience, Transport 및 첫날 통합 덱. 기존 웹 문맥·뜻·예문 재사용.
- 네이티브 Flutter. ChangeNotifier/SharedPreferences 재사용, 새 상태관리 의존성 추가하지 않음.
- 학습 카드 데이터에 사진·문맥을 추가하고 여행 단어와 공통 컴포넌트 사용.
- v1 저장 키를 보존하고 v2로 복사 이전. 손상 v2는 자동 덮어쓰기 금지, 복구 안내. 저장 작업 직렬화.
- 자기평가와 퀴즈 분리. 퀴즈 오답은 복습 요청, 재도전 정답은 복습 예약으로 전환하되 영구 암기 완료로 처리하지 않음.
- 오른쪽: 1/3/7/14/30일 복습 예약, 왼쪽: 10분 또는 다음 실행 중 먼저 도래 시 복습; 다음 성공은 1일 단계. 예약과 복습 완료 이력은 별개 필드.
- 로컬 날짜 기준 활동 집계. 서버 시간 보정·계정·관리 CMS는 이번 요청 범위 밖이며 보고서에 남김.
- 세션·퀴즈 순서/응답/위치 저장, 완료 세션 이어하기 제외. 5초 Undo를 재시작 후 부활시키지 않음.
- Phase 1: 홈/덱/사진/드래그/버튼/Undo, 기본 테스트 후 커밋.
- Phase 2: 상태/이전/세션/복습/퀴즈/진도, 기존 12개 테스트 보존·추가 후 커밋.
- Phase 3: 설정/음성/백그라운드/모바일 UI/구조, 분석·테스트·Android 빌드 및 가능한 실행 후 커밋.
- 최종 QA: 통합 시나리오·최종 debug APK·문서·검증 범위·남은 제약 기록. 실제 기기 미연결 시 NOT TESTED.

## 자산 부족
실제 촬영·권리 검수된 사진, 숙박/관광 간판 사진, 사진별 정밀 표적 영역 및 원어민 2인 콘텐츠 검수는 없음. 기존 AI 예시 6장으로 학습을 구성하며 실사진으로 표현하지 않음.

## Phase 2 checkpoint
- v2 migration preserves v1 and blocks writes on corrupted storage. Explicit reset preserves a recovery copy.
- Photo and travel cards share the lesson component. Sessions and quiz choices/answers persist.
- Self-assessment: marked-known; review-needed; next-date schedule; review completion history. Unlearned is absence of a record. Correct quiz retry schedules review without setting known.
- Review intervals 1/3/7/14/30 days; failed cards 10 minutes or next launch. Review filters and preview, learned-card photo quizzes, real activity totals.
- Static analysis clean; 26 tests passed (original 12 behavioral cases retained, adapted for asynchronous persistent sessions).

## Phase 3 checkpoint
- Settings: Korean TTS speed, romanization, daily goal, interest ordering, reduced motion, confirmed reset with recovery backup, app info.
- Shared voice service with same-text play/stop, pending request cancellation, language/error handling, and app lifecycle shutdown.
- Speech practice includes sign and travel examples and a shortcut from the learning card. Translation is separated into Settings as future functionality.
- main.dart now contains app bootstrap; screens/widgets/models/data/theme are split. MaterialApp does not rebuild for every learning mark.
- Photo fit contains the full sign rather than cropping away target text. Category strip adapts to enlarged text; header overflow fixed.
- 37 automated tests passed; analyze clean. Android debug and web builds succeeded before final UI QA adjustments; final artifacts rebuilt during final QA. Android device and AVD inventories empty: actual Android execution/TTS/STT/dialer NOT TESTED.

## Final QA
- 4db0aa3: final navigation/Undo timing regression fixes.
- 40 automated tests passed; flutter analyze reports no issues.
- Final Android debug APK and JavaScript web builds succeeded. Check BUILD.json for APK SHA-256 and size.
- Web execution verified: Cafe deck, reveal, judgments, reload/resume, completion, review scheduling, quiz wrong/correct/retry, progress totals, and setting persistence.
- This browser has no Korean TTS voice: missing-voice message verified; audible playback NOT TESTED. Actual Android execution, microphone recognition/OS denial, dialer and iOS remain NOT TESTED.
- Original design/HTML/DOCX files unchanged, legacy data keys retained, no remote push.
