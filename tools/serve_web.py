#!/usr/bin/env python3
"""Godot 4 웹 빌드 로컬 테스트 서버 (SharedArrayBuffer용 COOP/COEP 헤더 포함).
사용: python tools/serve_web.py   → http://localhost:8080/index.html
(일반 python -m http.server 는 헤더가 없어 Godot4 웹이 멈춤)
"""
import os, sys
from http.server import HTTPServer, SimpleHTTPRequestHandler

ROOT = os.path.join(os.path.dirname(__file__), "..", "export", "web")
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8080


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *a, **k):
        super().__init__(*a, directory=os.path.abspath(ROOT), **k)

    def end_headers(self):
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


if __name__ == "__main__":
    print(f"▶ http://localhost:{PORT}/index.html  (Ctrl+C로 종료)")
    HTTPServer(("", PORT), Handler).serve_forever()
