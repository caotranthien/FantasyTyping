extends Control

signal key_pressed(letter: String)
signal clear_pressed()
signal ult_pressed()

const ROWS: Array = [
	"QWERTYUIOP",
	"ASDFGHJKL",
	"ZXCVBNM"
]

const COLOR_WOOD_DARK := Color("#2a1a12")
const COLOR_WOOD_TRIM := Color("#6e4b30")
const COLOR_WOOD_INNER := Color("#3d281b")
const COLOR_BRASS := Color("#d9a441")
const COLOR_BRASS_HI := Color("#ffe596")

const COLOR_KEY_BG := Color("#342e40")
const COLOR_KEY_BORDER := Color("#635775")
const COLOR_KEY_BOTTOM := Color("#1b1624")
const COLOR_KEY_FLASH := Color("#f2b338")
const COLOR_KEY_FLASH_BORDER := Color("#fff3bd")

var _buttons: Dictionary = {}
var _rune_styles: Dictionary = {}
var _flash_timers: Dictionary = {}
var _normal_style: StyleBoxFlat
var _hover_style: StyleBoxFlat
var _flash_style: StyleBoxFlat
var _back_style: StyleBoxFlat
var _back_hover_style: StyleBoxFlat
var _ult_idle_style: StyleBoxFlat
var _ult_ready_style: StyleBoxFlat

var _preview_label: Label
var _ult_fill: ColorRect
var _ult_button: Button
var _ult_ready: bool = false
var _ult_charge: float = 0.0
var _pulse_time: float = 0.0
var _is_mobile: bool = false
var _key_popup: PanelContainer = null
var _key_popup_label: Label = null
var _key_popup_timer: float = 0.0


func _ready() -> void:
	_is_mobile = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
	_build_styles()
	_build_ui()
	_build_key_popup()
	set_process(true)


func get_recommended_height(vh: float) -> float:
	if _is_mobile or vh >= 740.0:
		if vh >= 760.0:
			return 242.0
		if vh >= 690.0:
			return 226.0
	return 210.0


func get_recommended_bottom_margin(vh: float) -> float:
	var is_mob: bool = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
	if not is_mob:
		return 0.0
	var win_size: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var margin_px: float = 0.0
	if win_size.y > 0 and safe.size.y > 0:
		var bottom_inset_px: int = maxi(0, win_size.y - (safe.position.y + safe.size.y))
		margin_px = float(bottom_inset_px) * (vh / float(win_size.y))
	if margin_px < 10.0 and vh >= 720.0:
		margin_px = 14.0
	return clampf(margin_px, 0.0, 44.0)


func _process(delta: float) -> void:
	_pulse_time += delta
	if _ult_ready and _ult_button:
		var glow: float = 0.9 + 0.1 * sin(_pulse_time * 8.0)
		_ult_button.modulate = Color(glow, glow, 0.92, 1.0)
	elif _ult_button:
		_ult_button.modulate = Color(1, 1, 1, 1)

	if _key_popup_timer > 0.0:
		_key_popup_timer -= delta
		if _key_popup_timer <= 0.0 and _key_popup != null:
			_key_popup.visible = false

	if _flash_timers.is_empty():
		return
	var finished: Array = []
	for key in _flash_timers.keys():
		_flash_timers[key] = float(_flash_timers[key]) - delta
		if float(_flash_timers[key]) <= 0.0:
			finished.append(key)
	for key in finished:
		_flash_timers.erase(key)
		if _buttons.has(key):
			var btn: Button = _buttons[key]
			var style: StyleBoxFlat = _normal_style
			if str(key) == "BACK":
				style = _back_style
			elif _rune_styles.has(key):
				style = _rune_styles[key]
			btn.add_theme_stylebox_override("normal", style)
			btn.add_theme_color_override("font_color", Color("#f8f3e8"))


