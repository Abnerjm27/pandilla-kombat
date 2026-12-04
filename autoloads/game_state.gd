extends Node
## Estado global: selección de personajes, mapa de teclas (PC) y opciones de depuración.
## Los botones móviles se añadirán después usando las mismas acciones (p1_*, p2_*).

var p1_id: String = "c1"
var p2_id: String = "c2"
var p1_partner_id: String = "c3"
var p2_partner_id: String = "c4"
var tag_mode: bool = false
var coop_mode: bool = false
var vs_cpu: bool = false
var cpu_level: int = 2
var debug_boxes: bool = false
var music_vol: float = 0.85
var sfx_vol: float = 0.90
var story_stage: int = 0
var story_unlocked: Array[String] = ["c1", "c2"]
var story_mode: bool = false
var story_route_id: String = "c1"
var story_chapter_idx: int = 0
var story_cutscene_phase: String = "intro"
var story_stage_layers: String = ""
var story_gauntlet_ids: Array[String] = []
var story_progress: Dictionary = {}
var story_difficulty: int = 2

var arcade_mode: bool = false
var arcade_tag_mode: bool = false
var arcade_coop_mode: bool = false
var arcade_p1_id: String = "c1"
var arcade_p1_partner_id: String = "c8"
var arcade_difficulty: int = 2
var arcade_floors: Array[Dictionary] = []
var arcade_floor_idx: int = 0
var arcade_score: int = 0
var arcade_credits: int = 3
var arcade_used_continue: bool = false
var arcade_just_advanced: bool = false
var arcade_completed: bool = false
var arcade_active_mod: String = "none"
var arcade_boss_hp_mult: float = 1.0
var arcade_records: Dictionary = {}
var arcade_trophies: Array[String] = []

var tournament_mode: bool = false
var tournament_state: Dictionary = {}
var tournament_p1_label: String = ""
var tournament_p2_label: String = ""
var tournament_round_title: String = ""
var tournament_wins_needed: int = 2
var tournament_active_round: int = -1
var tournament_active_match: int = -1
var tournament_hall_of_fame: Array[Dictionary] = []

signal input_schemes_changed()
signal touch_layout_changed()

const STORY_SAVE_PATH := "user://story_save.cfg"
const ARCADE_SAVE_PATH := "user://arcade_save.cfg"
const TOURNAMENT_SAVE_PATH := "user://tournament_save.cfg"
const TOURNAMENT_ACTIVE_PATH := "user://tournament_active.cfg"
const TOUCH_LAYOUT_PATH := "user://touch_layout.cfg"
const TOUCH_PRESET_COUNT := 3
const TOUCH_PRESET_NAMES := ["1 · Clásico", "2 · Joystick", "3 · 4 Dedos"]
const ACTIONS := ["left", "right", "up", "down", "light", "heavy", "special", "domain", "block", "tag", "interact"]
const GF := preload("res://ui/gamepad_focus.gd")

const WASD_KEYS := {
	"left": [KEY_A],
	"right": [KEY_D],
	"up": [KEY_W],
	"down": [KEY_S],
	"light": [KEY_F],
	"heavy": [KEY_G],
	"special": [KEY_H],
	"block": [KEY_R],
	"domain": [KEY_T],
	"tag": [KEY_Q],
	"interact": [KEY_E],
}
const ARROW_KEYS := {
	"left": [KEY_LEFT],
	"right": [KEY_RIGHT],
	"up": [KEY_UP],
	"down": [KEY_DOWN],
	"light": [KEY_K, KEY_KP_1],
	"heavy": [KEY_L, KEY_KP_2],
	"special": [KEY_P, KEY_KP_3],
	"block": [KEY_I, KEY_KP_0, KEY_KP_4],
	"domain": [KEY_O, KEY_KP_5],
	"tag": [KEY_U, KEY_KP_6],
	"interact": [KEY_J, KEY_KP_7],
}

var test_joy_count_override: int = -1
var test_mobile_override: bool = false
var touch_active_preset: int = 0
var touch_presets: Array[Dictionary] = []
var touch_opacity: float = 0.38
var touch_scale: float = 1.0
var touch_move_mode: String = "dpad"
var touch_positions: Dictionary = {}
var selected_stage_layers: String = ""

const VERSUS_STAGES := [
	{"id": "random", "name": "ALEATORIO", "layers": "", "preview": "", "accent": "#ffd166"},
	{"id": "campus_cafe", "name": "Cafetería Campus", "layers": "res://assets/stages/campus_cafe", "preview": "res://assets/stages/campus_cafe/sky.jpg", "accent": "#f59e0b"},
	{"id": "carito_cafe", "name": "Café de Carito", "layers": "res://assets/stages/carito_cafe", "preview": "res://assets/stages/carito_cafe/sky.jpg", "accent": "#ff8fab"},
	{"id": "juls_campus", "name": "Casino · Mesa 16", "layers": "res://assets/stages/juls_campus", "preview": "res://assets/stages/juls_campus/sky.jpg", "accent": "#ef4444"},
	{"id": "story_abner_cap2", "name": "Carretera Nocturna", "layers": "res://assets/stages/story_abner_cap2", "preview": "res://assets/stages/story_abner_cap2/sky.jpg", "accent": "#fb923c"},
	{"id": "story_abner_cap3", "name": "Auditorio de Debate", "layers": "res://assets/stages/story_abner_cap3", "preview": "res://assets/stages/story_abner_cap3/sky.jpg", "accent": "#38bdf8"},
	{"id": "story_abner_cap4", "name": "Cancha Nocturna", "layers": "res://assets/stages/story_abner_cap4", "preview": "res://assets/stages/story_abner_cap4/sky.jpg", "accent": "#a855f7"},
	{"id": "story_abner_cap5", "name": "La Cantina", "layers": "res://assets/stages/story_abner_cap5", "preview": "res://assets/stages/story_abner_cap5/sky.jpg", "accent": "#f59e0b"},
	{"id": "ronald_studio", "name": "Discoteca 80s", "layers": "res://assets/stages/ronald_studio", "preview": "res://assets/stages/ronald_studio/preview.jpg", "accent": "#ec4899"},
	{"id": "profe_lab", "name": "Lab de Sistemas", "layers": "res://assets/stages/profe_lab", "preview": "res://assets/stages/profe_lab/preview.jpg", "accent": "#fbbf24"},
	{"id": "story_abner_cap10", "name": "Gimnasio Templo", "layers": "res://assets/stages/story_abner_cap10", "preview": "res://assets/stages/story_abner_cap10/sky.jpg", "accent": "#fb923c"},
	{"id": "story_abner_cap11", "name": "Santuario Celestial", "layers": "res://assets/stages/story_abner_cap11", "preview": "res://assets/stages/story_abner_cap11/sky.jpg", "accent": "#fde047"},
	{"id": "story_abner_cap12", "name": "Consejo del Parche", "layers": "res://assets/stages/story_abner_cap12", "preview": "res://assets/stages/story_abner_cap12/sky.jpg", "accent": "#c084fc"},
]


