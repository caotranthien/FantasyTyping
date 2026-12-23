extends Control

const SpriteHelper := preload("res://scripts/sprite_helper.gd")
const UI_DIR := "res://assets/sprites/ui/"

const TAB_KEYS: Array = ["tuong", "tui", "sanh", "ren", "shop"]
const TAB_ICON_FILES: Dictionary = {
	"tuong": "exact_tab_hero.png",
	"tui": "exact_tab_bag.png",
	"sanh": "exact_tab_lobby.png",
	"ren": "exact_tab_forge.png",
	"shop": "exact_tab_shop.png"
}

var _current_tab: String = "sanh"
var _tab_views: Dictionary = {}
var _tab_glows: Dictionary = {}
var _tab_icons: Dictionary = {}
var _tab_labels: Dictionary = {}
var _rail_labels: Dictionary = {}

# Top Bar
var _emblem_rect: TextureRect
var _hero_title_lbl: Label
var _hero_cp_lbl: Label
var _gold_lbl: Label
var _gem_lbl: Label

# Left Rail notification badges
var _dot_quest: TextureRect
var _dot_checkin: TextureRect
var _dot_afk: TextureRect

# Home Stage
var _home_aura_sprite: AnimatedSprite2D
var _home_hero_sprite: AnimatedSprite2D
var _home_weapon_sprite: Sprite2D
var _home_pet_sprite: AnimatedSprite2D
var _home_plus_lbl: Label
var _stage_lbl: Label
var _play_btn: TextureButton

# Hero Tab
var _hero_tab_title: Label
var _hero_tab_sprite: AnimatedSprite2D
var _hero_name_lbl: Label
var _hero_cp_val_lbl: Label
var _hero_stat_wpn_lbl: Label
var _hero_stat_hp_lbl: Label
var _hero_stat_wave_lbl: Label
var _hero_stat_combo_lbl: Label
var _hero_passive_title_lbl: Label
var _hero_passive_body_lbl: Label

# Inventory Tab
var _inv_title: Label
var _inv_hero_sprite: AnimatedSprite2D
var _inv_gear_bgs: Dictionary = {}
var _inv_gear_icons: Dictionary = {}
var _inv_gear_lbls: Dictionary = {}
var _inv_rune_btns: Dictionary = {}
var _inv_rune_icons: Dictionary = {}
var _inv_bag_scroll: ScrollContainer
var _inv_bag_grid: GridContainer

# Forge Tab
var _forge_title: Label
var _forge_enhance_vfx: AnimatedSprite2D
var _forge_staff_rect: TextureRect
var _forge_level_lbl: Label
var _forge_info_lbl: Label
var _forge_status_lbl: Label
var _forge_btn: Button
var _forge_note_lbl: Label
var _forge_shake: float = 0.0

# Shop Tab
var _shop_title: Label
var _shop_chest_rect: TextureRect
var _shop_chest_idx: int = 0
var _shop_chest_name_lbl: Label
var _shop_chest_odds_lbl: Label
var _shop_open_btn: Button
var _shop_status_lbl: Label

# Modals
var _info_modal: ColorRect
var _info_title: Label
var _info_icon_box: Panel
var _info_icon_rect: TextureRect
var _info_body: Label
var _info_action_btn: Button
var _info_second_btn: Button
var _info_close_btn: Button
var _info_action_cb: Callable
var _info_second_cb: Callable

var _settings_modal: ColorRect
var _settings_title: Label
var _settings_body: Label
var _settings_lang_btn: Button
var _settings_logout_btn: Button
var _settings_close_btn: Button

var _rank_overlay: ColorRect
var _rank_title: Label
var _rank_body: VBoxContainer
var _rank_close_btn: Button

var _wheel_modal: ColorRect
var _wheel_rect: TextureRect
var _wheel_status_lbl: Label
var _wheel_spin_btn: Button
var _wheel_close_btn: Button
var _wheel_spinning: bool = false

var _time: float = 0.0


func _ready() -> void:
	randomize()
	AudioManager.play_bgm("lobby")
	_build_background()
	_build_top_bar()
	_build_home_tab()
	_build_hero_tab()
	_build_inventory_tab()
	_build_forge_tab()
	_build_shop_tab()
	_build_bottom_nav()
	_build_info_modal()
	_build_settings_modal()
	_build_leaderboard_overlay()
	_build_wheel_modal()
	_refresh_all()
	_switch_tab("sanh")


func _process(delta: float) -> void:
	_time += delta
	if _home_pet_sprite:
		_home_pet_sprite.position.y = 250.0 + sin(_time * 4.2) * 5.0
	if _home_hero_sprite:
		_home_hero_sprite.position.y = 294.0 + sin(_time * 3.5) * 1.5
	if _home_weapon_sprite:
		_home_weapon_sprite.position.y = 286.0 + sin(_time * 3.5) * 1.5
	if _home_plus_lbl:
		_home_plus_lbl.position.y = 238.0 + sin(_time * 3.5) * 1.5
	if _forge_shake > 0.0 and _forge_staff_rect:
		_forge_shake = maxf(0.0, _forge_shake - delta * 24.0)
		_forge_staff_rect.position.x = 124.0 + sin(_time * 75.0) * _forge_shake
	elif _forge_staff_rect:
		_forge_staff_rect.position.x = 124.0


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return null


func _make_box_style(bg: Color, border: Color, bw: int = 2, radius: int = 5) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	return sb


func _make_tex_panel(tex_file: String, ml: float, mr: float, mt: float, mb: float, pad_x: float = 10.0, pad_y: float = 6.0) -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = _load_tex(UI_DIR + tex_file)
	sb.texture_margin_left = ml
	sb.texture_margin_right = mr
	sb.texture_margin_top = mt
	sb.texture_margin_bottom = mb
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _make_section_title(parent: Control, pos: Vector2, sz: Vector2, fsize: int = 12) -> Label:
	var bg: TextureRect = TextureRect.new()
	bg.texture = _load_tex(UI_DIR + "ui_section_ribbon.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = pos
	bg.size = sz
	parent.add_child(bg)

	var lbl: Label = Label.new()
	lbl.position = Vector2(pos.x + 24.0, pos.y)
	lbl.size = Vector2(sz.x - 48.0, sz.y)
	lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl.add_theme_font_size_override("font_size", fsize)
	lbl.add_theme_color_override("font_color", Color("#ffd859"))
	lbl.add_theme_color_override("font_outline_color", Color("#170d06"))
	lbl.add_theme_constant_override("outline_size", 4)
	parent.add_child(lbl)
	return lbl


func _make_tex_btn(text_val: String, tex_file: String, font_col: Color, min_h: float = 42.0, fsize: int = 12) -> Button:
	var btn: Button = Button.new()
	btn.text = text_val
	btn.clip_text = true
	btn.custom_minimum_size = Vector2(0, min_h)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", fsize)
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color("#fff6cc"))
	btn.add_theme_color_override("font_outline_color", Color("#170d06"))
	btn.add_theme_constant_override("outline_size", 4)

	var tex: Texture2D = _load_tex(UI_DIR + tex_file)
	var norm: StyleBoxTexture = StyleBoxTexture.new()
	norm.texture = tex
	norm.texture_margin_left = 18.0
	norm.texture_margin_right = 18.0
	norm.texture_margin_top = 14.0
	norm.texture_margin_bottom = 14.0

	var hov: StyleBoxTexture = norm.duplicate()
	hov.modulate_color = Color(1.18, 1.14, 1.05, 1.0)
	var prs: StyleBoxTexture = norm.duplicate()
	prs.modulate_color = Color(0.85, 0.85, 0.85, 1.0)

	btn.add_theme_stylebox_override("normal", norm)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", prs)
	return btn


func _make_rail_btn(key: String, icon_file: String, pos: Vector2, on_click: Callable) -> Control:
	var wrap: Control = Control.new()
	wrap.position = pos
	wrap.size = Vector2(54, 68)

	var tbtn: TextureButton = TextureButton.new()
	tbtn.texture_normal = _load_tex(UI_DIR + icon_file)
	tbtn.ignore_texture_size = true
	tbtn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	tbtn.position = Vector2(1, 0)
	tbtn.size = Vector2(52, 52)
	tbtn.focus_mode = Control.FOCUS_NONE
	tbtn.pressed.connect(on_click)
	wrap.add_child(tbtn)

	var lbl: Label = Label.new()
	lbl.text = PlayerProfile.tr_text(key)
	lbl.position = Vector2(-12, 50)
	lbl.size = Vector2(78, 18)
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color("#ffffff"))
	lbl.add_theme_color_override("font_outline_color", Color("#000000"))
	lbl.add_theme_constant_override("outline_size", 4)
	wrap.add_child(lbl)
	_rail_labels[key] = lbl
	return wrap


func _add_alert_badge(parent_ctrl: Control) -> TextureRect:
	var badge: TextureRect = TextureRect.new()
	badge.texture = _load_tex(UI_DIR + "icon_badge_alert.png")
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge.position = Vector2(38, -2)
	badge.size = Vector2(18, 18)
	parent_ctrl.add_child(badge)
	return badge


func _build_background() -> void:
	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = _load_tex(UI_DIR + "exact_bg_courtyard.png")
	add_child(bg)


func _build_top_bar() -> void:
	# Exact carved dark-slate header bar from Image_4
	var bar_tex: TextureRect = TextureRect.new()
	bar_tex.texture = _load_tex(UI_DIR + "exact_header_bar.png")
	bar_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bar_tex.stretch_mode = TextureRect.STRETCH_SCALE
	bar_tex.position = Vector2(0, 0)
	bar_tex.size = Vector2(360, 56)
	add_child(bar_tex)

	# Avatar inside bronze square (left)
	_emblem_rect = TextureRect.new()
	_emblem_rect.position = Vector2(24, 11)
	_emblem_rect.size = Vector2(32, 32)
	_emblem_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emblem_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_emblem_rect)

	# Name + CP inside trapezoid box
	_hero_title_lbl = Label.new()
	_hero_title_lbl.position = Vector2(85, 15)
	_hero_title_lbl.size = Vector2(56, 15)
	_hero_title_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_hero_title_lbl.clip_text = true
	_hero_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hero_title_lbl.add_theme_font_size_override("font_size", 9)
	_hero_title_lbl.add_theme_color_override("font_color", Color("#ffffff"))
	add_child(_hero_title_lbl)

	_hero_cp_lbl = Label.new()
	_hero_cp_lbl.position = Vector2(85, 29)
	_hero_cp_lbl.size = Vector2(54, 15)
	_hero_cp_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_hero_cp_lbl.clip_text = true
	_hero_cp_lbl.add_theme_font_size_override("font_size", 9)
	_hero_cp_lbl.add_theme_color_override("font_color", Color("#ffd859"))
	add_child(_hero_cp_lbl)

	# Wide recessed pill: Coin + Gold | Gem + Gems
	var coin_ic: TextureRect = TextureRect.new()
	coin_ic.texture = _load_tex(UI_DIR + "icon_coin.png")
	coin_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin_ic.position = Vector2(163, 19)
	coin_ic.size = Vector2(16, 16)
	add_child(coin_ic)

	_gold_lbl = Label.new()
	_gold_lbl.position = Vector2(181, 19)
	_gold_lbl.size = Vector2(36, 16)
	_gold_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_gold_lbl.clip_text = true
	_gold_lbl.add_theme_font_size_override("font_size", 10)
	_gold_lbl.add_theme_color_override("font_color", Color("#ffffff"))
	add_child(_gold_lbl)

	var gem_ic: TextureRect = TextureRect.new()
	gem_ic.texture = _load_tex(UI_DIR + "icon_gem.png")
	gem_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gem_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gem_ic.position = Vector2(218, 19)
	gem_ic.size = Vector2(16, 16)
	add_child(gem_ic)

	_gem_lbl = Label.new()
	_gem_lbl.position = Vector2(236, 19)
	_gem_lbl.size = Vector2(30, 16)
	_gem_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_gem_lbl.clip_text = true
	_gem_lbl.add_theme_font_size_override("font_size", 10)
	_gem_lbl.add_theme_color_override("font_color", Color("#7ce8ff"))
	add_child(_gem_lbl)

	# Mail icon inside first right square
	var mail_btn: TextureButton = TextureButton.new()
	mail_btn.texture_normal = _load_tex(UI_DIR + "icon_mail.png")
	mail_btn.ignore_texture_size = true
	mail_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	mail_btn.position = Vector2(281, 17)
	mail_btn.size = Vector2(20, 20)
	mail_btn.focus_mode = Control.FOCUS_NONE
	mail_btn.pressed.connect(_open_mail_modal)
	add_child(mail_btn)

	# Gear icon inside second right square
	var gear_btn: TextureButton = TextureButton.new()
	gear_btn.texture_normal = _load_tex(UI_DIR + "tab_gear.png")
	gear_btn.ignore_texture_size = true
	gear_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	gear_btn.position = Vector2(319, 17)
	gear_btn.size = Vector2(20, 20)
	gear_btn.focus_mode = Control.FOCUS_NONE
	gear_btn.pressed.connect(_open_settings_modal)
	add_child(gear_btn)


