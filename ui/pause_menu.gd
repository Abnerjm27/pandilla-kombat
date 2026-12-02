class_name PauseMenu
extends CanvasLayer
## Menú de pausa durante el combate (ESC / P / Start) con íconos adaptables de mando o teclado.

const GF := preload("res://ui/gamepad_focus.gd")
const TouchLayoutEditorScene := preload("res://scenes/touch_layout_editor.tscn")

var _f1: Fighter
var _f2: Fighter
var _can_pause_cb: Callable
var _btn_touch_cfg: Button
var _touch_preset_row: HBoxContainer
var _touch_preset_btns: Array[Button] = []

@onready var _backdrop: ColorRect = $Backdrop
@onready var _main_panel: PanelContainer = $Backdrop/MainPanel
@onready var _combos_panel: PanelContainer = $Backdrop/CombosPanel
@onready var _combos_cols: HBoxContainer = $Backdrop/CombosPanel/VBox/Cols
@onready var _options_panel: PanelContainer = $Backdrop/OptionsPanel

@onready var _btn_reanudar: TextureButton = $Backdrop/MainPanel/VBox/BtnReanudar
@onready var _btn_combos: TextureButton = $Backdrop/MainPanel/VBox/BtnCombos
@onready var _btn_opciones: TextureButton = $Backdrop/MainPanel/VBox/BtnOpciones
@onready var _btn_menu: TextureButton = $Backdrop/MainPanel/VBox/BtnMenu
@onready var _btn_combos_volver: TextureButton = $Backdrop/CombosPanel/VBox/BtnVolver
@onready var _btn_opts_volver: TextureButton = $Backdrop/OptionsPanel/VBox/BtnVolver

@onready var _music_slider: HSlider = $Backdrop/OptionsPanel/VBox/MusicRow/MusicSlider
@onready var _music_pct: Label = $Backdrop/OptionsPanel/VBox/MusicRow/MusicPct
@onready var _sfx_slider: HSlider = $Backdrop/OptionsPanel/VBox/SfxRow/SfxSlider
@onready var _sfx_pct: Label = $Backdrop/OptionsPanel/VBox/SfxRow/SfxPct


