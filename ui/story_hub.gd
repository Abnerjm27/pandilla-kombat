extends Control
## Mapa scrolleable e interactivo del Modo Historia con nubes dinámicas (editable en res://scenes/story_hub.tscn).

const GF := preload("res://ui/gamepad_focus.gd")
const PAN_SPEED := 520.0
const CLOUD_CLEAR_RADIUS := 360.0
const NODE_ACTIVE_TEX := preload("res://assets/ui/chapter_node_active.png")
const NODE_DONE_TEX := preload("res://assets/ui/chapter_node_done.png")
const NODE_LOCKED_TEX := preload("res://assets/ui/chapter_node_locked.png")
const LOCK_TEX := preload("res://assets/ui/icono_candado.png")
const GLOW_TEX := preload("res://assets/ui/particula_glow.png")

@onready var _btn_volver: TextureButton = $TopBar/BtnVolver
@onready var _title_label: Label = $TopBar/TitleLabel
@onready var _btn_diff: Button = $TopBar/BtnDifficulty
@onready var _route_buttons: HBoxContainer = $RouteBar/RouteScroll/RouteButtons
@onready var _map_viewport: Control = $MapViewport
@onready var _map_canvas: Control = $MapViewport/MapCanvas
@onready var _map_bg: TextureRect = $MapViewport/MapCanvas/MapBg
@onready var _road_path: Line2D = $MapViewport/MapCanvas/RoadPath
@onready var _nodes_container: Control = $MapViewport/MapCanvas/NodesContainer
@onready var _clouds_layer: Control = $MapViewport/MapCanvas/CloudsLayer

@onready var _chapter_card: Control = $ChapterCard
@onready var _rival_portrait: TextureRect = $ChapterCard/RivalPortrait
@onready var _card_tag: Label = $ChapterCard/CardTag
@onready var _card_title: Label = $ChapterCard/CardTitle
@onready var _card_desc: Label = $ChapterCard/CardDesc
@onready var _btn_play: Button = $ChapterCard/BtnPlayChapter

var _selected_route_id: String = "c1"
var _selected_chapter_idx: int = 0
var _route_btns_map: Dictionary = {}
var _dragging: bool = false
var _cloud_base_pos: Dictionary = {}
var _default_slot_positions: Array[Vector2] = []
var _default_canvas_size: Vector2 = Vector2(2200.0, 900.0)
var _map_offset: Vector2 = Vector2.ZERO
var _glow_ring: Node2D
var _node_buttons: Array[Button] = []


func _ready() -> void:
	GameState.story_mode = false
	Sfx.play_bgm("bgm_menu")
	_btn_volver.focus_mode = Control.FOCUS_NONE
	_btn_diff.focus_mode = Control.FOCUS_NONE
	_btn_play.focus_mode = Control.FOCUS_NONE
	_style_diff_button()
	ArcadeButtonStyle.apply(_btn_play, "green")
	_btn_diff.pressed.connect(_cycle_story_difficulty)
	_btn_volver.pressed.connect(func() -> void:
		if SceneTransition._busy:
			return
		Sfx.play("ui_click")
		SceneTransition.change_scene("res://scenes/story_select.tscn"))
	_btn_play.pressed.connect(_launch_selected_chapter)

	_glow_ring = SelectedChapterGlow.new()
	_glow_ring.z_index = 25
	_map_canvas.add_child(_glow_ring)

	_default_canvas_size = _map_canvas.size
	for slot in _nodes_container.get_children():
		if slot is Control:
			_default_slot_positions.append(slot.position)

	for cloud in _clouds_layer.get_children():
		if cloud is Control:
			_cloud_base_pos[cloud] = cloud.position

	if StoryRoutes.has_route(GameState.story_route_id):
		_selected_route_id = GameState.story_route_id
	_refresh_difficulty_ui()
	_build_route_bar()
	_select_route(_selected_route_id)


func _process(delta: float) -> void:
	var rx := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var ry := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	var dir := Vector2(rx if absf(rx) > 0.25 else 0.0, ry if absf(ry) > 0.25 else 0.0)
	if dir.length_squared() > 0.01:
		_pan_map(-dir.normalized() * PAN_SPEED * delta)


