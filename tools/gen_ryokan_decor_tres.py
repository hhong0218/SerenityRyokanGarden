#!/usr/bin/env python3
"""Generate japanese_ryokan decor .tres files + decor_index.gd.
Run: py -3 tools/gen_ryokan_decor_tres.py
"""
import glob
import os

# (id, display_name, category, price, level_req, is_premium, grid "gx,gy", texture_hint, premium_pack)
FREE_ITEMS = [
    ("wp_washi_cream", "和紙クリーム壁", "wallpaper", 0, 1, False, "1,1", "washi cream wall", ""),
    ("wp_indigo", "藍染壁", "wallpaper", 40, 1, False, "1,1", "indigo wall", ""),
    ("wp_moss", "苔壁", "wallpaper", 80, 2, False, "1,1", "moss wall", ""),
    ("fl_tatami", "畳フロア", "floor", 30, 1, False, "1,1", "tatami floor", ""),
    ("fl_stone_path", "石畳", "floor", 60, 2, False, "1,1", "stone path", ""),
    ("fl_zen_gravel", "枯山水砂", "floor", 90, 3, False, "1,1", "zen gravel", ""),
    ("cnt_wooden", "木製カウンター", "furniture", 0, 1, False, "4,1", "wood counter", ""),
    ("chabudai", "ちゃぶ台", "furniture", 50, 1, False, "2,2", "chabudai table", ""),
    ("tbl_zabuton", "座卓セット", "furniture", 45, 2, False, "2,2", "zabuton table", ""),
    ("chair_zabuton", "座布団", "furniture", 35, 1, False, "1,1", "zabuton cushion", ""),
    ("sofa_engawa", "縁側ソファ", "furniture", 120, 3, False, "3,2", "engawa sofa", ""),
    ("shelf_tea", "茶棚", "furniture", 70, 2, False, "2,1", "tea shelf", ""),
    ("lantern_welcome", "迎え提灯", "lantern", 0, 1, False, "2,1", "welcome lantern", ""),
    ("stone_lantern", "石灯籠", "lantern", 70, 2, False, "1,2", "stone lantern", ""),
    ("lantern_paper", "行灯", "lantern", 55, 2, False, "1,1", "paper lantern", ""),
    ("lantern_path", "庭園灯", "lantern", 90, 3, False, "1,1", "garden path light", ""),
    ("kyusu_set", "急須セット", "decor", 40, 1, False, "1,1", "kyusu tea set", ""),
    ("shoji_panel", "障子", "decor", 60, 2, False, "1,2", "shoji screen", ""),
    ("koi_pond_edge", "錦鯉池", "decor", 80, 3, False, "2,2", "koi pond edge", ""),
    ("bonsai_pine", "黒松盆栽", "decor", 65, 2, False, "1,1", "bonsai pine", ""),
    ("torii_mini", "ミニ鳥居", "decor", 75, 3, False, "1,2", "mini torii", ""),
    ("zen_rake", "枯山水レーキ", "decor", 30, 1, False, "1,1", "zen rake", ""),
    ("plant_bamboo", "竹", "decor", 35, 1, False, "1,2", "bamboo", ""),
    ("plant_maple", "紅葉枝", "decor", 45, 2, False, "1,2", "maple branch", ""),
    ("rug_tatami", "畳ラグ", "decor", 55, 3, False, "3,2", "tatami rug", ""),
    ("scroll_calligraphy", "掛軸", "decor", 50, 2, False, "1,2", "calligraphy scroll", ""),
    ("incense_burner", "香炉", "decor", 25, 1, False, "1,1", "incense burner", ""),
    ("water_basin", "手水鉢", "decor", 60, 2, False, "1,1", "tsukubai basin", ""),
    ("wind_chime", "風鈴", "decor", 40, 2, False, "1,1", "wind chime", ""),
    ("tea_caddy", "茶入", "decor", 35, 1, False, "1,1", "tea caddy", ""),
    ("wagashi_plate", "和菓子皿", "decor", 30, 1, False, "1,1", "wagashi plate", ""),
    ("speaker_washi", "和紙スピーカー", "audio", 100, 3, False, "2,1", "washi speakers", ""),
    ("shamisen_stand", "三味線", "audio", 120, 4, False, "2,1", "shamisen", ""),
    ("koto_corner", "琴コーナー", "audio", 150, 4, False, "2,2", "koto", ""),
    ("cat_calico_ryokan", "三毛猫", "pet", 150, 3, False, "1,1", "calico cat", ""),
    ("dog_shiba_garden", "庭の柴犬", "pet", 150, 3, False, "1,1", "shiba dog", ""),
    ("koi_fish_pet", "錦鯉", "pet", 130, 3, False, "1,1", "koi fish", ""),
    ("tea_grinder", "茶臼", "decor", 45, 2, False, "1,1", "tea grinder", ""),
    ("matcha_bowl_set", "茶碗セット", "decor", 40, 1, False, "1,1", "matcha bowls", ""),
    ("engawa_bench", "縁側ベンチ", "furniture", 90, 3, False, "3,1", "engawa bench", ""),
    ("futon_stack", "布団山", "furniture", 70, 2, False, "2,1", "futon stack", ""),
    ("geta_rack", "下駄棚", "decor", 30, 1, False, "1,1", "geta rack", ""),
    ("ume_branch", "梅の枝", "decor", 50, 2, False, "1,2", "plum branch", ""),
    ("moss_stone", "苔石", "decor", 35, 1, False, "1,1", "moss stone", ""),
    ("tea_whisk_stand", "茶筅立て", "decor", 25, 1, False, "1,1", "chasen stand", ""),
    ("hot_spring_steam", "湯気演出", "decor", 80, 4, False, "2,2", "onsen steam", ""),
    ("noren_curtain", "暖簾", "decor", 55, 2, False, "2,1", "noren curtain", ""),
    ("garden_bridge", "小橋", "decor", 100, 4, False, "3,1", "garden bridge", ""),
    ("lotus_pond", "蓮池", "decor", 95, 4, False, "2,2", "lotus pond", ""),
    ("tea_ceremony_shelf", "茶道棚", "furniture", 110, 3, False, "2,2", "tea ceremony shelf", ""),
    ("zabuton_pair", "座布団ペア", "furniture", 40, 1, False, "2,1", "zabuton pair", ""),
    ("washi_lamp", "和紙ランプ", "lantern", 65, 2, False, "1,1", "washi lamp", ""),
    ("sakura_branch", "桜の枝", "decor", 60, 2, False, "1,2", "sakura branch", ""),
]

