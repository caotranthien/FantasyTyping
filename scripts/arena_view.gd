extends Node2D

const SpriteHelper := preload("res://scripts/sprite_helper.gd")

const BIOME_NAMES: Array = [
	"MOONLIT FOREST",
	"ANCIENT RUINS",
	"CASTLE GATE",
	"VOLCANIC CAVERN",
	"FROZEN PEAKS"
]

const BIOME_PATHS: Array = [
	"res://assets/sprites/backgrounds/bg_0_moonlit_forest.png",
	"res://assets/sprites/backgrounds/bg_1_ancient_ruins.png",
	"res://assets/sprites/backgrounds/bg_2_castle_gate.png",
	"res://assets/sprites/backgrounds/bg_3_volcanic_cavern.png",
	"res://assets/sprites/backgrounds/bg_4_frozen_peaks.png"
]

var _bg_textures: Array = []
var _aura_sprite: AnimatedSprite2D
var _hero_sprite: AnimatedSprite2D
var _weapon_sprite: Sprite2D
var _pet_sprite: AnimatedSprite2D

var _time: float = 0.0
var _scroll_x: float = 0.0
var _traveling: bool = false
var _biome_index: int = 0
var _fade_alpha: float = 0.0
var _cast_flash: float = 0.0
var _weapon_tier: int = 1
var _lightning_lines: Array = []
var _popups: Array = []


func _ready() -> void:
	for p in BIOME_PATHS:
		var path_str: String = str(p)
		if ResourceLoader.exists(path_str):
			_bg_textures.append(load(path_str))
		else:
			_bg_textures.append(null)

	_build_hero_layers()


func _build_hero_layers() -> void:
	# Floating Ember Spirit Pet
	_pet_sprite = AnimatedSprite2D.new()
	var pet_sf: SpriteFrames = SpriteFrames.new()
	SpriteHelper.add_strip_anim(pet_sf, "idle", "res://assets/sprites/pets/ember_idle.png", 32, 8.0, true)
	_pet_sprite.sprite_frames = pet_sf
	_pet_sprite.position = Vector2(34.0, 304.0)
	if pet_sf.has_animation("idle") and pet_sf.get_frame_count("idle") > 0:
		_pet_sprite.play("idle")
	add_child(_pet_sprite)

	# Pixel Aura beneath Hero feet (Tier 2 Frost, Tier 3 Fire, Tier 4-5 Holy)
	var aura_tier: int = PlayerProfile.get_aura_tier()
	if aura_tier >= 2:
		_aura_sprite = AnimatedSprite2D.new()
		var aura_path: String = "res://assets/sprites/vfx/aura_t2_frost.png"
		if aura_tier == 3:
			aura_path = "res://assets/sprites/vfx/aura_t3_fire.png"
		elif aura_tier >= 4:
			aura_path = "res://assets/sprites/vfx/aura_t4_holy.png"
		var asf: SpriteFrames = SpriteFrames.new()
		SpriteHelper.add_strip_anim(asf, "loop", aura_path, 64, 8.0, true)
		_aura_sprite.sprite_frames = asf
		_aura_sprite.position = Vector2(66.0, 354.0)
		_aura_sprite.scale = Vector2(1.0, 1.0)
		if asf.has_animation("loop") and asf.get_frame_count("loop") > 0:
			_aura_sprite.play("loop")
		add_child(_aura_sprite)

	# Active Hero Class Sprite (baked weapon tier animation when available)
	_hero_sprite = AnimatedSprite2D.new()
	_hero_sprite.position = Vector2(66.0, 338.0)
	_hero_sprite.scale = Vector2(1.05, 1.05)
	_hero_sprite.animation_finished.connect(_on_hero_anim_finished)
	add_child(_hero_sprite)

	# Fallback Equipped Weapon Layer (hidden when hero holds baked weapon)
	_weapon_sprite = Sprite2D.new()
	_weapon_sprite.position = Vector2(88.0, 334.0)
	_weapon_sprite.scale = Vector2(0.76, 0.76)
	_weapon_sprite.visible = false
	add_child(_weapon_sprite)
	set_weapon_tier(PlayerProfile.weapon_tier)


