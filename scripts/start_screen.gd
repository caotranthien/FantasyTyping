extends Control

const SpriteHelper := preload("res://scripts/sprite_helper.gd")

const UI_DIR := "res://assets/sprites/ui/"

var _bg_rect: TextureRect
var _login_panel: Control
var _register_panel: Control
var _create_panel: Control
var _rank_overlay: ColorRect
var _rank_body: VBoxContainer

var _logo_rect: TextureRect
var _account_input: LineEdit
var _password_input: LineEdit
var _continue_btn: Button
var _login_btn: Button
var _login_status: Label

var _reg_account_input: LineEdit
var _reg_password_input: LineEdit
var _reg_confirm_input: LineEdit
var _reg_btn: Button
var _reg_status: Label

var _hero_name_input: LineEdit
var _preview_sprite: AnimatedSprite2D
var _preview_weapon: Sprite2D
var _class_buttons: Dictionary = {}
var _class_info_label: Label
var _selected_class: String = "mage"

var _time: float = 0.0


func _ready() -> void:
	AudioManager.play_bgm("lobby")
	_selected_class = PlayerProfile.hero_class if not PlayerProfile.hero_class.is_empty() else "mage"
	_build_background()
	_build_login_view()
	_build_register_view()
	_build_create_view()
	_build_leaderboard_overlay()
	if PlayerProfile.open_create_on_start:
		PlayerProfile.open_create_on_start = false
		_on_open_create_pressed()
	else:
		_show_login_view()


func _process(delta: float) -> void:
	_time += delta
	if _logo_rect and _login_panel and _login_panel.visible:
		_logo_rect.position.y = 10.0 + sin(_time * 2.6) * 3.5
	if _preview_sprite and _create_panel and _create_panel.visible:
		_preview_sprite.position.y = 186.0 + sin(_time * 4.0) * 1.5


func _load_tex(filename: String) -> Texture2D:
	var p: String = UI_DIR + filename
	if ResourceLoader.exists(p):
		return load(p)
	return null


func _make_tex_style(filename: String, m_left: float = 12.0, m_top: float = 6.0, m_right: float = 12.0, m_bot: float = 6.0, tint: Color = Color(1, 1, 1, 1)) -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = _load_tex(filename)
	sb.modulate_color = tint
	sb.content_margin_left = m_left
	sb.content_margin_right = m_right
	sb.content_margin_top = m_top
	sb.content_margin_bottom = m_bot
	return sb


func _make_input_style() -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = _load_tex("ui_input_frame.png")
	sb.texture_margin_left = 18.0
	sb.texture_margin_right = 18.0
	sb.texture_margin_top = 8.0
	sb.texture_margin_bottom = 8.0
	sb.content_margin_left = 26.0
	sb.content_margin_right = 26.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	return sb


func _make_tex_btn(text_val: String, tex_file: String, font_col: Color, min_h: float = 36.0, fsize: int = 11) -> Button:
	var btn: Button = Button.new()
	btn.text = text_val
	btn.custom_minimum_size = Vector2(0, min_h)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", fsize)
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color("#fff6cc"))
	btn.add_theme_color_override("font_outline_color", Color("#170d06"))
	btn.add_theme_constant_override("outline_size", 4)

	var norm: StyleBoxTexture = _make_tex_style(tex_file, 10, 4, 10, 4, Color(1, 1, 1, 1))
	norm.texture_margin_left = 18.0
	norm.texture_margin_right = 18.0
	norm.texture_margin_top = 14.0
	norm.texture_margin_bottom = 14.0

	var hov: StyleBoxTexture = _make_tex_style(tex_file, 10, 4, 10, 4, Color(1.18, 1.14, 1.05, 1))
	hov.texture_margin_left = 18.0
	hov.texture_margin_right = 18.0
	hov.texture_margin_top = 14.0
	hov.texture_margin_bottom = 14.0

	var prs: StyleBoxTexture = _make_tex_style(tex_file, 10, 6, 10, 2, Color(0.86, 0.86, 0.86, 1))
	prs.texture_margin_left = 18.0
	prs.texture_margin_right = 18.0
	prs.texture_margin_top = 14.0
	prs.texture_margin_bottom = 14.0

	btn.add_theme_stylebox_override("normal", norm)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", prs)
	return btn


