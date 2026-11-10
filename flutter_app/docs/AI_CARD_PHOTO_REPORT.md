# Traversation AI learning image production

Date: 2026-11-10 (Asia/Seoul). Tool: Codex built-in `image_gen.imagegen`.
No image search, external API key or paid third-party generation service is used.
Full prompts, source hashes, review results, shared cards and image sizes are in
`AI_CARD_PHOTO_BATCHES.json`; per-card application is in `CARD_PHOTO_STATUS.json`.

## Pilot batch 01

Five unique images: 운영 시간, 약국, 촬영 금지, 입구, 호텔. Parking and subway
already have real photographs and were deliberately preserved. These choices
cover sightseeing, shopping/directions and accommodation, including indoor,
outdoor, daytime and blue-hour scenes.

All five source images and optimized JPEGs were visually inspected. Core Hangul
is spelled correctly, scenes agree with the cards, materials and lighting appear
photographic, and 110×82 previews remain recognizable. The cafe hours notice,
pharmacy storefront, museum doorway, community building entrance and hotel
provide different settings. No composited text correction was necessary.
800×600 JPEG files are approximately 106–130 KiB; the entrance image exceeds the
120 KB preference to retain lettering and masonry detail, below the 200 KiB cap.
The five files directly serve six card rows because pharmacy is shared.

## Provenance and original files

Generated scenes are fictional educational examples. App captions say
**AI 생성 학습 이미지**, and the system licence registry separately identifies
the generation tool. They receive no CC licence or real photographer credit.
The existing 18 real photographs, their metadata and 27 card rows are preserved.

