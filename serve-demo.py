#!/usr/bin/env python3
"""
Staffinc CX Design System — local demo server (http.server + cache policy).

USAGE
  python3 serve-demo.py <PORT> <DIRECTORY>

Cache policy (fix "satu halaman berubah, halaman lain belum"):
  - Document HTML  -> Cache-Control: no-cache  → browser selalu revalidate
    (304 bila Last-Modified belum berubah), jadi navigasi antar menu tidak
    pernah menyajikan HTML basi dari cache.
  - Asset berversi (?v=x.y.z) -> public, max-age=604800 (7 hari) — URL berubah
    setiap bump versi, jadi cache aman dan panjang.
  - Asset tanpa versi (vendor, gambar) -> no-cache (revalidate murah via 304).

Pengganti `python3 -m http.server` di start/stop/restart/status-demo.sh.
"""
import sys
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

if len(sys.argv) != 3:
    sys.exit('usage: serve-demo.py <PORT> <DIRECTORY>')

PORT = int(sys.argv[1])
DIRECTORY = sys.argv[2]


class CachePolicyHandler(SimpleHTTPRequestHandler):
    def end_headers(self):
        if '?v=' in self.path:
            self.send_header('Cache-Control', 'public, max-age=604800')
        else:
            self.send_header('Cache-Control', 'no-cache')
        super().end_headers()


if __name__ == '__main__':
    handler = partial(CachePolicyHandler, directory=DIRECTORY)
    with ThreadingHTTPServer(('127.0.0.1', PORT), handler) as httpd:
        print('serving %s on 127.0.0.1:%d' % (DIRECTORY, PORT), flush=True)
        httpd.serve_forever()