func _make_box_style(bg: Color, border: Color, bw: int = 2, radius: int = 5) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _make_social_btn(text_val: String, bg: Color, border: Color, font_col: Color) -> Button:
	var btn: Button = Button.new()
	btn.text = text_val
	btn.custom_minimum_size = Vector2(0, 32)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", font_col)
	var st: StyleBoxFlat = _make_box_style(bg, border, 2, 4)
	var hov: StyleBoxFlat = st.duplicate()
	hov.bg_color = bg.lightened(0.12)
	btn.add_theme_stylebox_override("normal", st)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", st)
	return btn


func _make_input_field(placeholder: String, secret: bool = false) -> LineEdit:
	var inp: LineEdit = LineEdit.new()
	inp.placeholder_text = placeholder
	inp.secret = secret
	inp.custom_minimum_size = Vector2(0, 48)
	inp.add_theme_font_size_override("font_size", 14)
	var st: StyleBoxTexture = _make_input_style()
	inp.add_theme_stylebox_override("normal", st)
	inp.add_theme_stylebox_override("focus", st)
	inp.add_theme_color_override("font_color", Color("#ffffff"))
	inp.add_theme_color_override("font_placeholder_color", Color("#9c8fb0"))
	return inp


func _build_background() -> void:
	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture = _load_tex("bg_title_screen.png")
	add_child(_bg_rect)

	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.05, 0.03, 0.10, 0.30)
	add_child(shade)


func _build_login_view() -> void:
	_login_panel = Control.new()
	_login_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_login_panel)

	_logo_rect = TextureRect.new()
	_logo_rect.texture = _load_tex("ui_game_logo.png")
	_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo_rect.position = Vector2(72, 10)
	_logo_rect.size = Vector2(216, 152)
	_login_panel.add_child(_logo_rect)

	var card: TextureRect = TextureRect.new()
	card.texture = _load_tex("ui_login_panel.png")
	card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.stretch_mode = TextureRect.STRETCH_SCALE
	card.position = Vector2(20, 156)
	card.size = Vector2(320, 460)
	_login_panel.add_child(card)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.position = Vector2(68, 224)
	vbox.size = Vector2(224, 340)
	vbox.add_theme_constant_override("separation", 6)
	_login_panel.add_child(vbox)

	var lbl: Label = Label.new()
	lbl.text = "ĐĂNG NHẬP"
	lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color("#ffe082"))
	lbl.add_theme_color_override("font_outline_color", Color("#170d06"))
	lbl.add_theme_constant_override("outline_size", 3)
	vbox.add_child(lbl)

	_account_input = _make_input_field("Tên tài khoản...")
	_account_input.text = PlayerProfile.account_name if not PlayerProfile.is_guest else ""
	vbox.add_child(_account_input)

	_password_input = _make_input_field("Mật khẩu...", true)
	vbox.add_child(_password_input)

	_login_btn = _make_tex_btn("ĐĂNG NHẬP", "btn_gold.png", Color("#fff9e6"), 36.0, 12)
	_login_btn.pressed.connect(_on_login_pressed)
	vbox.add_child(_login_btn)

	_login_status = Label.new()
	_login_status.text = ""
	_login_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_login_status.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_login_status.add_theme_font_size_override("font_size", 10)
	_login_status.add_theme_color_override("font_color", Color("#ff8a80"))
	vbox.add_child(_login_status)

	# Google / Facebook OAuth row
	var oauth_row: HBoxContainer = HBoxContainer.new()
	oauth_row.add_theme_constant_override("separation", 6)
	vbox.add_child(oauth_row)

	var g_btn: Button = _make_social_btn("G  Google", Color("#ffffff"), Color("#d4c5a3"), Color("#2b2118"))
	g_btn.pressed.connect(_on_oauth_pressed.bind("google"))
	oauth_row.add_child(g_btn)

	var fb_btn: Button = _make_social_btn("f  Facebook", Color("#1877f2"), Color("#80b8ff"), Color("#ffffff"))
	fb_btn.pressed.connect(_on_oauth_pressed.bind("facebook"))
	oauth_row.add_child(fb_btn)

	var reg_nav_btn: Button = _make_tex_btn("ĐĂNG KÝ TÀI KHOẢN", "btn_purple.png", Color("#fae8ff"), 34.0, 10)
	reg_nav_btn.pressed.connect(_show_register_view)
	vbox.add_child(reg_nav_btn)

	_continue_btn = _make_tex_btn("TIẾP TỤC CHƠI", "btn_green.png", Color("#eafff0"), 34.0, 10)
	_continue_btn.pressed.connect(_on_continue_pressed)
	vbox.add_child(_continue_btn)

	var bottom_row: HBoxContainer = HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 6)
	vbox.add_child(bottom_row)

	var guest_btn: Button = _make_tex_btn("KHÁCH", "btn_slate.png", Color("#f2ebf7"), 32.0, 10)
	guest_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guest_btn.pressed.connect(_on_guest_pressed)
	bottom_row.add_child(guest_btn)

	var rank_btn: Button = _make_tex_btn("🏆 RANK", "btn_gold.png", Color("#fff9e6"), 32.0, 10)
	rank_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rank_btn.pressed.connect(_open_leaderboard)
	bottom_row.add_child(rank_btn)

	var footer: Label = Label.new()
	footer.text = "Supabase Cloud • Fantasy Typing Pixel RPG"
	footer.position = Vector2(20, 616)
	footer.size = Vector2(320, 18)
	footer.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", Color("#e0d6eb"))
	footer.add_theme_color_override("font_outline_color", Color("#12091c"))
	footer.add_theme_constant_override("outline_size", 2)
	_login_panel.add_child(footer)