func _build_home_tab() -> void:
	var view: Control = Control.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view)
	_tab_views["sanh"] = view

	# Exact glowing cyan arcane rune dais from Image_4
	var dais: TextureRect = TextureRect.new()
	dais.texture = _load_tex(UI_DIR + "exact_dais_pedestal.png")
	dais.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dais.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dais.position = Vector2(72, 250)
	dais.size = Vector2(216, 178)
	view.add_child(dais)

	_home_pet_sprite = AnimatedSprite2D.new()
	var pet_sf: SpriteFrames = SpriteFrames.new()
	SpriteHelper.add_strip_anim(pet_sf, "idle", "res://assets/sprites/pets/ember_idle.png", 32, 8.0, true)
	_home_pet_sprite.sprite_frames = pet_sf
	_home_pet_sprite.position = Vector2(236, 250)
	_home_pet_sprite.scale = Vector2(1.35, 1.35)
	if pet_sf.has_animation("idle") and pet_sf.get_frame_count("idle") > 0:
		_home_pet_sprite.play("idle")
	view.add_child(_home_pet_sprite)

	_home_aura_sprite = AnimatedSprite2D.new()
	_home_aura_sprite.position = Vector2(180, 316)
	_home_aura_sprite.scale = Vector2(1.45, 1.45)
	_home_aura_sprite.visible = false
	view.add_child(_home_aura_sprite)

	_home_hero_sprite = AnimatedSprite2D.new()
	_home_hero_sprite.position = Vector2(180, 294)
	_home_hero_sprite.scale = Vector2(1.65, 1.65)
	_home_hero_sprite.animation_finished.connect(func():
		if _home_hero_sprite and _home_hero_sprite.sprite_frames.has_animation("idle"):
			_home_hero_sprite.play("idle")
	)
	view.add_child(_home_hero_sprite)

	_home_weapon_sprite = Sprite2D.new()
	_home_weapon_sprite.position = Vector2(214, 286)
	_home_weapon_sprite.scale = Vector2(1.0, 1.0)
	view.add_child(_home_weapon_sprite)

	# Floating golden weapon enhancement badge (+N)
	_home_plus_lbl = Label.new()
	_home_plus_lbl.position = Vector2(146, 238)
	_home_plus_lbl.size = Vector2(68, 22)
	_home_plus_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_home_plus_lbl.add_theme_font_size_override("font_size", 14)
	_home_plus_lbl.add_theme_color_override("font_color", Color("#ffe066"))
	_home_plus_lbl.add_theme_color_override("font_outline_color", Color("#170d06"))
	_home_plus_lbl.add_theme_constant_override("outline_size", 4)
	view.add_child(_home_plus_lbl)

	# LEFT SIDE RAIL
	var q_btn: Control = _make_rail_btn("rail_quest", "rail_quest.png", Vector2(8, 86), _open_quest_modal)
	_dot_quest = _add_alert_badge(q_btn)
	view.add_child(q_btn)

	var c_btn: Control = _make_rail_btn("rail_checkin", "rail_checkin.png", Vector2(8, 166), _open_checkin_modal)
	_dot_checkin = _add_alert_badge(c_btn)
	view.add_child(c_btn)

	var a_btn: Control = _make_rail_btn("rail_afk", "rail_afk.png", Vector2(8, 246), _open_afk_modal)
	_dot_afk = _add_alert_badge(a_btn)
	view.add_child(a_btn)

	# RIGHT SIDE RAIL
	view.add_child(_make_rail_btn("rail_rank", "rail_rank.png", Vector2(298, 86), _open_leaderboard))
	view.add_child(_make_rail_btn("rail_pvp", "rail_pvp.png", Vector2(298, 166), _open_pvp_modal))
	view.add_child(_make_rail_btn("rail_tower", "rail_tower.png", Vector2(298, 246), func(): get_tree().change_scene_to_file("res://scenes/main.tscn")))

	# Exact octagonal Stage Pill from Image_4
	var banner: TextureRect = TextureRect.new()
	banner.texture = _load_tex(UI_DIR + "exact_stage_pill.png")
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_SCALE
	banner.position = Vector2(36, 434)
	banner.size = Vector2(288, 36)
	view.add_child(banner)

	var prev_btn: Button = Button.new()
	prev_btn.text = "◀"
	prev_btn.flat = true
	prev_btn.position = Vector2(58, 436)
	prev_btn.size = Vector2(26, 32)
	prev_btn.focus_mode = Control.FOCUS_NONE
	prev_btn.add_theme_color_override("font_color", Color("#ffd859"))
	prev_btn.add_theme_color_override("font_outline_color", Color("#000000"))
	prev_btn.add_theme_constant_override("outline_size", 3)
	prev_btn.pressed.connect(func(): _change_biome(-1))
	view.add_child(prev_btn)

	_stage_lbl = Label.new()
	_stage_lbl.position = Vector2(84, 434)
	_stage_lbl.size = Vector2(192, 36)
	_stage_lbl.clip_text = true
	_stage_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_stage_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_stage_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_stage_lbl.add_theme_font_size_override("font_size", 12)
	_stage_lbl.add_theme_color_override("font_color", Color("#ffffff"))
	_stage_lbl.add_theme_color_override("font_outline_color", Color("#000000"))
	_stage_lbl.add_theme_constant_override("outline_size", 4)
	view.add_child(_stage_lbl)

	var next_btn: Button = Button.new()
	next_btn.text = "▶"
	next_btn.flat = true
	next_btn.position = Vector2(276, 436)
	next_btn.size = Vector2(26, 32)
	next_btn.focus_mode = Control.FOCUS_NONE
	next_btn.add_theme_color_override("font_color", Color("#ffd859"))
	next_btn.add_theme_color_override("font_outline_color", Color("#000000"))
	next_btn.add_theme_constant_override("outline_size", 3)
	next_btn.pressed.connect(func(): _change_biome(1))
	view.add_child(next_btn)

	# Exact Radiant Golden Diamond-Capped BATTLE Button (baked VI / EN pixel art)
	_play_btn = TextureButton.new()
	_play_btn.ignore_texture_size = true
	_play_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	_play_btn.focus_mode = Control.FOCUS_NONE
	_play_btn.position = Vector2(54, 476)
	_play_btn.size = Vector2(252, 82)
	_play_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	view.add_child(_play_btn)


func _build_hero_tab() -> void:
	var view: Control = Control.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view)
	_tab_views["tuong"] = view

	var card: TextureRect = TextureRect.new()
	card.texture = _load_tex(UI_DIR + "ui_login_panel.png")
	card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.stretch_mode = TextureRect.STRETCH_SCALE
	card.position = Vector2(14, 66)
	card.size = Vector2(332, 496)
	view.add_child(card)

	_hero_tab_title = _make_section_title(view, Vector2(56, 86), Vector2(248, 36), 12)

	var ped: TextureRect = TextureRect.new()
	ped.texture = _load_tex(UI_DIR + "ui_hero_pedestal.png")
	ped.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ped.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ped.position = Vector2(108, 120)
	ped.size = Vector2(144, 144)
	view.add_child(ped)

	_hero_tab_sprite = AnimatedSprite2D.new()
	_hero_tab_sprite.position = Vector2(180, 204)
	_hero_tab_sprite.scale = Vector2(1.24, 1.24)
	view.add_child(_hero_tab_sprite)

	# Zone 1: Identity Strip (Name + Class | CP)
	var id_box: Panel = Panel.new()
	id_box.position = Vector2(54, 268)
	id_box.size = Vector2(252, 36)
	id_box.add_theme_stylebox_override("panel", _make_tex_panel("ui_stat_tile_frame.png", 10.0, 10.0, 8.0, 8.0, 10.0, 4.0))
	view.add_child(id_box)

	_hero_name_lbl = Label.new()
	_hero_name_lbl.position = Vector2(24, 0)
	_hero_name_lbl.size = Vector2(116, 36)
	_hero_name_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_hero_name_lbl.clip_text = true
	_hero_name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hero_name_lbl.add_theme_font_size_override("font_size", 10)
	_hero_name_lbl.add_theme_color_override("font_color", Color("#ffffff"))
	id_box.add_child(_hero_name_lbl)

	_hero_cp_val_lbl = Label.new()
	_hero_cp_val_lbl.position = Vector2(140, 0)
	_hero_cp_val_lbl.size = Vector2(86, 36)
	_hero_cp_val_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_RIGHT
	_hero_cp_val_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_hero_cp_val_lbl.add_theme_font_size_override("font_size", 10)
	_hero_cp_val_lbl.add_theme_color_override("font_color", Color("#ffd859"))
	id_box.add_child(_hero_cp_val_lbl)

	# Zone 2: 2x2 Stat Cards (Weapon, HP, Best Wave, Max Combo)
	_hero_stat_wpn_lbl = _make_stat_tile(view, Vector2(54, 308), Vector2(122, 38), Color("#c99838"), Color("#ffe082"))
	_hero_stat_hp_lbl = _make_stat_tile(view, Vector2(184, 308), Vector2(122, 38), Color("#c95a6b"), Color("#ff9aa8"))
	_hero_stat_wave_lbl = _make_stat_tile(view, Vector2(54, 350), Vector2(122, 38), Color("#4fa8c9"), Color("#80f0ff"))
	_hero_stat_combo_lbl = _make_stat_tile(view, Vector2(184, 350), Vector2(122, 38), Color("#9e6bd6"), Color("#e0b8ff"))

	# Zone 3: Passive Skill Card
	var pas_box: Panel = Panel.new()
	pas_box.position = Vector2(54, 394)
	pas_box.size = Vector2(252, 70)
	pas_box.add_theme_stylebox_override("panel", _make_tex_panel("ui_info_box_frame.png", 18.0, 18.0, 14.0, 14.0, 14.0, 8.0))
	view.add_child(pas_box)

	_hero_passive_title_lbl = Label.new()
	_hero_passive_title_lbl.position = Vector2(28, 18)
	_hero_passive_title_lbl.size = Vector2(196, 13)
	_hero_passive_title_lbl.add_theme_font_size_override("font_size", 9)
	_hero_passive_title_lbl.add_theme_color_override("font_color", Color("#ffd859"))
	pas_box.add_child(_hero_passive_title_lbl)

	_hero_passive_body_lbl = Label.new()
	_hero_passive_body_lbl.position = Vector2(28, 31)
	_hero_passive_body_lbl.size = Vector2(196, 21)
	_hero_passive_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hero_passive_body_lbl.add_theme_font_size_override("font_size", 9)
	_hero_passive_body_lbl.add_theme_color_override("font_color", Color("#f2ebf7"))
	pas_box.add_child(_hero_passive_body_lbl)


