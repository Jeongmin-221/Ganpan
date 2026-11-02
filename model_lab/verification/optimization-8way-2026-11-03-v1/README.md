# Optimization 8-way preparation evidence — 2026-11-03 KST

**No new Android inference results exist here.** The previously authorized Galaxy disappeared from ADB before deployment. Do not reuse the 2026-11-02 results as new A measurements.

- `execution-status.json`: all8 conditions NOT RUN; timing/RAM/quality comparison counts null.
- `build-proof.json`: compiled0.3.0+3 APK digest and app source hashes. Runner checks installed APK, local APK and sources before inference.
- `apk-inspection.json`: ARM64-only; no model weights; native entries identical to prior build.
- `size-accounting.json`: actual source/resource bytes and88,163B debug APK delta, not release overhead.
- `prompt-source.json`: fixed official HY README URL/digest and TG template documentation.
- `preserved-inputs.json`: unchanged prior reports,41-input comparison,299-row journal and dependency lock.
- `preserved-audio.json`: all41 pre-existing local WAV files preserved, including initial samples outside the36-file comparison index.

Development10 and independent holdout28 inputs, references, explicit context/senses and8-term glossary are frozen in `assets/optimization/dataset-lock.json`. References never enter model prompts. Device runs use a separate app journal and unique host logs. The code lock is created before the first held-out request, and later source changes stop evaluation. Context/term/protected-information screens are not automatic semantic scores.

Direct Dart analysis passed.7 new suite/UI tests,2 existing translation adapter tests and2 related UI tests were checked; the initially overflowing narrow-screen dropdown was fixed and its failing test rerun successfully. Host aggregation checks used temporary labelled synthetic fixtures only, never benchmark evidence. No production E2E, TTS changes, extra model downloads, data deletion or remote push.
