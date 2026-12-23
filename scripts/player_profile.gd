extends Node

const SAVE_PATH := "user://player_profile.json"
const SUPABASE_URL := "https://athyxpcnsvowvhatxmdx.supabase.co"
const SUPABASE_KEY := "sb_publishable_ONbZtCVhMKv9kKDwuKBZDw_-ZudpZIr"
const OAUTH_PORT := 8765
const OAUTH_REDIRECT := "http://127.0.0.1:8765/callback"

const CLASS_ORDER: Array = ["mage", "assassin", "knight", "ranger", "necromancer"]

const CLASSES: Dictionary = {
	"mage": {
		"name": "Pháp Sư",
		"hp": 5,
		"style": "Hoàn thành từ → Tung phép",
		"passive": "Cộng dồn nguyên tố Lửa / Băng / Sét",
		"color": "#a870ff"
	},
	"assassin": {
		"name": "Sát Thủ",
		"hp": 4,
		"style": "Gõ nhanh (<1s) → Crit x2",
		"passive": "Tăng tốc tích Nộ & bạo kích cao",
		"color": "#4ad9cc"
	},
	"knight": {
		"name": "Kiếm Sĩ",
		"hp": 7,
		"style": "Bền bỉ & Đẩy lùi quái",
		"passive": "Máu trâu, trụ vững trước Boss",
		"color": "#6cb2ff"
	},
	"ranger": {
		"name": "Xạ Thủ",
		"hp": 5,
		"style": "Nhanh tay bắn liên thanh",
		"passive": "Ưu tiên sát thương & vàng rơi",
		"color": "#7ce063"
	},
	"necromancer": {
		"name": "Triệu Hồi",
		"hp": 5,
		"style": "Trị từ dài & Nguyền rủa",
		"passive": "Sát thương mạnh lên quái khó/Boss",
		"color": "#63e09d"
	}
}

var account_name: String = ""
var hero_name: String = ""
var hero_class: String = "mage"
var hero_level: int = 1
var hero_exp: int = 0
var weapon_level: int = 0
var weapon_tier: int = 1
var total_gold: int = 0
var gems: int = 100
var selected_biome: int = 0
var unlocked_chapter: int = 0
var best_wave: int = 0
var max_combo: int = 0
var is_guest: bool = true
var language: String = "vi"
var open_create_on_start: bool = false
var checkin_claimed: bool = false
var afk_claimed: bool = false
var quest_claimed: bool = false
var ad_spin_date: String = ""
var ad_spin_count: int = 0

const RUNE_ORDER: Array = ["fire", "frost", "lightning", "poison", "holy"]

const RUNE_DATA: Dictionary = {
	"fire": {"key": "A", "name_vi": "Rune Lửa (+DMG)", "name_en": "Fire Rune (+DMG)", "bg": "#6e2414", "border": "#ff6a2b"},
	"frost": {"key": "E", "name_vi": "Rune Băng (+Chậm)", "name_en": "Frost Rune (+Slow)", "bg": "#154463", "border": "#5ce1ff"},
	"lightning": {"key": "S", "name_vi": "Rune Sét (+ULT)", "name_en": "Volt Rune (+ULT)", "bg": "#4d4512", "border": "#ffe14d"},
	"poison": {"key": "I", "name_vi": "Rune Độc (+Vàng)", "name_en": "Poison Rune (+Gold)", "bg": "#174d27", "border": "#52e878"},
	"holy": {"key": "O", "name_vi": "Rune Thánh (+Hồi HP)", "name_en": "Holy Rune (+Heal)", "bg": "#5e4816", "border": "#ffd866"}
}

var equipped_gear: Dictionary = {
	"helmet": 1,
	"armor": 1,
	"boots": 1,
	"ring": 1,
	"amulet": 1
}

const TIER_REQ_LEVELS: Array = [1, 20, 40, 65, 85]

var inventory_items: Array = []
var owned_runes: Array = []
var equipped_runes: Dictionary = {}
var secret_rift_biome: int = -1
var secret_rift_wave: int = 0

