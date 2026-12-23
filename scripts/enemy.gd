extends Node2D

signal attacked_hero(enemy)

const SpriteHelper := preload("res://scripts/sprite_helper.gd")

var enemy_type: String = "slime"
var word: String = "FIRE"
var typed_count: int = 0
var hp: int = 1
var max_hp: int = 1
var slot_index: int = -1
var slot_pos: Vector2 = Vector2(236, 344)
var attack_interval: float = 7.0
var attack_timer: float = 0.0
var gold_reward: int = 10
var is_targeted: bool = false
var slow_timer: float = 0.0
var hit_flash_timer: float = 0.0
var shake_timer: float = 0.0

var _arrived: bool = false
var _lunge_timer: float = 0.0
var _knock_offset: float = 0.0
var _anim_time: float = 0.0
var _dead: bool = false
var _dying: bool = false

var _sprite: AnimatedSprite2D
var _banner_panel: PanelContainer
var _banner_label: RichTextLabel
var _banner_normal_style: StyleBoxFlat
var _banner_target_style: StyleBoxFlat
var _pointer_label: Label


func _ready() -> void:
	_build_sprite()
	_build_banner()
	_refresh_sprite_frames()
	_refresh_banner()


func _build_sprite() -> void:
	_sprite = AnimatedSprite2D.new()
	_sprite.animation_finished.connect(_on_sprite_anim_finished)
	add_child(_sprite)


func _refresh_sprite_frames() -> void:
	if not _sprite:
		return
	var sf: SpriteFrames = SpriteFrames.new()
	if enemy_type == "slime":
		SpriteHelper.add_strip_anim(sf, "idle", "res://assets/sprites/enemies/slime_idle.png", 56, 7.0, true)
		SpriteHelper.add_strip_anim(sf, "attack", "res://assets/sprites/enemies/slime_attack.png", 56, 13.0, false)
		SpriteHelper.add_strip_anim(sf, "die", "res://assets/sprites/enemies/slime_die.png", 56, 12.0, false)
		_sprite.position = Vector2(0.0, 2.0)
		_sprite.scale = Vector2(0.95, 0.95)
		_sprite.flip_h = true
	elif enemy_type == "goblin":
		SpriteHelper.add_strip_anim(sf, "idle", "res://assets/sprites/enemies/goblin_idle.png", 64, 7.5, true)
		SpriteHelper.add_strip_anim(sf, "attack", "res://assets/sprites/enemies/goblin_attack.png", 64, 14.0, false)
		SpriteHelper.add_strip_anim(sf, "die", "res://assets/sprites/enemies/goblin_die.png", 64, 11.0, false)
		_sprite.position = Vector2(0.0, -2.0)
		_sprite.scale = Vector2(0.98, 0.98)
		_sprite.flip_h = false
	elif enemy_type == "skeleton":
		SpriteHelper.add_strip_anim(sf, "idle", "res://assets/sprites/enemies/skeleton_idle.png", 64, 7.0, true)
		SpriteHelper.add_strip_anim(sf, "attack", "res://assets/sprites/enemies/skeleton_attack.png", 64, 13.0, false)
		SpriteHelper.add_strip_anim(sf, "die", "res://assets/sprites/enemies/skeleton_die.png", 64, 11.0, false)
		_sprite.position = Vector2(0.0, -2.0)
		_sprite.scale = Vector2(1.0, 1.0)
		_sprite.flip_h = false
	else:
		SpriteHelper.add_strip_anim(sf, "idle", "res://assets/sprites/enemies/boss_idle.png", 112, 7.0, true)
		SpriteHelper.add_strip_anim(sf, "attack", "res://assets/sprites/enemies/boss_attack.png", 112, 12.0, false)
		SpriteHelper.add_strip_anim(sf, "die", "res://assets/sprites/enemies/boss_die.png", 112, 11.0, false)
		_sprite.position = Vector2(0.0, -18.0)
		_sprite.scale = Vector2(1.02, 1.02)
		_sprite.flip_h = true

	_sprite.sprite_frames = sf
	if sf.has_animation("idle") and sf.get_frame_count("idle") > 0:
		_sprite.play("idle")


func _on_sprite_anim_finished() -> void:
	if _dying:
		queue_free()
	elif _sprite and _sprite.animation == "attack":
		_sprite.play("idle")


