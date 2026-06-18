#!/usr/bin/env python3
"""scripts/decor_index.gd 재생성 — assets/resources/decor/*.tres 전체 id 목록.
새 데코 .tres 추가 후 실행: python tools/gen_decor_index.py
(export 빌드에서 DirAccess 스캔이 .remap 때문에 실패하므로 명시적 인덱스가 필요)
"""
import glob, os

ROOT = os.path.join(os.path.dirname(__file__), "..")
ids = sorted(os.path.basename(f)[:-5] for f in glob.glob(os.path.join(ROOT, "assets/resources/decor/*.tres")))

lines = [
    "extends Node",
    "## 데코 리소스 인덱스 (자동 생성) — export 빌드에서 DirAccess 스캔이 .remap 때문에 실패하는 걸",
    "## 우회하기 위한 명시적 목록. 새 데코 추가 시 tools/gen_decor_index.py 재실행.",
    "",
    "const IDS: Array[String] = [",
]
for i in range(0, len(ids), 6):
    lines.append("\t" + ", ".join('"%s"' % x for x in ids[i:i + 6]) + ",")
lines.append("]")

open(os.path.join(ROOT, "scripts/decor_index.gd"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
print(f"decor_index.gd 생성: {len(ids)}종")
