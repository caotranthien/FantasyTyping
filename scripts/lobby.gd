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
var _home_hero_sprite: AnimatedSprite2D
var _home_weapon_sprite: Sprite2D
var _home_pet_sprite: AnimatedSprite2D
var _home_plus_lbl: Label
var _stage_lbl: Label
var _play_btn: Button

# Hero Tab
var _hero_tab_title: Label
var _hero_tab_sprite: AnimatedSprite2D
var _hero_stats_lbl: Label
var _hero_change_btn: Button

# Inventory Tab
var _inv_title: Label
var _inv_weapon_rect: TextureRect
var _inv_weapon_lbl: Label
var _inv_forge_btn: Button

# Forge Tab
var _forge_title: Label
var _forge_staff_rect: TextureRect
var _forge_level_lbl: Label
var _forge_info_lbl: Label
var _forge_status_lbl: Label
var _forge_btn: Button
var _forge_note_lbl: Label
var _forge_shake: float = 0.0

# Shop Tab
var _shop_title: Label
var _gacha_chest_sprite: AnimatedSprite2D
var _shop_pull_btn: Button
var _shop_ex_lbl: Label
var _shop_ex_btn: Button
var _shop_status_lbl: Label

# Modals
var _info_modal: ColorRect
var _info_title: Label
var _info_body: Label
var _info_action_btn: Button
var _info_close_btn: Button
var _info_action_cb: Callable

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
		_forge_staff_rect.position.x = 140.0 + sin(_time * 75.0) * _forge_shake
	elif _forge_staff_rect:
		_forge_staff_rect.position.x = 140.0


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
	_hero_title_lbl.position = Vector2(86, 13)
	_hero_title_lbl.size = Vector2(56, 16)
	_hero_title_lbl.clip_text = true
	_hero_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hero_title_lbl.add_theme_font_size_override("font_size", 9)
	_hero_title_lbl.add_theme_color_override("font_color", Color("#ffffff"))
	add_child(_hero_title_lbl)

	_hero_cp_lbl = Label.new()
	_hero_cp_lbl.position = Vector2(82, 28)
	_hero_cp_lbl.size = Vector2(60, 15)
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
	_gold_lbl.position = Vector2(181, 18)
	_gold_lbl.size = Vector2(36, 18)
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
	_gem_lbl.position = Vector2(236, 18)
	_gem_lbl.size = Vector2(30, 18)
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
	_stage_lbl.position = Vector2(84, 441)
	_stage_lbl.size = Vector2(192, 22)
	_stage_lbl.clip_text = true
	_stage_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_stage_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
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

	# Exact Radiant Golden Diamond-Capped BATTLE Button from Image_4
	_play_btn = Button.new()
	_play_btn.text = "CHIẾN ĐẤU"
	_play_btn.clip_text = true
	_play_btn.focus_mode = Control.FOCUS_NONE
	_play_btn.add_theme_font_size_override("font_size", 20)
	_play_btn.add_theme_color_override("font_color", Color("#5c2406"))
	_play_btn.add_theme_color_override("font_hover_color", Color("#3a1402"))
	_play_btn.add_theme_constant_override("outline_size", 0)

	var b_tex: Texture2D = _load_tex(UI_DIR + "exact_battle_btn.png")
	var b_norm: StyleBoxTexture = StyleBoxTexture.new()
	b_norm.texture = b_tex
	b_norm.texture_margin_left = 48.0
	b_norm.texture_margin_right = 48.0
	b_norm.texture_margin_top = 18.0
	b_norm.texture_margin_bottom = 18.0
	var b_hov: StyleBoxTexture = b_norm.duplicate()
	b_hov.modulate_color = Color(1.14, 1.12, 1.04, 1.0)
	var b_prs: StyleBoxTexture = b_norm.duplicate()
	b_prs.modulate_color = Color(0.88, 0.88, 0.88, 1.0)
	_play_btn.add_theme_stylebox_override("normal", b_norm)
	_play_btn.add_theme_stylebox_override("hover", b_hov)
	_play_btn.add_theme_stylebox_override("pressed", b_prs)
	_play_btn.position = Vector2(54, 480)
	_play_btn.size = Vector2(252, 72)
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

	_hero_tab_title = Label.new()
	_hero_tab_title.position = Vector2(24, 96)
	_hero_tab_title.size = Vector2(312, 24)
	_hero_tab_title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_hero_tab_title.add_theme_font_size_override("font_size", 14)
	_hero_tab_title.add_theme_color_override("font_color", Color("#ffd859"))
	view.add_child(_hero_tab_title)

	var ped: TextureRect = TextureRect.new()
	ped.texture = _load_tex(UI_DIR + "ui_hero_pedestal.png")
	ped.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ped.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ped.position = Vector2(96, 118)
	ped.size = Vector2(168, 184)
	view.add_child(ped)

	_hero_tab_sprite = AnimatedSprite2D.new()
	_hero_tab_sprite.position = Vector2(180, 224)
	_hero_tab_sprite.scale = Vector2(1.38, 1.38)
	view.add_child(_hero_tab_sprite)

	var stats_box: PanelContainer = PanelContainer.new()
	stats_box.position = Vector2(56, 308)
	stats_box.size = Vector2(248, 148)
	stats_box.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.06, 0.13, 0.90), Color("#7d6238"), 2, 6))
	view.add_child(stats_box)

	_hero_stats_lbl = Label.new()
	_hero_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hero_stats_lbl.add_theme_font_size_override("font_size", 11)
	_hero_stats_lbl.add_theme_color_override("font_color", Color("#f2ebf7"))
	stats_box.add_child(_hero_stats_lbl)

	_hero_change_btn = _make_tex_btn("ĐỔI HỆ", "btn_green.png", Color("#eafff0"), 44.0, 12)
	_hero_change_btn.position = Vector2(64, 468)
	_hero_change_btn.size = Vector2(232, 44)
	_hero_change_btn.pressed.connect(func():
		PlayerProfile.open_create_on_start = true
		get_tree().change_scene_to_file("res://scenes/start_screen.tscn")
	)
	view.add_child(_hero_change_btn)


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

	_inv_title = Label.new()
	_inv_title.position = Vector2(24, 96)
	_inv_title.size = Vector2(312, 24)
	_inv_title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_inv_title.add_theme_font_size_override("font_size", 14)
	_inv_title.add_theme_color_override("font_color", Color("#ffd859"))
	view.add_child(_inv_title)

	var w_box: Panel = Panel.new()
	w_box.position = Vector2(56, 134)
	w_box.size = Vector2(248, 86)
	w_box.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.06, 0.13, 0.92), Color("#d9a441"), 2, 6))
	view.add_child(w_box)

	_inv_weapon_rect = TextureRect.new()
	_inv_weapon_rect.position = Vector2(64, 140)
	_inv_weapon_rect.size = Vector2(48, 72)
	_inv_weapon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_inv_weapon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.add_child(_inv_weapon_rect)

	_inv_weapon_lbl = Label.new()
	_inv_weapon_lbl.position = Vector2(120, 146)
	_inv_weapon_lbl.size = Vector2(174, 62)
	_inv_weapon_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inv_weapon_lbl.add_theme_font_size_override("font_size", 11)
	_inv_weapon_lbl.add_theme_color_override("font_color", Color("#ffe6a3"))
	view.add_child(_inv_weapon_lbl)

	var p_box: PanelContainer = PanelContainer.new()
	p_box.position = Vector2(56, 232)
	p_box.size = Vector2(248, 66)
	p_box.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.06, 0.13, 0.92), Color("#ff8f33"), 2, 6))
	view.add_child(p_box)

	var p_lbl: Label = Label.new()
	p_lbl.text = "PET: Ember Spirit\n+10% Gold Drop"
	p_lbl.add_theme_font_size_override("font_size", 10)
	p_lbl.add_theme_color_override("font_color", Color("#ffd0a6"))
	p_box.add_child(p_lbl)

	var r_title: Label = Label.new()
	r_title.text = "RUNE KEYCAPS:"
	r_title.position = Vector2(56, 314)
	r_title.add_theme_font_size_override("font_size", 11)
	r_title.add_theme_color_override("font_color", Color("#80f0ff"))
	view.add_child(r_title)

	var runes: Array = [
		"[A] Fire Rune (+DMG)",
		"[E] Ice Rune (+Slow)",
		"[S] Volt Rune (+ULT)"
	]
	for i in range(runes.size()):
		var rb: PanelContainer = PanelContainer.new()
		rb.position = Vector2(56, 338 + i * 44)
		rb.size = Vector2(248, 36)
		rb.add_theme_stylebox_override("panel", _make_box_style(Color("#1e172e"), Color("#6d5e87"), 2, 4))
		view.add_child(rb)
		var rl: Label = Label.new()
		rl.text = str(runes[i])
		rl.add_theme_font_size_override("font_size", 10)
		rl.add_theme_color_override("font_color", Color("#f2ebf7"))
		rb.add_child(rl)

	_inv_forge_btn = _make_tex_btn("LÒ RÈN", "btn_purple.png", Color("#fae8ff"), 40.0, 11)
	_inv_forge_btn.position = Vector2(64, 476)
	_inv_forge_btn.size = Vector2(232, 40)
	_inv_forge_btn.pressed.connect(func(): _switch_tab("ren"))
	view.add_child(_inv_forge_btn)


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

	_forge_title = Label.new()
	_forge_title.position = Vector2(24, 96)
	_forge_title.size = Vector2(312, 24)
	_forge_title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_forge_title.add_theme_font_size_override("font_size", 15)
	_forge_title.add_theme_color_override("font_color", Color("#ffd859"))
	view.add_child(_forge_title)

	var slot_bg: Panel = Panel.new()
	slot_bg.position = Vector2(106, 134)
	slot_bg.size = Vector2(148, 146)
	slot_bg.add_theme_stylebox_override("panel", _make_box_style(Color("#1b1329"), Color("#c99838"), 2, 8))
	view.add_child(slot_bg)

	_forge_staff_rect = TextureRect.new()
	_forge_staff_rect.position = Vector2(140, 146)
	_forge_staff_rect.size = Vector2(80, 122)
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

	_shop_title = Label.new()
	_shop_title.position = Vector2(24, 96)
	_shop_title.size = Vector2(312, 24)
	_shop_title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_shop_title.add_theme_font_size_override("font_size", 14)
	_shop_title.add_theme_color_override("font_color", Color("#ffd859"))
	view.add_child(_shop_title)

	_gacha_chest_sprite = AnimatedSprite2D.new()
	var csf: SpriteFrames = SpriteFrames.new()
	SpriteHelper.add_strip_anim(csf, "open", UI_DIR + "gacha_chest_sheet.png", 72, 6.0, false)
	_gacha_chest_sprite.sprite_frames = csf
	_gacha_chest_sprite.position = Vector2(180, 186)
	_gacha_chest_sprite.scale = Vector2(1.45, 1.45)
	if csf.has_animation("open"):
		_gacha_chest_sprite.animation = "open"
		_gacha_chest_sprite.frame = 0
	view.add_child(_gacha_chest_sprite)

	var chest_desc: Label = Label.new()
	chest_desc.text = "15% +1 Weapon • 55% 300-600G • 30% +80 Gem"
	chest_desc.position = Vector2(54, 248)
	chest_desc.size = Vector2(252, 34)
	chest_desc.clip_text = true
	chest_desc.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	chest_desc.add_theme_font_size_override("font_size", 10)
	chest_desc.add_theme_color_override("font_color", Color("#fae8ff"))
	view.add_child(chest_desc)

	_shop_pull_btn = _make_tex_btn("MỞ RƯƠNG (50 GEM)", "btn_purple.png", Color("#fae8ff"), 44.0, 12)
	_shop_pull_btn.position = Vector2(64, 294)
	_shop_pull_btn.size = Vector2(232, 44)
	_shop_pull_btn.pressed.connect(_on_gacha_pull)
	view.add_child(_shop_pull_btn)

	var ex_box: PanelContainer = PanelContainer.new()
	ex_box.position = Vector2(56, 356)
	ex_box.size = Vector2(248, 44)
	ex_box.add_theme_stylebox_override("panel", _make_box_style(Color("#161f2e"), Color("#66a8e8"), 2, 6))
	view.add_child(ex_box)

	_shop_ex_lbl = Label.new()
	_shop_ex_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_shop_ex_lbl.add_theme_font_size_override("font_size", 11)
	_shop_ex_lbl.add_theme_color_override("font_color", Color("#a8e6ff"))
	ex_box.add_child(_shop_ex_lbl)

	_shop_ex_btn = _make_tex_btn("ĐỔI NGAY (200G)", "btn_green.png", Color("#eafff0"), 42.0, 12)
	_shop_ex_btn.position = Vector2(64, 410)
	_shop_ex_btn.size = Vector2(232, 42)
	_shop_ex_btn.pressed.connect(_on_exchange_gems)
	view.add_child(_shop_ex_btn)

	_shop_status_lbl = Label.new()
	_shop_status_lbl.text = ""
	_shop_status_lbl.position = Vector2(50, 464)
	_shop_status_lbl.size = Vector2(260, 44)
	_shop_status_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_shop_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shop_status_lbl.add_theme_font_size_override("font_size", 11)
	_shop_status_lbl.add_theme_color_override("font_color", Color("#7de39f"))
	view.add_child(_shop_status_lbl)