func _on_hero_anim_finished() -> void:
	if _hero_sprite and _hero_sprite.animation == "attack":
		_hero_sprite.play("idle")


func _weapon_prefix() -> String:
	return PlayerProfile.get_weapon_prefix()


func set_weapon_tier(tier: int) -> void:
	_weapon_tier = clampi(tier, 1, 5)
	var cls_id: String = PlayerProfile.hero_class
	var t_idle: String = "res://assets/sprites/heroes/%s_t%d_idle.png" % [cls_id, _weapon_tier]
	var t_atk: String = "res://assets/sprites/heroes/%s_t%d_attack.png" % [cls_id, _weapon_tier]
	var has_baked: bool = ResourceLoader.exists(t_idle)
	if _hero_sprite:
		var hero_sf: SpriteFrames = SpriteFrames.new()
		if has_baked:
			SpriteHelper.add_strip_anim(hero_sf, "idle", t_idle, 72, 7.5, true)
			SpriteHelper.add_strip_anim(hero_sf, "attack", t_atk, 72, 15.0, false)
		else:
			SpriteHelper.add_strip_anim(hero_sf, "idle", "res://assets/sprites/heroes/%s_idle.png" % cls_id, 64, 7.5, true)
			SpriteHelper.add_strip_anim(hero_sf, "attack", "res://assets/sprites/heroes/%s_attack.png" % cls_id, 64, 15.0, false)
		_hero_sprite.sprite_frames = hero_sf
		if hero_sf.has_animation("idle") and hero_sf.get_frame_count("idle") > 0:
			_hero_sprite.play("idle")
	if _weapon_sprite:
		_weapon_sprite.visible = not has_baked
		if not has_baked:
			var path: String = "res://assets/sprites/weapons/%s_t%d.png" % [_weapon_prefix(), _weapon_tier]
			if ResourceLoader.exists(path):
				_weapon_sprite.texture = load(path)


func set_traveling(active: bool) -> void:
	_traveling = active


func set_biome(index: int) -> void:
	_biome_index = posmod(index, BIOME_NAMES.size())
	_fade_alpha = 0.55
	queue_redraw()


func get_biome_name(index: int) -> String:
	return str(BIOME_NAMES[posmod(index, BIOME_NAMES.size())])


func trigger_cast() -> void:
	_cast_flash = 0.22
	if _hero_sprite and _hero_sprite.sprite_frames.has_animation("attack"):
		_hero_sprite.stop()
		_hero_sprite.play("attack")


func add_lightning(from_pos: Vector2, to_pos: Vector2, color: Color = Color("#6be5ff")) -> void:
	_lightning_lines.append({
		"from": from_pos,
		"to": to_pos,
		"color": color,
		"timer": 0.22
	})


func add_popup(pos: Vector2, text_val: String, color: Color) -> void:
	_popups.append({
		"pos": pos,
		"text": text_val,
		"color": color,
		"timer": 0.85
	})