func _ready() -> void:
	_backdrop.visible = false
	GF.attach_glow(_backdrop)
	_wire_btn(_btn_reanudar, _resume)
	_wire_btn(_btn_combos, func() -> void:
		_rebuild_movelists()
		_show_panel(_combos_panel))
	_wire_btn(_btn_opciones, func() -> void: _show_panel(_options_panel))
	_wire_btn(_btn_menu, func() -> void:
		get_tree().paused = false
		if GameState.tournament_mode:
			if TournamentLan.is_host() and GameState.tournament_active_round >= 0:
				TournamentLan.host_release_match(GameState.tournament_active_round, GameState.tournament_active_match)
			elif TournamentLan.is_client() and GameState.tournament_active_round >= 0:
				TournamentLan.request_release_match(GameState.tournament_active_round, GameState.tournament_active_match)
			GameState.tournament_active_round = -1
			GameState.tournament_active_match = -1
			SceneTransition.change_scene("res://scenes/tournament_bracket.tscn")
			return
		GameState.story_mode = false
		GameState.arcade_mode = false
		SceneTransition.change_scene("res://scenes/main_menu.tscn"))
	_wire_btn(_btn_combos_volver, func() -> void: _show_panel(_main_panel))
	_wire_btn(_btn_opts_volver, func() -> void: _show_panel(_main_panel))

	var opts_vbox := _options_panel.get_node_or_null("VBox") as VBoxContainer
	if opts_vbox != null:
		_touch_preset_row = HBoxContainer.new()
		_touch_preset_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_touch_preset_row.add_theme_constant_override("separation", 8)
		var pr_lbl := Label.new()
		pr_lbl.text = "Preset táctil:"
		pr_lbl.add_theme_font_size_override("font_size", 14)
		pr_lbl.add_theme_color_override("font_color", Color("ffd166"))
		_touch_preset_row.add_child(pr_lbl)
		_touch_preset_btns.clear()
		for i in range(GameState.TOUCH_PRESET_NAMES.size()):
			var pb := Button.new()
			pb.text = GameState.TOUCH_PRESET_NAMES[i]
			pb.custom_minimum_size = Vector2(114, 34)
			pb.add_theme_font_size_override("font_size", 13)
			var pidx := i
			pb.pressed.connect(func() -> void:
				Sfx.play("ui_click")
				GameState.select_touch_preset(pidx, true)
				_refresh_touch_preset_btns())
			_touch_preset_row.add_child(pb)
			_touch_preset_btns.append(pb)
		opts_vbox.add_child(_touch_preset_row)
		opts_vbox.move_child(_touch_preset_row, _btn_opts_volver.get_index())
		_touch_preset_row.visible = GameState.is_mobile()
		_refresh_touch_preset_btns()

		_btn_touch_cfg = Button.new()
		_btn_touch_cfg.text = "AJUSTAR CONTROLES TÁCTILES (POSICIÓN / OPACIDAD)"
		_btn_touch_cfg.custom_minimum_size = Vector2(460, 42)
		_btn_touch_cfg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("1e3a5f")
		sb.border_color = Color("38bdf8")
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		_btn_touch_cfg.add_theme_stylebox_override("normal", sb)
		_btn_touch_cfg.add_theme_stylebox_override("hover", sb)
		_btn_touch_cfg.add_theme_stylebox_override("pressed", sb)
		_btn_touch_cfg.add_theme_font_size_override("font_size", 15)
		_btn_touch_cfg.pressed.connect(func() -> void:
			Sfx.play("ui_click")
			_open_touch_editor())
		opts_vbox.add_child(_btn_touch_cfg)
		var back_idx := _btn_opts_volver.get_index()
		opts_vbox.move_child(_btn_touch_cfg, back_idx)
		_btn_touch_cfg.visible = GameState.is_mobile()

	GF.wire_vertical([_btn_reanudar, _btn_combos, _btn_opciones, _btn_menu])
	GF.wire_vertical([_music_slider, _sfx_slider, _btn_opts_volver])
	_btn_combos_volver.focus_mode = Control.FOCUS_ALL

	_music_slider.value = GameState.music_vol
	_music_pct.text = "%d%%" % int(round(GameState.music_vol * 100.0))
	_music_slider.value_changed.connect(func(v: float) -> void:
		_music_pct.text = "%d%%" % int(round(v * 100.0))
		GameState.set_music_vol(v))

	_sfx_slider.value = GameState.sfx_vol
	_sfx_pct.text = "%d%%" % int(round(GameState.sfx_vol * 100.0))
	_sfx_slider.value_changed.connect(func(v: float) -> void:
		_sfx_pct.text = "%d%%" % int(round(v * 100.0))
		GameState.set_sfx_vol(v))

	if not GameState.input_schemes_changed.is_connected(_rebuild_movelists):
		GameState.input_schemes_changed.connect(_rebuild_movelists)
	if not GameState.touch_layout_changed.is_connected(_refresh_touch_preset_btns):
		GameState.touch_layout_changed.connect(_refresh_touch_preset_btns)


func setup(f1: Fighter, f2: Fighter, can_pause_cb: Callable) -> void:
	_f1 = f1
	_f2 = f2
	_can_pause_cb = can_pause_cb
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rebuild_movelists()


func _rebuild_movelists() -> void:
	if _combos_cols == null:
		return
	var prev := _combos_cols.get_children()
	for c in prev:
		_combos_cols.remove_child(c)
		c.queue_free()
	if _f1 != null or _f2 != null:
		_build_fighter_movelist(_combos_cols, 1, _f1)
		_build_fighter_movelist(_combos_cols, 2, _f2)


func _unhandled_input(event: InputEvent) -> void:
	var toggle := false
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		toggle = true
	elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_START:
		toggle = true
	if toggle:
		if get_tree().paused:
			if _combos_panel.visible or _options_panel.visible:
				Sfx.play("ui_click")
				_show_panel(_main_panel)
			else:
				_resume()
			get_viewport().set_input_as_handled()
		elif _can_pause_cb.is_valid() and bool(_can_pause_cb.call()):
			_open_pause()
			get_viewport().set_input_as_handled()
		return
	if get_tree().paused and event.is_action_pressed("ui_cancel"):
		Sfx.play("ui_click")
		if _combos_panel.visible or _options_panel.visible:
			_show_panel(_main_panel)
		else:
			_resume()
		get_viewport().set_input_as_handled()


func _open_pause() -> void:
	get_tree().paused = true
	_rebuild_movelists()
	_backdrop.visible = true
	_show_panel(_main_panel)


