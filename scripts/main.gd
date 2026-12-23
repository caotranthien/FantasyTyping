extends Control

const SpriteHelper := preload("res://scripts/sprite_helper.gd")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const PROJECTILE_SCRIPT := preload("res://scripts/spell_projectile.gd")
const UI_DIR := "res://assets/sprites/ui/"

const HERO_STAFF_POS := Vector2(92.0, 326.0)
const HERO_POPUP_POS := Vector2(14.0, 286.0)

const FORMATION_SLOTS: Array = [
	Vector2(236.0, 344.0), # Front
	Vector2(304.0, 286.0), # Upper-Back
	Vector2(302.0, 374.0)  # Lower-Back
]
const BOSS_SLOT := Vector2(248.0, 336.0)

const SKILL_POOL: Array = [
	{"id": "chain", "name": "Chain Lightning", "desc": "Spells zap 1 extra\nnearby enemy"},
	{"id": "frost", "name": "Frost Aura", "desc": "Word hits slow\nall enemies 2.5s"},
	{"id": "heal", "name": "Vitality", "desc": "+1 Max HP and\nrestore +2 HP"},
	{"id": "greed", "name": "Gold Greed", "desc": "+40% Gold earned\nfrom monsters"},
	{"id": "ult", "name": "Arcane Charge", "desc": "Ultimate charges\n50% faster"},
	{"id": "autofin", "name": "Echo Rune", "desc": "Auto-complete last\nletter on 25% words"},
	{"id": "fire", "name": "Fire Mastery", "desc": "Double damage vs\nBosses & Elites"}
]

enum State { PLAYING, SKILL_SELECT, TRAVELING, GAME_OVER }

@onready var _arena: Node2D = $ArenaView
@onready var _enemies_container: Node2D = $EnemiesContainer
@onready var _projectiles_container: Node2D = $ProjectilesContainer
@onready var _keyboard: Control = $PixelKeyboard

@onready var _hp_label: Label = $TopHUD/HBox/HPLabel
@onready var _wave_label: Label = $TopHUD/HBox/WaveLabel
@onready var _stats_label: Label = $TopHUD/HBox/StatsLabel
@onready var _modal_layer: ColorRect = $ModalLayer
@onready var _modal_box: PanelContainer = $ModalLayer/ModalBox
@onready var _modal_title: Label = $ModalLayer/ModalBox/VBox/TitleLabel
@onready var _modal_body: VBoxContainer = $ModalLayer/ModalBox/VBox/BodyContainer

var _words: Dictionary = {"easy": [], "medium": [], "hard": []}
var _state: State = State.PLAYING

var _hp: int = 5
var _max_hp: int = 5
var _wave: int = 1
var _gold: int = 0
var _combo: int = 0
var _max_combo: int = 0
var _ult_charge: float = 0.0

var _enemies_to_spawn: int = 0
var _spawn_timer: float = 0.0
var _boss_pending: bool = false

var _travel_timer: float = 0.0
var _biome_switched: bool = false

var _target_enemy: Node2D = null
var _pending_enemies: Array = []
var _screen_shake: float = 0.0
var _base_arena_pos: Vector2 = Vector2.ZERO

# Active roguelike upgrades
var _skills: Dictionary = {
	"chain": 0,
	"frost": 0,
	"greed": 0,
	"ult": 0,
	"autofin": 0,
	"fire": 0
}


func _ready() -> void:
	randomize()
	_apply_responsive_layout()
	_load_words()

	_keyboard.key_pressed.connect(_on_key_input)
	_keyboard.clear_pressed.connect(_on_clear_input)
	_keyboard.ult_pressed.connect(_on_ult_activate)

	_style_modal_box()
	_build_pause_button()
	AudioManager.play_bgm("combat")
	_start_new_run()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		_apply_responsive_layout()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		if not get_tree().paused and (_state == State.PLAYING or _state == State.TRAVELING):
			_open_pause_modal()


func _apply_responsive_layout() -> void:
	var vh: float = maxf(640.0, get_viewport_rect().size.y)
	var kb_h: float = _keyboard.get_recommended_height(vh)
	var bottom_margin: float = _keyboard.get_recommended_bottom_margin(vh)
	var kb_y: float = vh - kb_h - bottom_margin
	_keyboard.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_keyboard.position = Vector2(0.0, kb_y)
	_keyboard.size = Vector2(360.0, kb_h)

	var arena_space: float = kb_y - 36.0
	var arena_y: float = 36.0 + maxf(0.0, (arena_space - 394.0) * 0.5) - 36.0
	_base_arena_pos = Vector2(0.0, arena_y)
	_arena.position = _base_arena_pos
	_enemies_container.position = _base_arena_pos
	_projectiles_container.position = _base_arena_pos