func resolve_versus_stage_layers() -> String:
	if not selected_stage_layers.is_empty():
		return selected_stage_layers
	var pool: Array[String] = []
	for st: Dictionary in VERSUS_STAGES:
		var lp := str(st.get("layers", ""))
		if not lp.is_empty():
			pool.append(lp)
	if pool.is_empty():
		return "res://assets/stages/campus_cafe"
	return pool[randi() % pool.size()]


func _ready() -> void:
	load_story_progress()
	load_arcade_progress()
	load_tournament_hall_of_fame()
	load_active_tournament()
	load_touch_layout()
	_ensure_bus("Musica")
	_ensure_bus("Efectos")
	set_music_vol(music_vol)
	set_sfx_vol(sfx_vol)
	_ensure_tag_action("p1_tag", KEY_Q)
	_ensure_tag_action("p2_tag", KEY_U)
	_ensure_tag_action("p1_interact", KEY_E)
	_ensure_tag_action("p2_interact", KEY_J)
	GF.setup_ui_actions()
	if not Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.connect(_on_joy_connection_changed)
	refresh_input_bindings()


func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	refresh_input_bindings()


func is_mobile() -> bool:
	return test_mobile_override or OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")


func should_show_touch_controls() -> bool:
	return is_mobile() and get_joypad_count() == 0


func can_play_local_2p() -> bool:
	return (not is_mobile()) or (get_joypad_count() >= 2)


func get_connected_joypad_ids() -> Array[int]:
	if test_joy_count_override >= 0:
		var mock: Array[int] = []
		for i in test_joy_count_override:
			mock.append(i)
		return mock
	return Input.get_connected_joypads()


func get_joypad_count() -> int:
	if test_joy_count_override >= 0:
		return test_joy_count_override
	return Input.get_connected_joypads().size()


func get_player_joypad_device(pid: int) -> int:
	var pads := get_connected_joypad_ids()
	if pid == 1:
		return pads[0] if pads.size() >= 1 else -1
	return pads[1] if pads.size() >= 2 else -1


func get_joypad_player(device_id: int) -> int:
	var p1_dev := get_player_joypad_device(1)
	if p1_dev >= 0 and device_id == p1_dev:
		return 1
	var p2_dev := get_player_joypad_device(2)
	if p2_dev >= 0 and device_id == p2_dev:
		return 2
	return 1 if get_joypad_count() <= 1 else 2


func get_player_input_scheme(pid: int) -> String:
	var jc := get_joypad_count()
	if pid == 1:
		if should_show_touch_controls():
			return "touch"
		return "gamepad" if jc >= 1 else "wasd"
	return "gamepad" if jc >= 2 else ("wasd" if jc == 1 else "arrows")


static func get_default_touch_positions() -> Dictionary:
	return {
		"dpad": Vector2(142.0, 568.0),
		"light": Vector2(1055.0, 595.0),
		"heavy": Vector2(1178.0, 628.0),
		"special": Vector2(1178.0, 508.0),
		"block": Vector2(1055.0, 480.0),
		"domain": Vector2(1204.0, 386.0),
		"tag": Vector2(944.0, 612.0),
		"interact": Vector2(944.0, 490.0),
		"pause": Vector2(640.0, 108.0),
	}


static func get_default_touch_preset(preset_idx: int) -> Dictionary:
	var idx := clampi(preset_idx, 0, TOUCH_PRESET_COUNT - 1)
	if idx == 1:
		return {
			"opacity": 0.32,
			"scale": 0.95,
			"move_mode": "joystick",
			"positions": {
				"dpad": Vector2(148.0, 562.0),
				"light": Vector2(1048.0, 578.0),
				"heavy": Vector2(1132.0, 646.0),
				"special": Vector2(1210.0, 568.0),
				"block": Vector2(1130.0, 492.0),
				"domain": Vector2(1206.0, 382.0),
				"tag": Vector2(938.0, 622.0),
				"interact": Vector2(942.0, 502.0),
				"pause": Vector2(640.0, 108.0),
			},
		}
	if idx == 2:
		return {
			"opacity": 0.36,
			"scale": 0.95,
			"move_mode": "joystick",
			"positions": {
				"dpad": Vector2(150.0, 564.0),
				"block": Vector2(150.0, 260.0),
				"domain": Vector2(1140.0, 250.0),
				"interact": Vector2(1015.0, 290.0),
				"light": Vector2(1038.0, 588.0),
				"heavy": Vector2(1166.0, 626.0),
				"special": Vector2(1166.0, 504.0),
				"tag": Vector2(920.0, 616.0),
				"pause": Vector2(640.0, 108.0),
			},
		}
	return {
		"opacity": 0.38,
		"scale": 1.0,
		"move_mode": "dpad",
		"positions": get_default_touch_positions(),
	}


