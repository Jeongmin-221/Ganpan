"""Read-only inventory. No network, package installation, or configuration changes."""
import argparse
import ctypes
import datetime as dt
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys
import time


def command(argv):
    try:
        result = subprocess.run(argv, capture_output=True, text=True,
                                encoding="utf-8", errors="replace", timeout=12)
        return {"status": "OK" if result.returncode == 0 else "UNAVAILABLE",
                "returncode": result.returncode,
                "stdout": result.stdout.strip(), "stderr": result.stderr.strip()}
    except (OSError, subprocess.TimeoutExpired) as exc:
        return {"status": "UNAVAILABLE", "error": str(exc)}


def memory():
    if platform.system() == "Linux":
        fields = dict(line.split(":", 1) for line in Path("/proc/meminfo").read_text().splitlines())
        return {key: int(fields[key].split()[0]) * 1024
                for key in ("MemTotal", "MemAvailable", "SwapTotal", "SwapFree")}
    if platform.system() == "Windows":
        class MemoryStatus(ctypes.Structure):
            _fields_ = [("length", ctypes.c_ulong), ("load", ctypes.c_ulong)] + [
                (key, ctypes.c_ulonglong) for key in (
                    "total_physical", "available_physical", "total_pagefile",
                    "available_pagefile", "total_virtual", "available_virtual", "reserved")]
        state = MemoryStatus()
        state.length = ctypes.sizeof(state)
        if not ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(state)):
            raise OSError("GlobalMemoryStatusEx failed")
        return {"MemTotal": state.total_physical, "MemAvailable": state.available_physical,
                "memory_load_percent": state.load}
    return {"status": "UNAVAILABLE"}


def cpu_utilization():
    if platform.system() == "Linux":
        def read():
            values = list(map(int, Path("/proc/stat").read_text().splitlines()[0].split()[1:9]))
            return sum(values), values[3] + values[4]
        total0, idle0 = read()
        time.sleep(1)
        total1, idle1 = read()
        return {"system_percent": 100 * (1 - (idle1-idle0) / max(1, total1-total0)),
                "sample_seconds": 1}
    return command(["powershell", "-NoProfile", "-Command",
                    "Get-CimInstance Win32_Processor | Select-Object LoadPercentage | ConvertTo-Json"])


def inventory(scope):
    windows = platform.system() == "Windows"
    info = {
        "schema_version": 1, "scope": scope,
        "captured_at_utc": dt.datetime.now(dt.timezone.utc).isoformat(),
        "os": platform.platform(), "architecture": platform.machine(),
        "python": sys.version, "logical_threads": os.cpu_count(),
        "ram_bytes": memory(),
        "disk_at_output_workspace_bytes": dict(zip(("total", "used", "free"), shutil.disk_usage(Path.cwd()))),
        "cpu_utilization": cpu_utilization(),
        "cpu": command(["powershell", "-NoProfile", "-Command",
                        "Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors | ConvertTo-Json"])
               if windows else command(["lscpu", "--json"]),
        "gpu": command(["nvidia-smi", "--query-gpu=index,name,driver_version,memory.total,memory.free,memory.used,utilization.gpu,utilization.memory", "--format=csv,nounits"]),
        "nvidia_smi": command(["nvidia-smi"]),
        "gpu_compute_capability": command(["nvidia-smi", "--query-gpu=compute_cap", "--format=csv,noheader"]),
        "cuda_compiler": command(["nvcc", "--version"]),
        "docker_client": command(["docker", "--version"]),
        "docker_daemon": command(["docker", "info", "--format", "{{.ServerVersion}}"]),
        "cmake": command(["cmake", "--version"]),
        "notes": ["nvidia-smi CUDA Version is driver capability, not proof of installed CUDA libraries or successful inference.",
                  "No CUDA execution probe or model load was performed by this inventory.",
                  "Missing tools and permission failures are UNAVAILABLE, not evidence of unsupported hardware."]}
    return info


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--scope", choices=["home-server", "workstation"], required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("x", encoding="utf-8") as file:
        json.dump(inventory(args.scope), file, indent=2, ensure_ascii=False)
        file.write("\n")
    print(args.output)


if __name__ == "__main__":
    main()
