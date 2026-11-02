"""Read public JSON metadata and license texts only. Never fetch model bodies.

Run from model_lab: python tool/revalidate_catalog.py
Writes assets/revalidation.json; does not change the approved catalog/pins.
"""
import hashlib
import json
import urllib.request
from pathlib import Path
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[1]


def fetch_json(url):
    request = urllib.request.Request(url, headers={"User-Agent": "Traversal-Model-Lab-Metadata"})
    with urllib.request.urlopen(request, timeout=25) as response:
        return json.load(response)


def main():
    catalog = json.loads((ROOT / "assets/catalog.json").read_text(encoding="utf-8"))
    records = []
    for candidate in catalog["candidates"]:
        record = {"id": candidate["id"], "source": candidate["source"]}
        repository = candidate.get("repository")
        if repository:
            try:
                url = f"https://huggingface.co/api/models/{repository}?blobs=true"
                metadata = fetch_json(url)
                record.update(metadataUrl=url, revision=metadata["sha"],
                              lastModified=metadata.get("lastModified"),
                              licenseTag=metadata.get("cardData", {}).get("license"),
                              gated=metadata.get("gated"))
                record["files"] = [
                    {"name": f["rfilename"], "bytes": f.get("size"),
                     "sha256": f.get("lfs", {}).get("sha256")}
                    for f in metadata.get("siblings", [])
                    if f["rfilename"].endswith((".gguf", ".safetensors", ".onnx", ".pth", ".spm"))
                    or "license" in f["rfilename"].lower()
                ]
                pin = candidate.get("file")
                if pin:
                    pinned = fetch_json(f"https://huggingface.co/api/models/{repository}/revision/{pin['revision']}?blobs=true")
                    remote = next(f for f in pinned["siblings"] if f["rfilename"] == pin["name"])
                    record["approvedPinMatches"] = (
                        remote["size"] == pin["bytes"]
                        and remote.get("lfs", {}).get("sha256") == pin["sha256"])
            except Exception as error:
                record["metadataError"] = str(error)
        else:
            record["review"] = "Official document/manual license review; see compatibility report."
        records.append(record)

    registry_url = "https://storage.googleapis.com/moz-fx-translations-data--303e-prod-translations-data/db/models.json"
    registry = fetch_json(registry_url)
    mozilla = {"url": registry_url, "generated": registry.get("generated"), "baseUrl": registry["baseUrl"], "pairs": {}}
    for pair in ("en-ko", "ko-en"):
        mozilla["pairs"][pair] = [m for m in registry["models"][pair] if m.get("releaseStatus") == "Release Android"]
    output = {"checkedAtUtc": datetime.now(timezone.utc).isoformat(),
              "scope": "METADATA_ONLY_NO_WEIGHT_DOWNLOAD_NO_INFERENCE", "candidates": records, "mozilla": mozilla}
    path = ROOT / "assets/revalidation.json"
    path.write_text(json.dumps(output, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Reviewed {len(records)} entries; pins unchanged; metadata saved to {path}")


if __name__ == "__main__":
    main()
