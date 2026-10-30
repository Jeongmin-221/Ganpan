"""Small shared helpers. Importing this module does not load an inference runtime."""
import hashlib
import json
import math
from pathlib import Path
import struct

FIXTURE = Path(__file__).resolve().parents[1] / "flutter_app/test/fixtures/d13_travel_cases.json"


def sha256(path):
    digest = hashlib.sha256()
    with Path(path).open("rb") as file:
        for block in iter(lambda: file.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def cases(path=FIXTURE, direction="both"):
    rows = json.loads(Path(path).read_text(encoding="utf-8"))
    if len(rows) != 11 or len({row["id"] for row in rows}) != 11:
        raise ValueError("Expected the unchanged 11-case D13 fixture")
    return [dict(row, direction="ko-en" if row["fromKorean"] else "en-ko")
            for row in rows if direction == "both" or
            direction == ("ko-en" if row["fromKorean"] else "en-ko")]


def statistics(values):
    if not values:
        return {"count": 0, "mean_ms": None, "p50_ms": None, "p95_ms": None}
    ordered = sorted(values)
    # Nearest-rank percentiles; no interpolated claim of tail accuracy.
    return {"count": len(values), "mean_ms": sum(values)/len(values),
            "p50_ms": ordered[math.ceil(.50 * len(values))-1],
            "p95_ms": ordered[math.ceil(.95 * len(values))-1]}


def gguf_metadata(path):
    """Read GGUF v2/v3 metadata only; never load tensor data into memory."""
    with Path(path).open("rb") as file:
        def unpack(fmt):
            size = struct.calcsize(fmt)
            data = file.read(size)
            if len(data) != size:
                raise ValueError("Truncated GGUF metadata")
            return struct.unpack(fmt, data)[0]

        def string(keep=True):
            size = unpack("<Q")
            if size > 8 * 1024 * 1024:
                raise ValueError("Unexpected GGUF string size")
            if not keep:
                file.seek(size, 1)
                return None
            data = file.read(size)
            if len(data) != size:
                raise ValueError("Truncated GGUF string")
            return data.decode("utf-8")

        def value(kind, keep=False):
            formats = {0: "<B", 1: "<b", 2: "<H", 3: "<h", 4: "<I", 5: "<i",
                       6: "<f", 7: "<?", 10: "<Q", 11: "<q", 12: "<d"}
            if kind == 8:
                return string(keep)
            if kind == 9:
                subtype, count = unpack("<I"), unpack("<Q")
                if count > 2000000 or subtype == 9:
                    raise ValueError("Unexpected GGUF array")
                for _ in range(count):
                    value(subtype)
                return None
            if kind not in formats:
                raise ValueError("Unsupported GGUF metadata type")
            return unpack(formats[kind])

        if file.read(4) != b"GGUF" or unpack("<I") not in (2, 3):
            raise ValueError("Expected little-endian GGUF v2/v3")
        unpack("<Q")  # tensor count
        count = unpack("<Q")
        if count > 100000:
            raise ValueError("Unexpected metadata count")
        selected = {}
        for _ in range(count):
            key, kind = string(), unpack("<I")
            keep = key in ("general.architecture", "general.name", "general.file_type",
                           "tokenizer.chat_template", "gemma3.block_count")
            item = value(kind, keep)
            if keep:
                selected[key] = item
        return selected
