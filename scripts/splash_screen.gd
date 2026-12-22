extends Control

const TARGET_SCENE: String = "res://scenes/start_screen.tscn"
const STUDIO_LOGO_PATH: String = "res://assets/munjo_logo.png"
const GAME_ICON_PATH: String = "res://assets/icon.png"

var _studio_box: Control = null
var _loading_box: Control = null
var _bar_fill: ColorRect = null
var _percent_label: Label = null
var _status_label: Label = null

var _loading_active: bool = false
var _display_progress: float = 0.0
var _real_progress: float = 0.0
var _load_started: bool = false
var _transitioning: bool = false
var _bar_max_w: float = 236.0


func _ready() -> void:
	_build_ui()
	_run_studio_intro()


func _build_ui() -> void:
	# Pure dark background (#08080c) covering 100% of any phone screen
	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#08080c")
	add_child(bg)

	# --- Phase 1: MunJo Studio Intro ---
	_studio_box = Control.new()
	_studio_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_studio_box.modulate = Color(1.0, 1.0, 1.0, 0.0)
	add_child(_studio_box)

	var studio_center: CenterContainer = CenterContainer.new()
	studio_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_studio_box.add_child(studio_center)

	var studio_vbox: VBoxContainer = VBoxContainer.new()
	studio_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	studio_vbox.add_theme_constant_override("separation", 10)
	studio_center.add_child(studio_vbox)

	var studio_rect: TextureRect = TextureRect.new()
	studio_rect.custom_minimum_size = Vector2(210.0, 210.0)
	studio_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	studio_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(STUDIO_LOGO_PATH):
		studio_rect.texture = load(STUDIO_LOGO_PATH) as Texture2D
	studio_vbox.add_child(studio_rect)

	var present_lbl: Label = Label.new()
	present_lbl.text = "PRESENTS"
	present_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	present_lbl.add_theme_font_size_override("font_size", 11)
	present_lbl.add_theme_color_override("font_color", Color("#9a94a8"))
	studio_vbox.add_child(present_lbl)

	# --- Phase 2: Loading Screen ---
	_loading_box = Control.new()
	_loading_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_box.visible = false
	_loading_box.modulate = Color(1.0, 1.0, 1.0, 0.0)
	add_child(_loading_box)

	var load_center: CenterContainer = CenterContainer.new()
	load_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_box.add_child(load_center)

	var load_vbox: VBoxContainer = VBoxContainer.new()
	load_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	load_vbox.add_theme_constant_override("separation", 14)
	load_center.add_child(load_vbox)

	var game_logo: TextureRect = TextureRect.new()
	game_logo.custom_minimum_size = Vector2(128.0, 128.0)
	game_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	game_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(GAME_ICON_PATH):
		game_logo.texture = load(GAME_ICON_PATH) as Texture2D
	load_vbox.add_child(game_logo)

	var title_lbl: Label = Label.new()
	title_lbl.text = "FANTASY TYPING"
	title_lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 20)
	title_lbl.add_theme_color_override("font_color", Color("#ffd859"))
	load_vbox.add_child(title_lbl)

	# Pixel loading bar frame
	var bar_holder: Control = Control.new()
	bar_holder.custom_minimum_size = Vector2(244.0, 18.0)
	load_vbox.add_child(bar_holder)

	var bar_bg: Panel = Panel.new()
	bar_bg.position = Vector2(0.0, 0.0)
	bar_bg.size = Vector2(244.0, 18.0)
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color("#14131c")
	bg_style.border_color = Color("#d9a441")
	bg_style.set_border_width_all(2)
	bg_style.set_corner_radius_all(3)
	bar_bg.add_theme_stylebox_override("panel", bg_style)
	bar_holder.add_child(bar_bg)

	_bar_fill = ColorRect.new()
	_bar_fill.position = Vector2(4.0, 4.0)
	_bar_fill.size = Vector2(0.0, 10.0)
	_bar_fill.color = Color("#f5b942")
	bar_holder.add_child(_bar_fill)

	_status_label = Label.new()
	_status_label.text = "Loading... 0%"
	_status_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 12)
	_status_label.add_theme_color_override("font_color", Color("#cfc9dc"))
	load_vbox.add_child(_status_label)


func _run_studio_intro() -> void:
	var tw: Tween = create_tween()
	tw.tween_property(_studio_box, "modulate:a", 1.0, 0.65)
	tw.tween_interval(1.15)
	tw.tween_property(_studio_box, "modulate:a", 0.0, 0.55)
	tw.tween_callback(_start_loading_phase)


func _start_loading_phase() -> void:
	_studio_box.visible = false
	_loading_box.visible = true
	_loading_active = true

	var tw: Tween = create_tween()
	tw.tween_property(_loading_box, "modulate:a", 1.0, 0.35)

	ResourceLoader.load_threaded_request(TARGET_SCENE)
	_load_started = true


func _process(delta: float) -> void:
	if not _loading_active or _transitioning:
		return

	if _load_started:
		var progress_arr: Array = []
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(TARGET_SCENE, progress_arr)
		if progress_arr.size() > 0:
			_real_progress = maxf(_real_progress, float(progress_arr[0]))
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			_real_progress = 1.0

	# Smooth visual progress so the loading bar feels responsive and clean
	var target_p: float = minf(_real_progress, 1.0)
	_display_progress = move_toward(_display_progress, target_p, delta * 1.15)
	_bar_fill.size.x = _bar_max_w * _display_progress
	_status_label.text = "Loading... %d%%" % int(round(_display_progress * 100.0))

	if _display_progress >= 0.999 and _real_progress >= 1.0:
		_transitioning = true
		var packed: PackedScene = ResourceLoader.load_threaded_get(TARGET_SCENE) as PackedScene
		var tw: Tween = create_tween()
		tw.tween_property(_loading_box, "modulate:a", 0.0, 0.25)
		tw.tween_callback(func():
			if packed != null:
				get_tree().change_scene_to_packed(packed)
			else:
				get_tree().change_scene_to_file(TARGET_SCENE)
		)
