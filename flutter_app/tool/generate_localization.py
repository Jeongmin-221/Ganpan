from pathlib import Path
import json,re,hashlib
from localization_resources import read_tsv, read_json, validated_translation, content_key, placeholders, plural_arguments
root=Path(__file__).resolve().parents[1]
inv=list(json.loads((root/'tool/english_inventory.json').read_text(encoding='utf8')))
translations={int(key):values for key,values in read_tsv(root/'tool/translations.tsv',3).items()}
# These are internal diagnostics, romanization, or compound widgets localized at their source.
excluded=set(range(570))-set(translations)
extra=[
 ('BUS','公交','バス','버스'),
 ('next {p0}','下次 {p0}','次回 {p0}','다음 {p0}'),

 ('REVISIT','复习','もう一度','다시 보기'),
 ('CONTINUE','继续','続ける','이어서'),
 ('START','开始','始める','시작'),
 ('{p0} / {p1} stages','{p0} / {p1}关','{p0} / {p1}ステージ','스테이지 {p0} / {p1}개'),
 ('{p0} milestones','{p0}个里程碑','達成{p0}件','이정표 {p0}개'),

 ('{p0} cards','{p0}张卡片','カード{p0}枚','카드 {p0}개'),
 ('{p0} items','{p0}项','{p0}項目','항목 {p0}개'),
 ('{p0} words','{p0}个单词','単語{p0}個','단어 {p0}개'),
 ('{p0} known','已掌握{p0}个','{p0}個を覚えた','암기 {p0}개'),
 ('{p0} signs · about {p1} min','{p0}个招牌 · 约{p1}分钟','看板{p0}個 · 約{p1}分','간판 {p0}개 · 약 {p1}분'),
 ('{p0} sign · {p1} word','{p0}个招牌 · {p1}个单词','看板{p0}個 · 単語{p1}個','간판 {p0}개 · 단어 {p1}개'),
 ('{p0} sign · {p1} words','{p0}个招牌 · {p1}个单词','看板{p0}個 · 単語{p1}個','간판 {p0}개 · 단어 {p1}개'),
 ('{p0} signs · {p1} word','{p0}个招牌 · {p1}个单词','看板{p0}個 · 単語{p1}個','간판 {p0}개 · 단어 {p1}개'),
 ('{p0} signs · {p1} words','{p0}个招牌 · {p1}个单词','看板{p0}個 · 単語{p1}個','간판 {p0}개 · 단어 {p1}개'),

 ('112 · Police','112 · 警察','112 · 警察','112 · 경찰'),
 ('119 · Fire & ambulance','119 · 消防与急救','119 · 消防・救急','119 · 소방·구급'),
 ('{p0} results','{p0}次结果','結果{p0}件','결과 {p0}개'),
 ('{p0} / {p1} correct','答对{p0} / {p1}','{p0} / {p1}問正解','{p0} / {p1}개 정답'),

 ('Language','语言','言語','표시 언어'),
 ('Language could not be saved. Please retry.','无法保存语言设置，请重试。','言語を保存できません。再試行してください。','언어 설정을 저장하지 못했습니다. 다시 시도해 주세요.'),
 ('Complete the Korean phrase.','补全韩语表达。','韓国語の表現を完成させてください。','빈칸에 들어갈 한국어를 고르세요.'),
 ('Correct answer','正确答案','正解','정답'),
 ('Learning','学习中','学習中','학습 중'),
 ('Saved {p0}','保存于{p0}','保存日 {p0}','저장일 {p0}'),
 ('{p0} of {p1}','{p0} / {p1}','{p0} / {p1}','{p0} / {p1}'),
 ('{p0} / {p1} complete','已完成{p0} / {p1}','{p0} / {p1}完了','{p0} / {p1}개 완료'),
 ('{p0}% · {p1} / {p2} correct','{p0}% · 答对{p1} / {p2}','{p0}% · {p1} / {p2}問正解','{p0}% · {p1} / {p2}개 정답'),
 ('locked','未解锁','ロック中','잠김'),('available','可学习','学習可能','학습 가능'),('inProgress','学习中','学習中','진행 중'),('completed','已完成','完了','완료'),
 ('learn','学习','学習','학습'),('review','复习','復習','복습'),('quiz','测验','クイズ','퀴즈'),
]
def template(s):
 # Match interpolation with balanced braces, including expressions containing strings.
 out='';i=0;args=[]
 while i<len(s):
  if s.startswith('${',i):
   start=i;i+=2;depth=1
   while depth and i<len(s):
    if s[i] in "'\"":
     q=s[i];i+=1
     while i<len(s) and s[i]!=q:i+=2 if s[i]=='\\' else 1
     i+=1;continue
    if s[i]=='{':depth+=1
    if s[i]=='}':depth-=1
    i+=1
   expr=s[start:i]
   if expr not in args:args.append(expr)
   out+='{p'+str(args.index(expr))+'}'
  elif s[i]=='$' and re.match(r'\w',s[i+1:i+2]):
   m=re.match(r'\$\w+',s[i:]);expr=m[0]
   if expr not in args:args.append(expr)
   i+=len(expr);out+='{p'+str(args.index(expr))+'}'
  else:out+=s[i];i+=1
 return out.replace('\\n','\n').replace("\\'", "'").replace('\\"','"'),args
