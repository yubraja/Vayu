#!/usr/bin/env python3
"""Serve the interactive Vayu preview locally.

    python3 tools/preview_server.py            # http://localhost:8000

`docs/` is served at the root, and the app's real Flutter assets are mounted at
`/assets` so the preview uses the same images the phone app ships.
Only the Python standard library is required.
"""
from __future__ import annotations

import argparse
import os
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS = os.path.join(ROOT, "docs")
ASSETS = os.path.join(ROOT, "mobile_app", "vayu", "assets")


class PreviewHandler(SimpleHTTPRequestHandler):
    """Routes /assets/* to the Flutter asset folder, everything else to docs/."""

    def translate_path(self, path: str) -> str:  # noqa: D102
        clean = path.split("?", 1)[0].split("#", 1)[0]
        if clean.startswith("/assets/"):
            return os.path.join(ASSETS, clean[len("/assets/") :])
        return super().translate_path(path)

    def end_headers(self) -> None:  # noqa: D102
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def log_message(self, fmt: str, *args) -> None:  # noqa: D102
        if self.path != "/favicon.ico":
            super().log_message(fmt, *args)


def main() -> None:
    parser = argparse.ArgumentParser(description="Vayu preview server")
    parser.add_argument("--port", type=int, default=8000)
    parser.add_argument("--host", default="0.0.0.0")
    args = parser.parse_args()

    if not os.path.isdir(DOCS):
        raise SystemExit(f"docs/ not found at {DOCS}")
    if not os.path.isdir(ASSETS):
        print(f"warning: assets folder missing ({ASSETS}); images will 404")

    handler = partial(PreviewHandler, directory=DOCS)
    with ThreadingHTTPServer((args.host, args.port), handler) as httpd:
        print(f"Vayu preview → http://localhost:{args.port}")
        print(f"  docs   : {DOCS}")
        print(f"  assets : {ASSETS}")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nstopped")


if __name__ == "__main__":
    main()
