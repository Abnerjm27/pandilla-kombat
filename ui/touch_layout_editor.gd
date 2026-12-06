class_name TouchLayoutEditor
extends CanvasLayer
## Editor interactivo para acomodar posición, opacidad y tamaño de los controles táctiles en móvil.

signal closed()

const DPAD_OFF := 52.0
const BTN_BASE := 0.48
const PAUSE_BASE := 0.40
const JOY_BASE_SCALE := 0.78
const JOY_KNOB_SCALE := 0.62

var _active_idx: int = 0
var _working_presets: Array[Dictionary] = []
var _working_opacity: float = 0.38
var _working_scale: float = 1.0
var _working_move_mode: String = "dpad"
var _working_pos: Dictionary = {}
var _drag_key: String = ""
var _drag_offset: Vector2 = Vector2.ZERO
var _drag_touch_idx: int = -1

var _nodes: Dictionary = {}
var _preset_btns: Array[Button] = []
var _canvas: Control
var _op_slider: HSlider
var _op_pct: Label
var _sc_slider: HSlider
var _sc_pct: Label
var _mode_btn: Button
var _dpad_preview: Node2D
var _joy_preview: Node2D
var _dpad_tag: Label


func _gs() -> Node:
	return get_node_or_null("/root/GameState")


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_copy_from_gamestate()
	_build_ui()
	_refresh_previews()


func _copy_from_gamestate() -> void:
	var gs := _gs()
	if gs == null:
		return
	_working_presets.clear()
	var count: int = int(gs.get("TOUCH_PRESET_COUNT"))
	for i in range(count):
		var p: Dictionary = gs.call("get_touch_preset", i)
		_working_presets.append({
			"opacity": float(p.get("opacity", 0.38)),
			"scale": float(p.get("scale", 1.0)),
			"move_mode": "joystick" if str(p.get("move_mode", "dpad")) == "joystick" else "dpad",
			"positions": (p.get("positions", {}) as Dictionary).duplicate(),
		})
	_active_idx = clampi(int(gs.get("touch_active_preset")), 0, maxi(0, _working_presets.size() - 1))
	_load_working_from_preset(_active_idx)


func _stash_working_to_preset() -> void:
	if _active_idx < 0 or _active_idx >= _working_presets.size():
		return
	_working_presets[_active_idx] = {
		"opacity": _working_opacity,
		"scale": _working_scale,
		"move_mode": _working_move_mode,
		"positions": _working_pos.duplicate(),
	}


