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

var tutorial_mode: bool = false
var tutorial_completed: bool = false

signal input_schemes_changed()
signal touch_layout_changed()

const STORY_SAVE_PATH := "user://story_save.cfg"
const ARCADE_SAVE_PATH := "user://arcade_save.cfg"
const TOURNAMENT_SAVE_PATH := "user://tournament_save.cfg"
const TOURNAMENT_ACTIVE_PATH := "user://tournament_active.cfg"
const TOUCH_LAYOUT_PATH := "user://touch_layout.cfg"
const TUTORIAL_SAVE_PATH := "user://tutorial_save.cfg"
const TOUCH_PRESET_COUNT := 3
const TOUCH_PRESET_NAMES := ["1 · Clásico", "2 · Joystick", "3 · 4 Dedos"]
const ACTIONS := ["left", "right", "up", "down", "light", "heavy", "special", "domain", "block", "tag", "interact"]
const GF := preload("res://ui/gamepad_focus.gd")
const GsInput := preload("res://autoloads/game_state_input.gd")
const GsArcade := preload("res://autoloads/game_state_arcade.gd")
const GsTournament := preload("res://autoloads/game_state_tournament.gd")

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
	{"id": "campus_cafe", "name": "Cafetería Campus", "layers": "res://assets/stages/campus_cafe", "preview": "res://assets/stages/campus_cafe/preview.jpg", "accent": "#f59e0b"},
	{"id": "carito_cafe", "name": "Café de Carito", "layers": "res://assets/stages/carito_cafe", "preview": "res://assets/stages/carito_cafe/preview.jpg", "accent": "#ff8fab"},
	{"id": "carito_domain", "name": "Neko Café Neón", "layers": "res://assets/stages/carito_domain", "preview": "res://assets/stages/carito_domain/preview.jpg", "accent": "#f472b6"},
	{"id": "juls_campus", "name": "Casino · Mesa 16", "layers": "res://assets/stages/juls_campus", "preview": "res://assets/stages/juls_campus/preview.jpg", "accent": "#ef4444"},
	{"id": "mesa_final", "name": "Eclipse Carmesí", "layers": "res://assets/stages/mesa_final", "preview": "res://assets/stages/mesa_final/preview.jpg", "accent": "#dc2626"},
	{"id": "root_access", "name": "Root Access 404", "layers": "res://assets/stages/root_access", "preview": "res://assets/stages/root_access/preview.jpg", "accent": "#f2b632"},
	{"id": "miguel_debate", "name": "Tribunal Debate", "layers": "res://assets/stages/miguel_debate", "preview": "res://assets/stages/miguel_debate/preview.jpg", "accent": "#3b82f6"},
	{"id": "astrid_domain", "name": "Santuario Celestial", "layers": "res://assets/stages/astrid_domain", "preview": "res://assets/stages/astrid_domain/preview.jpg", "accent": "#f59e0b"},
	{"id": "negro_stress", "name": "Tormenta Estrés", "layers": "res://assets/stages/negro_stress", "preview": "res://assets/stages/negro_stress/preview.jpg", "accent": "#a855f7"},
	{"id": "david_fury", "name": "Autopista Infernal", "layers": "res://assets/stages/david_fury", "preview": "res://assets/stages/david_fury/preview.jpg", "accent": "#fb923c"},
	{"id": "cetina_cantina", "name": "La Cantina", "layers": "res://assets/stages/cetina_cantina", "preview": "res://assets/stages/cetina_cantina/preview.jpg", "accent": "#f59e0b"},
	{"id": "profe_lab", "name": "Lab de Sistemas", "layers": "res://assets/stages/profe_lab", "preview": "res://assets/stages/profe_lab/preview.jpg", "accent": "#fbbf24"},
	{"id": "profe_domain", "name": "Rúbrica Implacable", "layers": "res://assets/stages/profe_domain", "preview": "res://assets/stages/profe_domain/preview.jpg", "accent": "#eab308"},
	{"id": "ronald_studio", "name": "Estudio Urbano", "layers": "res://assets/stages/ronald_studio", "preview": "res://assets/stages/ronald_studio/preview.jpg", "accent": "#ec4899"},
	{"id": "ronald_domain", "name": "Fiebre Disco 80s", "layers": "res://assets/stages/ronald_domain", "preview": "res://assets/stages/ronald_domain/preview.jpg", "accent": "#22d3ee"},
	{"id": "fabian_domain", "name": "Corte del Vacío", "layers": "res://assets/stages/fabian_domain", "preview": "res://assets/stages/fabian_domain/preview.jpg", "accent": "#2dd4bf"},
	{"id": "santiago_domain", "name": "Coliseo Titán", "layers": "res://assets/stages/santiago_domain", "preview": "res://assets/stages/santiago_domain/preview.jpg", "accent": "#22c55e"},
	{"id": "borrego_domain", "name": "Cielo Seráfico", "layers": "res://assets/stages/borrego_domain", "preview": "res://assets/stages/borrego_domain/preview.jpg", "accent": "#fde047"},
	{"id": "wilson_domain", "name": "Cumbre Glacial", "layers": "res://assets/stages/wilson_domain", "preview": "res://assets/stages/wilson_domain/preview.jpg", "accent": "#38bdf8"},
	{"id": "sergio_domain", "name": "Catedral Sintética 39", "layers": "res://assets/stages/sergio_domain", "preview": "res://assets/stages/sergio_domain/preview.jpg", "accent": "#00f0d4"},
	{"id": "miss_english_domain", "name": "Salón Real Británico", "layers": "res://assets/stages/miss_english_domain", "preview": "res://assets/stages/miss_english_domain/preview.jpg", "accent": "#ef4444"},
	{"id": "rrota_domain", "name": "Cero Absoluto", "layers": "res://assets/stages/rrota_domain", "preview": "res://assets/stages/rrota_domain/preview.jpg", "accent": "#60a5fa"},
	{"id": "el_parcial_domain", "name": "Aula del Parcial", "layers": "res://assets/stages/el_parcial_domain", "preview": "res://assets/stages/el_parcial_domain/preview.jpg", "accent": "#dc2626"},
	{"id": "el_bug_domain", "name": "Kernel Panic 0x00", "layers": "res://assets/stages/el_bug_domain", "preview": "res://assets/stages/el_bug_domain/preview.jpg", "accent": "#22c55e"},
	{"id": "entrega_final_domain", "name": "00:00 Plataforma", "layers": "res://assets/stages/entrega_final_domain", "preview": "res://assets/stages/entrega_final_domain/preview.jpg", "accent": "#f59e0b"},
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
	load_tutorial_progress()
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
	return GsInput.get_connected_joypad_ids(self)

