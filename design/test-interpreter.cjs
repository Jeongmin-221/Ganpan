/* Interpreter HTML is an honest Web preview, not a replacement translation engine. */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const source = fs.readFileSync(path.join(__dirname, 'ganpan-source.html'), 'utf8');
const code = source.slice(source.indexOf('const INTERPRETER_MESSAGES='), source.indexOf('function audioButtonText('));
const stored = new Map([['ganpan-design-v1', 'existing learning history']]);
const handlers = {}, alerts = [];
let rendered = 0, opened = '';
const context = vm.createContext({
  localStorage: { getItem: k => stored.get(k), setItem: (k, v) => stored.set(k, v) },
  document: {addEventListener: (name, cb) => handlers[name] = cb},
  app: {querySelector: () => ({disabled: true})},
  icon: () => '<svg></svg>', esc: s => String(s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c])),
  nav: s => `<nav>${s}</nav>`, render: () => rendered++, openModal: name => opened = name,
  toast: text => alerts.push(text), modal: null,
});
vm.runInContext(code, context);
const run = text => vm.runInContext(text, context);
for (const locale of ['en','zh','ja','ko']) {
  run(`interpreter.locale='${locale}'`);
  const view = run('interpreterView()');
  assert.equal((view.match(/ disabled/g) || []).length, 3); // Clear + two unavailable mics.
  assert.ok(view.includes(run('INTERPRETER_MESSAGES[interpreter.locale].unavailable')));
  assert.ok(view.includes(run('INTERPRETER_MESSAGES[interpreter.locale].note')));
  assert.equal((view.match(/<option value=/g)||[]).length, 4);
}
run("interpreter.locale='en';interpreter.draft='<img src=x onerror=alert(1)>';interpreterAction('interpret-keyboard')");
assert.ok(run('interpreter.keyboard'));
let view = run('interpreterView()');
assert.ok(view.includes('&lt;img src=x onerror=alert(1)&gt;'));
assert.ok(view.includes('<button class="primary" disabled>Translate with Google</button>'));
assert.ok(!view.includes('<img src=x'));
run("interpreterAction('interpret-swap')");
assert.equal(run('interpreter.fromKorean'), false);
assert.equal(run('interpreter.draft'), '<img src=x onerror=alert(1)>');
run("interpreterAction('interpret-clear')");
assert.equal(opened, 'interpreter-clear');
assert.ok(run('interpreter.draft.length') > 0); // Opening confirmation is not deletion.
run("interpreterAction('interpret-confirm-clear')");
assert.equal(run('interpreter.draft'), '');
handlers.change({target:{id:'interpreter-ui-language',value:'ja'}});
handlers.change({target:{id:'interpreter-auto',checked:false}});
const prefs = JSON.parse(stored.get('ganpan.design.interpreter.settings.v1'));
assert.deepEqual(prefs, {locale:'ja', auto:false});
assert.equal(run('interpreter.fromKorean'), false); // UI language never changes translation direction.
handlers.input({target:{id:'interpreter-draft',value:'Hello'}});
assert.equal(run('interpreter.draft'), 'Hello');
assert.equal(stored.get('ganpan-design-v1'), 'existing learning history');
assert.ok(rendered > 0);
context.localStorage.setItem = () => {throw new Error('quota');};
handlers.change({target:{id:'interpreter-ui-language',value:'constructor'}});
assert.equal(run('interpreter.locale'), 'en');
assert.match(alerts.at(-1), /Could not save/);
assert.ok(!/fetch\(|getUserMedia|SpeechRecognition|speechSynthesis/.test(code));
assert.ok(source.includes("interpreter:interpreterView"));
assert.ok(source.includes("['interpreter','Interpreter','chat']"));
const standalone = fs.readFileSync(path.resolve(__dirname,'../ganpan-design.html'),'utf8');
assert.ok(standalone.includes('function interpreterView()'));
assert.ok(standalone.includes('data:image/png;base64,'));
console.log('PASS: four locales, disabled Web translation/mics, safe draft, direction switch, confirmation, settings, preserved learning data, standalone build');