const I18N: Dictionary = {
	"vi": {
		"rail_quest": "Nhiệm vụ",
		"rail_checkin": "Điểm danh",
		"rail_afk": "Quà AFK",
		"rail_rank": "Xếp hạng",
		"rail_pvp": "PvP 1v1",
		"rail_tower": "Tháp",
		"tab_tuong": "Tướng",
		"tab_tui": "Túi",
		"tab_sanh": "Sảnh",
		"tab_ren": "Rèn",
		"tab_shop": "Shop",
		"battle": "CHIẾN ĐẤU",
		"biome_0": "Chương 1: Rừng Đêm",
		"biome_1": "Chương 2: Phế Tích",
		"biome_2": "Chương 3: Cổng Thành",
		"biome_3": "Chương 4: Núi Lửa",
		"biome_4": "Chương 5: Đỉnh Tuyết",
		"hero_title": "THÔNG TIN ANH HÙNG",
		"bag_title": "TÚI ĐỒ & PHÍM CỔ NGỮ",
		"forge_title": "LÒ RÈN CƯỜNG HÓA",
		"shop_title": "CỬA HÀNG & MỞ RƯƠNG",
		"change_class": "ĐỔI HỆ / TẠO LẠI",
		"go_forge": "TỚI LÒ RÈN NÂNG CẤP",
		"settings_title": "CÀI ĐẶT",
		"lang_btn": "Ngôn ngữ: Tiếng Việt",
		"logout_btn": "ĐĂNG XUẤT",
		"close_btn": "ĐÓNG",
		"claim_btn": "NHẬN",
		"top_rank": "TOP 5 CAO THỦ",
		"open_chest": "MỞ RƯƠNG (50 GEM)",
		"exchange_btn": "ĐỔI NGAY (200G)",
		"exchange_lbl": "Đổi 200 Vàng  →  50 Kim Cương",
		"forge_note": "Đổi ngoại hình vũ khí ở +4, +7, +10, +13!",
		"forge_max": "ĐÃ MAX +15"
	},
	"en": {
		"rail_quest": "Daily Quest",
		"rail_checkin": "7-Day",
		"rail_afk": "AFK Chest",
		"rail_rank": "Ranking",
		"rail_pvp": "PvP Arena",
		"rail_tower": "Tower",
		"tab_tuong": "Hero",
		"tab_tui": "Bag",
		"tab_sanh": "Lobby",
		"tab_ren": "Forge",
		"tab_shop": "Shop",
		"battle": "BATTLE",
		"biome_0": "Stage 1: Moonlit Forest",
		"biome_1": "Stage 2: Ancient Ruins",
		"biome_2": "Stage 3: Castle Gate",
		"biome_3": "Stage 4: Volcanic Cave",
		"biome_4": "Stage 5: Frozen Peaks",
		"hero_title": "HERO INFO",
		"bag_title": "BAG & RUNE KEYCAPS",
		"forge_title": "BLACKSMITH FORGE",
		"shop_title": "SHOP & CHESTS",
		"change_class": "CHANGE CLASS",
		"go_forge": "OPEN FORGE",
		"settings_title": "SETTINGS",
		"lang_btn": "Language: English",
		"logout_btn": "LOGOUT",
		"close_btn": "CLOSE",
		"claim_btn": "CLAIM",
		"top_rank": "TOP 5 PLAYERS",
		"open_chest": "OPEN CHEST (50 GEM)",
		"exchange_btn": "EXCHANGE (200G)",
		"exchange_lbl": "200 Gold  →  50 Gems",
		"forge_note": "Weapon evolves at +4, +7, +10, +13!",
		"forge_max": "MAX +15"
	}
}

# OAuth local callback listener state
var _oauth_server: TCPServer = null
var _oauth_provider: String = ""
var _oauth_callback: Callable
var _oauth_timeout: float = 0.0


func _ready() -> void:
	load_profile()


func _process(delta: float) -> void:
	if _oauth_server == null:
		return
	_oauth_timeout -= delta
	if _oauth_timeout <= 0.0:
		var cb: Callable = _oauth_callback
		_stop_oauth_server()
		if cb.is_valid():
			cb.call(false, "Hết thời gian chờ đăng nhập trình duyệt.", false)
		return

	if _oauth_server.is_connection_available():
		var peer: StreamPeerTCP = _oauth_server.take_connection()
		if peer != null:
			_handle_oauth_connection(peer)


func _stop_oauth_server() -> void:
	if _oauth_server != null:
		_oauth_server.stop()
		_oauth_server = null


func get_class_data(cls_id: String = "") -> Dictionary:
	var key: String = cls_id if not cls_id.is_empty() else hero_class
	if CLASSES.has(key):
		return CLASSES[key]
	return CLASSES["mage"]


func has_saved_hero() -> bool:
	return not hero_name.is_empty() and CLASSES.has(hero_class)


func tr_text(key: String) -> String:
	var lang_dict: Dictionary = I18N.get(language, I18N["vi"])
	if lang_dict.has(key):
		return str(lang_dict[key])
	return key


func toggle_language() -> void:
	language = "en" if language == "vi" else "vi"
	save_profile()


func get_weapon_prefix(cls_id: String = "") -> String:
	var c: String = hero_class if cls_id.is_empty() else cls_id
	if c == "mage":
		return "staff"
	elif c == "assassin":
		return "dagger"
	elif c == "ranger":
		return "bow"
	elif c == "necromancer":
		return "scythe"
	return "sword"


func get_aura_tier() -> int:
	var armor_t: int = int(equipped_gear.get("armor", 1))
	return clampi(maxi(weapon_tier, armor_t), 1, 5)


func ensure_secret_rift() -> void:
	if secret_rift_biome < 0 or secret_rift_wave <= 0:
		roll_next_secret_rift()


