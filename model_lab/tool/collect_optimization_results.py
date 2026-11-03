"""Read-only collection of the independent Lab's real optimization evidence.

Requires the explicit authorized USB device and a new output directory. Never
collects auth URLs, other app data, model weights or audio; raw journal unchanged.
"""
import argparse
from datetime import datetime,timezone
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess

ROOT=Path(__file__).resolve().parents[1]
PACKAGE='com.traversation.traversation_model_lab'


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--serial',required=True)
    p.add_argument('--session',default='optimization-8way-2026-11-03-v1')
    p.add_argument('--out',required=True,type=Path)
    a=p.parse_args()
    if not re.fullmatch(r'[A-Za-z0-9._:-]+',a.serial) or not re.fullmatch(r'[A-Za-z0-9._-]+',a.session):raise ValueError('Invalid serial/session')
    if a.out.exists() and any(a.out.iterdir()):raise ValueError('Use a new evidence folder; old results are immutable')
    sdk=Path(os.environ.get('ANDROID_SDK_ROOT',str(Path.home()/'AppData/Local/Android/Sdk')))
    adb=str(sdk/'platform-tools/adb.exe')
    devices=subprocess.check_output([adb,'devices'],timeout=15).decode()
    if not any(s.split()==[a.serial,'device'] for s in devices.splitlines()):raise RuntimeError('Explicit device must already be authorized')
    suite=json.loads((ROOT/'assets/optimization/definition.json').read_text(encoding='utf-8'))['suiteId']
    raw=subprocess.check_output([adb,'-s',a.serial,'exec-out','run-as',PACKAGE,'cat',f'files/model-lab/{suite}/results.jsonl'],timeout=40)
    rows=[json.loads(s) for s in raw.decode('utf-8').splitlines() if s.strip()]
    assert rows and all(r.get('suiteId')==suite or r.get('kind')=='assessment' for r in rows)
    assert b'ws://127.0.0.1:' not in raw and a.serial.encode() not in raw
    out=ROOT/'results'/a.session
    sessions=[]
    for f in sorted(out.glob('*-development-*.json'))+sorted(out.glob('*-holdout-*.json')):
        d=json.loads(f.read_text(encoding='utf-8'))
        if d.get('suiteId')!=suite:continue
        clean={k:v for k,v in d.items() if k!='calls'}
        clean['sourceLog']=f.name
        clean['operations']=[]
        for c in d['calls']:
            if c['action'] not in ['opt-load','opt-run']:continue
            r=c['result'].get('lastOptimizationResult') or {}
            clean['operations'].append({'action':c['action'],'rowId':r.get('id'),'experimentId':r.get('experimentId'),'inputId':r.get('inputId'),'status':r.get('status'),'exitCode':c['exitCode']})
        sessions.append(clean)
    def sh(*args):return subprocess.check_output([adb,'-s',a.serial,'shell',*args],timeout=35).decode().strip()
    legacy=sh('run-as',PACKAGE,'sha256sum','files/model-lab/results.jsonl').split()[0]
    expected=hashlib.file_digest((ROOT/'verification/device-results-2026-11-02.jsonl').open('rb'),'sha256').hexdigest()
    assert legacy==expected,'Legacy journal changed; preserve and inspect before reporting'
    path=sh('pm','path',PACKAGE)
    assert path.startswith('package:/data/app/') and path.endswith('/base.apk') and '\n' not in path
    digest=sh('sha256sum',path.removeprefix('package:')).split()[0]
    expected_apk=json.loads((ROOT/'verification'/suite/'build-proof.json').read_text())['apkSha256']
    assert digest==expected_apk
    a.out.mkdir(parents=True,exist_ok=True)
    (a.out/'journal.jsonl').write_bytes(raw)
    (a.out/'sessions.json').write_text(json.dumps(sessions,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    for source,target in [('holdout-code-lock.json','holdout-code-lock.json'),('development-protocol-audit.json','protocol-audit.json')]:
        f=out/source
        if f.exists():(a.out/target).write_bytes(f.read_bytes())
    proof={'atUtc':datetime.now(timezone.utc).isoformat(),'suiteId':suite,'package':PACKAGE,
        'installedApkSha256':digest,'matchesVerifiedBuild':True,'journalSha256':hashlib.sha256(raw).hexdigest(),
        'journalRows':len(rows),'inferenceRequests':sum(r.get('kind')=='optimization' for r in rows),
        'modelLoadRows':sum(r.get('kind')=='model-load' for r in rows),'legacyJournalSha256':legacy,
        'legacy299RowsByteIdentical':True,'scope':'Read-only Lab collection; auth, serial, weights/audio and unrelated processes omitted'}
    (a.out/'device-proof.json').write_text(json.dumps(proof,indent=2)+'\n',encoding='utf-8')
    print('Collected',len(rows),'real rows and',len(sessions),'sessions; installed APK and immutable legacy journal verified')


if __name__=='__main__':main()