func _load_words() -> void:
	if not FileAccess.file_exists("res://data/words.json"):
		_words = {"easy": ["FIRE", "ZAP", "ICE"], "medium": ["FLAME", "FROST"], "hard": ["THUNDER"]}
		return
	var file: FileAccess = FileAccess.open("res://data/words.json", FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		_words = parsed


func _start_new_run() -> void:
	for child in _enemies_container.get_children():
		child.queue_free()
	for child in _projectiles_container.get_children():
		child.queue_free()

	var cd: Dictionary = PlayerProfile.get_class_data()
	var cp: int = PlayerProfile.get_combat_power()
	_max_hp = int(cd["hp"]) + mini(3, int(cp / 600))
	_hp = _max_hp
	_wave = 1
	_gold = 0
	_combo = 0
	_max_combo = 0
	_ult_charge = 0.0
	_target_enemy = null
	_pending_enemies.clear()
	_skills = {"chain": 0, "frost": 0, "greed": 0, "ult": 0, "autofin": 0, "fire": 0}

	_arena.set_traveling(false)
	_arena.set_biome(PlayerProfile.selected_biome)

	_modal_layer.visible = false
	_state = State.PLAYING
	_keyboard.set_preview_text("")
	_keyboard.set_ult_charge(0.0)
	_update_hud()
	_start_wave(1)


func _start_wave(wave_num: int) -> void:
	_wave = wave_num
	var stage_in_ch: int = ((wave_num - 1) % 10) + 1
	var ch_num: int = PlayerProfile.selected_biome + int((wave_num - 1) / 10) + 1
	_enemies_to_spawn = 4 + stage_in_ch
	_boss_pending = (stage_in_ch == 5 or stage_in_ch == 10)
	_spawn_timer = 0.25
	_state = State.PLAYING
	_update_hud()
	var tag: String = "CHƯƠNG %d • ẢI %d/10" % [ch_num, stage_in_ch]
	if stage_in_ch == 5:
		tag = "MINI-BOSS • ẢI 5/10"
	elif stage_in_ch == 10:
		tag = "BOSS CHƯƠNG %d!" % ch_num
	_arena.add_popup(Vector2(95, 145), tag, Color("#ffd54a"))


func _process(delta: float) -> void:
	# Screen shake recovery
	if _screen_shake > 0.0:
		_screen_shake = maxf(0.0, _screen_shake - delta * 24.0)
		var off: Vector2 = Vector2(randf_range(-_screen_shake, _screen_shake), randf_range(-_screen_shake, _screen_shake))
		_arena.position = _base_arena_pos + off
		_enemies_container.position = off
	else:
		_arena.position = _base_arena_pos
		_enemies_container.position = Vector2.ZERO

	if _state == State.TRAVELING:
		_travel_timer += delta
		if _travel_timer >= 0.65 and not _biome_switched:
			_biome_switched = true
			if _wave % 10 == 0:
				var next_ch: int = mini(4, PlayerProfile.selected_biome + int(_wave / 10))
				if next_ch > PlayerProfile.unlocked_chapter:
					PlayerProfile.unlocked_chapter = next_ch
					PlayerProfile.selected_biome = next_ch
					PlayerProfile.save_profile()
					_arena.add_popup(Vector2(85, 108), "★ MỞ CHƯƠNG %d! ★" % (next_ch + 1), Color("#ffd859"))
				_arena.set_biome(next_ch)
				_arena.add_popup(Vector2(110, 130), _arena.get_biome_name(next_ch), Color("#80f0ff"))
		if _travel_timer >= 1.35:
			_arena.set_traveling(false)
			_start_wave(_wave + 1)
		return

	if _state != State.PLAYING:
		return

	# Spawn Boss first on Boss waves in slot 0 (front center)
	if _boss_pending and _is_slot_free(0):
		_spawn_enemy(true, 0)
		_boss_pending = false
		_spawn_timer = 0.65
		return

	# Spawn normal monsters into any free formation slots
	if _enemies_to_spawn > 0:
		var free_slot: int = _find_free_slot()
		if free_slot != -1:
			_spawn_timer -= delta
			if _spawn_timer <= 0.0:
				_spawn_enemy(false, free_slot)
				_enemies_to_spawn -= 1
				_spawn_timer = maxf(0.32, 0.75 - float(_wave) * 0.04)
	else:
		if _get_living_enemy_count() == 0 and _pending_enemies.is_empty():
			if _in_secret_rift:
				_in_secret_rift = false
				_grant_secret_rift_reward()
				_open_skill_select()
			elif _should_trigger_secret_rift():
				PlayerProfile.roll_next_secret_rift()
				_open_secret_rift_prompt()
			else:
				_open_skill_select()


func _unhandled_input(event: InputEvent) -> void:
	if _state != State.PLAYING:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var code: int = event.keycode
		if code >= KEY_A and code <= KEY_Z:
			var letter: String = OS.get_keycode_string(code).to_upper()
			if letter.length() == 1:
				_keyboard.highlight_key(letter)
				_on_key_input(letter)
		elif code == KEY_BACKSPACE:
			_keyboard.highlight_key("BACK")
			_on_clear_input()
		elif code == KEY_SPACE:
			_on_ult_activate()


func _is_slot_free(slot_idx: int) -> bool:
	for e in _enemies_container.get_children():
		if is_instance_valid(e) and not e.is_dead() and e.slot_index == slot_idx:
			return false
	return true


func _find_free_slot() -> int:
	for i in range(FORMATION_SLOTS.size()):
		if _is_slot_free(i):
			return i
	return -1


func _get_living_enemy_count() -> int:
	var count: int = 0
	for e in _enemies_container.get_children():
		if is_instance_valid(e) and not e.is_dead():
			count += 1
	return count


func _pick_word(force_hard: bool = false) -> String:
	var pool: Array = _words.get("easy", ["FIRE"])
	var r: float = randf()
	if force_hard:
		pool = _words.get("hard", pool)
	elif _wave >= 4 and r < 0.35:
		pool = _words.get("hard", pool)
	elif _wave >= 2 and r < 0.65:
		pool = _words.get("medium", pool)
	return str(pool[randi() % pool.size()]).to_upper()


func _spawn_enemy(is_boss: bool, slot_idx: int) -> void:
	var enemy: Node2D = ENEMY_SCENE.instantiate()
	_enemies_container.add_child(enemy)
	enemy.attacked_hero.connect(_on_enemy_attacked_hero)

	var stage_in_ch: int = ((_wave - 1) % 10) + 1
	var ch_idx: int = PlayerProfile.selected_biome + int((_wave - 1) / 10)
	if is_boss:
		AudioManager.play_bgm("boss")
		var is_final: bool = (stage_in_ch == 10)
		var boss_hp: int = (7 + ch_idx * 3) if is_final else (4 + ch_idx * 2)
		var atk_int: float = maxf(4.4, 7.6 - float(ch_idx) * 0.45 - float(stage_in_ch) * 0.08)
		var b_gold: int = (120 + ch_idx * 40) if is_final else (65 + ch_idx * 25)
		enemy.setup("boss", _pick_word(true), atk_int, boss_hp, b_gold, BOSS_SLOT, slot_idx)
		_arena.add_popup(Vector2(170, 200), "BOSS CHƯƠNG!" if is_final else "MINI-BOSS!", Color("#ff4757"))
	else:
		AudioManager.play_bgm("combat")
		var types: Array = ["slime", "goblin", "skeleton"]
		var etype: String = str(types[randi() % types.size()])
		var base_int: float = maxf(3.6, 7.4 - float(ch_idx) * 0.35 - float(stage_in_ch) * 0.12)
		if etype == "goblin":
			base_int -= 0.7
		elif etype == "skeleton":
			base_int += 0.5
		var mob_hp: int = 1 + int(ch_idx / 2)
		var slot_vec: Vector2 = FORMATION_SLOTS[slot_idx]
		enemy.setup(etype, _pick_word(false), base_int, mob_hp, 12 + ch_idx * 6 + stage_in_ch * 2, slot_vec, slot_idx)


func _get_active_enemies() -> Array:
	var arr: Array = []
	for e in _enemies_container.get_children():
		if is_instance_valid(e) and not e.is_dead() and not e in _pending_enemies:
			arr.append(e)
	return arr


func _on_clear_input() -> void:
	if _state != State.PLAYING:
		return
	if is_instance_valid(_target_enemy):
		_target_enemy.set_targeted(false)
	_target_enemy = null
	_keyboard.set_preview_text("")


func _on_key_input(letter: String) -> void:
	if _state != State.PLAYING:
		return

	if not is_instance_valid(_target_enemy) or _target_enemy.is_dead() or _target_enemy in _pending_enemies:
		_target_enemy = _find_target_for_letter(letter)
		if _target_enemy == null:
			_handle_miss(null)
			return
		_target_enemy.set_targeted(true)

	var expected: String = _target_enemy.next_expected_letter()
	if letter == expected:
		_trigger_equipped_rune(letter, _target_enemy)
		var done: bool = _target_enemy.advance_letter()
		# Echo Rune passive: auto-complete last letter on chance
		if not done and int(_skills["autofin"]) > 0 and _target_enemy.typed_count == _target_enemy.word.length() - 1:
			var chance: float = minf(0.75, 0.25 * float(_skills["autofin"]))
			if randf() < chance:
				done = _target_enemy.advance_letter()
				_arena.add_popup(_target_enemy.position - Vector2(60, 56), "ECHO!", Color("#80f0ff"))

		if done:
			_complete_word_on(_target_enemy)
		else:
			_keyboard.set_preview_text(_target_enemy.get_typed_prefix(), false)
	else:
		_handle_miss(_target_enemy)


func _find_target_for_letter(letter: String) -> Node2D:
	var best: Node2D = null
	var best_prog: float = -1.0
	for e in _get_active_enemies():
		if e.next_expected_letter() == letter:
			var prog: float = float(e.get_attack_progress())
			if best == null or prog > best_prog:
				best = e
				best_prog = prog
	return best


var _in_secret_rift: bool = false
var _rift_curse_active: String = ""


func _should_trigger_secret_rift() -> bool:
	PlayerProfile.ensure_secret_rift()
	var cur_biome: int = posmod(PlayerProfile.selected_biome + _wave - 1, 5)
	if cur_biome == PlayerProfile.secret_rift_biome and _wave >= PlayerProfile.secret_rift_wave:
		return true
	if _combo >= 15 and randf() < 0.025:
		return true
	return false


func _open_secret_rift_prompt() -> void:
	_state = State.SKILL_SELECT
	_screen_shake = 6.0
	_modal_layer.visible = true
	_clear_modal_body()
	var en: bool = (PlayerProfile.language == "en")

	_modal_title.visible = true
	_modal_title.text = "ARCANE RIFT OPENED!" if en else "KHE NỨT CỔ NGỮ!"
	_modal_title.add_theme_font_size_override("font_size", 18)
	_modal_title.add_theme_color_override("font_color", Color("#d98cff"))
	_modal_title.add_theme_color_override("font_outline_color", Color("#170824"))
	_modal_title.add_theme_constant_override("outline_size", 4)

	var desc: Label = Label.new()
	desc.text = (
		"A hidden Rift Boss appeared!\nDefeat it to claim a rare Rune!"
		if en else
		"Một Ải Đặc Biệt bí ẩn vừa mở ra!\nHạ Boss Ải Đặc Biệt để nhận Rune cực hiếm!"
	)
	desc.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 12)
	desc.add_theme_color_override("font_color", Color("#f2ebf7"))
	_modal_body.add_child(desc)

	var enter_btn: Button = _make_tex_btn("ENTER RIFT" if en else "BƯỚC VÀO ẢI ĐẶC BIỆT", "btn_purple.png", Color("#fae8ff"), 44.0, 12)
	enter_btn.pressed.connect(_start_secret_rift_boss)
	_modal_body.add_child(enter_btn)

	var skip_btn: Button = _make_tex_btn("SKIP" if en else "BỎ QUA", "btn_slate.png", Color("#d4cee0"), 36.0, 11)
	skip_btn.pressed.connect(func():
		_modal_layer.visible = false
		_open_skill_select()
	)
	_modal_body.add_child(skip_btn)