func roll_next_secret_rift() -> void:
	secret_rift_biome = randi_range(0, 4)
	secret_rift_wave = randi_range(3, 8)
	save_profile()


func req_level_for_tier(tier: int) -> int:
	var idx: int = clampi(tier - 1, 0, TIER_REQ_LEVELS.size() - 1)
	return int(TIER_REQ_LEVELS[idx])


func exp_to_next_level() -> int:
	return 100 + (hero_level - 1) * 45


func add_exp(amount: int) -> bool:
	if hero_level >= 100:
		return false
	hero_exp += amount
	var leveled: bool = false
	while hero_level < 100 and hero_exp >= exp_to_next_level():
		hero_exp -= exp_to_next_level()
		hero_level += 1
		leveled = true
	return leveled


func generate_gear_for_chest(chest_type: String) -> Dictionary:
	var slots: Array = ["helmet", "armor", "boots", "ring", "amulet"]
	var slot: String = str(slots[randi() % slots.size()])
	var cls: String = "any"
	if slot == "helmet" or slot == "armor" or slot == "boots":
		cls = str(CLASS_ORDER[randi() % CLASS_ORDER.size()])
	var roll: int = randi_range(1, 100)
	var tier: int = 1
	if chest_type == "common":
		# 30 Gem: 55% T1, 35% T2, 10% T3
		if roll > 90:
			tier = 3
		elif roll > 55:
			tier = 2
		else:
			tier = 1
	elif chest_type == "epic":
		# 80 Gem: 45% T2, 40% T3, 15% T4
		if roll > 85:
			tier = 4
		elif roll > 45:
			tier = 3
		else:
			tier = 2
	else:
		# Mythic 180 Gem: 35% T3, 45% T4, 20% T5
		if roll > 80:
			tier = 5
		elif roll > 35:
			tier = 4
		else:
			tier = 3
	return {
		"id": "it_%d_%d" % [Time.get_ticks_msec(), randi_range(100, 999)],
		"slot": slot,
		"hero_class": cls,
		"tier": tier,
		"req_level": req_level_for_tier(tier),
		"bonus_cp": tier * 45
	}


func generate_random_gear(max_tier: int = 5) -> Dictionary:
	var slots: Array = ["helmet", "armor", "boots", "ring", "amulet"]
	var slot: String = str(slots[randi() % slots.size()])
	var cls: String = "any"
	if slot == "helmet" or slot == "armor" or slot == "boots":
		cls = str(CLASS_ORDER[randi() % CLASS_ORDER.size()])
	var roll: int = randi_range(1, 100)
	var tier: int = 1
	if roll > 92:
		tier = 5
	elif roll > 78:
		tier = 4
	elif roll > 55:
		tier = 3
	elif roll > 25:
		tier = 2
	tier = clampi(tier, 1, clampi(max_tier, 1, 5))
	return {
		"id": "it_%d_%d" % [Time.get_ticks_msec(), randi_range(100, 999)],
		"slot": slot,
		"hero_class": cls,
		"tier": tier,
		"req_level": req_level_for_tier(tier),
		"bonus_cp": tier * 45
	}


func can_equip_item(item: Dictionary) -> Dictionary:
	var req_cls: String = str(item.get("hero_class", "any"))
	var req_lv: int = int(item.get("req_level", 1))
	if req_cls != "any" and req_cls != hero_class:
		var cd: Dictionary = get_class_data(req_cls)
		return {"ok": false, "reason": "Khác hệ (%s)" % str(cd["name"])}
	if hero_level < req_lv:
		return {"ok": false, "reason": "Cần Lv.%d" % req_lv}
	return {"ok": true, "reason": ""}


func equip_item(item_id: String) -> Dictionary:
	var idx: int = -1
	for i in range(inventory_items.size()):
		var it: Dictionary = inventory_items[i]
		if str(it.get("id", "")) == item_id:
			idx = i
			break
	if idx == -1:
		return {"ok": false, "reason": "Không tìm thấy"}
	var item: Dictionary = inventory_items[idx]
	var chk: Dictionary = can_equip_item(item)
	if not bool(chk["ok"]):
		return chk
	var slot: String = str(item.get("slot", "armor"))
	var old_tier: int = int(equipped_gear.get(slot, 1))
	equipped_gear[slot] = clampi(int(item.get("tier", 1)), 1, 5)
	inventory_items.remove_at(idx)
	if old_tier > 1:
		var old_cls: String = "any" if (slot == "ring" or slot == "amulet") else hero_class
		inventory_items.append({
			"id": "it_%d_%d" % [Time.get_ticks_msec(), randi_range(100, 999)],
			"slot": slot,
			"hero_class": old_cls,
			"tier": old_tier,
			"req_level": req_level_for_tier(old_tier),
			"bonus_cp": old_tier * 45
		})
	save_profile()
	cloud_equip_item(item_id, slot)
	sync_to_cloud()
	return {"ok": true, "reason": ""}