entries=[]
for i,values in translations.items():
 en,args=template(inv[i]);entries.append((f'm{i:03}',en,values,len(args)))
for i,(en,*values) in enumerate(extra):entries.append(('x'+hashlib.sha1(en.encode()).hexdigest()[:10],en,values,len(placeholders(en))))
reference_keys = set()
for filename in ['settings_messages.tsv','conversation_messages.tsv','travel_messages.tsv','reference_messages.tsv','hy_c_messages.tsv']:
 for key,(en,*values) in read_tsv(root/'tool'/filename,4).items():
  entries.append((key,en,values,len(placeholders(en))))
  if filename == 'reference_messages.tsv': reference_keys.add(key)

# All source translations remain English-based. Traditional Chinese variants are
# independently editable TSV values, seeded once with OpenCC and region edited.
# Native-speaker review remains pending.
regional = read_tsv(root/'tool/traditional_zh.tsv',2)
for key,(en,ko,ja,zh,tw,hk) in read_tsv(root/'tool/submission_messages.tsv',6).items():
 entries.append((key,en,[zh,ja,ko],len(placeholders(en))))
 regional[key]=[tw,hk]
by_source = {entry[1]: entry for entry in entries if entry[0] not in reference_keys}
content = read_json(root/'tool/content_localization.json')['items']
content_registry = {}
content_regions = {}
for ident,fields in content.items():
 content_registry[ident] = {}
 for field,en in fields.items():
  key = content_key(ident,field)
  source = by_source.get(en)
  if source is None: raise ValueError(f'Content English source not translated: {ident}/{field}: {en}')
  entries.append((key,en,source[2],0))
  content_registry[ident][field] = key
  content_regions[key] = regional.get(key,regional.get(source[0],['','']))

# New authored learning content uses the same English-based ARB registry. All six
# translations are explicit; regional variants are not generated by conversion.
expanded = read_json(root/'tool/expanded_content_localization.json')['items']
for ident, fields in expanded.items():
 content_registry.setdefault(ident,{})
 for field,values in fields.items():
  if field in content_registry[ident]: raise ValueError(f'Duplicate content field: {ident}/{field}')
  if set(values) != {'en','ko','ja','zh','zh_Hant_TW','zh_Hant_HK'} or any(not v.strip() for v in values.values()):
   raise ValueError(f'Incomplete six-language content: {ident}/{field}')
  key = content_key(ident,field)
  entries.append((key,values['en'],[values['zh'],values['ja'],values['ko']],0))
  content_registry[ident][field] = key
  content_regions[key] = [values['zh_Hant_TW'],values['zh_Hant_HK']]

seen=set()
for key,*_ in entries:
 if key in seen: raise ValueError(f'Duplicate English key: {key}')
 seen.add(key)
missing=[]
resources={}
for n,locale in enumerate(['en','zh','ja','ko']):
 arb={'@@locale':locale}
 for key,en,values,count in entries:
  value=en if n==0 else validated_translation(key,en,values[n-1],missing,locale)
  arb[key]=value
  if n==0:arb['@'+key]={'description':en,'placeholders':{f'p{x}':{'type':'num' if f'p{x}' in plural_arguments(en) else 'String'} for x in range(count)}}
 resources[locale]=arb
for locale,column in [('zh_Hant_TW',0),('zh_Hant_HK',1)]:
 arb={'@@locale':locale}
 for key,en,_,_ in entries:
  values=content_regions.get(key,regional.get(key,['','']))
  arb[key]=validated_translation(key,en,values[column],missing,locale)
 resources[locale]=arb