func _make_stat_tile(parent: Control, pos: Vector2, sz: Vector2, _border_col: Color, text_col: Color) -> Label:
	var box: Panel = Panel.new()
	box.position = pos
	box.size = sz
	box.add_theme_stylebox_override("panel", _make_tex_panel("ui_stat_tile_frame.png", 10.0, 10.0, 8.0, 8.0, 8.0, 4.0))
	parent.add_child(box)
	var lbl: Label = Label.new()
	lbl.position = Vector2(14, 0)
	lbl.size = Vector2(sz.x - 28, sz.y)
	lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	lbl.clip_text = true
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", text_col)
	box.add_child(lbl)
	return lbl


func _build_inventory_tab() -> void:
	var view: Control = Control.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view)
	_tab_views["tui"] = view

	var card: TextureRect = TextureRect.new()
	card.texture = _load_tex(UI_DIR + "ui_login_panel.png")
	card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.stretch_mode = TextureRect.STRETCH_SCALE
	card.position = Vector2(14, 66)
	card.size = Vector2(332, 496)
	view.add_child(card)

	_inv_title = _make_section_title(view, Vector2(56, 84), Vector2(248, 34), 11)

	# --- Diablo-style Paper-Doll Section ---
	# Center Gothic Archway & Glowing Cyan Magic Pedestal
	var ped: TextureRect = TextureRect.new()
	ped.texture = _load_tex(UI_DIR + "inv_hero_pedestal.png")
	ped.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ped.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ped.clip_contents = true
	ped.position = Vector2(118, 124)
	ped.size = Vector2(124, 158)
	view.add_child(ped)

	# Live Animated Hero standing on the magic circle
	_inv_hero_sprite = AnimatedSprite2D.new()
	_inv_hero_sprite.position = Vector2(180, 214)
	_inv_hero_sprite.scale = Vector2(1.45, 1.45)
	view.add_child(_inv_hero_sprite)

	# 6 Equipment Slots: Left column (helmet, armor, boots), Right column (weapon, amulet, ring)
	var slot_positions: Dictionary = {
		"helmet": Vector2(56, 126),
		"armor": Vector2(56, 179),
		"boots": Vector2(56, 232),
		"weapon": Vector2(250, 126),
		"amulet": Vector2(250, 179),
		"ring": Vector2(250, 232),
	}
	var slot_ids: Array = ["helmet", "armor", "boots", "weapon", "amulet", "ring"]
	for sid_v in slot_ids:
		var sid: String = str(sid_v)
		var spos: Vector2 = slot_positions[sid]

		var slot_btn: Button = Button.new()
		slot_btn.position = spos
		slot_btn.size = Vector2(54, 50)
		slot_btn.focus_mode = Control.FOCUS_NONE
		var sb_n: StyleBoxTexture = _make_tex_panel("inv_slot_%s.png" % sid, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
		var sb_h: StyleBoxTexture = sb_n.duplicate()
		sb_h.modulate_color = Color(1.18, 1.15, 1.08, 1.0)
		slot_btn.add_theme_stylebox_override("normal", sb_n)
		slot_btn.add_theme_stylebox_override("hover", sb_h)
		slot_btn.add_theme_stylebox_override("pressed", sb_n)
		slot_btn.pressed.connect(func(): _on_gear_slot_pressed(sid))
		view.add_child(slot_btn)

		# Inner dark cover hides the empty silhouette whenever an item IS equipped
		var cover: ColorRect = ColorRect.new()
		cover.color = Color("#181520")
		cover.position = Vector2(6, 6)
		cover.size = Vector2(42, 38)
		cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cover.visible = (sid == "weapon")
		slot_btn.add_child(cover)
		_inv_gear_bgs[sid] = cover

		var ic: TextureRect = TextureRect.new()
		if sid == "weapon":
			cover.clip_contents = true
			ic.position = Vector2(-28, -10)
			ic.size = Vector2(96, 96)
			ic.pivot_offset = Vector2(48, 32)
			ic.rotation_degrees = 42.0
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cover.add_child(ic)
			_inv_gear_icons[sid] = ic
		else:
			ic.position = Vector2(5, 4)
			ic.size = Vector2(44, 42)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot_btn.add_child(ic)
			_inv_gear_icons[sid] = ic

		var gl: Label = Label.new()
		gl.position = Vector2(2, 34)
		gl.size = Vector2(50, 14)
		gl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		gl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
		gl.clip_text = true
		gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gl.add_theme_font_size_override("font_size", 8)
		gl.add_theme_color_override("font_color", Color("#ffe6a3"))
		gl.add_theme_color_override("font_outline_color", Color("#000000"))
		gl.add_theme_constant_override("outline_size", 3)
		slot_btn.add_child(gl)
		_inv_gear_lbls[sid] = gl

	# Hexagonal 5-Rune Socket Bar beneath the hero pedestal
	var rune_bar: TextureRect = TextureRect.new()
	rune_bar.texture = _load_tex(UI_DIR + "inv_rune_bar.png")
	rune_bar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rune_bar.stretch_mode = TextureRect.STRETCH_SCALE
	rune_bar.position = Vector2(88, 286)
	rune_bar.size = Vector2(184, 38)
	view.add_child(rune_bar)

	var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
	for i in range(PlayerProfile.RUNE_ORDER.size()):
		var rid: String = str(PlayerProfile.RUNE_ORDER[i])
		var rbtn: Button = Button.new()
		rbtn.position = Vector2(96.0 + float(i) * 34.0, 291.0)
		rbtn.size = Vector2(30, 28)
		rbtn.focus_mode = Control.FOCUS_NONE
		rbtn.add_theme_stylebox_override("normal", empty_sb)
		rbtn.add_theme_stylebox_override("hover", empty_sb)
		rbtn.add_theme_stylebox_override("pressed", empty_sb)
		rbtn.add_theme_stylebox_override("disabled", empty_sb)
		rbtn.pressed.connect(func(): _on_rune_slot_pressed(rid))
		view.add_child(rbtn)
		_inv_rune_btns[rid] = rbtn

		var ric: TextureRect = TextureRect.new()
		ric.position = Vector2(4, 3)
		ric.size = Vector2(22, 22)
		ric.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ric.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ric.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rbtn.add_child(ric)
		_inv_rune_icons[rid] = ric

	# Recessed dark obsidian inventory tray behind the 4-column RPG Grid
	var bag_tray: Panel = Panel.new()
	bag_tray.position = Vector2(52, 328)
	bag_tray.size = Vector2(256, 194)
	bag_tray.add_theme_stylebox_override("panel", _make_tex_panel("ui_info_box_frame.png", 18.0, 18.0, 14.0, 14.0, 8.0, 8.0))
	view.add_child(bag_tray)

	# Scrollable 4-column RPG Inventory Grid (KHO ĐỒ)
	_inv_bag_scroll = ScrollContainer.new()
	_inv_bag_scroll.position = Vector2(68, 344)
	_inv_bag_scroll.size = Vector2(224, 162)
	_inv_bag_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	view.add_child(_inv_bag_scroll)

	_inv_bag_grid = GridContainer.new()
	_inv_bag_grid.columns = 4
	_inv_bag_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_bag_grid.add_theme_constant_override("h_separation", 6)
	_inv_bag_grid.add_theme_constant_override("v_separation", 6)
	_inv_bag_scroll.add_child(_inv_bag_grid)


func _refresh_inventory_list(en_lang: bool) -> void:
	if not _inv_bag_grid:
		return
	for c in _inv_bag_grid.get_children():
		c.queue_free()

	var tier_cols: Array = [Color("#8e869c"), Color("#38d9ff"), Color("#ff7b29"), Color("#ffd84d"), Color("#d966ff")]
	var glow_sizes: Array = [0, 3, 5, 7, 9]
	var total_slots: int = maxi(12, PlayerProfile.inventory_items.size())
	for idx in range(total_slots):
		var cell: Button = Button.new()
		cell.custom_minimum_size = Vector2(50, 50)
		cell.clip_contents = true
		cell.focus_mode = Control.FOCUS_NONE
		var has_item: bool = (idx < PlayerProfile.inventory_items.size())
		var border_col: Color = Color("#3e364d")
		var g_size: int = 0
		var bg_col: Color = Color("#15111e")
		if has_item:
			var it_t: int = clampi(int(PlayerProfile.inventory_items[idx].get("tier", 1)), 1, 5)
			border_col = tier_cols[it_t - 1]
			g_size = int(glow_sizes[it_t - 1])
			if it_t >= 2:
				bg_col = Color("#15111e").lerp(border_col, 0.14)
		var sb: StyleBoxFlat = _make_box_style(bg_col, border_col, 2, 4)
		if g_size > 0:
			sb.shadow_color = Color(border_col.r, border_col.g, border_col.b, 0.55)
			sb.shadow_size = g_size
		var sb_h: StyleBoxFlat = sb.duplicate()
		sb_h.bg_color = bg_col.lightened(0.12)
		sb_h.border_color = border_col.lightened(0.2)
		cell.add_theme_stylebox_override("normal", sb)
		cell.add_theme_stylebox_override("hover", sb_h)
		cell.add_theme_stylebox_override("pressed", sb)
		cell.add_theme_stylebox_override("disabled", sb)
		_inv_bag_grid.add_child(cell)

		if not has_item:
			cell.disabled = true
			continue

		var it: Dictionary = PlayerProfile.inventory_items[idx]
		var iid: String = str(it.get("id", ""))
		var sid: String = str(it.get("slot", "armor"))
		var icls: String = str(it.get("hero_class", "any"))
		var tier: int = clampi(int(it.get("tier", 1)), 1, 5)
		var chk: Dictionary = PlayerProfile.can_equip_item(it)
		var can_eq: bool = bool(chk["ok"])

		var g_path: String = "res://assets/sprites/gear/%s_t%d.png" % [sid, tier]
		if icls != "any":
			g_path = "res://assets/sprites/gear/%s_%s_t%d.png" % [icls, sid, tier]
		var ic: TextureRect = TextureRect.new()
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.set_anchors_preset(Control.PRESET_FULL_RECT)
		ic.offset_left = 4.0
		ic.offset_top = 4.0
		ic.offset_right = -4.0
		ic.offset_bottom = -4.0
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.texture = _load_tex(g_path)
		if not can_eq:
			ic.modulate = Color(0.65, 0.65, 0.72, 0.85)
		elif tier >= 3:
			ic.modulate = Color(1.12, 1.12, 1.12, 1.0)
		cell.add_child(ic)

		cell.pressed.connect(func(): _open_item_detail_modal(it, iid, en_lang))


func _open_item_detail_modal(it: Dictionary, iid: String, en_lang: bool) -> void:
	var slot_vi: Dictionary = {"helmet": "Mũ", "armor": "Áo Giáp", "boots": "Giày", "ring": "Nhẫn", "amulet": "Dây Chuyền"}
	var slot_en: Dictionary = {"helmet": "Helmet", "armor": "Armor", "boots": "Boots", "ring": "Ring", "amulet": "Amulet"}
	var sid: String = str(it.get("slot", "armor"))
	var icls: String = str(it.get("hero_class", "any"))
	var tier: int = clampi(int(it.get("tier", 1)), 1, 5)
	var req_lv: int = int(it.get("req_level", 1))
	var cp_b: int = int(it.get("bonus_cp", tier * 45))
	var chk: Dictionary = PlayerProfile.can_equip_item(it)
	var can_eq: bool = bool(chk["ok"])
	var val: Dictionary = PlayerProfile.get_sell_value(tier)
	var rar: String = PlayerProfile.get_rarity_name(tier, en_lang)
	var sell_str: String = "+%dG" % int(val["gold"])
	if int(val["gems"]) > 0:
		sell_str += " & +%d Gem" % int(val["gems"])
	var sname: String = str(slot_en.get(sid, sid)) if en_lang else str(slot_vi.get(sid, sid))
	var cls_txt: String = ("All" if en_lang else "Mọi hệ") if icls == "any" else str(PlayerProfile.get_class_data(icls)["name"])
	var title: String = "%s T%d (%s)" % [sname.to_upper(), tier, rar]
	var body: String = (
		"Class: %s  |  Req: Lv.%d\nPower: +%d CP  |  Sell: %s\n%s" % [cls_txt, req_lv, cp_b, sell_str, "Ready to equip!" if can_eq else str(chk["reason"])]
		if en_lang else
		"Hệ: %s  |  Yêu cầu: Lv.%d\nLực chiến: +%d CP  |  Bán: %s\n%s" % [cls_txt, req_lv, cp_b, sell_str, "Có thể trang bị ngay!" if can_eq else str(chk["reason"])]
	)
	var sell_label: String = ("SELL (%s)" % sell_str) if en_lang else ("BÁN (%s)" % sell_str)
	var g_path: String = "res://assets/sprites/gear/%s_t%d.png" % [sid, tier]
	if icls != "any":
		g_path = "res://assets/sprites/gear/%s_%s_t%d.png" % [icls, sid, tier]
	var tier_cols: Array = [Color("#b8aec9"), Color("#5ce1ff"), Color("#ff7b3b"), Color("#ffd859"), Color("#d98cff")]
	if can_eq:
		_show_modal_dual(title, body, "EQUIP" if en_lang else "TRANG BỊ", func():
			PlayerProfile.equip_item(iid)
			_refresh_all()
		, sell_label, func():
			PlayerProfile.sell_item(iid)
			_refresh_all()
		)
	else:
		_show_modal(title, body, sell_label, func():
			PlayerProfile.sell_item(iid)
			_refresh_all()
		)
	_set_modal_icon(g_path, tier_cols[tier - 1])


func _on_gear_slot_pressed(slot_id: String) -> void:
	if slot_id == "weapon":
		_switch_tab("ren")
		return
	var en_lang: bool = (PlayerProfile.language == "en")
	var slot_vi: Dictionary = {"helmet": "Mũ", "armor": "Áo Giáp", "boots": "Giày", "ring": "Nhẫn", "amulet": "Dây Chuyền"}
	var slot_en: Dictionary = {"helmet": "Helmet", "armor": "Armor", "boots": "Boots", "ring": "Ring", "amulet": "Amulet"}
	var tier: int = clampi(int(PlayerProfile.equipped_gear.get(slot_id, 0)), 0, 5)
	var sname: String = str(slot_en.get(slot_id, slot_id)) if en_lang else str(slot_vi.get(slot_id, slot_id))
	if tier <= 0:
		var empty_title: String = "%s (%s)" % [sname.to_upper(), "EMPTY" if en_lang else "TRỐNG"]
		var empty_body: String = "No item equipped in this slot.\nTap an item in your bag below to equip." if en_lang else "Ô trang bị đang trống.\nBấm vào món đồ trong túi bên dưới để trang bị."
		_show_modal(empty_title, empty_body, "", Callable(), false)
		return
	var rar: String = PlayerProfile.get_rarity_name(tier, en_lang)
	var cp_b: int = maxi(0, tier - 1) * 45
	var title: String = "%s T%d (%s)" % [sname.to_upper(), tier, rar]
	var body: String = (
		"Equipped • Req Lv.%d\nBonus Power: +%d CP" % [PlayerProfile.req_level_for_tier(tier), cp_b]
		if en_lang else
		"Đang trang bị • Mốc Lv.%d\nLực chiến cộng thêm: +%d CP" % [PlayerProfile.req_level_for_tier(tier), cp_b]
	)
	var g_path: String = "res://assets/sprites/gear/%s_t%d.png" % [slot_id, tier]
	if slot_id == "helmet" or slot_id == "armor" or slot_id == "boots":
		g_path = "res://assets/sprites/gear/%s_%s_t%d.png" % [PlayerProfile.hero_class, slot_id, tier]
	var tier_cols: Array = [Color("#b8aec9"), Color("#5ce1ff"), Color("#ff7b3b"), Color("#ffd859"), Color("#d98cff")]
	_show_modal(title, body, "UNEQUIP" if en_lang else "THÁO ĐỒ", func():
		PlayerProfile.unequip_slot(slot_id)
		_refresh_all()
	)
	_set_modal_icon(g_path, tier_cols[tier - 1])


func _on_rune_slot_pressed(rune_id: String) -> void:
	if not PlayerProfile.owned_runes.has(rune_id):
		return
	var rinfo: Dictionary = PlayerProfile.RUNE_DATA.get(rune_id, {})
	if rinfo.is_empty():
		return
	var fixed_key: String = str(rinfo["key"])
	var now_equipped: bool = false
	if PlayerProfile.equipped_runes.has(fixed_key):
		PlayerProfile.equipped_runes.erase(fixed_key)
	else:
		PlayerProfile.equipped_runes[fixed_key] = rune_id
		now_equipped = true
	PlayerProfile.save_profile()
	PlayerProfile.cloud_upsert_rune(rune_id, now_equipped)
	_refresh_all()


func _build_forge_tab() -> void:
	var view: Control = Control.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view)
	_tab_views["ren"] = view

	var card: TextureRect = TextureRect.new()
	card.texture = _load_tex(UI_DIR + "ui_login_panel.png")
	card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.stretch_mode = TextureRect.STRETCH_SCALE
	card.position = Vector2(14, 66)
	card.size = Vector2(332, 496)
	view.add_child(card)

	_forge_title = _make_section_title(view, Vector2(56, 86), Vector2(248, 36), 12)

	var slot_bg: Panel = Panel.new()
	slot_bg.position = Vector2(106, 134)
	slot_bg.size = Vector2(148, 146)
	slot_bg.add_theme_stylebox_override("panel", _make_tex_panel("ui_info_box_frame.png", 36.0, 36.0, 26.0, 26.0, 12.0, 10.0))
	view.add_child(slot_bg)

	_forge_staff_rect = TextureRect.new()
	_forge_staff_rect.position = Vector2(124, 150)
	_forge_staff_rect.size = Vector2(112, 112)
	_forge_staff_rect.pivot_offset = Vector2(56, 56)
	_forge_staff_rect.rotation_degrees = 32.0
	_forge_staff_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_forge_staff_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.add_child(_forge_staff_rect)

	_forge_level_lbl = Label.new()
	_forge_level_lbl.position = Vector2(24, 294)
	_forge_level_lbl.size = Vector2(312, 28)
	_forge_level_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_forge_level_lbl.add_theme_font_size_override("font_size", 16)
	_forge_level_lbl.add_theme_color_override("font_color", Color("#ffe082"))
	view.add_child(_forge_level_lbl)

	_forge_info_lbl = Label.new()
	_forge_info_lbl.position = Vector2(54, 328)
	_forge_info_lbl.size = Vector2(252, 66)
	_forge_info_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_forge_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_forge_info_lbl.add_theme_font_size_override("font_size", 11)
	_forge_info_lbl.add_theme_color_override("font_color", Color("#e6dff0"))
	view.add_child(_forge_info_lbl)

	_forge_status_lbl = Label.new()
	_forge_status_lbl.position = Vector2(50, 398)
	_forge_status_lbl.size = Vector2(260, 26)
	_forge_status_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_forge_status_lbl.add_theme_font_size_override("font_size", 12)
	_forge_status_lbl.add_theme_color_override("font_color", Color("#7de39f"))
	view.add_child(_forge_status_lbl)

	_forge_btn = _make_tex_btn("ĐẬP ĐỒ", "btn_gold.png", Color("#fff9e6"), 48.0, 12)
	_forge_btn.position = Vector2(60, 434)
	_forge_btn.size = Vector2(240, 48)
	_forge_btn.pressed.connect(_on_enhance_pressed)
	view.add_child(_forge_btn)

	_forge_note_lbl = Label.new()
	_forge_note_lbl.position = Vector2(24, 494)
	_forge_note_lbl.size = Vector2(312, 18)
	_forge_note_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_forge_note_lbl.add_theme_font_size_override("font_size", 9)
	_forge_note_lbl.add_theme_color_override("font_color", Color("#cfc4de"))
	view.add_child(_forge_note_lbl)