func _build_styles() -> void:
	_normal_style = StyleBoxFlat.new()
	_normal_style.bg_color = COLOR_KEY_BG
	_normal_style.border_color = COLOR_KEY_BORDER
	_normal_style.set_border_width_all(2)
	_normal_style.border_width_bottom = 5
	_normal_style.set_corner_radius_all(4)
	_normal_style.shadow_color = Color(0, 0, 0, 0.45)
	_normal_style.shadow_size = 2
	_normal_style.shadow_offset = Vector2(0, 1)

	_hover_style = _normal_style.duplicate()
	_hover_style.bg_color = Color("#463d57")
	_hover_style.border_color = Color("#917f5e")

	_flash_style = StyleBoxFlat.new()
	_flash_style.bg_color = COLOR_KEY_FLASH
	_flash_style.border_color = COLOR_KEY_FLASH_BORDER
	_flash_style.set_border_width_all(2)
	_flash_style.border_width_bottom = 2
	_flash_style.set_corner_radius_all(4)

	_back_style = StyleBoxFlat.new()
	_back_style.bg_color = Color("#572433")
	_back_style.border_color = Color("#96495f")
	_back_style.set_border_width_all(2)
	_back_style.border_width_bottom = 5
	_back_style.set_corner_radius_all(4)

	_back_hover_style = _back_style.duplicate()
	_back_hover_style.bg_color = Color("#703043")

	_ult_idle_style = StyleBoxFlat.new()
	_ult_idle_style.bg_color = Color(0.12, 0.09, 0.16, 0.0)
	_ult_idle_style.border_color = Color("#6e5a3e")
	_ult_idle_style.set_border_width_all(2)
	_ult_idle_style.set_corner_radius_all(4)

	_ult_ready_style = StyleBoxFlat.new()
	_ult_ready_style.bg_color = Color("#e09924")
	_ult_ready_style.border_color = Color("#fff2b2")
	_ult_ready_style.set_border_width_all(2)
	_ult_ready_style.border_width_bottom = 4
	_ult_ready_style.set_corner_radius_all(4)


