"""Bounded, explicit-device corpus runner through the Lab's authenticated VM service.

Never downloads a model, installs another package or clears app data. --offline
temporarily disables Wi-Fi/mobile data, requires no active default network and
restores both radios in finally. Raw logs and auth URLs stay under ignored results/.
"""
import argparse
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import subprocess
import time

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = 'com.traversation.traversation_model_lab'


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--serial', required=True)
    p.add_argument('--session', default='2026-11-02-device')
    p.add_argument('--engine', required=True, choices=['mlkit', 'mozilla', 'hy-mt2-q4', 'translategemma', 'google-tts', 'samsung-tts', 'supertonic3'])
    p.add_argument('--phase', choices=['smoke', 'full'], default='smoke')
    p.add_argument('--offline', action='store_true')
    p.add_argument('--repeats', type=int, default=0, help='0..5 extra calls of the same first input for warm latency')
    p.add_argument('--dart', type=Path, required=True, help='Explicit current Flutter Dart SDK executable')
    a = p.parse_args()
    if not re.fullmatch(r'[A-Za-z0-9._:-]+', a.serial) or not re.fullmatch(r'[A-Za-z0-9._-]+', a.session):
        raise ValueError('Invalid serial/session')
    if not 0 <= a.repeats <= 5:
        raise ValueError('Repeat count must be bounded at 0..5')
    sdk = Path(os.environ.get('ANDROID_SDK_ROOT', str(Path.home()/'AppData/Local/Android/Sdk')))
    adb = str(sdk/'platform-tools/adb.exe')
    devices = subprocess.check_output([adb, 'devices'], timeout=15).decode()
    if not any(line.split() == [a.serial, 'device'] for line in devices.splitlines()):
        raise RuntimeError('Only the explicitly connected, authorized device is allowed')
    out = ROOT/'results'/a.session
    ws = json.loads((out/'connection.json').read_text(encoding='utf-8'))['ws']
    base = [str(a.dart), '--packages='+str(ROOT/'.dart_tool/package_config.json'), str(ROOT/'tool/device_driver.dart'), ws]
    stamp = datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%SZ')
    log = out/f'{a.engine}-{a.phase}-{stamp}.json'
    data = {'engine': a.engine, 'phase': a.phase, 'offlineRequested': a.offline, 'startedUtc': stamp, 'calls': []}

    def save():
        log.write_text(json.dumps(data, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')

    def shell(*args):
        return subprocess.check_output([adb, '-s', a.serial, 'shell', *args], timeout=35).decode('utf-8', errors='replace').strip()

    def call(*args):
        r = subprocess.run(base+list(args), capture_output=True, text=True, encoding='utf-8', timeout=200)
        lines = r.stdout.strip().splitlines()
        value = json.loads(lines[-1]) if lines else {'ok': False, 'error': r.stderr[-1500:]}
        data['calls'].append({'action': args[0], 'inputId': args[2] if args[0] == 'translate' else args[1] if args[0] == 'synthesize' else None, 'result': value})
        save()
        if r.returncode or value.get('ok') is not True:
            raise RuntimeError(f'{args[0]} failed: '+str(value.get('error') or value.get('status')))
        return value

    def memory(label):
        try:
            raw=shell('dumpsys','meminfo',PACKAGE)
            (out/f'{a.engine}-{a.phase}-{stamp}-{label}-meminfo.txt').write_text(raw,encoding='utf-8')
            match=re.search(r'TOTAL PSS:\s*(\d+)',raw)
            data[label+'AppPssKiB']=int(match.group(1)) if match else None
            related=[]
            if a.engine=='mozilla' and label=='loaded':
                services=shell('dumpsys','activity','services')
                for block in re.split(r'\n  \* ServiceRecord',services):
                    if ('packageName='+PACKAGE not in block or 'SandboxedProcessService' not in block
                        or not re.search(r'Client AppBindRecord[^\n]*'+re.escape(PACKAGE),block)):
                        continue
                    target=re.search(r'app=ProcessRecord\{\S+ (\d+):com\.google\.android\.webview:',block)
                    if target:
                        related.append(('Lab-associated WebView renderer',target.group(1)))
            if a.engine=='google-tts':
                related.append(('Google TTS shared service process','com.google.android.tts'))
            for scope,target in related:
                other=shell('dumpsys','meminfo',target)
                (out/f'{a.engine}-{a.phase}-{stamp}-{label}-{target}-meminfo.txt').write_text(other,encoding='utf-8')
                found=re.search(r'TOTAL PSS:\s*(\d+)',other)
                data.setdefault(label+'RelatedProcesses',[]).append({'scope':scope,'target':target,'pssKiB':int(found.group(1)) if found else None})
        except (subprocess.SubprocessError,OSError) as error:
            data[label+'MemoryError']=type(error).__name__

    radios = None
    try:
        call('select-speech' if a.engine.endswith('tts') or a.engine == 'supertonic3' else 'select-translation', a.engine)
        memory('before')
        if a.offline:
            radios = {'wifi_on': shell('settings', 'get', 'global', 'wifi_on'), 'mobile_data': shell('settings', 'get', 'global', 'mobile_data')}
            if not set(radios.values()) <= {'0', '1'}:
                raise RuntimeError('Cannot safely restore unknown radio settings')
            data['radiosBefore'] = radios
            shell('svc', 'wifi', 'disable')
            shell('svc', 'data', 'disable')
            for _ in range(10):
                active = [s.strip() for s in shell('dumpsys', 'connectivity').splitlines() if 'Active default network:' in s]
                if active == ['Active default network: none']:
                    break
                time.sleep(1)
            if active != ['Active default network: none']:
                raise RuntimeError('Offline was not confirmed; no corpus was run')
            data['activeDefaultNetwork'] = active
            save()
        corpus = json.loads((ROOT/'assets/corpus.json').read_text(encoding='utf-8'))
        if a.engine.endswith('tts') or a.engine == 'supertonic3':
            call('voices')
            rows = corpus['speech']
            if a.phase == 'smoke':
                rows = [r for r in rows if r['id'] in {'TT01', 'TT02', 'TT05', 'TT08', 'TT16'}]
            for r in rows:
                call('synthesize', r['id'], r['source'])
                print(a.engine, r['id'], 'ok', flush=True)
            for _ in range(a.repeats):
                call('synthesize', rows[0]['id'], rows[0]['source'])
        else:
            rows = corpus['translations']
            if a.phase == 'smoke':
                ids = {'D13-TR01','D13-TR02','D13-TR03','MT03-en-ko','MT08-en-ko','MT08-ko-en','SUP01-en-ko','SUP02-ko-en'}
                rows = [r for r in rows if r['id'] in ids]
            rows = sorted(rows, key=lambda r: r['fromKorean'])
            if a.engine in {'hy-mt2-q4', 'translategemma'}:
                call('load')
            direction = None
            for r in rows:
                d = 'ko-en' if r['fromKorean'] else 'en-ko'
                if a.engine == 'mozilla' and d != direction:
                    call('load', d)
                direction = d
                call('translate', d, r['id'], r['source'])
                print(a.engine, r['id'], 'ok', flush=True)
                if r is rows[0]:
                    for _ in range(a.repeats):
                        call('translate', d, r['id'], r['source'])
        data['completedUtc'] = datetime.now(timezone.utc).isoformat()
    finally:
        try:
            memory('loaded')
            call('release')
            memory('released')
        finally:
            if radios is not None and set(radios.values()) <= {'0','1'}:
                shell('svc', 'wifi', 'enable' if radios['wifi_on'] == '1' else 'disable')
                shell('svc', 'data', 'enable' if radios['mobile_data'] == '1' else 'disable')
                data['radiosRestored'] = {'wifi_on': shell('settings','get','global','wifi_on'), 'mobile_data': shell('settings','get','global','mobile_data')}
            raw = subprocess.check_output([adb, '-s', a.serial, 'exec-out', 'run-as', PACKAGE, 'cat', 'files/model-lab/results.jsonl'], timeout=35)
            (out/'results-current.jsonl').write_bytes(raw)
            save()
            print('Saved', log.name, flush=True)


if __name__ == '__main__':
    main()
