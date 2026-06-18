#!/usr/bin/env python3
"""프리미엄 팩 리딤 코드 발급기 (화이트리스트 방식) — save_manager.gd 와 동일 해시.

사용:  python tools/gen_codes.py [개수]   (기본 팩당 20개)

동작:
  1) 팩별로 LOFI-<PACK>-<XXXX>-<XXXX> 형식 코드를 무작위 생성
  2) 각 코드의 64비트 해시(16 hex)를 assets/redeem_whitelist.txt 에 누적 기록(빌드 동봉)
  3) 사람이 읽을 코드는 tools/redeem_codes_out.txt 에 저장(.gitignore — 절대 커밋 금지)

게임은 화이트리스트에 있는 발급 코드만 통과시키므로, 코드 목록만 비공개로 관리하면
SECRET 이 노출돼도 무차별 위조가 사실상 불가능(64비트 해시 + 발급분 한정).
판매 시 redeem_codes_out.txt 의 코드 1개를 구매자에게 전달.
"""
import sys, os, random

ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"  # 32자 (0/1/8/9 제외)
SECRET = "DADON_NEONRAIN_2026"
PACKS = {"CYBR": "Neon Cyberpunk ($3.99)", "MIDN": "Midnight Cafe ($2.99)", "PETS": "Cozy Pets ($4.99)"}

ROOT = os.path.join(os.path.dirname(__file__), "..")
WHITELIST = os.path.join(ROOT, "assets", "redeem_whitelist.txt")
CODES_OUT = os.path.join(os.path.dirname(__file__), "redeem_codes_out.txt")


def fnv1a(s: str) -> int:
    h = 2166136261
    for ch in s:
        h ^= ord(ch)
        h = (h * 16777619) & 0xFFFFFFFF
    return h


def code_hash(code: str) -> str:
    a = fnv1a(SECRET + "#A#" + code)
    b = fnv1a(SECRET + "#B#" + code)
    return "%08x%08x" % (a, b)


def make_code(pack4: str) -> str:
    body = "".join(random.choice(ALPHABET) for _ in range(8))
    return f"LOFI-{pack4}-{body[:4]}-{body[4:]}"


def norm(code: str) -> str:
    return code.upper().replace("-", "").replace(" ", "").strip()


def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 20
    # 기존 화이트리스트 해시 읽어 누적(이전 발급분 무효화 방지)
    existing = set()
    if os.path.exists(WHITELIST):
        with open(WHITELIST, encoding="utf-8") as f:
            for line in f:
                t = line.strip().lower()
                if t and not t.startswith("#"):
                    existing.add(t)

    new_hashes, code_lines = [], []
    seen = set()
    for pack4, label in PACKS.items():
        code_lines.append(f"\n=== {label} [{pack4}] - {n} codes ===")
        made = 0
        while made < n:
            code = make_code(pack4)
            h = code_hash(norm(code))
            if code in seen or h in existing:
                continue
            seen.add(code)
            existing.add(h)
            new_hashes.append(h)
            code_lines.append("  " + code)
            made += 1

    fresh = (not os.path.exists(WHITELIST)) or os.path.getsize(WHITELIST) == 0
    with open(WHITELIST, "a", encoding="utf-8") as f:
        if fresh:
            f.write("# 리딤 코드 해시 화이트리스트 (빌드 동봉). 코드 평문 아님.\n")
        for h in new_hashes:
            f.write(h + "\n")

    with open(CODES_OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(code_lines) + "\n")

    print(f"발급 {len(new_hashes)}개 → 화이트리스트 {WHITELIST}")
    print(f"판매용 코드 → {CODES_OUT} (.gitignore, 비공개)")
    print("\n".join(code_lines))


if __name__ == "__main__":
    main()