static func _sanitize_touch_preset(preset_idx: int, raw: Dictionary) -> Dictionary:
	var base := get_default_touch_preset(preset_idx)
	var base_pos: Dictionary = base.get("positions", get_default_touch_positions())
	var raw_pos: Variant = raw.get("positions", {})
	var clean_pos: Dictionary = {}
	for k: String in base_pos.keys():
		var v: Variant = raw_pos.get(k, base_pos[k]) if raw_pos is Dictionary else base_pos[k]
		clean_pos[k] = v if v is Vector2 else base_pos[k]
	return {
		"opacity": clampf(float(raw.get("opacity", base.get("opacity", 0.38))), 0.15, 1.00),
		"scale": clampf(float(raw.get("scale", base.get("scale", 1.0))), 0.70, 1.35),
		"move_mode": "joystick" if str(raw.get("move_mode", base.get("move_mode", "dpad"))) == "joystick" else "dpad",
		"positions": clean_pos,
	}


func _ensure_touch_presets() -> void:
	if touch_presets.size() != TOUCH_PRESET_COUNT:
		touch_presets.clear()
		for i in range(TOUCH_PRESET_COUNT):
			touch_presets.append(get_default_touch_preset(i))
	touch_active_preset = clampi(touch_active_preset, 0, TOUCH_PRESET_COUNT - 1)


func _apply_active_preset_to_vars() -> void:
	_ensure_touch_presets()
	var p := _sanitize_touch_preset(touch_active_preset, touch_presets[touch_active_preset])
	touch_presets[touch_active_preset] = p
	touch_opacity = float(p.get("opacity", 0.38))
	touch_scale = float(p.get("scale", 1.0))
	touch_move_mode = str(p.get("move_mode", "dpad"))
	touch_positions = (p.get("positions", {}) as Dictionary).duplicate()


func get_touch_preset(idx: int) -> Dictionary:
	_ensure_touch_presets()
	var i := clampi(idx, 0, TOUCH_PRESET_COUNT - 1)
	return _sanitize_touch_preset(i, touch_presets[i])


func set_touch_preset(idx: int, data: Dictionary) -> void:
	_ensure_touch_presets()
	var i := clampi(idx, 0, TOUCH_PRESET_COUNT - 1)
	touch_presets[i] = _sanitize_touch_preset(i, data)
	if i == touch_active_preset:
		_apply_active_preset_to_vars()


func select_touch_preset(idx: int, persist: bool = true) -> void:
	_ensure_touch_presets()
	touch_active_preset = clampi(idx, 0, TOUCH_PRESET_COUNT - 1)
	_apply_active_preset_to_vars()
	if persist:
		save_touch_layout()
	else:
		touch_layout_changed.emit()


func get_touch_position(key: String) -> Vector2:
	var defs := get_default_touch_positions()
	var val = touch_positions.get(key, defs.get(key, Vector2(640.0, 360.0)))
	return val if val is Vector2 else defs.get(key, Vector2(640.0, 360.0))


func load_touch_layout() -> void:
	touch_active_preset = 0
	touch_presets.clear()
	for i in range(TOUCH_PRESET_COUNT):
		touch_presets.append(get_default_touch_preset(i))
	var cfg := ConfigFile.new()
	if cfg.load(TOUCH_LAYOUT_PATH) == OK:
		if cfg.has_section("presets"):
			touch_active_preset = clampi(int(cfg.get_value("presets", "active", 0)), 0, TOUCH_PRESET_COUNT - 1)
			for i in range(TOUCH_PRESET_COUNT):
				var sec := "preset_%d" % i
				var def_p := get_default_touch_preset(i)
				var def_pos: Dictionary = def_p.get("positions", get_default_touch_positions())
				if cfg.has_section(sec):
					var loaded_pos: Dictionary = {}
					for k: String in def_pos.keys():
						var v = cfg.get_value(sec, "pos_" + k, def_pos[k])
						loaded_pos[k] = v if v is Vector2 else def_pos[k]
					touch_presets[i] = _sanitize_touch_preset(i, {
						"opacity": cfg.get_value(sec, "opacity", def_p["opacity"]),
						"scale": cfg.get_value(sec, "scale", def_p["scale"]),
						"move_mode": cfg.get_value(sec, "move_mode", def_p["move_mode"]),
						"positions": loaded_pos,
					})
		else:
			# Migración limpia del formato anterior (1 solo layout) al Preset 1
			var def0 := get_default_touch_preset(0)
			var def0_pos: Dictionary = def0.get("positions", get_default_touch_positions())
			var mig_pos: Dictionary = {}
			for k: String in def0_pos.keys():
				var v = cfg.get_value("positions", k, def0_pos[k])
				mig_pos[k] = v if v is Vector2 else def0_pos[k]
			touch_presets[0] = _sanitize_touch_preset(0, {
				"opacity": cfg.get_value("style", "opacity", def0["opacity"]),
				"scale": cfg.get_value("style", "scale", def0["scale"]),
				"move_mode": cfg.get_value("style", "move_mode", def0["move_mode"]),
				"positions": mig_pos,
			})
	_apply_active_preset_to_vars()


