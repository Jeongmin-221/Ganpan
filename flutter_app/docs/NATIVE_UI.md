# Native mobile redesign · 2026-10-20

Baseline c00b7f0, clean working tree. Preserve DOCX/design/web prototype and all learning data/model/business logic. No final APK build, no remote push.

Information architecture before implementation:
- Home: small current-lesson thumbnail/progress/resume, 2-column sign deck grid, today's review, travel words.
- Learn: full sign deck grid, saved lessons and quizzes, photo quiz, speech practice, travel words.
- Review: ready/all learned view, category filter, card preview, review and quiz actions.
- My: real learning stats/activity/history plus a separate Settings route.
- Root IndexedStack and PageStorage keys keep tab/filter/scroll state; Android Back from a secondary tab returns to Home, routed screen Back keeps the originating tab.
- Material 3 compact 48px buttons, consistent surface/spacing/typography, SafeArea, no hero banner/carousel or marketing headings.
- Shared sign deck and preview screens retain APIs; card learning keeps all store calls/Undo/timing semantics while improving the immersive presentation.
- Carousel-only implementation/tests are retired by the explicit new request; original learning/data regression cases are retained and navigation assertions adapted.
- Checks: analyze, tests, Android device/AVD availability, web preview screenshots; physical-device limitations reported separately.

Checkpoint 1: native shell/dashboard/exploration/review/My/settings and shared theme. Analyze clean; 46 tests passed (40 existing behavioral cases + 6 native navigation/layout cases). Old carousel's seven tests replaced because that UI was explicitly removed. Learning store, models, content/data and voice business logic unchanged.

Checkpoint 2: immersive lesson/photo reveal/compact fixed judgments/short transition/haptic and contextual microphone route. Completion uses Done and retains the originating tab. Travel list and speech/emergency headings tightened to the same design system. Analyze clean; 49 tests passed including 2x text lesson/Undo and Review completion return. adb devices and avdmanager list avd both empty: Android debug execution NOT TESTED; no APK built.
