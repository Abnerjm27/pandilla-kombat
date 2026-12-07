extends CanvasLayer
## Controlador global de transición y carga asíncrona estilo Path of the Crystal.

const VfxCacheClass = preload("res://core/combat/vfx_cache.gd")

@onready var _root_ctrl: Control = $Root
@onready var _label: Label = $Root/LoadingLabel
@onready var _progress_bar: ProgressBar = $Root/ProgressBar

var _busy: bool = false


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root_ctrl.focus_mode = Control.FOCUS_NONE
	_root_ctrl.visible = false
	_root_ctrl.modulate.a = 0.0


func change_scene(path: String) -> void:
	if _busy or path.is_empty():
		return
	_busy = true
	get_tree().paused = false
	_label.text = "cargando"
	_progress_bar.value = 0.0
	_root_ctrl.modulate.a = 0.0
	_root_ctrl.focus_mode = Control.FOCUS_ALL
	_root_ctrl.visible = true
	_root_ctrl.grab_focus()

	var tw_in := create_tween()
	tw_in.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw_in.tween_property(_root_ctrl, "modulate:a", 1.0, 0.10)
	await tw_in.finished

	ResourceLoader.load_threaded_request(path)
	var preload_dirs: Array[String] = []
	var preload_paths: Array[String] = []
	if path == "res://scenes/match.tscn":
		var ids: Array[String] = [GameState.p1_id, GameState.p2_id]
		if GameState.tag_mode:
			ids.append(GameState.p1_partner_id)
			ids.append(GameState.p2_partner_id)
		for id in ids:
			var cd := Roster.by_id(id)
			if cd != null and not cd.sprite_dir.is_empty():
				for dir in [cd.sprite_dir, cd.sprite_dir + "_domain"]:
					if not dir in preload_dirs:
						preload_dirs.append(dir)
		var keep_dirs: Array[String] = preload_dirs.duplicate()
		if GameState.story_mode and not GameState.story_gauntlet_ids.is_empty():
			for gid in GameState.story_gauntlet_ids:
				var gcd := Roster.by_id(str(gid))
				if gcd != null and not gcd.sprite_dir.is_empty():
					for gdir in [gcd.sprite_dir, gcd.sprite_dir + "_domain"]:
						if not gdir in keep_dirs:
							keep_dirs.append(gdir)
		SpriteRig.prune_frames_cache(keep_dirs)
		for dir in preload_dirs:
			preload_paths.append_array(SpriteRig.request_threaded_dir(dir))

	var progreso := []
	var target_scene: PackedScene = null
	var failed := false

	while true:
		var estado := ResourceLoader.load_threaded_get_status(path, progreso)
		var scene_pct := 1.0 if estado == ResourceLoader.THREAD_LOAD_LOADED else (float(progreso[0]) if not progreso.is_empty() else 0.0)
		var tex_done := 0
		for tp in preload_paths:
			var tst := ResourceLoader.load_threaded_get_status(tp)
			if tst != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				tex_done += 1
		var tex_pct := 1.0 if preload_paths.is_empty() else float(tex_done) / float(preload_paths.size())
		_progress_bar.value = (scene_pct * 0.25 + tex_pct * 0.75) * 100.0

		if estado == ResourceLoader.THREAD_LOAD_FAILED or estado == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("Error al cargar la escena: " + path)
			failed = true
			break
		if estado == ResourceLoader.THREAD_LOAD_LOADED and tex_done >= preload_paths.size():
			target_scene = ResourceLoader.load_threaded_get(path) as PackedScene
			break
		await get_tree().process_frame

	for dir in preload_dirs:
		SpriteRig.get_or_build_frames(dir)

	if not failed:
		var tw_bar := create_tween()
		tw_bar.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw_bar.tween_property(_progress_bar, "value", 100.0, 0.08)
		await tw_bar.finished

	if path != "res://scenes/match.tscn":
		SpriteRig.clear_menu_caches()
		SpriteRig.prune_frames_cache([])
		VfxCacheClass.clear_combat_caches()

	get_tree().paused = false
	if target_scene != null:
		get_tree().change_scene_to_packed(target_scene)
	else:
		get_tree().change_scene_to_file(path)

	await get_tree().process_frame
	await get_tree().process_frame

	var tw_out := create_tween()
	tw_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw_out.tween_property(_root_ctrl, "modulate:a", 0.0, 0.12)
	await tw_out.finished

	_root_ctrl.focus_mode = Control.FOCUS_NONE
	_root_ctrl.visible = false
	_busy = false


func reload_current_scene() -> void:
	var cur := get_tree().current_scene
	var current_path := cur.scene_file_path if cur != null else ""
	if current_path.is_empty():
		current_path = "res://scenes/match.tscn"
	await change_scene(current_path)
