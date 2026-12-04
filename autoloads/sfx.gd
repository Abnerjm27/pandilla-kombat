class_name Sfx
extends Node
## Sistema global de efectos de sonido (SFX) y música de fondo (BGM) con pool de reproductores.

const SOUND_FILES := [
	"whoosh_light",
	"whoosh_heavy",
	"hit_light",
	"hit_heavy",
	"block",
	"jump",
	"proj_code",
	"proj_card",
	"teleport",
	"powerup",
	"puddle_splash",
	"trap_set",
	"trap_boom",
	"domain_activate",
	"ko",
	"round_start",
	"ui_hover",
	"ui_click",
	"bgm_menu",
	"bgm_fight",
]

static var _inst: Sfx = null

var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _pool_idx: int = 0
var _bgm_player: AudioStreamPlayer
var _current_bgm: String = ""
var _bgm_base_vol: float = -6.0
var _duck_tween: Tween = null


func _ready() -> void:
	_inst = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	for sname in SOUND_FILES:
		for ext: String in [".ogg", ".mp3", ".wav"]:
			var path := "res://assets/sfx/%s%s" % [sname, ext]
			if ResourceLoader.exists(path):
				var st := load(path) as AudioStream
				if st is AudioStreamOggVorbis and sname.begins_with("bgm_"):
					(st as AudioStreamOggVorbis).loop = true
				_streams[sname] = st
				break

	var sfx_bus := "Efectos" if AudioServer.get_bus_index("Efectos") >= 0 else "Master"
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = sfx_bus
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_pool.append(p)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "Musica" if AudioServer.get_bus_index("Musica") >= 0 else "Master"
	_bgm_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_player.finished.connect(func() -> void:
		if not _current_bgm.is_empty():
			_bgm_player.play())
	add_child(_bgm_player)


func _stop_all_audio() -> void:
	_current_bgm = ""
	if _duck_tween != null:
		_duck_tween.kill()
		_duck_tween = null
	if _bgm_player != null:
		_bgm_player.stop()
		_bgm_player.stream = null
	for p in _pool:
		if is_instance_valid(p):
			p.stop()
			p.stream = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_stop_all_audio()


func _exit_tree() -> void:
	if _inst == self:
		_inst = null
	_stop_all_audio()
	_pool.clear()
	_streams.clear()


static func play(sound_name: String, vol_db: float = 0.0, pitch_var: float = 0.06) -> void:
	if _inst == null:
		return
	_inst._play_local(sound_name, vol_db, pitch_var)


static func play_bgm(bgm_name: String, vol_db: float = -6.0) -> void:
	if _inst == null:
		return
	_inst._play_bgm_local(bgm_name, vol_db)


func _play_local(sound_name: String, vol_db: float, pitch_var: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var stream: AudioStream = _streams.get(sound_name, null)
	if stream == null or _pool.is_empty():
		return
	var p := _pool[_pool_idx]
	_pool_idx = (_pool_idx + 1) % _pool.size()
	p.stream = stream
	p.volume_db = vol_db
	p.pitch_scale = 1.0 + (randf_range(-pitch_var, pitch_var) if pitch_var > 0.0 else 0.0)
	p.play()


func _play_bgm_local(bgm_name: String, vol_db: float) -> void:
	_bgm_base_vol = vol_db
	if _current_bgm == bgm_name and _bgm_player.playing:
		return
	var stream: AudioStream = _streams.get(bgm_name, null)
	if stream == null:
		return
	_current_bgm = bgm_name
	if DisplayServer.get_name() == "headless":
		return
	_bgm_player.stream = stream
	_bgm_player.volume_db = vol_db
	_bgm_player.play()


static func set_bgm_duck(ducked: bool) -> void:
	if _inst == null:
		return
	_inst._set_bgm_duck_local(ducked)


func _set_bgm_duck_local(ducked: bool) -> void:
	if _bgm_player == null:
		return
	if _duck_tween != null:
		_duck_tween.kill()
	var target_db: float = -20.0 if ducked else _bgm_base_vol
	_duck_tween = create_tween()
	_duck_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_duck_tween.tween_property(_bgm_player, "volume_db", target_db, 0.25)