func _start_secret_rift_boss() -> void:
	_modal_layer.visible = false
	_in_secret_rift = true
	_state = State.PLAYING
	_enemies_to_spawn = 0
	_boss_pending = false
	_pending_enemies.clear()
	_target_enemy = null
	_keyboard.set_preview_text("")

	var curses: Array = ["mirror", "phantom", "nomiss", "speed", "summon"]
	_rift_curse_active = str(curses[randi() % curses.size()])
	var curse_labels: Dictionary = {
		"mirror": "ĐẢO NGƯỢC TỪ!",
		"phantom": "ẨN CHỮ SƯƠNG MÙ!",
		"nomiss": "GÕ SAI PHẢN ĐÒN!",
		"speed": "BOSS SIÊU TỐC!",
		"summon": "BOSS TRIỆU HỒI QUÁI!"
	}

	var boss: Node2D = ENEMY_SCENE.instantiate()
	_enemies_container.add_child(boss)
	boss.attacked_hero.connect(_on_enemy_attacked_hero)
	var atk_int: float = maxf(4.2, 6.2 - float(_wave) * 0.15)
	boss.setup("boss", _pick_word(true), atk_int, 6, 150, BOSS_SLOT, 0)
	boss.set_rift_curse(_rift_curse_active)

	if _rift_curse_active == "summon":
		for _i in range(2):
			var fs: int = _find_free_slot()
			if fs != -1:
				_spawn_enemy(false, fs)

	AudioManager.play_bgm("boss")
	_wave_label.text = "RIFT BOSS"
	_arena.add_popup(Vector2(110, 130), str(curse_labels[_rift_curse_active]), Color("#d98cff"))


