"""Sequential, local-only D13 benchmark with sampled resource guards."""
import argparse
import datetime as dt
import importlib.metadata
import json
import os
from pathlib import Path
import queue
import re
import subprocess
import sys
import threading
import time

import psutil

from common import FIXTURE, cases, gguf_metadata, sha256, statistics

MIB = 1024 * 1024


def gpu_sample():
    try:
        result = subprocess.run(["nvidia-smi", "--id=0",
            "--query-gpu=memory.total,memory.used,memory.free,utilization.gpu",
            "--format=csv,noheader,nounits"], capture_output=True, text=True, timeout=2)
        if result.returncode:
            return None
        total, used, free, utilization = map(float, result.stdout.strip().split(","))
        return {"device_index": 0, "total_mib": total, "used_mib": used,
                "free_mib": free, "utilization_percent": utilization,
                "scope": "whole_device_including_other_processes"}
    except (OSError, ValueError, subprocess.TimeoutExpired):
        return None


def guard_reason(sample, config):
    if sample["tree_rss_bytes"] > config["max_rss_gib"] * 1024**3:
        return "process_tree_rss_limit"
    if sample["available_ram_bytes"] < config["min_free_ram_gib"] * 1024**3:
        return "system_available_ram_floor"
    gpu = sample.get("gpu")
    if config["uses_gpu"] and gpu and gpu["free_mib"] < config["min_free_vram_mib"]:
        return "gpu_free_vram_floor"
    return None


def stop_tree(process):
    try:
        root = psutil.Process(process.pid)
        targets = root.children(recursive=True) + [root]
    except psutil.NoSuchProcess:
        return
    for target in reversed(targets):
        try:
            target.terminate()
        except psutil.NoSuchProcess:
            pass
    _, alive = psutil.wait_procs(targets, timeout=3)
    for target in alive:
        try:
            target.kill()
        except psutil.NoSuchProcess:
            pass
    psutil.wait_procs(alive, timeout=3)


def preflight(config):
    if config["backend"] == "smoke":
        return {"status": "SMOKE_ONLY_NO_MODEL"}
    if not config.get("manifest"):
        raise ValueError("Real runs require --manifest; see manifest examples and README")
    manifest = json.loads(Path(config["manifest"]).read_text(encoding="utf-8"))
    for key in ("license_reviewed", "hardware_compatibility_reviewed"):
        if manifest.get(key) is not True:
            raise ValueError(f"Preflight evidence missing: {key}")
    for key in ("source_model", "source_revision", "license", "runtime_build"):
        if not manifest.get(key):
            raise ValueError(f"Missing provenance: {key}")
    if not re.fullmatch(r"[0-9a-f]{40}", manifest["source_revision"]):
        raise ValueError("Pin source_revision to an immutable model commit")
    model = Path(config["model"]).resolve(strict=True)
    expected_source = "google/translategemma-4b-it" if config["backend"] == "llama" else {
        "en-ko": "Helsinki-NLP/opus-mt-tc-big-en-ko", "ko-en": "Helsinki-NLP/opus-mt-ko-en"
    }[config["direction"]]
    if manifest["source_model"] != expected_source:
        raise ValueError("Manifest model does not match backend/direction")
    if config["backend"] == "llama":
        if sha256(model) != manifest.get("model_sha256"):
            raise ValueError("GGUF SHA-256 mismatch")
        if manifest.get("quantization") != "Q4_K_M":
            raise ValueError("Phase 1 runner expects the reviewed Q4_K_M derivative")
        metadata = gguf_metadata(model)
        template = Path(config["template"])
        template_sha = sha256(template)
        embedded = metadata.get("tokenizer.chat_template")
        import hashlib
        embedded_sha = hashlib.sha256(embedded.encode("utf-8")).hexdigest() if isinstance(embedded, str) else None
        if template_sha != manifest.get("official_template_sha256") or template_sha != embedded_sha:
            raise ValueError("Official vs GGUF template missing/mismatch; stop for review")
        if metadata.get("general.architecture") != "gemma3":
            raise ValueError("Unexpected GGUF architecture")
        manifest["gguf_metadata_without_template"] = {key: value for key, value in metadata.items()
                                                       if key != "tokenizer.chat_template"}
        manifest["verified_template_sha256"] = template_sha
    else:
        tokenizer = Path(config["tokenizer"]).resolve(strict=True)
        hashes = manifest.get("local_files_sha256", {})
        # Every local model/tokenizer file is pinned after conversion. No runtime downloads.
        actual = {f"{label}/{path.relative_to(root).as_posix()}": sha256(path)
                  for label, root in (("model", model), ("tokenizer", tokenizer))
                  for path in root.rglob("*") if path.is_file()}
        if not actual or actual != hashes:
            raise ValueError("Converted model/tokenizer file inventory differs from manifest")
    return manifest


