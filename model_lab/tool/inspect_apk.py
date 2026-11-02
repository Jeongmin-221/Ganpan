"""Read a built APK only; never install it or query a device."""
import argparse
import hashlib
import json
from pathlib import Path
from zipfile import ZipFile


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("apk", type=Path)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    with ZipFile(args.apk) as archive:
        files = archive.infolist()
        libraries = [{"path": f.filename, "bytes": f.file_size, "compressedBytes": f.compress_size}
                     for f in files if f.filename.startswith("lib/") and f.filename.endswith(".so")]
        for entry in libraries:
            with archive.open(entry['path']) as handle:
                entry['sha256'] = hashlib.file_digest(handle, 'sha256').hexdigest()
        abis = sorted({f["path"].split("/")[1] for f in libraries})
        assert abis == ["arm64-v8a"], f"Unexpected ABI bundle: {abis}"
        weights = [f.filename for f in files if f.filename.endswith((".gguf", ".onnx", ".safetensors", ".pth"))]
        assert not weights, f"Model weights accidentally bundled: {weights}"
        llama = [f for f in libraries if any(s in f["path"] for s in ("libllama", "libggml", "libmtmd"))]
        sherpa = [f for f in libraries if any(s in f['path'] for s in ('libsherpa','libonnxruntime'))]
        assert not any(s in f["path"] for f in llama for s in ("vulkan", "opencl", "cuda", "litert")), "Unexpected GPU/runtime module"
        with args.apk.open("rb") as handle:
            digest = hashlib.file_digest(handle, "sha256").hexdigest()
        result = {"scope":"STATIC_LOCAL_APK_STRUCTURE_INSPECTION_ONLY",
                  "apkBytes":args.apk.stat().st_size,
                  "sha256":digest,
                  "zipUncompressedBytes":sum(f.file_size for f in files),
                  "assetsUncompressedBytes":sum(f.file_size for f in files if f.filename.startswith("assets/")),
                  "llamaRuntimeUncompressedBytes":sum(f["bytes"] for f in llama),
                  "sherpaRuntimeUncompressedBytes":sum(f['bytes'] for f in sherpa),
                  "abis":abis,
                  "libraries":libraries, "bundledModelFiles":weights}
    text = json.dumps(result, ensure_ascii=False, indent=2)
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(text+"\n", encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()