func _build_register_view() -> void:
	_register_panel = Control.new()
	_register_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_register_panel)

	var card: TextureRect = TextureRect.new()
	card.texture = _load_tex("ui_login_panel.png")
	card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.stretch_mode = TextureRect.STRETCH_SCALE
	card.position = Vector2(18, 62)
	card.size = Vector2(324, 526)
	_register_panel.add_child(card)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.position = Vector2(68, 134)
	vbox.size = Vector2(224, 396)
	vbox.add_theme_constant_override("separation", 8)
	_register_panel.add_child(vbox)

	var title: Label = Label.new()
	title.text = "ĐĂNG KÝ TÀI KHOẢN"
	title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color("#ffe082"))
	title.add_theme_color_override("font_outline_color", Color("#170d06"))
	title.add_theme_constant_override("outline_size", 3)
	vbox.add_child(title)

	_reg_account_input = _make_input_field("Tên tài khoản mới...")
	vbox.add_child(_reg_account_input)

	_reg_password_input = _make_input_field("Mật khẩu (≥ 4 ký tự)...", true)
	vbox.add_child(_reg_password_input)

	_reg_confirm_input = _make_input_field("Nhập lại mật khẩu...", true)
	vbox.add_child(_reg_confirm_input)

	_reg_btn = _make_tex_btn("XÁC NHẬN ĐĂNG KÝ", "btn_gold.png", Color("#fff9e6"), 40.0, 12)
	_reg_btn.pressed.connect(_on_register_pressed)
	vbox.add_child(_reg_btn)

	_reg_status = Label.new()
	_reg_status.text = ""
	_reg_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reg_status.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_reg_status.add_theme_font_size_override("font_size", 10)
	_reg_status.add_theme_color_override("font_color", Color("#ff8a80"))
	vbox.add_child(_reg_status)

	var quick_lbl: Label = Label.new()
	quick_lbl.text = "— Hoặc đăng ký nhanh bằng —"
	quick_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	quick_lbl.add_theme_font_size_override("font_size", 10)
	quick_lbl.add_theme_color_override("font_color", Color("#cfc4de"))
	vbox.add_child(quick_lbl)

	var oauth_row: HBoxContainer = HBoxContainer.new()
	oauth_row.add_theme_constant_override("separation", 6)
	vbox.add_child(oauth_row)

	var g_btn: Button = _make_social_btn("G  Google", Color("#ffffff"), Color("#d4c5a3"), Color("#2b2118"))
	g_btn.pressed.connect(_on_oauth_pressed.bind("google"))
	oauth_row.add_child(g_btn)

	var fb_btn: Button = _make_social_btn("f  Facebook", Color("#1877f2"), Color("#80b8ff"), Color("#ffffff"))
	fb_btn.pressed.connect(_on_oauth_pressed.bind("facebook"))
	oauth_row.add_child(fb_btn)

	var back_btn: Button = _make_tex_btn("← QUAY LẠI ĐĂNG NHẬP", "btn_slate.png", Color("#f2ebf7"), 34.0, 10)
	back_btn.pressed.connect(_show_login_view)
	vbox.add_child(back_btn)


