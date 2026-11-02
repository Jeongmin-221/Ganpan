# Model Lab validation, 2026-11-02

This directory separates local APK checks from actual approved-device evidence.
The Android results and their limits are described in
[the device report](../../docs/ON_DEVICE_MODEL_RESULTS_2026-11-02.md).

- Flutter3.47.9 / Dart3.13.7; Windows PowerShell; Android Studio JBR.
- Direct `dart analyze --fatal-infos --format machine lib test tool/device_driver.dart`: exit0, no diagnostics.
- Changed-scope safety/bundle/UI tests:12 passed; translation adapter tests:2 passed.
- Android ARM64 debug build passed. `apk-inspection.json` checks ABI, entry sizes/SHA and no model weights.
- `benchmark-apk-inspection.json` / `benchmark-installed-apk-proof.json` identify the common-corpus APK. The final build adds only history cohort guards for device/build/warmScope, with identical native library hashes.
- `installed-apk-proof.json` independently matches the installed Lab base.apk SHA with the inspected local APK.
- `native-dependencies.txt` records actual APK ELF DT_NEEDED. llama/ggml/mtmd12,863,440B and sherpa/ORT27,176,792B are uncompressed native entry sums.
- `sherpa-runtime-manifest.json` pins Pub package/archive and actual stripped APK libraries. Its ELF version string is distinguished from a called version API.
- `supertonic-canonical-comparison.json` records hashes of the7 model files compared byte-for-byte with the verified official sherpa archive.
- `device-download-receipts.json` is read from this Lab sandbox; weights are excluded.
- `device-results-2026-11-02.jsonl` is the actual append-only device journal, including failed initial attempts and intentional cancellation. It is not a fixture or synthetic model output.
- `device-sessions-2026-11-02.json` links full/smoke operations to row IDs and records offline network/radio restoration and release PSS. Authentication URLs and raw serial are omitted.
- `translation-comparison-2026-11-02.csv` contains the41 common inputs and real outputs. Human quality/critical-error fields remain blank.
- `full-run-metrics-2026-11-02.json` derives timings only from the completed common-corpus sessions, with warm5-call repeats of one identical input.
- `audio-index-2026-11-02.json` identifies collected real WAVs by SHA/header/frames. Audio remains local under ignored results/, no unheard quality scores.
- `mozilla-associated-memory.json` identifies one Lab-associated renderer through its service/client connection and records an observed app+renderer PSS point, not peak RAM.
- `battery-service-point.json` is a later BatteryService current reading, distinct from app sticky broadcast values.
- `device-cleanup-state.json` confirms model release,299 retained rows, Wi-Fi/mobile-data restoration, and final Home/known VM-forward cleanup.
- Python tools compiled, Git diff whitespace checked, original unrelated user diff preserved. No production E2E or broad screenshot automation.

`flutter analyze` failed in Unicode-path LSP initialization; the working direct Dart analyzer above was used. Debug APK size/timing is not a release footprint estimate. Flutter's debug Vulkan validation layer is unrelated to the CPU-only LLM backend.

`icon-apk-inspection.json` and `icon-resource-check.txt` are the earlier icon checkpoint artifact; the current model-integration APK is in `apk-inspection.json`. Actual native loading and inference are demonstrated by device records, not inferred from static ELF inspection. Commercial redistribution review is still conditional for the explicitly marked research bundles.
