/* Offline logic tests with a fake Audio object, not generated voice recordings. */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const config = require('./typecast-config.json');
const { ATTRIBUTION, entriesFor, readCards, requestFor, fingerprint } = require('./generate-audio.cjs');
const crypto = require('node:crypto');

function testBundling(entries) {
  // In-memory fixture only: no fake MP3 or HTML is written to the project.
  const bytes = Buffer.alloc(1024, 1);
  bytes.write('ID3');
  const sha = crypto.createHash('sha256').update(bytes).digest('hex');
  const manifest = { ...config, entries: Object.fromEntries(entries.map(entry => [entry.id, {
    ...entry, file: `${entry.id}.mp3`, request_hash: fingerprint(requestFor(entry, config.voice_id)), sha256: sha
  }])) };
  const buildCode = fs.readFileSync(path.join(__dirname, 'build.cjs'), 'utf8');
  function build(input, strict = true) {
    let result;
    const fakeFs = { ...fs,
      existsSync(file) { return file.endsWith('manifest.json') || fs.existsSync(file); },
      readFileSync(file, encoding) {
        if (file.endsWith('manifest.json')) return JSON.stringify(input);
        if (file.endsWith('.mp3')) return bytes;
        return fs.readFileSync(file, encoding);
      },
      writeFileSync(file, text) { result = text; }
    };
    const helpers = require('./generate-audio.cjs');
    vm.runInNewContext(buildCode, { __dirname, Buffer,
      process: { argv: strict ? ['node','build.cjs','--require-audio'] : [] },
      console: { log() {}, warn() {} },
      require(name) {
        if (name === 'node:fs') return fakeFs;
        if (name === './typecast-config.json') return config;
        if (name === './generate-audio.cjs') return { ...helpers, validMp3: () => true };
        return require(name);
      }
    }, { timeout: 3000 });
    return result;
  }
  const bundled = build(manifest);
  const assets = JSON.parse(bundled.match(/\/\* TYPECAST_ASSETS_START \*\/ ([\s\S]*?) \/\* TYPECAST_ASSETS_END \*\//)[1]);
  assert.equal(assets.audio_status, 'ready');
  assert.equal(Object.keys(assets.clips).length, 20);
  assert.ok(Object.values(assets.clips).every(clip => clip.src.startsWith('data:audio/mpeg;base64,')));
  assert.equal(assets.source, 'api-page');
  assert.equal(assets.generated_by, 'codex');
  assert.throws(() => build({ ...manifest, voice_id: 'wrong-voice' }), /does not match/);
  assert.throws(() => build({ ...config, entries: {} }), /0\/20/);
  const corrupt = JSON.parse(JSON.stringify(manifest));
  corrupt.entries[entries[0].id].sha256 = 'invalid';
  assert.throws(() => build(corrupt), /integrity check failed/);
  console.log('PASS: in-memory 20-clip embedding, voice/attribution guard, missing/corrupt asset rejection');
}

class FakeAudio {
  constructor() { this.listeners = {}; this.playCalls = 0; this.paused = true; this.src = ''; }
  addEventListener(name, fn) { this.listeners[name] = fn; }
  removeAttribute(name) { if (name === 'src') this.src = ''; }
  pause() { this.paused = true; }
  load() {}
  async play() {
    this.playCalls++;
    if (this.fail) throw new Error('Test-only playback failure');
    this.paused = false;
    if (this.pending) return new Promise(resolve => { this.resolvePlay = resolve; });
  }
}

function button(action, iconOnly = false) {
  return { dataset: { action }, innerHTML: iconOnly ? '<svg>sound</svg>' : 'Listen', attributes: {},
    classList: { contains: name => name === 'icon-btn' && iconOnly },
    setAttribute(name, value) { this.attributes[name] = value; } };
}

async function main() {
  const cards = readCards(), entries = entriesFor(cards);
  assert.equal(entries.length, 20);
  assert.equal(new Set(entries.map(entry => entry.id)).size, 20);
  assert.deepEqual(ATTRIBUTION, { source: 'api-page', generatedBy: 'codex' });
  assert.equal(config.voice_name, '부끄');
  assert.equal(config.voice_id, 'tc_699d27d2f197c861791ac91b');
  const request = requestFor(entries[0], config.voice_id);
  assert.equal(request.language, 'kor');
  assert.equal(request.model, 'ssfm-v30');
  assert.equal(request.output.audio_format, 'mp3');
  assert.equal(fingerprint(request), fingerprint(requestFor(entries[0], config.voice_id)));
  assert.notEqual(fingerprint(request), fingerprint({ ...request, text: '다른 문장' }));
  console.log('PASS: 20 unique texts, exact voice, persistent attribution, deterministic cache');
  testBundling(entries);

  const source = fs.readFileSync(path.join(__dirname, 'ganpan-source.html'), 'utf8');
  assert.ok(!source.includes('speechSynthesis'));
  assert.match(source, /function render\(\)\{\s*stopAudio\(\)/);
  assert.match(source, /function openModal\(name\)\{stopAudio\(\)/);
  assert.match(source, /function closeModal\(\)\{stopAudio\(\)/);
  const playerCode = source.slice(source.indexOf('function audioButtonText('), source.indexOf("document.addEventListener('click'"));
  const buttons = [button('listen', true), button('listen'), button('example-audio', true), button('preview-audio')];
  const audio = new FakeAudio(), messages = [];
  const context = vm.createContext({ CARDS: cards, TYPECAST: { clips: {} }, audioPlayer: audio,
    audioText: '', audioState: 'idle', audioRequest: 0, window: { previewId: cards[1].id },
    current: () => cards[0], app: { querySelectorAll: () => buttons },
    toast: text => messages.push(text), announce: text => messages.push(text) });
  vm.runInContext(playerCode, context);
  context.syncAudioButtons();
  await context.speak(cards[0].ko);
  assert.equal(audio.playCalls, 0);
  assert.match(messages.at(-1), /not ready/);
  assert.equal(buttons[0].dataset.audioState, 'unavailable');
  console.log('PASS: missing assets are disclosed; no fallback voice or API request');

  // Dummy strings exist only in the mocked player. No audio asset is written.
  for (const text of [cards[0].ko, cards[0].example, cards[1].ko]) context.TYPECAST.clips[text] = { src: 'data:audio/mpeg;base64,TEST_ONLY' };
  await context.speak(cards[0].ko);
  assert.equal(context.audioState, 'playing');
  assert.equal(buttons[0].attributes['aria-pressed'], 'true');
  assert.equal(buttons[1].innerHTML, '■ Stop');
  assert.match(buttons[0].attributes['aria-label'], /^Stop pronunciation/);
  await context.speak(cards[0].ko);
  assert.equal(context.audioState, 'idle');
  assert.equal(audio.paused, true);
  assert.equal(buttons[1].innerHTML, 'Listen');
  console.log('PASS: word playback, duplicate button state, stop toggle, labels restored');

  await context.speak(cards[0].ko);
  await context.speak(cards[0].example);
  assert.equal(context.audioText, cards[0].example);
  assert.equal(buttons[0].attributes['aria-pressed'], 'false');
  assert.equal(buttons[2].attributes['aria-pressed'], 'true');
  audio.listeners.ended();
  assert.equal(context.audioState, 'idle');
  await context.speak(cards[0].ko);
  audio.listeners.error();
  assert.equal(context.audioState, 'idle');
  assert.match(messages.at(-1), /couldn’t load/);
  await context.speak(cards[1].ko);
  assert.equal(buttons[3].attributes['aria-pressed'], 'true');
  context.stopAudio();
  assert.equal(audio.src, '');
  console.log('PASS: examples/preview routing, one shared player, ended/navigation stop');

  audio.fail = true;
  await context.speak(cards[0].ko);
  assert.equal(context.audioState, 'idle');
  assert.match(messages.at(-1), /couldn’t play/);
  audio.fail = false;
  audio.pending = true;
  const pending = context.speak(cards[0].ko);
  assert.equal(context.audioState, 'loading');
  assert.equal(buttons[0].attributes['aria-busy'], 'true');
  context.stopAudio();
  audio.resolvePlay();
  await pending;
  assert.equal(context.audioState, 'idle');
  assert.equal(buttons[0].attributes['aria-busy'], 'false');
  context.TYPECAST.clips[cards[0].ko].src = 'https://example.invalid/remote.mp3';
  await context.speak(cards[0].ko);
  assert.match(messages.at(-1), /invalid/);
  console.log('PASS: rejected play, cancelled async play, loading state, remote asset rejected');
}

main().catch(error => { console.error(error); process.exitCode = 1; });