func _build_create_view() -> void:
	_create_panel = Control.new()
	_create_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_create_panel)

	var bg_frame: TextureRect = TextureRect.new()
	bg_frame.texture = _load_tex("ui_login_panel.png")
	bg_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_frame.stretch_mode = TextureRect.STRETCH_SCALE
	bg_frame.position = Vector2(10, 10)
	bg_frame.size = Vector2(340, 620)
	_create_panel.add_child(bg_frame)

	var header: Label = Label.new()
	header.text = "TẠO NHÂN VẬT"
	header.position = Vector2(24, 34)
	header.size = Vector2(312, 24)
	header.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 15)
	header.add_theme_color_override("font_color", Color("#ffe082"))
	header.add_theme_color_override("font_outline_color", Color("#170d06"))
	header.add_theme_constant_override("outline_size", 3)
	_create_panel.add_child(header)

	var ped_tex: TextureRect = TextureRect.new()
	ped_tex.texture = _load_tex("ui_hero_pedestal.png")
	ped_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ped_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ped_tex.position = Vector2(96, 62)
	ped_tex.size = Vector2(168, 206)
	_create_panel.add_child(ped_tex)

	_preview_sprite = AnimatedSprite2D.new()
	_preview_sprite.position = Vector2(180, 186)
	_preview_sprite.scale = Vector2(1.45, 1.45)
	_preview_sprite.animation_finished.connect(_on_preview_anim_finished)
	_create_panel.add_child(_preview_sprite)

	_preview_weapon = Sprite2D.new()
	_preview_weapon.position = Vector2(208, 180)
	_preview_weapon.scale = Vector2(0.88, 0.88)
	var staff_path: String = "res://assets/sprites/weapons/staff_t1.png"
	if ResourceLoader.exists(staff_path):
		_preview_weapon.texture = load(staff_path)
	_create_panel.add_child(_preview_weapon)

	_hero_name_input = _make_input_field("Nhập tên nhân vật...")
	_hero_name_input.text = PlayerProfile.hero_name
	_hero_name_input.position = Vector2(56, 260)
	_hero_name_input.size = Vector2(248, 50)
	_create_panel.add_child(_hero_name_input)

	var row1: HBoxContainer = HBoxContainer.new()
	row1.position = Vector2(50, 316)
	row1.size = Vector2(260, 40)
	row1.add_theme_constant_override("separation", 4)
	_create_panel.add_child(row1)

	var row2: HBoxContainer = HBoxContainer.new()
	row2.position = Vector2(68, 360)
	row2.size = Vector2(224, 40)
	row2.add_theme_constant_override("separation", 6)
	_create_panel.add_child(row2)

	for i in range(PlayerProfile.CLASS_ORDER.size()):
		var cid: String = str(PlayerProfile.CLASS_ORDER[i])
		var cdata: Dictionary = PlayerProfile.get_class_data(cid)
		var btn: Button = Button.new()
		btn.text = str(cdata["name"])
		btn.icon = _load_tex("emblem_%s.png" % cid)
		btn.expand_icon = true
		btn.custom_minimum_size = Vector2(0, 38)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 9)
		btn.pressed.connect(_select_class.bind(cid))
		if i < 3:
			row1.add_child(btn)
		else:
			row2.add_child(btn)
		_class_buttons[cid] = btn

	var info_box: PanelContainer = PanelContainer.new()
	info_box.position = Vector2(54, 410)
	info_box.size = Vector2(252, 84)
	info_box.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.06, 0.13, 0.92), Color("#7d6238"), 2, 4))
	_create_panel.add_child(info_box)

	_class_info_label = Label.new()
	_class_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_class_info_label.add_theme_font_size_override("font_size", 11)
	_class_info_label.add_theme_color_override("font_color", Color("#f2ebf7"))
	info_box.add_child(_class_info_label)

	var start_btn: Button = _make_tex_btn("BẮT ĐẦU CHIẾN ĐẤU ▶", "btn_gold.png", Color("#fff9e6"), 44.0, 13)
	start_btn.position = Vector2(54, 504)
	start_btn.size = Vector2(252, 44)
	start_btn.pressed.connect(_on_confirm_create)
	_create_panel.add_child(start_btn)

	var back_btn: Button = _make_tex_btn("← QUAY LẠI", "btn_slate.png", Color("#e6dff0"), 32.0, 10)
	back_btn.position = Vector2(114, 556)
	back_btn.size = Vector2(132, 32)
	back_btn.pressed.connect(_show_login_view)
	_create_panel.add_child(back_btn)

	_select_class(_selected_class)