func _build_bottom_nav() -> void:
	var nav_root: Control = Control.new()
	nav_root.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	nav_root.offset_top = -74.0
	nav_root.offset_bottom = 0.0
	add_child(nav_root)

	var trim: ColorRect = ColorRect.new()
	trim.color = Color("#d9a441")
	trim.position = Vector2(0, 0)
	trim.size = Vector2(360, 2)
	nav_root.add_child(trim)

	var slot_w: float = 72.0
	var wood_tex: Texture2D = _load_tex(UI_DIR + "exact_tab_slot_wood.png")
	for i in range(TAB_KEYS.size()):
		var k: String = str(TAB_KEYS[i])
		var x0: float = float(i) * slot_w

		var slot_rect: TextureRect = TextureRect.new()
		slot_rect.texture = wood_tex
		slot_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slot_rect.stretch_mode = TextureRect.STRETCH_SCALE
		slot_rect.position = Vector2(x0, 2.0)
		slot_rect.size = Vector2(slot_w, 72.0)
		nav_root.add_child(slot_rect)
		_tab_glows[k] = slot_rect

		var ic: TextureButton = TextureButton.new()
		ic.texture_normal = _load_tex(UI_DIR + str(TAB_ICON_FILES[k]))
		ic.ignore_texture_size = true
		ic.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		ic.position = Vector2(x0 + 15.0, 5.0)
		ic.size = Vector2(42.0, 42.0)
		ic.focus_mode = Control.FOCUS_NONE
		ic.pressed.connect(func(): _switch_tab(k))
		nav_root.add_child(ic)
		_tab_icons[k] = ic

		var lbl: Label = Label.new()
		lbl.text = PlayerProfile.tr_text("tab_" + k)
		lbl.position = Vector2(x0, 49.0)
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

	_info_title = Label.new()
	_info_title.position = Vector2(46, 198)
	_info_title.size = Vector2(268, 26)
	_info_title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_info_title.add_theme_font_size_override("font_size", 14)
	_info_title.add_theme_color_override("font_color", Color("#ffd859"))
	_info_modal.add_child(_info_title)

	_info_body = Label.new()
	_info_body.position = Vector2(58, 236)
	_info_body.size = Vector2(244, 96)
	_info_body.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_info_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_body.add_theme_font_size_override("font_size", 11)
	_info_body.add_theme_color_override("font_color", Color("#f2ebf7"))
	_info_modal.add_child(_info_body)

	_info_action_btn = _make_tex_btn("NHẬN", "btn_gold.png", Color("#fff9e6"), 40.0, 12)
	_info_action_btn.position = Vector2(74, 344)
	_info_action_btn.size = Vector2(212, 40)
	_info_action_btn.pressed.connect(func():
		if _info_action_cb.is_valid():
			_info_action_cb.call()
		_info_modal.visible = false
	)
	_info_modal.add_child(_info_action_btn)

	_info_close_btn = _make_tex_btn("ĐÓNG", "btn_slate.png", Color("#f2ebf7"), 34.0, 11)
	_info_close_btn.position = Vector2(114, 394)
	_info_close_btn.size = Vector2(132, 34)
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
			ic_btn.position.y = 568.0 if active else 571.0
		var l: Label = _tab_labels[k]
		l.add_theme_color_override("font_color", Color("#fff6d9"))
		l.add_theme_color_override("font_outline_color", Color("#000000"))
		l.add_theme_constant_override("outline_size", 5)
	_refresh_all()


