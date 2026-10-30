"""Bound a local CT2 conversion command with the same RAM watchdog (no service changes)."""
import argparse
import json
from pathlib import Path
import subprocess
import time

import psutil

from benchmark import guard_reason, stop_tree


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--timeout", type=float, default=300)
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args()
    argv = args.command[1:] if args.command[:1] == ["--"] else args.command
    if not argv or not 0 < args.timeout <= 600:
        parser.error("Provide a command after -- and timeout in (0,600]")
    config = {"max_rss_gib": 8, "min_free_ram_gib": 2, "min_free_vram_mib": 256, "uses_gpu": False}
    result = {"argv": argv, "status": "STARTED", "peak_sampled_tree_rss_bytes": 0}
    args.output.mkdir(parents=True, exist_ok=False)
    started = time.perf_counter()
    process = None
    try:
        if psutil.virtual_memory().available < 2 * 1024**3:
            raise RuntimeError("system_available_ram_floor")
        with (args.output / "command.log").open("x", encoding="utf-8") as log:
            process = subprocess.Popen(argv, stdout=log, stderr=log)
            while process.poll() is None:
                root = psutil.Process(process.pid)
                rss = 0
                for item in root.children(recursive=True) + [root]:
                    try:
                        rss += item.memory_info().rss
                    except psutil.NoSuchProcess:
                        pass
                result["peak_sampled_tree_rss_bytes"] = max(result["peak_sampled_tree_rss_bytes"], rss)
                reason = guard_reason({"tree_rss_bytes": rss, "available_ram_bytes": psutil.virtual_memory().available}, config)
                if reason or time.perf_counter()-started > args.timeout:
                    raise RuntimeError(reason or "conversion_timeout")
                time.sleep(.25)
            result.update(status="COMPLETED" if process.returncode == 0 else "FAILED", returncode=process.returncode)
    except KeyboardInterrupt:
        result.update(status="ABORTED", error="KeyboardInterrupt")
    except Exception as exc:
        result.update(status="ABORTED", error=str(exc))
    finally:
        if process:
            stop_tree(process)
            process.wait(timeout=5)
        result["elapsed_seconds"] = time.perf_counter()-started
        (args.output / "summary.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    return 0 if result["status"] == "COMPLETED" else 1


if __name__ == "__main__":
    raise SystemExit(main())