def benchmark(config):
    output = Path(config["output"])
    output.mkdir(parents=True, exist_ok=False)
    records, samples = [], []
    summary = {"schema_version": 1, "status": "STARTED", "quality_status": "NOT_REVIEWED",
               "captured_at_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
               "scope": "SMOKE_ONLY_NO_MODEL" if config["backend"] == "smoke" else "home-server",
               "config": config, "fixture_sha256": sha256(config["fixture"]),
               "concurrency": 1, "python": sys.version,
               "dependency_versions": {name: importlib.metadata.version(name) for name in ("psutil", "Jinja2")},
               "percentile_method": "nearest_rank", "time_to_first_token_ms": None,
               "time_to_first_token_note": "Non-streaming full responses only; TTFT is NOT RUN."}
    process = None
    processes = {}
    inbox = queue.Queue()
    began = time.perf_counter()
    last_sample, last_gpu = 0.0, 0.0
    current_gpu = None
    with (output / "resources.jsonl").open("x", encoding="utf-8") as resource_file, (
            output / "translations.jsonl").open("x", encoding="utf-8") as result_file:
        def sample(force=False):
            nonlocal last_sample, last_gpu, current_gpu
            now = time.perf_counter()
            if not force and now-last_sample < .25:
                return
            if now-last_gpu >= 1:
                current_gpu = gpu_sample()
                last_gpu = now
                if config["uses_gpu"] and current_gpu is None:
                    raise RuntimeError("GPU telemetry unavailable; stop GPU run")
            rss, cpu = 0, 0.0
            if process:
                try:
                    root = psutil.Process(process.pid)
                    targets = root.children(recursive=True) + [root]
                except psutil.NoSuchProcess:
                    targets = []
                for target in targets:
                    try:
                        key = (target.pid, target.create_time())
                        cached = processes.setdefault(key, target)
                        rss += cached.memory_info().rss
                        cpu += cached.cpu_percent(None)
                    except (psutil.NoSuchProcess, psutil.AccessDenied):
                        continue
            item = {"elapsed_seconds": now-began, "tree_rss_bytes": rss,
                    "available_ram_bytes": psutil.virtual_memory().available,
                    "process_cpu_percent_one_core_100": cpu,
                    "system_cpu_percent_all_cores_100": psutil.cpu_percent(None), "gpu": current_gpu}
            resource_file.write(json.dumps(item) + "\n")
            resource_file.flush()
            samples.append(item)
            last_sample = now
            reason = guard_reason(item, config)
            if reason:
                raise RuntimeError("RESOURCE_GUARD: " + reason)

        def receive(timeout):
            deadline = time.perf_counter() + timeout
            while time.perf_counter() < deadline:
                sample()
                try:
                    line = inbox.get(timeout=.05)
                except queue.Empty:
                    continue
                if line is None:
                    raise RuntimeError("Worker exited before returning a response")
                message = json.loads(line)
                if message["event"] == "error":
                    raise RuntimeError(f"Worker {message['error_type']}: {message['error']}")
                return message
            raise TimeoutError("Model load/request deadline exceeded; run stopped")

        try:
            summary["provenance"] = preflight(config)
            rows = cases(config["fixture"], config["direction"])
            if not rows:
                raise ValueError("No supported cases for direction")
            sample(True)
            environment = dict(os.environ, PYTHONIOENCODING="utf-8", HF_HUB_OFFLINE="1",
                               TRANSFORMERS_OFFLINE="1", OMP_NUM_THREADS=str(config["threads"]))
            # Restrict every GPU run to physical device 0; CPU mode cannot silently offload.
            environment["CUDA_VISIBLE_DEVICES"] = "0" if config["uses_gpu"] else ""
            config["server_log"] = str((output / "server.log").resolve())
            with (output / "worker.stderr.log").open("x", encoding="utf-8") as stderr:
                process = subprocess.Popen([sys.executable, "-u", str(Path(__file__).with_name("worker.py"))],
                    stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=stderr,
                    text=True, encoding="utf-8", env=environment)
                def reader():
                    for line in process.stdout:
                        inbox.put(line)
                    inbox.put(None)
                reader_thread = threading.Thread(target=reader, daemon=True)
                reader_thread.start()
                load_start = time.perf_counter()
                process.stdin.write(json.dumps(config) + "\n")
                process.stdin.flush()
                ready = receive(config["load_timeout"])
                if ready["event"] != "ready":
                    raise RuntimeError("Invalid worker ready event")
                summary.update(model_load_ms=ready["model_load_ms"], runtime=ready["runtime"],
                               worker_startup_to_ready_ms=(time.perf_counter()-load_start)*1000)
                for repetition in range(config["repeats"]):
                    for row in rows:
                        sample(True)
                        start = time.perf_counter()
                        process.stdin.write(json.dumps(row, ensure_ascii=False) + "\n")
                        process.stdin.flush()
                        response = receive(config["request_timeout"])
                        if response["event"] != "translation":
                            raise RuntimeError("Invalid translation event")
                        record = dict(row, **response, repetition=repetition,
                            is_first_translation=not records, roundtrip_ms=(time.perf_counter()-start)*1000,
                            human_verdict="NOT_APPLICABLE" if config["backend"] == "smoke" else "NOT_REVIEWED",
                            human_notes="", review_rule="Meaning, proper names, politeness, translation-only; never exact-match PASS.")
                        result_file.write(json.dumps(record, ensure_ascii=False) + "\n")
                        result_file.flush()
                        records.append(record)
                        if record["truncated"]:
                            raise RuntimeError("Output limit reached; truncated response requires review")
                sample(True)
                summary["status"] = "SMOKE_COMPLETED" if config["backend"] == "smoke" else "INFERENCE_COMPLETED_REVIEW_PENDING"
        except KeyboardInterrupt:
            summary.update(status="ABORTED", error="KeyboardInterrupt")
        except Exception as exc:
            summary.update(status="ABORTED", error_type=type(exc).__name__, error=str(exc))
        finally:
            if process:
                stop_tree(process)
                process.wait(timeout=5)
                process.stdin.close()
                process.stdout.close()
            summary["first_translation_ms"] = records[0]["roundtrip_ms"] if records else None
            summary["all_requests"] = statistics([r["roundtrip_ms"] for r in records])
            summary["warm_requests_excluding_first"] = statistics([r["roundtrip_ms"] for r in records[1:]])
            summary["by_direction"] = {direction: statistics([r["roundtrip_ms"] for r in records if r["direction"] == direction])
                                       for direction in ("en-ko", "ko-en")}
            summary["within_3s_count"] = sum(r["roundtrip_ms"] <= 3000 for r in records)
            summary["peak_sampled_tree_rss_bytes"] = max((s["tree_rss_bytes"] for s in samples), default=None)
            summary["peak_sampled_device_vram_used_mib"] = max((s["gpu"]["used_mib"] for s in samples if s["gpu"]), default=None)
            summary["baseline_device_gpu"] = samples[0]["gpu"] if samples else None
            summary["peak_sampled_process_cpu_percent_one_core_100"] = max((s["process_cpu_percent_one_core_100"] for s in samples), default=None)
            summary["mean_sampled_process_cpu_percent_one_core_100"] = sum(s["process_cpu_percent_one_core_100"] for s in samples)/len(samples) if samples else None
            summary["peak_sampled_device_gpu_utilization_percent"] = max((s["gpu"]["utilization_percent"] for s in samples if s["gpu"]), default=None)
            summary["resource_notes"] = ["RSS is a sampled process-tree sum; shared pages may be counted twice.",
                "RAM samples ~250 ms; GPU samples ~1 second. Brief peaks can be missed; these are not hard allocation caps.",
                "GPU usage/VRAM are whole-device values, not per-process attribution. Compare baseline and server allocation logs.",
                "Worker elapsed_ms excludes IPC; roundtrip_ms includes IPC and monitoring overhead.",
                "No swap/OS hard limit is installed. Stop-on-floor watchdog limits this experiment only."]
            server_log = output / "server.log"
            if server_log.exists():
                log_text = server_log.read_text(encoding="utf-8", errors="replace")
                summary["offload_log_evidence"] = re.findall(r"[^\n]*(?:offloaded|CUDA\d.*buffer size)[^\n]*", log_text)
            (output / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({"status": summary["status"], "summary": str(output / "summary.json")}, ensure_ascii=False))
    return 0 if "COMPLETED" in summary["status"] else 1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--backend", choices=["smoke", "llama", "ct2"], required=True)
    parser.add_argument("--fixture", type=str, default=str(FIXTURE))
    parser.add_argument("--direction", choices=["both", "en-ko", "ko-en"], default="both")
    parser.add_argument("--model")
    parser.add_argument("--manifest")
    parser.add_argument("--template")
    parser.add_argument("--tokenizer")
    parser.add_argument("--llama-server")
    parser.add_argument("--gpu-layers", type=int, default=0)
    parser.add_argument("--device", choices=["cpu", "cuda"], default="cpu")
    parser.add_argument("--compute-type", default="int8")
    parser.add_argument("--threads", type=int, default=min(4, psutil.cpu_count(logical=False) or 1))
    parser.add_argument("--repeats", type=int, choices=range(1, 6), default=3)
    parser.add_argument("--request-timeout", type=float, default=30)
    parser.add_argument("--load-timeout", type=float, default=180)
    parser.add_argument("--max-rss-gib", type=float, default=8)
    parser.add_argument("--min-free-ram-gib", type=float, default=2)
    parser.add_argument("--min-free-vram-mib", type=float, default=256)
    parser.add_argument("--output", required=True)
    config = vars(parser.parse_args())
    if config["backend"] == "ct2" and (config["direction"] == "both" or not config["tokenizer"]):
        parser.error("CT2 requires one model/direction per run and a local --tokenizer")
    if config["backend"] == "ct2" and config["gpu_layers"]:
        parser.error("CT2 has no llama.cpp-style partial-layer offload")
    if config["backend"] == "llama" and (not config["llama_server"] or not config["template"]):
        parser.error("llama requires a local --llama-server and canonical --template")
    if config["backend"] != "smoke" and not config["model"]:
        parser.error("Real runs require a local --model")
    if config["threads"] < 1 or config["gpu_layers"] < 0:
        parser.error("threads must be positive; gpu-layers must be nonnegative")
    if not (0 < config["request_timeout"] <= 60 and 0 < config["load_timeout"] <= 300):
        parser.error("Timeout bounds: request <=60 s; load <=300 s")
    if not (0 < config["max_rss_gib"] <= 10 and config["min_free_ram_gib"] >= 1 and config["min_free_vram_mib"] >= 128):
        parser.error("Require RSS cap <=10 GiB, free RAM >=1 GiB, free VRAM >=128 MiB")
    config["uses_gpu"] = ((config["backend"] == "llama" and config["gpu_layers"] > 0) or
                          (config["backend"] == "ct2" and config["device"] == "cuda"))
    return benchmark(config)


if __name__ == "__main__":
    sys.exit(main())
