#!/usr/bin/env python3
"""Procedural placeholder PNGs for japanese_ryokan theme (Step 3 MVP).
Run: py -3 tools/gen_ryokan_assets.py
"""
import math
import os
import struct
import zlib

ROOT = os.path.join(os.path.dirname(__file__), "..", "themes", "japanese_ryokan", "sprites")
DECOR_DIR = os.path.join(ROOT, "decor")


def _png(w, h, rgba_fn):
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        for x in range(w):
            raw.extend(rgba_fn(x, y))
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
        + chunk(b"IEND", b"")
    )


def _save(path, w, h, rgba_fn):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(_png(w, h, rgba_fn))
    print("wrote", path)


def _lerp(a, b, t):
    return int(a + (b - a) * t)


def _ryokan_bg(x, y):
    w, h = 1280, 720
    t = y / h
    r = _lerp(28, 18, t)
    g = _lerp(22, 14, t)
    b = _lerp(18, 12, t)
    # tatami floor band
    if y > int(h * 0.62):
        r, g, b = 168, 148, 96
        if (x // 80 + y // 40) % 2:
            r, g, b = 155, 135, 88
    # shoji windows
    for wx, wy, ww, wh in [(150, 60, 220, 380), (530, 60, 220, 380), (910, 60, 180, 380)]:
        if wx <= x < wx + ww and wy <= y < wy + wh:
            r, g, b = 245, 238, 220
            if x % 28 < 2 or y % 32 < 2:
                r, g, b = 90, 60, 40
    # wooden beam
    if 0 <= y < 48:
        r, g, b = 70, 45, 30
    return bytes([r, g, b, 255])


def _sakura_tile(x, y):
    w, h = 64, 64
    cx, cy = 20 + (x * 3 + y) % 24, 10 + (x + y * 5) % 40
    d = math.hypot(x - cx, y - cy)
    if d < 3:
        return bytes([255, 180, 200, 200])
    if d < 4:
        return bytes([255, 140, 170, 120])
    return bytes([0, 0, 0, 0])


def _decor_icon(x, y, base, accent, shape="round"):
    cx, cy = 32, 32
    d = math.hypot(x - cx, y - cy)
    if shape == "round" and d < 22:
        t = d / 22
        return bytes([_lerp(base[0], accent[0], t), _lerp(base[1], accent[1], t), _lerp(base[2], accent[2], t), 255])
    if shape == "rect" and 8 <= x < 56 and 12 <= y < 52:
        return bytes([*base, 255])
    if shape == "lantern" and 14 <= x < 50 and 8 <= y < 56:
        glow = 1.0 - abs(x - 32) / 20
        return bytes([min(255, int(base[0] + 40 * glow)), base[1], base[2], 255])
    return bytes([0, 0, 0, 0])


DECOR_STYLES = {
    "wp_washi_cream": ((240, 230, 210), (220, 200, 170), "rect"),
    "fl_tatami": ((170, 150, 100), (150, 130, 85), "rect"),
    "lantern_welcome": ((200, 60, 50), (255, 200, 120), "lantern"),
    "cnt_wooden": ((120, 80, 50), (90, 55, 35), "rect"),
    "stone_lantern": ((140, 145, 150), (255, 200, 100), "lantern"),
    "chabudai": ((160, 110, 70), (120, 80, 50), "round"),
    "kyusu_set": ((100, 140, 90), (60, 100, 50), "round"),
    "shoji_panel": ((245, 238, 220), (80, 55, 35), "rect"),
    "koi_pond_edge": ((80, 140, 180), (255, 140, 60), "rect"),
}


def main():
    _save(os.path.join(ROOT, "ryokan_bg.png"), 1280, 720, _ryokan_bg)
    _save(os.path.join(ROOT, "sakura_petals_tile.png"), 64, 64, _sakura_tile)
    os.makedirs(DECOR_DIR, exist_ok=True)
    # MVP + starter decor
    for decor_id, style in DECOR_STYLES.items():
        base, accent, shape = style
        _save(
            os.path.join(DECOR_DIR, f"{decor_id}.png"),
            64,
            64,
            lambda x, y, b=base, a=accent, s=shape: _decor_icon(x, y, b, a, s),
        )
    print(f"done — {len(DECOR_STYLES) + 2} PNGs")


if __name__ == "__main__":
    main()