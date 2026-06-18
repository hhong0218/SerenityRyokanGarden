import os

# 신규 프리미엄 에셋 28종 — 기존 tres는 건드리지 않음(여기 정의된 신규만 생성)
# (id, display_name, category, grid "gx,gy", texture_hint, premium_pack)
# 모든 프리미엄 아이템: price=0, is_premium=true, level_req=1 (구매로만 해금)
ITEMS = [
    # ── Neon Cyberpunk Pack (+10) ──
    ("cyber_skyline",  "네온 스카이라인",   "neon",      "3,1", "neon city skyline sign",        "cyberpunk"),
    ("cyber_dragon",   "네온 드래곤",       "neon",      "2,2", "neon dragon sign",              "cyberpunk"),
    ("cyber_holopalm", "홀로 야자수",       "decor",     "1,2", "holographic neon palm plant",   "cyberpunk"),
    ("cyber_stool",    "사이버 스툴",       "furniture", "1,1", "neon trimmed bar stool",        "cyberpunk"),
    ("cyber_arcade",   "아케이드 머신",     "furniture", "1,2", "cyberpunk arcade cabinet",      "cyberpunk"),
    ("cyber_clock",    "사이버 시계",       "decor",     "1,1", "neon digital wall clock",       "cyberpunk"),
    ("cyber_globe",    "데이터 글로브",     "decor",     "1,1", "glowing holographic globe",     "cyberpunk"),
    ("cyber_synth",    "네온 신스",         "audio",     "2,1", "neon synthesizer keyboard",     "cyberpunk"),
    ("cyber_drone",    "호버 드론",         "pet",       "1,1", "cyberpunk hovering drone pet",  "cyberpunk"),
    ("cyber_katana",   "네온 카타나",       "decor",     "1,2", "neon katana wall display",      "cyberpunk"),
    # ── Midnight Cafe Pack (+5) ──
    ("mid_lamp",       "미드나잇 램프",     "decor",     "1,1", "warm midnight desk lamp",       "midnight"),
    ("mid_moonwin",    "달빛 창",           "decor",     "2,2", "moonlit night window",          "midnight"),
    ("mid_candletrio", "캔들 삼총사",       "decor",     "1,1", "trio of warm candles",          "midnight"),
    ("mid_stargarland","별빛 갈런드",       "decor",     "3,1", "star fairy light garland",      "midnight"),
    ("mid_armchair",   "네이비 안락의자",   "furniture", "2,2", "navy cozy armchair",            "midnight"),
    # ── Cozy Pets Pack (신규, 13) ──
    ("cat_orange",     "오렌지 태비",       "pet",       "1,1", "orange tabby cat",              "pets"),
    ("cat_black",      "까만 고양이",       "pet",       "1,1", "black cat",                     "pets"),
    ("cat_calico",     "삼색 고양이",       "pet",       "1,1", "calico cat",                    "pets"),
    ("cat_gray",       "회색 고양이",       "pet",       "1,1", "gray russian blue cat",         "pets"),
    ("cat_siamese",    "샴 고양이",         "pet",       "1,1", "siamese cat",                   "pets"),
    ("dog_white_terrier","화이트 테리어",   "pet",       "1,1", "west highland white terrier",   "pets"),
    ("dog_corgi",      "코기",              "pet",       "1,1", "corgi dog",                     "pets"),
    ("dog_shiba",      "시바견",            "pet",       "1,1", "shiba inu dog",                 "pets"),
    ("dog_husky",      "허스키",            "pet",       "1,1", "husky dog",                     "pets"),
    ("dog_pug",        "퍼그",              "pet",       "1,1", "pug dog",                       "pets"),
    ("cat_tower",      "캣타워",            "furniture", "1,2", "cat tower",                     "pets"),
    ("dog_house",      "강아지집",          "furniture", "2,1", "dog house kennel",              "pets"),
    ("pet_bowl",       "밥그릇",            "decor",     "1,1", "pet food bowl",                 "pets"),
]

TPL = """[gd_resource type="Resource" script_class="DecorResource" load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/decor_resource.gd" id="1"]

[resource]
script = ExtResource("1")
id = "{id}"
display_name = "{name}"
category = "{cat}"
price = 0
grid_size = Vector2i({gx}, {gy})
level_req = 1
is_premium = true
texture_hint = "{hint}"
premium_pack = "{pack}"
"""

ROOT = os.path.join(os.path.dirname(__file__), "..", "assets", "resources", "decor")
os.makedirs(ROOT, exist_ok=True)
n = 0
for id_, name, cat, gs, hint, pack in ITEMS:
    gx, gy = gs.split(",")
    path = os.path.join(ROOT, f"{id_}.tres")
    with open(path, "w", encoding="utf-8") as f:
        f.write(TPL.format(id=id_, name=name, cat=cat, gx=gx, gy=gy, hint=hint, pack=pack))
    n += 1
print(f"created {n} premium tres files")
