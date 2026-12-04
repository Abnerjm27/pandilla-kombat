class_name TouchControls
extends CanvasLayer
## Controles táctiles multitouch exclusivos para móvil usando nodos TouchScreenButton.

signal pause_requested()
signal fatality_requested()
signal interact_requested()

const BASE_BTN_SCALE := 0.48
const PAUSE_BTN_SCALE := 0.40
const DPAD_OFFSET := 52.0

const JOY_BASE_SCALE := 0.78
const JOY_KNOB_SCALE := 0.62
const JOY_MAX_RADIUS := 54.0
const JOY_HIT_RADIUS := 118.0
const JOY_DEADZONE := 16.0
const JOY_VERT_DEADZONE := 26.0

var _f1: Fighter = null
var _f2: Fighter = null
var _tag_mode: bool = false
var _combat_visible: bool = true
var _finish_mode: bool = false
var _domain_guard_mode: bool = false
var _pulse_t: float = 0.0
var _fade_accum: float = 0.0
var _left_fade: float = 1.0
var _right_fade: float = 1.0

var _anchors: Dictionary = {}
var _buttons: Dictionary = {}
var _pressed_map: Dictionary = {}
var _action_keys: Array[String] = ["up", "down", "left", "right", "light", "heavy", "special", "block", "domain", "tag", "pause"]

var _fatality_anchor: Node2D = null
var _fatality_btn: TouchScreenButton = null
var _interact_anchor: Node2D = null
var _interact_btn: TouchScreenButton = null
var _interact_available: bool = false
var _guard_hint_lbl: Label = null

var _dpad_root: Node2D = null
var _joy_root: Node2D = null
var _joy_base: Sprite2D = null
var _joy_knob: Sprite2D = null
var _joy_touch_idx: int = -1
var _joy_mouse_active: bool = false
var _joy_dirs: Dictionary = {"left": false, "right": false, "up": false, "down": false}


func _gs() -> Node:
	return get_node_or_null("/root/GameState")


func _ready() -> void:
	layer = 55
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_buttons()
	var gs := _gs()
	if gs != null:
		if not gs.touch_layout_changed.is_connected(apply_layout):
			gs.touch_layout_changed.connect(apply_layout)
		if not gs.input_schemes_changed.is_connected(_refresh_visibility):
			gs.input_schemes_changed.connect(_refresh_visibility)
	apply_layout()
	_refresh_visibility()


func setup(f1: Fighter, tag_mode: bool, f2: Fighter = null) -> void:
	_f1 = f1
	_f2 = f2
	_tag_mode = tag_mode
	apply_layout()
	_refresh_visibility()


func set_fighters(f1: Fighter, f2: Fighter) -> void:
	_f1 = f1
	_f2 = f2


func set_combat_visible(vis: bool) -> void:
	_combat_visible = vis
	_refresh_visibility()


func set_finish_mode(on: bool) -> void:
	_finish_mode = on
	if _fatality_anchor != null:
		_fatality_anchor.visible = on and not _domain_guard_mode
	_refresh_visibility()


func set_domain_guard_mode(on: bool) -> void:
	_domain_guard_mode = on
	_refresh_visibility()


func set_interact_available(on: bool) -> void:
	_interact_available = on
	_sync_interact_visibility()


func _sync_interact_visibility() -> void:
	if _interact_anchor != null:
		_interact_anchor.visible = visible and _interact_available and _combat_visible and not _finish_mode and not _domain_guard_mode


func _exit_tree() -> void:
	_release_joystick()


func _refresh_visibility() -> void:
	var gs := _gs()
	var paused := is_inside_tree() and get_tree().paused
	var allow := (gs != null and bool(gs.call("should_show_touch_controls")))
	var show_touch := allow and (_combat_visible or _finish_mode or _domain_guard_mode) and not paused
	visible = show_touch
	var sc := clampf(float(gs.get("touch_scale")) if gs != null else 1.0, 0.70, 1.35)
	if _domain_guard_mode:
		if _dpad_root != null:
			_dpad_root.visible = false
		for d in ["up", "down", "left", "right"]:
			var dbtn := _buttons.get(d) as TouchScreenButton
			if dbtn != null:
				dbtn.visible = false
		if _joy_root != null:
			_joy_root.visible = false
		_release_joystick()
		for k in _anchors.keys():
			if str(k) == "dpad":
				continue
			var anchor := _anchors.get(k) as Node2D
			if anchor != null:
				anchor.visible = (str(k) == "block")
				if str(k) == "block":
					anchor.scale = Vector2(sc * 1.30, sc * 1.30)
		if _guard_hint_lbl != null:
			_guard_hint_lbl.visible = true
	else:
		_sync_move_mode()
		for k in _anchors.keys():
			if str(k) == "dpad":
				continue
			var anchor := _anchors.get(k) as Node2D
			if anchor != null:
				anchor.visible = (_tag_mode if str(k) == "tag" else true)
				if str(k) == "block":
					anchor.scale = Vector2(sc, sc)
		if _guard_hint_lbl != null:
			_guard_hint_lbl.visible = false
	if _fatality_anchor != null:
		_fatality_anchor.visible = _finish_mode and not _domain_guard_mode
	_sync_interact_visibility()
	if not show_touch:
		for k in _pressed_map.keys():
			_pressed_map[k] = false
		_release_joystick()


