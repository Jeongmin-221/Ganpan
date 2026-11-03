# HY-C production app — interrupted Android QA checkpoint

Device work: **2026-11-03 KST**. Checkpoint recorded2026-11-04. The current production Flutter project was used with its existing user edits; this was not a new Model Lab or comparison experiment. The user requested stopping before model import completed.

| Item | Result | Evidence and limit |
| --- | --- | --- |
| Production ARM64 debug APK | PASS | Same `com.ganpan.ganpan` package; installed certificate matched; no GGUF bundled |
| Existing-data-preserving install | PASS | `adb install -r`; the app preferences file was byte-identical immediately before and after installation. No uninstall or data reset |
| Requested icon | PASS | Transparent exterior, teal adaptive background; APK artwork pixels matched the cutout master |
| Existing HY-MT2 model | PASS | Existing Lab file size1,133,080,448B and SHA-256 verified; a copy was prepared in shared storage without downloading or modifying the Lab source |
| Production model import | NOT RUN | File picker cancelled before a model was selected/registered |
| Offline EN→KO / KO→EN generation | NOT RUN | No inference requests submitted; no timing or memory claim |
| STT → HY-C → TTS | NOT RUN | User explicitly requested skipping voice QA |
| Cleanup at stop | PASS | File picker closed, original radio settings restored, own debugger/VM forward stopped, phone returned Home |

The pinned GGUF SHA-256 is `dc5f44fcf1fa496ee7ad725982c0c8c553a4de00259b53af84c4b89fb0c06699`. Model-file preparation is not evidence of successful import or inference.

Two Windows build failures were resolved without moving the checkout: Android's non-ASCII-path guard required `android.overridePathCheck=true`, and JNI output paths required UTF-8 JVM file encoding. Subsequent APK builds succeeded. The local shell used Android Studio's bundled JBR and `GRADLE_OPTS=-Dfile.encoding=UTF-8`.

Private preferences, authentication URLs, device/file-picker captures, APKs, model copies and raw QA logs remain local and are not part of this checkpoint. No other home-server project or Model Lab results were changed. No further device or file-browsing work should run until the user resumes it.
