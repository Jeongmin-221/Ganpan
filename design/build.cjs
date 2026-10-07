/* Produce a standalone HTML with an embedded photo; no server or CDN required. */
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..');
const imagePath = path.join(__dirname, 'assets', 'signboard-atlas.png');
const html = fs.readFileSync(path.join(__dirname, 'ganpan-source.html'), 'utf8');
const image = fs.readFileSync(imagePath).toString('base64');
if (!html.includes("assets/signboard-atlas.png")) throw new Error('Photo reference missing');
// Chromium caps the expanded size of a CSS custom property. Keep a large data
// URI on background-image itself instead of putting it inside a CSS variable.
const standalone = html
  .replace("--photo:url('assets/signboard-atlas.png');", '')
  .replace('background-image:var(--photo)', `background-image:url('data:image/png;base64,${image}')`);
const script = standalone.match(/<script>([\s\S]*?)<\/script>/)[1];
new (require('node:vm').Script)(script, { filename: 'ganpan-design.html' });
fs.writeFileSync(path.join(root, 'ganpan-design.html'), standalone);
console.log('Built ganpan-design.html (' + Buffer.byteLength(standalone) + ' bytes)');
