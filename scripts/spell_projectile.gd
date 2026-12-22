extends Node2D

const SpriteHelper := preload("res://scripts/sprite_helper.gd")

var _sprite: AnimatedSprite2D
var _target_node: Node2D
var _target_pos: Vector2
var _color: Color = Color("#ff8f33")
var _on_hit: Callable
var _speed: float = 640.0
var _impacted: bool = false


func _ready() -> void:
	_sprite = AnimatedSprite2D.new()
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_sprite.material = mat

	var sf: SpriteFrames = SpriteFrames.new()
	SpriteHelper.add_strip_anim(sf, "fly", "res://assets/sprites/vfx/fireball_fly.png", 48, 14.0, true)
	SpriteHelper.add_strip_anim(sf, "explode", "res://assets/sprites/vfx/fireball_explode.png", 72, 16.0, false)
	_sprite.sprite_frames = sf
	_sprite.animation_finished.connect(_on_anim_finished)
	if sf.has_animation("fly") and sf.get_frame_count("fly") > 0:
		_sprite.play("fly")
	add_child(_sprite)


func setup(start_pos: Vector2, target_node: Node2D, color: Color, on_hit: Callable) -> void:
	position = start_pos
	_target_node = target_node
	_target_pos = target_node.position if is_instance_valid(target_node) else start_pos + Vector2(120, 0)
	_color = color
	_on_hit = on_hit
	rotation = (_target_pos - position).angle()


func _on_anim_finished() -> void:
	if _impacted:
		queue_free()


func _process(delta: float) -> void:
	if _impacted:
		return

	if is_instance_valid(_target_node):
		_target_pos = _target_node.position

	var to_target: Vector2 = _target_pos - position
	var dist: float = to_target.length()
	if dist <= _speed * delta or dist < 12.0:
		position = _target_pos
		rotation = 0.0
		_impacted = true
		if _on_hit.is_valid():
			_on_hit.call()
		if _sprite and _sprite.sprite_frames.has_animation("explode") and _sprite.sprite_frames.get_frame_count("explode") > 0:
			_sprite.play("explode")
		else:
			queue_free()
		return

	rotation = to_target.angle()
	position += to_target.normalized() * _speed * delta
