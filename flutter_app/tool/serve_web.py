"""Serve the Flutter web build locally, including correct Windows JS/Wasm MIME types."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--port', type=int, default=8788)
    args = parser.parse_args()
    web = Path(__file__).resolve().parents[1] / 'build' / 'web'
    if not (web / 'index.html').exists():
        parser.error('Build the app with flutter build web first.')
    SimpleHTTPRequestHandler.extensions_map.update({
        '.js': 'application/javascript', '.mjs': 'application/javascript',
        '.wasm': 'application/wasm',
    })
    print(f'Ganpan: http://127.0.0.1:{args.port}', flush=True)
    ThreadingHTTPServer(('127.0.0.1', args.port), partial(
        SimpleHTTPRequestHandler, directory=str(web))).serve_forever()
