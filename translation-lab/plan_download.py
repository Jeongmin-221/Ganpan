"""Query only public model metadata at pinned revisions; never download weights."""
import argparse
import datetime as dt
import fnmatch
import json
from pathlib import Path
import shutil
import urllib.request


def plan(candidate, destination):
    if "derivative_repo" in candidate:
        repo, revision = candidate["derivative_repo"], candidate["derivative_revision"]
        patterns = [candidate["file"], "README.md"]
    else:
        repo, revision = candidate["source_model"], candidate["source_revision"]
        patterns = [candidate["file"], "*.json", "*.spm", "README.md", "LICENSE*"]
    url = f"https://huggingface.co/api/models/{repo}/revision/{revision}?blobs=true"
    with urllib.request.urlopen(url, timeout=20) as response:
        metadata = json.load(response)
    files = [{"path": item["rfilename"], "bytes": item["size"],
              "sha256": (item.get("lfs") or {}).get("sha256")}
             for item in metadata["siblings"] if any(fnmatch.fnmatch(item["rfilename"], pattern) for pattern in patterns)]
    if not any(item["path"] == candidate["file"] for item in files):
        raise ValueError("Expected pinned weight missing from metadata")
    root = destination.resolve()
    while not root.exists():
        root = root.parent
    free = shutil.disk_usage(root).free
    total = sum(item["bytes"] for item in files)
    return {"captured_at_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
            "scope": "metadata_and_destination_disk_only_not_hardware_validation",
            "repo": repo, "revision": revision, "metadata_url": url, "files": files,
            "download_bytes": total, "destination_free_bytes": free,
            "reserve_bytes": 2*1024**3,
            "space_check": "OK_FOR_FILES_AND_RESERVE" if free >= total+2*1024**3 else "STOP_INSUFFICIENT_SPACE",
            "note": "Reserve excludes optional PyTorch/conversion packages; review additional environment and conversion space separately.",
            "weights_downloaded": False}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--candidate", choices=["llama", "en-ko", "ko-en"], required=True)
    parser.add_argument("--destination", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    catalog = json.loads(Path(__file__).with_name("model_catalog.json").read_text(encoding="utf-8"))
    candidate = next(c for c in catalog["candidates"] if
                     (args.candidate == "llama" and "derivative_repo" in c) or c["directions"] == [args.candidate])
    result = plan(candidate, args.destination)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("x", encoding="utf-8") as file:
        json.dump(result, file, indent=2)
        file.write("\n")
    print(args.output)
    return 0 if result["space_check"] == "OK_FOR_FILES_AND_RESERVE" else 1


if __name__ == "__main__":
    raise SystemExit(main())