func _build_shop_tab() -> void:
	var view: Control = Control.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view)
	_tab_views["shop"] = view

	var card: TextureRect = TextureRect.new()
	card.texture = _load_tex(UI_DIR + "ui_login_panel.png")
	card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.stretch_mode = TextureRect.STRETCH_SCALE
	card.position = Vector2(14, 66)
	card.size = Vector2(332, 496)
	view.add_child(card)

	_shop_title = _make_section_title(view, Vector2(56, 86), Vector2(248, 36), 12)

	_shop_chest_rect = TextureRect.new()
	_shop_chest_rect.position = Vector2(126, 138)
	_shop_chest_rect.size = Vector2(108, 108)
	_shop_chest_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shop_chest_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.add_child(_shop_chest_rect)

	# Chest selector arrows (◀ | ▶)
	var prev_c: Button = Button.new()
	prev_c.text = "◀"
	prev_c.flat = true
	prev_c.position = Vector2(54, 180)
	prev_c.size = Vector2(36, 36)
	prev_c.focus_mode = Control.FOCUS_NONE
	prev_c.add_theme_font_size_override("font_size", 20)
	prev_c.add_theme_color_override("font_color", Color("#ffd859"))
	prev_c.pressed.connect(func(): _cycle_shop_chest(-1))
	view.add_child(prev_c)

	var next_c: Button = Button.new()
	next_c.text = "▶"
	next_c.flat = true
	next_c.position = Vector2(270, 180)
	next_c.size = Vector2(36, 36)
	next_c.focus_mode = Control.FOCUS_NONE
	next_c.add_theme_font_size_override("font_size", 20)
	next_c.add_theme_color_override("font_color", Color("#ffd859"))
	next_c.pressed.connect(func(): _cycle_shop_chest(1))
	view.add_child(next_c)

	_shop_chest_name_lbl = Label.new()
	_shop_chest_name_lbl.position = Vector2(54, 256)
	_shop_chest_name_lbl.size = Vector2(252, 24)
	_shop_chest_name_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_shop_chest_name_lbl.add_theme_font_size_override("font_size", 14)
	_shop_chest_name_lbl.add_theme_color_override("font_color", Color("#ffd859"))
	view.add_child(_shop_chest_name_lbl)

	var odds_box: Panel = Panel.new()
	odds_box.position = Vector2(54, 286)
	odds_box.size = Vector2(252, 54)
	odds_box.add_theme_stylebox_override("panel", _make_tex_panel("ui_stat_tile_frame.png", 10.0, 10.0, 8.0, 8.0, 12.0, 6.0))
	view.add_child(odds_box)

	_shop_chest_odds_lbl = Label.new()
	_shop_chest_odds_lbl.position = Vector2(18, 6)
	_shop_chest_odds_lbl.size = Vector2(216, 42)
	_shop_chest_odds_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shop_chest_odds_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_shop_chest_odds_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_shop_chest_odds_lbl.add_theme_font_size_override("font_size", 10)
	_shop_chest_odds_lbl.add_theme_color_override("font_color", Color("#f2ebf7"))
	odds_box.add_child(_shop_chest_odds_lbl)

	_shop_open_btn = _make_tex_btn("MỞ RƯƠNG (30 GEM)", "btn_gold.png", Color("#fff9e6"), 46.0, 12)
	_shop_open_btn.position = Vector2(64, 354)
	_shop_open_btn.size = Vector2(232, 46)
	_shop_open_btn.pressed.connect(_on_open_selected_chest)
	view.add_child(_shop_open_btn)

	_shop_status_lbl = Label.new()
	_shop_status_lbl.text = ""
	_shop_status_lbl.position = Vector2(54, 412)
	_shop_status_lbl.size = Vector2(252, 44)
	_shop_status_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_shop_status_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_shop_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shop_status_lbl.add_theme_font_size_override("font_size", 11)
	_shop_status_lbl.add_theme_color_override("font_color", Color("#ffd859"))
	view.add_child(_shop_status_lbl)