func _sync_move_mode() -> void:
	var gs := _gs()
	var use_joy := (gs != null and str(gs.get("touch_move_mode")) == "joystick")
	if _dpad_root != null:
		_dpad_root.visible = not use_joy
	for d in ["up", "down", "left", "right"]:
		var btn := _buttons.get(d) as TouchScreenButton
		if btn != null:
			btn.visible = not use_joy
	if _joy_root != null:
		_joy_root.visible = use_joy
	if not use_joy:
		_release_joystick()


func _build_buttons() -> void:
	var dpad_root := Node2D.new()
	dpad_root.name = "DpadGroup"
	add_child(dpad_root)
	_dpad_root = dpad_root
	_anchors["dpad"] = dpad_root

	var arrow_tex := _load_tex("res://assets/ui/touch/touch_arrow.png")
	var dirs := [
		["up", "p1_up", Vector2(0.0, -DPAD_OFFSET), 0.0],
		["down", "p1_down", Vector2(0.0, DPAD_OFFSET), PI],
		["left", "p1_left", Vector2(-DPAD_OFFSET, 0.0), -PI * 0.5],
		["right", "p1_right", Vector2(DPAD_OFFSET, 0.0), PI * 0.5],
	]
	for item in dirs:
		var piv := Node2D.new()
		piv.name = "Pivot_" + str(item[0])
		piv.position = item[2]
		piv.rotation = float(item[3])
		dpad_root.add_child(piv)
		var btn := _create_touch_btn(str(item[0]), arrow_tex, str(item[1]), BASE_BTN_SCALE, true)
		piv.add_child(btn)

	var joy_root := Node2D.new()
	joy_root.name = "JoystickGroup"
	add_child(joy_root)
	_joy_root = joy_root

	var joy_base := Sprite2D.new()
	joy_base.name = "JoyBase"
	joy_base.texture = _load_tex("res://assets/ui/touch/touch_joy_base.png")
	joy_base.scale = Vector2(JOY_BASE_SCALE, JOY_BASE_SCALE)
	joy_root.add_child(joy_base)
	_joy_base = joy_base

	var joy_knob := Sprite2D.new()
	joy_knob.name = "JoyKnob"
	joy_knob.texture = _load_tex("res://assets/ui/touch/touch_joy_knob.png")
	joy_knob.scale = Vector2(JOY_KNOB_SCALE, JOY_KNOB_SCALE)
	joy_root.add_child(joy_knob)
	_joy_knob = joy_knob

	var specs := [
		["light", "res://assets/ui/touch/touch_light.png", "p1_light", BASE_BTN_SCALE],
		["heavy", "res://assets/ui/touch/touch_heavy.png", "p1_heavy", BASE_BTN_SCALE],
		["special", "res://assets/ui/touch/touch_special.png", "p1_special", BASE_BTN_SCALE],
		["block", "res://assets/ui/touch/touch_block.png", "p1_block", BASE_BTN_SCALE],
		["domain", "res://assets/ui/touch/touch_domain.png", "p1_domain", BASE_BTN_SCALE * 1.05],
		["tag", "res://assets/ui/touch/touch_tag.png", "p1_tag", BASE_BTN_SCALE * 0.92],
		["pause", "res://assets/ui/touch/touch_pause.png", "", PAUSE_BTN_SCALE],
	]
	for sp in specs:
		var key := str(sp[0])
		var anchor := Node2D.new()
		anchor.name = "Anchor_" + key
		if key == "pause":
			anchor.z_index = 20
		add_child(anchor)
		_anchors[key] = anchor
		var tex := _load_tex(str(sp[1]))
		var btn := _create_touch_btn(key, tex, str(sp[2]), float(sp[3]), false)
		anchor.add_child(btn)
		if key == "block":
			_guard_hint_lbl = Label.new()
			_guard_hint_lbl.text = "¡MANTÉN BLOQ!"
			_guard_hint_lbl.position = Vector2(-95.0, -78.0)
			_guard_hint_lbl.size = Vector2(190.0, 28.0)
			_guard_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_guard_hint_lbl.add_theme_font_size_override("font_size", 16)
			_guard_hint_lbl.add_theme_color_override("font_color", Color("70f3ff"))
			_guard_hint_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
			_guard_hint_lbl.add_theme_constant_override("outline_size", 5)
			_guard_hint_lbl.visible = false
			anchor.add_child(_guard_hint_lbl)

	_fatality_anchor = Node2D.new()
	_fatality_anchor.name = "Anchor_fatality"
	_fatality_anchor.position = Vector2(640.0, 520.0)
	_fatality_anchor.visible = false
	add_child(_fatality_anchor)
	var fat_tex := _load_tex("res://assets/ui/touch/touch_domain.png")
	_fatality_btn = TouchScreenButton.new()
	_fatality_btn.name = "Touch_fatality"
	_fatality_btn.texture_normal = fat_tex
	_fatality_btn.scale = Vector2(0.68, 0.68)
	_fatality_btn.shape_centered = true
	if fat_tex != null:
		var fsz := fat_tex.get_size()
		_fatality_btn.position = -fsz * 0.5 * 0.68
	var fcircle := CircleShape2D.new()
	fcircle.radius = 96.0
	_fatality_btn.shape = fcircle
	_fatality_btn.pressed.connect(func() -> void: fatality_requested.emit())
	_fatality_anchor.add_child(_fatality_btn)
	var fat_lbl := Label.new()
	fat_lbl.text = "¡FATALITY!"
	fat_lbl.position = Vector2(-90.0, 52.0)
	fat_lbl.size = Vector2(180.0, 32.0)
	fat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fat_lbl.add_theme_font_size_override("font_size", 20)
	fat_lbl.add_theme_color_override("font_color", Color("ffd166"))
	fat_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	fat_lbl.add_theme_constant_override("outline_size", 6)
	_fatality_anchor.add_child(fat_lbl)

	_interact_anchor = Node2D.new()
	_interact_anchor.name = "Anchor_interact"
	_interact_anchor.position = Vector2(880.0, 505.0)
	_interact_anchor.visible = false
	add_child(_interact_anchor)
	var int_tex := _load_tex("res://assets/ui/touch/touch_special.png")
	_interact_btn = TouchScreenButton.new()
	_interact_btn.name = "Touch_interact"
	_interact_btn.texture_normal = int_tex
	_interact_btn.scale = Vector2(BASE_BTN_SCALE * 0.98, BASE_BTN_SCALE * 0.98)
	_interact_btn.shape_centered = true
	if int_tex != null:
		var isz := int_tex.get_size()
		_interact_btn.position = -isz * 0.5 * BASE_BTN_SCALE * 0.98
	var icircle := CircleShape2D.new()
	icircle.radius = 74.0
	_interact_btn.shape = icircle
	_interact_btn.pressed.connect(func() -> void: interact_requested.emit())
	_interact_anchor.add_child(_interact_btn)
	var int_lbl := Label.new()
	int_lbl.text = "¡LANZAR!"
	int_lbl.position = Vector2(-72.0, 38.0)
	int_lbl.size = Vector2(144.0, 28.0)
	int_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	int_lbl.add_theme_font_size_override("font_size", 16)
	int_lbl.add_theme_color_override("font_color", Color("70f3ff"))
	int_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	int_lbl.add_theme_constant_override("outline_size", 5)
	_interact_anchor.add_child(int_lbl)