func _grant_secret_rift_reward() -> void:
	var missing: Array = []
	for r in PlayerProfile.RUNE_ORDER:
		if not PlayerProfile.owned_runes.has(str(r)):
			missing.append(str(r))
	if not missing.is_empty():
		var new_rune: String = str(missing[randi() % missing.size()])
		PlayerProfile.owned_runes.append(new_rune)
		PlayerProfile.save_profile()
		PlayerProfile.cloud_upsert_rune(new_rune, false)
		var rinfo: Dictionary = PlayerProfile.RUNE_DATA.get(new_rune, {})
		var rname: String = str(rinfo.get("name_en", new_rune)) if PlayerProfile.language == "en" else str(rinfo.get("name_vi", new_rune))
		_arena.add_popup(Vector2(100, 140), "★ %s ★" % rname, Color(str(rinfo.get("border", "#ffd859"))))
	else:
		_gold += 250
		PlayerProfile.gems += 60
		PlayerProfile.save_profile()
		_arena.add_popup(Vector2(105, 140), "+250G & +60 GEM!", Color("#ffd859"))
	_update_hud()


func _handle_miss(enemy: Node2D) -> void:
	_combo = 0
	if is_instance_valid(enemy):
		enemy.shake_error()
		if enemy.is_rift_boss and enemy.rift_curse == "nomiss":
			_on_enemy_attacked_hero(enemy)
			if _state == State.PLAYING:
				enemy.set_word(_pick_word(true))
				_keyboard.set_preview_text("", true)
		else:
			_keyboard.set_preview_text(enemy.get_typed_prefix(), true)
	else:
		_keyboard.set_preview_text("", true)
	_update_hud()