func _build_bottom_nav() -> void:
	var nav_root: Control = Control.new()
	nav_root.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	nav_root.offset_top = -72.0
	nav_root.offset_bottom = 0.0
	add_child(nav_root)

	var slot_w: float = 72.0
	var wood_tex: Texture2D = _load_tex(UI_DIR + "exact_tab_slot_wood.png")
	for i in range(TAB_KEYS.size()):
		var k: String = str(TAB_KEYS[i])
		var x0: float = float(i) * slot_w

		var slot_rect: TextureRect = TextureRect.new()
		slot_rect.texture = wood_tex
		slot_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slot_rect.stretch_mode = TextureRect.STRETCH_SCALE
		slot_rect.position = Vector2(x0, 0.0)
		slot_rect.size = Vector2(slot_w, 72.0)
		nav_root.add_child(slot_rect)
		_tab_glows[k] = slot_rect

		var ic: TextureButton = TextureButton.new()
		ic.texture_normal = _load_tex(UI_DIR + str(TAB_ICON_FILES[k]))
		ic.ignore_texture_size = true
		ic.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		ic.position = Vector2(x0 + 15.0, 3.0)
		ic.size = Vector2(42.0, 42.0)
		ic.focus_mode = Control.FOCUS_NONE
		ic.pressed.connect(func(): _switch_tab(k))
		nav_root.add_child(ic)
		_tab_icons[k] = ic

		var lbl: Label = Label.new()
		lbl.text = PlayerProfile.tr_text("tab_" + k)
		lbl.position = Vector2(x0, 47.0)
		lbl.size = Vector2(slot_w, 22.0)
		lbl.clip_text = true
		lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color("#fff6d9"))
		lbl.add_theme_color_override("font_outline_color", Color("#000000"))
		lbl.add_theme_constant_override("outline_size", 5)
		nav_root.add_child(lbl)
		_tab_labels[k] = lbl


