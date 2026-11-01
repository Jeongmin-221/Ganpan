# Traversation UI refresh · 2026-11-01

Implemented in the existing Flutter app. The five tabs remain Learn / Words /
Home / Signs / Settings. App identity, content IDs and persistence schemas are
unchanged.

- **Design guidance:** used the repository's UI UX Pro Max design-system,
  mobile style, education/travel palette, typography, gesture-alternative and
  Flutter searches. Applied Material 3 tonal surfaces, 4/8dp spacing, 48dp
  controls, semantic labels, visible selection and reduced-motion support.
  Discarded marketing/testimonial layouts and heavy clay shadows because they
  do not fit this app.
- **Palette/type:** ivory `#FBFAF5`, teal `#176B60`, ink `#20352F`, muted
  `#596963`; peach, sky and lilac topic surfaces. Existing bundled Plus Jakarta
  Sans and Noto Sans KR remain; no font downloads or new dependencies.
  Measured contrast: white on teal 6.35:1, muted text on ivory 5.54:1;
  all eight category text/surface pairs exceed 4.5:1.
- **Learn:** swipeable single-topic cards reuse local village art, with map and
  hanok variants. Previous/next buttons remain. Four named learning steps show
  the reading position, without claiming completion.
- **Words:** compact category accordions; inline Korean, meaning and named TTS
  controls. Search, romanization, saved marks and word sheets remain.
- **Home:** actual reading bookmark, actual daily count/goal and review count;
  compact translator, camera and emergency entry points. Removed promotional
  copy and the oversized tool layout.
- **Signs:** three-column photo thumbnails use the existing AI example assets;
  Korean and short meanings distinguish shared photos. Detail shows the full
  source photo and retains save, TTS and contextual lesson entry.
- **Settings:** grouped controls share the palette. Existing tester auth is
  reachable in a subdued developer group under the existing Android debug and
  server-configuration conditions; token handling is unchanged.
- **Shared components:** Theme and reference widgets share color tokens.
  Surfaces use Material ink feedback. A single SOS button component serves
  main headers, word sheets and preserved detail app bars; navigation and phone
  confirmation still use the existing emergency route.

## Quick development checks

- `flutter analyze --no-pub`: no issues.
- Selected existing reference UI tests (5) and focused refresh tests (3): pass.
  Cover search/marks, settings, camera entry, phone confirmation, carousel and
  resume, photo grid/original/TTS, SOS return, 320dp at 2× text and landscape.
- Localization generation + `flutter gen-l10n` + `tool/check_localization.py`:
  965 keys in six locales, zero errors/fallbacks. Four Python resource tests pass.
- One local visual review sheet: `build/ui-refresh-preview.png` (ignored output).

The installed Flutter analyzer miscounts non-ASCII path bytes in its LSP request.
The required command passed through a temporary ASCII junction to this same
checkout; no project copy, worktree or SDK change was made.

Camera recognition was already a coming-soon screen; its existing sign and
translator entry points remain. No server/token fix, server translation test,
device/ADB validation, Playwright, full locale tour or full QA was performed.
TTS verification uses the mocked plugin channel, not audible device playback.

For review: start at Home, then swipe Learn, expand Words, and open a photo in
Signs. Check SOS from a lesson or sign detail and return to the same screen.