func save_touch_layout() -> void:
	_ensure_touch_presets()
	touch_presets[touch_active_preset] = _sanitize_touch_preset(touch_active_preset, {
		"opacity": touch_opacity,
		"scale": touch_scale,
		"move_mode": touch_move_mode,
		"positions": touch_positions,
	})
	_apply_active_preset_to_vars()
	var cfg := ConfigFile.new()
	cfg.set_value("presets", "active", touch_active_preset)
	for i in range(TOUCH_PRESET_COUNT):
		var p := _sanitize_touch_preset(i, touch_presets[i])
		var sec := "preset_%d" % i
		cfg.set_value(sec, "opacity", p["opacity"])
		cfg.set_value(sec, "scale", p["scale"])
		cfg.set_value(sec, "move_mode", p["move_mode"])
		var ppos: Dictionary = p.get("positions", {})
		for k: String in ppos.keys():
			cfg.set_value(sec, "pos_" + k, ppos[k])
	cfg.save(TOUCH_LAYOUT_PATH)
	touch_layout_changed.emit()


func reset_touch_layout() -> void:
	_ensure_touch_presets()
	touch_presets[touch_active_preset] = get_default_touch_preset(touch_active_preset)
	_apply_active_preset_to_vars()
	save_touch_layout()


func refresh_input_bindings() -> void:
	var pads := get_connected_joypad_ids()
	var jc := pads.size()
	var p1_dev := pads[0] if jc >= 1 else 0
	var p2_dev := pads[1] if jc >= 2 else 1
	var p1_keys: Dictionary = {} if jc == 1 else WASD_KEYS
	var p2_keys: Dictionary = {}
	if jc == 1:
		for act: String in ACTIONS:
			var combined: Array = []
			combined.append_array(WASD_KEYS.get(act, []))
			combined.append_array(ARROW_KEYS.get(act, []))
			p2_keys[act] = combined
	else:
		p2_keys = ARROW_KEYS
	for act: String in ACTIONS:
		_set_action_keys("p1_" + act, p1_keys.get(act, []))
		_set_action_keys("p2_" + act, p2_keys.get(act, []))
		_set_action_joypad_device("p1_" + act, p1_dev)
		_set_action_joypad_device("p2_" + act, p2_dev)
	input_schemes_changed.emit()


func _set_action_joypad_device(action_name: String, dev_id: int) -> void:
	if not InputMap.has_action(action_name):
		return
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
			ev.device = dev_id


func _set_action_keys(action_name: String, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		return
	var existing := InputMap.action_get_events(action_name).duplicate()
	for ev in existing:
		if ev is InputEventKey:
			InputMap.action_erase_event(action_name, ev)
	for kc in keys:
		var kev := InputEventKey.new()
		kev.physical_keycode = int(kc) as Key
		kev.device = -1
		InputMap.action_add_event(action_name, kev)


func _ensure_extra_key(action_name: String, keycode: int) -> void:
	if not InputMap.has_action(action_name):
		return
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey and existing.physical_keycode == keycode:
			return
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	ev.device = -1
	InputMap.action_add_event(action_name, ev)


func _ensure_tag_action(action_name: String, keycode: int) -> void:
	if InputMap.has_action(action_name):
		return
	InputMap.add_action(action_name)
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	InputMap.action_add_event(action_name, ev)


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) < 0:
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, bus_name)


func set_music_vol(v: float) -> void:
	music_vol = clampf(v, 0.0, 1.0)
	_apply_bus_vol("Musica", music_vol)


func set_sfx_vol(v: float) -> void:
	sfx_vol = clampf(v, 0.0, 1.0)
	_apply_bus_vol("Efectos", sfx_vol)


static func get_difficulty_name(lvl: int) -> String:
	match clampi(lvl, 1, 4):
		1:
			return "FÁCIL"
		2:
			return "NORMAL"
		3:
			return "DIFÍCIL"
		_:
			return "IMPOSIBLE"


func _story_progress_key(char_id: String, diff: int = -1) -> String:
	var d := clampi(diff if diff > 0 else story_difficulty, 1, 4)
	return "%s_d%d" % [char_id, d]


func load_story_progress() -> void:
	story_progress.clear()
	var cfg := ConfigFile.new()
	if cfg.load(STORY_SAVE_PATH) != OK:
		return
	if cfg.has_section("routes"):
		for raw_key: String in cfg.get_section_keys("routes"):
			var val := maxi(0, int(cfg.get_value("routes", raw_key, 0)))
			var target_key := raw_key if "_d" in raw_key else _story_progress_key(raw_key, 2)
			story_progress[target_key] = maxi(int(story_progress.get(target_key, 0)), val)
	if cfg.has_section("settings"):
		story_difficulty = clampi(int(cfg.get_value("settings", "story_difficulty", 2)), 1, 4)


func save_story_progress() -> void:
	var cfg := ConfigFile.new()
	for cid in story_progress.keys():
		cfg.set_value("routes", str(cid), int(story_progress[cid]))
	cfg.set_value("settings", "story_difficulty", clampi(story_difficulty, 1, 4))
	cfg.save(STORY_SAVE_PATH)


func get_story_completed(char_id: String, diff: int = -1) -> int:
	return maxi(0, int(story_progress.get(_story_progress_key(char_id, diff), 0)))


func complete_story_chapter(char_id: String, chapter_idx: int) -> void:
	var key := _story_progress_key(char_id)
	var next_count := maxi(get_story_completed(char_id), chapter_idx + 1)
	story_progress[key] = next_count
	save_story_progress()


