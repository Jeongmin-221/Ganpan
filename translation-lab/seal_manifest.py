"""Pin locally prepared assets after license and hardware review; no network/downloads."""
import argparse
import json
from pathlib import Path

from common import sha256


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--backend", choices=["llama", "ct2"], required=True)
    parser.add_argument("--direction", choices=["en-ko", "ko-en"])
    parser.add_argument("--model", type=Path, required=True)
    parser.add_argument("--template", type=Path)
    parser.add_argument("--tokenizer", type=Path)
    parser.add_argument("--runtime-build", required=True, help="Actual binary/build or conversion versions, not a proposed version")
    parser.add_argument("--hardware-report", type=Path, required=True)
    parser.add_argument("--license-reviewed", action="store_true", required=True)
    parser.add_argument("--hardware-compatibility-reviewed", action="store_true", required=True,
                        help="Confirm diagnostic review; does not assert successful inference")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    if args.backend == "ct2" and not args.direction:
        parser.error("CT2 requires --direction")
    report = json.loads(args.hardware_report.read_text(encoding="utf-8"))
    if report.get("scope") != "home-server":
        parser.error("Requires an inventory actually captured on the intended home server")
    catalog = json.loads(Path(__file__).with_name("model_catalog.json").read_text(encoding="utf-8"))
    candidate = next(c for c in catalog["candidates"] if
                     (args.backend == "llama" and "derivative_repo" in c) or
                     (args.backend == "ct2" and c["directions"] == [args.direction]))
    result = {"source_model": candidate["source_model"], "source_revision": candidate["source_revision"],
              "license": candidate["license"], "license_reviewed": True,
              "hardware_compatibility_reviewed": True, "runtime_build": args.runtime_build,
              "hardware_report_sha256": sha256(args.hardware_report)}
    if args.backend == "llama":
        if not args.template:
            parser.error("Requires canonical official --template acquired from pinned source revision")
        actual = sha256(args.model)
        if actual != candidate["sha256"]:
            parser.error("GGUF does not match reviewed derivative SHA-256")
        result.update(model_sha256=actual, quantization=candidate["quantization"],
                      derivative_repo=candidate["derivative_repo"],
                      derivative_revision=candidate["derivative_revision"],
                      official_template_sha256=sha256(args.template))
    else:
        if not args.tokenizer or not args.direction:
            parser.error("CT2 requires --tokenizer and --direction")
        # Verify the original downloaded weight, even though inference uses converted assets.
        if sha256(args.tokenizer / candidate["file"]) != candidate["sha256"]:
            parser.error("Source weight does not match pinned original SHA-256")
        result["local_files_sha256"] = {
            f"{label}/{path.relative_to(root).as_posix()}": sha256(path)
            for label, root in (("model", args.model), ("tokenizer", args.tokenizer))
            for path in root.rglob("*") if path.is_file()}
    with args.output.open("x", encoding="utf-8") as file:
        json.dump(result, file, ensure_ascii=False, indent=2)
        file.write("\n")
    print(args.output)


if __name__ == "__main__":
    main()