func _load_working_from_preset(idx: int) -> void:
	if idx < 0 or idx >= _working_presets.size():
		return
	_active_idx = idx
	var p: Dictionary = _working_presets[idx]
	_working_opacity = clampf(float(p.get("opacity", 0.38)), 0.15, 1.00)
	_working_scale = clampf(float(p.get("scale", 1.0)), 0.70, 1.35)
	_working_move_mode = "joystick" if str(p.get("move_mode", "dpad")) == "joystick" else "dpad"
	_working_pos = (p.get("positions", {}) as Dictionary).duplicate()
	if _op_slider != null:
		_op_slider.set_value_no_signal(_working_opacity)
	if _sc_slider != null:
		_sc_slider.set_value_no_signal(_working_scale)


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.size = Vector2(1280, 720)
	bg.color = Color(0.03, 0.02, 0.09, 0.76)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	_canvas = Control.new()
	_canvas.size = Vector2(1280, 720)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_guides)
	add_child(_canvas)

	_build_preview_nodes()

	# Barra compacta cyber-biselada arriba (y=4..70, deja totalmente despejado PAUSA en y=108)
	var bar := PanelContainer.new()
	bar.name = "Toolbar"
	bar.position = Vector2(36, 4)
	bar.size = Vector2(1208, 66)
	var st := StyleBoxTexture.new()
	if ResourceLoader.exists("res://assets/ui/setup_side_frame.png"):
		st.texture = load("res://assets/ui/setup_side_frame.png") as Texture2D
	st.texture_margin_left = 22.0
	st.texture_margin_right = 22.0
	st.texture_margin_top = 22.0
	st.texture_margin_bottom = 22.0
	st.content_margin_left = 22.0
	st.content_margin_right = 22.0
	st.content_margin_top = 6.0
	st.content_margin_bottom = 6.0
	bar.add_theme_stylebox_override("panel", st)
	add_child(bar)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	bar.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(top_row)

	var hdr := Label.new()
	hdr.text = "ARRASTRA LOS BOTONES AL GUSTO ·"
	hdr.add_theme_font_size_override("font_size", 13)
	hdr.add_theme_color_override("font_color", Color("ffd166"))
	top_row.add_child(hdr)

	_preset_btns.clear()
	var gs := _gs()
	var pnames: Array = gs.get("TOUCH_PRESET_NAMES") if gs != null else ["1 · Clásico", "2 · Joystick", "3 · 4 Dedos"]
	for i in range(pnames.size()):
		var pbtn := _make_action_btn(str(pnames[i]), Color("1e293b"))
		pbtn.add_theme_font_size_override("font_size", 12)
		var pidx := i
		pbtn.pressed.connect(func() -> void:
			var sfx := get_node_or_null("/root/Sfx")
			if sfx != null:
				sfx.call("play", "ui_click")
			_stash_working_to_preset()
			_drag_key = ""
			_load_working_from_preset(pidx)
			_refresh_previews())
		top_row.add_child(pbtn)
		_preset_btns.append(pbtn)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(row)

	var op_lbl := Label.new()
	op_lbl.text = "Opacidad:"
	op_lbl.add_theme_font_size_override("font_size", 13)
	row.add_child(op_lbl)

	_op_slider = HSlider.new()
	_op_slider.custom_minimum_size = Vector2(104, 22)
	_op_slider.min_value = 0.15
	_op_slider.max_value = 1.00
	_op_slider.step = 0.05
	_op_slider.value = _working_opacity
	_op_slider.value_changed.connect(func(v: float) -> void:
		_working_opacity = v
		_refresh_previews())
	row.add_child(_op_slider)

	_op_pct = Label.new()
	_op_pct.custom_minimum_size = Vector2(44, 0)
	_op_pct.add_theme_font_size_override("font_size", 13)
	_op_pct.add_theme_color_override("font_color", Color("72efdd"))
	row.add_child(_op_pct)

	var sc_lbl := Label.new()
	sc_lbl.text = "Tamaño:"
	sc_lbl.add_theme_font_size_override("font_size", 13)
	row.add_child(sc_lbl)

	_sc_slider = HSlider.new()
	_sc_slider.custom_minimum_size = Vector2(104, 22)
	_sc_slider.min_value = 0.70
	_sc_slider.max_value = 1.35
	_sc_slider.step = 0.05
	_sc_slider.value = _working_scale
	_sc_slider.value_changed.connect(func(v: float) -> void:
		_working_scale = v
		_refresh_previews())
	row.add_child(_sc_slider)

	_sc_pct = Label.new()
	_sc_pct.custom_minimum_size = Vector2(44, 0)
	_sc_pct.add_theme_font_size_override("font_size", 13)
	_sc_pct.add_theme_color_override("font_color", Color("72efdd"))
	row.add_child(_sc_pct)

	_mode_btn = _make_action_btn("Mov: Flechas", Color("1d4ed8"))
	_mode_btn.pressed.connect(func() -> void:
		var sfx := get_node_or_null("/root/Sfx")
		if sfx != null:
			sfx.call("play", "ui_click")
		_working_move_mode = "dpad" if _working_move_mode == "joystick" else "joystick"
		_refresh_previews())
	row.add_child(_mode_btn)

	var btn_reset := _make_action_btn("Restablecer", Color("334155"))
	btn_reset.pressed.connect(func() -> void:
		var sfx := get_node_or_null("/root/Sfx")
		if sfx != null:
			sfx.call("play", "ui_click")
		var gs_r := _gs()
		if gs_r != null:
			var def_p: Dictionary = gs_r.call("get_default_touch_preset", _active_idx)
			_working_presets[_active_idx] = def_p
			_load_working_from_preset(_active_idx)
		_refresh_previews())
	row.add_child(btn_reset)

	var btn_cancel := _make_action_btn("Cancelar", Color("7f1d1d"))
	btn_cancel.pressed.connect(func() -> void:
		var sfx := get_node_or_null("/root/Sfx")
		if sfx != null:
			sfx.call("play", "ui_click")
		closed.emit()
		queue_free())
	row.add_child(btn_cancel)

	var btn_save := _make_action_btn("Guardar", Color("15803d"))
	btn_save.pressed.connect(func() -> void:
		var sfx := get_node_or_null("/root/Sfx")
		if sfx != null:
			sfx.call("play", "ui_click")
		_stash_working_to_preset()
		var gs_s := _gs()
		if gs_s != null:
			for i in range(_working_presets.size()):
				gs_s.call("set_touch_preset", i, _working_presets[i])
			gs_s.call("select_touch_preset", _active_idx, true)
		closed.emit()
		queue_free())
	row.add_child(btn_save)


