"""Collect this Lab's journal and real WAVs from an explicitly approved USB device.

Never reads other app data, weights or auth URLs. Does not install, delete or
modify device files. Output is local ignored results/, with shareable journal,
session evidence and CSVs under verification/ after review.
"""
import argparse
import csv
import hashlib
import io
import json
import os
from pathlib import Path
import re
import subprocess
import wave

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = 'com.traversation.traversation_model_lab'


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--serial',required=True)
    p.add_argument('--session',default='2026-11-02-device')
    a=p.parse_args()
    if not re.fullmatch(r'[A-Za-z0-9._:-]+',a.serial) or not re.fullmatch(r'[A-Za-z0-9._-]+',a.session):
        raise ValueError('Invalid serial/session')
    sdk=Path(os.environ.get('ANDROID_SDK_ROOT',str(Path.home()/'AppData/Local/Android/Sdk')))
    adb=str(sdk/'platform-tools/adb.exe')
    devices=subprocess.check_output([adb,'devices'],timeout=15).decode()
    if not any(line.split()==[a.serial,'device'] for line in devices.splitlines()):
        raise RuntimeError('Specified device must already be authorized')
    def read(path):
        return subprocess.check_output([adb,'-s',a.serial,'exec-out','run-as',PACKAGE,'cat',path],timeout=45)
    local=ROOT/'results'/a.session;local.mkdir(parents=True,exist_ok=True)
    audio=local/'audio';audio.mkdir(exist_ok=True)
    public=ROOT/'verification'
    raw=read('files/model-lab/results.jsonl')
    rows=[json.loads(s) for s in raw.decode('utf-8').splitlines() if s.strip()]
    (local/'results-current.jsonl').write_bytes(raw)
    # Inputs in this experiment are the public synthetic corpus; no serial/token is in app records.
    assert all('ws://' not in json.dumps(r) and 'HF_TOKEN' not in json.dumps(r) for r in rows)
    (public/'device-results-2026-11-02.jsonl').write_bytes(raw)
    sessions=[]
    for f in sorted(local.glob('*-20*T*Z.json')):
        d=json.loads(f.read_text(encoding='utf-8'))
        if not isinstance(d.get('calls'),list):continue
        evidence={k:v for k,v in d.items() if k!='calls'}
        evidence['sourceLog']=f.name
        evidence['operations']=[{'action':c['action'],'rowId':c['result'].get('lastResult',{}).get('id'),'ok':c['result'].get('ok')} for c in d['calls'] if c['action'] in ('translate','synthesize','load','voices')]
        sessions.append(evidence)
    (public/'device-sessions-2026-11-02.json').write_text(json.dumps(sessions,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    corpus=json.loads((ROOT/'assets/corpus.json').read_text(encoding='utf-8'))
    latest={}
    for r in rows:
        if r.get('status')=='ok' and r.get('kind')=='translation':latest[(r['engine'],r['inputId'])]=r
    engines=['mlkit','mozilla','hy-mt2-q4','translategemma']
    with (public/'translation-comparison-2026-11-02.csv').open('w',encoding='utf-8-sig',newline='') as f:
        fields=['inputId','direction','source','referenceDraft']+[x for e in engines for x in (e,e+'-inferenceMs',e+'-rowId')]+['reviewer','meaningScore','criticalError','notes']
        writer=csv.DictWriter(f,fieldnames=fields);writer.writeheader()
        for c in corpus['translations']:
            record={'inputId':c['id'],'direction':'ko-en' if c['fromKorean'] else 'en-ko','source':c['source'],'referenceDraft':c['referenceDraft']}
            for e in engines:
                r=latest.get((e,c['id']),{})
                record.update({e:r.get('output'),e+'-inferenceMs':r.get('inferenceMs'),e+'-rowId':r.get('id')})
            writer.writerow(record)
    latest_audio={}
    for r in rows:
        if r.get('kind')=='tts' and r.get('status')=='ok' and r.get('audioPath') and r.get('mode')=='synthesize':
            latest_audio[(r['engine'],r['inputId'],r['voice'],r['rate'])]=r
    audio_index=[]
    for key,r in sorted(latest_audio.items()):
        path=r['audioPath']
        prefixes=[f'/data/user/0/{PACKAGE}/files/model-lab/audio/',f'/data/data/{PACKAGE}/files/model-lab/audio/']
        prefix=next((s for s in prefixes if path.startswith(s)),None)
        if not prefix or not re.fullmatch(r'[A-Za-z0-9_.-]+\.wav',path[len(prefix):]):
            raise ValueError('Refusing an audio path outside this Lab sandbox')
        data=read(path)
        digest=hashlib.sha256(data).hexdigest()
        if digest!=r['audioSha256']:raise RuntimeError('WAV differs from journal SHA')
        with wave.open(io.BytesIO(data),'rb') as w:
            info={'sampleRate':w.getframerate(),'channels':w.getnchannels(),'sampleBytes':w.getsampwidth(),'frames':w.getnframes(),'audioSeconds':w.getnframes()/w.getframerate()}
        name='-'.join(str(x) for x in key)+'.wav'
        if not re.fullmatch(r'[A-Za-z0-9_.-]+\.wav',name):raise ValueError('Invalid output filename')
        (audio/name).write_bytes(data)
        audio_index.append({'engine':key[0],'inputId':key[1],'voice':key[2],'rate':key[3],'rowId':r['id'],'file':name,'bytes':len(data),'sha256':digest,**info,'listeningScore':None})
    (public/'audio-index-2026-11-02.json').write_text(json.dumps(audio_index,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print('Collected',len(rows),'real journal rows,',len(sessions),'session logs,',len(audio_index),'SHA-verified WAVs')


if __name__=='__main__':main()