func _unhandled_input(event: InputEvent) -> void:
	if SceneTransition._busy:
		return
	if event.is_action_pressed("ui_cancel"):
		Sfx.play("ui_click")
		SceneTransition.change_scene("res://scenes/story_select.tscn")
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			if not _btn_play.disabled:
				_launch_selected_chapter()
			get_viewport().set_input_as_handled()
			return
	elif event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_A:
			if not _btn_play.disabled:
				_launch_selected_chapter()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("ui_left"):
		_step_chapter(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_step_chapter(1)
		get_viewport().set_input_as_handled()


func _style_diff_button() -> void:
	ArcadeButtonStyle.apply(_btn_diff, "blue", -1, true)


func _cycle_story_difficulty() -> void:
	Sfx.play("ui_click")
	GameState.story_difficulty = (GameState.story_difficulty % 4) + 1
	GameState.save_story_progress()
	_refresh_difficulty_ui()
	_select_chapter(_selected_chapter_idx)


func _refresh_difficulty_ui() -> void:
	var lvl := clampi(GameState.story_difficulty, 1, 4)
	_btn_diff.text = "IA: %s" % GameState.get_difficulty_name(lvl)
	var col := Color("80ed99") if lvl == 1 else (Color("55f2ff") if lvl == 2 else (Color("ffd166") if lvl == 3 else Color("ff4d5e")))
	_btn_diff.add_theme_color_override("font_color", col)


func _step_chapter(delta_idx: int) -> void:
	var route := StoryRoutes.get_route(_selected_route_id)
	var total := route.get_chapter_count()
	if total <= 0:
		return
	var max_unlocked := mini(total - 1, GameState.get_story_completed(_selected_route_id))
	var next_idx := clampi(_selected_chapter_idx + delta_idx, 0, max_unlocked)
	if next_idx != _selected_chapter_idx:
		Sfx.play("ui_hover", -4.0)
		_select_chapter(next_idx)
		var slot := _get_slot(next_idx)
		if slot != null:
			_center_map_on(slot.position + slot.size * 0.5)


func _shift_route(delta_idx: int) -> void:
	var all_chars := Roster.get_story_roster()
	if all_chars.is_empty():
		return
	var cur := 0
	for i in all_chars.size():
		if all_chars[i].id == _selected_route_id:
			cur = i
			break
	var next_i := posmod(cur + delta_idx, all_chars.size())
	Sfx.play("ui_click")
	_select_route(all_chars[next_i].id)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_pan_map(Vector2(140, 0))
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_pan_map(Vector2(-140, 0))
		elif event.button_index == MOUSE_BUTTON_LEFT:
			var on_card := (_chapter_card != null and _chapter_card.visible and _chapter_card.get_global_rect().has_point(event.global_position))
			_dragging = event.pressed and not on_card and _map_viewport.get_global_rect().has_point(event.global_position)
	elif event is InputEventMouseMotion and _dragging:
		_pan_map(event.relative)


func _pan_map(delta_pos: Vector2) -> void:
	var vp := _map_viewport.size
	var min_x := minf(0.0, vp.x - _map_canvas.size.x)
	var min_y := minf(0.0, vp.y - _map_canvas.size.y)
	_map_offset.x = clampf(_map_offset.x + delta_pos.x, min_x, 0.0)
	_map_offset.y = clampf(_map_offset.y + delta_pos.y, min_y, 0.0)
	_map_canvas.position = _map_offset
	_update_clouds()


func _center_map_on(canvas_point: Vector2) -> void:
	var target := (_map_viewport.size * 0.5) - canvas_point
	_map_offset = Vector2.ZERO
	_pan_map(target)


func _update_clouds() -> void:
	var view_center: Vector2 = -_map_offset + (_map_viewport.size * 0.5)
	for cloud in _clouds_layer.get_children():
		var c_ctrl: Control = cloud as Control
		if c_ctrl == null:
			continue
		var base_pos: Vector2 = _cloud_base_pos.get(c_ctrl, c_ctrl.position)
		var cloud_center: Vector2 = base_pos + (c_ctrl.size * 0.5)
		var diff: Vector2 = cloud_center - view_center
		var dist: float = diff.length()
		var t: float = clampf((dist - 120.0) / CLOUD_CLEAR_RADIUS, 0.0, 1.0)
		c_ctrl.modulate.a = lerpf(0.08, 0.92, t)
		var push_dir: Vector2 = diff.normalized() if dist > 1.0 else Vector2.UP
		c_ctrl.position = base_pos + push_dir * ((1.0 - t) * 55.0)


func _build_route_bar() -> void:
	for child in _route_buttons.get_children():
		child.queue_free()
	_route_btns_map.clear()

	for c: CharacterData in Roster.get_story_roster():
		var acts := StoryRoutes.get_acts_for_character(c.id)
		if not acts.is_empty():
			for act: Dictionary in acts:
				if not bool(act.get("unlocked", false)):
					continue
				var rid := str(act.get("route_id", c.id))
				var total := StoryRoutes.get_chapter_count(rid)
				var done := mini(total, GameState.get_story_completed(rid))
				var act_tag := "P1" if rid == "c1" else "P2"
				var btn := Button.new()
				btn.focus_mode = Control.FOCUS_NONE
				btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				btn.add_theme_font_size_override("font_size", 13)
				btn.text = " %s %s (%d/%d) " % [c.display_name, act_tag, done, total]
				btn.pressed.connect(func() -> void:
					Sfx.play("ui_click")
					_select_route(rid))
				_route_buttons.add_child(btn)
				_route_btns_map[rid] = btn
			continue
		var total := StoryRoutes.get_chapter_count(c.id)
		var done := mini(total, GameState.get_story_completed(c.id))
		var btn := Button.new()
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_size_override("font_size", 13)
		btn.text = " %s (%d/%d) " % [c.display_name, done, total] if total > 0 else " %s (Próx.) " % c.display_name
		btn.modulate = Color.WHITE if total > 0 else Color(0.65, 0.68, 0.75, 0.85)
		btn.pressed.connect(func() -> void:
			Sfx.play("ui_click")
			_select_route(c.id))
		_route_buttons.add_child(btn)
		_route_btns_map[c.id] = btn


func _select_route(char_id: String) -> void:
	_selected_route_id = char_id
	var route := StoryRoutes.get_route(char_id)
	var c := Roster.by_id(route.get_protagonist_id())
	var act_txt := (" · " + route.act_label) if not route.act_label.is_empty() else ""
	_title_label.text = "HISTORIA DE %s%s · IA %s" % [c.display_name.to_upper(), act_txt, GameState.get_difficulty_name(GameState.story_difficulty)]
	_refresh_route_bar_styles(c.accent)
	_populate_map_nodes(route)

	var total := route.get_chapter_count()
	if total == 0:
		_select_coming_soon(c)
		return
	var done := mini(total - 1, GameState.get_story_completed(char_id))
	_select_chapter(done)
	var slot := _get_slot(done)
	if slot != null:
		_center_map_on(slot.position + slot.size * 0.5)


func _refresh_route_bar_styles(_accent: Color) -> void:
	for cid: String in _route_btns_map.keys():
		var btn: Button = _route_btns_map[cid]
		var sel := (cid == _selected_route_id)
		ArcadeButtonStyle.apply(btn, "gold" if sel else "slate", 13, true)


func _populate_map_nodes(route: StoryRouteData) -> void:
	var map_path := route.map_texture_path if (not route.map_texture_path.is_empty() and ResourceLoader.exists(route.map_texture_path)) else "res://assets/ui/story_map_bg.png"
	if _map_bg != null and ResourceLoader.exists(map_path):
		_map_bg.texture = load(map_path) as Texture2D
	_map_canvas.size = route.map_canvas_size if route.map_canvas_size.x > 0.0 and route.map_canvas_size.y > 0.0 else _default_canvas_size
	_road_path.clear_points()
	_node_buttons.clear()
	var total := route.get_chapter_count()
	var done := GameState.get_story_completed(route.id)
	var slots := _nodes_container.get_children()

	for i in slots.size():
		var slot: Control = slots[i]
		for ch_node in slot.get_children():
			ch_node.queue_free()
		if i < route.map_node_positions.size():
			slot.position = route.map_node_positions[i] - slot.size * 0.5
		elif i < _default_slot_positions.size():
			slot.position = _default_slot_positions[i]
		if i >= total:
			slot.visible = false
			continue
		slot.visible = true
		var center := slot.position + slot.size * 0.5
		_road_path.add_point(center)
		var ch := route.get_chapter(i)
		var btn := _make_map_node_btn(i, ch, i <= done, i < done)
		slot.add_child(btn)
		_node_buttons.append(btn)


func _make_map_node_btn(idx: int, ch: StoryChapterData, unlocked: bool, completed: bool) -> Button:
	var btn := Button.new()
	btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn.focus_mode = Control.FOCUS_NONE
	btn.disabled = not unlocked
	btn.pivot_offset = Vector2(40.0, 62.0)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW
	btn.text = ""

	var empty_st := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", empty_st)
	btn.add_theme_stylebox_override("hover", empty_st)
	btn.add_theme_stylebox_override("pressed", empty_st)
	btn.add_theme_stylebox_override("disabled", empty_st)

	var medallion := TextureRect.new()
	medallion.set_anchors_preset(Control.PRESET_FULL_RECT)
	medallion.offset_left = -4
	medallion.offset_top = -4
	medallion.offset_right = 4
	medallion.offset_bottom = 4
	medallion.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	medallion.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	medallion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	medallion.texture = NODE_DONE_TEX if completed else (NODE_ACTIVE_TEX if unlocked else NODE_LOCKED_TEX)
	medallion.modulate = Color.WHITE if unlocked else Color(0.86, 0.88, 0.94, 0.92)
	btn.add_child(medallion)

	if unlocked:
		var num_lbl := Label.new()
		num_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		num_lbl.offset_top = 4 if completed else 0
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		num_lbl.text = "%d" % ch.number
		num_lbl.add_theme_font_size_override("font_size", 26)
		num_lbl.add_theme_color_override("font_color", Color.WHITE)
		num_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08, 1.0))
		num_lbl.add_theme_constant_override("outline_size", 6)
		btn.add_child(num_lbl)
	else:
		var lock_icon := TextureRect.new()
		lock_icon.offset_left = 22
		lock_icon.offset_top = 13
		lock_icon.offset_right = 58
		lock_icon.offset_bottom = 49
		lock_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock_icon.texture = LOCK_TEX
		btn.add_child(lock_icon)

		var num_lbl := Label.new()
		num_lbl.offset_left = 0
		num_lbl.offset_top = 49
		num_lbl.offset_right = 80
		num_lbl.offset_bottom = 74
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		num_lbl.text = "%d" % ch.number
		num_lbl.add_theme_font_size_override("font_size", 14)
		num_lbl.add_theme_color_override("font_color", Color(0.76, 0.80, 0.88, 0.92))
		num_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08, 1.0))
		num_lbl.add_theme_constant_override("outline_size", 4)
		btn.add_child(num_lbl)

	if unlocked:
		btn.mouse_entered.connect(func() -> void:
			btn.scale = Vector2(1.12, 1.12)
			btn.self_modulate = Color(1.18, 1.18, 1.24, 1.0))
		btn.mouse_exited.connect(func() -> void:
			var is_sel := (_selected_chapter_idx == idx)
			btn.scale = Vector2(1.10, 1.10) if is_sel else Vector2.ONE
			btn.self_modulate = Color(1.15, 1.15, 1.20, 1.0) if is_sel else Color.WHITE)
		btn.pressed.connect(func() -> void:
			Sfx.play("ui_click")
			_select_chapter(idx))
	return btn