PREMIUM_ITEMS = [
    # sakura_spring (10)
    ("wp_sakura_pink", "桜壁", "wallpaper", 0, 1, True, "1,1", "sakura pink wall", "sakura_spring"),
    ("fl_petal_path", "花びら道", "floor", 0, 1, True, "1,1", "petal path floor", "sakura_spring"),
    ("lantern_sakura", "桜提灯", "lantern", 0, 1, True, "2,1", "sakura lantern", "sakura_spring"),
    ("decor_sakura_tree", "桜の木", "decor", 0, 1, True, "2,2", "sakura tree", "sakura_spring"),
    ("decor_hanami_mat", "花見シート", "decor", 0, 1, True, "3,2", "hanami mat", "sakura_spring"),
    ("decor_sakura_fan", "桜扇子", "decor", 0, 1, True, "1,1", "sakura fan", "sakura_spring"),
    ("furniture_sakura_table", "桜テーブル", "furniture", 0, 1, True, "2,2", "sakura table", "sakura_spring"),
    ("pet_sakura_cat", "桜猫", "pet", 0, 1, True, "1,1", "sakura cat", "sakura_spring"),
    ("audio_sakura_bells", "桜鈴", "audio", 0, 1, True, "1,1", "sakura bells", "sakura_spring"),
    ("decor_petal_jar", "花びら瓶", "decor", 0, 1, True, "1,1", "petal jar", "sakura_spring"),
    # momiji_autumn (10)
    ("wp_momiji", "紅葉壁", "wallpaper", 0, 1, True, "1,1", "momiji wall", "momiji_autumn"),
    ("fl_maple_leaves", "落ち葉床", "floor", 0, 1, True, "1,1", "maple leaf floor", "momiji_autumn"),
    ("lantern_aki", "秋灯籠", "lantern", 0, 1, True, "1,2", "autumn lantern", "momiji_autumn"),
    ("decor_maple_tree", "紅葉の木", "decor", 0, 1, True, "2,2", "maple tree", "momiji_autumn"),
    ("decor_kuri_basket", "栗かご", "decor", 0, 1, True, "1,1", "chestnut basket", "momiji_autumn"),
    ("decor_tsukimi_rabbit", "月見うさぎ", "decor", 0, 1, True, "1,1", "tsukimi rabbit", "momiji_autumn"),
    ("furniture_kotatsu", "こたつ", "furniture", 0, 1, True, "3,2", "kotatsu", "momiji_autumn"),
    ("pet_tanuki", "たぬき", "pet", 0, 1, True, "1,1", "tanuki", "momiji_autumn"),
    ("audio_autumn_koto", "秋の琴", "audio", 0, 1, True, "2,1", "autumn koto", "momiji_autumn"),
    ("decor_momiji_fan", "紅葉扇子", "decor", 0, 1, True, "1,1", "momiji fan", "momiji_autumn"),
    # onsen_twilight (11)
    ("wp_steam_blue", "湯気壁", "wallpaper", 0, 1, True, "1,1", "steam blue wall", "onsen_twilight"),
    ("fl_wet_stone", "濡れた石", "floor", 0, 1, True, "1,1", "wet stone floor", "onsen_twilight"),
    ("lantern_onsen", "温泉灯", "lantern", 0, 1, True, "1,1", "onsen lantern", "onsen_twilight"),
    ("decor_yukata_rack", "浴衣掛け", "decor", 0, 1, True, "1,2", "yukata rack", "onsen_twilight"),
    ("decor_steam_pot", "湯けむり壺", "decor", 0, 1, True, "1,1", "steam pot", "onsen_twilight"),
    ("decor_yuzu_basket", "柚子籠", "decor", 0, 1, True, "1,1", "yuzu basket", "onsen_twilight"),
    ("furniture_onsen_tub", "檜風呂", "furniture", 0, 1, True, "3,2", "hinoki tub", "onsen_twilight"),
    ("pet_crane", "鶴", "pet", 0, 1, True, "1,1", "crane", "onsen_twilight"),
    ("audio_waterfall", "滝の音", "audio", 0, 1, True, "2,1", "waterfall audio", "onsen_twilight"),
    ("decor_twilight_moon", "夕月", "decor", 0, 1, True, "1,2", "twilight moon", "onsen_twilight"),
    ("decor_sento_sign", "銭湯看板", "decor", 0, 1, True, "2,1", "sento sign", "onsen_twilight"),
    # tea_ceremony (12)
    ("wp_tea_room", "茶室壁", "wallpaper", 0, 1, True, "1,1", "tea room wall", "tea_ceremony"),
    ("fl_tatami_dark", "濃畳", "floor", 0, 1, True, "1,1", "dark tatami", "tea_ceremony"),
    ("lantern_cha", "茶室灯", "lantern", 0, 1, True, "1,1", "tea room lantern", "tea_ceremony"),
    ("decor_chasen_set", "茶筅一式", "decor", 0, 1, True, "1,1", "chasen set", "tea_ceremony"),
    ("decor_chashaku", "茶杓", "decor", 0, 1, True, "1,1", "chashaku", "tea_ceremony"),
    ("decor_flower_ikebana", "生け花", "decor", 0, 1, True, "1,2", "ikebana", "tea_ceremony"),
    ("furniture_tokonoma", "床の間", "furniture", 0, 1, True, "3,2", "tokonoma", "tea_ceremony"),
    ("decor_wagashi_tier", "和菓子三段", "decor", 0, 1, True, "1,1", "wagashi tier", "tea_ceremony"),
    ("decor_tea_scroll", "茶掛軸", "decor", 0, 1, True, "1,2", "tea scroll", "tea_ceremony"),
    ("audio_tea_bell", "茶鈴", "audio", 0, 1, True, "1,1", "tea bell", "tea_ceremony"),
    ("pet_tea_cat", "茶室猫", "pet", 0, 1, True, "1,1", "tea cat", "tea_ceremony"),
    ("decor_matcha_stone", "抹茶石", "decor", 0, 1, True, "1,1", "matcha stone", "tea_ceremony"),
    # snow_garden (12)
    ("wp_snow_white", "雪壁", "wallpaper", 0, 1, True, "1,1", "snow white wall", "snow_garden"),
    ("fl_snow_garden", "雪庭床", "floor", 0, 1, True, "1,1", "snow garden floor", "snow_garden"),
    ("lantern_yuki", "雪見灯", "lantern", 0, 1, True, "1,1", "snow lantern", "snow_garden"),
    ("decor_snowman", "雪だるま", "decor", 0, 1, True, "1,1", "snowman", "snow_garden"),
    ("decor_ice_lantern", "氷灯籠", "decor", 0, 1, True, "1,2", "ice lantern", "snow_garden"),
    ("decor_camellia", "椿", "decor", 0, 1, True, "1,2", "camellia", "snow_garden"),
    ("furniture_kotatsu_winter", "冬こたつ", "furniture", 0, 1, True, "3,2", "winter kotatsu", "snow_garden"),
    ("pet_snow_rabbit", "雪うさぎ", "pet", 0, 1, True, "1,1", "snow rabbit", "snow_garden"),
    ("audio_wind_snow", "雪風音", "audio", 0, 1, True, "2,1", "snow wind", "snow_garden"),
    ("decor_frost_pine", "霜松", "decor", 0, 1, True, "1,2", "frost pine", "snow_garden"),
    ("decor_hot_pot", "鍋", "decor", 0, 1, True, "1,1", "hot pot", "snow_garden"),
    ("decor_oshiruko_set", "おしるこ膳", "decor", 0, 1, True, "1,1", "oshiruko set", "snow_garden"),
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

ROOT = os.path.join(os.path.dirname(__file__), "..", "themes", "japanese_ryokan", "resources", "decor")
INDEX_PATH = os.path.join(os.path.dirname(__file__), "..", "themes", "japanese_ryokan", "data", "decor_index.gd")


def write_tres(row):
    id_, name, cat, price, lvl, prem, gs, hint, pack = row
    gx, gy = gs.split(",")
    prem_s = "true" if prem else "false"
    path = os.path.join(ROOT, f"{id_}.tres")
    with open(path, "w", encoding="utf-8") as f:
        f.write(TPL.format(id=id_, name=name, cat=cat, price=price, gx=gx, gy=gy, lvl=lvl, prem=prem_s, hint=hint, pack=pack))


def write_index():
    ids = sorted(os.path.basename(f)[:-5] for f in glob.glob(os.path.join(ROOT, "*.tres")))
    lines = [
        "extends RefCounted",
        "class_name RyokanDecorIndex",
        "## Ryokan decor resource index — auto-generated by tools/gen_ryokan_decor_tres.py",
        "",
        "const IDS: Array[String] = [",
    ]
    for i in range(0, len(ids), 6):
        lines.append("\t" + ", ".join('"%s"' % x for x in ids[i : i + 6]) + ",")
    lines.append("]")
    with open(INDEX_PATH, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(f"decor_index.gd: {len(ids)} ids")


def main():
    os.makedirs(ROOT, exist_ok=True)
    all_items = FREE_ITEMS + PREMIUM_ITEMS
    for row in all_items:
        write_tres(row)
    write_index()
    print(f"created {len(all_items)} tres ({len(FREE_ITEMS)} free + {len(PREMIUM_ITEMS)} premium)")


if __name__ == "__main__":
    main()