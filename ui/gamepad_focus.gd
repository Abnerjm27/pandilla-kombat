class_name GamepadFocus
extends RefCounted
## Utilidad reutilizable para navegación con mando: elevación suave + destellos ("brillitos") estilo Path of the Crystal.

const GLOW_TEX := preload("res://assets/ui/particula_glow.png")


static func setup_ui_actions() -> void:
	_ensure_joy_btn("ui_accept", JOY_BUTTON_A)
	_ensure_joy_btn("ui_cancel", JOY_BUTTON_B)
	_ensure_joy_btn("ui_left", JOY_BUTTON_DPAD_LEFT)
	_ensure_joy_btn("ui_right", JOY_BUTTON_DPAD_RIGHT)
	_ensure_joy_btn("ui_up", JOY_BUTTON_DPAD_UP)
	_ensure_joy_btn("ui_down", JOY_BUTTON_DPAD_DOWN)
	_ensure_joy_axis("ui_left", JOY_AXIS_LEFT_X, -1.0)
	_ensure_joy_axis("ui_right", JOY_AXIS_LEFT_X, 1.0)
	_ensure_joy_axis("ui_up", JOY_AXIS_LEFT_Y, -1.0)
	_ensure_joy_axis("ui_down", JOY_AXIS_LEFT_Y, 1.0)


static func wire_vertical(items: Array) -> void:
	var valid: Array[Control] = []
	for item in items:
		var c := item as Control
		if c != null:
			c.focus_mode = Control.FOCUS_ALL
			valid.append(c)
	var n := valid.size()
	if n == 0:
		return
	for i in n:
		var prev_c := valid[posmod(i - 1, n)]
		var next_c := valid[posmod(i + 1, n)]
		valid[i].focus_neighbor_top = valid[i].get_path_to(prev_c)
		valid[i].focus_neighbor_bottom = valid[i].get_path_to(next_c)


static func wire_horizontal(items: Array) -> void:
	var valid: Array[Control] = []
	for item in items:
		var c := item as Control
		if c != null:
			c.focus_mode = Control.FOCUS_ALL
			valid.append(c)
	var n := valid.size()
	if n == 0:
		return
	for i in n:
		var prev_c := valid[posmod(i - 1, n)]
		var next_c := valid[posmod(i + 1, n)]
		valid[i].focus_neighbor_left = valid[i].get_path_to(prev_c)
		valid[i].focus_neighbor_right = valid[i].get_path_to(next_c)


static func attach_glow(scope: Node) -> Control:
	var ov := FocusGlowOverlay.new()
	ov.setup(scope)
	scope.add_child(ov)
	return ov


static func step_sparkles(sparkles: Array[Dictionary], delta: float) -> void:
	for i in range(sparkles.size() - 1, -1, -1):
		var sp: Dictionary = sparkles[i]
		sp["age"] = float(sp["age"]) + delta
		if float(sp["age"]) >= float(sp["life"]):
			sparkles.remove_at(i)
		else:
			sp["pos"] = Vector2(sp["pos"]) + Vector2(sp["vel"]) * delta
			sp["rot"] = float(sp["rot"]) + delta * 2.6


static func draw_sparkles(canvas: CanvasItem, sparkles: Array[Dictionary]) -> void:
	for sp: Dictionary in sparkles:
		var ratio := clampf(float(sp["age"]) / float(sp["life"]), 0.0, 1.0)
		var alpha := sin(ratio * PI)
		var pos: Vector2 = sp["pos"]
		var sz: float = float(sp["size"]) * (0.65 + 0.55 * alpha)
		var col: Color = sp["color"]
		var rot: float = float(sp["rot"])
		if GLOW_TEX != null:
			var gr := Rect2(pos - Vector2(sz * 1.9, sz * 1.9), Vector2(sz * 3.8, sz * 3.8))
			canvas.draw_texture_rect(GLOW_TEX, gr, false, Color(col.r, col.g, col.b, alpha * 0.55))
		var d1 := Vector2.from_angle(rot) * sz
		var d2 := Vector2.from_angle(rot + PI * 0.5) * sz
		canvas.draw_line(pos - d1, pos + d1, Color(col.r, col.g, col.b, alpha * 0.95), 2.0, true)
		canvas.draw_line(pos - d2, pos + d2, Color(col.r, col.g, col.b, alpha * 0.95), 2.0, true)
		canvas.draw_circle(pos, maxf(1.5, sz * 0.24), Color(1.0, 1.0, 1.0, alpha))