func _get_slot(idx: int) -> Control:
	if idx >= 0 and idx < _nodes_container.get_child_count():
		return _nodes_container.get_child(idx) as Control
	return null


func _select_chapter(idx: int) -> void:
	_selected_chapter_idx = idx
	var ch := StoryRoutes.get_chapter(_selected_route_id, idx)
	if ch == null:
		return
	var rival := Roster.by_id(ch.rival_id)
	_rival_portrait.texture = SpriteRig.get_portrait_texture(rival.sprite_dir)
	var mode_str := "5 JEFES · CONSEJO" if not ch.gauntlet_ids.is_empty() else ("2v2 TAG" if ch.tag_mode else "1v1")
	_card_tag.text = "CAPÍTULO %d · %s · IA %s" % [ch.number, mode_str, GameState.get_difficulty_name(GameState.story_difficulty)]
	_card_title.text = ch.title
	_card_desc.text = ch.subtitle
	_btn_play.disabled = false
	_btn_play.text = "▶ JUGAR CAPÍTULO %d" % ch.number
	var slot := _get_slot(idx)
	if _glow_ring != null and slot != null:
		_glow_ring.visible = true
		_glow_ring.position = _nodes_container.position + slot.position + slot.size * 0.5
	for i in _node_buttons.size():
		var b := _node_buttons[i]
		if not is_instance_valid(b):
			continue
		var is_sel := (i == idx)
		b.scale = Vector2(1.10, 1.10) if is_sel else Vector2.ONE
		b.self_modulate = Color(1.15, 1.15, 1.20, 1.0) if is_sel else Color.WHITE
		b.z_index = 4 if is_sel else 0


