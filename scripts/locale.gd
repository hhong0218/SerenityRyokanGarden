extends Node
## Autoload: 런타임 다국어(i18n). 기본 영어(en), 한국어(ko)/일본어(ja) 전환.
## .godot 임포트 캐시에 의존하지 않도록 번역을 코드에 내장(클론 친화).
## 사용: Locale.t("KEY")  ·  포맷은 호출부에서: Locale.t("PERFECT") % bonus
## 새 언어 추가 = LOCALES에 코드/라벨 추가 + 각 STRINGS 항목에 해당 코드 번역 추가.

signal locale_changed

const DEFAULT_LOCALE := "en"

# 선택 가능 언어 (순서 = 메뉴 표시 순서)
const LOCALES: Array = [
	{"code": "en", "label": "English"},
	{"code": "ko", "label": "한국어"},
	{"code": "ja", "label": "日本語"},
]

var _current: String = DEFAULT_LOCALE
var _theme_overlay: Dictionary = {}

# key -> {en, ko, ja}.  %d/%s 포맷 자리표시자는 그대로 유지.
const STRINGS := {
	# ── 공통 버튼/HUD ──
	"BTN_CLOSE":        {"en": "Close",                 "ko": "닫기",                "ja": "閉じる"},
	"BTN_DECOR":        {"en": "🛋 Decorate",           "ko": "🛋 꾸미기",           "ja": "🛋 模様替え"},
	"BTN_COLLECTION":   {"en": "📖 Collection",         "ko": "📖 도감",             "ja": "📖 図鑑"},
	"BTN_TECHTREE":     {"en": "🔬 Tech Tree",          "ko": "🔬 테크트리",         "ja": "🔬 テックツリー"},
	"BTN_REWARD_AD":    {"en": "🎬 Watch Ad to Unlock", "ko": "🎬 광고 보고 해금",   "ja": "🎬 広告を見て解放"},
	"BTN_INVITE":       {"en": "🔗 Invite Friends",     "ko": "🔗 친구 초대 (보상)", "ja": "🔗 友達を招待"},
	"BTN_LANGUAGE":     {"en": "🌐 Language",           "ko": "🌐 언어",             "ja": "🌐 言語"},
	"BTN_SNAPSHOT":     {"en": "📸 Share Cafe",         "ko": "📸 카페 공유",        "ja": "📸 カフェを共有"},
	"SNAPSHOT_SAVED":   {"en": "📸 Cafe snapshot saved! Caption copied — share your Refuge 🌧️", "ko": "📸 카페 스냅샷 저장! 캡션 복사됨 — 공유해보세요 🌧️", "ja": "📸 カフェのスナップ保存! キャプションをコピー — シェアしよう 🌧️"},
	"SNAPSHOT_CAPTION": {"en": "I opened my cafe at NeonRainRefuge 🌧️ What seat are you taking tonight?\n🎮 https://lofiharu.itch.io/cozy-neon-rain-cafe\n🎵 @NeonRainRefuge", "ko": "NeonRainRefuge에서 내 카페를 열었어요 🌧️ 오늘 밤 당신의 좌석은?\n🎮 https://lofiharu.itch.io/cozy-neon-rain-cafe\n🎵 @NeonRainRefuge", "ja": "NeonRainRefugeでカフェを開きました 🌧️ 今夜の席は?\n🎮 https://lofiharu.itch.io/cozy-neon-rain-cafe\n🎵 @NeonRainRefuge"},
	"AMBIENT_ON":       {"en": "🎵 Ambient ON",         "ko": "🎵 Ambient ON",       "ja": "🎵 Ambient ON"},
	"AMBIENT_OFF":      {"en": "🌧 Ambient OFF",        "ko": "🌧 Ambient OFF",      "ja": "🌧 Ambient OFF"},
	"AD_BANNER":        {"en": "📢 Ad Banner Placeholder (Normal Mode)", "ko": "📢 Ad Banner Placeholder (일반 모드)", "ja": "📢 広告バナー(通常モード)"},
	"AD_TOGGLE":        {"en": "Show Banner",           "ko": "배너 표시",           "ja": "バナー表示"},
	"LEVEL_UP":         {"en": "Cafe Lv.%d!",           "ko": "카페 Lv.%d!",         "ja": "カフェ Lv.%d!"},
	"LANG_TITLE":       {"en": "Language",              "ko": "언어 선택",           "ja": "言語選択"},

	# ── 주문 UI ──
	"ORDER_TITLE":          {"en": "☕ Orders",              "ko": "☕ 주문 대기",        "ja": "☕ 注文待ち"},
	"ORDER_TITLE_N":        {"en": "☕ Orders (%d)",         "ko": "☕ 주문 대기 (%d)",   "ja": "☕ 注文待ち (%d)"},
	"ORDER_WAIT_CUSTOMER":  {"en": "Waiting for customers…", "ko": "손님을 기다리는 중…", "ja": "お客さんを待っています…"},
	"ORDER_LABEL":          {"en": "Order: %s",             "ko": "주문: %s",            "ja": "注文: %s"},
	"BTN_COOK":             {"en": "🍳 Brew",               "ko": "🍳 조리하기",         "ja": "🍳 調理する"},
	"TIP":                  {"en": "+%d tip",               "ko": "+%d 팁",              "ja": "+%d チップ"},

	# ── 브루 모달 ──
	"BREW_HINT":   {"en": "Pick ingredients to finish the cup · Mistakes are fine — match the recipe for a ✨Perfect bonus!", "ko": "재료를 골라 컵을 완성하세요 · 틀려도 OK, 맞추면 ✨퍼펙트 보너스!", "ja": "材料を選んでカップを完成 · 間違えてもOK、レシピ通りなら✨パーフェクトボーナス!"},
	"BREW_PICK":   {"en": "🥤 Pick your ingredients", "ko": "🥤 재료를 골라보세요",  "ja": "🥤 材料を選んでね"},
	"BTN_SERVE":   {"en": "☕ Serve",                "ko": "☕ 서빙",              "ja": "☕ 提供"},
	"PERFECT":     {"en": "✨ Perfect! +%d💰",       "ko": "✨ 퍼펙트! +%d💰",     "ja": "✨ パーフェクト! +%d💰"},
	"SERVED":      {"en": "Served ☕",               "ko": "서빙 완료 ☕",         "ja": "提供完了 ☕"},

	# ── 레시피 카테고리 ──
	"CAT_base":    {"en": "☕ Base",    "ko": "☕ 베이스", "ja": "☕ ベース"},
	"CAT_milk":    {"en": "🥛 Milk",    "ko": "🥛 밀크",   "ja": "🥛 ミルク"},
	"CAT_syrup":   {"en": "🍯 Syrup",   "ko": "🍯 시럽",   "ja": "🍯 シロップ"},
	"CAT_topping": {"en": "🍦 Topping", "ko": "🍦 토핑",   "ja": "🍦 トッピング"},

	# ── 재료 (ING_<id>) — 이모지 포함 ──
	"ING_espresso":   {"en": "☕ Espresso",    "ko": "☕ 에스프레소", "ja": "☕ エスプレッソ"},
	"ING_herbtea":    {"en": "🌿 Herb",        "ko": "🌿 허브",       "ja": "🌿 ハーブ"},
	"ING_cocoa_b":    {"en": "🍫 Cocoa",       "ko": "🍫 코코아",     "ja": "🍫 ココア"},
	"ING_matcha_b":   {"en": "🍵 Matcha",      "ko": "🍵 말차",       "ja": "🍵 抹茶"},
	"ING_coldbrew_b": {"en": "🧊 Cold Brew",   "ko": "🧊 콜드브루",   "ja": "🧊 コールドブリュー"},
	"ING_cake_b":     {"en": "🍰 Cake Base",   "ko": "🍰 케이크 시트","ja": "🍰 ケーキ生地"},
	"ING_no_milk":    {"en": "🚫 None",        "ko": "🚫 없음",       "ja": "🚫 なし"},
	"ING_milk":       {"en": "🥛 Milk",        "ko": "🥛 우유",       "ja": "🥛 ミルク"},
	"ING_oatmilk":    {"en": "🌾 Oat Milk",    "ko": "🌾 오트밀크",   "ja": "🌾 オーツミルク"},
	"ING_no_syrup":   {"en": "🚫 None",        "ko": "🚫 없음",       "ja": "🚫 なし"},
	"ING_caramel":    {"en": "🍮 Caramel",     "ko": "🍮 카라멜",     "ja": "🍮 キャラメル"},
	"ING_vanilla":    {"en": "🌼 Vanilla",     "ko": "🌼 바닐라",     "ja": "🌼 バニラ"},
	"ING_neon_syrup": {"en": "💖 Neon Syrup",  "ko": "💖 네온 시럽",  "ja": "💖 ネオンシロップ"},
	"ING_no_topping": {"en": "🚫 None",        "ko": "🚫 없음",       "ja": "🚫 なし"},
	"ING_foam":       {"en": "☁️ Foam",        "ko": "☁️ 폼",         "ja": "☁️ フォーム"},
	"ING_whip":       {"en": "🍦 Whip",        "ko": "🍦 휘핑",       "ja": "🍦 ホイップ"},
	"ING_glaze":      {"en": "✨ Neon Glaze",  "ko": "✨ 네온 글레이즈","ja": "✨ ネオングレーズ"},
	"ING_neon_powder":{"en": "🌟 Neon Powder", "ko": "🌟 네온 파우더","ja": "🌟 ネオンパウダー"},

	# ── 음료 (DRINK_<id>) ──
	"DRINK_americano":     {"en": "Rain Americano",     "ko": "레인 아메리카노",     "ja": "レインアメリカーノ"},
	"DRINK_latte":         {"en": "Neon Latte",         "ko": "네온 라떼",           "ja": "ネオンラテ"},
	"DRINK_tea":           {"en": "Herbal Tea",         "ko": "허브 티",             "ja": "ハーブティー"},
	"DRINK_mocha":         {"en": "Cozy Mocha",         "ko": "코지 모카",           "ja": "コージーモカ"},
	"DRINK_matcha":        {"en": "Mist Matcha",        "ko": "미스트 말차",         "ja": "ミスト抹茶"},
	"DRINK_cocoa":         {"en": "Velvet Cocoa",       "ko": "벨벳 코코아",         "ja": "ベルベットココア"},
	"DRINK_cake":          {"en": "Neon Cake",          "ko": "네온 케이크",         "ja": "ネオンケーキ"},
	"DRINK_coldbrew":      {"en": "Midnight Cold Brew", "ko": "미드나잇 콜드브루",   "ja": "ミッドナイトコールドブリュー"},
	"DRINK_special_blend": {"en": "Special Blend",      "ko": "스페셜 블렌드",       "ja": "スペシャルブレンド"},
	"DRINK_galaxy_latte":  {"en": "Galaxy Latte",       "ko": "갤럭시 라떼",         "ja": "ギャラクシーラテ"},
	"DRINK_neon_float":    {"en": "Neon Float",         "ko": "네온 플로트",         "ja": "ネオンフロート"},
	"DRINK_signature":     {"en": "LoFiHaru Signature", "ko": "LoFiHaru 시그니처",   "ja": "LoFiHaruシグネチャー"},
	"DRINK_usucha":           {"en": "Usucha",              "ko": "우스차 (薄茶)",        "ja": "薄茶"},
	"DRINK_matcha_latte":     {"en": "Matcha Latte",        "ko": "말차 라떼",            "ja": "抹茶ラテ"},
	"DRINK_koicha":           {"en": "Koicha",              "ko": "고이차 (濃茶)",        "ja": "濃茶"},
	"DRINK_hojicha_latte":    {"en": "Hojicha Latte",       "ko": "호지차 라떼",          "ja": "ほうじ茶ラテ"},
	"DRINK_genmaicha":        {"en": "Genmaicha",           "ko": "현미차",               "ja": "玄米茶"},
	"DRINK_matcha_affogato":  {"en": "Matcha Affogato",     "ko": "말차 아포가토",        "ja": "抹茶アフォガート"},
	"DRINK_signature_matcha": {"en": "Ryokan Matcha",       "ko": "료칸 말차",            "ja": "旅館抹茶"},
	"DRINK_yuzu_tea":         {"en": "Yuzu Tea",            "ko": "유자차",               "ja": "柚子茶"},
	"DRINK_amazake":          {"en": "Amazake",             "ko": "아마자케",             "ja": "甘酒"},
	"DRINK_warabi_mochi":     {"en": "Warabi Mochi",        "ko": "와라비모치",           "ja": "わらび餅"},
	"DRINK_omotenashi_set":   {"en": "Omotenashi Set",      "ko": "오모테나시 세트",      "ja": "おもてなし膳"},
	"DRINK_sakura_latte":     {"en": "Sakura Latte",        "ko": "사쿠라 라떼",          "ja": "桜ラテ"},
	"DRINK_hanami_dango":     {"en": "Hanami Dango",        "ko": "하나미 당고",          "ja": "花見団子"},
	"DRINK_sakura_mochi":     {"en": "Sakura Mochi",        "ko": "사쿠라 모치",          "ja": "桜餅"},
	"DRINK_hojicha_premium":  {"en": "Premium Hojicha",     "ko": "프리미엄 호지차",      "ja": "特選ほうじ茶"},
	"DRINK_kuri_manju":       {"en": "Chestnut Manju",      "ko": "밤 만주",              "ja": "栗まんじゅう"},
	"DRINK_wagashi_set":      {"en": "Wagashi Set",         "ko": "와가시 세트",          "ja": "和菓子セット"},
	"DRINK_yuzu_onsen_tea":   {"en": "Yuzu Onsen Tea",      "ko": "유자 온천차",          "ja": "柚子温泉茶"},
	"DRINK_onsen_manju":      {"en": "Onsen Manju",         "ko": "온천 만주",            "ja": "温泉まんじゅう"},
	"DRINK_ceremonial_koicha":{"en": "Ceremonial Koicha",   "ko": "다도 고이차",          "ja": "茶道濃茶"},
	"DRINK_wagashi_nerikiri": {"en": "Nerikiri Wagashi",    "ko": "네리키리",             "ja": "練り切り"},
	"DRINK_oshiruko":         {"en": "Oshiruko",            "ko": "오시루코",             "ja": "おしるこ"},
	"DRINK_yudofu":           {"en": "Yudofu",              "ko": "유도후",               "ja": "湯豆腐"},
	"DRINK_shirokoicha":      {"en": "Shiro Koicha",        "ko": "시로 고이차",          "ja": "白濃茶"},

	# ── 데코 (DECOR_<id>) ──
	# 프리미엄 팩 신규 28종
	"DECOR_cat_orange":     {"en": "Orange Tabby",   "ko": "오렌지 태비",   "ja": "オレンジタビー"},
	"DECOR_cat_black":      {"en": "Black Cat",      "ko": "까만 고양이",   "ja": "黒猫"},
	"DECOR_cat_calico":     {"en": "Calico Cat",     "ko": "삼색 고양이",   "ja": "三毛猫"},
	"DECOR_cat_gray":       {"en": "Gray Cat",       "ko": "회색 고양이",   "ja": "グレー猫"},
	"DECOR_cat_siamese":    {"en": "Siamese Cat",    "ko": "샴 고양이",     "ja": "シャム猫"},
	"DECOR_dog_white_terrier": {"en": "White Terrier", "ko": "화이트 테리어", "ja": "ホワイトテリア"},
	"DECOR_dog_yorkshire":  {"en": "Yorkshire Terrier", "ko": "요크셔 테리어", "ja": "ヨークシャテリア"},
	"DECOR_dog_corgi":      {"en": "Corgi",          "ko": "코기",          "ja": "コーギー"},
	"DECOR_dog_shiba":      {"en": "Shiba Inu",      "ko": "시바견",        "ja": "柴犬"},
	"DECOR_dog_husky":      {"en": "Husky",          "ko": "허스키",        "ja": "ハスキー"},
	"DECOR_dog_pug":        {"en": "Pug",            "ko": "퍼그",          "ja": "パグ"},
	"DECOR_cat_tower":      {"en": "Cat Tower",      "ko": "캣타워",        "ja": "キャットタワー"},
	"DECOR_dog_house":      {"en": "Dog House",      "ko": "강아지집",      "ja": "犬小屋"},
	"DECOR_pet_bowl":       {"en": "Pet Bowl",       "ko": "밥그릇",        "ja": "ペットボウル"},
	"DECOR_cyber_skyline":  {"en": "Neon Skyline",   "ko": "네온 스카이라인", "ja": "ネオンスカイライン"},
	"DECOR_cyber_dragon":   {"en": "Neon Dragon",    "ko": "네온 드래곤",   "ja": "ネオンドラゴン"},
	"DECOR_cyber_holopalm": {"en": "Holo Palm",      "ko": "홀로 야자수",   "ja": "ホロパーム"},
	"DECOR_cyber_stool":    {"en": "Cyber Stool",    "ko": "사이버 스툴",   "ja": "サイバースツール"},
	"DECOR_cyber_arcade":   {"en": "Arcade Machine", "ko": "아케이드 머신", "ja": "アーケード機"},
	"DECOR_cyber_clock":    {"en": "Cyber Clock",    "ko": "사이버 시계",   "ja": "サイバークロック"},
	"DECOR_cyber_globe":    {"en": "Data Globe",     "ko": "데이터 글로브", "ja": "データグローブ"},
	"DECOR_cyber_synth":    {"en": "Neon Synth",     "ko": "네온 신스",     "ja": "ネオンシンセ"},
	"DECOR_cyber_drone":    {"en": "Hover Drone",    "ko": "호버 드론",     "ja": "ホバードローン"},
	"DECOR_cyber_katana":   {"en": "Neon Katana",    "ko": "네온 카타나",   "ja": "ネオン刀"},
	"DECOR_mid_lamp":       {"en": "Midnight Lamp",  "ko": "미드나잇 램프", "ja": "ミッドナイトランプ"},
	"DECOR_mid_moonwin":    {"en": "Moonlit Window", "ko": "달빛 창",       "ja": "月明かりの窓"},
	"DECOR_mid_candletrio": {"en": "Candle Trio",    "ko": "캔들 삼총사",   "ja": "キャンドルトリオ"},
	"DECOR_mid_stargarland":{"en": "Star Garland",   "ko": "별빛 갈런드",   "ja": "星のガーランド"},
	"DECOR_mid_armchair":   {"en": "Navy Armchair",  "ko": "네이비 안락의자", "ja": "ネイビーアームチェア"},
	"DECOR_neon_coffee_sign": {"en": "Coffee Neon Sign", "ko": "커피 네온 간판",  "ja": "コーヒーネオン看板"},
	"DECOR_neon_drink":     {"en": "Cocktail Neon",   "ko": "칵테일 네온",   "ja": "カクテルネオン"},
	"DECOR_neon_music":     {"en": "Music Neon",      "ko": "뮤직 네온",     "ja": "ミュージックネオン"},
	"DECOR_neon_ramen":     {"en": "Ramen Neon",      "ko": "라멘 네온",     "ja": "ラーメンネオン"},
	"DECOR_booth_neon":     {"en": "Neon Booth",          "ko": "네온 부스석",       "ja": "ネオンブース席"},
	"DECOR_bird_neon":      {"en": "Neon Bird",           "ko": "네온 새",           "ja": "ネオンバード"},
	"DECOR_books_stack":    {"en": "Book Stack",          "ko": "책 더미",           "ja": "本の山"},
	"DECOR_chair_soft":     {"en": "Soft Chair",          "ko": "소프트 의자",       "ja": "ソフトチェア"},
	"DECOR_cat_window":     {"en": "Window Cat",          "ko": "창가 고양이",       "ja": "窓辺の猫"},
	"DECOR_candle_set":     {"en": "Candle Set",          "ko": "캔들 세트",         "ja": "キャンドルセット"},
	"DECOR_cnt_classic":    {"en": "Classic Counter",     "ko": "클래식 카운터",     "ja": "クラシックカウンター"},
	"DECOR_dog_sleepy":     {"en": "Sleepy Dog",          "ko": "잠꾸러기 강아지",   "ja": "居眠り犬"},
	"DECOR_fl_checker":     {"en": "Checker Tile Floor",  "ko": "체커 타일 바닥",    "ja": "チェッカータイル床"},
	"DECOR_fl_neongrid":    {"en": "Neon Grid Floor",     "ko": "네온 그리드 바닥",  "ja": "ネオングリッド床"},
	"DECOR_fl_warmwood":    {"en": "Warm Wood Floor",     "ko": "웜우드 바닥",       "ja": "ウォームウッド床"},
	"DECOR_lp_shelf":       {"en": "LP Record Shelf",     "ko": "LP 레코드 선반",    "ja": "LPレコード棚"},
	"DECOR_neon_coffee":    {"en": "COFFEE Neon",         "ko": "COFFEE 네온",       "ja": "COFFEEネオン"},
	"DECOR_neon_lofiharu":  {"en": "LoFiHaru Neon",       "ko": "LoFiHaru 네온",     "ja": "LoFiHaruネオン"},
	"DECOR_neon_heart":     {"en": "Heart Neon",          "ko": "하트 네온",         "ja": "ハートネオン"},
	"DECOR_neon_open":      {"en": "OPEN Neon Sign",      "ko": "OPEN 네온사인",     "ja": "OPENネオンサイン"},
	"DECOR_neon_rain":      {"en": "RAIN Neon",           "ko": "RAIN 네온",         "ja": "RAINネオン"},
	"DECOR_plant_bonsai":   {"en": "Bonsai",              "ko": "분재",              "ja": "盆栽"},
	"DECOR_plant_cactus":   {"en": "Cactus",              "ko": "선인장",            "ja": "サボテン"},
	"DECOR_plant_flower":   {"en": "Flower Vase",         "ko": "꽃병",              "ja": "花瓶"},
	"DECOR_plant_hanging":  {"en": "Hanging Plant",       "ko": "행잉 플랜트",       "ja": "ハンギングプランツ"},
	"DECOR_plant_monstera": {"en": "Monstera",            "ko": "몬스테라",          "ja": "モンステラ"},
	"DECOR_plant_palm":     {"en": "Palm Tree",           "ko": "야자수",            "ja": "ヤシの木"},
	"DECOR_plant_succulent":{"en": "Succulent",           "ko": "다육이",            "ja": "多肉植物"},
	"DECOR_poster_album":   {"en": "Album Poster",        "ko": "앨범 포스터",       "ja": "アルバムポスター"},
	"DECOR_rug_cozy":       {"en": "Cozy Rug",            "ko": "코지 러그",         "ja": "コージーラグ"},
	"DECOR_sofa_corner":    {"en": "Corner Sofa",         "ko": "코너 소파",         "ja": "コーナーソファ"},
	"DECOR_speaker_pair":   {"en": "Speaker Pair",        "ko": "스피커 한 쌍",      "ja": "スピーカーペア"},
	"DECOR_stool_bar":      {"en": "Bar Stool",           "ko": "바 스툴",           "ja": "バースツール"},
	"DECOR_tbl_round":      {"en": "Round Table",         "ko": "라운드 테이블",     "ja": "ラウンドテーブル"},
	"DECOR_turntable_gold": {"en": "Gold Turntable Skin", "ko": "골드 턴테이블 스킨","ja": "ゴールドターンテーブル"},
	"DECOR_wp_cyberpunk":   {"en": "Cyberpunk Wallpaper", "ko": "사이버펑크 벽지",   "ja": "サイバーパンク壁紙"},
	"DECOR_wp_midnight":    {"en": "Midnight Blue Wallpaper", "ko": "미드나잇 블루 벽지", "ja": "ミッドナイトブルー壁紙"},
	"DECOR_wp_neon_pink":   {"en": "Neon Pink Wallpaper", "ko": "네온 핑크 벽지",    "ja": "ネオンピンク壁紙"},
	"DECOR_wp_woodtone":    {"en": "Wood Tone Wallpaper", "ko": "우드톤 벽지",       "ja": "ウッドトーン壁紙"},
	"DECOR_espresso_machine": {"en": "Espresso Machine", "ko": "에스프레소 머신",   "ja": "エスプレッソマシン"},
	"DECOR_pour_over":      {"en": "Pour-Over Station",   "ko": "푸어오버 스테이션", "ja": "プアオーバーステーション"},
	"DECOR_coffee_grinder": {"en": "Coffee Grinder",      "ko": "커피 그라인더",     "ja": "コーヒーグラインダー"},
	"DECOR_bean_sacks":     {"en": "Coffee Bean Sacks",   "ko": "원두 자루",         "ja": "コーヒー豆の袋"},
	"DECOR_pastry_case":    {"en": "Pastry Case",         "ko": "디저트 쇼케이스",   "ja": "ペストリーケース"},
	"DECOR_mug_rack":       {"en": "Mug Rack",            "ko": "머그 랙",           "ja": "マグラック"},
	"DECOR_blender":        {"en": "Smoothie Blender",    "ko": "스무디 블렌더",     "ja": "スムージーブレンダー"},
	"DECOR_tea_set":        {"en": "Tea Brewing Set",     "ko": "티 세트",           "ja": "ティーセット"},
	"DECOR_coffee_table":   {"en": "Coffee Table",        "ko": "커피 테이블",       "ja": "コーヒーテーブル"},
	"DECOR_water_dispenser":{"en": "Water Dispenser",     "ko": "정수기",            "ja": "ウォーターサーバー"},
	"DECOR_cake_stand":     {"en": "Cake Stand",          "ko": "케이크 스탠드",     "ja": "ケーキスタンド"},
	"DECOR_bookshelf":      {"en": "Bookshelf",           "ko": "책장",              "ja": "本棚"},
	"DECOR_neon_arrow":     {"en": "Neon Arrow Sign",     "ko": "네온 화살표",       "ja": "ネオン矢印サイン"},
	"DECOR_fairy_lights":   {"en": "Fairy Lights",        "ko": "전구 장식",         "ja": "フェアリーライト"},
	"DECOR_jukebox":        {"en": "Neon Jukebox",        "ko": "네온 주크박스",     "ja": "ネオンジュークボックス"},
	"DECOR_floor_lamp":     {"en": "Floor Lamp",          "ko": "플로어 램프",       "ja": "フロアランプ"},
	"DECOR_chalkboard_menu":{"en": "Chalkboard Menu",     "ko": "칠판 메뉴",         "ja": "黒板メニュー"},
	"DECOR_wall_clock":     {"en": "Wall Clock",          "ko": "벽시계",            "ja": "壁掛け時計"},
	# ── ryokan decor (auto: tools/gen_ryokan_locale_decor.py) ──
	"DECOR_wp_washi_cream": {"en": "Washi Cream Wall", "ko": "와시 크림 벽", "ja": "和紙クリーム壁"},
	"DECOR_wp_indigo": {"en": "Indigo Wall", "ko": "남색 벽", "ja": "藍染壁"},
	"DECOR_wp_moss": {"en": "Moss Wall", "ko": "이끼 벽", "ja": "苔壁"},
	"DECOR_fl_tatami": {"en": "Tatami Floor", "ko": "다다미 바닥", "ja": "畳フロア"},
	"DECOR_fl_stone_path": {"en": "Stone Path", "ko": "돌길 바닥", "ja": "石畳"},
	"DECOR_fl_zen_gravel": {"en": "Zen Gravel", "ko": "고산수 모래", "ja": "枯山水砂"},
	"DECOR_cnt_wooden": {"en": "Wooden Counter", "ko": "나무 카운터", "ja": "木製カウンター"},
	"DECOR_chabudai": {"en": "Chabudai Table", "ko": "좌식 탁자", "ja": "ちゃぶ台"},
	"DECOR_tbl_zabuton": {"en": "Zabuton Table Set", "ko": "좌탁 세트", "ja": "座卓セット"},
	"DECOR_chair_zabuton": {"en": "Zabuton Cushion", "ko": "방석", "ja": "座布団"},
	"DECOR_sofa_engawa": {"en": "Engawa Sofa", "ko": "엔가와 소파", "ja": "縁側ソファ"},
	"DECOR_shelf_tea": {"en": "Tea Shelf", "ko": "다도 선반", "ja": "茶棚"},
	"DECOR_lantern_welcome": {"en": "Welcome Lantern", "ko": "맞이 등불", "ja": "迎え提灯"},
	"DECOR_stone_lantern": {"en": "Stone Lantern", "ko": "석등", "ja": "石灯籠"},
	"DECOR_lantern_paper": {"en": "Paper Lantern", "ko": "종이 등", "ja": "行灯"},
	"DECOR_lantern_path": {"en": "Garden Path Light", "ko": "정원 등", "ja": "庭園灯"},
	"DECOR_kyusu_set": {"en": "Kyusu Tea Set", "ko": "다구 세트", "ja": "急須セット"},
	"DECOR_shoji_panel": {"en": "Shoji Screen", "ko": "쇼지", "ja": "障子"},
	"DECOR_koi_pond_edge": {"en": "Koi Pond Edge", "ko": "잉어 연못", "ja": "錦鯉池"},
	"DECOR_bonsai_pine": {"en": "Black Pine Bonsai", "ko": "소나무 분재", "ja": "黒松盆栽"},
	"DECOR_torii_mini": {"en": "Mini Torii", "ko": "미니 토리이", "ja": "ミニ鳥居"},
	"DECOR_zen_rake": {"en": "Zen Rake", "ko": "고산수 갈퀴", "ja": "枯山水レーキ"},
	"DECOR_plant_bamboo": {"en": "Bamboo", "ko": "대나무", "ja": "竹"},
	"DECOR_plant_maple": {"en": "Maple Branch", "ko": "단풍 가지", "ja": "紅葉枝"},
	"DECOR_rug_tatami": {"en": "Tatami Rug", "ko": "다다미 러그", "ja": "畳ラグ"},
	"DECOR_scroll_calligraphy": {"en": "Calligraphy Scroll", "ko": "서예 족자", "ja": "掛軸"},
	"DECOR_incense_burner": {"en": "Incense Burner", "ko": "향로", "ja": "香炉"},
	"DECOR_water_basin": {"en": "Water Basin", "ko": "수반", "ja": "手水鉢"},
	"DECOR_wind_chime": {"en": "Wind Chime", "ko": "풍경", "ja": "風鈴"},
	"DECOR_tea_caddy": {"en": "Tea Caddy", "ko": "다기", "ja": "茶入"},
	"DECOR_wagashi_plate": {"en": "Wagashi Plate", "ko": "와가시 접시", "ja": "和菓子皿"},
	"DECOR_speaker_washi": {"en": "Washi Speakers", "ko": "와시 스피커", "ja": "和紙スピーカー"},
	"DECOR_shamisen_stand": {"en": "Shamisen", "ko": "샤미센", "ja": "三味線"},
	"DECOR_koto_corner": {"en": "Koto Corner", "ko": "가야금 코너", "ja": "琴コーナー"},
	"DECOR_cat_calico_ryokan": {"en": "Calico Cat", "ko": "삼색 고양이", "ja": "三毛猫"},
	"DECOR_dog_shiba_garden": {"en": "Garden Shiba", "ko": "정원 시바견", "ja": "庭の柴犬"},
	"DECOR_koi_fish_pet": {"en": "Koi Fish", "ko": "잉어", "ja": "錦鯉"},
	"DECOR_tea_grinder": {"en": "Tea Grinder", "ko": "차 맷돌", "ja": "茶臼"},
	"DECOR_matcha_bowl_set": {"en": "Matcha Bowl Set", "ko": "말차 다기 세트", "ja": "茶碗セット"},
	"DECOR_engawa_bench": {"en": "Engawa Bench", "ko": "엔가와 벤치", "ja": "縁側ベンチ"},
	"DECOR_futon_stack": {"en": "Futon Stack", "ko": "이불 더미", "ja": "布団山"},
	"DECOR_geta_rack": {"en": "Geta Rack", "ko": "게타 선반", "ja": "下駄棚"},
	"DECOR_ume_branch": {"en": "Plum Branch", "ko": "매화 가지", "ja": "梅の枝"},
	"DECOR_moss_stone": {"en": "Moss Stone", "ko": "이끼 돌", "ja": "苔石"},
	"DECOR_tea_whisk_stand": {"en": "Chasen Stand", "ko": "차거름 대", "ja": "茶筅立て"},
	"DECOR_hot_spring_steam": {"en": "Onsen Steam", "ko": "온천 김", "ja": "湯気演出"},
	"DECOR_noren_curtain": {"en": "Noren Curtain", "ko": "노렌", "ja": "暖簾"},
	"DECOR_garden_bridge": {"en": "Garden Bridge", "ko": "정원 다리", "ja": "小橋"},
	"DECOR_lotus_pond": {"en": "Lotus Pond", "ko": "연꽃 연못", "ja": "蓮池"},
	"DECOR_tea_ceremony_shelf": {"en": "Tea Ceremony Shelf", "ko": "다도 선반", "ja": "茶道棚"},
	"DECOR_zabuton_pair": {"en": "Zabuton Pair", "ko": "방석 한 쌍", "ja": "座布団ペア"},
	"DECOR_washi_lamp": {"en": "Washi Lamp", "ko": "와시 램프", "ja": "和紙ランプ"},
	"DECOR_sakura_branch": {"en": "Sakura Branch", "ko": "벚꽃 가지", "ja": "桜の枝"},

	# ── 데코 카테고리 (CAT_<id>) ──
	"CAT_wallpaper": {"en": "Wallpaper", "ko": "벽지",   "ja": "壁紙"},
	"CAT_floor":     {"en": "Floor",     "ko": "바닥",   "ja": "床"},
	"CAT_furniture": {"en": "Furniture", "ko": "가구",   "ja": "家具"},
	"CAT_neon":      {"en": "Neon",      "ko": "네온",   "ja": "ネオン"},
	"CAT_lantern":   {"en": "Lantern",   "ko": "등불",   "ja": "提灯"},
	"CAT_decor":     {"en": "Decor",     "ko": "소품",   "ja": "小物"},
	"CAT_audio":     {"en": "Audio",     "ko": "오디오", "ja": "オーディオ"},
	"CAT_pet":       {"en": "Pet",       "ko": "펫",     "ja": "ペット"},

	# ── 데코 UI ──
	"DECOR_TITLE":       {"en": "🛋 Decorate Cafe",       "ko": "🛋 카페 꾸미기",      "ja": "🛋 カフェを飾る"},
	"BTN_PLACE":         {"en": "Place",                  "ko": "배치",                "ja": "配置"},
	"BTN_REMOVE":        {"en": "Remove",                 "ko": "철거",                "ja": "撤去"},
	"BTN_REMOVE_ALL":    {"en": "Remove All",             "ko": "전체철거",            "ja": "全撤去"},
	"BTN_PREMIUM_PACK":  {"en": "✨ Premium Pack",        "ko": "✨ 프리미엄 팩",      "ja": "✨ プレミアムパック"},
	"DECOR_FREE":        {"en": "Free",                   "ko": "무료",                "ja": "無料"},
	"DECOR_SELECT_ITEM": {"en": "Select an item · Coin %d · Lv.%d", "ko": "아이템을 선택하세요 · Coin %d · Lv.%d", "ja": "アイテムを選択 · Coin %d · Lv.%d"},
	"DECOR_OWNED":       {"en": "Owned",                  "ko": "보유",                "ja": "所持"},
	"DECOR_NOT_OWNED":   {"en": "Not owned",              "ko": "미보유",              "ja": "未所持"},
	"DECOR_PREMIUM_TAG": {"en": " · Premium",             "ko": " · 프리미엄",         "ja": " · プレミアム"},

	# ── 데코 배치/철거 피드백 ──
	"DECOR_HINT_PLACE":      {"en": "Click to place · F = flip · Right-click to cancel", "ko": "클릭해 배치 · F=좌우반전 · 우클릭 취소", "ja": "クリックで配置 · F=左右反転 · 右クリックでキャンセル"},
	"DECOR_HINT_REMOVE":     {"en": "Click furniture to remove · Right-click to cancel", "ko": "철거할 가구를 클릭하세요 · 우클릭 취소", "ja": "撤去する家具をクリック · 右クリックでキャンセル"},
	"DECOR_OCCUPIED":        {"en": "Something's already here", "ko": "여기엔 이미 다른 가구가 있어요", "ja": "ここには既に家具があります"},
	"DECOR_NO_COIN":         {"en": "Not enough coins! (%d💰 needed)", "ko": "코인 부족! (%d💰 필요)", "ja": "コイン不足! (%d💰 必要)"},
	"DECOR_PLACED":          {"en": "Placed ✨",            "ko": "배치 완료 ✨",        "ja": "配置完了 ✨"},
	"DECOR_NONE_NEAR":       {"en": "No furniture nearby",  "ko": "가까운 가구가 없어요","ja": "近くに家具がありません"},
	"DECOR_REMOVE_ALL_DONE": {"en": "All decor cleared",    "ko": "전체 철거 완료",      "ja": "全撤去完了"},
	"DECOR_REMOVE_DONE":     {"en": "Removed",              "ko": "철거 완료",           "ja": "撤去完了"},
	"DECOR_NEED_UNLOCK":     {"en": "🔬 Unlock it in the Tech Tree first", "ko": "🔬 먼저 테크트리에서 해금하세요", "ja": "🔬 先にテックツリーで解放してください"},
	"DECOR_TAG_LOCKED":      {"en": "🔬 Tech Tree",         "ko": "🔬 테크트리",         "ja": "🔬 テックツリー"},

	# ── 도감 & 업적 ──
	"COLLECTION_TITLE": {"en": "📖 Collection & Achievements", "ko": "📖 도감 & 업적", "ja": "📖 図鑑 & 実績"},
	"COLLECTION_STATS": {"en": "🛋 Collection %.0f%% · 🥤 Drinks %d · 🏆 Achievements %d/%d\nLv.%d · %d💰", "ko": "🛋 도감 %.0f%% · 🥤 음료 %d종 · 🏆 업적 %d/%d\nLv.%d · %d💰", "ja": "🛋 図鑑 %.0f%% · 🥤 ドリンク %d種 · 🏆 実績 %d/%d\nLv.%d · %d💰"},

	# ── 업적 (ACH_<id>) ──
	"ACH_first_serve":     {"en": "First Cup",            "ko": "첫 한 잔",            "ja": "最初の一杯"},
	"ACH_serve_100":       {"en": "100 Cups Served",      "ko": "100잔 달성",          "ja": "100杯達成"},
	"ACH_serve_500":       {"en": "500 Cups Served",      "ko": "500잔 달성",          "ja": "500杯達成"},
	"ACH_first_decor":     {"en": "First Decoration",     "ko": "첫 꾸미기",           "ja": "初めての模様替え"},
	"ACH_decorator_pro":   {"en": "Decor Pro (10 placed)","ko": "데코 장인 (10개 배치)","ja": "デコの達人 (10個設置)"},
	"ACH_neon_trio":       {"en": "Neon Trio",            "ko": "네온 3종",            "ja": "ネオン3種"},
	"ACH_neon_master":     {"en": "Neon Master (5)",      "ko": "네온 마스터 (5종)",   "ja": "ネオンマスター (5種)"},
	"ACH_level_5":         {"en": "Lv.5 Cafe",            "ko": "Lv.5 카페",           "ja": "Lv.5カフェ"},
	"ACH_level_10":        {"en": "Lv.10 Cafe",           "ko": "Lv.10 카페",          "ja": "Lv.10カフェ"},
	"ACH_collection_half": {"en": "Collection 50%",       "ko": "도감 50%",            "ja": "図鑑50%"},
	"ACH_collection_full": {"en": "Collection 100%",      "ko": "도감 100% 완성",      "ja": "図鑑100%達成"},
	"ACH_drink_master":    {"en": "Drink Master (8 unlocked)", "ko": "음료 마스터 (8종 해금)", "ja": "ドリンクマスター (8種解禁)"},
	"ACH_first_regular":   {"en": "First Regular",        "ko": "첫 단골",             "ja": "初めての常連"},
	"ACH_tip_lover":       {"en": "Tip Lover",            "ko": "팁 마니아",           "ja": "チップマニア"},
	"ACH_big_spender":     {"en": "Big Spender (500💰)",  "ko": "큰손 (500💰 소비)",   "ja": "大尽 (500💰消費)"},
	"ACH_invite_friend":   {"en": "Invite a Friend",      "ko": "친구 초대",           "ja": "友達を招待"},
	"ACH_yt_supporter":    {"en": "LoFiHaru Supporter",   "ko": "LoFiHaru 응원",       "ja": "LoFiHaru応援"},

	# ── 음악 플레이어 ──
	"MUSIC_NO_TRACK":    {"en": "♪ No tracks — add .ogg to assets/audio/", "ko": "♪ 트랙 없음 — assets/audio/ 에 .ogg 추가", "ja": "♪ トラックなし — assets/audio/ に .ogg 追加"},
	"MUSIC_COMING_SOON": {"en": "♪ Neon Rain %d  ·  Coming soon", "ko": "♪ Neon Rain %d  ·  곧 공개", "ja": "♪ Neon Rain %d  ·  近日公開"},
	"MUSIC_TRACK":       {"en": "♪ Neon Rain %d",        "ko": "♪ Neon Rain %d",      "ja": "♪ Neon Rain %d"},
	"MUSIC_LINK":        {"en": "🎵 Open LoFiHaru Radio (YouTube)", "ko": "🎵 LoFiHaru 라디오 열기 (유튜브)", "ja": "🎵 LoFiHaruラジオを開く (YouTube)"},
	"YT_MENU_BTN":       {"en": "▶ PureFlow.Aesthetic", "ko": "▶ PureFlow.Aesthetic", "ja": "▶ PureFlow.Aesthetic"},
	"YT_CHANNEL":        {"en": "📺 Visit Channel", "ko": "📺 채널 방문", "ja": "📺 チャンネルを見る"},
	"YT_8H_MIX":         {"en": "🌙 8-Hour Healing Mix", "ko": "🌙 8시간 힐링 믹스", "ja": "🌙 8時間ヒーリングミックス"},
	"YT_LIVE":           {"en": "🔴 Live Stream", "ko": "🔴 라이브 스트림", "ja": "🔴 ライブ配信"},
	"YT_SUBSCRIBE":      {"en": "🔔 Subscribe", "ko": "🔔 구독하기", "ja": "🔔 チャンネル登録"},
	"BTN_THEME":         {"en": "🏯 Theme", "ko": "🏯 테마", "ja": "🏯 テーマ"},
	"THEME_CYBERPUNK":   {"en": "Cozy Neon Rain Cafe", "ko": "코지 네온 비 카페", "ja": "ネオン雨カフェ"},
	"THEME_JAPANESE_RYOKAN": {"en": "Serenity Ryokan Garden", "ko": "고요한 료칸 정원", "ja": "静寂の旅館庭園"},
	"THEME_SWITCH_OK":   {"en": "Switched to %s", "ko": "%s(으)로 전환", "ja": "%s に切り替え"},

	# ── 결제/후원 ──
	"BTN_KOFI":       {"en": "☕ Support on Ko-fi", "ko": "☕ Ko-fi 후원", "ja": "☕ Ko-fiで応援"},
	"SUPPORT_TITLE":  {"en": "☕ Support",          "ko": "☕ 후원",       "ja": "☕ 応援"},
	"PACK_cyberpunk": {"en": "Neon Cyberpunk Pack", "ko": "네온 사이버펑크 팩", "ja": "ネオンサイバーパンクパック"},
	"PACK_midnight":  {"en": "Midnight Cafe Pack",  "ko": "미드나잇 카페 팩",   "ja": "ミッドナイトカフェパック"},
	"PACK_pets":      {"en": "Cozy Pets Pack",      "ko": "코지 펫 팩",         "ja": "コージーペットパック"},
	"PACK_sakura_spring":   {"en": "Sakura Spring Pack",   "ko": "벚꽃 봄 팩",       "ja": "桜の春パック"},
	"PACK_momiji_autumn":   {"en": "Maple Autumn Pack",    "ko": "단풍 가을 팩",     "ja": "紅葉の秋パック"},
	"PACK_onsen_twilight":  {"en": "Twilight Onsen Pack",  "ko": "황혼 온천 팩",     "ja": "湯けむりの夕パック"},
	"PACK_tea_ceremony":    {"en": "Tea Ceremony Pack",    "ko": "다도 팩",          "ja": "茶道の間パック"},
	"PACK_snow_garden":     {"en": "Winter Snow Garden Pack", "ko": "설경 정원 팩",  "ja": "雪庭の静寂パック"},
	"PACKDESC_cyberpunk": {"en": "Full neon cyberpunk — wallpaper to arcade, 15 items", "ko": "풀 네온 사이버펑크 — 벽지부터 아케이드까지 15종", "ja": "フルネオンサイバーパンク — 壁紙からアーケードまで15種"},
	"PACKDESC_midnight":  {"en": "Cozy midnight mood — lamp, moon, candles, 9 items",   "ko": "포근한 한밤 무드 — 램프·달빛·캔들 9종",       "ja": "心地よい真夜中ムード — ランプ・月・キャンドル9種"},
	"PACKDESC_pets":      {"en": "5 cats + 6 dogs + cat tower, dog house, bowl — 14 items", "ko": "고양이 5 + 강아지 6 + 캣타워·강아지집·밥그릇 14종", "ja": "猫5 + 犬6 + キャットタワー・犬小屋・ボウル14種"},
	"PACKDESC_sakura_spring":  {"en": "Full bloom sakura — 10 decor + 3 menus", "ko": "만개 벚꽃 — 데코 10종 + 메뉴 3종", "ja": "満開の桜 — デコ10種 + メニュー3種"},
	"PACKDESC_momiji_autumn":  {"en": "Autumn maple & kotatsu — 10 decor + 3 menus", "ko": "가을 단풍·코타츠 — 10종 + 메뉴 3종", "ja": "紅葉とこたつ — 10種 + メニュー3種"},
	"PACKDESC_onsen_twilight": {"en": "Twilight onsen — hinoki tub & steam, 11 decor", "ko": "황혼 온천 — 11종 + 메뉴 3종", "ja": "夕暮れ温泉 — 11種 + メニュー3種"},
	"PACKDESC_tea_ceremony":   {"en": "Tea room tokonoma — 12 decor + 3 menus", "ko": "茶室床の間 — 12종 + 메뉴 3종", "ja": "茶室床の間 — 12種 + メニュー3種"},
	"PACKDESC_snow_garden":    {"en": "Snow garden silence — 12 decor + 3 menus", "ko": "설경 정원 — 12종 + 메뉴 3종", "ja": "雪庭の静寂 — 12種 + メニュー3種"},
	"TIER_STANDARD":  {"en": "STANDARD",             "ko": "STANDARD",           "ja": "STANDARD"},
	"TIER_PREMIUM":   {"en": "PREMIUM",              "ko": "PREMIUM",            "ja": "PREMIUM"},
	"TIER_DELUXE":    {"en": "DELUXE",               "ko": "DELUXE",             "ja": "DELUXE"},
	"REDEEM_ITEMS":   {"en": "items",                "ko": "종",                 "ja": "種"},
	"REDEEM_HINT":    {"en": "Buy a pack on Ko-fi → enter your code here", "ko": "Ko-fi에서 팩 구매 → 받은 코드를 입력하세요", "ja": "Ko-fiでパック購入 → コードを入力"},
	"BTN_REDEEM":     {"en": "🎟️ Redeem Code",      "ko": "🎟️ 코드 입력",       "ja": "🎟️ コード入力"},
	"REDEEM_OK":      {"en": "unlocked!",            "ko": "해금!",              "ja": "解放!"},
	"REDEEM_USED":    {"en": "Code already used",    "ko": "이미 사용된 코드입니다", "ja": "使用済みのコードです"},
	"REDEEM_INVALID": {"en": "Invalid code",         "ko": "유효하지 않은 코드입니다", "ja": "無効なコードです"},
	"REDEEM_WAIT":    {"en": "Too many tries — wait 30s", "ko": "시도 과다 — 30초 후 다시", "ja": "試行が多すぎます — 30秒待って"},
	"AD_REWARD_COINS": {"en": "🎁 +%d coins!",         "ko": "🎁 +%d 코인!",        "ja": "🎁 +%dコイン!"},

	# ── 초대 ──
	"INVITE_COPIED": {"en": "Invite link copied!",  "ko": "초대 링크 복사됨!",   "ja": "招待リンクをコピーしました!"},
	"INVITE_REWARD": {"en": "🎁 Invite reward! Limited neon + 50💰", "ko": "🎁 초대 보상 지급! 한정 네온 + 50💰", "ja": "🎁 招待報酬! 限定ネオン + 50💰"},

	# ── 테크트리 분기 (BRANCH_<id>) ──
	"BRANCH_espresso": {"en": "Espresso Road",  "ko": "에스프레소 로드", "ja": "エスプレッソロード"},
	"BRANCH_tea":      {"en": "Tea & Dessert",  "ko": "티 & 디저트",     "ja": "ティー＆デザート"},
	"BRANCH_neon":     {"en": "Neon Signature", "ko": "네온 시그니처",   "ja": "ネオンシグネチャー"},
	"BRANCH_mood":     {"en": "Mood Stage",     "ko": "무드 스테이지",   "ja": "ムードステージ"},
	"BRANCH_barista":  {"en": "Barista Bar",    "ko": "바리스타 바",     "ja": "バリスタバー"},

	# ── 테크트리 UI ──
	"TT_TITLE":      {"en": "🔬 Brewing Tech Tree", "ko": "🔬 브루잉 테크트리", "ja": "🔬 ブリューイング テックツリー"},
	"TT_SUBTITLE":   {"en": "Spend gold to unlock drinks, decor & tracks", "ko": "골드로 음료·데코·트랙을 해금하세요", "ja": "ゴールドでドリンク・デコ・トラックを解放"},
	"TT_GOLD":       {"en": "💰 %d gold  ·  %d / 52 unlocked", "ko": "💰 %d 골드  ·  해금 %d / 52", "ja": "💰 %d ゴールド  ·  解放 %d / 52"},
	"TT_UNLOCKED":   {"en": "Unlocked",     "ko": "해금됨",   "ja": "解放済み"},
	"TT_NEED_GOLD":  {"en": "Need more gold", "ko": "골드 부족", "ja": "ゴールド不足"},
	"TT_LOCKED":     {"en": "Locked",       "ko": "잠김",     "ja": "ロック中"},
	"TT_UNLOCK_FLOAT": {"en": "✨ Unlocked! %s", "ko": "✨ 해금! %s", "ja": "✨ 解放! %s"},
}


func _ready() -> void:
	var saved := str(SaveManager.data.get("locale", DEFAULT_LOCALE))
	_current = saved if _is_valid(saved) else DEFAULT_LOCALE


func _is_valid(code: String) -> bool:
	for l in LOCALES:
		if l["code"] == code:
			return true
	return false


func current() -> String:
	return _current


func set_locale(code: String) -> void:
	if not _is_valid(code) or code == _current:
		return
	_current = code
	SaveManager.data["locale"] = code
	SaveManager.save_game()
	locale_changed.emit()


## 키 번역. 없으면 en 폴백, 그것도 없으면 키 자체 반환.
func apply_theme_overlay(overlay: Dictionary) -> void:
	_theme_overlay = overlay
	locale_changed.emit()


func t(key: String) -> String:
	var row: Dictionary = _theme_overlay.get(key, STRINGS.get(key, {}))
	if row.is_empty():
		return key
	return str(row.get(_current, row.get(DEFAULT_LOCALE, key)))


## 음료 이름 (DRINK_<id>)
func drink_name(drink_id: String) -> String:
	return t("DRINK_" + drink_id)


## 데코 이름 (DECOR_<id>)
func decor_name(decor_id: String) -> String:
	return t("DECOR_" + decor_id)