func _complete_word_on(enemy: Node2D) -> void:
	enemy.set_targeted(false)
	_target_enemy = null
	_keyboard.set_preview_text("")

	_combo += 1
	if _combo > _max_combo:
		_max_combo = _combo

	var cp: int = PlayerProfile.get_combat_power()
	var cp_ult_mult: float = 1.0 + minf(0.5, float(cp) / 3000.0)
	var ult_gain: float = 15.0 * (1.0 + 0.5 * float(_skills["ult"])) * cp_ult_mult
	_ult_charge = minf(100.0, _ult_charge + ult_gain)
	_keyboard.set_ult_charge(_ult_charge)
	_update_hud()

	_pending_enemies.append(enemy)
	_arena.trigger_cast()

	var spell_col: Color = Color("#ff9436") if int(_skills["fire"]) > 0 else Color("#ffcf40")
	var base_dmg: int = 1 + int(cp / 450)
	if enemy.enemy_type == "boss" and int(_skills["fire"]) > 0:
		base_dmg += 1
	var crit_chance: float = minf(0.35, float(cp) * 0.00015)
	var is_crit: bool = (randf() < crit_chance)
	var dmg: int = base_dmg * 2 if is_crit else base_dmg
	if is_crit:
		_arena.add_popup(enemy.position - Vector2(60, 86), "CRIT x2!", Color("#ffd859"))
	_spawn_projectile(HERO_STAFF_POS, enemy, spell_col, func(): _resolve_hit(enemy, dmg))

	# Frost Aura passive slows all active enemies
	if int(_skills["frost"]) > 0:
		for other in _get_active_enemies():
			other.apply_slow(1.5 + float(_skills["frost"]) * 1.0)

	# Chain Lightning passive zaps extra enemies
	if int(_skills["chain"]) > 0:
		var candidates: Array = _get_active_enemies()
		candidates.shuffle()
		var zapped: int = 0
		for other in candidates:
			if other != enemy and zapped < int(_skills["chain"]):
				zapped += 1
				_arena.add_lightning(enemy.position, other.position, Color("#6be5ff"))
				_arena.add_popup(other.position - Vector2(60, 44), "ZAP!", Color("#6be5ff"))
				other.apply_slow(0.8)
				if other.enemy_type != "boss":
					if other.take_hit(1):
						_reward_kill(other)
						other.play_die_and_free()


func _spawn_projectile(start_pos: Vector2, target: Node2D, col: Color, on_hit: Callable) -> void:
	var proj: Node2D = Node2D.new()
	proj.set_script(PROJECTILE_SCRIPT)
	_projectiles_container.add_child(proj)
	proj.setup(start_pos, target, col, on_hit)


func _spawn_vfx(path: String, pos: Vector2, frame_w: int, fps: float = 14.0, sc: float = 1.15) -> void:
	if not ResourceLoader.exists(path):
		return
	var vfx: AnimatedSprite2D = AnimatedSprite2D.new()
	var sf: SpriteFrames = SpriteFrames.new()
	SpriteHelper.add_strip_anim(sf, "play", path, frame_w, fps, false)
	if not sf.has_animation("play") or sf.get_frame_count("play") == 0:
		return
	vfx.sprite_frames = sf
	vfx.position = pos
	vfx.scale = Vector2(sc, sc)
	vfx.z_index = 25
	vfx.animation_finished.connect(vfx.queue_free)
	_projectiles_container.add_child(vfx)
	vfx.play("play")


func _resolve_hit(enemy: Node2D, dmg: int) -> void:
	_pending_enemies.erase(enemy)
	if not is_instance_valid(enemy) or enemy.is_dead():
		return
	var cls_vfx: String = "res://assets/sprites/vfx/vfx_skill_%s.png" % PlayerProfile.hero_class
	_spawn_vfx(cls_vfx, enemy.position, 72, 15.0, 1.15)
	var killed: bool = enemy.take_hit(dmg)
	_screen_shake = 3.2 if enemy.enemy_type == "boss" else 1.8
	if killed:
		_reward_kill(enemy)
		enemy.play_die_and_free()
	else:
		# Boss survived hit -> assign a new hard word
		enemy.set_word(_pick_word(true))
		_arena.add_popup(enemy.position - Vector2(60, 58), "-%d HP" % dmg, Color("#ff6b6b"))
		if enemy.is_rift_boss and enemy.rift_curse == "summon":
			var fs: int = _find_free_slot()
			if fs != -1:
				_spawn_enemy(false, fs)
				_arena.add_popup(enemy.position - Vector2(70, 82), "SUMMON!", Color("#d98cff"))