func get_remaining_ad_spins() -> int:
	var today: String = Time.get_date_string_from_system()
	if ad_spin_date != today:
		ad_spin_date = today
		ad_spin_count = 0
	return maxi(0, 3 - ad_spin_count)


func consume_ad_spin() -> bool:
	if get_remaining_ad_spins() <= 0:
		return false
	ad_spin_count += 1
	save_profile()
	return true


func get_sell_value(tier: int) -> Dictionary:
	var t: int = clampi(tier, 1, 5)
	if t == 1:
		return {"gold": 50, "gems": 0}
	elif t == 2:
		return {"gold": 120, "gems": 0}
	elif t == 3:
		return {"gold": 260, "gems": 0}
	elif t == 4:
		return {"gold": 500, "gems": 15}
	return {"gold": 1000, "gems": 40}


func get_rarity_name(tier: int, en_lang: bool = false) -> String:
	var t: int = clampi(tier, 1, 5)
	var names_vi: Array = ["Thường", "Hiếm", "Sử Thi", "Truyền Thuyết", "Thần Thoại"]
	var names_en: Array = ["Common", "Rare", "Epic", "Legendary", "Mythic"]
	return str(names_en[t - 1]) if en_lang else str(names_vi[t - 1])


func unequip_slot(slot: String) -> bool:
	if not equipped_gear.has(slot):
		return false
	var cur_tier: int = int(equipped_gear[slot])
	if cur_tier <= 1:
		return false
	equipped_gear[slot] = 1
	var cls_val: String = "any" if (slot == "ring" or slot == "amulet") else hero_class
	var item: Dictionary = {
		"id": "it_%d_%d" % [Time.get_ticks_msec(), randi_range(100, 999)],
		"slot": slot,
		"hero_class": cls_val,
		"tier": cur_tier,
		"req_level": req_level_for_tier(cur_tier),
		"bonus_cp": cur_tier * 45
	}
	inventory_items.append(item)
	save_profile()
	cloud_unequip_slot(slot)
	sync_to_cloud()
	return true


func sell_item(item_id: String) -> Dictionary:
	for i in range(inventory_items.size()):
		var it: Dictionary = inventory_items[i]
		if str(it.get("id", "")) == item_id:
			var t: int = int(it.get("tier", 1))
			var val: Dictionary = get_sell_value(t)
			inventory_items.remove_at(i)
			total_gold += int(val["gold"])
			gems += int(val["gems"])
			save_profile()
			cloud_delete_item(item_id)
			sync_to_cloud()
			return val
	return {"gold": 0, "gems": 0}


func get_combat_power() -> int:
	var gear_sum: int = 0
	for k in equipped_gear.keys():
		gear_sum += maxi(0, int(equipped_gear[k]) - 1) * 45
	return 100 + (hero_level - 1) * 15 + weapon_level * 85 + best_wave * 25 + gear_sum


func save_profile() -> void:
	var data: Dictionary = {
		"account_name": account_name,
		"hero_name": hero_name,
		"hero_class": hero_class,
		"hero_level": hero_level,
		"hero_exp": hero_exp,
		"weapon_level": weapon_level,
		"weapon_tier": weapon_tier,
		"total_gold": total_gold,
		"gems": gems,
		"selected_biome": selected_biome,
		"unlocked_chapter": unlocked_chapter,
		"best_wave": best_wave,
		"max_combo": max_combo,
		"is_guest": is_guest,
		"language": language,
		"equipped_gear": equipped_gear,
		"inventory_items": inventory_items,
		"owned_runes": owned_runes,
		"equipped_runes": equipped_runes,
		"secret_rift_biome": secret_rift_biome,
		"secret_rift_wave": secret_rift_wave,
		"ad_spin_date": ad_spin_date,
		"ad_spin_count": ad_spin_count
	}
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))


