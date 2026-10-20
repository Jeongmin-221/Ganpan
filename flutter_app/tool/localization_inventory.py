from pathlib import Path
import re,json
# Dart strings, including nested quotes within ${...}; ignores code/comments.
def strings(src):
 i=0
 while i<len(src):
  if src.startswith('//',i):
   i=src.find('\n',i)
   if i<0: return
   continue
  if src.startswith('/*',i):
   end=src.find('*/',i+2);i=len(src) if end<0 else end+2;continue
  if src[i] not in "'\"":i+=1;continue
  start=i;quote=src[i];triple=src.startswith(quote*3,i);delim=quote*(3 if triple else 1);i+=len(delim);body=i
  while i<len(src):
   if src[i]=='\\':i+=2;continue
   if src.startswith('${',i):
    depth=1;i+=2
    while i<len(src) and depth:
     if src[i] in "'\"":
      q=src[i];i+=1
      while i<len(src) and src[i]!=q:
       i+=2 if src[i]=='\\' else 1
      i+=1;continue
     if src[i]=='{':depth+=1
     if src[i]=='}':depth-=1
     i+=1
    continue
   if src.startswith(delim,i):
    yield start,i+len(delim),src[body:i];i+=len(delim);break
   i+=1

def human(s):
 return bool(re.search('[A-Za-z]',s)) and (bool(re.search(r'[a-zA-Z] [a-zA-Z]',s)) or (s[:1].isupper() and not re.fullmatch('[A-Z_]+',s))) and not any(x in s for x in ['package:','assets/','https://','http://','ganpan.','dart:'])
if __name__=='__main__':
 found={}
 for p in Path('lib').rglob('*.dart'):
  if '/l10n/' in p.as_posix(): continue
  for a,b,s in strings(p.read_text(encoding='utf-8-sig')):
   if human(s):found.setdefault(s,[]).append(p.as_posix())
 Path('tool/english_inventory.json').write_text(json.dumps(found,ensure_ascii=False,indent=2),encoding='utf8')
 print('COUNT',len(found))
 for n,s in enumerate(found):print(n,repr(s))