[OpenAI Terms of Use](https://openai.com/policies/row-terms-of-use/) were opened
and checked on 2026-11-10. The Content section assigns output rights between
the user and OpenAI to the user to the extent permitted by law; the terms also
require respecting third-party rights, reviewing accuracy and not representing
AI output as human-generated. This records provenance, not a new CC licence.

Original PNGs are copied to repository-local
`output/imagegen/traversation/originals/` (gitignored to avoid committing large
sources); the original tool outputs also remain under Codex generated_images.
Their SHA-256 and local relative paths are tracked in the batch ledger.
Only optimized JPEGs under `assets/photos/` are Flutter assets. Local review
sheets under `output/imagegen/traversation/` show 400×300 and 110×82 versions.

## Checkpoints and verification

Each reviewed batch is imported without overwriting files. The import tool
refuses existing target images; it persists metadata after each successful
image, preserves full prompts, and uses existing card IDs and image lookup.
No learning content, progress storage, quizzes, collection, TTS or translation
logic is changed. Existing unrelated dirty files are excluded from commits.
Completed totals and validation results follow below.

## Completed production and review

| Item | Result |
|---|---|
| Existing real photographs / covered card rows | 18 / 27 (22 direct, 5 linked) |
| New AI images / covered card rows | 80 / 88 |
| Total bundled images / covered card rows | 98 / 115 |
| Missing cards or images | None |
| Generation service failures / usage-limit failures | 0 / 0 |
| Quality retries | 1, airport travel scene |
| Core Korean spelling and scene review | 80/80 source and optimized images reviewed |
| Mobile JPEGs | 800×600, 4:3, all decodable |
| New AI JPEG bytes | 9,632,377 (9.19 MiB) |
| All 98 photo asset bytes | 11,175,131 (10.66 MiB) |
| AI JPEG minimum / average / maximum | 108,952 / 120,404 / 188,641 bytes |
| Within the 120 KiB preference | 70/80; remaining 10 retain texture and lettering, all <200 KiB |
| Original PNGs | 80 × 1448×1086, 202,128,656 bytes (192.76 MiB), outside Flutter assets |

The first airport image already showed an airport terminal and faced the
camera, so it was rejected for context and pose. A second image shows a traveler
asking a driver at an ordinary city airport-bus stop. The rejected source,
original prompt and reason are preserved under that image's `rejectedAttempts`
record. This was a quality retry, not a generation-service failure. No Korean
text correction or synthetic text overlay was needed. No unchecked image was
marked reviewed. Small thumbnails identify the scene; long dialogue text is
intended to be read in the larger lesson image and the existing lesson text.

All 18 original photo hashes and all 27 real-photo card records (including
credits/licences/source URLs) match commit `3da9183`. The original real-photo
manifest entries are unchanged. Generated-image files and source PNG hashes are
recorded individually; all 80 optimized hashes are different. Shared signs use
the same asset across their category rows. New photo provenance is separate
from Creative Commons credits. Card IDs, authored Korean, progress storage,
test logic, collection data, TTS and translation code are unchanged.

## Automated validation

- `flutter test --no-pub test/card_photos_test.dart test/integrated_learning_test.dart test/lesson_collection_test.dart --reporter expanded`: **23 tests passed**.
- Coverage includes all 115 current card IDs and Korean text, 80 image hashes,
  file decoding and 4:3 size, asset registration, distinct real/AI provenance,
  original-photo preservation, and the three-column grid → lesson path for a
  real photo plus AI sign, vocabulary and dialogue cards. AI badges and the
  exact lesson caption are asserted.
- `flutter analyze --no-pub lib/data/card_photo.dart lib/data/card_photos.dart lib/data/ai_card_photos.dart lib/reference/reference_lesson_grid.dart test/card_photos_test.dart`: **No issues found**.
- Original PNG existence and SHA-256: **80/80 verified**. These local sources
  are intentionally gitignored; keep the output directory when moving work.
- `git diff --check`: passed.

The initial analysis in the Korean directory failed inside the SDK analysis
server with an LSP JSON `FormatException`. Analysis passed through an ASCII
alias. Final tests and the Android build use the existing, documented same-drive
junction `C:\Users\aruuu\.codex\tools\ganpan-travel-workspace\flutter_app`;
no separate checkout, SDK update or build-setting change was made.

The debug APK is built with the documented path workaround and
`--android-project-arg=hyAiPack=false`; the existing Google Play on-demand model
module and the existing local 1.13 GB model remain unchanged. Build output may
show the existing `flutter_tts` Kotlin Gradle Plugin migration warning.

## Final APK audit

The rebuilt debug APK passes the existing `tool/check_apk_assets.py` audit:
**222 expected assets, zero missing**. An additional ZIP audit verified exact
SHA-256 matches for all **98** images (18 real + 80 AI), all 800×600 and 4:3.
No source PNGs, image-generation output directory, or `.gguf` model is bundled.
The full machine-readable result is `AI_CARD_PHOTO_VALIDATION.json`.

- Artifact: `flutter_app/build/app/outputs/flutter-apk/app-debug.apk`
- Bytes: **155,334,719** (debug, arm64; not production signed)
- SHA-256: `39335651d76218c966686e8af0820fda9067fe2d1b880a7e9fa607cd201f58bf`
- Device installation/execution: **not performed**; validation covers the APK
  contents and scoped Flutter tests.

Two builds were required. The first command reported success but the ZIP audit
found only the 80 new images, with existing assets and manifests missing. The
SDK's stale-output cleanup compares path strings; switching between the Korean
path and its ASCII junction can refer to the same files using different names.
Rebuilding from the same documented ASCII junction restored all required
assets, and the second artifact passed. No SDK or app build files were changed.
Continue using the same ASCII junction and always run the APK asset audit after
switching build paths; a successful build command alone is insufficient.

The new images contribute **9,632,377 bytes (9.19 MiB)** of APK payload. Compared
with the preserved pre-change debug APK, compressed ZIP entry data grew by
**9,640,215 bytes** (including the updated code and asset manifest). The actual
incremental APK file grew only **15,295 bytes** (155,319,424 → 155,334,719), because
non-entry regions/free gaps in the reused ZIP layout shrank by 9,624,920 bytes.
This small net file change is not the cost of the images; a fresh archive can
have different packing. The old APK and its hash are preserved locally under
`output/imagegen/traversation/apk-before-images.*` for comparison.

## Local image checkpoints

The following 16 image commits each preserve five reviewed images; no remote
push or destructive Git command was used. The completion verification/docs
commit follows these checkpoints and can be found with `git log -1`.

| Batch | Commit |
|---|---|
| 01 pilot | `e75a406` |
| 02 | `d21942d` |
| 03 | `c5f2ec9` |
| 04 | `2fe1b78` |
| 05 | `6cb934f` |
| 06 | `fed2fa2` |
| 07 | `4b50b2a` |
| 08 | `252e3f3` |
| 09 | `dbea1e7` |
| 10 | `3b8c08f` |
| 11 | `163a58a` |
| 12 | `c66f5c4` |
| 13 | `28ae998` |
| 14 | `26c441d` |
| 15 | `563de6a` |
| 16 | `b2ee453` |


##2026-11-11: current38-card curriculum refresh

Eight reviewed replacements/improvements were generated with the same built-in tool,
then encoded using `manage_ai_card_photos.py --replacements` (800×600JPEG,4:3).
The six temporary practice illustrations (snack bar,self-service,cafe,bus stop,
ticket office,hotel elevator) and the two small-letter transit photos(subway,
transfer) now have shared `-v2.jpg` overrides. All original98photo files and
historical115-card metadata remain unchanged. Added JPEG bytes:971,487.

`SIGN_PHOTO_REFRESH_2026-11-11.json` records normalized prompts,original paths,
hashes and source/optimized/thumbnail visual review. Original PNGs remain under
repository-local `output/imagegen/traversation/originals/` and the built-in tool's
original output directory. No Korean text overlay or correction was applied.
These are fictional AI examples,not records of real businesses or stations.

The sign browser and sign detail now use the lesson's curriculum and CardPicture,
including real-photo credit or localized AI-photo captions; related vocabulary,
speakers and conversation translations also come from the lesson's source data.
Current implementation and QA results: `../../docs/SIGN_TAB_INTEGRATION_2026-11-11.md`.