func _trigger_equipped_rune(letter: String, enemy: Node2D) -> void:
	if not PlayerProfile.equipped_runes.has(letter):
		return
	var rid: String = str(PlayerProfile.equipped_runes[letter])
	var r_vfx: String = "res://assets/sprites/vfx/vfx_rune_%s.png" % rid
	if rid == "fire":
		if randf() < 0.22:
			_spawn_vfx(r_vfx, enemy.position, 64, 14.0, 1.1)
			_arena.add_popup(enemy.position - Vector2(60, 72), "FIRE +DMG!", Color("#ff6a2b"))
	elif rid == "frost":
		if randf() < 0.25:
			_spawn_vfx(r_vfx, enemy.position, 64, 14.0, 1.1)
			if enemy.has_method("apply_slow"):
				enemy.apply_slow(1.5)
			_arena.add_popup(enemy.position - Vector2(60, 72), "FROST SLOW!", Color("#5ce1ff"))
	elif rid == "lightning":
		if randf() < 0.25:
			_spawn_vfx(r_vfx, enemy.position, 64, 14.0, 1.1)
			_ult_charge = minf(100.0, _ult_charge + 6.0)
			_keyboard.set_ult_charge(_ult_charge)
			_arena.add_popup(HERO_POPUP_POS - Vector2(0, 18), "+6% ULT", Color("#ffe14d"))
	elif rid == "poison":
		if randf() < 0.22:
			_spawn_vfx(r_vfx, enemy.position, 64, 14.0, 1.1)
			_gold += 8
			_update_hud()
			_arena.add_popup(enemy.position - Vector2(60, 72), "+8G POISON", Color("#52e878"))
	elif rid == "holy":
		if _hp < _max_hp and randf() < 0.12:
			_spawn_vfx(r_vfx, Vector2(66.0, 338.0), 64, 14.0, 1.1)
			_hp = mini(_max_hp, _hp + 1)
			_update_hud()
			_arena.add_popup(HERO_POPUP_POS - Vector2(0, 18), "+1 ♥ HOLY", Color("#ffd866"))


func _reward_kill(enemy: Node2D) -> void:
	var mult: float = 1.0 + 0.4 * float(_skills["greed"])
	var gain: int = int(round(float(enemy.gold_reward) * mult))
	_gold += gain
	_arena.add_popup(enemy.position - Vector2(60, 32), "+%dG" % gain, Color("#ffd54a"))
	var ch_idx: int = PlayerProfile.selected_biome + int((_wave - 1) / 10)
	var exp_gain: int = (90 + ch_idx * 35) if enemy.enemy_type == "boss" else (18 + ch_idx * 8)
	if PlayerProfile.add_exp(exp_gain):
		PlayerProfile.save_profile()
		_arena.add_popup(HERO_POPUP_POS - Vector2(0, 26), "★ LEVEL UP! Lv.%d ★" % PlayerProfile.hero_level, Color("#7de39f"))
	_update_hud()


func _on_ult_activate() -> void:
	if _state != State.PLAYING or _ult_charge < 100.0:
		return
	_ult_charge = 0.0
	_keyboard.set_ult_charge(0.0)
	_screen_shake = 7.0
	_arena.trigger_cast()
	_arena.add_popup(Vector2(120, 140), "METEOR STORM!", Color("#ffae33"))

	if is_instance_valid(_target_enemy):
		_target_enemy.set_targeted(false)
		_target_enemy = null
	_keyboard.set_preview_text("")

	for e in _get_active_enemies():
		_arena.add_lightning(HERO_STAFF_POS, e.position, Color("#ffae33"))
		if e.take_hit(2 if e.enemy_type == "boss" else 99):
			_reward_kill(e)
			e.play_die_and_free()
		else:
			e.set_word(_pick_word(true))


func _on_enemy_attacked_hero(enemy: Node2D) -> void:
	if _state != State.PLAYING or not is_instance_valid(enemy) or enemy.is_dead():
		return
	_hp -= 1
	_combo = 0
	_screen_shake = 7.5
	_arena.add_popup(HERO_POPUP_POS, "-1 ♥", Color("#ff4757"))
	_update_hud()

	if _hp <= 0:
		_open_game_over()


func _update_hud() -> void:
	var hearts: String = ""
	for i in range(_max_hp):
		hearts += "♥" if i < _hp else "♡"
	_hp_label.text = hearts
	var stage_in_ch: int = ((_wave - 1) % 10) + 1
	var ch_num: int = PlayerProfile.selected_biome + int((_wave - 1) / 10) + 1
	_wave_label.text = "C%d • %d/10" % [ch_num, stage_in_ch]
	_stats_label.text = "%dG  x%d" % [_gold, _combo]
	_stats_label.add_theme_color_override(
		"font_color",
		Color("#ffd54a") if _combo >= 5 else Color("#e6dff0")
	)


func _load_ui_tex(filename: String) -> Texture2D:
	var p: String = UI_DIR + filename
	if ResourceLoader.exists(p):
		return load(p)
	return null