func _resume() -> void:
	_backdrop.visible = false
	get_tree().paused = false


func _show_panel(target: Control) -> void:
	_main_panel.visible = (target == _main_panel)
	_combos_panel.visible = (target == _combos_panel)
	_options_panel.visible = (target == _options_panel)
	if target == _main_panel:
		_btn_reanudar.grab_focus()
	elif target == _combos_panel:
		_btn_combos_volver.grab_focus()
	elif target == _options_panel:
		if _touch_preset_row != null:
			_touch_preset_row.visible = GameState.is_mobile()
			_refresh_touch_preset_btns()
		if _btn_touch_cfg != null:
			_btn_touch_cfg.visible = GameState.is_mobile()
		_music_slider.grab_focus()


func _refresh_touch_preset_btns() -> void:
	for i in range(_touch_preset_btns.size()):
		var b := _touch_preset_btns[i]
		if not is_instance_valid(b):
			continue
		var active := (i == GameState.touch_active_preset)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("0e7490") if active else Color("1e293b")
		sb.border_color = Color("ffd166") if active else Color("475569")
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(8)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_stylebox_override("pressed", sb)
		b.add_theme_color_override("font_color", Color("ffd166") if active else Color("cbd5e1"))


func _open_touch_editor() -> void:
	var ed := TouchLayoutEditorScene.instantiate()
	get_tree().root.add_child(ed)
	ed.closed.connect(func() -> void:
		if is_instance_valid(_music_slider) and _options_panel.visible:
			_music_slider.grab_focus())


func _wire_btn(tb: TextureButton, cb: Callable) -> void:
	tb.focus_mode = Control.FOCUS_ALL
	tb.mouse_entered.connect(func() -> void:
		Sfx.play("ui_hover", -4.0)
		tb.modulate = Color(1.12, 1.12, 1.12, 1.0))
	tb.mouse_exited.connect(func() -> void: tb.modulate = Color.WHITE)
	tb.focus_entered.connect(func() -> void:
		tb.modulate = Color(1.12, 1.12, 1.12, 1.0))
	tb.focus_exited.connect(func() -> void: tb.modulate = Color.WHITE)
	tb.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		cb.call())


func _scheme_tokens(scheme: String) -> Dictionary:
	if scheme == "touch":
		var gs := get_node_or_null("/root/GameState")
		var move_tok := "Joystick" if (gs != null and str(gs.get("touch_move_mode")) == "joystick") else "Cruceta"
		return {
			"is_gp": true,
			"move": [move_tok],
			"l": ["Puño"],
			"h": ["Patada"],
			"s": ["Especial"],
			"b": ["Escudo"],
			"d": ["Dominio"],
			"tag": ["Relevo"],
			"interact": ["¡LANZAR!"],
			"pill": "CONTROLES TÁCTILES",
			"pill_col": Color("38bdf8"),
		}
	if scheme == "gamepad":
		return {
			"is_gp": true,
			"move": ["D-Pad"],
			"l": ["B"],
			"h": ["A"],
			"s": ["X"],
			"b": ["Y"],
			"d": ["LT", "+", "RT"],
			"tag": ["RB"],
			"interact": ["LB"],
			"pill": "MANDO CONECTADO",
			"pill_col": Color("22c55e"),
		}
	if scheme == "wasd":
		return {
			"is_gp": false,
			"move": ["WASD"],
			"l": ["F"],
			"h": ["G"],
			"s": ["H"],
			"b": ["R"],
			"d": ["T"],
			"tag": ["Q"],
			"interact": ["E"],
			"pill": "TECLADO · WASD",
			"pill_col": Color("38bdf8"),
		}
	return {
		"is_gp": false,
		"move": ["Flechas"],
		"l": ["K"],
		"h": ["L"],
		"s": ["P"],
		"b": ["I"],
		"d": ["O"],
		"tag": ["U"],
		"interact": ["J"],
		"pill": "TECLADO · FLECHAS",
		"pill_col": Color("f59e0b"),
	}