func _create_touch_btn(key: String, tex: Texture2D, act: String, b_scale: float, passby: bool) -> TouchScreenButton:
	var btn := TouchScreenButton.new()
	btn.name = "Touch_" + key
	btn.texture_normal = tex
	btn.scale = Vector2(b_scale, b_scale)
	btn.passby_press = passby
	btn.shape_centered = true
	if tex != null:
		var sz := tex.get_size()
		btn.position = -sz * 0.5 * b_scale
		var circle := CircleShape2D.new()
		circle.radius = maxf(sz.x, sz.y) * 0.56
		btn.shape = circle
	if not act.is_empty():
		btn.action = act
	_buttons[key] = btn
	_pressed_map[key] = false
	btn.pressed.connect(func() -> void:
		_pressed_map[key] = true
		if key == "pause":
			pause_requested.emit())
	btn.released.connect(func() -> void:
		_pressed_map[key] = false)
	return btn


func apply_layout() -> void:
	var gs := _gs()
	if gs == null:
		return
	var sc := clampf(float(gs.get("touch_scale")), 0.70, 1.35)
	for key in _anchors.keys():
		var a := _anchors[key] as Node2D
		if a == null:
			continue
		a.position = gs.call("get_touch_position", str(key))
		a.scale = Vector2(sc, sc)
	if _joy_root != null:
		_joy_root.position = gs.call("get_touch_position", "dpad")
		_joy_root.scale = Vector2(sc, sc)
	if _interact_anchor != null:
		_interact_anchor.position = gs.call("get_touch_position", "interact")
		_interact_anchor.scale = Vector2(sc, sc)
	_sync_move_mode()
	_refresh_visibility()


