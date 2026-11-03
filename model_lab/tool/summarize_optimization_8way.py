"""Summarize only real, separate 8-way JSONL. Human comparison counts stay null.

No Android/network/model invocation. Does not overwrite earlier output folders.
String changes are objective differences, never a quality-improvement score.
"""
import argparse
import csv
from collections import defaultdict
import json
from pathlib import Path
import statistics


def summarize(journal, protocol_audit=None):
    records=[];assessments={}
    for line in journal.read_text(encoding='utf-8-sig').splitlines():
        if not line.strip():continue
        r=json.loads(line)
        if r.get('kind')=='assessment':assessments[r['id']]=r
        elif r.get('kind')=='optimization':records.append(r)
    for r in records:
        if r['id'] in assessments:r['assessment']=assessments[r['id']]
    audits={a['rowId']:a for a in (protocol_audit or {}).get('records',[])}
    for r in records:
        r['protocolStatus']=audits.get(r['id'],{}).get('protocolVerdict',r['status'])
        r['protocolAudit']=audits.get(r['id'])
    groups=defaultdict(list)
    for r in records:
        identity=json.dumps({k:r.get(k) for k in ['suiteId','split','experimentId','modelSha256','runtime','parameters','assetsSha256','rulesVersion','device','buildMode']},sort_keys=True,ensure_ascii=False)
        groups[identity].append(r)
    result=[]
    for identity,rows in groups.items():
        group=json.loads(identity);ok=[r for r in rows if r['protocolStatus']=='ok']
        def mean(key,rs=ok):
            values=[r[key] for r in rs if isinstance(r.get(key),(int,float))]
            return statistics.mean(values) if values else None
        pss=[r['peakObservedAppPssKiB'] for r in rows if isinstance(r.get('peakObservedAppPssKiB'),(int,float))]
        temps=[r[k]['batteryTemperatureC'] for r in rows for k in ['startSnapshot','endSnapshot'] if isinstance(r.get(k),dict) and isinstance(r[k].get('batteryTemperatureC'),(int,float))]
        thermal=sorted({r[k]['thermalStatus'] for r in rows for k in ['startSnapshot','endSnapshot'] if isinstance(r.get(k),dict) and isinstance(r[k].get('thermalStatus'),int)})
        reviews=[r['assessment'] for r in rows if isinstance(r.get('assessment'),dict)]
        compared=[r for r in reviews if r.get('versusBaseline') in ['improved','same','worse','uncertain']]
        result.append({**group,'attempts':len(rows),'successes':len(ok),'failedOrCancelled':len(rows)-len(ok),
            'automaticSuccesses':sum(r['status']=='ok' for r in rows),'structuralAuditCount':sum(r['protocolAudit'] is not None for r in rows),
            'meanInferenceMs':mean('inferenceMs'),'meanTotalTranslationMs':mean('totalTranslationMs'),
            'meanPreprocessingMs':mean('preprocessingMs'),'meanPostprocessingMs':mean('postprocessingMs'),
            'meanAllAttemptInferenceMs':mean('inferenceMs',rows),'meanAllAttemptTotalMs':mean('totalTranslationMs',rows),
            'observedMaxAppPssMiB':max(pss)/1024 if pss else None,
            'batteryBroadcastRangeC':[min(temps),max(temps)] if temps else None,'thermalStatus':thermal,
            'contextAppliedInputs':sum(r.get('contextApplied') is True for r in rows),
            'sourceClarifiedInputs':sum(r.get('rewriteRule') is not None for r in rows),
            'validatedTermInputs':sum(bool(r.get('usedTerms')) for r in rows),
            'humanAssessed':len(reviews),'humanComparedWithA':len(compared),
            'improvedCount':sum(r['versusBaseline']=='improved' for r in compared) if compared else None,
            'worseCount':sum(r['versusBaseline']=='worse' for r in compared) if compared else None,
            'qualityWeightedScore':None,
            'scope':'Means compare paired fixed inputs within split; incomplete/failing subsets are not ranked. No human review means no improvement count.'})
    return records,result


def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('journal',type=Path);p.add_argument('--out',type=Path,required=True);p.add_argument('--protocol-audit',type=Path);a=p.parse_args()
    if a.out.exists() and any(a.out.iterdir()):raise ValueError('Use a new output folder to preserve earlier exports')
    a.out.mkdir(parents=True,exist_ok=True)
    audit=json.loads(a.protocol_audit.read_text(encoding='utf-8')) if a.protocol_audit else None
    rows,result=summarize(a.journal,audit)
    (a.out/'summary.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    fields=['id','suiteId','split','inputId','experimentId','engine','modelSha256','input','context','usedTerms','preparedSource','modelInput','rawModelOutput','finalOutput','inferenceMs','preprocessingMs','postprocessingMs','totalTranslationMs','peakObservedAppPssKiB','status','protocolStatus','protocolAudit','error','validation','parameters','assessment']
    with (a.out/'results.csv').open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=fields);w.writeheader()
        for r in rows:w.writerow({k:json.dumps(r.get(k),ensure_ascii=False) if isinstance(r.get(k),(dict,list)) else r.get(k) for k in fields})
    latest={(r['split'],r['inputId'],r['experimentId']):r for r in rows}
    codes=['TG-A','TG-B','TG-C','TG-D','HY-A','HY-B','HY-C','HY-D']
    with (a.out/'same-input-comparison.csv').open('w',encoding='utf-8-sig',newline='') as f:
        fields=['split','inputId','source','context']+[k for code in codes for k in [code+'-raw',code+'-final',code+'-status',code+'-totalMs',code+'-vsA-human']]
        w=csv.DictWriter(f,fieldnames=fields);w.writeheader()
        for split,input_id in sorted({(r['split'],r['inputId']) for r in rows}):
            first=next(r for r in rows if r['split']==split and r['inputId']==input_id)
            item={'split':split,'inputId':input_id,'source':first['input'],'context':first.get('context')}
            for code in codes:
                r=latest.get((split,input_id,code),{})
                item.update({code+'-raw':r.get('rawModelOutput'),code+'-final':r.get('finalOutput'),code+'-status':r.get('protocolStatus','NOT RUN'),code+'-totalMs':r.get('totalTranslationMs'),code+'-vsA-human':(r.get('assessment') or {}).get('versusBaseline')})
            w.writerow(item)
    print('Real optimization rows',len(rows),'cohorts',len(result),'human-comparison counts remain null unless entered')


if __name__=='__main__':main()