func _build_fighter_movelist(parent: Node, pid: int, f: Fighter) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var st := StyleBoxFlat.new()
	st.bg_color = Color("130d26")
	st.border_color = Color("3a86ff") if pid == 1 else Color("e63946")
	st.set_border_width_all(3)
	st.set_corner_radius_all(18)
	st.content_margin_left = 18
	st.content_margin_right = 18
	st.content_margin_top = 14
	st.content_margin_bottom = 14
	card.add_theme_stylebox_override("panel", st)
	parent.add_child(card)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 7)
	scroll.add_child(list)

	var d: CharacterData = f.data if f != null else null
	var is_cpu := (f != null and f.is_cpu)
	var f_name := d.display_name.to_upper() if d != null else ("JUGADOR %d" % pid)
	var scheme := GameState.get_player_input_scheme(pid)
	var tk := _scheme_tokens(scheme)
	var is_gp := bool(tk["is_gp"])

	var hdr := Label.new()
	hdr.text = ("%s · %s" % ["CPU" if is_cpu else ("J%d" % pid), f_name])
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 22)
	hdr.add_theme_color_override("font_color", d.accent if d != null else Color("ffd166"))
	list.add_child(hdr)

	var pill := Label.new()
	pill.text = "CONTROLADO POR IA" if is_cpu else str(tk["pill"])
	pill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pill.add_theme_font_size_override("font_size", 12)
	pill.add_theme_color_override("font_color", Color("fb7185") if is_cpu else (tk["pill_col"] as Color))
	list.add_child(pill)

	var tk_l: Array = tk["l"]
	var tk_h: Array = tk["h"]
	var tk_s: Array = tk["s"]
	var tk_b: Array = tk["b"]
	var tk_d: Array = tk["d"]
	var tk_tag: Array = tk["tag"]
	var tk_int: Array = tk["interact"]

	_add_move_section(list, "CONTROLES BÁSICOS", is_gp, [
		["Mover / Agachar / Saltar", tk["move"]],
		["Golpe Ligero (Combo ×3)", tk_l + ["→"] + tk_l + ["→"] + tk_l],
		["Golpe Fuerte / Lanzador", tk_h + ["o"] + tk_l + ["→"] + tk_h],
		["Rompeguardia (Imbloqueable)", ["→", "+"] + tk_h],
		["Barrida Baja", ["↓", "+"] + tk_h],
		["Patada Aérea", ["En aire", "+"] + tk_l],
		["Bloquear / Safarse", ["Mantener"] + tk_b],
		["Lanzar Objeto (Escenario)", tk_int],
		["Relevo Tag (2v2)", tk_tag],
	])

	if d != null and d.id == "c1":
		_add_move_section(list, "HABILIDADES DE ABNER", is_gp, [
			["print('hola')", tk_s],
			["sudo rm -rf /", ["→", "+"] + tk_s],
			["Espresso (+Vida/+Vel)", ["←", "+"] + tk_s],
			["Cold Brew (Charco)", ["↓", "+"] + tk_s],
			["Teletransporte 0/1", ["↓", "↓", "+"] + tk_s],
			["Dominio: Root Access", tk_d + ["(100%)"]],
			["Fatality: Fork Bomb", ["Al ganar:", "↓", "↓", "+"] + tk_h],
		])
	elif d != null and d.id == "c2":
		_add_move_section(list, "HABILIDADES DE JULS", is_gp, [
			["Ráfaga de Dealer (3 cartas)", tk_s],
			["Maldita Suma (6 cartas = 16)", ["→", "+"] + tk_s],
			["Pide Carta (+40%% DMG)", ["←", "+"] + tk_s],
			["Trampa de Baraja (Suelo)", ["↓", "+"] + tk_s],
			["Teletransporte en Cartas", ["↓", "↓", "+"] + tk_s],
			["Dominio: Mesa Final", tk_d + ["(100%)"]],
			["Fatality: 52 Pick-Up", ["Al ganar:", "↓", "↓", "+"] + tk_h],
		])
	elif d != null and d.id == "c3":
		_add_move_section(list, "HABILIDADES DE DAVID", is_gp, [
			["All-In (Fichas)", tk_s],
			["¿Tienes moto? (Embestida)", ["→", "+"] + tk_s],
			["House Rules (+30%% DMG/+Vel)", ["←", "+"] + tk_s],
			["Split the Pot! (Mina)", ["↓", "+"] + tk_s],
			["Sleight of Hand (TP)", ["↓", "↓", "+"] + tk_s],
			["Dominio: Fury of the Dealer", tk_d + ["(100%)"]],
			["Fatality: ¡A Todo Pique!", ["Al ganar:", "↓", "↓", "+"] + tk_h],
		])
	elif d != null:
		_add_move_section(list, "HABILIDADES ESPECIALES", is_gp, [
			["Especial Ligero", tk_s],
			["Especial Pesado", ["→", "+"] + tk_s],
			["Buff / Aura", ["←", "+"] + tk_s],
			["Trampa en Suelo", ["↓", "+"] + tk_s],
			["Teletransporte", ["↓", "↓", "+"] + tk_s],
			["Dominio: %s" % d.domain.get("name", "Dominio"), tk_d + ["(100%)"]],
			["Fatality: %s" % d.fatality_name, ["Al ganar:", "↓", "↓", "+"] + tk_h],
		])