func _weapon_prefix() -> String:
	if PlayerProfile.hero_class == "mage" or PlayerProfile.hero_class == "necromancer":
		return "staff"
	return "sword"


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
	PlayerProfile.selected_biome = posmod(PlayerProfile.selected_biome + dir, 5)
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

	_play_btn.text = PlayerProfile.tr_text("battle")
	_stage_lbl.text = PlayerProfile.tr_text("biome_%d" % posmod(PlayerProfile.selected_biome, 5))
	_hero_tab_title.text = PlayerProfile.tr_text("hero_title")
	_hero_change_btn.text = PlayerProfile.tr_text("change_class")
	_inv_title.text = PlayerProfile.tr_text("bag_title")
	_inv_forge_btn.text = PlayerProfile.tr_text("go_forge")
	_forge_title.text = PlayerProfile.tr_text("forge_title")
	_forge_note_lbl.text = PlayerProfile.tr_text("forge_note")
	_shop_title.text = PlayerProfile.tr_text("shop_title")
	_shop_pull_btn.text = PlayerProfile.tr_text("open_chest")
	_shop_ex_lbl.text = PlayerProfile.tr_text("exchange_lbl")
	_shop_ex_btn.text = PlayerProfile.tr_text("exchange_btn")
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
	_home_weapon_sprite.visible = true
	_home_weapon_sprite.texture = weapon_tex
	_inv_weapon_rect.texture = weapon_tex
	var w_name_en: String = "EMBER STAFF" if w_prefix == "staff" else "HERO BLADE"
	var w_name_vi: String = "TRƯỢNG HỎA DIỆM" if w_prefix == "staff" else "KIẾM ANH HÙNG"
	if PlayerProfile.language == "en":
		_inv_weapon_lbl.text = "%s +%d\nTier: %d / 5\nPower: +%d CP" % [
			w_name_en, PlayerProfile.weapon_level, tier, PlayerProfile.weapon_level * 85
		]
		_hero_stats_lbl.text = "Name: %s\nClass: %s\nCP: %d  |  Weapon: +%d\nHP: %d  |  Best: W%d  x%d\nPassive: %s" % [
			PlayerProfile.hero_name, str(cd["name"]), cp, PlayerProfile.weapon_level, int(cd["hp"]), PlayerProfile.best_wave, PlayerProfile.max_combo, str(cd["passive"])
		]
	else:
		_inv_weapon_lbl.text = "%s +%d\nBậc tiến hóa: %d / 5\nLực chiến: +%d CP" % [
			w_name_vi, PlayerProfile.weapon_level, tier, PlayerProfile.weapon_level * 85
		]
		_hero_stats_lbl.text = "Tên: %s\nHệ: %s\nCP: %d  |  Vũ khí: +%d\nHP: %d  |  Kỷ lục: W%d  x%d\nNội tại: %s" % [
			PlayerProfile.hero_name, str(cd["name"]), cp, PlayerProfile.weapon_level, int(cd["hp"]), PlayerProfile.best_wave, PlayerProfile.max_combo, str(cd["passive"])
		]

	_forge_staff_rect.texture = weapon_tex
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