func _build_banner() -> void:
	_banner_normal_style = StyleBoxFlat.new()
	_banner_normal_style.bg_color = Color(0.08, 0.06, 0.12, 0.92)
	_banner_normal_style.border_color = Color("#5a4a6e")
	_banner_normal_style.set_border_width_all(1)
	_banner_normal_style.set_corner_radius_all(3)
	_banner_normal_style.content_margin_left = 6
	_banner_normal_style.content_margin_right = 6
	_banner_normal_style.content_margin_top = 2
	_banner_normal_style.content_margin_bottom = 2

	_banner_target_style = StyleBoxFlat.new()
	_banner_target_style.bg_color = Color(0.16, 0.10, 0.04, 0.96)
	_banner_target_style.border_color = Color("#ffd54a")
	_banner_target_style.set_border_width_all(2)
	_banner_target_style.set_corner_radius_all(3)
	_banner_target_style.content_margin_left = 6
	_banner_target_style.content_margin_right = 6
	_banner_target_style.content_margin_top = 2
	_banner_target_style.content_margin_bottom = 2

	_banner_panel = PanelContainer.new()
	_banner_panel.add_theme_stylebox_override("panel", _banner_normal_style)
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_banner_panel)

	_banner_label = RichTextLabel.new()
	_banner_label.bbcode_enabled = true
	_banner_label.fit_content = true
	_banner_label.scroll_active = false
	_banner_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_label.add_theme_font_size_override("normal_font_size", 11)
	_banner_label.add_theme_font_size_override("bold_font_size", 11)
	_banner_panel.add_child(_banner_label)

	_pointer_label = Label.new()
	_pointer_label.text = "▼"
	_pointer_label.visible = false
	_pointer_label.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	_pointer_label.add_theme_font_size_override("font_size", 11)
	_pointer_label.add_theme_color_override("font_color", Color("#ffd54a"))
	_pointer_label.position = Vector2(-8, -68)
	_pointer_label.size = Vector2(16, 14)
	add_child(_pointer_label)


func setup(type: String, word_str: String, atk_interval: float, hp_val: int, reward: int, target_slot: Vector2, s_idx: int) -> void:
	enemy_type = type
	word = word_str.to_upper()
	typed_count = 0
	attack_interval = maxf(2.6, atk_interval)
	attack_timer = 0.0
	hp = hp_val
	max_hp = hp_val
	gold_reward = reward
	slot_pos = target_slot
	slot_index = s_idx
	position = Vector2(405.0, target_slot.y)
	_arrived = false
	if is_node_ready():
		_refresh_sprite_frames()
		_refresh_banner()
		queue_redraw()


func set_word(word_str: String) -> void:
	word = word_str.to_upper()
	typed_count = 0
	_word_age = 0.0
	if _banner_panel:
		_banner_panel.modulate.a = 1.0
	_refresh_banner()


var is_rift_boss: bool = false
var rift_curse: String = ""
var _word_age: float = 0.0


func set_rift_curse(curse: String) -> void:
	is_rift_boss = true
	rift_curse = curse
	_word_age = 0.0
	if curse == "speed":
		attack_interval = maxf(2.4, attack_interval * 0.65)
	if _sprite:
		_sprite.modulate = Color(1.15, 0.82, 1.28, 1.0)
	_refresh_banner()


func set_targeted(val: bool) -> void:
	is_targeted = val
	_refresh_banner()


func advance_letter() -> bool:
	if typed_count < word.length():
		typed_count += 1
	_refresh_banner()
	return typed_count >= word.length()


func get_typed_prefix() -> String:
	return word.substr(0, typed_count)


func next_expected_letter() -> String:
	if typed_count < word.length():
		return word[typed_count]
	return ""


func get_attack_progress() -> float:
	return clampf(attack_timer / attack_interval, 0.0, 1.0)


func apply_slow(duration: float) -> void:
	slow_timer = maxf(slow_timer, duration)


func shake_error() -> void:
	shake_timer = 0.22


func take_hit(dmg: int) -> bool:
	if _dead:
		return false
	hp -= dmg
	hit_flash_timer = 0.16
	_knock_offset = 10.0 if enemy_type == "boss" else 14.0
	attack_timer = maxf(0.0, attack_timer - (0.6 if enemy_type == "boss" else 1.2))
	if hp <= 0:
		_dead = true
		return true
	return false


func play_die_and_free() -> void:
	_dead = true
	_dying = true
	if _banner_panel:
		_banner_panel.visible = false
	if _pointer_label:
		_pointer_label.visible = false
	if _sprite and _sprite.sprite_frames.has_animation("die") and _sprite.sprite_frames.get_frame_count("die") > 0:
		_sprite.stop()
		_sprite.play("die")
		queue_redraw()
	else:
		queue_free()


func is_dead() -> bool:
	return _dead