func start_story_chapter(char_id: String, chapter_idx: int) -> bool:
	var ch: StoryChapterData = StoryRoutes.get_chapter(char_id, chapter_idx)
	if ch == null:
		return false
	arcade_mode = false
	tournament_mode = false
	coop_mode = false
	story_mode = true
	story_route_id = char_id
	story_chapter_idx = chapter_idx
	story_cutscene_phase = "intro"
	vs_cpu = true
	cpu_level = clampi(story_difficulty, 1, 4)
	tag_mode = ch.tag_mode
	p1_id = char_id
	p2_id = ch.rival_id
	p1_partner_id = ch.partner_id if not ch.partner_id.is_empty() else ("c8" if char_id != "c8" else "c1")
	p2_partner_id = ch.rival_partner_id if not ch.rival_partner_id.is_empty() else ("c12" if p2_id != "c12" else "c7")
	story_stage_layers = ch.stage_layers
	story_gauntlet_ids = ch.gauntlet_ids.duplicate()
	if not story_gauntlet_ids.is_empty():
		p2_id = story_gauntlet_ids[0]
	return true


func reset_story_progress() -> void:
	story_stage = 0
	story_unlocked = ["c1", "c2"]
	story_mode = false
	story_route_id = "c1"
	story_difficulty = 2
	story_chapter_idx = 0
	story_cutscene_phase = "intro"
	story_stage_layers = ""
	story_gauntlet_ids.clear()
	story_progress.clear()
	if FileAccess.file_exists(STORY_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(STORY_SAVE_PATH))


func reset_mode_flags() -> void:
	story_mode = false
	arcade_mode = false
	tournament_mode = false
	coop_mode = false
	vs_cpu = false
	cpu_level = 2
	selected_stage_layers = ""
	story_stage_layers = ""
	story_gauntlet_ids.clear()
	arcade_active_mod = "none"
	arcade_boss_hp_mult = 1.0


func reset_all_progress() -> void:
	reset_story_progress()
	reset_arcade_progress()
	clear_tournament_hall_of_fame()
	reset_tournament()
	reset_mode_flags()


func _arcade_record_key(char_id: String, is_tag: bool) -> String:
	return "%s_%s" % [char_id, "tag" if is_tag else "solo"]


func load_arcade_progress() -> void:
	arcade_records.clear()
	arcade_trophies.clear()
	arcade_floors.clear()
	arcade_floor_idx = 0
	arcade_score = 0
	arcade_credits = 3
	arcade_used_continue = false
	arcade_just_advanced = false
	arcade_completed = false
	arcade_active_mod = "none"
	arcade_boss_hp_mult = 1.0
	arcade_coop_mode = false
	arcade_p1_id = "c1"
	arcade_p1_partner_id = "c8"
	var cfg := ConfigFile.new()
	if cfg.load(ARCADE_SAVE_PATH) != OK:
		return
	if cfg.has_section("records"):
		for k: String in cfg.get_section_keys("records"):
			var val = cfg.get_value("records", k, {})
			if val is Dictionary:
				arcade_records[k] = val
	if cfg.has_section("trophies"):
		var list = cfg.get_value("trophies", "unlocked", [])
		if list is Array:
			for tid in list:
				var s := str(tid)
				if not s.is_empty() and not (s in arcade_trophies):
					arcade_trophies.append(s)
	if cfg.has_section("active_run") and bool(cfg.get_value("active_run", "active", false)):
		var saved_floors = cfg.get_value("active_run", "floors", [])
		if saved_floors is Array and not saved_floors.is_empty():
			for fl in saved_floors:
				if fl is Dictionary:
					arcade_floors.append(fl)
			if not arcade_floors.is_empty():
				arcade_p1_id = str(cfg.get_value("active_run", "p1_id", "c1"))
				arcade_p1_partner_id = str(cfg.get_value("active_run", "p1_partner_id", "c8"))
				arcade_tag_mode = bool(cfg.get_value("active_run", "tag_mode", false))
				arcade_coop_mode = bool(cfg.get_value("active_run", "coop_mode", false))
				arcade_difficulty = clampi(int(cfg.get_value("active_run", "difficulty", 2)), 1, 4)
				arcade_floor_idx = clampi(int(cfg.get_value("active_run", "floor_idx", 0)), 0, arcade_floors.size() - 1)
				arcade_score = maxi(0, int(cfg.get_value("active_run", "score", 0)))
				arcade_credits = clampi(int(cfg.get_value("active_run", "credits", 3)), 0, 3)
				arcade_used_continue = bool(cfg.get_value("active_run", "used_continue", false))
				arcade_completed = false


func save_arcade_progress() -> void:
	var cfg := ConfigFile.new()
	for k: String in arcade_records.keys():
		cfg.set_value("records", k, arcade_records[k])
	cfg.set_value("trophies", "unlocked", arcade_trophies)
	var active := has_active_arcade_run()
	cfg.set_value("active_run", "active", active)
	if active:
		cfg.set_value("active_run", "p1_id", arcade_p1_id)
		cfg.set_value("active_run", "p1_partner_id", arcade_p1_partner_id)
		cfg.set_value("active_run", "tag_mode", arcade_tag_mode)
		cfg.set_value("active_run", "coop_mode", arcade_coop_mode)
		cfg.set_value("active_run", "difficulty", arcade_difficulty)
		cfg.set_value("active_run", "floor_idx", arcade_floor_idx)
		cfg.set_value("active_run", "score", arcade_score)
		cfg.set_value("active_run", "credits", arcade_credits)
		cfg.set_value("active_run", "used_continue", arcade_used_continue)
		cfg.set_value("active_run", "floors", arcade_floors)
	cfg.save(ARCADE_SAVE_PATH)


