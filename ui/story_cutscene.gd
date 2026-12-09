extends Control
## Reproductor de cinemáticas (.ogv) y diálogos del Modo Historia (editable en res://scenes/story_cutscene.tscn).

const GF := preload("res://ui/gamepad_focus.gd")

@onready var _sky_tex: TextureRect = $StageLayer/SkyTex
@onready var _far_tex: TextureRect = $StageLayer/FarTex
@onready var _mid_tex: TextureRect = $StageLayer/MidTex
@onready var _floor_tex: TextureRect = $StageLayer/FloorTex

@onready var _dialogue_layer: Control = $DialogueLayer
@onready var _ch_tag_lbl: Label = $DialogueLayer/ChapterBanner/ChapterTagLabel
@onready var _ch_title_lbl: Label = $DialogueLayer/ChapterBanner/ChapterTitleLabel
@onready var _left_portrait: TextureRect = $DialogueLayer/LeftPortrait
@onready var _right_portrait: TextureRect = $DialogueLayer/RightPortrait
@onready var _speaker_lbl: Label = $DialogueLayer/DialogueBox/SpeakerLabel
@onready var _dialog_lbl: Label = $DialogueLayer/DialogueBox/DialogueText
@onready var _btn_skip: Button = $DialogueLayer/DialogueBox/BtnSkip

@onready var _video_layer: Control = $VideoLayer
@onready var _video_player: VideoStreamPlayer = $VideoLayer/VideoPlayer
@onready var _video_lbl: Label = $VideoLayer/VideoTitleBar/VideoChapterLabel
@onready var _btn_skip_video: Button = $VideoLayer/BtnSkipVideo

@onready var _ending_layer: Control = $EndingLayer
@onready var _ending_portrait: TextureRect = $EndingLayer/EndingPanel/EndingPortrait
@onready var _ending_badge: Label = $EndingLayer/EndingPanel/EndingBadge
@onready var _ending_title: Label = $EndingLayer/EndingPanel/EndingTitle
@onready var _ending_body: Label = $EndingLayer/EndingPanel/EndingBody
@onready var _btn_back_hub: Button = $EndingLayer/EndingPanel/BtnBackToHub

var _route: StoryRouteData
var _chapter: StoryChapterData
var _lines: Array[Dictionary] = []
var _line_idx: int = 0
var _showing_video: bool = false
var _ending_video_pending: bool = false


func _ready() -> void:
	Sfx.play_bgm("bgm_menu")
	GF.attach_glow(self)
	_btn_skip.focus_mode = Control.FOCUS_NONE
	_btn_skip_video.focus_mode = Control.FOCUS_NONE
	_btn_back_hub.focus_mode = Control.FOCUS_ALL
	ArcadeButtonStyle.apply(_btn_skip, "blue", -1, true)
	ArcadeButtonStyle.apply(_btn_skip_video, "blue", -1, true)
	ArcadeButtonStyle.apply(_btn_back_hub, "gold")

	# Permitir tap/clic en cualquier zona de la pantalla móvil para saltar video o diálogo
	for ctrl: Control in [_video_player, _dialogue_layer]:
		if ctrl != null:
			ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for node_path: String in ["VideoLayer/VideoBg", "VideoLayer/VideoTitleBar", "DialogueLayer/DialogueBox", "DialogueLayer/LeftPortrait", "DialogueLayer/RightPortrait"]:
		var n := get_node_or_null(node_path) as Control
		if n != null:
			n.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_btn_skip.pressed.connect(_finish_dialogue)
	_btn_skip_video.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_stop_video_and_continue())
	_video_player.finished.connect(_stop_video_and_continue)
	_btn_back_hub.pressed.connect(func() -> void:
		if SceneTransition._busy:
			return
		Sfx.play("ui_click")
		GameState.story_mode = false
		SceneTransition.change_scene("res://scenes/story_hub.tscn"))

	var rid := GameState.story_route_id
	if not StoryRoutes.has_route(rid):
		rid = "c1"
	_route = StoryRoutes.get_route(rid)
	_chapter = _route.get_chapter(GameState.story_chapter_idx)
	if _chapter == null:
		_chapter = _route.get_chapter(0)
	if _chapter == null:
		SceneTransition.change_scene("res://scenes/story_hub.tscn")
		return

	_load_stage_background(_chapter.stage_layers)
	_load_portraits()

	if GameState.story_cutscene_phase == "ending":
		_start_ending()
	elif GameState.story_cutscene_phase == "outro":
		_advance_after_chapter()
	else:
		_start_intro()


func _unhandled_input(event: InputEvent) -> void:
	if SceneTransition._busy:
		return
	if _ending_layer.visible:
		if _is_advance_event(event) or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B) or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
			_btn_back_hub.pressed.emit()
			get_viewport().set_input_as_handled()
		return
	if _showing_video:
		if _is_advance_event(event) or (event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_B, JOY_BUTTON_START]) or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
			_stop_video_and_continue()
			get_viewport().set_input_as_handled()
		return
	if _dialogue_layer.visible:
		if _is_advance_event(event):
			_advance_dialogue()
			get_viewport().set_input_as_handled()
		elif (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE) or (event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_B, JOY_BUTTON_START]):
			_finish_dialogue()
			get_viewport().set_input_as_handled()


