# Local validation, 2026-11-02

These are build/code checks, not smartphone benchmarks. No model weights,
device install, ADB query, inference or listening session was run.

- Flutter 3.47.9 stable / Dart 3.13.7; Windows PowerShell; Android Studio JBR.
- `dart analyze --fatal-infos --format machine lib test`: exit 0, no diagnostics.
- `flutter test --no-pub test/lab_safety_test.dart test/translation_adapter_test.dart test/lab_ui_test.dart --reporter compact`: 11 passed.
- `flutter build apk --debug --target-platform android-arm64 --no-pub`: exit 0.
- `python tool/inspect_apk.py build/app/outputs/flutter-apk/app-debug.apk --output verification/apk-inspection.json`: passed; exact bytes/digest/ABI/library list in JSON.
- PowerShell parser accepted `tool/capture_android.ps1`; script was not executed.
- Python tools compiled; summarizer exercised using local synthetic fixtures, never used as benchmark results.
- Native ELF DT_NEEDED references were checked using Android NDK llvm-readelf.
  Packaged llama/ggml/mtmd dependencies resolve to the seven selected libraries
  and Android libc/libm/libdl. No inference GPU module or extra ISA CPU module.
  This does not prove dynamic loading on a phone.

`flutter analyze --no-pub` failed in the tool's Unicode-path LSP initialization
(invalid/truncated JSON), so the working direct Dart analyzer above was used.

The APK is a debug companion, not a release footprint estimate. It includes
Flutter's debug Vulkan validation layer, which is unrelated to the selected
CPU-only LLM runtime. The model file remains a separate optional 1.133 GB download.
