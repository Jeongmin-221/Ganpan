"""One bounded 8-way phase/model on an already authorized device; never downloads.

Development:10 fixed inputs/condition. Holdout:28 new inputs only for protocol-
successful development conditions. Latin rotation balances A/B/C/D request order.
No automatic quality scores, reference prompting, output correction or retries.
"""
import argparse
from datetime import datetime,timezone
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import time
import sys

ROOT=Path(__file__).resolve().parents[1]
PACKAGE='com.traversation.traversation_model_lab'


def remaining_requests(previous,codes,cases,phase,resume=False,retry_cancelled=False):
    attempted={}
    for r in previous:
        if r.get('kind')=='optimization' and r.get('split')==phase and r.get('experimentId') in codes:
            attempted.setdefault((r['experimentId'],r['inputId']),[]).append(r)
    if attempted and not resume:raise RuntimeError('This phase/model already has attempts. Use explicit --resume; completed results will never be rerun.')
    if retry_cancelled and not resume:raise ValueError('--retry-cancelled requires explicit --resume')
    pending=set();cancelled=[]
    for code in codes:
        for case in cases:
            pair=(code,case['id']);old=attempted.get(pair,[])
            if not old:pending.add(pair)
            elif retry_cancelled and all(r['status']=='cancelled' for r in old):
                pending.add(pair);cancelled.extend(r['id'] for r in old)
    return pending,cancelled


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--serial',required=True)
    p.add_argument('--session',default='optimization-8way-2026-11-03-v1')
    p.add_argument('--model',required=True,choices=['HY','TG'])
    p.add_argument('--phase',required=True,choices=['development','holdout'])
    p.add_argument('--dart',required=True,type=Path)
    p.add_argument('--offline',action='store_true')
    p.add_argument('--resume',action='store_true',help='Continue only unattempted requests; preserve earlier rows/logs')
    p.add_argument('--retry-cancelled',action='store_true',help='With --resume, submit only previously user-cancelled requests once again')
    p.add_argument('--thermal-guard',action='store_true',help='Between requests, wait at most60s if Android thermal status>=3, then preserve/pause')
    a=p.parse_args()
    if not re.fullmatch(r'[A-Za-z0-9._:-]+',a.serial) or not re.fullmatch(r'[A-Za-z0-9._-]+',a.session):raise ValueError('Invalid serial/session')
    assets=ROOT/'assets/optimization'
    raw={n:(assets/(n+'.json')).read_bytes().decode('utf-8') for n in ['definition','glossary','development','holdout','dataset-lock']}
    lock=json.loads(raw['dataset-lock'])
    for n,sha in lock['files'].items():
        if hashlib.file_digest((assets/n).open('rb'),'sha256').hexdigest()!=sha:raise ValueError('Frozen dataset changed')
    definition=json.loads(raw['definition']);suite=definition['suiteId']
    asset_sha=hashlib.sha256(json.dumps(raw,ensure_ascii=False,separators=(',',':')).encode()).hexdigest()
    sdk=Path(os.environ.get('ANDROID_SDK_ROOT',str(Path.home()/'AppData/Local/Android/Sdk')))
    adb=str(sdk/'platform-tools/adb.exe')
    devices=subprocess.check_output([adb,'devices'],timeout=15).decode()
    if not any(s.split()==[a.serial,'device'] for s in devices.splitlines()):raise RuntimeError('Explicit device is not connected/authorized')
    out=ROOT/'results'/a.session;out.mkdir(parents=True,exist_ok=True)
    ws=json.loads((out/'connection.json').read_text(encoding='utf-8'))['ws']
    base=[str(a.dart),'--packages='+str(ROOT/'.dart_tool/package_config.json'),str(ROOT/'tool/device_driver.dart'),ws]
    stamp=datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%SZ')
    log=out/f'{a.model}-{a.phase}-{stamp}.json'
    if log.exists():raise RuntimeError('Refusing to overwrite run log')
    data={'suiteId':suite,'model':a.model,'phase':a.phase,'startedUtc':stamp,'assetsSha256':asset_sha,'calls':[],
          'order':'Each input rotates ABCD/BCDA/CDAB/DABC; one request per condition; no automatic retries',
          'qualityAssessment':None,'offlineRequested':a.offline}
    def save():log.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    def sh(*args):return subprocess.check_output([adb,'-s',a.serial,'shell',*args],timeout=40).decode('utf-8',errors='replace').strip()
    proof=json.loads((ROOT/'verification'/suite/'build-proof.json').read_text(encoding='utf-8'))
    for file,sha in proof['appSourceSha256'].items():
        if hashlib.file_digest((ROOT/file).open('rb'),'sha256').hexdigest()!=sha:raise RuntimeError('App sources changed after verified build')
    apk=ROOT/'build/app/outputs/flutter-apk/app-debug.apk'
    if hashlib.file_digest(apk.open('rb'),'sha256').hexdigest()!=proof['apkSha256']:raise RuntimeError('Local APK differs from build proof')
    installed=sh('pm','path',PACKAGE)
    if not installed.startswith('package:/data/app/') or not installed.endswith('/base.apk') or '\n' in installed:raise RuntimeError('Unexpected Lab package path')
    device_sha=sh('sha256sum',installed.removeprefix('package:')).split()[0]
    if device_sha!=proof['apkSha256']:raise RuntimeError('Installed Lab differs from verified optimization APK')
    data['apkSha256']=device_sha
    def call(*args,required=True):
        r=subprocess.run(base+list(args),capture_output=True,text=True,encoding='utf-8',timeout=200)
        v=json.loads(r.stdout.strip().splitlines()[-1]) if r.stdout.strip() else {'ok':False,'error':r.stderr[-1800:]}
        data['calls'].append({'action':args[0],'arguments':list(args[1:]),'exitCode':r.returncode,'result':v});save()
        if required and (r.returncode or v.get('ok') is not True):raise RuntimeError(str(v.get('status') or v.get('error')))
        return v
    def journal():
        path=f'files/model-lab/{suite}/results.jsonl'
        # exec-out may return exit0 with cat's error in stdout. Probe with shell-v2 first.
        exists=subprocess.run([adb,'-s',a.serial,'shell','run-as',PACKAGE,'test','-f',path],capture_output=True,timeout=40)
        if exists.returncode==1 and not exists.stdout.strip() and not exists.stderr.strip():return b'',[]
        if exists.returncode:raise RuntimeError('Cannot inspect the experiment journal without losing evidence')
        r=subprocess.run([adb,'-s',a.serial,'exec-out','run-as',PACKAGE,'cat',path],capture_output=True,timeout=40)
        if r.returncode:
            if b'No such file' in r.stderr:return b'',[]
            raise RuntimeError('Cannot preserve the experiment journal: '+r.stderr.decode('utf-8',errors='replace'))
        return r.stdout,[json.loads(s) for s in r.stdout.decode('utf-8').splitlines() if s.strip()]
    old_sha=sh('run-as',PACKAGE,'sha256sum','files/model-lab/results.jsonl').split()[0]
    data['legacyJournalSha256Before']=old_sha
    _,previous=journal()
    codes=[a.model+'-'+m for m in 'ABCD']
    cases=json.loads(raw[a.phase])['cases']
    if a.phase=='holdout':
        eligible=[];reasons={}
        for code in codes:
            rows=[r for r in previous if r.get('kind')=='optimization' and r.get('split')=='development' and r.get('experimentId')==code]
            latest={r['inputId']:r for r in rows}
            passed=len(latest)==10 and all(r['status']=='ok' for r in latest.values())
            if passed:eligible.append(code)
            else:reasons[code]='Development did not complete 10 protocol-successful inputs; quality is separately unevaluated'
        codes=eligible;data['excludedConditions']=reasons
        # Source/rule lock is created before any held-out output is requested.
        sources=['lib/optimization_suite.dart','lib/translation_adapters.dart','lib/lab_controller.dart']
        hashes={f:hashlib.file_digest((ROOT/f).open('rb'),'sha256').hexdigest() for f in sources}
        frozen=out/'holdout-code-lock.json'
        if frozen.exists():
            if json.loads(frozen.read_text(encoding='utf-8'))['sources']!=hashes:raise RuntimeError('Rules changed after holdout began')
        else:frozen.write_text(json.dumps({'frozenBeforeHoldout':True,'atUtc':datetime.now(timezone.utc).isoformat(),'sources':hashes,'assetsSha256':asset_sha},indent=2)+'\n',encoding='utf-8')
    pending,retry_ids=remaining_requests(previous,codes,cases,a.phase,a.resume,a.retry_cancelled)
    data['conditions']=codes
    data['resume']={'explicit':a.resume,'retryCancelledExplicit':a.retry_cancelled,'cancelledOriginalRowIds':retry_ids,
        'previousAttemptRowIds':[r['id'] for r in previous if r.get('kind')=='optimization' and r.get('split')==a.phase and r.get('experimentId') in codes],
        'remainingRequestsPlanned':len(pending)}
    data['thermalGuard']={'enabled':a.thermal_guard,'pauseAtOrAboveStatus':3,'maxWaitSeconds':60,'observations':[]}
    save()
    if not pending:print('No remaining eligible requests; no model loaded or inference performed');return
    def thermal_slot(code,input_id):
        if not a.thermal_guard:return True
        for waited in range(0,61,10):
            text=sh('dumpsys','thermalservice')
            found=re.search(r'^Thermal Status:\s*(\d+)',text,re.MULTILINE)
            level=int(found.group(1)) if found else None
            data['thermalGuard']['observations'].append({'atUtc':datetime.now(timezone.utc).isoformat(),'experimentId':code,'inputId':input_id,'waitedSeconds':waited,'thermalStatus':level});save()
            if level is None:raise RuntimeError('Thermal guard cannot verify current Android status; no next request sent')
            if level<3:return True
            print('THERMAL WAIT',level,'waited',waited,'seconds; no inference active',flush=True)
            if waited==60:
                data['thermalPausedReason']='Android thermal status stayed >=3 for60s; remaining requests preserved';save();return False
            time.sleep(10)
        return False
    radios=None
    thermally_paused=False
    try:
        status=call('status')
        if status.get('optimizationAssetsSha256')!=asset_sha:raise RuntimeError('Installed assets differ from frozen host fixtures')
        if a.offline:
            radios={k:sh('settings','get','global',k) for k in ['wifi_on','mobile_data']}
            if not set(radios.values())<={'0','1'}:raise RuntimeError('Unknown radio settings; cannot safely restore')
            data['radiosBefore']=radios
            sh('svc','wifi','disable');sh('svc','data','disable')
            for _ in range(10):
                active=[s.strip() for s in sh('dumpsys','connectivity').splitlines() if 'Active default network:' in s]
                if active==['Active default network: none']:break
                time.sleep(1)
            if active!=['Active default network: none']:raise RuntimeError('Offline state not confirmed')
            data['activeDefaultNetwork']=active
        if not thermal_slot('model-load',''):
            thermally_paused=True
            return
        load=call('opt-load',a.model)
        data['loadRowId']=load['lastOptimizationResult']['id'];save()
        stopped={};failures={code:0 for code in codes}
        for index,c in enumerate(cases):
            order='ABCD'[index%4:]+'ABCD'[:index%4]
            for method in order:
                code=a.model+'-'+method
                if code not in codes or code in stopped or (code,c['id']) not in pending:continue
                if not thermal_slot(code,c['id']):
                    thermally_paused=True;break
                value=call('opt-run',code,c['id'],required=False)
                row=value.get('lastOptimizationResult') or {}
                if row.get('inputId')!=c['id'] or row.get('experimentId')!=code:
                    data['modelAbortedReason']='No matching committed result; model/driver failure, no further inference requests'
                    stopped.update({other:data['modelAbortedReason'] for other in codes})
                    save();break
                ok=row.get('status')=='ok'
                failures[code]=0 if ok else failures[code]+1
                print(code,c['id'],row.get('status'),f"{row.get('inferenceMs',0):.1f}ms",flush=True)
                if failures[code]>=3:
                    stopped[code]='Three consecutive failed attempts in this condition; bounded stop, raw outputs retained'
                    print('STOP CONDITION',code,stopped[code],flush=True)
            data['stoppedConditions']=stopped;save()
            if thermally_paused:break
        data['pausedUtc' if thermally_paused else 'completedUtc']=datetime.now(timezone.utc).isoformat()
    finally:
        try:call('release',required=False)
        finally:
            if radios is not None and set(radios.values())<={'0','1'}:
                sh('svc','wifi','enable' if radios['wifi_on']=='1' else 'disable');sh('svc','data','enable' if radios['mobile_data']=='1' else 'disable')
                data['radiosRestored']={k:sh('settings','get','global',k) for k in radios}
            payload,rows=journal();(out/f'journal-{a.model}-{a.phase}-{stamp}.jsonl').write_bytes(payload)
            after=sh('run-as',PACKAGE,'sha256sum','files/model-lab/results.jsonl').split()[0]
            data['legacyJournalSha256After']=after;save()
            if after!=old_sha:raise RuntimeError('Legacy journal changed; keep all data and investigate')
            print('Saved',log.name,'experiment rows',len(rows),'legacy journal unchanged',flush=True)
        if thermally_paused:sys.exit(3)


if __name__=='__main__':main()