func _add_move_section(parent: Node, sec_title: String, is_gp: bool, rows: Array) -> void:
	var st_lbl := Label.new()
	st_lbl.text = sec_title
	st_lbl.add_theme_font_size_override("font_size", 14)
	st_lbl.add_theme_color_override("font_color", Color("ffd166"))
	parent.add_child(st_lbl)

	for r in rows:
		var hb := HBoxContainer.new()
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_theme_constant_override("separation", 6)
		parent.add_child(hb)

		var name_l := Label.new()
		name_l.text = str(r[0])
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_l.add_theme_font_size_override("font_size", 14)
		name_l.add_theme_color_override("font_color", Color.WHITE)
		hb.add_child(name_l)

		var cmd_tokens: Array = r[1] if r[1] is Array else [str(r[1])]
		var badges := _build_cmd_badges(cmd_tokens, is_gp)
		hb.add_child(badges)


func _build_cmd_badges(tokens: Array, is_gp: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 3)
	for raw_tok in tokens:
		var tok := str(raw_tok)
		if _is_plain_connector(tok):
			var cl := Label.new()
			cl.text = tok
			cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			cl.add_theme_font_size_override("font_size", 13)
			cl.add_theme_color_override("font_color", Color("94a3b8"))
			row.add_child(cl)
			continue
		row.add_child(_make_input_badge(tok, is_gp))
	return row


func _is_plain_connector(tok: String) -> bool:
	return tok in ["+", "→", "o", "(100%)", "En aire", "Mantener", "Al ganar:"]


func _make_input_badge(tok: String, is_gp: bool) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.set_meta("badge_token", tok)
	chip.set_meta("is_gamepad", is_gp)
	var sb := StyleBoxFlat.new()
	sb.content_margin_left = 7
	sb.content_margin_right = 7
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	sb.set_border_width_all(2)

	var is_face_btn := is_gp and tok in ["A", "B", "X", "Y"]
	if is_face_btn:
		chip.custom_minimum_size = Vector2(24, 24)
		sb.set_corner_radius_all(12)
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		match tok:
			"A":
				sb.bg_color = Color("16a34a")
				sb.border_color = Color("86efac")
			"B":
				sb.bg_color = Color("dc2626")
				sb.border_color = Color("fca5a5")
			"X":
				sb.bg_color = Color("2563eb")
				sb.border_color = Color("93c5fd")
			"Y":
				sb.bg_color = Color("ca8a04")
				sb.border_color = Color("fde047")
	elif is_gp and tok in ["Puño", "Patada", "Especial", "Escudo", "Dominio", "Relevo"]:
		sb.set_corner_radius_all(10)
		match tok:
			"Puño":
				sb.bg_color = Color("dc2626")
				sb.border_color = Color("fca5a5")
			"Patada":
				sb.bg_color = Color("16a34a")
				sb.border_color = Color("86efac")
			"Especial":
				sb.bg_color = Color("2563eb")
				sb.border_color = Color("93c5fd")
			"Escudo":
				sb.bg_color = Color("ca8a04")
				sb.border_color = Color("fde047")
			"Dominio":
				sb.bg_color = Color("7e22ce")
				sb.border_color = Color("e9d5ff")
			"Relevo":
				sb.bg_color = Color("0e7490")
				sb.border_color = Color("67e8f9")
	elif is_gp and tok in ["LT", "RT", "RB", "LB"]:
		sb.set_corner_radius_all(8)
		sb.bg_color = Color("1e3a5f")
		sb.border_color = Color("38bdf8") if tok == "RB" else Color("a855f7")
	else:
		sb.set_corner_radius_all(6)
		sb.bg_color = Color("1e293b")
		sb.border_color = Color("64748b")

	chip.add_theme_stylebox_override("panel", sb)
	var lbl := Label.new()
	lbl.text = tok
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	chip.add_child(lbl)
	return chip
