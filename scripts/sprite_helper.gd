extends RefCounted


static func add_strip_anim(sf: SpriteFrames, anim_name: String, path: String, frame_w: int, fps: float, loop: bool) -> void:
	if not ResourceLoader.exists(path):
		return
	var tex: Texture2D = load(path)
	if tex == null:
		return
	var total_w: int = tex.get_width()
	var frame_h: int = tex.get_height()
	var count: int = maxi(1, int(total_w / frame_w))
	if not sf.has_animation(anim_name):
		sf.add_animation(anim_name)
	sf.set_animation_speed(anim_name, fps)
	sf.set_animation_loop(anim_name, loop)
	for i in range(count):
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(i * frame_w, 0, frame_w, frame_h)
		sf.add_frame(anim_name, atlas)
