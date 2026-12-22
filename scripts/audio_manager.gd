extends Node

const BGM_PATHS: Dictionary = {
	"lobby": "res://assets/audio/bgm/bgm_lobby.mp3",
	"combat": "res://assets/audio/bgm/bgm_combat.mp3",
	"boss": "res://assets/audio/bgm/bgm_boss.mp3",
}

var _bgm_player: AudioStreamPlayer = null
var _current_track: String = ""
var _bgm_muted: bool = false
var _bgm_volume_db: float = -6.0
var _fade_tween: Tween = null


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "Master"
	_bgm_player.volume_db = _bgm_volume_db
	add_child(_bgm_player)


func play_bgm(track_name: String) -> void:
	if track_name == _current_track and _bgm_player.playing:
		return
	if not BGM_PATHS.has(track_name):
		return
	var path: String = str(BGM_PATHS[track_name])
	if not ResourceLoader.exists(path):
		return

	var stream: AudioStream = load(path) as AudioStream
	if stream == null:
		return
	if stream is AudioStreamMP3:
		var mp3_stream: AudioStreamMP3 = stream as AudioStreamMP3
		mp3_stream.loop = true

	_current_track = track_name
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()

	var target_db: float = -80.0 if _bgm_muted else _bgm_volume_db
	_bgm_player.stream = stream
	_bgm_player.volume_db = -40.0 if not _bgm_muted else -80.0
	_bgm_player.play()

	if not _bgm_muted:
		_fade_tween = create_tween()
		_fade_tween.tween_property(_bgm_player, "volume_db", target_db, 0.45)


func stop_bgm() -> void:
	_current_track = ""
	if _bgm_player != null:
		_bgm_player.stop()


func set_bgm_muted(muted: bool) -> void:
	_bgm_muted = muted
	if _bgm_player != null:
		_bgm_player.volume_db = -80.0 if _bgm_muted else _bgm_volume_db


func is_bgm_muted() -> bool:
	return _bgm_muted
