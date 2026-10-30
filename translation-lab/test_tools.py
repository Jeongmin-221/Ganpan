"""Tool integrity checks only. Passing these tests never establishes translation quality."""
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

from benchmark import guard_reason, preflight
from common import FIXTURE, cases, gguf_metadata, sha256, statistics
from diagnose import inventory

HERE = Path(__file__).resolve().parent


class ToolsTest(unittest.TestCase):
    def test_inventory_marks_unavailable_tools_without_claiming_cuda(self):
        with mock.patch("diagnose.command", return_value={"status": "UNAVAILABLE"}), \
             mock.patch("diagnose.memory", return_value={"MemTotal": 1, "MemAvailable": 1}), \
             mock.patch("diagnose.cpu_utilization", return_value={"status": "UNAVAILABLE"}):
            result = inventory("workstation")
        self.assertEqual(result["scope"], "workstation")
        self.assertEqual(result["gpu"]["status"], "UNAVAILABLE")
        self.assertTrue(any("not proof" in note for note in result["notes"]))

    def test_canonical_fixture_and_supported_directions(self):
        self.assertEqual(len(cases()), 11)
        self.assertEqual(len(cases(direction="en-ko")), 10)
        self.assertEqual([r["id"] for r in cases(direction="ko-en")], ["D13-I"])
        self.assertEqual(cases()[0]["source"], "Could I get this to go please?")

    def test_nearest_rank_and_no_measurements(self):
        self.assertIsNone(statistics([])["p95_ms"])
        self.assertEqual(statistics([1, 2, 3, 4])["p50_ms"], 2)
        self.assertEqual(statistics(range(1, 21))["p95_ms"], 19)

    def test_resource_guard_boundaries(self):
        config = {"max_rss_gib": 8, "min_free_ram_gib": 2, "min_free_vram_mib": 256, "uses_gpu": True}
        sample = {"tree_rss_bytes": 9*1024**3, "available_ram_bytes": 4*1024**3}
        self.assertEqual(guard_reason(sample, config), "process_tree_rss_limit")
        sample.update(tree_rss_bytes=0, available_ram_bytes=1024**3)
        self.assertEqual(guard_reason(sample, config), "system_available_ram_floor")
        sample.update(available_ram_bytes=4*1024**3, gpu={"free_mib": 128})
        self.assertEqual(guard_reason(sample, config), "gpu_free_vram_floor")

    def test_missing_provenance_blocks_real_model(self):
        with self.assertRaisesRegex(ValueError, "manifest"):
            preflight({"backend": "llama"})

    def test_gguf_metadata_and_truncated_input(self):
        def string(text):
            raw = text.encode()
            return struct.pack("<Q", len(raw)) + raw
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "tiny.gguf"
            path.write_bytes(b"GGUF" + struct.pack("<IQQ", 3, 0, 1) + string("tokenizer.chat_template") +
                             struct.pack("<I", 8) + string("synthetic template"))
            self.assertEqual(gguf_metadata(path)["tokenizer.chat_template"], "synthetic template")
            path.write_bytes(b"GGUF")
            with self.assertRaises(ValueError):
                gguf_metadata(path)

    def test_subprocess_smoke_records_never_claim_quality(self):
        before = sha256(FIXTURE)
        with tempfile.TemporaryDirectory() as temp:
            output = Path(temp) / "smoke"
            result = subprocess.run([sys.executable, str(HERE / "benchmark.py"), "--backend", "smoke",
                "--repeats", "1", "--output", str(output)], capture_output=True, text=True,
                encoding="utf-8", timeout=30)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            summary = json.loads((output / "summary.json").read_text(encoding="utf-8"))
            rows = [json.loads(line) for line in (output / "translations.jsonl").read_text(encoding="utf-8").splitlines()]
            self.assertEqual(summary["status"], "SMOKE_COMPLETED")
            self.assertEqual(summary["scope"], "SMOKE_ONLY_NO_MODEL")
            self.assertEqual(summary["quality_status"], "NOT_REVIEWED")
            self.assertEqual(len(rows), 11)
            self.assertEqual(summary["warm_requests_excluding_first"]["count"], 10)
            self.assertEqual([r["source"] for r in rows], [r["source"] for r in cases()])
            self.assertTrue(all(r["human_verdict"] == "NOT_APPLICABLE" for r in rows))
            self.assertTrue((output / "resources.jsonl").stat().st_size > 0)
        self.assertEqual(sha256(FIXTURE), before)

    def test_guarded_command_timeout_preserves_failure(self):
        with tempfile.TemporaryDirectory() as temp:
            output = Path(temp) / "timeout"
            result = subprocess.run([sys.executable, str(HERE / "guard_command.py"), "--output", str(output),
                "--timeout", ".1", "--", sys.executable, "-c", "import time; time.sleep(10)"],
                capture_output=True, text=True, timeout=20)
            self.assertEqual(result.returncode, 1, result.stderr)
            summary = json.loads((output / "summary.json").read_text())
            self.assertEqual(summary["status"], "ABORTED")
            self.assertEqual(summary["error"], "conversion_timeout")


if __name__ == "__main__":
    unittest.main(verbosity=2)