func _make_action_btn(txt: String, col: Color) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(0, 26)
	var variant := "blue"
	if col == Color("15803d"):
		variant = "green"
	elif col == Color("7f1d1d"):
		variant = "red"
	elif col == Color("334155"):
		variant = "slate"
	ArcadeButtonStyle.apply(b, variant, 12, true)
	return b


func _build_preview_nodes() -> void:
	var dpad := Node2D.new()
	_canvas.add_child(dpad)
	_nodes["dpad"] = dpad

	_dpad_preview = Node2D.new()
	dpad.add_child(_dpad_preview)
	var arr_tex := load("res://assets/ui/touch/touch_arrow.png") as Texture2D
	for d in [[Vector2(0, -DPAD_OFF), 0.0], [Vector2(0, DPAD_OFF), PI], [Vector2(-DPAD_OFF, 0), -PI * 0.5], [Vector2(DPAD_OFF, 0), PI * 0.5]]:
		var sp := Sprite2D.new()
		sp.texture = arr_tex
		sp.position = d[0]
		sp.rotation = float(d[1])
		sp.scale = Vector2(BTN_BASE, BTN_BASE)
		_dpad_preview.add_child(sp)

	_joy_preview = Node2D.new()
	dpad.add_child(_joy_preview)
	var jb := Sprite2D.new()
	jb.texture = load("res://assets/ui/touch/touch_joy_base.png") as Texture2D
	jb.scale = Vector2(JOY_BASE_SCALE, JOY_BASE_SCALE)
	_joy_preview.add_child(jb)
	var jk := Sprite2D.new()
	jk.texture = load("res://assets/ui/touch/touch_joy_knob.png") as Texture2D
	jk.scale = Vector2(JOY_KNOB_SCALE, JOY_KNOB_SCALE)
	_joy_preview.add_child(jk)

	_dpad_tag = _add_tag(dpad, "CRUCETA", Vector2(0, DPAD_OFF + 44))

	var specs := [
		["light", "res://assets/ui/touch/touch_light.png", "PUÑO", BTN_BASE, Color.WHITE],
		["heavy", "res://assets/ui/touch/touch_heavy.png", "PATADA", BTN_BASE, Color.WHITE],
		["special", "res://assets/ui/touch/touch_special.png", "ESPECIAL", BTN_BASE, Color.WHITE],
		["block", "res://assets/ui/touch/touch_block.png", "BLOQ", BTN_BASE, Color.WHITE],
		["domain", "res://assets/ui/touch/touch_domain.png", "DOMINIO", BTN_BASE * 1.05, Color.WHITE],
		["tag", "res://assets/ui/touch/touch_tag.png", "RELEVO", BTN_BASE * 0.92, Color.WHITE],
		["interact", "res://assets/ui/touch/touch_special.png", "LANZAR", BTN_BASE * 0.98, Color("70f3ff")],
		["pause", "res://assets/ui/touch/touch_pause.png", "PAUSA", PAUSE_BASE, Color.WHITE],
	]
	for sp_row in specs:
		var holder := Node2D.new()
		_canvas.add_child(holder)
		var skey := str(sp_row[0])
		_nodes[skey] = holder
		var sprite := Sprite2D.new()
		sprite.texture = load(str(sp_row[1])) as Texture2D
		var sc := float(sp_row[3])
		sprite.scale = Vector2(sc, sc)
		sprite.modulate = sp_row[4] as Color
		holder.add_child(sprite)
		var lbl := _add_tag(holder, str(sp_row[2]), Vector2(0, 44))
		if skey == "interact":
			lbl.add_theme_color_override("font_color", Color("70f3ff"))


func _add_tag(parent: Node2D, txt: String, pos: Vector2) -> Label:
	var lbl := Label.new()
	lbl.text = txt
	lbl.position = pos + Vector2(-46, 0)
	lbl.size = Vector2(92, 20)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color("e2e8f0"))
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", 3)
	parent.add_child(lbl)
	return lbl


