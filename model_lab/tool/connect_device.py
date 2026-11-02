"""Connect only an explicitly authorized device to the independent debug Lab.

--install verifies the APK package before replacing it, retaining its app data.
VM authentication URLs stay in the ignored results folder, never in reports.
"""
import argparse
import json
import os
import re
import subprocess
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = "com.traversation.traversation_model_lab"


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--serial", required=True)
    p.add_argument("--install", action="store_true")
    p.add_argument("--session", default="2026-11-02-device")
    args = p.parse_args()
    sdk = Path(os.environ.get("ANDROID_SDK_ROOT", str(Path.home()/"AppData/Local/Android/Sdk")))
    adb = str(sdk/"platform-tools/adb.exe")
    if not re.fullmatch(r"[A-Za-z0-9._:-]+", args.serial) or not re.fullmatch(r"[A-Za-z0-9._-]+", args.session):
        raise ValueError("Invalid explicit serial/session")
    def run(*items):
        return subprocess.check_output([adb,"-s",args.serial,*items],cwd=ROOT,timeout=65).decode("utf-8",errors="replace").strip()
    devices = subprocess.check_output([adb,"devices"],timeout=15).decode()
    if not any(line.split()==[args.serial,"device"] for line in devices.splitlines()):
        raise RuntimeError("Specified device is not connected and authorized; no install attempted")
    if args.install:
        apk = ROOT/"build/app/outputs/flutter-apk/app-debug.apk"
        aapt = sdk/"build-tools/35.0.0/aapt.exe"
        # aapt/adb on Windows accept ASCII relative paths reliably in Unicode workspaces.
        relative_apk = apk.relative_to(ROOT).as_posix()
        badging = subprocess.check_output([str(aapt),"dump","badging",relative_apk],cwd=ROOT,timeout=20).decode("utf-8",errors="replace")
        if not badging.startswith("package: name='"+PACKAGE+"'"):
            raise RuntimeError("Refusing to install a different app package")
        print(run("install","-r",relative_apk),flush=True)
    print(run("shell","am","start","-n",PACKAGE+"/.MainActivity"),flush=True)
    for _ in range(20):
        try:
            pid = run("shell","pidof",PACKAGE)
        except subprocess.CalledProcessError:
            time.sleep(.5)
            continue
        logs = run("logcat","-d","-t","300","--pid="+pid)
        matches = re.findall(r"Dart VM service is listening on (http://127.0.0.1:(\d+)/[^\s]+)",logs)
        if matches:
            break
        time.sleep(.5)
    else:
        raise RuntimeError("Lab did not expose a debug VM service; inspect the app")
    url, device_port = matches[-1]
    host_port = run("forward","tcp:0","tcp:"+device_port)
    ws = url.replace("http://127.0.0.1:"+device_port,"ws://127.0.0.1:"+host_port)+"ws"
    dest = ROOT/"results"/args.session
    dest.mkdir(parents=True,exist_ok=True)
    (dest/"connection.json").write_text(json.dumps({"ws":ws,"hostPort":host_port,"devicePort":device_port,"pid":pid}),encoding="utf-8")
    print("Authorized debug Lab connected; PID",pid,"connection metadata:",dest/"connection.json")


if __name__ == "__main__":
    main()