func _build_info_modal() -> void:
	_info_modal = ColorRect.new()
	_info_modal.visible = false
	_info_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_info_modal.color = Color(0, 0, 0, 0.72)
	add_child(_info_modal)

	var frame: TextureRect = TextureRect.new()
	frame.texture = _load_tex(UI_DIR + "ui_login_panel.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.position = Vector2(28, 162)
	frame.size = Vector2(304, 310)
	_info_modal.add_child(frame)

	_info_title = _make_section_title(_info_modal, Vector2(60, 180), Vector2(240, 30), 11)

	_info_icon_box = Panel.new()
	_info_icon_box.position = Vector2(148, 214)
	_info_icon_box.size = Vector2(64, 64)
	_info_icon_box.visible = false
	_info_icon_box.add_theme_stylebox_override("panel", _make_tex_panel("ui_stat_tile_frame.png", 10.0, 10.0, 8.0, 8.0, 4.0, 4.0))
	_info_modal.add_child(_info_icon_box)

	_info_icon_rect = TextureRect.new()
	_info_icon_rect.position = Vector2(10, 10)
	_info_icon_rect.size = Vector2(44, 44)
	_info_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_info_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_info_icon_box.add_child(_info_icon_rect)

	var body_panel: PanelContainer = PanelContainer.new()
	body_panel.position = Vector2(54, 276)
	body_panel.size = Vector2(252, 62)
	body_panel.add_theme_stylebox_override("panel", _make_tex_panel("ui_info_box_frame.png", 16.0, 16.0, 12.0, 12.0, 18.0, 14.0))
	_info_modal.add_child(body_panel)

	_info_body = Label.new()
	_info_body.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_info_body.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_info_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_body.add_theme_font_size_override("font_size", 10)
	_info_body.add_theme_color_override("font_color", Color("#f2ebf7"))
	body_panel.add_child(_info_body)

	_info_action_btn = _make_tex_btn("NHẬN", "btn_gold.png", Color("#fff9e6"), 36.0, 11)
	_info_action_btn.position = Vector2(74, 342)
	_info_action_btn.size = Vector2(212, 36)
	_info_action_btn.pressed.connect(func():
		if _info_action_cb.is_valid():
			_info_action_cb.call()
		_info_modal.visible = false
	)
	_info_modal.add_child(_info_action_btn)

	_info_second_btn = _make_tex_btn("BÁN", "btn_slate.png", Color("#ffd859"), 34.0, 10)
	_info_second_btn.visible = false
	_info_second_btn.position = Vector2(74, 376)
	_info_second_btn.size = Vector2(212, 34)
	_info_second_btn.pressed.connect(func():
		if _info_second_cb.is_valid():
			_info_second_cb.call()
		_info_modal.visible = false
	)
	_info_modal.add_child(_info_second_btn)

	_info_close_btn = _make_tex_btn("ĐÓNG", "btn_slate.png", Color("#f2ebf7"), 32.0, 10)
	_info_close_btn.position = Vector2(114, 416)
	_info_close_btn.size = Vector2(132, 32)
	_info_close_btn.pressed.connect(func(): _info_modal.visible = false)
	_info_modal.add_child(_info_close_btn)


func _build_settings_modal() -> void:
	_settings_modal = ColorRect.new()
	_settings_modal.visible = false
	_settings_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_settings_modal.color = Color(0, 0, 0, 0.72)
	add_child(_settings_modal)

	var frame: TextureRect = TextureRect.new()
	frame.texture = _load_tex(UI_DIR + "ui_login_panel.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.position = Vector2(28, 148)
	frame.size = Vector2(304, 344)
	_settings_modal.add_child(frame)

	_settings_title = Label.new()
	_settings_title.position = Vector2(46, 184)
	_settings_title.size = Vector2(268, 26)
	_settings_title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_settings_title.add_theme_font_size_override("font_size", 15)
	_settings_title.add_theme_color_override("font_color", Color("#ffd859"))
	_settings_modal.add_child(_settings_title)

	_settings_body = Label.new()
	_settings_body.position = Vector2(58, 218)
	_settings_body.size = Vector2(244, 52)
	_settings_body.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_settings_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_settings_body.add_theme_font_size_override("font_size", 11)
	_settings_body.add_theme_color_override("font_color", Color("#f2ebf7"))
	_settings_modal.add_child(_settings_body)

	_settings_lang_btn = _make_tex_btn("Ngôn ngữ: Tiếng Việt", "btn_purple.png", Color("#fae8ff"), 44.0, 12)
	_settings_lang_btn.position = Vector2(68, 282)
	_settings_lang_btn.size = Vector2(224, 44)
	_settings_lang_btn.pressed.connect(_on_toggle_language)
	_settings_modal.add_child(_settings_lang_btn)

	_settings_logout_btn = _make_tex_btn("ĐĂNG XUẤT", "btn_gold.png", Color("#fff9e6"), 40.0, 12)
	_settings_logout_btn.position = Vector2(68, 336)
	_settings_logout_btn.size = Vector2(224, 40)
	_settings_logout_btn.pressed.connect(func():
		PlayerProfile.open_create_on_start = false
		PlayerProfile.is_guest = true
		PlayerProfile.account_name = ""
		PlayerProfile.hero_name = ""
		PlayerProfile.save_profile()
		get_tree().change_scene_to_file("res://scenes/start_screen.tscn")
	)
	_settings_modal.add_child(_settings_logout_btn)

	_settings_close_btn = _make_tex_btn("ĐÓNG", "btn_slate.png", Color("#f2ebf7"), 36.0, 11)
	_settings_close_btn.position = Vector2(110, 386)
	_settings_close_btn.size = Vector2(140, 36)
	_settings_close_btn.pressed.connect(func(): _settings_modal.visible = false)
	_settings_modal.add_child(_settings_close_btn)


func _build_leaderboard_overlay() -> void:
	_rank_overlay = ColorRect.new()
	_rank_overlay.visible = false
	_rank_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rank_overlay.color = Color(0, 0, 0, 0.72)
	add_child(_rank_overlay)

	var frame: TextureRect = TextureRect.new()
	frame.texture = _load_tex(UI_DIR + "ui_leaderboard_frame.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.position = Vector2(22, 82)
	frame.size = Vector2(316, 476)
	_rank_overlay.add_child(frame)

	_rank_title = Label.new()
	_rank_title.position = Vector2(60, 198)
	_rank_title.size = Vector2(240, 26)
	_rank_title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_rank_title.add_theme_font_size_override("font_size", 14)
	_rank_title.add_theme_color_override("font_color", Color("#ffd859"))
	_rank_title.add_theme_color_override("font_outline_color", Color("#170d06"))
	_rank_title.add_theme_constant_override("outline_size", 3)
	_rank_overlay.add_child(_rank_title)

	_rank_body = VBoxContainer.new()
	_rank_body.position = Vector2(68, 234)
	_rank_body.size = Vector2(224, 196)
	_rank_body.add_theme_constant_override("separation", 8)
	_rank_overlay.add_child(_rank_body)

	_rank_close_btn = _make_tex_btn("ĐÓNG", "btn_purple.png", Color("#fae8ff"), 38.0, 12)
	_rank_close_btn.position = Vector2(106, 444)
	_rank_close_btn.size = Vector2(148, 38)
	_rank_close_btn.pressed.connect(func(): _rank_overlay.visible = false)
	_rank_overlay.add_child(_rank_close_btn)


func _build_wheel_modal() -> void:
	_wheel_modal = ColorRect.new()
	_wheel_modal.visible = false
	_wheel_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_wheel_modal.color = Color(0, 0, 0, 0.78)
	add_child(_wheel_modal)

	var frame: TextureRect = TextureRect.new()
	frame.texture = _load_tex(UI_DIR + "ui_login_panel.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.position = Vector2(22, 92)
	frame.size = Vector2(316, 444)
	_wheel_modal.add_child(frame)

	var wtitle: Label = _make_section_title(_wheel_modal, Vector2(60, 118), Vector2(240, 32), 12)
	wtitle.text = "VÒNG QUAY KIM CƯƠNG"

	_wheel_rect = TextureRect.new()
	_wheel_rect.texture = _load_tex(UI_DIR + "shop_gem_wheel.png")
	_wheel_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_wheel_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_wheel_rect.position = Vector2(78, 164)
	_wheel_rect.size = Vector2(204, 204)
	_wheel_rect.pivot_offset = Vector2(102, 102)
	_wheel_modal.add_child(_wheel_rect)

	var ptr: TextureRect = TextureRect.new()
	ptr.texture = _load_tex(UI_DIR + "shop_wheel_pointer.png")
	ptr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ptr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ptr.position = Vector2(162, 148)
	ptr.size = Vector2(36, 48)
	ptr.z_index = 10
	_wheel_modal.add_child(ptr)

	_wheel_status_lbl = Label.new()
	_wheel_status_lbl.position = Vector2(46, 376)
	_wheel_status_lbl.size = Vector2(268, 34)
	_wheel_status_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_wheel_status_lbl.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_wheel_status_lbl.add_theme_font_size_override("font_size", 11)
	_wheel_status_lbl.add_theme_color_override("font_color", Color("#80f0ff"))
	_wheel_modal.add_child(_wheel_status_lbl)

	_wheel_spin_btn = _make_tex_btn("QUAY NGAY", "btn_gold.png", Color("#fff9e6"), 40.0, 12)
	_wheel_spin_btn.position = Vector2(68, 414)
	_wheel_spin_btn.size = Vector2(224, 40)
	_wheel_spin_btn.pressed.connect(_start_wheel_spin)
	_wheel_modal.add_child(_wheel_spin_btn)

	_wheel_close_btn = _make_tex_btn("ĐÓNG", "btn_slate.png", Color("#f2ebf7"), 34.0, 11)
	_wheel_close_btn.position = Vector2(110, 460)
	_wheel_close_btn.size = Vector2(140, 34)
	_wheel_close_btn.pressed.connect(func():
		if not _wheel_spinning:
			_wheel_modal.visible = false
	)
	_wheel_modal.add_child(_wheel_close_btn)


func _switch_tab(tab_key: String) -> void:
	_current_tab = tab_key
	for k in _tab_views.keys():
		var v: Control = _tab_views[k]
		v.visible = (str(k) == tab_key)
	var wood_tex: Texture2D = _load_tex(UI_DIR + "exact_tab_slot_wood.png")
	var gold_tex: Texture2D = _load_tex(UI_DIR + "exact_tab_slot_gold.png")
	for k in _tab_glows.keys():
		var slot_rect: TextureRect = _tab_glows[k]
		var active: bool = (str(k) == tab_key)
		slot_rect.texture = gold_tex if active else wood_tex
		if _tab_icons.has(k):
			var ic_btn: TextureButton = _tab_icons[k]
			ic_btn.position.y = 0.0 if active else 3.0
		var l: Label = _tab_labels[k]
		l.add_theme_color_override("font_color", Color("#fff6d9"))
		l.add_theme_color_override("font_outline_color", Color("#000000"))
		l.add_theme_constant_override("outline_size", 5)
	_refresh_all()


func _weapon_prefix() -> String:
	return PlayerProfile.get_weapon_prefix()


func _tier_for_level(lv: int) -> int:
	if lv >= 13:
		return 5
	elif lv >= 10:
		return 4
	elif lv >= 7:
		return 3
	elif lv >= 4:
		return 2
	return 1


func _success_rate_for_level(lv: int) -> int:
	var rates: Array = [100, 100, 100, 85, 75, 65, 55, 45, 38, 32, 26, 22, 18, 14, 10]
	if lv >= 0 and lv < rates.size():
		return int(rates[lv])
	return 10


func _cost_for_level(lv: int) -> int:
	return 50 + lv * 60


func _change_biome(dir: int) -> void:
	var max_ch: int = clampi(PlayerProfile.unlocked_chapter, 0, 4)
	if max_ch <= 0:
		PlayerProfile.selected_biome = 0
		_refresh_all()
		return
	PlayerProfile.selected_biome = posmod(PlayerProfile.selected_biome + dir, max_ch + 1)
	PlayerProfile.save_profile()
	_refresh_all()


func _on_toggle_language() -> void:
	PlayerProfile.toggle_language()
	_refresh_all()
	_refresh_settings_text()


func _refresh_settings_text() -> void:
	var acc: String = PlayerProfile.account_name if not PlayerProfile.account_name.is_empty() else ("Guest" if PlayerProfile.language == "en" else "Khách")
	var st_str: String = "Online Supabase" if not PlayerProfile.is_guest else ("Guest (Offline)" if PlayerProfile.language == "en" else "Khách (Offline)")
	_settings_title.text = PlayerProfile.tr_text("settings_title")
	_settings_body.text = "%s\n%s" % [acc, st_str]
	_settings_lang_btn.text = PlayerProfile.tr_text("lang_btn")
	_settings_logout_btn.text = PlayerProfile.tr_text("logout_btn")
	_settings_close_btn.text = PlayerProfile.tr_text("close_btn")


func _refresh_all() -> void:
	var cls_id: String = PlayerProfile.hero_class
	var cd: Dictionary = PlayerProfile.get_class_data(cls_id)
	var cp: int = PlayerProfile.get_combat_power()
	var tier: int = _tier_for_level(PlayerProfile.weapon_level)
	PlayerProfile.weapon_tier = tier

	# Localized labels
	for rk in _rail_labels.keys():
		var rlbl: Label = _rail_labels[rk]
		rlbl.text = PlayerProfile.tr_text(str(rk))
	for tk in _tab_labels.keys():
		var tlbl: Label = _tab_labels[tk]
		tlbl.text = PlayerProfile.tr_text("tab_" + str(tk))

	var battle_btn_file: String = "exact_battle_btn_en.png" if PlayerProfile.language == "en" else "exact_battle_btn_vi.png"
	_play_btn.texture_normal = _load_tex(UI_DIR + battle_btn_file)
	_stage_lbl.text = PlayerProfile.tr_text("biome_%d" % posmod(PlayerProfile.selected_biome, 5))
	_hero_tab_title.text = PlayerProfile.tr_text("hero_title")
	_inv_title.text = PlayerProfile.tr_text("bag_title")
	_forge_title.text = PlayerProfile.tr_text("forge_title")
	_forge_note_lbl.text = PlayerProfile.tr_text("forge_note")
	_shop_title.text = PlayerProfile.tr_text("shop_title")
	_refresh_shop_chest_ui()
	_info_close_btn.text = PlayerProfile.tr_text("close_btn")
	_rank_title.text = PlayerProfile.tr_text("top_rank")
	_rank_close_btn.text = PlayerProfile.tr_text("close_btn")

	_emblem_rect.texture = _load_tex(UI_DIR + ("emblem_%s.png" % cls_id))
	_hero_title_lbl.text = "%s" % PlayerProfile.hero_name
	_hero_cp_lbl.text = "CP %d" % cp
	_gold_lbl.text = str(PlayerProfile.total_gold)
	_gem_lbl.text = str(PlayerProfile.gems)
	if _home_plus_lbl:
		_home_plus_lbl.text = "+%d" % PlayerProfile.weapon_level
		_home_plus_lbl.visible = (PlayerProfile.weapon_level > 0)

	_dot_quest.visible = not PlayerProfile.quest_claimed
	_dot_checkin.visible = not PlayerProfile.checkin_claimed
	_dot_afk.visible = not PlayerProfile.afk_claimed

	var sf: SpriteFrames = SpriteFrames.new()
	var t_idle: String = "res://assets/sprites/heroes/%s_t%d_idle.png" % [cls_id, tier]
	var t_atk: String = "res://assets/sprites/heroes/%s_t%d_attack.png" % [cls_id, tier]
	var has_baked_weapon: bool = ResourceLoader.exists(t_idle)
	if has_baked_weapon:
		SpriteHelper.add_strip_anim(sf, "idle", t_idle, 72, 7.5, true)
		SpriteHelper.add_strip_anim(sf, "attack", t_atk, 72, 13.0, false)
	else:
		SpriteHelper.add_strip_anim(sf, "idle", "res://assets/sprites/heroes/%s_idle.png" % cls_id, 64, 7.5, true)
		SpriteHelper.add_strip_anim(sf, "attack", "res://assets/sprites/heroes/%s_attack.png" % cls_id, 64, 13.0, false)
	if _home_hero_sprite:
		_home_hero_sprite.sprite_frames = sf
		if sf.has_animation("idle") and sf.get_frame_count("idle") > 0:
			_home_hero_sprite.play("idle")
	if _hero_tab_sprite:
		_hero_tab_sprite.sprite_frames = sf
		if sf.has_animation("idle") and sf.get_frame_count("idle") > 0:
			_hero_tab_sprite.play("idle")

	var w_prefix: String = _weapon_prefix()
	var weapon_tex: Texture2D = _load_tex("res://assets/sprites/weapons/%s_t%d.png" % [w_prefix, tier])
	_home_weapon_sprite.visible = not has_baked_weapon
	_home_weapon_sprite.texture = weapon_tex

	# Update Pixel Aura under hero feet (Tier 2 Frost, Tier 3 Fire, Tier 4-5 Holy)
	var aura_tier: int = PlayerProfile.get_aura_tier()
	if _home_aura_sprite:
		if aura_tier >= 2:
			var aura_path: String = "res://assets/sprites/vfx/aura_t2_frost.png"
			if aura_tier == 3:
				aura_path = "res://assets/sprites/vfx/aura_t3_fire.png"
			elif aura_tier >= 4:
				aura_path = "res://assets/sprites/vfx/aura_t4_holy.png"
			var asf: SpriteFrames = SpriteFrames.new()
			SpriteHelper.add_strip_anim(asf, "loop", aura_path, 64, 8.0, true)
			_home_aura_sprite.sprite_frames = asf
			if asf.has_animation("loop") and asf.get_frame_count("loop") > 0:
				_home_aura_sprite.play("loop")
				_home_aura_sprite.visible = true
			else:
				_home_aura_sprite.visible = false
		else:
			_home_aura_sprite.visible = false

	# Update 6-slot equipment icons & labels
	var en_lang: bool = (PlayerProfile.language == "en")
	if _inv_hero_sprite and _home_hero_sprite and _home_hero_sprite.sprite_frames != null:
		_inv_hero_sprite.sprite_frames = _home_hero_sprite.sprite_frames
		if _inv_hero_sprite.sprite_frames.has_animation("idle"):
			_inv_hero_sprite.play("idle")

	var eq_tier_cols: Array = [Color("#181520"), Color("#163447"), Color("#3f2014"), Color("#423512"), Color("#361747")]
	if _inv_gear_icons.has("weapon"):
		var w_ic: TextureRect = _inv_gear_icons["weapon"]
		w_ic.texture = weapon_tex
		w_ic.modulate = Color(1.12, 1.12, 1.12, 1.0) if tier >= 3 else Color(1, 1, 1, 1)
		if _inv_gear_bgs.has("weapon"):
			var w_bg: ColorRect = _inv_gear_bgs["weapon"]
			w_bg.color = eq_tier_cols[clampi(tier - 1, 0, 4)]
		var w_lb: Label = _inv_gear_lbls["weapon"]
		w_lb.text = ""
	for sid in ["helmet", "armor", "boots", "ring", "amulet"]:
		var gt: int = clampi(int(PlayerProfile.equipped_gear.get(sid, 0)), 0, 5)
		if _inv_gear_icons.has(sid):
			var g_ic: TextureRect = _inv_gear_icons[sid]
			var g_lb: Label = _inv_gear_lbls[sid]
			g_lb.text = ""
			if gt <= 0:
				if _inv_gear_bgs.has(sid):
					var c_bg: ColorRect = _inv_gear_bgs[sid]
					c_bg.visible = false
				g_ic.texture = null
			else:
				if _inv_gear_bgs.has(sid):
					var c_bg: ColorRect = _inv_gear_bgs[sid]
					c_bg.visible = true
					c_bg.color = eq_tier_cols[clampi(gt - 1, 0, 4)]
				var g_path: String = "res://assets/sprites/gear/%s_t%d.png" % [sid, gt]
				if sid == "helmet" or sid == "armor" or sid == "boots":
					g_path = "res://assets/sprites/gear/%s_%s_t%d.png" % [cls_id, sid, gt]
				g_ic.texture = _load_tex(g_path)
				g_ic.modulate = Color(1.12, 1.12, 1.12, 1.0) if gt >= 3 else Color(1, 1, 1, 1)

	# Update 5 compact Rune slots beneath equipped gear (empty until discovered)
	for rid in PlayerProfile.RUNE_ORDER:
		var rid_s: String = str(rid)
		var owned: bool = PlayerProfile.owned_runes.has(rid_s)
		var rbtn: Button = _inv_rune_btns[rid_s]
		var r_ic: TextureRect = _inv_rune_icons[rid_s]
		var rinfo: Dictionary = PlayerProfile.RUNE_DATA.get(rid_s, PlayerProfile.RUNE_DATA["fire"])
		var fixed_key: String = str(rinfo["key"])
		var equipped: bool = owned and PlayerProfile.equipped_runes.has(fixed_key)
		rbtn.disabled = not owned
		r_ic.visible = owned
		var empty_r: StyleBoxEmpty = StyleBoxEmpty.new()
		rbtn.add_theme_stylebox_override("normal", empty_r)
		rbtn.add_theme_stylebox_override("hover", empty_r)
		rbtn.add_theme_stylebox_override("pressed", empty_r)
		rbtn.add_theme_stylebox_override("disabled", empty_r)
		if owned:
			r_ic.texture = _load_tex("res://assets/sprites/runes/rune_%s.png" % rid_s)
			r_ic.modulate = Color(1.0, 1.0, 1.0, 1.0) if equipped else Color(0.75, 0.75, 0.75, 0.85)

	_hero_name_lbl.text = "%s • Lv.%d (%s)" % [PlayerProfile.hero_name, PlayerProfile.hero_level, str(cd["name"])]
	_hero_cp_val_lbl.text = ("CP %d" % cp) if en_lang else ("Lực chiến: %d" % cp)
	_refresh_inventory_list(en_lang)
	if en_lang:
		_hero_stat_wpn_lbl.text = "Weapon: +%d (T%d)" % [PlayerProfile.weapon_level, tier]
		_hero_stat_hp_lbl.text = "HP: %d" % int(cd["hp"])
		_hero_stat_wave_lbl.text = "Best: Wave %d" % PlayerProfile.best_wave
		_hero_stat_combo_lbl.text = "Max Combo: x%d" % PlayerProfile.max_combo
		_hero_passive_title_lbl.text = "CLASS PASSIVE"
		_hero_passive_body_lbl.text = str(cd["passive"])
	else:
		_hero_stat_wpn_lbl.text = "Vũ khí: +%d (B%d)" % [PlayerProfile.weapon_level, tier]
		_hero_stat_hp_lbl.text = "Sinh lực: %d HP" % int(cd["hp"])
		_hero_stat_wave_lbl.text = "Kỷ lục: Wave %d" % PlayerProfile.best_wave
		_hero_stat_combo_lbl.text = "Combo: x%d" % PlayerProfile.max_combo
		_hero_passive_title_lbl.text = "NỘI TẠI HỆ"
		_hero_passive_body_lbl.text = str(cd["passive"])

	_forge_staff_rect.texture = weapon_tex
	if _forge_enhance_vfx:
		var wlv: int = PlayerProfile.weapon_level
		var enh_path: String = ""
		if wlv >= 13:
			enh_path = "res://assets/sprites/vfx/vfx_enhance_p13.png"
		elif wlv >= 10:
			enh_path = "res://assets/sprites/vfx/vfx_enhance_p10.png"
		elif wlv >= 7:
			enh_path = "res://assets/sprites/vfx/vfx_enhance_p7.png"
		elif wlv >= 4:
			enh_path = "res://assets/sprites/vfx/vfx_enhance_p4.png"
		if not enh_path.is_empty() and ResourceLoader.exists(enh_path):
			var esf: SpriteFrames = SpriteFrames.new()
			SpriteHelper.add_strip_anim(esf, "loop", enh_path, 48, 8.0, true)
			_forge_enhance_vfx.sprite_frames = esf
			if esf.has_animation("loop") and esf.get_frame_count("loop") > 0:
				_forge_enhance_vfx.play("loop")
				_forge_enhance_vfx.visible = true
			else:
				_forge_enhance_vfx.visible = false
		else:
			_forge_enhance_vfx.visible = false
	_forge_level_lbl.text = "+%d  (Tier %d/5)" % [PlayerProfile.weapon_level, tier]
	if PlayerProfile.weapon_level >= 15:
		_forge_info_lbl.text = "MAX (+15)!"
		_forge_btn.disabled = true
		_forge_btn.text = PlayerProfile.tr_text("forge_max")
	else:
		var lv: int = PlayerProfile.weapon_level
		var rate: int = _success_rate_for_level(lv)
		var cost: int = _cost_for_level(lv)
		if PlayerProfile.language == "en":
			var pen_en: String = "Safe (No downgrade)" if lv <= 5 else "Fail: -1 Level"
			_forge_info_lbl.text = "Success: %d%%\n%s\nCost: %dG (Have: %dG)" % [rate, pen_en, cost, PlayerProfile.total_gold]
			_forge_btn.text = "UPGRADE +%d (%dG)" % [lv + 1, cost]
		else:
			var pen_vi: String = "An toàn (không tụt)" if lv <= 5 else "Thất bại: -1 cấp"
			_forge_info_lbl.text = "Tỷ lệ thành công: %d%%\n%s\nChi phí: %dG (Có: %dG)" % [rate, pen_vi, cost, PlayerProfile.total_gold]
			_forge_btn.text = "ĐẬP LÊN +%d (%dG)" % [lv + 1, cost]
		_forge_btn.disabled = false


func _on_enhance_pressed() -> void:
	var lv: int = PlayerProfile.weapon_level
	if lv >= 15:
		return
	var cost: int = _cost_for_level(lv)
	if PlayerProfile.total_gold < cost:
		_forge_status_lbl.text = "Not enough Gold!" if PlayerProfile.language == "en" else "Không đủ Vàng!"
		_forge_status_lbl.add_theme_color_override("font_color", Color("#ff8a80"))
		return

	PlayerProfile.total_gold -= cost
	var rate: int = _success_rate_for_level(lv)
	var roll: int = randi_range(1, 100)
	_forge_shake = 8.0

	if roll <= rate:
		PlayerProfile.weapon_level += 1
		PlayerProfile.weapon_tier = _tier_for_level(PlayerProfile.weapon_level)
		_forge_status_lbl.text = "★ SUCCESS! +%d ★" % PlayerProfile.weapon_level if PlayerProfile.language == "en" else "★ THÀNH CÔNG! Lên +%d ★" % PlayerProfile.weapon_level
		_forge_status_lbl.add_theme_color_override("font_color", Color("#7de39f"))
	else:
		if lv > 5:
			PlayerProfile.weapon_level -= 1
			PlayerProfile.weapon_tier = _tier_for_level(PlayerProfile.weapon_level)
			_forge_status_lbl.text = "Failed... +%d" % PlayerProfile.weapon_level if PlayerProfile.language == "en" else "Thất bại... Tụt +%d" % PlayerProfile.weapon_level
		else:
			_forge_status_lbl.text = "Failed (Safe +%d)" % lv if PlayerProfile.language == "en" else "Thất bại! (Giữ +%d)" % lv
		_forge_status_lbl.add_theme_color_override("font_color", Color("#ff8a80"))

	PlayerProfile.save_profile()
	PlayerProfile.sync_to_cloud()
	_refresh_all()


func _cycle_shop_chest(dir: int) -> void:
	_shop_chest_idx = posmod(_shop_chest_idx + dir, 3)
	_refresh_shop_chest_ui()


func _refresh_shop_chest_ui() -> void:
	var en: bool = (PlayerProfile.language == "en")
	var chests: Array = [
		{"id": "common", "cost": 30, "vi": "RƯƠNG THƯỜNG", "en": "COMMON CHEST", "odds_vi": "55% T1 • 35% T2 • 10% T3", "odds_en": "55% T1 • 35% T2 • 10% T3", "col": Color("#b8d4ff"), "tint": Color(0.85, 0.92, 1.0, 1.0)},
		{"id": "epic", "cost": 80, "vi": "RƯƠNG SỬ THI", "en": "EPIC CHEST", "odds_vi": "45% T2 • 40% T3 • 15% T4", "odds_en": "45% T2 • 40% T3 • 15% T4", "col": Color("#d98cff"), "tint": Color(1.0, 0.88, 1.12, 1.0)},
		{"id": "mythic", "cost": 180, "vi": "RƯƠNG THẦN THOẠI", "en": "MYTHIC CHEST", "odds_vi": "35% T3 • 45% T4 • 20% T5", "odds_en": "35% T3 • 45% T4 • 20% T5", "col": Color("#ffd859"), "tint": Color(1.18, 1.06, 0.72, 1.0)}
	]
	var c: Dictionary = chests[_shop_chest_idx]
	if _shop_chest_name_lbl:
		_shop_chest_name_lbl.text = str(c["en"]) if en else str(c["vi"])
		_shop_chest_name_lbl.add_theme_color_override("font_color", c["col"])
	if _shop_chest_odds_lbl:
		_shop_chest_odds_lbl.text = str(c["odds_en"]) if en else str(c["odds_vi"])
	if _shop_open_btn:
		var cost: int = int(c["cost"])
		_shop_open_btn.text = ("OPEN CHEST (%d GEM)" % cost) if en else ("MỞ RƯƠNG (%d GEM)" % cost)
	if _shop_chest_rect:
		_shop_chest_rect.texture = _load_tex(UI_DIR + ("chest_%s.png" % str(c["id"])))


func _on_open_selected_chest() -> void:
	var ids: Array = ["common", "epic", "mythic"]
	var costs: Array = [30, 80, 180]
	_on_gacha_pull(str(ids[_shop_chest_idx]), int(costs[_shop_chest_idx]))


func _on_gacha_pull(chest_type: String, cost: int) -> void:
	var en: bool = (PlayerProfile.language == "en")
	if PlayerProfile.gems < cost:
		var left: int = PlayerProfile.get_remaining_ad_spins()
		if left > 0:
			var t_str: String = "NOT ENOUGH GEMS!" if en else "KHÔNG ĐỦ KIM CƯƠNG!"
			var b_str: String = (
				"Need %d Gems (Have: %d).\nWatch an ad to spin the Gem Wheel!\n(%d/3 free spins left today)" % [cost, PlayerProfile.gems, left]
				if en else
				"Cần %d Kim Cương (Hiện có: %d).\nXem quảng cáo để quay Vòng Quay Gem!\n(Còn %d/3 lượt miễn phí hôm nay)" % [cost, PlayerProfile.gems, left]
			)
			_show_modal(t_str, b_str, "SPIN GEM WHEEL" if en else "NHẬN GEM (VÒNG QUAY)", _on_spin_gem_wheel)
		else:
			_show_modal(
				"NOT ENOUGH GEMS!" if en else "KHÔNG ĐỦ KIM CƯƠNG!",
				"Daily free Gem spins used (3/3).\nCome back tomorrow!" if en else "Bạn đã dùng hết 3/3 lượt quay Gem hôm nay.\nQuay lại vào ngày mai nhé!",
				"", Callable(), false
			)
		return
	PlayerProfile.gems -= cost
	if _shop_chest_rect:
		var tw: Tween = create_tween()
		tw.tween_property(_shop_chest_rect, "scale", Vector2(1.16, 1.16), 0.08)
		tw.tween_property(_shop_chest_rect, "scale", Vector2(1.0, 1.0), 0.14)

	var item: Dictionary = PlayerProfile.generate_gear_for_chest(chest_type)
	PlayerProfile.inventory_items.append(item)
	PlayerProfile.cloud_add_item(item)
	var slot_vi: Dictionary = {"helmet": "Mũ", "armor": "Áo", "boots": "Giày", "ring": "Nhẫn", "amulet": "Dây"}
	var icls: String = str(item.get("hero_class", "any"))
	var cls_txt: String = "Mọi hệ" if icls == "any" else str(PlayerProfile.get_class_data(icls)["name"])
	var sname: String = str(slot_vi.get(str(item["slot"]), "Đồ"))
	var tier: int = int(item["tier"])
	var rar: String = PlayerProfile.get_rarity_name(tier, en)
	var tier_cols: Array = [Color("#e6e0f0"), Color("#5ce1ff"), Color("#ff7b3b"), Color("#ffd859"), Color("#d98cff")]
	_shop_status_lbl.text = "★ %s T%d (%s)\n%s • Lv.%d ★" % [sname, tier, rar, cls_txt, int(item["req_level"])]
	_shop_status_lbl.add_theme_color_override("font_color", tier_cols[clampi(tier - 1, 0, 4)])
	PlayerProfile.save_profile()
	PlayerProfile.sync_to_cloud()
	_refresh_all()


func _on_spin_gem_wheel() -> void:
	if not _wheel_modal:
		return
	var left: int = PlayerProfile.get_remaining_ad_spins()
	var en: bool = (PlayerProfile.language == "en")
	_wheel_status_lbl.text = ("Spins left today: %d/3" % left) if en else ("Lượt quay miễn phí hôm nay: %d/3" % left)
	_wheel_status_lbl.add_theme_color_override("font_color", Color("#80f0ff"))
	_wheel_spin_btn.disabled = (left <= 0)
	_wheel_spin_btn.text = ("SPIN NOW (%d/3)" % left) if en else ("QUAY NGAY (%d/3)" % left)
	_wheel_modal.visible = true


func _start_wheel_spin() -> void:
	if _wheel_spinning:
		return
	if not PlayerProfile.consume_ad_spin():
		return
	_wheel_spinning = true
	_wheel_spin_btn.disabled = true
	_wheel_close_btn.disabled = true

	# Clockwise wedge order on new full shop_gem_wheel.png: [25, 15, 40, 20, 60, 30, 100, 10]
	# Strictly decreasing probabilities (sum = 1000):
	# 10(34%), 15(26%), 20(18%), 25(12%), 30(5%), 40(3%), 60(1.5%), 100(0.5%)
	var roll: int = randi_range(1, 1000)
	var reward: int = 10
	var wedge_idx: int = 7
	if roll <= 340:
		reward = 10; wedge_idx = 7
	elif roll <= 600:
		reward = 15; wedge_idx = 1
	elif roll <= 780:
		reward = 20; wedge_idx = 3
	elif roll <= 900:
		reward = 25; wedge_idx = 0
	elif roll <= 950:
		reward = 30; wedge_idx = 5
	elif roll <= 980:
		reward = 40; wedge_idx = 2
	elif roll <= 995:
		reward = 60; wedge_idx = 4
	else:
		reward = 100; wedge_idx = 6

	var target_mod: float = fposmod(360.0 - (float(wedge_idx) * 45.0 + 22.5), 360.0)
	var cur_rot: float = fposmod(_wheel_rect.rotation_degrees, 360.0)
	_wheel_rect.rotation_degrees = cur_rot
	var end_rot: float = 5.0 * 360.0 + target_mod

	var en: bool = (PlayerProfile.language == "en")
	_wheel_status_lbl.text = "Spinning..." if en else "Đang quay..."
	_wheel_status_lbl.add_theme_color_override("font_color", Color("#ffd859"))

	var tw: Tween = create_tween()
	tw.set_trans(Tween.TRANS_QUART)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(_wheel_rect, "rotation_degrees", end_rot, 3.2)
	tw.tween_callback(func():
		_wheel_spinning = false
		_wheel_close_btn.disabled = false
		PlayerProfile.gems += reward
		PlayerProfile.save_profile()
		PlayerProfile.sync_to_cloud()
		var left: int = PlayerProfile.get_remaining_ad_spins()
		_wheel_spin_btn.disabled = (left <= 0)
		_wheel_spin_btn.text = ("SPIN NOW (%d/3)" % left) if en else ("QUAY NGAY (%d/3)" % left)
		_wheel_status_lbl.text = ("★ WON +%d GEMS! ★" % reward) if en else ("★ CHÚC MỪNG! +%d KIM CƯƠNG! ★" % reward)
		_wheel_status_lbl.add_theme_color_override("font_color", Color("#7de39f"))
		_shop_status_lbl.text = ("★ +%d GEMS! ★" % reward) if en else ("★ VÒNG QUAY: +%d KIM CƯƠNG! ★" % reward)
		_refresh_all()
	)


func _set_modal_icon(tex_path: String, border_col: Color) -> void:
	if _info_icon_box and _info_icon_rect:
		_info_icon_rect.texture = _load_tex(tex_path)
		_info_icon_box.add_theme_stylebox_override("panel", _make_box_style(Color("#151020"), border_col, 2, 6))
		_info_icon_box.visible = true


func _show_modal(title: String, body: String, action_txt: String, cb: Callable, show_action: bool = true) -> void:
	_info_title.text = title
	_info_body.text = body
	_info_action_btn.visible = show_action
	_info_action_btn.text = action_txt
	_info_action_cb = cb
	if _info_second_btn:
		_info_second_btn.visible = false
	if _info_icon_box:
		_info_icon_box.visible = false
	_info_modal.visible = true


func _show_modal_dual(title: String, body: String, a1_txt: String, cb1: Callable, a2_txt: String, cb2: Callable) -> void:
	_info_title.text = title
	_info_body.text = body
	_info_action_btn.visible = true
	_info_action_btn.text = a1_txt
	_info_action_cb = cb1
	_info_second_btn.visible = true
	_info_second_btn.text = a2_txt
	_info_second_cb = cb2
	if _info_icon_box:
		_info_icon_box.visible = false
	_info_modal.visible = true


func _open_quest_modal() -> void:
	var en: bool = (PlayerProfile.language == "en")
	if PlayerProfile.quest_claimed:
		_show_modal("DAILY QUEST" if en else "NHIỆM VỤ NGÀY", "Already claimed today!" if en else "Bạn đã nhận thưởng hôm nay!", "", Callable(), false)
	else:
		_show_modal("DAILY QUEST" if en else "NHIỆM VỤ NGÀY", "Type 50 words & clear Wave 1\nReward: +100G & +30 Gems" if en else "Gõ 50 từ & vượt Wave 1\nThưởng: +100G & +30 Kim Cương", PlayerProfile.tr_text("claim_btn"), func():
			PlayerProfile.quest_claimed = true
			PlayerProfile.total_gold += 100
			PlayerProfile.gems += 30
			PlayerProfile.save_profile()
			PlayerProfile.sync_to_cloud()
			_refresh_all()
		)


func _open_checkin_modal() -> void:
	var en: bool = (PlayerProfile.language == "en")
	if PlayerProfile.checkin_claimed:
		_show_modal("7-DAY CHECK-IN" if en else "ĐIỂM DANH", "Already claimed today!" if en else "Đã điểm danh hôm nay!", "", Callable(), false)
	else:
		_show_modal("7-DAY CHECK-IN" if en else "ĐIỂM DANH", "Day 1 Reward:\n+150 Gold & +50 Gems" if en else "Quà Ngày 1:\n+150 Vàng & +50 Kim Cương", PlayerProfile.tr_text("claim_btn"), func():
			PlayerProfile.checkin_claimed = true
			PlayerProfile.total_gold += 150
			PlayerProfile.gems += 50
			PlayerProfile.save_profile()
			PlayerProfile.sync_to_cloud()
			_refresh_all()
		)


func _open_afk_modal() -> void:
	var en: bool = (PlayerProfile.language == "en")
	if PlayerProfile.afk_claimed:
		_show_modal("AFK CHEST" if en else "QUÀ AFK", "Chest is refilling..." if en else "Rương đang tích trữ vàng mới...", "", Callable(), false)
	else:
		_show_modal("AFK CHEST" if en else "QUÀ AFK", "Offline Loot Ready:\n+80 Gold!" if en else "Thu hoạch khi vắng mặt:\n+80 Vàng!", PlayerProfile.tr_text("claim_btn"), func():
			PlayerProfile.afk_claimed = true
			PlayerProfile.total_gold += 80
			PlayerProfile.save_profile()
			PlayerProfile.sync_to_cloud()
			_refresh_all()
		)


func _open_mail_modal() -> void:
	var en: bool = (PlayerProfile.language == "en")
	_show_modal("MAILBOX" if en else "HỘP THƯ", "Welcome to Fantasy Typing!\nNo new mails." if en else "Chào mừng tới Fantasy Typing!\nChưa có thư mới.", "", Callable(), false)


func _open_pvp_modal() -> void:
	var en: bool = (PlayerProfile.language == "en")
	_show_modal("PvP ARENA 1v1" if en else "ĐẤU TRƯỜNG PvP", "Season 1 coming soon!" if en else "Mùa giải 1 sắp mở!", PlayerProfile.tr_text("battle"), func():
		get_tree().change_scene_to_file("res://scenes/main.tscn")
	)


func _open_settings_modal() -> void:
	_refresh_settings_text()
	_settings_modal.visible = true


func _open_leaderboard() -> void:
	_rank_overlay.visible = true
	for c in _rank_body.get_children():
		c.queue_free()
	var loading: Label = Label.new()
	loading.text = "Loading..." if PlayerProfile.language == "en" else "Đang tải từ Supabase..."
	loading.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	loading.add_theme_font_size_override("font_size", 12)
	loading.add_theme_color_override("font_color", Color("#a8e6ff"))
	_rank_body.add_child(loading)

	PlayerProfile.fetch_leaderboard(func(ok: bool, rows: Array):
		for c in _rank_body.get_children():
			c.queue_free()
		if not ok:
			var err_l: Label = Label.new()
			err_l.text = "Failed to load." if PlayerProfile.language == "en" else "Không tải được bảng xếp hạng."
			err_l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
			err_l.add_theme_color_override("font_color", Color("#ff8a80"))
			_rank_body.add_child(err_l)
			return
		if rows.is_empty():
			var empty_l: Label = Label.new()
			empty_l.text = "No records yet!" if PlayerProfile.language == "en" else "Chưa có ai lên bảng!"
			empty_l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
			empty_l.add_theme_color_override("font_color", Color("#cfc4de"))
			_rank_body.add_child(empty_l)
			return
		for i in range(rows.size()):
			var r: Dictionary = rows[i]
			var cd: Dictionary = PlayerProfile.get_class_data(str(r.get("hero_class", "mage")))
			var line: Label = Label.new()
			line.text = "#%d  %s (%s) • W%d x%d" % [
				i + 1,
				str(r.get("hero_name", "???")),
				str(cd["name"]),
				int(r.get("best_wave", 0)),
				int(r.get("max_combo", 0))
			]
			line.add_theme_font_size_override("font_size", 11)
			line.add_theme_color_override("font_color", Color("#ffd859") if i == 0 else Color("#f2ebf7"))
			_rank_body.add_child(line)
	)