func reset_arcade_progress() -> void:
	arcade_records.clear()
	arcade_trophies.clear()
	arcade_floors.clear()
	arcade_floor_idx = 0
	arcade_score = 0
	arcade_credits = 3
	arcade_used_continue = false
	arcade_just_advanced = false
	arcade_completed = false
	arcade_mode = false
	arcade_coop_mode = false
	if FileAccess.file_exists(ARCADE_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ARCADE_SAVE_PATH))


func has_active_arcade_run() -> bool:
	return not arcade_floors.is_empty() and not arcade_completed and arcade_credits >= 0


func get_active_arcade_summary() -> String:
	if not has_active_arcade_run():
		return ""
	var c1 := Roster.by_id(arcade_p1_id)
	var fighters_txt := c1.display_name.to_upper()
	if arcade_tag_mode:
		var c2 := Roster.by_id(arcade_p1_partner_id)
		fighters_txt = "%s + %s" % [c1.display_name.to_upper(), c2.display_name.to_upper()]
	var mtxt := ("2v2 Co-op" if arcade_coop_mode else "2v2") if arcade_tag_mode else "1v1"
	return "Piso %d/%d · %s · %s · %s · %d pts · %d♥" % [
		arcade_floor_idx + 1, ArcadeTowerData.TOTAL_FLOORS,
		fighters_txt, mtxt, get_difficulty_name(arcade_difficulty), arcade_score, arcade_credits
	]


func clear_active_arcade_run() -> void:
	arcade_floors.clear()
	arcade_floor_idx = 0
	arcade_score = 0
	arcade_credits = 3
	arcade_used_continue = false
	arcade_just_advanced = false
	arcade_completed = false
	arcade_mode = false
	arcade_coop_mode = false
	save_arcade_progress()


func resume_arcade_run() -> bool:
	if not has_active_arcade_run():
		return false
	p1_id = arcade_p1_id
	p1_partner_id = arcade_p1_partner_id
	tag_mode = arcade_tag_mode
	coop_mode = arcade_coop_mode and arcade_tag_mode and can_play_local_2p()
	vs_cpu = true
	story_mode = false
	arcade_just_advanced = false
	return prepare_arcade_floor(arcade_floor_idx)


func has_arcade_trophy(trophy_id: String) -> bool:
	return trophy_id in arcade_trophies


func get_arcade_best(char_id: String, is_tag: bool) -> Dictionary:
	var key := _arcade_record_key(char_id, is_tag)
	return arcade_records.get(key, {"score": 0, "medal": "", "clears": 0, "best_diff": 0})


func start_arcade_run(p1: String, p1_partner: String, is_tag: bool, diff: int) -> void:
	story_mode = false
	story_gauntlet_ids.clear()
	arcade_mode = true
	arcade_tag_mode = is_tag
	arcade_coop_mode = is_tag and coop_mode
	arcade_difficulty = clampi(diff, 1, 4)
	arcade_floors = ArcadeTowerData.build_tower(p1, p1_partner, is_tag, arcade_difficulty)
	arcade_floor_idx = 0
	arcade_score = 0
	arcade_credits = 3
	arcade_used_continue = false
	arcade_just_advanced = false
	arcade_completed = false
	p1_id = p1
	p1_partner_id = p1_partner if (is_tag and not p1_partner.is_empty() and p1_partner != p1) else ("c8" if p1 != "c8" else "c2")
	arcade_p1_id = p1_id
	arcade_p1_partner_id = p1_partner_id
	tag_mode = is_tag
	if not is_tag:
		coop_mode = false
	vs_cpu = true
	prepare_arcade_floor(0)
	save_arcade_progress()


func prepare_arcade_floor(idx: int) -> bool:
	if idx < 0 or idx >= arcade_floors.size():
		return false
	arcade_mode = true
	arcade_floor_idx = idx
	var fl: Dictionary = arcade_floors[idx]
	p2_id = str(fl.get("rival_id", "c2"))
	p2_partner_id = str(fl.get("rival_partner_id", "c3"))
	selected_stage_layers = str(fl.get("stage_layers", "res://assets/stages/campus_cafe"))
	cpu_level = clampi(int(fl.get("cpu_level", arcade_difficulty)), 1, 4)
	arcade_active_mod = str(fl.get("mod_id", "none"))
	arcade_boss_hp_mult = float(fl.get("boss_hp_mult", 1.0))
	tag_mode = arcade_tag_mode
	if not arcade_tag_mode:
		coop_mode = false
	vs_cpu = true
	story_mode = false
	return true


func record_arcade_floor_win(points: int, had_perfect: bool, had_guard_break: bool) -> Array[String]:
	arcade_score += maxi(0, points)
	var unlocked: Array[String] = []
	if had_perfect and not ("perfect_round" in arcade_trophies):
		arcade_trophies.append("perfect_round")
		unlocked.append("perfect_round")
	if had_guard_break and not ("guard_crusher" in arcade_trophies):
		arcade_trophies.append("guard_crusher")
		unlocked.append("guard_crusher")

	if arcade_floor_idx + 1 >= arcade_floors.size():
		arcade_completed = true
		var key := _arcade_record_key(p1_id, arcade_tag_mode)
		var prev: Dictionary = get_arcade_best(p1_id, arcade_tag_mode).duplicate()
		var prev_score := int(prev.get("score", 0))
		if arcade_score > prev_score:
			prev["score"] = arcade_score
			prev["medal"] = ArcadeTowerData.medal_for_score(arcade_score)
		prev["clears"] = int(prev.get("clears", 0)) + 1
		prev["best_diff"] = maxi(int(prev.get("best_diff", 0)), arcade_difficulty)
		arcade_records[key] = prev

		var end_trophies := ["tower_champ"]
		if arcade_tag_mode:
			end_trophies.append("tag_master")
		if not arcade_used_continue:
			end_trophies.append("no_continue")
		if arcade_difficulty >= 4:
			end_trophies.append("impossible_legend")
		for tid: String in end_trophies:
			if not (tid in arcade_trophies):
				arcade_trophies.append(tid)
				unlocked.append(tid)
		save_arcade_progress()
	else:
		arcade_floor_idx += 1
		arcade_just_advanced = true
		prepare_arcade_floor(arcade_floor_idx)
		save_arcade_progress()
	return unlocked