func _process(delta: float) -> void:
	_time += delta
	if _traveling:
		_scroll_x += delta * 155.0
	if _cast_flash > 0.0:
		_cast_flash = maxf(0.0, _cast_flash - delta)
	if _fade_alpha > 0.0:
		_fade_alpha = maxf(0.0, _fade_alpha - delta * 1.4)

	# Animate subtle pet bob & hero walk hop when traveling
	if _pet_sprite:
		_pet_sprite.position.y = 304.0 + sin(_time * 4.5) * 4.0
	if _hero_sprite:
		var hop: float = absf(sin(_time * 12.0)) * -4.0 if _traveling else 0.0
		_hero_sprite.position.y = 338.0 + hop
		if _weapon_sprite:
			var cast_thrust: float = 6.0 if _cast_flash > 0.0 else 0.0
			var w_bob: float = sin(_time * 7.5) * 1.5
			_weapon_sprite.position = Vector2(88.0 + cast_thrust, 334.0 + hop + w_bob)

	var keep_lines: Array = []
	for line in _lightning_lines:
		line["timer"] = float(line["timer"]) - delta
		if float(line["timer"]) > 0.0:
			keep_lines.append(line)
	_lightning_lines = keep_lines

	var keep_pops: Array = []
	for pop in _popups:
		pop["timer"] = float(pop["timer"]) - delta
		var p: Vector2 = pop["pos"]
		p.y -= 26.0 * delta
		pop["pos"] = p
		if float(pop["timer"]) > 0.0:
			keep_pops.append(pop)
	_popups = keep_pops

	queue_redraw()


func _draw() -> void:
	# Draw seamlessly scrolling real pixel-art biome background
	var tex: Texture2D = null
	if _biome_index < _bg_textures.size():
		tex = _bg_textures[_biome_index]

	if tex != null:
		var ox: float = fposmod(_scroll_x, 360.0)
		draw_texture_rect(tex, Rect2(-ox, 0, 360, 430), false)
		draw_texture_rect(tex, Rect2(360.0 - ox, 0, 360, 430), false)
	else:
		draw_rect(Rect2(0, 0, 360, 430), Color("#15111f"))

	# Ground shadows beneath Hero & Pet
	draw_rect(Rect2(46, 367, 42, 6), Color(0, 0, 0, 0.42))
	draw_rect(Rect2(24, 342, 20, 4), Color(0, 0, 0, 0.28))

	# Subtle golden cast glow near staff tip
	if _cast_flash > 0.0:
		var a_glow: float = clampf(_cast_flash / 0.22, 0.0, 1.0)
		draw_rect(Rect2(80, 304, 24, 24), Color(1.0, 0.72, 0.2, 0.45 * a_glow))

	var ui_font: Font = load("res://assets/fonts/BeVietnamPro-Bold.ttf") as Font
	if ui_font == null:
		ui_font = ThemeDB.fallback_font

	# Travel banner when walking between waves
	if _traveling:
		var dot_count: int = int(fmod(_time * 5.0, 4.0))
		var dots: String = ""
		for _i in range(dot_count):
			dots += "."
		draw_string_outline(ui_font, Vector2(105, 192), "ADVANCING" + dots, HORIZONTAL_ALIGNMENT_CENTER, 150, 15, 3, Color(0.08, 0.05, 0.12, 0.9))
		draw_string(ui_font, Vector2(105, 192), "ADVANCING" + dots, HORIZONTAL_ALIGNMENT_CENTER, 150, 15, Color("#ffe082"))

	# Chain lightning lines
	for line in _lightning_lines:
		var a: float = clampf(float(line["timer"]) / 0.22, 0.0, 1.0)
		var col: Color = line["color"]
		draw_line(line["from"], line["to"], Color(col.r, col.g, col.b, a), 3.0)
		draw_line(line["from"], line["to"], Color(1, 1, 1, a), 1.2)

	# Floating combat popups
	for pop in _popups:
		var alpha: float = clampf(float(pop["timer"]) / 0.85, 0.0, 1.0)
		var c: Color = pop["color"]
		draw_string_outline(ui_font, pop["pos"], str(pop["text"]), HORIZONTAL_ALIGNMENT_CENTER, 120, 13, 3, Color(0.08, 0.05, 0.12, alpha))
		draw_string(ui_font, pop["pos"], str(pop["text"]), HORIZONTAL_ALIGNMENT_CENTER, 120, 13, Color(c.r, c.g, c.b, alpha))

	# Subtle biome transition flash
	if _fade_alpha > 0.0:
		draw_rect(Rect2(0, 0, 360, 430), Color(0.05, 0.03, 0.08, _fade_alpha))