func _build_ui() -> void:
	# Rich wooden fantasy keyboard frame with carved bevel
	var bg: Panel = Panel.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = COLOR_WOOD_DARK
	bg_style.border_color = COLOR_WOOD_TRIM
	bg_style.set_border_width_all(4)
	bg_style.border_width_top = 5
	bg.add_theme_stylebox_override("panel", bg_style)
	add_child(bg)

	# Recessed stone keybed panel (auto-stretches to any keyboard height)
	var bed: Panel = Panel.new()
	bed.set_anchors_preset(Control.PRESET_FULL_RECT)
	bed.offset_left = 5.0
	bed.offset_top = 6.0
	bed.offset_right = -5.0
	bed.offset_bottom = -6.0
	var bed_style: StyleBoxFlat = StyleBoxFlat.new()
	bed_style.bg_color = Color("#1d1624")
	bed_style.border_color = COLOR_WOOD_INNER
	bed_style.set_border_width_all(2)
	bed_style.set_corner_radius_all(3)
	bed.add_theme_stylebox_override("panel", bed_style)
	add_child(bed)

	var main_vbox: VBoxContainer = VBoxContainer.new()
	main_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_vbox.offset_left = 5.0
	main_vbox.offset_top = 8.0
	main_vbox.offset_right = -5.0
	main_vbox.offset_bottom = -8.0
	main_vbox.add_theme_constant_override("separation", 5)
	add_child(main_vbox)

	# Typing preview strip + integrated ULT charge bar button
	var strip: HBoxContainer = HBoxContainer.new()
	strip.custom_minimum_size = Vector2(0, 28)
	strip.add_theme_constant_override("separation", 6)
	main_vbox.add_child(strip)

	var preview_panel: PanelContainer = PanelContainer.new()
	preview_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pv_style: StyleBoxFlat = StyleBoxFlat.new()
	pv_style.bg_color = Color("#100b17")
	pv_style.border_color = Color("#8f6d3f")
	pv_style.set_border_width_all(2)
	pv_style.set_corner_radius_all(4)
	pv_style.content_margin_left = 10
	pv_style.content_margin_right = 10
	preview_panel.add_theme_stylebox_override("panel", pv_style)
	strip.add_child(preview_panel)

	_preview_label = Label.new()
	_preview_label.text = "_"
	_preview_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_preview_label.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_preview_label.add_theme_font_size_override("font_size", 16)
	_preview_label.add_theme_color_override("font_color", Color("#ffd54a"))
	preview_panel.add_child(_preview_label)

	# ULT progress button wrapper
	var ult_wrap: Control = Control.new()
	ult_wrap.custom_minimum_size = Vector2(92, 31)
	strip.add_child(ult_wrap)

	var ult_bg: ColorRect = ColorRect.new()
	ult_bg.color = Color("#241a2b")
	ult_bg.position = Vector2(0, 0)
	ult_bg.size = Vector2(92, 31)
	ult_wrap.add_child(ult_bg)

	_ult_fill = ColorRect.new()
	_ult_fill.color = Color("#d98b1e")
	_ult_fill.position = Vector2(2, 2)
	_ult_fill.size = Vector2(0, 27)
	ult_wrap.add_child(_ult_fill)

	_ult_button = Button.new()
	_ult_button.text = "ULT 0%"
	_ult_button.position = Vector2(0, 0)
	_ult_button.size = Vector2(92, 31)
	_ult_button.focus_mode = Control.FOCUS_NONE
	_ult_button.add_theme_font_size_override("font_size", 11)
	_ult_button.add_theme_stylebox_override("normal", _ult_idle_style)
	_ult_button.add_theme_stylebox_override("hover", _ult_idle_style)
	_ult_button.add_theme_stylebox_override("pressed", _flash_style)
	_ult_button.add_theme_color_override("font_color", Color("#ebe0f5"))
	_ult_button.button_down.connect(_on_ult_button_down)
	ult_wrap.add_child(_ult_button)

	# Key rows (bigger, easier-to-tap keys; no backspace button)
	var rows_vbox: VBoxContainer = VBoxContainer.new()
	rows_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows_vbox.add_theme_constant_override("separation", 5)
	main_vbox.add_child(rows_vbox)

	for row_idx in range(ROWS.size()):
		var row_str: String = str(ROWS[row_idx])
		var hbox: HBoxContainer = HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.add_theme_constant_override("separation", 2)
		hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		rows_vbox.add_child(hbox)

		# Uniform phone-standard QWERTY key width (Gboard/iOS stagger)
		var key_w: float = 33.0
		for i in range(row_str.length()):
			var letter: String = row_str[i]
			var k_norm: StyleBoxFlat = _normal_style
			var k_hov: StyleBoxFlat = _hover_style
			var rune_id: String = ""
			if PlayerProfile.equipped_runes.has(letter):
				rune_id = str(PlayerProfile.equipped_runes[letter])
				var rdata: Dictionary = PlayerProfile.RUNE_DATA.get(rune_id, PlayerProfile.RUNE_DATA["fire"])
				k_norm = _normal_style.duplicate()
				k_norm.bg_color = Color(str(rdata["bg"]))
				k_norm.border_color = Color(str(rdata["border"]))
				k_hov = k_norm.duplicate()
				k_hov.bg_color = k_norm.bg_color.lightened(0.18)
				_rune_styles[letter] = k_norm
			var btn: Button = _create_key_button(letter, key_w, k_norm, k_hov)
			if not rune_id.is_empty():
				var r_path: String = "res://assets/sprites/runes/rune_%s.png" % rune_id
				if ResourceLoader.exists(r_path):
					var ric: TextureRect = TextureRect.new()
					ric.texture = load(r_path)
					ric.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					ric.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					ric.position = Vector2(key_w - 13.0, 2.0)
					ric.size = Vector2(11.0, 11.0)
					ric.mouse_filter = Control.MOUSE_FILTER_IGNORE
					btn.add_child(ric)
			btn.button_down.connect(_on_letter_down.bind(letter))
			hbox.add_child(btn)
			_buttons[letter] = btn


