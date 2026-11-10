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
Final totals and validation results will be appended after production.