func load_profile() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		account_name = str(parsed.get("account_name", ""))
		hero_name = str(parsed.get("hero_name", ""))
		hero_class = str(parsed.get("hero_class", "mage"))
		hero_level = clampi(int(parsed.get("hero_level", 1)), 1, 100)
		hero_exp = maxi(0, int(parsed.get("hero_exp", 0)))
		weapon_level = int(parsed.get("weapon_level", 0))
		weapon_tier = int(parsed.get("weapon_tier", 1))
		total_gold = int(parsed.get("total_gold", 0))
		gems = int(parsed.get("gems", 100))
		unlocked_chapter = clampi(int(parsed.get("unlocked_chapter", 0)), 0, 4)
		selected_biome = clampi(int(parsed.get("selected_biome", 0)), 0, unlocked_chapter)
		best_wave = int(parsed.get("best_wave", 0))
		max_combo = int(parsed.get("max_combo", 0))
		is_guest = bool(parsed.get("is_guest", true))
		language = str(parsed.get("language", "vi"))
		var g_val = parsed.get("equipped_gear", null)
		if typeof(g_val) == TYPE_DICTIONARY:
			for k in equipped_gear.keys():
				if g_val.has(k):
					equipped_gear[k] = clampi(int(g_val[k]), 1, 5)
		var inv_val = parsed.get("inventory_items", null)
		if typeof(inv_val) == TYPE_ARRAY:
			inventory_items = inv_val.duplicate(true)
		else:
			inventory_items = []
		var or_val = parsed.get("owned_runes", null)
		if typeof(or_val) == TYPE_ARRAY:
			owned_runes = []
			for rv in or_val:
				var rs: String = str(rv)
				if RUNE_DATA.has(rs) and not owned_runes.has(rs):
					owned_runes.append(rs)
		else:
			owned_runes = []
		var r_val = parsed.get("equipped_runes", null)
		equipped_runes = {}
		if typeof(r_val) == TYPE_DICTIONARY:
			for k in r_val.keys():
				var rid: String = str(r_val[k])
				if owned_runes.has(rid) and RUNE_DATA.has(rid):
					var fixed_k: String = str(RUNE_DATA[rid]["key"])
					equipped_runes[fixed_k] = rid
		secret_rift_biome = int(parsed.get("secret_rift_biome", -1))
		secret_rift_wave = int(parsed.get("secret_rift_wave", 0))
		ad_spin_date = str(parsed.get("ad_spin_date", ""))
		ad_spin_count = clampi(int(parsed.get("ad_spin_count", 0)), 0, 3)
		ensure_secret_rift()


func _supabase_headers() -> PackedStringArray:
	return PackedStringArray([
		"apikey: " + SUPABASE_KEY,
		"Authorization: Bearer " + SUPABASE_KEY,
		"Content-Type: application/json",
		"Prefer: return=representation"
	])


func _spawn_http() -> HTTPRequest:
	var http: HTTPRequest = HTTPRequest.new()
	http.timeout = 12.0
	add_child(http)
	return http


func _apply_player_row(row: Dictionary, clean_acc: String) -> void:
	account_name = clean_acc
	hero_name = str(row.get("hero_name", ""))
	hero_class = str(row.get("hero_class", "mage"))
	hero_level = clampi(int(row.get("hero_level", 1)), 1, 100)
	hero_exp = maxi(0, int(row.get("hero_exp", 0)))
	weapon_level = int(row.get("weapon_level", 0))
	weapon_tier = int(row.get("weapon_tier", 1))
	total_gold = int(row.get("total_gold", 0))
	gems = int(row.get("gems", 100))
	unlocked_chapter = clampi(int(row.get("unlocked_chapter", 0)), 0, 4)
	selected_biome = clampi(selected_biome, 0, unlocked_chapter)
	best_wave = int(row.get("best_wave", 0))
	max_combo = int(row.get("max_combo", 0))
	is_guest = false
	save_profile()
	fetch_cloud_inventory()
	fetch_cloud_runes()