func _create_key_button(label_text: String, min_w: float, style: StyleBoxFlat, hover_st: StyleBoxFlat) -> Button:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(min_w, 46)
	btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 17)
	btn.add_theme_color_override("font_color", Color("#f8f3e8"))
	btn.add_theme_color_override("font_hover_color", Color("#fff2b2"))
	btn.add_theme_color_override("font_pressed_color", Color("#211406"))
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_stylebox_override("hover", hover_st)
	btn.add_theme_stylebox_override("pressed", _flash_style)
	btn.add_theme_stylebox_override("focus", style)
	return btn


func _build_key_popup() -> void:
	_key_popup = PanelContainer.new()
	_key_popup.visible = false
	_key_popup.z_index = 20
	_key_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_key_popup.size = Vector2(44.0, 46.0)
	var st: StyleBoxFlat = StyleBoxFlat.new()
	st.bg_color = Color("#3a2b4d")
	st.border_color = COLOR_BRASS_HI
	st.set_border_width_all(2)
	st.set_corner_radius_all(6)
	st.shadow_color = Color(0, 0, 0, 0.55)
	st.shadow_size = 4
	_key_popup.add_theme_stylebox_override("panel", st)
	add_child(_key_popup)

	_key_popup_label = Label.new()
	_key_popup_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_key_popup_label.vertical_alignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER
	_key_popup_label.add_theme_font_size_override("font_size", 24)
	_key_popup_label.add_theme_color_override("font_color", Color("#ffe596"))
	_key_popup_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_key_popup.add_child(_key_popup_label)


func _show_key_popup(letter: String) -> void:
	if _key_popup == null or not _buttons.has(letter):
		return
	var btn: Button = _buttons[letter]
	var local_pos: Vector2 = btn.global_position - global_position
	var px: float = clampf(local_pos.x + (btn.size.x - 44.0) * 0.5, 4.0, 312.0)
	var py: float = local_pos.y - 50.0
	_key_popup.position = Vector2(px, py)
	_key_popup_label.text = letter
	_key_popup.visible = true
	_key_popup_timer = 0.14


func _on_letter_down(letter: String) -> void:
	if _is_mobile:
		Input.vibrate_handheld(16)
	_show_key_popup(letter)
	highlight_key(letter)
	emit_signal("key_pressed", letter)


func _on_clear_down() -> void:
	emit_signal("clear_pressed")


func _on_ult_button_down() -> void:
	if _ult_ready:
		emit_signal("ult_pressed")


func highlight_key(key: String) -> void:
	var k: String = key.to_upper()
	if not _buttons.has(k):
		return
	var btn: Button = _buttons[k]
	btn.add_theme_stylebox_override("normal", _flash_style)
	btn.add_theme_color_override("font_color", Color("#1e1206"))
	_flash_timers[k] = 0.12


func set_preview_text(typed: String, has_error: bool = false) -> void:
	if typed.is_empty():
		_preview_label.text = "_"
	else:
		_preview_label.text = typed + "_"
	_preview_label.add_theme_color_override(
		"font_color",
		Color("#ff5c5c") if has_error else Color("#ffd54a")
	)


func set_ult_charge(charge_percent: float) -> void:
	_ult_charge = clampf(charge_percent, 0.0, 100.0)
	_ult_ready = _ult_charge >= 100.0
	if _ult_fill:
		_ult_fill.size.x = 88.0 * (_ult_charge / 100.0)
	if _ult_ready:
		_ult_button.text = "★ ULT ★"
		_ult_button.add_theme_stylebox_override("normal", _ult_ready_style)
		_ult_button.add_theme_stylebox_override("hover", _ult_ready_style)
		_ult_button.add_theme_color_override("font_color", Color("#1f1306"))
	else:
		_ult_button.text = "ULT %d%%" % int(_ult_charge)
		_ult_button.add_theme_stylebox_override("normal", _ult_idle_style)
		_ult_button.add_theme_stylebox_override("hover", _ult_idle_style)
		_ult_button.add_theme_color_override("font_color", Color("#ebe0f5"))
