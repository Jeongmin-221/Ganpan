# HY-C model delivery: Google Play on-demand AI pack

Traversation installs without the 1.13 GB translation model. The model is
downloaded only when the user opens the translator and taps **Download**.
Learning, vocabulary, cards, tests, collection, TTS, SOS and the UI language
never depend on it.

## Layers

```
HyCTranslationEngine          (unchanged: only calls HyModelAccess.verifiedPath)
  └─ HyModelManager           lib/translation/hy_model_manager.dart
       ├─ LocalHyModelProvider   existing private file + SAF import (dev / current users)
       └─ PlayHyModelProvider    Play AI pack `hy_mt2_translation` (release on Play)
```

- **Selection, re-checked on every visit:** an existing verified local model
  always wins (no re-download, nothing deleted); otherwise the Play AI pack
  when this install can use it; otherwise the local import flow.
- **States:** checking, notInstalled, preparing, downloading, waitingForWifi,
  requiresConfirmation, installing, ready, failed, canceled, unsupported.
- The engine never runs before `ready`: `verifiedPath()` throws `modelMissing`
  and the translator keeps input disabled.
- A missing or changed file turns the state back into `notInstalled`.
- Each engine owns its manager. Re-entering the screen re-reads the real Play
  state; Play's `fetch()` joins a running download instead of starting another.

## Android

| Piece | File |
|---|---|
| AI pack module (on-demand, model only) | `android/hy_mt2_translation/build.gradle.kts` |
| Pack included in settings | `android/settings.gradle.kts` |
| Library `com.google.android.play:ai-delivery:0.2.0-beta01`; pack added to the bundle only when the model file is prepared | `android/app/build.gradle.kts` |
| Play bridge (`traversation/hy_ai_pack` + events) | `android/app/src/main/kotlin/com/ganpan/ganpan/HyAiPackBridge.kt` |
| Shared size + SHA-256 check (local and pack) | `HyModelFile.kt` |

- AGP 9.1.0 (needs ≥ 8.8), minSdk 26, applicationId `com.ganpan.ganpan`
  unchanged. Pack size 1.13 GB (limit 1.5 GB per pack, 4 GB per app).
- Pack files are read in place (`getPackLocation(...).assetsPath()/models/…`),
  never copied or modified; the location is looked up on every call.
- Play's consent dialog (`showConfirmationDialog`) needs an
  `ActivityResultLauncher`; a small `ActivityResultRegistry` in the bridge
  provides one without changing `FlutterActivity`.
- Not in Flutter assets, not in Git: the pack asset folder is git-ignored.

## Building the AAB

```powershell
# 1. Link the existing verified model into the pack (hard link, no copy).
powershell -File tool/prepare_ai_pack.ps1 -Source <path to Hy-MT2-1.8B-Q4_K_M.gguf>
# 2. Build from the ASCII path (the Korean path drops assets).
flutter build appbundle --release --target-platform android-arm64
# Remove the link again if wanted (the source file is untouched):
powershell -File tool/prepare_ai_pack.ps1 -Remove
```

APK builds (`flutter build apk`) never contain the pack. Release signing still
uses the debug key (`android/app/build.gradle.kts`); a Play upload needs the
real upload key first.

`ai-delivery` brings `asset-delivery` → `androidx.work:work-runtime`, whose
manifest registers `androidx.work.WorkManagerInitializer` with
`androidx.startup`. That class must be in the APK's dex or the app crashes
before Flutter starts. On 2026-11-11 an incremental debug build reused stale
merged dex and shipped exactly that (see
`docs/DEVICE_QA_SIGN_CURRICULUM_2026-11-11.md` in the repository root). The
dependency setup is correct; check every APK before installing it:

```
python tool/check_apk_assets.py <apk>      # Flutter assets
python tool/check_apk_packaging.py <apk>   # manifest classes exist in dex
```

If the packaging check fails, rebuild that output (`flutter clean` or remove
`build/app`) and check again; do not install the failing APK.

## Verification status

Verified here: Dart analysis, unit/widget tests with fake providers
(`test/hy_model_manager_test.dart`), debug APK build and asset check, release
AAB build with the pack.

**Not verified here (needs Play):** real Play download, progress events,
Wi-Fi wait and the consent dialog, pack location after install/update, and
error codes from Play. Use an **internal testing track** or **internal app
sharing**. `bundletool build-apks --local-testing` also works, but it requires
uninstalling the current app first (updates are not supported), which would
delete the app data and the existing model on a test phone. Use a spare
device or account for that.

## Licence

Hy-MT2 is Apache-2.0. Its licence and notice are already bundled
(`assets/licenses/hy-c/`) and shown under Settings → About → licences.