func load_tournament_hall_of_fame() -> void:
	tournament_hall_of_fame.clear()
	var cfg := ConfigFile.new()
	if cfg.load(TOURNAMENT_SAVE_PATH) != OK:
		return
	var entries: Variant = cfg.get_value("hall", "champions", [])
	if entries is Array:
		for item: Variant in entries:
			if item is Dictionary:
				tournament_hall_of_fame.append(item)


func save_tournament_hall_of_fame() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("hall", "champions", tournament_hall_of_fame)
	cfg.save(TOURNAMENT_SAVE_PATH)


func clear_tournament_hall_of_fame() -> void:
	tournament_hall_of_fame.clear()
	if FileAccess.file_exists(TOURNAMENT_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TOURNAMENT_SAVE_PATH))


func start_tournament(human_entries: Array, bracket_size: int, difficulty: int,
		wins_needed: int, stage_layers: String, shuffle_order: bool = true, no_ai: bool = false) -> void:
	story_mode = false
	arcade_mode = false
	story_gauntlet_ids.clear()
	tag_mode = false
	coop_mode = false
	tournament_mode = true
	tournament_wins_needed = clampi(wins_needed, 1, 2)
	tournament_state = TournamentData.build_tournament(
		human_entries,
		bracket_size,
		difficulty,
		tournament_wins_needed,
		stage_layers,
		shuffle_order,
		no_ai
	)
	tournament_p1_label = ""
	tournament_p2_label = ""
	tournament_round_title = ""
	tournament_active_round = -1
	tournament_active_match = -1
	save_active_tournament()


func prepare_tournament_match(round_idx: int, match_idx: int) -> Dictionary:
	var rounds: Array = tournament_state.get("rounds", [])
	if round_idx < 0 or round_idx >= rounds.size():
		return {}
	var r_matches: Array = rounds[round_idx]
	if match_idx < 0 or match_idx >= r_matches.size():
		return {}
	var md: Dictionary = r_matches[match_idx]
	if bool(md.get("played", false)):
		return {}
	var p1_v: Variant = md.get("p1")
	var p2_v: Variant = md.get("p2")
	if not (p1_v is Dictionary and p2_v is Dictionary):
		return {}
	var p1: Dictionary = p1_v
	var p2: Dictionary = p2_v
	if bool(p1.get("is_bye", false)) or bool(p2.get("is_bye", false)):
		return {}
	var nxt := {"round_idx": round_idx, "match_idx": match_idx, "match": md}
	if TournamentData.is_ai_vs_ai(md):
		return nxt
	var bsize := int(tournament_state.get("bracket_size", 4))
	var r_title := TournamentData.round_name(bsize, round_idx)
	var total_r := TournamentData.round_count(bsize)

	story_mode = false
	arcade_mode = false
	tag_mode = false
	coop_mode = false
	tournament_mode = true
	tournament_active_round = round_idx
	tournament_active_match = match_idx
	p1_id = str(p1.get("char_id", "c1"))
	p2_id = str(p2.get("char_id", "c2"))
	vs_cpu = bool(p2.get("is_cpu", false))
	cpu_level = clampi(int(tournament_state.get("difficulty", 2)), 1, 4)
	selected_stage_layers = str(tournament_state.get("stage_layers", ""))
	tournament_wins_needed = clampi(int(tournament_state.get("wins_needed", 2)), 1, 2)
	tournament_p1_label = str(p1.get("name", "Jugador 1"))
	tournament_p2_label = str(p2.get("name", "Jugador 2"))
	tournament_round_title = r_title if round_idx == total_r - 1 else ("%s · COMBATE %d" % [r_title, match_idx + 1])
	return nxt


func prepare_next_tournament_match() -> Dictionary:
	var nxt := TournamentData.get_next_pending_match(tournament_state)
	if nxt.is_empty():
		return {}
	return prepare_tournament_match(int(nxt["round_idx"]), int(nxt["match_idx"]))


func record_tournament_match_result_at(round_idx: int, match_idx: int, winner_side: int) -> void:
	if tournament_state.is_empty():
		return
	var rounds: Array = tournament_state.get("rounds", [])
	if round_idx < 0 or round_idx >= rounds.size():
		return
	var r_matches: Array = rounds[round_idx]
	if match_idx < 0 or match_idx >= r_matches.size():
		return
	var md: Dictionary = r_matches[match_idx]
	if bool(md.get("played", false)):
		return
	var simulated := TournamentData.is_ai_vs_ai(md)
	TournamentData.record_match_result(tournament_state, round_idx, match_idx, winner_side, simulated)
	if bool(tournament_state.get("completed", false)):
		var champ: Variant = tournament_state.get("champion")
		if champ is Dictionary:
			var cid := str(champ.get("char_id", "c1"))
			var cdata := Roster.by_id(cid)
			var dt := Time.get_datetime_dict_from_system()
			var stamp := "%02d/%02d %02d:%02d" % [int(dt.get("day", 1)), int(dt.get("month", 1)), int(dt.get("hour", 0)), int(dt.get("minute", 0))]
			var entry := {
				"name": str(champ.get("name", "Campeón")),
				"char_id": cid,
				"char_name": cdata.display_name if cdata != null else cid,
				"bracket_size": int(tournament_state.get("bracket_size", 4)),
				"humans": int(tournament_state.get("human_count", 1)),
				"is_cpu": bool(champ.get("is_cpu", false)),
				"date": stamp,
			}
			tournament_hall_of_fame.insert(0, entry)
			if tournament_hall_of_fame.size() > 20:
				tournament_hall_of_fame.resize(20)
			save_tournament_hall_of_fame()
	var lan := _get_tournament_lan()
	if lan == null or not bool(lan.call("is_client")):
		save_active_tournament()


