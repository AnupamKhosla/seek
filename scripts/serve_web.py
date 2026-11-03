#!/usr/bin/env python3
"""Serve build/web on http://127.0.0.1:60146 with caching turned off.

`python3 -m http.server` lets Chrome cache files such as the icon font, so a
rebuilt dashboard can show missing icons until a hard reload. This sends
`Cache-Control: no-cache`, so every reload checks for the newest build.

Run:  python3 scripts/serve_web.py   (after `flutter build web --release`)
"""
import functools
import os
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEB = os.path.join(ROOT, "build", "web")


class NoCacheHandler(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    handler = functools.partial(NoCacheHandler, directory=WEB)
    print("Dashboard on http://127.0.0.1:60146/", flush=True)
    ThreadingHTTPServer(("127.0.0.1", 60146), handler).serve_forever()