func login_account(acc: String, pwd: String, callback: Callable) -> void:
	var clean_acc: String = acc.strip_edges()
	var pwd_hash: String = pwd.sha256_text()
	var url: String = "%s/rest/v1/players?account_name=eq.%s&select=*" % [SUPABASE_URL, clean_acc.uri_encode()]

	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			callback.call(false, "Lỗi kết nối server (HTTP %d)" % code, false)
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) != TYPE_ARRAY:
			callback.call(false, "Dữ liệu server không hợp lệ!", false)
			return
		var rows: Array = parsed
		if rows.is_empty():
			callback.call(false, "Tài khoản không tồn tại!", false)
			return
		var row: Dictionary = rows[0]
		if str(row.get("password_hash", "")) != pwd_hash:
			callback.call(false, "Sai mật khẩu!", false)
			return
		_apply_player_row(row, clean_acc)
		callback.call(true, "Đăng nhập thành công!", has_saved_hero())
	)
	var err: int = http.request(url, _supabase_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		callback.call(false, "Không thể gửi yêu cầu mạng!", false)


func register_account(acc: String, pwd: String, callback: Callable) -> void:
	var clean_acc: String = acc.strip_edges()
	var pwd_hash: String = pwd.sha256_text()
	var check_url: String = "%s/rest/v1/players?account_name=eq.%s&select=id" % [SUPABASE_URL, clean_acc.uri_encode()]

	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			callback.call(false, "Lỗi kết nối server (HTTP %d)" % code, false)
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) == TYPE_ARRAY:
			var rows: Array = parsed
			if rows.size() > 0:
				callback.call(false, "Tài khoản đã tồn tại!", false)
				return
		_insert_new_player(clean_acc, pwd_hash, callback, "Đăng ký thành công!")
	)
	var err: int = http.request(check_url, _supabase_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		callback.call(false, "Không thể gửi yêu cầu mạng!", false)


func _insert_new_player(clean_acc: String, pwd_hash: String, callback: Callable, ok_msg: String) -> void:
	var url: String = "%s/rest/v1/players" % SUPABASE_URL
	var payload: Dictionary = {
		"account_name": clean_acc,
		"password_hash": pwd_hash,
		"hero_name": "",
		"hero_class": "mage",
		"weapon_level": 0,
		"weapon_tier": 1,
		"total_gold": 0,
		"best_wave": 0,
		"max_combo": 0
	}
	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray):
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			callback.call(false, "Không tạo được tài khoản (HTTP %d)" % code, false)
			return
		account_name = clean_acc
		hero_name = ""
		hero_class = "mage"
		weapon_level = 0
		weapon_tier = 1
		total_gold = 0
		best_wave = 0
		max_combo = 0
		is_guest = false
		save_profile()
		callback.call(true, ok_msg, false)
	)
	var err: int = http.request(url, _supabase_headers(), HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		http.queue_free()
		callback.call(false, "Lỗi mạng khi tạo tài khoản!", false)


func start_oauth_login(provider: String, callback: Callable) -> void:
	_stop_oauth_server()
	_oauth_provider = provider
	_oauth_callback = callback
	_oauth_timeout = 120.0

	_oauth_server = TCPServer.new()
	var listen_err: int = _oauth_server.listen(OAUTH_PORT, "127.0.0.1")
	if listen_err != OK:
		_oauth_server = null
		callback.call(false, "Không mở được cổng %d để nhận đăng nhập!" % OAUTH_PORT, false)
		return

	var auth_url: String = "%s/auth/v1/authorize?provider=%s&redirect_to=%s" % [
		SUPABASE_URL,
		provider.uri_encode(),
		OAUTH_REDIRECT.uri_encode()
	]
	OS.shell_open(auth_url)


func _send_http_html(peer: StreamPeerTCP, html: String) -> void:
	var body_bytes: PackedByteArray = html.to_utf8_buffer()
	var header: String = "HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: %d\r\nConnection: close\r\n\r\n" % body_bytes.size()
	peer.put_data(header.to_utf8_buffer())
	peer.put_data(body_bytes)
	peer.disconnect_from_host()


func _get_query_param(query: String, key: String) -> String:
	var parts: PackedStringArray = query.split("&")
	for p in parts:
		var kv: PackedStringArray = p.split("=", true, 1)
		if kv.size() == 2 and kv[0] == key:
			return kv[1].uri_decode()
	return ""


func _handle_oauth_connection(peer: StreamPeerTCP) -> void:
	var avail: int = peer.get_available_bytes()
	var tries: int = 0
	while avail == 0 and tries < 20:
		OS.delay_msec(10)
		avail = peer.get_available_bytes()
		tries += 1
	if avail <= 0:
		peer.disconnect_from_host()
		return

	var raw: String = peer.get_utf8_string(avail)
	var lines: PackedStringArray = raw.split("\r\n")
	if lines.is_empty():
		peer.disconnect_from_host()
		return
	var req_parts: PackedStringArray = lines[0].split(" ")
	if req_parts.size() < 2:
		peer.disconnect_from_host()
		return
	var target: String = req_parts[1]

	if target.begins_with("/callback"):
		var html: String = "<!doctype html><html><body style='background:#151021;color:#ffd859;font-family:sans-serif;text-align:center;padding-top:60px'><h2>Fantasy Typing</h2><p id='msg'>Đang hoàn tất đăng nhập...</p><script>const h=new URLSearchParams(location.hash.substring(1));const q=new URLSearchParams(location.search);const tok=h.get('access_token')||q.get('access_token');const err=h.get('error_description')||q.get('error_description');if(tok){location.replace('/token?access_token='+encodeURIComponent(tok));}else{location.replace('/error?msg='+encodeURIComponent(err||'Chưa bật OAuth trên Supabase'));}</script></body></html>"
		_send_http_html(peer, html)
	elif target.begins_with("/token?"):
		var query: String = target.substr(7)
		var token: String = _get_query_param(query, "access_token")
		_send_http_html(peer, "<!doctype html><html><body style='background:#151021;color:#7de39f;font-family:sans-serif;text-align:center;padding-top:60px'><h2>Đăng nhập thành công!</h2><p>Bạn có thể đóng tab này và quay lại game.</p></body></html>")
		var cb: Callable = _oauth_callback
		var prov: String = _oauth_provider
		_stop_oauth_server()
		_fetch_oauth_user(token, prov, cb)
	elif target.begins_with("/error?"):
		var query: String = target.substr(7)
		var emsg: String = _get_query_param(query, "msg")
		_send_http_html(peer, "<!doctype html><html><body style='background:#151021;color:#ff8a80;font-family:sans-serif;text-align:center;padding-top:60px'><h2>Đăng nhập thất bại</h2><p>%s</p></body></html>" % emsg)
		var cb: Callable = _oauth_callback
		_stop_oauth_server()
		if cb.is_valid():
			cb.call(false, emsg, false)
	else:
		_send_http_html(peer, "<html><body>OK</body></html>")


func _fetch_oauth_user(access_token: String, provider: String, callback: Callable) -> void:
	if access_token.is_empty():
		callback.call(false, "Không nhận được token đăng nhập!", false)
		return
	var url: String = "%s/auth/v1/user" % SUPABASE_URL
	var headers: PackedStringArray = PackedStringArray([
		"apikey: " + SUPABASE_KEY,
		"Authorization: Bearer " + access_token
	])
	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(result: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			callback.call(false, "Không lấy được thông tin %s!" % provider.capitalize(), false)
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY:
			callback.call(false, "Dữ liệu tài khoản OAuth lỗi!", false)
			return
		var user: Dictionary = parsed
		var email: String = str(user.get("email", ""))
		var uid: String = str(user.get("id", ""))
		var acc_key: String = email if not email.is_empty() else ("%s_%s" % [provider, uid.left(10)])
		_login_or_create_oauth_player(acc_key, provider, callback)
	)
	var err: int = http.request(url, headers, HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		callback.call(false, "Lỗi mạng khi xác thực %s!" % provider.capitalize(), false)


func _login_or_create_oauth_player(acc_key: String, provider: String, callback: Callable) -> void:
	var url: String = "%s/rest/v1/players?account_name=eq.%s&select=*" % [SUPABASE_URL, acc_key.uri_encode()]
	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(result: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			callback.call(false, "Lỗi đồng bộ dữ liệu (HTTP %d)" % code, false)
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) == TYPE_ARRAY:
			var rows: Array = parsed
			if rows.size() > 0:
				_apply_player_row(rows[0], acc_key)
				callback.call(true, "Đăng nhập %s thành công!" % provider.capitalize(), has_saved_hero())
				return
		_insert_new_player(acc_key, "oauth_" + provider, callback, "Đã liên kết %s!" % provider.capitalize())
	)
	var err: int = http.request(url, _supabase_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		callback.call(false, "Không kết nối được server!", false)


func sync_to_cloud() -> void:
	if is_guest or account_name.is_empty():
		return
	var url: String = "%s/rest/v1/players?account_name=eq.%s" % [SUPABASE_URL, account_name.uri_encode()]
	var payload: Dictionary = {
		"hero_name": hero_name,
		"hero_class": hero_class,
		"hero_level": hero_level,
		"hero_exp": hero_exp,
		"weapon_level": weapon_level,
		"weapon_tier": weapon_tier,
		"total_gold": total_gold,
		"gems": gems,
		"unlocked_chapter": unlocked_chapter,
		"best_wave": best_wave,
		"max_combo": max_combo
	}
	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(_r: int, _c: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
	)
	var err: int = http.request(url, _supabase_headers(), HTTPClient.METHOD_PATCH, JSON.stringify(payload))
	if err != OK:
		http.queue_free()


func fetch_cloud_inventory() -> void:
	if is_guest or account_name.is_empty():
		return
	var url: String = "%s/rest/v1/player_items?account_name=eq.%s&is_listed=eq.false&order=created_at.desc" % [SUPABASE_URL, account_name.uri_encode()]
	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(result: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) != TYPE_ARRAY:
			return
		var rows: Array = parsed
		var new_inv: Array = []
		for raw in rows:
			var r: Dictionary = raw
			var slot: String = str(r.get("slot", "armor"))
			var tier: int = clampi(int(r.get("tier", 1)), 1, 5)
			if bool(r.get("is_equipped", false)) and equipped_gear.has(slot):
				equipped_gear[slot] = tier
			elif not bool(r.get("is_equipped", false)):
				new_inv.append({
					"id": str(r.get("id", "")),
					"slot": slot,
					"hero_class": str(r.get("hero_class", "any")),
					"tier": tier,
					"req_level": int(r.get("req_level", req_level_for_tier(tier))),
					"bonus_cp": int(r.get("bonus_cp", tier * 45))
				})
		inventory_items = new_inv
		save_profile()
	)
	var err: int = http.request(url, _supabase_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()


func cloud_add_item(item: Dictionary) -> void:
	if is_guest or account_name.is_empty():
		return
	var url: String = "%s/rest/v1/player_items" % SUPABASE_URL
	var payload: Dictionary = {
		"account_name": account_name,
		"slot": str(item.get("slot", "armor")),
		"hero_class": str(item.get("hero_class", "any")),
		"tier": int(item.get("tier", 1)),
		"req_level": int(item.get("req_level", 1)),
		"bonus_cp": int(item.get("bonus_cp", 45)),
		"is_equipped": false,
		"is_listed": false
	}
	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(result: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300:
			var parsed = JSON.parse_string(body.get_string_from_utf8())
			if typeof(parsed) == TYPE_ARRAY and parsed.size() > 0:
				var row: Dictionary = parsed[0]
				item["id"] = str(row.get("id", item["id"]))
				save_profile()
	)
	var err: int = http.request(url, _supabase_headers(), HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		http.queue_free()


func cloud_delete_item(item_id: String) -> void:
	if is_guest or account_name.is_empty() or not item_id.contains("-"):
		return
	var url: String = "%s/rest/v1/player_items?id=eq.%s&account_name=eq.%s" % [SUPABASE_URL, item_id.uri_encode(), account_name.uri_encode()]
	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(_r: int, _c: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
	)
	var err: int = http.request(url, _supabase_headers(), HTTPClient.METHOD_DELETE)
	if err != OK:
		http.queue_free()


func cloud_unequip_slot(slot: String) -> void:
	if is_guest or account_name.is_empty():
		return
	var un_url: String = "%s/rest/v1/player_items?account_name=eq.%s&slot=eq.%s&is_equipped=eq.true" % [SUPABASE_URL, account_name.uri_encode(), slot.uri_encode()]
	var h1: HTTPRequest = _spawn_http()
	h1.request_completed.connect(func(_r: int, _c: int, _h: PackedStringArray, _b: PackedByteArray):
		h1.queue_free()
	)
	var e1: int = h1.request(un_url, _supabase_headers(), HTTPClient.METHOD_PATCH, JSON.stringify({"is_equipped": false}))
	if e1 != OK:
		h1.queue_free()


func cloud_equip_item(item_id: String, slot: String) -> void:
	if is_guest or account_name.is_empty() or not item_id.contains("-"):
		return
	var un_url: String = "%s/rest/v1/player_items?account_name=eq.%s&slot=eq.%s&is_equipped=eq.true" % [SUPABASE_URL, account_name.uri_encode(), slot.uri_encode()]
	var h1: HTTPRequest = _spawn_http()
	h1.request_completed.connect(func(_r: int, _c: int, _h: PackedStringArray, _b: PackedByteArray):
		h1.queue_free()
		var eq_url: String = "%s/rest/v1/player_items?id=eq.%s&account_name=eq.%s" % [SUPABASE_URL, item_id.uri_encode(), account_name.uri_encode()]
		var h2: HTTPRequest = _spawn_http()
		h2.request_completed.connect(func(_r2: int, _c2: int, _h2: PackedStringArray, _b2: PackedByteArray):
			h2.queue_free()
		)
		var e2: int = h2.request(eq_url, _supabase_headers(), HTTPClient.METHOD_PATCH, JSON.stringify({"is_equipped": true}))
		if e2 != OK:
			h2.queue_free()
	)
	var e1: int = h1.request(un_url, _supabase_headers(), HTTPClient.METHOD_PATCH, JSON.stringify({"is_equipped": false}))
	if e1 != OK:
		h1.queue_free()


func fetch_cloud_runes() -> void:
	if is_guest or account_name.is_empty():
		return
	var url: String = "%s/rest/v1/player_runes?account_name=eq.%s" % [SUPABASE_URL, account_name.uri_encode()]
	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(result: int, code: int, _h: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) != TYPE_ARRAY:
			return
		var rows: Array = parsed
		owned_runes = []
		equipped_runes = {}
		for raw in rows:
			var r: Dictionary = raw
			var rid: String = str(r.get("rune_id", ""))
			if RUNE_DATA.has(rid):
				if not owned_runes.has(rid):
					owned_runes.append(rid)
				if bool(r.get("is_equipped", false)):
					var fk: String = str(RUNE_DATA[rid]["key"])
					equipped_runes[fk] = rid
		save_profile()
	)
	var err: int = http.request(url, _supabase_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()


func cloud_upsert_rune(rune_id: String, equipped: bool) -> void:
	if is_guest or account_name.is_empty():
		return
	var url: String = "%s/rest/v1/player_runes?on_conflict=account_name,rune_id" % SUPABASE_URL
	var headers: PackedStringArray = PackedStringArray([
		"apikey: " + SUPABASE_KEY,
		"Authorization: Bearer " + SUPABASE_KEY,
		"Content-Type: application/json",
		"Prefer: resolution=merge-duplicates"
	])
	var payload: Dictionary = {
		"account_name": account_name,
		"rune_id": rune_id,
		"is_equipped": equipped
	}
	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(_r: int, _c: int, _h: PackedStringArray, _b: PackedByteArray):
		http.queue_free()
	)
	var err: int = http.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		http.queue_free()


func fetch_leaderboard(callback: Callable) -> void:
	var url: String = "%s/rest/v1/players?select=hero_name,hero_class,best_wave,max_combo&best_wave=gt.0&order=best_wave.desc,max_combo.desc&limit=5" % SUPABASE_URL
	var http: HTTPRequest = _spawn_http()
	http.request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray):
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			callback.call(false, [])
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) == TYPE_ARRAY:
			callback.call(true, parsed)
		else:
			callback.call(false, [])
	)
	var err: int = http.request(url, _supabase_headers(), HTTPClient.METHOD_GET)
	if err != OK:
		http.queue_free()
		callback.call(false, [])
