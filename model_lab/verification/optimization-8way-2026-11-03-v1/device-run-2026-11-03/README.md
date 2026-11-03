# Actual Android optimization experiment — 2026-11-03 KST

Real Model Lab0.3.0+3 debug runs on Samsung SM-S938N/Android16/SM8750. Existing pinned HY/TG GGUF files were reused and verified; no additional weights or native runtime were downloaded. Installed APK and frozen app sources/fixtures matched the preparation build. A was rerun for this experiment, independently of November2 data.

- `journal.jsonl`: **unaltered device bytes**,282 rows =277 optimization attempts +5 model loads. SHA-256 `2ccf6db60ff1706d82e9afb9567d50000ad8fa012fa16a77dac70344e0fc9a05`.
- `execution-status.json`: final coverage, failure/cancellation scope and null human-quality counts. The parent preparation status is historical.
- `device-proof.json`: installed APK digest and byte-identical legacy299-row journal proof.
- `sessions.json`:5 host execution segments without VM authentication URLs or USB serial. Includes explicit resume selection and thermal observations. The interrupted TG segment intentionally has no completed timestamp.
- `holdout-code-lock.json`: source hashes fixed before the first heldout request. No later app, prompt, rule, sampler or fixture changes.
- `protocol-audit.json`: assistant structural boundary audit of development TG-B only. **Not human quality scoring.** Original automatic statuses are preserved; two additional context leaks are identified by row ID and exact excerpts.
- `integrity-and-controls.json`: counts, byte-prefix preservation of the stopped journal, source/input/audio checks, A-output string equality and active-term latency subsets. String equality is not an improvement count.
- `validation.json`: host compilation/resume checks, reproduced summaries and CSV/raw consistency, exact audit excerpts, preservation/privacy and local-link checks; these checks invoke no device or model.
- `cleanup-state.json`: models released, original radio settings restored, Home/keep-screen-on released, final Lab VM forward removed; both journals retained.
- `exports/results.csv`:277 attempts, full source/context/prepared source/model input/raw/final, timings, memory, original status, derived protocol status/audit and empty human assessment.
- `exports/same-input-comparison.csv`:38 inputs (development10 +heldout28),8 condition columns each. TG-B heldout is `NOT RUN`. The completed retry is shown for TG-D/NEW11; the cancelled original remains in the detailed CSV/journal.
- `exports/summary.json`:15 split/condition/configuration cohorts. Success means structural protocol success, not correct meaning. Main means exclude failed/cancelled attempts; all-attempt means are also supplied. TG-B's6 passing development outputs are context-free controls, so their latency must not represent context-enabled performance.

Development80 requests covered all8 conditions. TG-B failed all4 context-applied inputs (2 caught automatically,2 caught by structural audit), so only7 conditions expanded to28 independent inputs, producing196 completed heldout outputs. Before the user's stop, TG heldout produced31 complete outputs and1 cancelled attempt. Explicit resume skipped those31 and submitted52 unattempted requests plus the cancelled request once:53 calls. The final journal retains all stopped bytes as an exact prefix. No completed output was rerun. All277 requests made exactly one model call and preserve raw output as final; there were no semantic app corrections.

The28 fixtures include24 explicit authored scenarios plus4 no-context controls. HY-B applied context to24, HY-C terminology to7, and D changed source text for only1 input per model. Those contexts/sense labels are supplied test data, not evidence that the app can infer real user context. References were never model input. The same heldout set was not used to tune rules.

Human assessments, A-relative improved/worse counts and weighted quality scores are **null**, not zero. Inspect raw/final wording, named stations, negation, time, quantities and medical statements before adoption. HY-C has promising bill/check-out examples and also regressions; it is a review candidate, not a confirmed winner.

Memory is sampled app PSS, not exact peak RAM. Temperature is BatteryService broadcast temperature, not SoC temperature or energy. TG's stop/resume crosses a cooldown and different battery/cache conditions; small latency differences are not causal speed rankings. Host resume protection did not change model configuration. Full methodology, examples, limitations and per-condition costs: [report](../../../../docs/ON_DEVICE_TRANSLATION_OPTIMIZATION_8WAY.md).

No auth URLs, device serial, model files, WAVs, APKs, production app changes or remote push are included here. Prior reports,41-input CSV,299-row journal, dependency lock and41 local WAVs were rechecked unchanged.

The local `.gitattributes` disables newline conversion for the raw journal and CSV files so their exact bytes survive Windows Git checkouts.