static func _ensure_joy_btn(action: String, btn_idx: int) -> void:
	if not InputMap.has_action(action):
		return
	for ev in InputMap.action_get_events(action):
		if ev is InputEventJoypadButton and ev.button_index == btn_idx and (ev.device == -1 or ev.device == 0):
			return
	var nev := InputEventJoypadButton.new()
	nev.button_index = btn_idx
	nev.device = -1
	InputMap.action_add_event(action, nev)


static func _ensure_joy_axis(action: String, axis_idx: int, axis_val: float) -> void:
	if not InputMap.has_action(action):
		return
	for ev in InputMap.action_get_events(action):
		if ev is InputEventJoypadMotion and ev.axis == axis_idx and signf(ev.axis_value) == signf(axis_val) and (ev.device == -1 or ev.device == 0):
			return
	var nev := InputEventJoypadMotion.new()
	nev.axis = axis_idx
	nev.axis_value = axis_val
	nev.device = -1
	InputMap.action_add_event(action, nev)


class FocusGlowOverlay extends Control:
	const LIFT_SCALE := Vector2(1.09, 1.09)
	const LIFT_Y := 7.0
	const BRIGHT_MOD := Color(1.24, 1.24, 1.32, 1.0)
	const SPARKLE_COLORS := [
		Color(1.0, 0.90, 0.42, 1.0),
		Color(0.35, 0.94, 1.0, 1.0),
		Color(1.0, 1.0, 1.0, 1.0),
	]

	var _scope: Node
	var _last_focused: Control = null
	var _rect: Rect2 = Rect2()
	var _active: bool = false
	var _t: float = 0.0
	var _emit_cd: float = 0.0
	var _sparkles: Array[Dictionary] = []
	var _tex_used_cache: Dictionary = {}

	func setup(scope_node: Node) -> void:
		_scope = scope_node
		top_level = true
		size = Vector2(1280.0, 720.0)
		z_index = 95
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _tight_global_rect(c: Control) -> Rect2:
		var gr := c.get_global_rect()
		var tb := c as TextureButton
		if tb == null or tb.texture_normal == null:
			return gr
		var tex := tb.texture_normal
		var tid := tex.get_instance_id()
		if not _tex_used_cache.has(tid):
			var img := tex.get_image()
			if img != null and not img.is_empty():
				var used := img.get_used_rect()
				var tsz := Vector2(tex.get_size())
				if tsz.x > 0.0 and tsz.y > 0.0 and used.size.x > 0 and used.size.y > 0:
					_tex_used_cache[tid] = Rect2(Vector2(used.position) / tsz, Vector2(used.size) / tsz)
				else:
					_tex_used_cache[tid] = Rect2(0, 0, 1, 1)
			else:
				_tex_used_cache[tid] = Rect2(0, 0, 1, 1)
		var norm: Rect2 = _tex_used_cache[tid]
		var drawn := gr
		if tb.stretch_mode == TextureButton.STRETCH_KEEP_ASPECT_CENTERED:
			var tsz := tex.get_size()
			if tsz.x > 0.0 and tsz.y > 0.0:
				var k := minf(gr.size.x / tsz.x, gr.size.y / tsz.y)
				var dsz := tsz * k
				drawn = Rect2(gr.position + (gr.size - dsz) * 0.5, dsz)
		return Rect2(drawn.position + drawn.size * norm.position, drawn.size * norm.size)

	func _lift_control(c: Control) -> void:
		if not is_instance_valid(c):
			return
		c.pivot_offset = Vector2(c.size.x * 0.5, c.size.y * 0.85)
		var can_offset_y := not (c.get_parent() is Container)
		if can_offset_y and not c.has_meta("_gf_base_y"):
			c.set_meta("_gf_base_y", c.position.y)
		if DisplayServer.get_name() == "headless":
			c.scale = LIFT_SCALE
			c.self_modulate = BRIGHT_MOD
			if can_offset_y:
				c.position.y = float(c.get_meta("_gf_base_y")) - LIFT_Y
			return
		var tw := c.create_tween().set_parallel(true)
		tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(c, "scale", LIFT_SCALE, 0.16)
		tw.tween_property(c, "self_modulate", BRIGHT_MOD, 0.14)
		if can_offset_y:
			tw.tween_property(c, "position:y", float(c.get_meta("_gf_base_y")) - LIFT_Y, 0.16)

	func _restore_control(c: Control) -> void:
		if c == null or not is_instance_valid(c):
			return
		var can_offset_y := not (c.get_parent() is Container) and c.has_meta("_gf_base_y")
		if DisplayServer.get_name() == "headless":
			c.scale = Vector2.ONE
			c.self_modulate = Color.WHITE
			if can_offset_y:
				c.position.y = float(c.get_meta("_gf_base_y"))
			return
		var tw := c.create_tween().set_parallel(true)
		tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(c, "scale", Vector2.ONE, 0.14)
		tw.tween_property(c, "self_modulate", Color.WHITE, 0.14)
		if can_offset_y:
			tw.tween_property(c, "position:y", float(c.get_meta("_gf_base_y")), 0.14)

	func _spawn_sparkle(area: Rect2) -> void:
		if area.size.x <= 2.0 or area.size.y <= 2.0:
			return
		var edge := randi() % 4
		var pos := area.position
		if edge == 0:
			pos += Vector2(randf() * area.size.x, randf_range(-4.0, 6.0))
		elif edge == 1:
			pos += Vector2(randf() * area.size.x, area.size.y + randf_range(-6.0, 4.0))
		elif edge == 2:
			pos += Vector2(randf_range(-4.0, 6.0), randf() * area.size.y)
		else:
			pos += Vector2(area.size.x + randf_range(-6.0, 4.0), randf() * area.size.y)
		_sparkles.append({
			"pos": pos,
			"vel": Vector2(randf_range(-20.0, 20.0), randf_range(-52.0, -22.0)),
			"age": 0.0,
			"life": randf_range(0.36, 0.68),
			"size": randf_range(5.0, 10.5),
			"rot": randf_range(0.0, PI),
			"color": SPARKLE_COLORS[randi() % SPARKLE_COLORS.size()],
		})

	func _process(delta: float) -> void:
		_t += delta
		var vp := get_viewport()
		var focused: Control = vp.gui_get_focus_owner() if vp != null else null
		if focused != null and is_instance_valid(focused) and focused.is_visible_in_tree() and (_scope == focused or _scope.is_ancestor_of(focused)):
			var target := _tight_global_rect(focused)
			if not _active:
				_rect = target
			else:
				_rect = Rect2(
					_rect.position.lerp(target.position, minf(1.0, delta * 18.0)),
					_rect.size.lerp(target.size, minf(1.0, delta * 18.0))
				)
			if focused != _last_focused:
				if _last_focused != null:
					Sfx.play("ui_hover", -4.0)
					_restore_control(_last_focused)
				_last_focused = focused
				_lift_control(focused)
				for i in 7:
					_spawn_sparkle(target.grow(3.0))
			_emit_cd -= delta
			if _emit_cd <= 0.0:
				_emit_cd = 0.055
				_spawn_sparkle(_rect.grow(3.0))
				if _sparkles.size() > 36:
					_sparkles.pop_front()
			_active = true
		else:
			if _last_focused != null:
				_restore_control(_last_focused)
				_last_focused = null
			_active = false

		GamepadFocus.step_sparkles(_sparkles, delta)

		if _active or not _sparkles.is_empty():
			queue_redraw()

	func _draw() -> void:
		if _active and _rect.size.x > 1.0 and _rect.size.y > 1.0 and GLOW_TEX != null:
			var pulse := 0.5 + 0.5 * sin(_t * 4.5)
			var halo_rect := _rect.grow(16.0)
			draw_texture_rect(GLOW_TEX, halo_rect, false, Color(0.45, 0.92, 1.0, 0.11 + 0.07 * pulse))
		GamepadFocus.draw_sparkles(self, _sparkles)