func get_joypad_count() -> int:
	return GsInput.get_joypad_count(self)

func get_player_joypad_device(pid: int) -> int:
	return GsInput.get_player_joypad_device(self, pid)

func get_joypad_player(device_id: int) -> int:
	return GsInput.get_joypad_player(self, device_id)

func get_player_input_scheme(pid: int) -> String:
	return GsInput.get_player_input_scheme(self, pid)

func is_playstation_pad(pid: int) -> bool:
	return GsInput.is_playstation_pad(self, pid)

func get_action_prompt(pid: int, action: String) -> String:
	return GsInput.get_action_prompt(self, pid, action)

static func get_default_touch_positions() -> Dictionary:
	return GsInput.get_default_touch_positions()

static func get_default_touch_preset(preset_idx: int) -> Dictionary:
	return GsInput.get_default_touch_preset(preset_idx, TOUCH_PRESET_COUNT)

static func _sanitize_touch_preset(preset_idx: int, raw: Dictionary) -> Dictionary:
	return GsInput.sanitize_touch_preset(preset_idx, raw, TOUCH_PRESET_COUNT)

func _ensure_touch_presets() -> void:
	GsInput.ensure_touch_presets(self)

func _apply_active_preset_to_vars() -> void:
	GsInput.apply_active_preset_to_vars(self)

func get_touch_preset(idx: int) -> Dictionary:
	return GsInput.get_touch_preset(self, idx)

func set_touch_preset(idx: int, data: Dictionary) -> void:
	GsInput.set_touch_preset(self, idx, data)

func select_touch_preset(idx: int, persist: bool = true) -> void:
	GsInput.select_touch_preset(self, idx, persist)

func get_touch_position(key: String) -> Vector2:
	return GsInput.get_touch_position(self, key)

func load_touch_layout() -> void:
	GsInput.load_touch_layout(self)

func save_touch_layout() -> void:
	GsInput.save_touch_layout(self)

func reset_touch_layout() -> void:
	GsInput.reset_touch_layout(self)

func refresh_input_bindings() -> void:
	GsInput.refresh_input_bindings(self)

func _set_action_joypad_device(action_name: String, dev_id: int) -> void:
	GsInput.set_action_joypad_device(action_name, dev_id)

func _set_action_keys(action_name: String, keys: Array) -> void:
	GsInput.set_action_keys(action_name, keys)

func _ensure_extra_key(action_name: String, keycode: int) -> void:
	GsInput.ensure_extra_key(action_name, keycode)

func _ensure_tag_action(action_name: String, keycode: int) -> void:
	GsInput.ensure_tag_action(action_name, keycode)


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
	var route := StoryRoutes.get_route(char_id)
	var hero_id := route.get_protagonist_id() if route != null else char_id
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
	p1_id = hero_id
	p2_id = ch.rival_id
	p1_partner_id = ch.partner_id if not ch.partner_id.is_empty() else ("c8" if hero_id != "c8" else "c1")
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
	tutorial_mode = false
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
	return GsArcade.arcade_record_key(char_id, is_tag)