func _build_leaderboard_overlay() -> void:
	_rank_overlay = ColorRect.new()
	_rank_overlay.visible = false
	_rank_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rank_overlay.color = Color(0, 0, 0, 0.72)
	add_child(_rank_overlay)

	var frame: TextureRect = TextureRect.new()
	frame.texture = _load_tex("ui_leaderboard_frame.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.position = Vector2(22, 82)
	frame.size = Vector2(316, 476)
	_rank_overlay.add_child(frame)

	var title: Label = Label.new()
	title.text = "TOP 5 CAO THỦ"
	title.position = Vector2(60, 198)
	title.size = Vector2(240, 26)
	title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color("#ffd859"))
	title.add_theme_color_override("font_outline_color", Color("#170d06"))
	title.add_theme_constant_override("outline_size", 3)
	_rank_overlay.add_child(title)

	_rank_body = VBoxContainer.new()
	_rank_body.position = Vector2(68, 234)
	_rank_body.size = Vector2(224, 196)
	_rank_body.add_theme_constant_override("separation", 8)
	_rank_overlay.add_child(_rank_body)

	var close_btn: Button = _make_tex_btn("ĐÓNG", "btn_purple.png", Color("#fae8ff"), 38.0, 12)
	close_btn.position = Vector2(106, 444)
	close_btn.size = Vector2(148, 38)
	close_btn.pressed.connect(func(): _rank_overlay.visible = false)
	_rank_overlay.add_child(close_btn)