# Base resources are compatibility fallbacks for Flutter and old tooling, not
# additional choices in the app's six-locale picker.
for locale,base in [('ko_KR','ko'),('ja_JP','ja'),('zh_Hans_CN','zh'),('zh_Hans','zh'),('zh_Hant','zh_Hant_TW')]:
 resources[locale]={**resources[base],'@@locale':locale}

out=root/'lib/l10n';out.mkdir(exist_ok=True)
for locale,arb in resources.items():
 (out/f'app_{locale}.arb').write_text(json.dumps(arb,ensure_ascii=False,indent=2)+'\n',encoding='utf8')

header="// Generated by tool/generate_localization.py. Edit translation sources.\nimport 'generated/app_localizations.dart';\ntypedef Message = String Function(AppLocalizations l, List<String> args);\n"
# Preserve legacy resource IDs/templates while routing the exact numeric
# captions through the same native ICU messages used by the current UI.
count_templates = {
 '{p0} words': 'rWordCount', '{p0} signs': 'rSignCount',
 '{p0} results': 'rResultCount', '{p0} words · {p1} signs': 'rCategoryCounts',
 '{p0} signs · offline examples': 'rSignExamplesCount',
 '{p0} signs · {p1} known': 'rSignsKnownCount',
 '{p0} signs · about {p1} min': 'rSignsMinutesCount',
 '{p0} signs · {p1} travel words learned': 'rLearnedCounts',
 '{p0} / {p1} signs learned · {p2} words & signs collected': 'rCollectionCounts',
}
count_aliases = {key: count_templates[en] for key,en,_,_ in entries if en in count_templates}
numeric_args = {key: plural_arguments(en) for key,en,_,_ in entries}
def invocation(key,count):
 key=count_aliases.get(key,key)
 args=[f'num.parse(a[{x}])' if f'p{x}' in numeric_args[key] else f'a[{x}]' for x in range(count)]
 return 'l.'+key+('('+', '.join(args)+')' if count else '')
# Legacy English-source bridge remains for preserved screens. New code uses IDs.
# Reference keys must not introduce generic patterns such as "Learn {p0}" into
# that bridge or override content meanings sharing the same English phrase.
legacy=[e for e in entries if not e[0].startswith('content_') and e[0] not in reference_keys]
legacy_by_source={}
for entry in legacy:
 if entry[0].startswith('u') and entry[1] in legacy_by_source: continue
 legacy_by_source[entry[1]]=entry
registry=header+"final messages = <String, Message>{\n"
for key,en,_,count in legacy_by_source.values():
 registry+=f'  {json.dumps(en,ensure_ascii=False)}: (l, a) => '+invocation(key,count)+',\n'
registry+='};\nfinal messagesByKey = <String, Message>{\n'
for key,en,_,count in entries:
 registry+=f'  {json.dumps(key)}: (l, a) => '+invocation(key,count)+',\n'
registry+='};\nconst englishMessagesByKey = <String, String>{\n'
for key,en,_,_ in entries:
 registry+=f'  {json.dumps(key)}: {json.dumps(en,ensure_ascii=False)},\n'
registry+='};\nconst numericCountTemplates = <String>{\n'
for source in count_templates: registry+='  '+json.dumps(source,ensure_ascii=False)+',\n'
registry+='};\n'
(out/'message_catalog.dart').write_text(registry,encoding='utf8')
(out/'content_catalog.dart').write_text('// Generated content ID -> ARB key references.\nconst contentMessageKeys = <String, Map<String, String>>'+json.dumps(content_registry,ensure_ascii=False,indent=2)+';\n',encoding='utf8')
(root/'tool/localization_exclusions.json').write_text(json.dumps({str(i):inv[i] for i in sorted(excluded)},ensure_ascii=False,indent=2),encoding='utf8')
(root/'tool/localization_generation_report.json').write_text(json.dumps({'englishKeys':len(entries),'fallbacks':missing,'selectableLocales':['en','ko-KR','zh-CN','ja-JP','zh-TW','zh-HK'],'regionalReview':'Traditional Chinese seed conversion plus edited regional terminology; native speaker review pending.'},ensure_ascii=False,indent=2)+'\n',encoding='utf8')
constants = "// Generated canonical presentation keys. ARBs contain the translations.\nabstract final class UiMessages {\n"
for key,en,_,count in legacy:
 if count==0: constants += '  static const '+key+' = '+json.dumps(en,ensure_ascii=False)+';\n'
constants += '}\n'
(out/'ui_messages.dart').write_text(constants,encoding='utf8')
print('English keys:',len(entries),'content fields:',sum(len(v) for v in content_registry.values()),'English fallbacks:',len(missing))
