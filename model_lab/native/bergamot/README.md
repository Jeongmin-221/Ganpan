# Unused NDK integration experiment

This directory is **not connected to Gradle, packaged in the APK or used by the
working Mozilla adapter**. The small JNI/CMake prototype uses existing Mozilla
code; it does not implement an inference engine.

Pinned source archive metadata is in `assets/bergamot-native-sources.json`.
The Windows Android CMake 3.22 and separately verified portable CMake 3.31.10
both exited -1073740791 after C/C++ compiler identification, including with an
ASCII build directory. No model compatibility or native inference success is
claimed from this attempt. No global CMake/PATH installation was performed.

The working path is the official pinned Bergamot WASM 3.0 / v0.6.0 through
`BergamotWebView.kt`, `lib/mozilla_adapter.dart` and `assets/bergamot/`.
`assets/mozilla-bundle.json` is its authoritative runtime/model manifest.
Do not enable this prototype without separately compiling and testing it.