func _open_leaderboard() -> void:
	_rank_overlay.visible = true
	for c in _rank_body.get_children():
		c.queue_free()
	var loading: Label = Label.new()
	loading.text = "Đang tải từ Supabase..."
	loading.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	loading.add_theme_font_size_override("font_size", 12)
	loading.add_theme_color_override("font_color", Color("#a8e6ff"))
	_rank_body.add_child(loading)

	PlayerProfile.fetch_leaderboard(func(ok: bool, rows: Array):
		for c in _rank_body.get_children():
			c.queue_free()
		if not ok:
			var err_l: Label = Label.new()
			err_l.text = "Không tải được bảng xếp hạng."
			err_l.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
			err_l.add_theme_color_override("font_color", Color("#ff8a80"))
			_rank_body.add_child(err_l)
			return
		if rows.is_empty():
			var empty_l: Label = Label.new()
			empty_l.text = "Chưa có ai lên bảng!\nHãy là người đầu tiên!"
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


func _show_login_view() -> void:
	_login_panel.visible = true
	_register_panel.visible = false
	_create_panel.visible = false
	_login_status.text = ""
	if PlayerProfile.has_saved_hero():
		var cd: Dictionary = PlayerProfile.get_class_data(PlayerProfile.hero_class)
		_continue_btn.visible = true
		var tag: String = "Online" if not PlayerProfile.is_guest else "Khách"
		_continue_btn.text = "TIẾP TỤC: %s (%s)" % [PlayerProfile.hero_name, tag]
		_continue_btn.tooltip_text = str(cd["name"])
	else:
		_continue_btn.visible = false


func _show_register_view() -> void:
	_login_panel.visible = false
	_register_panel.visible = true
	_create_panel.visible = false
	_reg_status.text = ""


func _on_open_create_pressed() -> void:
	_login_panel.visible = false
	_register_panel.visible = false
	_create_panel.visible = true
	_select_class(_selected_class)


func _set_active_status(msg: String, color: Color) -> void:
	if _register_panel.visible:
		_reg_status.text = msg
		_reg_status.add_theme_color_override("font_color", color)
	else:
		_login_status.text = msg
		_login_status.add_theme_color_override("font_color", color)


func _on_login_pressed() -> void:
	var acc: String = _account_input.text.strip_edges()
	var pwd: String = _password_input.text
	if acc.is_empty():
		_set_active_status("Vui lòng nhập tên tài khoản!", Color("#ff8a80"))
		return
	if pwd.length() < 4:
		_set_active_status("Mật khẩu tối thiểu 4 ký tự!", Color("#ff8a80"))
		return

	_login_btn.disabled = true
	_set_active_status("Đang đăng nhập...", Color("#a8e6ff"))
	PlayerProfile.login_account(acc, pwd, _on_auth_result)


func _on_register_pressed() -> void:
	var acc: String = _reg_account_input.text.strip_edges()
	var pwd: String = _reg_password_input.text
	var cf: String = _reg_confirm_input.text
	if acc.is_empty():
		_set_active_status("Vui lòng nhập tên tài khoản!", Color("#ff8a80"))
		return
	if pwd.length() < 4:
		_set_active_status("Mật khẩu tối thiểu 4 ký tự!", Color("#ff8a80"))
		return
	if pwd != cf:
		_set_active_status("Mật khẩu nhập lại không khớp!", Color("#ff8a80"))
		return

	_reg_btn.disabled = true
	_set_active_status("Đang tạo tài khoản...", Color("#a8e6ff"))
	PlayerProfile.register_account(acc, pwd, _on_auth_result)


func _on_oauth_pressed(provider: String) -> void:
	_set_active_status("Đang mở trình duyệt đăng nhập %s..." % provider.capitalize(), Color("#a8e6ff"))
	PlayerProfile.start_oauth_login(provider, _on_auth_result)


func _on_auth_result(ok: bool, msg: String, has_hero: bool) -> void:
	_login_btn.disabled = false
	_reg_btn.disabled = false
	_set_active_status(msg, Color("#7de39f") if ok else Color("#ff8a80"))
	if not ok:
		return
	if has_hero:
		get_tree().change_scene_to_file("res://scenes/lobby.tscn")
	else:
		_on_open_create_pressed()


func _on_guest_pressed() -> void:
	PlayerProfile.is_guest = true
	PlayerProfile.account_name = "Khách"
	if PlayerProfile.has_saved_hero():
		get_tree().change_scene_to_file("res://scenes/lobby.tscn")
	else:
		_on_open_create_pressed()


func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/lobby.tscn")


func _select_class(cls_id: String) -> void:
	_selected_class = cls_id
	for cid in _class_buttons.keys():
		var btn: Button = _class_buttons[cid]
		var active: bool = (str(cid) == cls_id)
		var st: StyleBoxFlat = _make_box_style(
			Color("#d98b1e") if active else Color("#241c33"),
			Color("#fff2b2") if active else Color("#5d4f73"),
			2, 4
		)
		btn.add_theme_stylebox_override("normal", st)
		btn.add_theme_stylebox_override("hover", st)
		btn.add_theme_color_override("font_color", Color("#1e1206") if active else Color("#e6dff0"))

	var cdata: Dictionary = PlayerProfile.get_class_data(cls_id)
	_class_info_label.text = "%s   |   HP gốc: %d ♥\nLối chơi: %s\nNội tại: %s" % [
		str(cdata["name"]).to_upper(),
		int(cdata["hp"]),
		str(cdata["style"]),
		str(cdata["passive"])
	]

	var sf: SpriteFrames = SpriteFrames.new()
	var idle_path: String = "res://assets/sprites/heroes/%s_idle.png" % cls_id
	var atk_path: String = "res://assets/sprites/heroes/%s_attack.png" % cls_id
	SpriteHelper.add_strip_anim(sf, "idle", idle_path, 64, 7.5, true)
	SpriteHelper.add_strip_anim(sf, "attack", atk_path, 64, 13.0, false)
	_preview_sprite.sprite_frames = sf
	_preview_weapon.visible = (cls_id == "mage")
	if sf.has_animation("attack") and sf.get_frame_count("attack") > 0:
		_preview_sprite.play("attack")
	elif sf.has_animation("idle") and sf.get_frame_count("idle") > 0:
		_preview_sprite.play("idle")


func _on_preview_anim_finished() -> void:
	if _preview_sprite and _preview_sprite.sprite_frames.has_animation("idle"):
		_preview_sprite.play("idle")


func _on_confirm_create() -> void:
	var hname: String = _hero_name_input.text.strip_edges()
	if hname.is_empty():
		var cd: Dictionary = PlayerProfile.get_class_data(_selected_class)
		hname = str(cd["name"])
	if PlayerProfile.account_name.is_empty():
		PlayerProfile.account_name = "Khách"
		PlayerProfile.is_guest = true
	PlayerProfile.hero_name = hname
	PlayerProfile.hero_class = _selected_class
	PlayerProfile.weapon_tier = 1
	PlayerProfile.weapon_level = 0
	PlayerProfile.save_profile()
	PlayerProfile.sync_to_cloud()
	get_tree().change_scene_to_file("res://scenes/lobby.tscn")