func _style_modal_box() -> void:
	var panel_tex: Texture2D = _load_ui_tex("ui_login_panel.png")
	if panel_tex != null:
		var sb: StyleBoxTexture = StyleBoxTexture.new()
		sb.texture = panel_tex
		sb.content_margin_left = 36.0
		sb.content_margin_right = 36.0
		sb.content_margin_top = 34.0
		sb.content_margin_bottom = 34.0
		_modal_box.add_theme_stylebox_override("panel", sb)
	_modal_box.position = Vector2(20.0, 118.0)
	_modal_box.size = Vector2(320.0, 404.0)


func _make_tex_btn(text_val: String, tex_file: String, font_col: Color, min_h: float = 42.0, fsize: int = 12) -> Button:
	var btn: Button = Button.new()
	btn.text = text_val
	btn.custom_minimum_size = Vector2(0, min_h)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", fsize)
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color("#fff6cc"))
	btn.add_theme_color_override("font_outline_color", Color("#170d06"))
	btn.add_theme_constant_override("outline_size", 4)

	var tex: Texture2D = _load_ui_tex(tex_file)
	if tex != null:
		var norm: StyleBoxTexture = StyleBoxTexture.new()
		norm.texture = tex
		norm.texture_margin_left = 18.0
		norm.texture_margin_right = 18.0
		norm.texture_margin_top = 14.0
		norm.texture_margin_bottom = 14.0
		norm.content_margin_left = 10.0
		norm.content_margin_right = 10.0
		norm.content_margin_top = 6.0
		norm.content_margin_bottom = 6.0
		var hov: StyleBoxTexture = norm.duplicate()
		hov.modulate_color = Color(1.18, 1.14, 1.05, 1.0)
		var prs: StyleBoxTexture = norm.duplicate()
		prs.modulate_color = Color(0.85, 0.85, 0.85, 1.0)
		btn.add_theme_stylebox_override("normal", norm)
		btn.add_theme_stylebox_override("hover", hov)
		btn.add_theme_stylebox_override("pressed", prs)
	return btn


func _clear_modal_body() -> void:
	for c in _modal_body.get_children():
		c.queue_free()


func _open_skill_select() -> void:
	_modal_layer.visible = false
	_update_hud()
	_arena.add_popup(Vector2(120, 170), "WAVE %d CLEAR!" % _wave, Color("#ffd859"))
	# Go straight to walking forward to the next wave without the upgrade modal
	_state = State.TRAVELING
	_travel_timer = 0.0
	_biome_switched = false
	_arena.set_traveling(true)


func _on_skill_chosen(skill_id: String) -> void:
	if skill_id == "heal":
		_max_hp += 1
		_hp = mini(_max_hp, _hp + 2)
	else:
		_skills[skill_id] = int(_skills.get(skill_id, 0)) + 1

	_modal_layer.visible = false
	_update_hud()

	# Walk forward and transition to the next biome scene!
	_state = State.TRAVELING
	_travel_timer = 0.0
	_biome_switched = false
	_arena.set_traveling(true)


