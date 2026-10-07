/* Produce a standalone HTML with embedded photo/audio; no server or CDN required. */
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const config = require('./typecast-config.json');
const { entriesFor, readCards, requestFor, fingerprint, validMp3 } = require('./generate-audio.cjs');
const root = path.resolve(__dirname, '..');
const imagePath = path.join(__dirname, 'assets', 'signboard-atlas.png');
const html = fs.readFileSync(path.join(__dirname, 'ganpan-source.html'), 'utf8');
const image = fs.readFileSync(imagePath).toString('base64');
if (!html.includes("assets/signboard-atlas.png")) throw new Error('Photo reference missing');
const audioDir = path.join(__dirname, 'assets', 'audio');
const manifestPath = path.join(audioDir, 'manifest.json');
const manifest = fs.existsSync(manifestPath) ? JSON.parse(fs.readFileSync(manifestPath, 'utf8')) : { entries: {} };
if (Object.keys(manifest.entries).length && ['voice_id','voice_name','model','language','source','generated_by'].some(key => manifest[key] !== config[key])) throw new Error('Audio manifest does not match the configured Typecast voice/attribution');
const clips = {};
const expected = entriesFor(readCards());
for (const entry of expected) {
  const recorded = manifest.entries[entry.id];
  if (!recorded || recorded.request_hash !== fingerprint(requestFor(entry, config.voice_id))) continue;
  const file = path.join(audioDir, `${entry.id}.mp3`);
  if (!validMp3(file)) throw new Error(`Missing or invalid audio: ${entry.id}`);
  const bytes = fs.readFileSync(file);
  if (recorded.sha256 !== crypto.createHash('sha256').update(bytes).digest('hex')) throw new Error(`Audio integrity check failed: ${entry.id}`);
  clips[entry.text] = { id: entry.id, src: 'data:audio/mpeg;base64,' + bytes.toString('base64') };
}
const ready = Object.keys(clips).length;
if (ready !== expected.length) {
  const message = `Typecast audio pending: ${ready}/${expected.length} clips available. Run the audio generator after API access is restored.`;
  if (process.argv.includes('--require-audio')) throw new Error(message);
  console.warn(message);
}
const publicAudio = { ...config, audio_status: ready === expected.length ? 'ready' : 'pending', clips };
const marker = /\/\* TYPECAST_ASSETS_START \*\/[\s\S]*?\/\* TYPECAST_ASSETS_END \*\//;
if (!marker.test(html)) throw new Error('Typecast asset marker missing');
// Chromium caps the expanded size of a CSS custom property. Keep a large data
// URI on background-image itself instead of putting it inside a CSS variable.
const standalone = html
  .replace("--photo:url('assets/signboard-atlas.png');", '')
  .replace('background-image:var(--photo)', `background-image:url('data:image/png;base64,${image}')`)
  .replace(marker, () => '/* TYPECAST_ASSETS_START */ ' + JSON.stringify(publicAudio).replace(/</g, '\\u003c') + ' /* TYPECAST_ASSETS_END */');
const script = standalone.match(/<script>([\s\S]*?)<\/script>/)[1];
new (require('node:vm').Script)(script, { filename: 'ganpan-design.html' });
fs.writeFileSync(path.join(root, 'ganpan-design.html'), standalone);
console.log('Built ganpan-design.html (' + Buffer.byteLength(standalone) + ' bytes; Typecast ' + ready + '/' + expected.length + ' audio clips)');