func _on_gacha_pull() -> void:
	if PlayerProfile.gems < 50:
		_shop_status_lbl.text = "Need 50 Gems!" if PlayerProfile.language == "en" else "Cần 50 Kim Cương!"
		_shop_status_lbl.add_theme_color_override("font_color", Color("#ff8a80"))
		return
	PlayerProfile.gems -= 50
	if _gacha_chest_sprite and _gacha_chest_sprite.sprite_frames.has_animation("open"):
		_gacha_chest_sprite.stop()
		_gacha_chest_sprite.play("open")

	var r: int = randi_range(1, 100)
	if r <= 15 and PlayerProfile.weapon_level < 15:
		PlayerProfile.weapon_level += 1
		PlayerProfile.weapon_tier = _tier_for_level(PlayerProfile.weapon_level)
		_shop_status_lbl.text = "★ JACKPOT! +%d!" % PlayerProfile.weapon_level
		_shop_status_lbl.add_theme_color_override("font_color", Color("#ffd859"))
	elif r <= 70:
		var gold_gain: int = randi_range(300, 600)
		PlayerProfile.total_gold += gold_gain
		_shop_status_lbl.text = "+%d Gold!" % gold_gain
		_shop_status_lbl.add_theme_color_override("font_color", Color("#7de39f"))
	else:
		PlayerProfile.gems += 80
		_shop_status_lbl.text = "+80 Gems!"
		_shop_status_lbl.add_theme_color_override("font_color", Color("#80e5ff"))
	PlayerProfile.save_profile()
	PlayerProfile.sync_to_cloud()
	_refresh_all()


func _on_exchange_gems() -> void:
	if PlayerProfile.total_gold < 200:
		_shop_status_lbl.text = "Need 200 Gold!" if PlayerProfile.language == "en" else "Cần 200 Vàng!"
		_shop_status_lbl.add_theme_color_override("font_color", Color("#ff8a80"))
		return
	PlayerProfile.total_gold -= 200
	PlayerProfile.gems += 50
	_shop_status_lbl.text = "+50 Gems!"
	_shop_status_lbl.add_theme_color_override("font_color", Color("#80e5ff"))
	PlayerProfile.save_profile()
	PlayerProfile.sync_to_cloud()
	_refresh_all()


func _show_modal(title: String, body: String, action_txt: String, cb: Callable, show_action: bool = true) -> void:
	_info_title.text = title
	_info_body.text = body
	_info_action_btn.visible = show_action
	_info_action_btn.text = action_txt
	_info_action_cb = cb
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
