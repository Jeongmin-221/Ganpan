// This Source Code Form is subject to the Mozilla Public License, v. 2.0.
// https://mozilla.org/MPL/2.0/. Full source of this bridge is in this repository.
// Original bridge; configuration follows Mozilla Firefox Translations (MPL-2.0).
// https://github.com/mozilla/translations/tree/1de4a085d3a7afb625c51a60aabb5ad298e4059f
// Local bridge around Mozilla's unmodified Bergamot Wasm API.
// No translator, tokenizer, dictionary, model or inference kernel is reimplemented.
'use strict';
let bergamot, service, model, manifest;
function respond(id, value) { LabResult.done(JSON.stringify({id,...value})); }
async function bytes(path) {
  const response=await fetch('/'+path);
  if(!response.ok) throw Error('Local bundle read failed: '+path);
  return response.arrayBuffer();
}
async function aligned(path, alignment) {
  const buffer=await bytes(path);
  const result=new bergamot.AlignedMemory(buffer.byteLength,alignment);
  result.getByteArrayView().set(new Uint8Array(buffer));
  return result;
}
window.runLabCommand=async function(args) {
  try {
    if(args.action==='load') {
      const start=performance.now();
      manifest=args.manifest;
      const binary=await bytes('runtime/bergamot.wasm');
      bergamot=await new Promise((resolve,reject)=>{
        const module=loadBergamot({wasmBinary:binary,
          onRuntimeInitialized(){resolve(module);},
          onAbort(message){reject(Error('Bergamot abort: '+message));},
          print(){},printErr(message){console.warn(message);}});
      });
      const files=manifest.directions[args.direction];
      const weights=await aligned(files.model,256);
      const lex=await aligned(files.lexicalShortlist,64);
      const vocab=new bergamot.AlignedMemoryList();
      const vocabs=[];
      for(const name of files.vocab?[files.vocab]:[files.srcVocab,files.trgVocab]) {
        const memory=await aligned(name,64);vocabs.push(memory);vocab.push_back(memory);
      }
      const config=[
        'beam-size: 1','normalize: 1.0','word-penalty: 0','max-length-break: 128',
        'mini-batch-words: 1024','workspace: 128','max-length-factor: 2.0',
        'skip-cost: true','cpu-threads: 0','quiet: true','quiet-translation: true',
        'gemm-precision: int8shiftAlphaAll','alignment: soft',
      ].join('\n');
      const [source,target]=args.direction.split('-');
      model=new bergamot.TranslationModel(source,target,config,weights,lex,vocab,null);
      service=new bergamot.BlockingService({cacheSize:0});
      weights.delete();lex.delete();vocab.delete();for(const memory of vocabs)memory.delete();
      respond(args.id,{ok:true,loaded:true,wasmLoadMs:performance.now()-start,
        wasmHeapBytes:bergamot.HEAP8.buffer.byteLength,config});
    } else if(args.action==='translate') {
      if(!model||!service)throw Error('Bergamot model not loaded');
      const source=new bergamot.VectorString();source.push_back(args.text);
      const options=new bergamot.VectorResponseOptions();
      options.push_back({qualityScores:false,alignment:false,html:false,sentenceMappings:false});
      const start=performance.now();
      const responses=service.translate(model,source,options);
      const response=responses.get(0);const output=response.getTranslatedText();
      const ms=performance.now()-start;
      response.delete();responses.delete();source.delete();options.delete();
      respond(args.id,{ok:true,output,wasmInferenceMs:ms,
        wasmHeapBytes:bergamot.HEAP8.buffer.byteLength});
    } else {throw Error('Unsupported local runtime operation');}
  } catch(error) {respond(args.id,{ok:false,error:String(error),stack:error?.stack??null});}
};