func _select_coming_soon(c: CharacterData) -> void:
	_rival_portrait.texture = SpriteRig.get_portrait_texture(c.sprite_dir)
	_card_tag.text = "%s · PRÓXIMAMENTE" % c.display_name.to_upper()
	_card_title.text = "Historia en desarrollo"
	_card_desc.text = "Los capítulos y videos propios de %s se añadirán pronto." % c.display_name
	_btn_play.disabled = true
	_btn_play.text = "PRÓXIMAMENTE"
	if _glow_ring != null:
		_glow_ring.visible = false
	_update_clouds()


func _launch_selected_chapter() -> void:
	if SceneTransition._busy:
		return
	Sfx.play("ui_click")
	if GameState.start_story_chapter(_selected_route_id, _selected_chapter_idx):
		SceneTransition.change_scene("res://scenes/story_cutscene.tscn")


class SelectedChapterGlow extends Node2D:
	const SPARKLE_COLS := [
		Color(1.0, 0.90, 0.42, 1.0),
		Color(0.35, 0.94, 1.0, 1.0),
		Color(1.0, 1.0, 1.0, 1.0),
	]
	var _t: float = 0.0
	var _emit_cd: float = 0.0
	var _sparkles: Array[Dictionary] = []

	func _process(delta: float) -> void:
		if not visible:
			return
		_t += delta
		_emit_cd -= delta
		if _emit_cd <= 0.0:
			_emit_cd = 0.065
			var ang := randf() * TAU
			var rad := randf_range(26.0, 46.0)
			_sparkles.append({
				"pos": Vector2.from_angle(ang) * rad,
				"vel": Vector2(randf_range(-12.0, 12.0), randf_range(-48.0, -22.0)),
				"age": 0.0,
				"life": randf_range(0.40, 0.72),
				"size": randf_range(4.5, 8.5),
				"rot": randf_range(0.0, PI),
				"color": SPARKLE_COLS[randi() % SPARKLE_COLS.size()],
			})
			if _sparkles.size() > 26:
				_sparkles.pop_front()
		GF.step_sparkles(_sparkles, delta)
		queue_redraw()

	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(_t * 4.5)
		if GLOW_TEX != null:
			var r := 64.0 + pulse * 6.0
			draw_texture_rect(GLOW_TEX, Rect2(Vector2(-r, -r), Vector2(r * 2.0, r * 2.0)), false, Color(0.35, 0.92, 1.0, 0.24 + 0.14 * pulse))
		GF.draw_sparkles(self, _sparkles)