func _is_advance_event(event: InputEvent) -> bool:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		return true
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_A:
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		return event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]
	return false


func _load_stage_background(layers_dir: String) -> void:
	_sky_tex.texture = _find_layer(layers_dir, "sky")
	_far_tex.texture = _find_layer(layers_dir, "far")
	_mid_tex.texture = _find_layer(layers_dir, "mid")
	_floor_tex.texture = _find_layer(layers_dir, "floor")


func _find_layer(dir_path: String, layer_name: String) -> Texture2D:
	if dir_path.is_empty():
		return null
	for ext: String in ["png", "jpg", "webp"]:
		var p := "%s/%s.%s" % [dir_path, layer_name, ext]
		if ResourceLoader.exists(p):
			return load(p) as Texture2D
	return null


func _load_portraits() -> void:
	var hero := Roster.by_id(_route.get_protagonist_id())
	var rival := Roster.by_id(_chapter.rival_id)
	_left_portrait.texture = SpriteRig.get_portrait_texture(hero.sprite_dir)
	_right_portrait.texture = SpriteRig.get_portrait_texture(rival.sprite_dir)


func _start_intro() -> void:
	if _try_play_video(_chapter.video_path, "CAPÍTULO %d · %s" % [_chapter.number, _chapter.title.to_upper()]):
		return
	SceneTransition.change_scene("res://scenes/match.tscn")


func _try_play_video(vpath: String, caption: String) -> bool:
	if vpath.is_empty() or not ResourceLoader.exists(vpath):
		return false
	var stream := load(vpath) as VideoStream
	if stream == null:
		return false
	_showing_video = true
	_dialogue_layer.visible = false
	_ending_layer.visible = false
	_video_layer.visible = true
	_video_lbl.text = caption
	_video_player.stream = stream
	_video_player.play()
	return true


func _stop_video_and_continue() -> void:
	if not _showing_video:
		return
	_showing_video = false
	if _video_player.is_playing():
		_video_player.stop()
	_video_layer.visible = false
	if _ending_video_pending:
		_ending_video_pending = false
		_show_ending_card()
	elif is_inside_tree():
		SceneTransition.change_scene("res://scenes/match.tscn")


func _start_dialogue(_lines_in: Array[Dictionary], _tag_text: String) -> void:
	_dialogue_layer.visible = false
	_finish_dialogue()


func _show_current_line() -> void:
	var entry: Dictionary = _lines[_line_idx]
	var spk := Roster.by_id(String(entry.get("speaker_id", _route.id)))
	var side := String(entry.get("side", "left"))
	_speaker_lbl.text = spk.display_name
	_speaker_lbl.add_theme_color_override("font_color", spk.accent)
	_dialog_lbl.text = String(entry.get("text", ""))
	_left_portrait.modulate = Color.WHITE if side == "left" else Color(0.45, 0.45, 0.52, 0.8)
	_right_portrait.modulate = Color.WHITE if side == "right" else Color(0.45, 0.45, 0.52, 0.8)


func _advance_dialogue() -> void:
	Sfx.play("ui_click")
	_line_idx += 1
	if _line_idx >= _lines.size():
		_finish_dialogue()
	else:
		_show_current_line()


func _finish_dialogue() -> void:
	Sfx.play("ui_click")
	_advance_after_chapter()


func _advance_after_chapter() -> void:
	if GameState.story_cutscene_phase == "outro":
		var next_idx := GameState.story_chapter_idx + 1
		if GameState.start_story_chapter(_route.id, next_idx):
			_chapter = _route.get_chapter(next_idx)
			_load_stage_background(_chapter.stage_layers)
			_load_portraits()
			_start_intro()
		else:
			GameState.story_cutscene_phase = "ending"
			_start_ending()
	else:
		SceneTransition.change_scene("res://scenes/match.tscn")


func _start_ending() -> void:
	if _try_play_video(_route.ending_video_path, "EPÍLOGO · %s" % _route.title.to_upper()):
		_ending_video_pending = true
		return
	_show_ending_card()


func _show_ending_card() -> void:
	_dialogue_layer.visible = false
	_video_layer.visible = false
	_ending_layer.visible = true
	var hero := Roster.by_id(_route.get_protagonist_id())
	_ending_portrait.texture = SpriteRig.get_portrait_texture(hero.sprite_dir)
	_ending_badge.text = "★ %d / %d CAPÍTULOS COMPLETADOS ★" % [_route.get_chapter_count(), _route.get_chapter_count()]
	_ending_title.text = _route.ending_title
	_ending_body.text = _route.ending_text
	_btn_back_hub.focus_mode = Control.FOCUS_ALL
	_btn_back_hub.grab_focus()