func _open_game_over() -> void:
	_state = State.GAME_OVER
	PlayerProfile.total_gold += _gold
	if _wave > PlayerProfile.best_wave:
		PlayerProfile.best_wave = _wave
	if _max_combo > PlayerProfile.max_combo:
		PlayerProfile.max_combo = _max_combo
	PlayerProfile.save_profile()
	PlayerProfile.sync_to_cloud()

	_modal_layer.visible = true
	_clear_modal_body()

	var banner_tex: Texture2D = _load_ui_tex("ui_gameover_banner.png")
	if banner_tex != null:
		_modal_title.visible = false
		var b_rect: TextureRect = TextureRect.new()
		b_rect.texture = banner_tex
		b_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		b_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		b_rect.custom_minimum_size = Vector2(0, 102)
		_modal_body.add_child(b_rect)
	else:
		_modal_title.visible = true
		_modal_title.text = "GAME OVER"
		_modal_title.add_theme_font_size_override("font_size", 24)
		_modal_title.add_theme_color_override("font_color", Color("#ff5252"))
		_modal_title.add_theme_color_override("font_outline_color", Color("#1b080a"))
		_modal_title.add_theme_constant_override("outline_size", 5)

	var en: bool = (PlayerProfile.language == "en")
	var cd: Dictionary = PlayerProfile.get_class_data(PlayerProfile.hero_class)

	# Hero Name Ribbon Plaque
	var rib_wrap: PanelContainer = PanelContainer.new()
	var sb_rib: StyleBoxTexture = StyleBoxTexture.new()
	sb_rib.texture = _load_ui_tex("ui_section_ribbon.png")
	sb_rib.texture_margin_left = 26.0
	sb_rib.texture_margin_right = 26.0
	sb_rib.texture_margin_top = 8.0
	sb_rib.texture_margin_bottom = 8.0
	sb_rib.content_margin_left = 18.0
	sb_rib.content_margin_right = 18.0
	sb_rib.content_margin_top = 4.0
	sb_rib.content_margin_bottom = 4.0
	rib_wrap.add_theme_stylebox_override("panel", sb_rib)
	rib_wrap.custom_minimum_size = Vector2(0, 34)
	_modal_body.add_child(rib_wrap)

	var hero_lbl: Label = Label.new()
	hero_lbl.text = "%s • %s" % [PlayerProfile.hero_name, str(cd["name"])]
	hero_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	hero_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	hero_lbl.clip_text = true
	hero_lbl.add_theme_font_size_override("font_size", 11)
	hero_lbl.add_theme_color_override("font_color", Color("#ffd859"))
	hero_lbl.add_theme_color_override("font_outline_color", Color("#170d06"))
	hero_lbl.add_theme_constant_override("outline_size", 3)
	rib_wrap.add_child(hero_lbl)

	# 2x2 Pixel-Art Stat Tiles
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	_modal_body.add_child(grid)

	var stat_items: Array = [
		[("Wave: %d" % _wave) if en else ("Wave đạt: %d" % _wave), Color("#80f0ff")],
		[("Best: W%d" % PlayerProfile.best_wave) if en else ("Kỷ lục: W%d" % PlayerProfile.best_wave), Color("#ffd859")],
		[("Combo: x%d" % _max_combo), Color("#e0b8ff")],
		[("Gold: +%dG" % _gold) if en else ("Vàng: +%dG" % _gold), Color("#ffe082")]
	]
	for item in stat_items:
		var arr_item: Array = item
		var tile: PanelContainer = PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.custom_minimum_size = Vector2(0, 38)
		var sb_tile: StyleBoxTexture = StyleBoxTexture.new()
		sb_tile.texture = _load_ui_tex("ui_stat_tile_frame.png")
		sb_tile.texture_margin_left = 10.0
		sb_tile.texture_margin_right = 10.0
		sb_tile.texture_margin_top = 8.0
		sb_tile.texture_margin_bottom = 8.0
		sb_tile.content_margin_left = 8.0
		sb_tile.content_margin_right = 8.0
		sb_tile.content_margin_top = 4.0
		sb_tile.content_margin_bottom = 4.0
		tile.add_theme_stylebox_override("panel", sb_tile)
		grid.add_child(tile)

		var slbl: Label = Label.new()
		slbl.text = str(arr_item[0])
		slbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		slbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
		slbl.clip_text = true
		slbl.add_theme_font_size_override("font_size", 10)
		slbl.add_theme_color_override("font_color", arr_item[1])
		tile.add_child(slbl)

	var retry: Button = _make_tex_btn("PLAY AGAIN" if en else "CHƠI LẠI", "btn_gold.png", Color("#fff9e6"), 44.0, 13)
	retry.pressed.connect(_start_new_run)
	_modal_body.add_child(retry)

	var home: Button = _make_tex_btn("MAIN LOBBY" if en else "MÀN HÌNH CHÍNH", "btn_slate.png", Color("#f2ebf7"), 38.0, 11)
	home.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/lobby.tscn"))
	_modal_body.add_child(home)


func _build_pause_button() -> void:
	var hbox: HBoxContainer = $TopHUD/HBox
	var pause_btn: Button = _make_tex_btn("||", "btn_slate.png", Color("#ffe596"), 26.0, 11)
	pause_btn.custom_minimum_size = Vector2(28.0, 26.0)
	pause_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	pause_btn.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_btn.pressed.connect(_on_pause_pressed)
	hbox.add_child(pause_btn)
	_modal_layer.process_mode = Node.PROCESS_MODE_ALWAYS


func _on_pause_pressed() -> void:
	if get_tree().paused:
		_close_pause_modal()
	elif _state == State.PLAYING or _state == State.TRAVELING:
		_open_pause_modal()


func _open_pause_modal() -> void:
	if _modal_layer.visible:
		return
	get_tree().paused = true
	for child in _modal_body.get_children():
		child.queue_free()

	var en: bool = (PlayerProfile.language == "en")
	_modal_layer.visible = true
	_modal_box.position = Vector2(36.0, 170.0)
	_modal_box.size = Vector2(288.0, 210.0)
	_modal_title.visible = true
	_modal_title.text = "PAUSED" if en else "TẠM DỪNG"
	_modal_title.add_theme_font_size_override("font_size", 20)
	_modal_title.add_theme_color_override("font_color", Color("#ffd859"))
	_modal_title.add_theme_color_override("font_outline_color", Color("#170d06"))
	_modal_title.add_theme_constant_override("outline_size", 4)

	var resume_btn: Button = _make_tex_btn("RESUME" if en else "TIẾP TỤC", "btn_gold.png", Color("#fff9e6"), 44.0, 13)
	resume_btn.pressed.connect(_close_pause_modal)
	_modal_body.add_child(resume_btn)

	var exit_btn: Button = _make_tex_btn("EXIT TO LOBBY" if en else "THOÁT RA SẢNH", "btn_slate.png", Color("#f2ebf7"), 40.0, 12)
	exit_btn.pressed.connect(func():
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/lobby.tscn")
	)
	_modal_body.add_child(exit_btn)


func _close_pause_modal() -> void:
	_modal_layer.visible = false
	get_tree().paused = false