func _input(event: InputEvent) -> void:
	if not visible or _joy_root == null or not _joy_root.visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed and _joy_touch_idx == -1:
			var hit_r := JOY_HIT_RADIUS * maxf(_joy_root.scale.x, 0.5)
			if event.position.distance_to(_joy_root.global_position) <= hit_r:
				_joy_touch_idx = event.index
				_update_joystick(event.position)
				get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == _joy_touch_idx:
			_release_joystick()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		if event.index == _joy_touch_idx:
			_update_joystick(event.position)
			get_viewport().set_input_as_handled()
	else:
		var gs := _gs()
		if gs != null and bool(gs.get("test_mobile_override")) and not OS.has_feature("mobile"):
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
				if event.pressed and not _joy_mouse_active:
					var hit_r := JOY_HIT_RADIUS * maxf(_joy_root.scale.x, 0.5)
					if event.position.distance_to(_joy_root.global_position) <= hit_r:
						_joy_mouse_active = true
						_update_joystick(event.position)
						get_viewport().set_input_as_handled()
				elif not event.pressed and _joy_mouse_active:
					_release_joystick()
					get_viewport().set_input_as_handled()
			elif event is InputEventMouseMotion and _joy_mouse_active:
				_update_joystick(event.position)
				get_viewport().set_input_as_handled()


func _update_joystick(screen_pos: Vector2) -> void:
	if _joy_root == null:
		return
	var sc := maxf(_joy_root.scale.x, 0.01)
	var local_v := (screen_pos - _joy_root.global_position) / sc
	if _joy_knob != null:
		_joy_knob.position = local_v.limit_length(JOY_MAX_RADIUS)
	_set_joy_dir("left", local_v.x < -JOY_DEADZONE)
	_set_joy_dir("right", local_v.x > JOY_DEADZONE)
	_set_joy_dir("up", local_v.y < -JOY_VERT_DEADZONE)
	_set_joy_dir("down", local_v.y > JOY_VERT_DEADZONE)


func _set_joy_dir(dir_name: String, want: bool) -> void:
	var prev := bool(_joy_dirs.get(dir_name, false))
	if prev == want:
		return
	_joy_dirs[dir_name] = want
	var act := "p1_" + dir_name
	if want:
		Input.action_press(act)
	else:
		Input.action_release(act)


func _release_joystick() -> void:
	_joy_touch_idx = -1
	_joy_mouse_active = false
	if _joy_knob != null:
		_joy_knob.position = Vector2.ZERO
	for d: String in ["left", "right", "up", "down"]:
		_set_joy_dir(d, false)


func _fighter_overlaps_zone(zone_center: Vector2, radius: float) -> bool:
	for f: Fighter in [_f1, _f2]:
		if f == null or not is_instance_valid(f) or not f.visible or not f.active:
			continue
		var origin: Vector2 = f.get_global_transform_with_canvas().origin
		# Check body span (feet at origin.y, torso at -105, head at -195)
		for dy: float in [0.0, -105.0, -195.0]:
			if (origin + Vector2(0.0, dy)).distance_to(zone_center) <= radius:
				return true
	return false


