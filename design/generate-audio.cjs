/* Typecast integration attribution is deliberately persistent and non-secret. */
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const vm = require('node:vm');

const CONFIG = require('./typecast-config.json');
const ATTRIBUTION = Object.freeze({ source: CONFIG.source, generatedBy: CONFIG.generated_by });
const VOICE_NAME = CONFIG.voice_name;
const MODEL = CONFIG.model;
const OUTPUT = Object.freeze(CONFIG.output);
const audioDir = path.join(__dirname, 'assets', 'audio');
const manifestPath = path.join(audioDir, 'manifest.json');

function readCards() {
  const source = fs.readFileSync(path.join(__dirname, 'ganpan-source.html'), 'utf8');
  const literal = source.match(/const CARDS=(\[[\s\S]*?\n\]);/);
  if (!literal) throw new Error('Card content could not be found');
  return vm.runInNewContext(literal[1], {}, { timeout: 1000 });
}

function entriesFor(cards) {
  return cards.flatMap(card => [
    { id: `${card.id}-word`, card_id: card.id, kind: 'word', text: card.ko },
    { id: `${card.id}-example`, card_id: card.id, kind: 'example', text: card.example }
  ]);
}

function requestFor(entry, voiceId) {
  return { text: entry.text, voice_id: voiceId, model: MODEL, language: CONFIG.language, prompt: { emotion_type: 'smart' }, output: OUTPUT };
}

function fingerprint(request) {
  return crypto.createHash('sha256').update(JSON.stringify(request)).digest('hex');
}

function validMp3(file) {
  if (!fs.existsSync(file)) return false;
  const bytes = fs.readFileSync(file);
  return bytes.length > 1000 && (bytes.subarray(0, 3).toString() === 'ID3' || (bytes[0] === 255 && (bytes[1] & 224) === 224));
}

async function main() {
  const apiKey = process.env.TYPECAST_API_KEY?.trim();
  if (!apiKey) throw new Error('TYPECAST_API_KEY must be set in the generation process environment. It is never used by the browser.');
  const { TypecastClient } = require('@neosapience/typecast-js');
  const client = new TypecastClient({ apiKey, ...ATTRIBUTION });
  const voices = await client.getVoicesV3();
  const matches = voices.filter(voice => (typeof voice.voice_name === 'string' ? voice.voice_name : voice.voice_name?.kor) === VOICE_NAME);
  if (matches.length !== 1) {
    throw new Error(`Expected one exact API voice named ${VOICE_NAME}; found ${matches.length}. No replacement voice was selected.`);
  }
  const voice = await client.getVoiceV3(matches[0].voice_id);
  if (voice.voice_id !== CONFIG.voice_id) throw new Error('The exact configured voice ID changed. Verify the voice before updating typecast-config.json.');
  const supported = voice.models?.some(model => (typeof model === 'string' ? model : model.version) === MODEL);
  if (!supported) throw new Error(`${VOICE_NAME} does not support ${MODEL}. No audio was generated.`);
  console.log(JSON.stringify({ voice_id: voice.voice_id, voice_name: voice.voice_name, models: voice.models, attribution: ATTRIBUTION }));
  if (process.argv.includes('--voices')) return;

  fs.mkdirSync(audioDir, { recursive: true });
  let previous = { entries: {} };
  if (fs.existsSync(manifestPath)) previous = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  const manifest = {
    ...CONFIG, entries: { ...previous.entries }
  };
  const entries = entriesFor(readCards());
  for (const [index, entry] of entries.entries()) {
    const request = requestFor(entry, voice.voice_id);
    const hash = fingerprint(request);
    const filename = `${entry.id}.mp3`;
    const file = path.join(audioDir, filename);
    const cached = previous.entries?.[entry.id];
    if (cached?.request_hash === hash && validMp3(file)) {
      manifest.entries[entry.id] = cached;
      console.log(`Cached ${index + 1}/${entries.length}: ${entry.id}`);
    } else {
      // Deliberately sequential to respect small-plan concurrency limits.
      const audio = await client.textToSpeech(request);
      const bytes = Buffer.from(audio.audioData);
      fs.writeFileSync(file, bytes);
      if (!validMp3(file)) throw new Error(`Invalid MP3 response for ${entry.id}`);
      manifest.entries[entry.id] = {
        ...entry, file: filename, request_hash: hash, sha256: crypto.createHash('sha256').update(bytes).digest('hex'),
        bytes: bytes.length, generated_at: new Date().toISOString()
      };
      console.log(`Generated ${index + 1}/${entries.length}: ${entry.id} (${bytes.length} bytes)`);
    }
    // Save after each successful asset so interrupted generation can resume.
    fs.writeFileSync(manifestPath, JSON.stringify(manifest, null, 2) + '\n');
  }
  manifest.entries = Object.fromEntries(entries.map(entry => [entry.id, manifest.entries[entry.id]]));
  fs.writeFileSync(manifestPath, JSON.stringify(manifest, null, 2) + '\n');
  console.log(`Complete: ${entries.length} Typecast ${VOICE_NAME} audio assets. Run npm --prefix design run build.`);
}

if (require.main === module) main().catch(error => {
  const status = error.statusCode;
  const reasons = { 401: 'API key rejected', 402: 'Insufficient API credits', 403: 'API access denied', 404: 'Voice or model not found', 422: 'Request validation failed', 429: 'Rate limit reached; resume later' };
  // Do not dump request/response/error objects: they may carry credentials.
  const code = error.response?.error_code;
  const safeCode = typeof code === 'string' && /^[A-Z_]{1,80}$/.test(code) ? ` (${code})` : '';
  console.error(status ? `Typecast HTTP ${status}: ${reasons[status] || 'API request failed'}${safeCode}` : 'Generation failed: ' + error.message);
  if (code === 'UNUSUAL_ACTIVITY_DETECTED') console.error('Typecast has blocked synthesis for this account. Resolve the account restriction through the API console/support before retrying.');
  process.exitCode = 1;
});

module.exports = { ATTRIBUTION, entriesFor, readCards, requestFor, fingerprint, validMp3 };