func _refresh_previews() -> void:
	if _op_pct != null:
		_op_pct.text = "%d%%" % int(round(_working_opacity * 100.0))
	if _sc_pct != null:
		_sc_pct.text = "%d%%" % int(round(_working_scale * 100.0))
	var use_joy := (_working_move_mode == "joystick")
	if _dpad_preview != null:
		_dpad_preview.visible = not use_joy
	if _joy_preview != null:
		_joy_preview.visible = use_joy
	if _dpad_tag != null:
		_dpad_tag.text = "JOYSTICK" if use_joy else "CRUCETA"
	if _mode_btn != null:
		_mode_btn.text = "Mov: Joystick" if use_joy else "Mov: Flechas"
	for i in range(_preset_btns.size()):
		var b := _preset_btns[i]
		if b == null:
			continue
		var active := (i == _active_idx)
		ArcadeButtonStyle.apply(b, "gold" if active else "slate", 12, true)
	var gs := _gs()
	for k in _nodes.keys():
		var nd := _nodes[k] as Node2D
		if nd == null:
			continue
		var def_p: Vector2 = gs.call("get_touch_position", str(k)) if gs != null else Vector2(640, 360)
		nd.position = _working_pos.get(k, def_p)
		nd.scale = Vector2(_working_scale, _working_scale)
		nd.modulate = Color(1.0, 1.0, 1.0, _working_opacity)
	if _canvas != null:
		_canvas.queue_redraw()


func _draw_guides() -> void:
	# Detectar y marcar en rojo/naranja cualquier par de botones encimados
	var keys := _working_pos.keys()
	var overlaps: Dictionary = {}
	for i in range(keys.size()):
		var k1 := str(keys[i])
		var p1: Vector2 = _working_pos[k1]
		var r1 := (94.0 if k1 == "dpad" else 44.0) * _working_scale
		for j in range(i + 1, keys.size()):
			var k2 := str(keys[j])
			var p2: Vector2 = _working_pos[k2]
			var r2 := (94.0 if k2 == "dpad" else 44.0) * _working_scale
			if p1.distance_to(p2) < (r1 + r2) * 0.92:
				overlaps[k1] = true
				overlaps[k2] = true
	for k in overlaps.keys():
		var pk := str(k)
		var pos_k: Vector2 = _working_pos.get(pk, Vector2.ZERO)
		var rad_k := (106.0 if pk == "dpad" else 50.0) * _working_scale
		_canvas.draw_arc(pos_k, rad_k, 0.0, TAU, 32, Color("ff595e"), 3.0, true)
	if not _drag_key.is_empty():
		var p: Vector2 = _working_pos.get(_drag_key, Vector2.ZERO)
		var r := (102.0 if _drag_key == "dpad" else 52.0) * _working_scale
		_canvas.draw_arc(p, r, 0.0, TAU, 32, Color("ffd166"), 3.0, true)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE) or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B):
		var sfx := get_node_or_null("/root/Sfx")
		if sfx != null:
			sfx.call("play", "ui_click")
		get_viewport().set_input_as_handled()
		closed.emit()
		queue_free()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin_drag(event.position)
		else:
			_end_drag()
	elif event is InputEventMouseMotion and not _drag_key.is_empty():
		_move_drag(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		if event.pressed and _drag_touch_idx == -1:
			_begin_drag(event.position)
			if not _drag_key.is_empty():
				_drag_touch_idx = event.index
		elif not event.pressed and event.index == _drag_touch_idx:
			_drag_touch_idx = -1
			_end_drag()
	elif event is InputEventScreenDrag and not _drag_key.is_empty() and event.index == _drag_touch_idx:
		_move_drag(event.position)
		get_viewport().set_input_as_handled()


func _begin_drag(pt: Vector2) -> void:
	if pt.y <= 76.0 and pt.x >= 32.0 and pt.x <= 1248.0:
		return
	var best_k := ""
	var best_d := 9999.0
	for k: String in _working_pos.keys():
		var rad := (110.0 if k == "dpad" else 56.0) * _working_scale
		var dist := pt.distance_to(_working_pos[k])
		if dist <= rad and dist < best_d:
			best_d = dist
			best_k = k
	if not best_k.is_empty():
		_drag_key = best_k
		_drag_offset = _working_pos[best_k] - pt
		_refresh_previews()
		get_viewport().set_input_as_handled()


func _move_drag(pt: Vector2) -> void:
	if _drag_key.is_empty():
		return
	var margin_x := 110.0 if _drag_key == "dpad" else 48.0
	var margin_y := 110.0 if _drag_key == "dpad" else 48.0
	var np := pt + _drag_offset
	np.x = clampf(np.x, margin_x, 1280.0 - margin_x)
	np.y = clampf(np.y, maxf(140.0, margin_y), 720.0 - margin_y)
	_working_pos[_drag_key] = np
	_refresh_previews()


func _end_drag() -> void:
	if not _drag_key.is_empty():
		_drag_key = ""
		_refresh_previews()
