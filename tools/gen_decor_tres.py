import os

ITEMS = [
    ("wp_neon_pink", "네온 핑크 벽지", "wallpaper", 0, 1, False, "1,1", "pink neon wall", ""),
    ("wp_midnight", "미드나잇 블루 벽지", "wallpaper", 40, 1, False, "1,1", "midnight blue", ""),
    ("wp_woodtone", "우드톤 벽지", "wallpaper", 80, 2, False, "1,1", "warm wood", ""),
    ("wp_cyberpunk", "사이버펑크 벽지", "wallpaper", 0, 5, True, "1,1", "cyberpunk grid", "cyberpunk"),
    ("fl_checker", "체커 타일 바닥", "floor", 30, 1, False, "1,1", "checker floor", ""),
    ("fl_warmwood", "웜우드 바닥", "floor", 60, 2, False, "1,1", "warm wood floor", "midnight"),
    ("fl_neongrid", "네온 그리드 바닥", "floor", 0, 6, True, "1,1", "neon grid", "cyberpunk"),
    ("cnt_classic", "클래식 카운터", "furniture", 0, 1, False, "4,1", "wood counter", ""),
    ("tbl_round", "라운드 테이블", "furniture", 50, 1, False, "2,2", "round table", ""),
    ("chair_soft", "소프트 의자", "furniture", 40, 1, False, "1,1", "soft chair", ""),
    ("sofa_corner", "코너 소파", "furniture", 120, 3, False, "3,2", "corner sofa", ""),
    ("booth_neon", "네온 부스석", "furniture", 200, 4, False, "3,2", "neon booth", ""),
    ("stool_bar", "바 스툴", "furniture", 35, 2, False, "1,1", "bar stool", ""),
    ("neon_open", "OPEN 네온사인", "neon", 0, 1, False, "3,1", "open sign", ""),
    ("neon_coffee", "COFFEE 네온", "neon", 70, 2, False, "3,1", "coffee neon", ""),
    ("neon_rain", "RAIN 네온", "neon", 90, 3, False, "2,1", "rain neon", "midnight"),
    ("neon_heart", "하트 네온", "neon", 110, 4, False, "2,1", "heart neon", ""),
    ("neon_lofiharu", "LoFiHaru 네온", "neon", 0, 7, True, "4,1", "lofiharu sign", "cyberpunk"),
    ("plant_monstera", "몬스테라", "decor", 30, 1, False, "1,2", "monstera", ""),
    ("plant_hanging", "행잉 플랜트", "decor", 45, 2, False, "1,2", "hanging plant", ""),
    ("candle_set", "캔들 세트", "decor", 25, 1, False, "1,1", "candles", ""),
    ("books_stack", "책 더미", "decor", 30, 2, False, "1,1", "books", ""),
    ("rug_cozy", "코지 러그", "decor", 55, 3, False, "3,2", "cozy rug", ""),
    ("poster_album", "앨범 포스터", "decor", 0, 4, False, "2,2", "album poster", ""),
    ("lp_shelf", "LP 레코드 선반", "audio", 80, 2, False, "3,1", "lp shelf", "midnight"),
    ("speaker_pair", "스피커 한 쌍", "audio", 100, 3, False, "2,1", "speakers", ""),
    ("turntable_gold", "골드 턴테이블 스킨", "audio", 0, 8, True, "2,1", "gold turntable", "cyberpunk"),
    ("cat_window", "창가 고양이", "pet", 150, 3, False, "1,1", "window cat", ""),
    ("dog_sleepy", "잠꾸러기 강아지", "pet", 150, 3, False, "1,1", "sleepy dog", ""),
    ("bird_neon", "네온 새", "pet", 0, 9, True, "1,1", "neon bird", "cyberpunk"),
]

TPL = """[gd_resource type="Resource" script_class="DecorResource" load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/decor_resource.gd" id="1"]

[resource]
script = ExtResource("1")
id = "{id}"
display_name = "{name}"
category = "{cat}"
price = {price}
grid_size = Vector2i({gx}, {gy})
level_req = {lvl}
is_premium = {prem}
texture_hint = "{hint}"
premium_pack = "{pack}"
"""

ROOT = os.path.join(os.path.dirname(__file__), "..", "assets", "resources", "decor")
os.makedirs(ROOT, exist_ok=True)
for row in ITEMS:
    id_, name, cat, price, lvl, prem, gs, hint, pack = row
    gx, gy = gs.split(",")
    prem_s = "true" if prem else "false"
    path = os.path.join(ROOT, f"{id_}.tres")
    with open(path, "w", encoding="utf-8") as f:
        f.write(TPL.format(id=id_, name=name, cat=cat, price=price, gx=gx, gy=gy, lvl=lvl, prem=prem_s, hint=hint, pack=pack))
print(f"created {len(ITEMS)} tres files")