func _get_tournament_lan() -> Node:
	return get_node_or_null("/root/TournamentLan") if is_inside_tree() else null


func record_tournament_match_winner(winner_side: int) -> void:
	if tournament_state.is_empty():
		return
	var lan := _get_tournament_lan()
	var r_idx := tournament_active_round
	var m_idx := tournament_active_match
	if lan != null and bool(lan.call("is_client")):
		if r_idx >= 0 and m_idx >= 0:
			lan.call("report_match_result", r_idx, m_idx, winner_side)
		tournament_active_round = -1
		tournament_active_match = -1
		return
	if lan != null and bool(lan.call("is_host")) and r_idx >= 0 and m_idx >= 0:
		lan.call("host_record_result", r_idx, m_idx, winner_side)
		tournament_active_round = -1
		tournament_active_match = -1
		return
	if r_idx < 0 or m_idx < 0:
		var nxt := TournamentData.get_next_pending_match(tournament_state)
		if nxt.is_empty():
			return
		r_idx = int(nxt["round_idx"])
		m_idx = int(nxt["match_idx"])
	record_tournament_match_result_at(r_idx, m_idx, winner_side)
	tournament_active_round = -1
	tournament_active_match = -1


func has_active_tournament() -> bool:
	return not tournament_state.is_empty() and not bool(tournament_state.get("completed", false))


func get_active_tournament_summary() -> String:
	if not has_active_tournament():
		return ""
	var bsize := int(tournament_state.get("bracket_size", 4))
	var humans := int(tournament_state.get("human_count", 1))
	var no_ai := bool(tournament_state.get("no_ai", false))
	var r_idx := int(tournament_state.get("current_round", 0))
	var r_name := TournamentData.round_name(bsize, r_idx).capitalize()
	if no_ai:
		return "%s · %d jugadores (Sin IA)" % [r_name, humans]
	return "%s · %d cupos (%d humanos)" % [r_name, bsize, humans]


func save_active_tournament() -> void:
	if not has_active_tournament():
		clear_active_tournament_save()
		return
	var cfg := ConfigFile.new()
	cfg.set_value("active", "state", tournament_state)
	cfg.save(TOURNAMENT_ACTIVE_PATH)


func load_active_tournament() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(TOURNAMENT_ACTIVE_PATH) != OK:
		return
	var st: Variant = cfg.get_value("active", "state", {})
	if st is Dictionary and not st.is_empty() and not bool(st.get("completed", false)):
		tournament_state = st
		release_in_progress_tournament_matches()
		tournament_wins_needed = clampi(int(st.get("wins_needed", 2)), 1, 2)


func release_in_progress_tournament_matches() -> void:
	if tournament_state.is_empty():
		return
	var rounds: Variant = tournament_state.get("rounds", [])
	if not (rounds is Array):
		return
	for r_arr: Variant in rounds:
		if r_arr is Array:
			for md: Variant in r_arr:
				if md is Dictionary and str(md.get("status", "pending")) == "in_progress" and not bool(md.get("played", false)):
					md["status"] = "pending"
					md["station"] = ""
					md["started_at_ms"] = 0


func clear_active_tournament_save() -> void:
	if FileAccess.file_exists(TOURNAMENT_ACTIVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TOURNAMENT_ACTIVE_PATH))


func leave_tournament_keep_progress() -> void:
	tournament_mode = false
	release_in_progress_tournament_matches()
	save_active_tournament()


func leave_lan_client_tournament() -> void:
	tournament_mode = false
	tournament_state.clear()
	tournament_p1_label = ""
	tournament_p2_label = ""
	tournament_round_title = ""
	tournament_active_round = -1
	tournament_active_match = -1
	load_active_tournament()


func reset_tournament() -> void:
	tournament_mode = false
	tournament_state.clear()
	tournament_p1_label = ""
	tournament_p2_label = ""
	tournament_round_title = ""
	tournament_wins_needed = 2
	tournament_active_round = -1
	tournament_active_match = -1
	clear_active_tournament_save()


func _apply_bus_vol(bus_name: String, lin: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	AudioServer.set_bus_mute(idx, lin <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(0.001, lin)))


func _exit_tree() -> void:
	SpriteRig.clear_all_caches()
	ArcadeButtonStyle.clear_cache()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		SpriteRig.clear_all_caches()
		ArcadeButtonStyle.clear_cache()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var ev_down := InputEventKey.new()
		ev_down.keycode = KEY_ESCAPE
		ev_down.pressed = true
		Input.parse_input_event(ev_down)
		var ev_up := InputEventKey.new()
		ev_up.keycode = KEY_ESCAPE
		ev_up.pressed = false
		Input.parse_input_event(ev_up)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F1:
			debug_boxes = not debug_boxes
		elif event.keycode == KEY_F11:
			var win := get_window()
			if win != null:
				win.mode = Window.MODE_MAXIMIZED if win.mode == Window.MODE_FULLSCREEN or win.mode == Window.MODE_EXCLUSIVE_FULLSCREEN else Window.MODE_FULLSCREEN