func _process(delta: float) -> void:
	_anim_time += delta

	if _dying:
		queue_redraw()
		return

	if hit_flash_timer > 0.0:
		hit_flash_timer -= delta
	if _knock_offset > 0.0:
		_knock_offset = maxf(0.0, _knock_offset - delta * 60.0)

	# Tint sprite cleanly for hit flash / frost slow
	if _sprite:
		if hit_flash_timer > 0.0:
			_sprite.modulate = Color(2.2, 2.2, 2.2, 1.0)
		elif slow_timer > 0.0:
			_sprite.modulate = Color(0.65, 0.92, 1.3, 1.0)
		else:
			_sprite.modulate = Color(1, 1, 1, 1)

	if not _arrived:
		var dx: float = position.x - slot_pos.x
		var step: float = 230.0 * delta
		if dx <= step:
			position.x = slot_pos.x
			position.y = slot_pos.y
			_arrived = true
		else:
			position.x -= step
			position.y = slot_pos.y
	else:
		var rate: float = 1.0
		if slow_timer > 0.0:
			slow_timer -= delta
			rate = 0.45
		attack_timer += delta * rate
		if attack_timer >= attack_interval:
			attack_timer = 0.0
			_lunge_timer = 0.28
			if _sprite and _sprite.sprite_frames.has_animation("attack"):
				_sprite.stop()
				_sprite.play("attack")
			emit_signal("attacked_hero", self)

		var lunge_off: float = 0.0
		if _lunge_timer > 0.0:
			_lunge_timer -= delta
			lunge_off = -sin((_lunge_timer / 0.28) * PI) * 28.0

		var shake_off: float = 0.0
		if shake_timer > 0.0:
			shake_timer -= delta
			shake_off = sin(_anim_time * 75.0) * 4.0

		position.x = clampf(slot_pos.x + lunge_off + _knock_offset + shake_off, 120.0, 344.0)
		position.y = slot_pos.y

	var y_off: float = -82.0 if enemy_type == "boss" else -48.0
	_banner_panel.position = Vector2(-_banner_panel.size.x * 0.5, y_off)
	if rift_curse == "phantom":
		_word_age += delta
		if _word_age > 1.5:
			_banner_panel.modulate.a = maxf(0.05, 1.0 - (_word_age - 1.5) * 1.4)
		else:
			_banner_panel.modulate.a = 1.0
	_pointer_label.visible = is_targeted
	_pointer_label.position = Vector2(-8.0, y_off - 14.0 + sin(_anim_time * 10.0) * 2.0)

	queue_redraw()


func _reverse_str(s: String) -> String:
	var out: String = ""
	for i in range(s.length() - 1, -1, -1):
		out += s[i]
	return out


func _refresh_banner() -> void:
	if not _banner_label:
		return
	var done_part: String = word.substr(0, typed_count)
	var rest_part: String = word.substr(typed_count)
	if rift_curse == "mirror":
		var rev_rest: String = _reverse_str(rest_part)
		var rev_done: String = _reverse_str(done_part)
		if done_part.length() > 0:
			_banner_label.text = "[center][b][color=#d9a6ff]%s[/color][color=#ffd54a]%s[/color][/b][/center]" % [rev_rest, rev_done]
		else:
			_banner_label.text = "[center][b][color=#d9a6ff]%s[/color][/b][/center]" % rev_rest
	else:
		if done_part.length() > 0:
			_banner_label.text = "[center][b][color=#ffd54a]%s[/color][color=#ffffff]%s[/color][/b][/center]" % [done_part, rest_part]
		else:
			_banner_label.text = "[center][b][color=#ffffff]%s[/color][/b][/center]" % rest_part
	_banner_panel.add_theme_stylebox_override(
		"panel",
		_banner_target_style if is_targeted else _banner_normal_style
	)
	_banner_panel.reset_size()


func _draw() -> void:
	if _dying:
		return

	# Ground shadow
	var sh_w: float = 54.0 if enemy_type == "boss" else 34.0
	var sh_y: float = 34.0 if enemy_type == "boss" else 26.0
	draw_rect(Rect2(-sh_w * 0.5, sh_y, sh_w, 6.0), Color(0, 0, 0, 0.42))

	# Attack-timer progress bar beneath feet
	var bar_w: float = 52.0 if enemy_type == "boss" else 36.0
	var bar_h: float = 5.0
	var bar_y: float = sh_y + 8.0
	var prog: float = get_attack_progress()
	draw_rect(Rect2(-bar_w * 0.5 - 1.0, bar_y - 1.0, bar_w + 2.0, bar_h + 2.0), Color("#140f1c"))
	draw_rect(Rect2(-bar_w * 0.5, bar_y, bar_w, bar_h), Color("#2b1c26"))
	var bar_col: Color = Color("#ff9f2e")
	if prog > 0.72:
		bar_col = Color("#ff2e43") if int(_anim_time * 12.0) % 2 == 0 else Color("#ff785a")
	draw_rect(Rect2(-bar_w * 0.5, bar_y, bar_w * prog, bar_h), bar_col)

	# Boss HP pips below timer bar
	if enemy_type == "boss":
		var total_w: float = float(max_hp) * 9.0
		for i in range(max_hp):
			var pip_col: Color = Color("#ff4757") if i < hp else Color("#33222b")
			draw_rect(Rect2(-total_w * 0.5 + float(i) * 9.0, bar_y + 8.0, 7.0, 4.0), pip_col)