func load_arcade_progress() -> void:
	GsArcade.load_arcade_progress(self)

func save_arcade_progress() -> void:
	GsArcade.save_arcade_progress(self)

func reset_arcade_progress() -> void:
	GsArcade.reset_arcade_progress(self)

func has_active_arcade_run() -> bool:
	return GsArcade.has_active_arcade_run(self)

func get_active_arcade_summary() -> String:
	return GsArcade.get_active_arcade_summary(self)

func clear_active_arcade_run() -> void:
	GsArcade.clear_active_arcade_run(self)

func resume_arcade_run() -> bool:
	return GsArcade.resume_arcade_run(self)

func has_arcade_trophy(trophy_id: String) -> bool:
	return GsArcade.has_arcade_trophy(self, trophy_id)

func get_arcade_best(char_id: String, is_tag: bool) -> Dictionary:
	return GsArcade.get_arcade_best(self, char_id, is_tag)

func start_arcade_run(p1: String, p1_partner: String, is_tag: bool, diff: int) -> void:
	GsArcade.start_arcade_run(self, p1, p1_partner, is_tag, diff)

func prepare_arcade_floor(idx: int) -> bool:
	return GsArcade.prepare_arcade_floor(self, idx)

func record_arcade_floor_win(points: int, had_perfect: bool, had_guard_break: bool) -> Array[String]:
	return GsArcade.record_arcade_floor_win(self, points, had_perfect, had_guard_break)


func load_tournament_hall_of_fame() -> void:
	GsTournament.load_tournament_hall_of_fame(self)

func save_tournament_hall_of_fame() -> void:
	GsTournament.save_tournament_hall_of_fame(self)

func clear_tournament_hall_of_fame() -> void:
	GsTournament.clear_tournament_hall_of_fame(self)

func start_tournament(human_entries: Array, bracket_size: int, difficulty: int,
		wins_needed: int, stage_layers: String, shuffle_order: bool = true, no_ai: bool = false) -> void:
	GsTournament.start_tournament(self, human_entries, bracket_size, difficulty, wins_needed, stage_layers, shuffle_order, no_ai)

func prepare_tournament_match(round_idx: int, match_idx: int) -> Dictionary:
	return GsTournament.prepare_tournament_match(self, round_idx, match_idx)

func prepare_next_tournament_match() -> Dictionary:
	return GsTournament.prepare_next_tournament_match(self)

func record_tournament_match_result_at(round_idx: int, match_idx: int, winner_side: int) -> void:
	GsTournament.record_tournament_match_result_at(self, round_idx, match_idx, winner_side)

func _get_tournament_lan() -> Node:
	return GsTournament.get_tournament_lan(self)

func record_tournament_match_winner(winner_side: int) -> void:
	GsTournament.record_tournament_match_winner(self, winner_side)

func has_active_tournament() -> bool:
	return GsTournament.has_active_tournament(self)

func get_active_tournament_summary() -> String:
	return GsTournament.get_active_tournament_summary(self)

func save_active_tournament() -> void:
	GsTournament.save_active_tournament(self)

func load_active_tournament() -> void:
	GsTournament.load_active_tournament(self)

func release_in_progress_tournament_matches() -> void:
	GsTournament.release_in_progress_tournament_matches(self)

func clear_active_tournament_save() -> void:
	GsTournament.clear_active_tournament_save(self)

func leave_tournament_keep_progress() -> void:
	GsTournament.leave_tournament_keep_progress(self)

func leave_lan_client_tournament() -> void:
	GsTournament.leave_lan_client_tournament(self)

func reset_tournament() -> void:
	GsTournament.reset_tournament(self)


func load_tutorial_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(TUTORIAL_SAVE_PATH) == OK:
		tutorial_completed = bool(cfg.get_value("tutorial", "completed", false))
	else:
		tutorial_completed = false


func save_tutorial_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("tutorial", "completed", tutorial_completed)
	cfg.save(TUTORIAL_SAVE_PATH)


func start_tutorial() -> void:
	reset_mode_flags()
	tutorial_mode = true
	tag_mode = true
	vs_cpu = true
	cpu_level = 1
	p1_id = "c1"
	p1_partner_id = "c8"
	p2_id = "c2"
	p2_partner_id = "c3"
	selected_stage_layers = "res://assets/stages/campus_cafe"
	var st := get_node_or_null("/root/SceneTransition")
	if st != null:
		st.call("change_scene", "res://scenes/match.tscn")
	elif get_tree() != null:
		get_tree().change_scene_to_file("res://scenes/match.tscn")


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