func _update_auto_fade(delta: float, sc: float) -> void:
	var left_node: Node2D = _joy_root if (_joy_root != null and _joy_root.visible) else _dpad_root
	var left_hit := false
	if left_node != null and left_node.visible and not _domain_guard_mode:
		left_hit = _fighter_overlaps_zone(left_node.global_position, 155.0 * sc)
	var right_hit := false
	if not _domain_guard_mode and not _finish_mode:
		var r_nodes: Array[Node2D] = []
		for rk: String in ["light", "heavy", "special", "block", "domain", "tag"]:
			var a := _anchors.get(rk) as Node2D
			if a != null and a.visible:
				r_nodes.append(a)
		if _interact_anchor != null and _interact_anchor.visible:
			r_nodes.append(_interact_anchor)
		for a in r_nodes:
			if _fighter_overlaps_zone(a.global_position, 135.0 * sc):
				right_hit = true
				break
	var step := clampf(delta * 10.0, 0.0, 1.0)
	_left_fade = lerpf(_left_fade, 0.36 if left_hit else 1.0, step)
	_right_fade = lerpf(_right_fade, 0.36 if right_hit else 1.0, step)


func _set_mod(item: CanvasItem, col: Color) -> void:
	if item != null and not item.modulate.is_equal_approx(col):
		item.modulate = col


func _process(delta: float) -> void:
	var gs := _gs()
	var allow := (gs != null and bool(gs.call("should_show_touch_controls")))
	var want_vis := allow and (_combat_visible or _finish_mode or _domain_guard_mode) and not (is_inside_tree() and get_tree().paused)
	if visible != want_vis:
		visible = want_vis
	if not visible:
		return
	_pulse_t += delta
	var sc := clampf(float(gs.get("touch_scale")) if gs != null else 1.0, 0.70, 1.35)
	_fade_accum += delta
	if _fade_accum >= 0.066:
		_update_auto_fade(_fade_accum, sc)
		_fade_accum = 0.0
	var base_a := clampf(float(gs.get("touch_opacity")) if gs != null else 0.38, 0.15, 1.00)
	if _finish_mode and not _domain_guard_mode and _fatality_btn != null:
		var fp := 0.5 + 0.5 * sin(_pulse_t * 8.0)
		_set_mod(_fatality_btn, Color(1.28, 0.42 + 0.25 * fp, 0.42, 0.90 + 0.10 * fp))
	if _interact_anchor != null and _interact_anchor.visible and _interact_btn != null:
		var ip := 0.5 + 0.5 * sin(_pulse_t * 7.0)
		var ia := maxf(0.12, 0.92 * _right_fade)
		_set_mod(_interact_btn, Color(0.75 + 0.25 * ip, 1.15, 1.32, ia))
	if _joy_root != null and _joy_root.visible:
		var joy_active := (_joy_touch_idx != -1 or _joy_mouse_active)
		var raw_joy_a := minf(0.94, base_a + 0.36) if joy_active else base_a
		var joy_a := maxf(0.24 if joy_active else 0.12, raw_joy_a * _left_fade)
		var joy_col := Color(1.15, 1.15, 1.15, joy_a) if joy_active else Color(1.0, 1.0, 1.0, joy_a)
		_set_mod(_joy_base, joy_col)
		_set_mod(_joy_knob, joy_col)
	var domain_ready := (_f1 != null and is_instance_valid(_f1) and _f1.meter >= 100.0 and not _f1.domain_on)
	for k: String in _action_keys:
		var btn := _buttons.get(k) as TouchScreenButton
		if btn == null:
			continue
		var is_down := bool(_pressed_map.get(k, false))
		var side_fade := _left_fade if (k in ["up", "down", "left", "right"]) else (_right_fade if k != "pause" else 1.0)
		if k == "block" and _domain_guard_mode:
			var gp := 0.5 + 0.5 * sin(_pulse_t * 9.0)
			_set_mod(btn, Color(0.85 + 0.35 * gp, 1.15, 1.30, 0.92 + 0.08 * gp))
		elif k == "domain":
			if domain_ready:
				var pulse := 0.85 + 0.15 * sin(_pulse_t * 6.0)
				_set_mod(btn, Color(1.18, 1.08, 1.28, maxf(0.20, minf(0.96, base_a + 0.42 * pulse) * side_fade)))
			else:
				_set_mod(btn, Color(0.75, 0.75, 0.82, maxf(0.12, base_a * 0.55 * side_fade)))
		else:
			var raw_a := minf(0.94, base_a + 0.36) if is_down else base_a
			var alpha := maxf(0.24 if is_down else 0.12, raw_a * side_fade)
			_set_mod(btn, Color(1.15, 1.15, 1.15, alpha) if is_down else Color(1.0, 1.0, 1.0, alpha))


static func _load_tex(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
