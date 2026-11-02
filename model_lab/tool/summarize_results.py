"""Summarize exported REAL JSONL records. No model, network or ADB invocation."""
import argparse
import csv
import hashlib
import json
import math
from collections import defaultdict
from pathlib import Path


def summarize(path):
    cohorts = defaultdict(list)
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        if not line.strip():
            continue
        row = json.loads(line)
        if row.get("kind") == "assessment":
            continue
        identity = {k: row.get(k) for k in ("engine", "kind", "runtime", "modelRevision", "parameters",
                    "fromKorean", "input", "voice", "voiceInfo", "engineVersion", "rate", "mode", "device", "buildMode", "warmScope")}
        digest = hashlib.sha256(json.dumps(identity, sort_keys=True, ensure_ascii=False).encode()).hexdigest()
        cohorts[(row.get("engine"), row.get("kind"), row.get("inputId"), digest)].append(row)
    result = []
    for key, records in cohorts.items():
        # Never mix speech playback duration with synthesis or cold with warm translation.
        metric = "nativeOperationMs" if key[1] == "tts" else "inferenceMs"
        successful = [r for r in records if r.get("status") == "ok"]
        values = sorted(r[metric] for r in successful if isinstance(r.get(metric), (int, float))
                        and (key[1] not in ("translation", "tts") or r.get("warm") is True))
        pss = [r["peakObservedAppPssKiB"] for r in successful if isinstance(r.get("peakObservedAppPssKiB"), (int, float))]
        result.append(dict(engine=key[0], kind=key[1], inputId=key[2], cohort=key[3][:16],
                           attempts=len(records), successes=len(successful), repeatedTimingCount=len(values),
                           metric=metric, meanMs=sum(values)/len(values) if values else None,
                           p95Ms=values[math.ceil(.95*len(values))-1] if values else None,
                           peakObservedAppPssMiB=max(pss)/1024 if pss else None,
                           weightedScore=None))
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("journal", type=Path)
    parser.add_argument("--csv", type=Path)
    args = parser.parse_args()
    result = summarize(args.journal)
    if args.csv and result:
        with args.csv.open("w", encoding="utf-8-sig", newline="") as handle:
            writer = csv.DictWriter(handle, fieldnames=result[0].keys())
            writer.writeheader()
            writer.writerows(result)
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
