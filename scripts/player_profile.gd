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
var weapon_level: int = 0
var weapon_tier: int = 1
var total_gold: int = 0
var gems: int = 100
var selected_biome: int = 0
var best_wave: int = 0
var max_combo: int = 0
var is_guest: bool = true
var language: String = "vi"
var open_create_on_start: bool = false
var checkin_claimed: bool = false
var afk_claimed: bool = false
var quest_claimed: bool = false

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


func get_combat_power() -> int:
	return 100 + weapon_level * 85 + best_wave * 25


func save_profile() -> void:
	var data: Dictionary = {
		"account_name": account_name,
		"hero_name": hero_name,
		"hero_class": hero_class,
		"weapon_level": weapon_level,
		"weapon_tier": weapon_tier,
		"total_gold": total_gold,
		"gems": gems,
		"selected_biome": selected_biome,
		"best_wave": best_wave,
		"max_combo": max_combo,
		"is_guest": is_guest,
		"language": language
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
		weapon_level = int(parsed.get("weapon_level", 0))
		weapon_tier = int(parsed.get("weapon_tier", 1))
		total_gold = int(parsed.get("total_gold", 0))
		gems = int(parsed.get("gems", 100))
		selected_biome = clampi(int(parsed.get("selected_biome", 0)), 0, 4)
		best_wave = int(parsed.get("best_wave", 0))
		max_combo = int(parsed.get("max_combo", 0))
		is_guest = bool(parsed.get("is_guest", true))
		language = str(parsed.get("language", "vi"))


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
	weapon_level = int(row.get("weapon_level", 0))
	weapon_tier = int(row.get("weapon_tier", 1))
	total_gold = int(row.get("total_gold", 0))
	best_wave = int(row.get("best_wave", 0))
	max_combo = int(row.get("max_combo", 0))
	is_guest = false
	save_profile()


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
		"weapon_level": weapon_level,
		"weapon_tier": weapon_tier,
		"total_gold": total_gold,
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
