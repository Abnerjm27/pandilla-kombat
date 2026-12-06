extends Control
## Menú principal (PC): los nodos visuales viven en res://scenes/main_menu.tscn
## para poder editarlos directamente en el editor de Godot.

const GF := preload("res://ui/gamepad_focus.gd")
const TouchLayoutEditorScene := preload("res://scenes/touch_layout_editor.tscn")

var _btn_touch_cfg: Button

@onready var _btn_versus: TextureButton = $BtnVersus
@onready var _btn_historia: TextureButton = $BtnHistoria
@onready var _btn_cronicas: TextureButton = $BtnCronicas
@onready var _btn_torre: TextureButton = $BtnTorre
@onready var _btn_torneo: TextureButton = $BtnTorneo
@onready var _btn_tutorial: TextureButton = $BtnTutorial
@onready var _btn_salir: TextureButton = $BtnSalir
@onready var _btn_opciones: TextureButton = $BtnOpciones

@onready var _options_overlay: ColorRect = $OptionsOverlay
@onready var _music_slider: HSlider = $OptionsOverlay/OptionsPanel/OptionsVBox/MusicRow/MusicSlider
@onready var _music_pct: Label = $OptionsOverlay/OptionsPanel/OptionsVBox/MusicRow/MusicPct
@onready var _sfx_slider: HSlider = $OptionsOverlay/OptionsPanel/OptionsVBox/SfxRow/SfxSlider
@onready var _sfx_pct: Label = $OptionsOverlay/OptionsPanel/OptionsVBox/SfxRow/SfxPct
@onready var _btn_resetear: TextureButton = $OptionsOverlay/OptionsPanel/OptionsVBox/OptionsBtnRow/BtnResetear
@onready var _btn_volver: TextureButton = $OptionsOverlay/OptionsPanel/OptionsVBox/OptionsBtnRow/BtnVolver

@onready var _reset_confirm_overlay: ColorRect = $ResetConfirmOverlay
@onready var _btn_confirmar: TextureButton = $ResetConfirmOverlay/ResetVBox/ConfirmBtnRow/BtnConfirmar
@onready var _btn_cancelar: TextureButton = $ResetConfirmOverlay/ResetVBox/ConfirmBtnRow/BtnCancelar

var _versus_overlay: ColorRect
var _btn_1v1: TextureButton
var _btn_2v2: TextureButton
var _btn_vs_coop: TextureButton
var _lbl_vs_coop_sub: Label
var _btn_vs_back: TextureButton

var _arcade_overlay: ColorRect
var _arcade_lbl_title: Label
var _arcade_lbl_summary: Label
var _arcade_resume_box: VBoxContainer
var _btn_arc_continue: TextureButton
var _btn_arc_new: TextureButton
var _btn_arc_resume_back: TextureButton
var _arcade_mode_box: VBoxContainer
var _btn_arc_1v1: TextureButton
var _btn_arc_2v2: TextureButton
var _btn_arc_coop: TextureButton
var _lbl_arc_coop_sub: Label
var _btn_arc_back: TextureButton

var _tournament_overlay: ColorRect
var _lbl_tourney_title: Label
var _lbl_tourney_summary: Label
var _tourney_mode_box: VBoxContainer
var _btn_tourney_local: TextureButton
var _btn_tourney_lan: TextureButton
var _btn_tourney_mode_back: TextureButton
var _tourney_main_box: VBoxContainer
var _tourney_confirm_box: VBoxContainer
var _btn_tourney_continue: TextureButton
var _btn_tourney_new: TextureButton
var _btn_tourney_back: TextureButton
var _btn_tourney_confirm_yes: TextureButton
var _btn_tourney_confirm_no: TextureButton

var _first_tutorial_overlay: ColorRect
var _btn_first_tut_yes: Button
var _btn_first_tut_no: Button


func _ready() -> void:
	GameState.reset_mode_flags()
	Sfx.play_bgm("bgm_menu")
	GF.attach_glow(self)
	_build_versus_modal()
	_build_arcade_modal()
	_build_tournament_modal()
	_build_first_tutorial_modal()

	_wire_button(_btn_versus, func() -> void:
		if _btn_vs_coop != null:
			var can_2p := GameState.can_play_local_2p()
			_btn_vs_coop.disabled = not can_2p
			_btn_vs_coop.modulate = Color.WHITE if can_2p else Color(0.55, 0.52, 0.65, 0.85)
			if _lbl_vs_coop_sub != null:
				_lbl_vs_coop_sub.text = "2J Co-op vs CPU · Relevo [RB] y Asistencia [X]" if can_2p else "Conecta otro mando (o mando + teclado) para 2J Co-op"
		_trap_vertical([_btn_1v1, _btn_2v2, _btn_vs_coop, _btn_vs_back])
		_versus_overlay.visible = true
		if _btn_1v1 != null:
			_btn_1v1.grab_focus())
	_wire_button(_btn_historia, func() -> void:
		SceneTransition.change_scene("res://scenes/story_select.tscn"))
	_wire_button(_btn_cronicas, func() -> void:
		SceneTransition.change_scene("res://scenes/story_books.tscn"))
	_wire_button(_btn_tutorial, func() -> void:
		GameState.start_tutorial())
	_wire_button(_btn_torre, func() -> void:
		_open_arcade_modal())
	_wire_button(_btn_torneo, func() -> void:
		_open_tournament_modal())
	_wire_button(_btn_salir, func() -> void: get_tree().quit())
	_wire_button(_btn_opciones, func() -> void:
		if _btn_touch_cfg != null:
			_btn_touch_cfg.visible = GameState.is_mobile()
		_wire_options_focus()
		_options_overlay.visible = true
		_music_slider.grab_focus())

	var opt_vbox := _options_overlay.get_node_or_null("OptionsPanel/OptionsVBox") as VBoxContainer
	if opt_vbox != null:
		_btn_touch_cfg = Button.new()
		_btn_touch_cfg.text = "AJUSTAR CONTROLES TÁCTILES (MÓVIL)"
		_btn_touch_cfg.custom_minimum_size = Vector2(460, 44)
		_btn_touch_cfg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ArcadeButtonStyle.apply(_btn_touch_cfg, "blue", 16)
		_btn_touch_cfg.pressed.connect(func() -> void:
			Sfx.play("ui_click")
			var ed := TouchLayoutEditorScene.instantiate()
			get_tree().root.add_child(ed)
			ed.closed.connect(func() -> void:
				if is_instance_valid(_music_slider) and _options_overlay.visible:
					_music_slider.grab_focus()))
		opt_vbox.add_child(_btn_touch_cfg)
		var btn_row := opt_vbox.get_node_or_null("OptionsBtnRow")
		if btn_row != null:
			opt_vbox.move_child(_btn_touch_cfg, btn_row.get_index())
		_btn_touch_cfg.visible = GameState.is_mobile()

	GF.wire_horizontal([_btn_versus, _btn_historia, _btn_torre, _btn_torneo])
	_btn_tutorial.focus_mode = Control.FOCUS_ALL
	_btn_cronicas.focus_mode = Control.FOCUS_ALL
	_btn_torre.focus_mode = Control.FOCUS_ALL
	_btn_torneo.focus_mode = Control.FOCUS_ALL
	_btn_versus.focus_neighbor_bottom = _btn_versus.get_path_to(_btn_tutorial)
	_btn_historia.focus_neighbor_bottom = _btn_historia.get_path_to(_btn_cronicas)
	_btn_torre.focus_neighbor_bottom = _btn_torre.get_path_to(_btn_opciones)
	_btn_torneo.focus_neighbor_bottom = _btn_torneo.get_path_to(_btn_salir)
	_btn_versus.focus_neighbor_top = _btn_versus.get_path_to(_btn_tutorial)
	_btn_historia.focus_neighbor_top = _btn_historia.get_path_to(_btn_cronicas)
	_btn_torre.focus_neighbor_top = _btn_torre.get_path_to(_btn_opciones)
	_btn_torneo.focus_neighbor_top = _btn_torneo.get_path_to(_btn_salir)
	_btn_tutorial.focus_neighbor_top = _btn_tutorial.get_path_to(_btn_versus)
	_btn_tutorial.focus_neighbor_bottom = _btn_tutorial.get_path_to(_btn_versus)
	_btn_cronicas.focus_neighbor_top = _btn_cronicas.get_path_to(_btn_historia)
	_btn_cronicas.focus_neighbor_bottom = _btn_cronicas.get_path_to(_btn_historia)
	_btn_opciones.focus_neighbor_top = _btn_opciones.get_path_to(_btn_torre)
	_btn_opciones.focus_neighbor_bottom = _btn_opciones.get_path_to(_btn_torre)
	_btn_salir.focus_neighbor_top = _btn_salir.get_path_to(_btn_torneo)
	_btn_salir.focus_neighbor_bottom = _btn_salir.get_path_to(_btn_torneo)
	GF.wire_horizontal([_btn_tutorial, _btn_cronicas, _btn_opciones, _btn_salir])
	if not GameState.tutorial_completed and DisplayServer.get_name() != "headless" and _first_tutorial_overlay != null:
		_first_tutorial_overlay.visible = true
		_btn_first_tut_yes.grab_focus()
	else:
		_btn_versus.grab_focus()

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

	_wire_button(_btn_resetear, func() -> void:
		_reset_confirm_overlay.visible = true
		_btn_cancelar.grab_focus())
	_wire_button(_btn_volver, func() -> void:
		_options_overlay.visible = false
		_btn_opciones.grab_focus())

	_wire_options_focus()

	_wire_button(_btn_confirmar, func() -> void:
		GameState.reset_all_progress()
		_reset_confirm_overlay.visible = false
		_btn_resetear.grab_focus())
	_wire_button(_btn_cancelar, func() -> void:
		_reset_confirm_overlay.visible = false
		_btn_resetear.grab_focus())
	_trap_horizontal([_btn_confirmar, _btn_cancelar])


func _wire_options_focus() -> void:
	_music_slider.focus_mode = Control.FOCUS_ALL
	_sfx_slider.focus_mode = Control.FOCUS_ALL
	_btn_resetear.focus_mode = Control.FOCUS_ALL
	_btn_volver.focus_mode = Control.FOCUS_ALL
	var v_items: Array[Control] = [_music_slider, _sfx_slider]
	if GameState.is_mobile() and is_instance_valid(_btn_touch_cfg):
		_btn_touch_cfg.focus_mode = Control.FOCUS_ALL
		_btn_touch_cfg.focus_neighbor_left = _btn_touch_cfg.get_path_to(_btn_touch_cfg)
		_btn_touch_cfg.focus_neighbor_right = _btn_touch_cfg.get_path_to(_btn_touch_cfg)
		v_items.append(_btn_touch_cfg)
	v_items.append(_btn_resetear)
	GF.wire_vertical(v_items)
	GF.wire_horizontal([_btn_resetear, _btn_volver])
	var top_of_row: Control = _btn_touch_cfg if (GameState.is_mobile() and is_instance_valid(_btn_touch_cfg)) else _sfx_slider
	_btn_volver.focus_neighbor_top = _btn_volver.get_path_to(top_of_row)
	_btn_volver.focus_neighbor_bottom = _btn_volver.get_path_to(_music_slider)


func _unhandled_input(event: InputEvent) -> void:
	if SceneTransition._busy:
		return
	if event.is_action_pressed("ui_cancel"):
		if _first_tutorial_overlay != null and _first_tutorial_overlay.visible:
			Sfx.play("ui_click")
			GameState.tutorial_completed = true
			GameState.save_tutorial_progress()
			_first_tutorial_overlay.visible = false
			_btn_versus.grab_focus()
			get_viewport().set_input_as_handled()
		elif _reset_confirm_overlay.visible:
			Sfx.play("ui_click")
			_reset_confirm_overlay.visible = false
			_btn_resetear.grab_focus()
			get_viewport().set_input_as_handled()
		elif _options_overlay.visible:
			Sfx.play("ui_click")
			_options_overlay.visible = false
			_btn_opciones.grab_focus()
			get_viewport().set_input_as_handled()
		elif _versus_overlay != null and _versus_overlay.visible:
			Sfx.play("ui_click")
			_versus_overlay.visible = false
			_btn_versus.grab_focus()
			get_viewport().set_input_as_handled()
		elif _arcade_overlay != null and _arcade_overlay.visible:
			Sfx.play("ui_click")
			if _arcade_mode_box != null and _arcade_mode_box.visible and GameState.has_active_arcade_run():
				_show_arcade_resume()
			else:
				_arcade_overlay.visible = false
				_btn_torre.grab_focus()
			get_viewport().set_input_as_handled()
		elif _tournament_overlay != null and _tournament_overlay.visible:
			Sfx.play("ui_click")
			if _tourney_confirm_box != null and _tourney_confirm_box.visible:
				_show_tournament_confirm(false)
			elif _tourney_main_box != null and _tourney_main_box.visible:
				_open_tournament_modal()
			else:
				_tournament_overlay.visible = false
				_btn_torneo.grab_focus()
			get_viewport().set_input_as_handled()


func _wire_button(tb: TextureButton, cb: Callable) -> void:
	tb.mouse_entered.connect(func() -> void:
		if not tb.disabled:
			Sfx.play("ui_hover", -4.0)
			if tb.focus_mode != Control.FOCUS_NONE and not tb.has_focus():
				tb.grab_focus())
	tb.mouse_exited.connect(func() -> void:
		if tb.disabled:
			tb.modulate = Color(0.55, 0.52, 0.65, 0.85))
	tb.focus_exited.connect(func() -> void:
		tb.modulate = Color(0.55, 0.52, 0.65, 0.85) if tb.disabled else Color.WHITE)
	tb.button_down.connect(func() -> void:
		if not tb.disabled:
			tb.scale = Vector2(0.96, 0.96))
	tb.button_up.connect(func() -> void:
		if not tb.disabled:
			tb.scale = Vector2(1.09, 1.09) if tb.has_focus() else Vector2.ONE)
	tb.pressed.connect(func() -> void:
		if SceneTransition._busy:
			return
		Sfx.play("ui_click")
		cb.call())


func _make_center_frame_style(margin_x: float = 48.0, margin_top: float = 74.0, margin_bottom: float = 48.0) -> StyleBoxTexture:
	var st := StyleBoxTexture.new()
	if ResourceLoader.exists("res://assets/ui/setup_center_frame.png"):
		st.texture = load("res://assets/ui/setup_center_frame.png") as Texture2D
	st.content_margin_left = margin_x
	st.content_margin_right = margin_x
	st.content_margin_top = margin_top
	st.content_margin_bottom = margin_bottom
	return st


func _build_versus_modal() -> void:
	_versus_overlay = ColorRect.new()
	_versus_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_versus_overlay.color = Color(0.04, 0.02, 0.10, 0.78)
	_versus_overlay.visible = false
	_versus_overlay.z_index = 20
	add_child(_versus_overlay)

	var panel := PanelContainer.new()
	panel.position = Vector2(350.0, 44.0)
	panel.size = Vector2(580.0, 632.0)
	panel.add_theme_stylebox_override("panel", _make_center_frame_style(48.0, 74.0, 48.0))
	_versus_overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "ELIGE MODO VERSUS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("ffd166"))
	title.add_theme_color_override("font_outline_color", Color("0b0614"))
	title.add_theme_constant_override("outline_size", 6)
	vbox.add_child(title)

	var vs_btn_sz := Vector2(280, 96)
	var row1v1 := _make_mode_choice_btn("res://assets/ui/btn_1v1.png", "Combate clásico al mejor de 3 rondas", Color("8ecae6"), func() -> void:
		GameState.tag_mode = false
		GameState.coop_mode = false
		if not GameState.can_play_local_2p():
			GameState.vs_cpu = true
		_versus_overlay.visible = false
		SceneTransition.change_scene("res://scenes/character_select.tscn"), vs_btn_sz)
	_btn_1v1 = row1v1.get_meta("btn") as TextureButton
	vbox.add_child(row1v1)

	var row2v2 := _make_mode_choice_btn("res://assets/ui/btn_2v2.png", "2 luchadores por equipo · Relevo [Q]/[U] o [RB]", Color("80ed99"), func() -> void:
		GameState.tag_mode = true
		GameState.coop_mode = false
		if not GameState.can_play_local_2p():
			GameState.vs_cpu = true
		_versus_overlay.visible = false
		SceneTransition.change_scene("res://scenes/character_select.tscn"), vs_btn_sz)
	_btn_2v2 = row2v2.get_meta("btn") as TextureButton
	vbox.add_child(row2v2)

	var row_coop := _make_mode_choice_btn("res://assets/ui/btn_coop.png", "2J Co-op vs CPU · Relevo [RB] y Asistencia [X]", Color("70f3ff"), func() -> void:
		GameState.tag_mode = true
		GameState.coop_mode = true
		GameState.vs_cpu = true
		_versus_overlay.visible = false
		SceneTransition.change_scene("res://scenes/character_select.tscn"), vs_btn_sz)
	_btn_vs_coop = row_coop.get_meta("btn") as TextureButton
	_lbl_vs_coop_sub = row_coop.get_meta("sub") as Label
	vbox.add_child(row_coop)

	var back := TextureButton.new()
	back.custom_minimum_size = Vector2(196, 68)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pivot_offset = Vector2(98, 34)
	back.focus_mode = Control.FOCUS_ALL
	back.ignore_texture_size = true
	back.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/btn_cancelar.png"):
		back.texture_normal = load("res://assets/ui/btn_cancelar.png") as Texture2D
	_wire_button(back, func() -> void:
		_versus_overlay.visible = false
		_btn_versus.grab_focus())
	_btn_vs_back = back
	vbox.add_child(back)

	_trap_vertical([_btn_1v1, _btn_2v2, _btn_vs_coop, _btn_vs_back])


func _build_arcade_modal() -> void:
	_arcade_overlay = ColorRect.new()
	_arcade_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_arcade_overlay.color = Color(0.04, 0.02, 0.10, 0.78)
	_arcade_overlay.visible = false
	_arcade_overlay.z_index = 20
	add_child(_arcade_overlay)

	var panel := PanelContainer.new()
	panel.position = Vector2(340.0, 44.0)
	panel.size = Vector2(600.0, 632.0)
	panel.add_theme_stylebox_override("panel", _make_center_frame_style(48.0, 74.0, 48.0))
	_arcade_overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	_arcade_lbl_title = Label.new()
	_arcade_lbl_title.text = "ELIGE MODO TORRE"
	_arcade_lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_arcade_lbl_title.add_theme_font_size_override("font_size", 30)
	_arcade_lbl_title.add_theme_color_override("font_color", Color("ffd166"))
	_arcade_lbl_title.add_theme_color_override("font_outline_color", Color("0b0614"))
	_arcade_lbl_title.add_theme_constant_override("outline_size", 6)
	vbox.add_child(_arcade_lbl_title)

	_arcade_lbl_summary = Label.new()
	_arcade_lbl_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_arcade_lbl_summary.add_theme_font_size_override("font_size", 16)
	_arcade_lbl_summary.add_theme_color_override("font_color", Color("70f3ff"))
	_arcade_lbl_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_arcade_lbl_summary.visible = false
	vbox.add_child(_arcade_lbl_summary)

	_arcade_resume_box = VBoxContainer.new()
	_arcade_resume_box.add_theme_constant_override("separation", 12)
	_arcade_resume_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_arcade_resume_box.visible = false
	vbox.add_child(_arcade_resume_box)

	_btn_arc_continue = _make_tourney_tex_btn("res://assets/ui/btn_continuar.png", Vector2(280, 100), func() -> void:
		if GameState.resume_arcade_run():
			_arcade_overlay.visible = false
			SceneTransition.change_scene("res://scenes/arcade_tower.tscn"))
	_arcade_resume_box.add_child(_btn_arc_continue)

	_btn_arc_new = _make_tourney_tex_btn("res://assets/ui/btn_nueva_torre.png", Vector2(280, 100), func() -> void:
		_show_arcade_modes())
	_arcade_resume_box.add_child(_btn_arc_new)

	_btn_arc_resume_back = _make_tourney_tex_btn("res://assets/ui/btn_cancelar.png", Vector2(196, 68), func() -> void:
		_arcade_overlay.visible = false
		_btn_torre.grab_focus())
	_arcade_resume_box.add_child(_btn_arc_resume_back)
	_trap_vertical([_btn_arc_continue, _btn_arc_new, _btn_arc_resume_back])

	_arcade_mode_box = VBoxContainer.new()
	_arcade_mode_box.add_theme_constant_override("separation", 6)
	_arcade_mode_box.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(_arcade_mode_box)

	var arc_btn_sz := Vector2(280, 96)
	var row1v1 := _make_mode_choice_btn("res://assets/ui/btn_1v1.png", "Torre 1 Jugador · 8 pisos en solitario", Color("8ecae6"), func() -> void:
		GameState.arcade_tag_mode = false
		GameState.coop_mode = false
		_arcade_overlay.visible = false
		SceneTransition.change_scene("res://scenes/arcade_select.tscn"), arc_btn_sz)
	_btn_arc_1v1 = row1v1.get_meta("btn") as TextureButton
	_arcade_mode_box.add_child(row1v1)

	var row2v2 := _make_mode_choice_btn("res://assets/ui/btn_2v2.png", "Torre 2v2 Relevo · 1 Jugador con 2 luchadores", Color("80ed99"), func() -> void:
		GameState.arcade_tag_mode = true
		GameState.coop_mode = false
		_arcade_overlay.visible = false
		SceneTransition.change_scene("res://scenes/arcade_select.tscn"), arc_btn_sz)
	_btn_arc_2v2 = row2v2.get_meta("btn") as TextureButton
	_arcade_mode_box.add_child(row2v2)

	var row_coop := _make_mode_choice_btn("res://assets/ui/btn_coop.png", "2 Mandos vs CPU · Relevo [RB] y Asistencia [X]", Color("70f3ff"), func() -> void:
		GameState.arcade_tag_mode = true
		GameState.coop_mode = true
		GameState.vs_cpu = true
		_arcade_overlay.visible = false
		SceneTransition.change_scene("res://scenes/arcade_select.tscn"), arc_btn_sz)
	_btn_arc_coop = row_coop.get_meta("btn") as TextureButton
	_lbl_arc_coop_sub = row_coop.get_meta("sub") as Label
	_arcade_mode_box.add_child(row_coop)

	var back := TextureButton.new()
	back.custom_minimum_size = Vector2(196, 68)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pivot_offset = Vector2(98, 34)
	back.focus_mode = Control.FOCUS_ALL
	back.ignore_texture_size = true
	back.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/btn_cancelar.png"):
		back.texture_normal = load("res://assets/ui/btn_cancelar.png") as Texture2D
	_wire_button(back, func() -> void:
		if GameState.has_active_arcade_run():
			_show_arcade_resume()
		else:
			_arcade_overlay.visible = false
			_btn_torre.grab_focus())
	_btn_arc_back = back
	_arcade_mode_box.add_child(back)

	_trap_vertical([_btn_arc_1v1, _btn_arc_2v2, _btn_arc_coop, _btn_arc_back])


func _open_arcade_modal() -> void:
	_arcade_overlay.visible = true
	if GameState.has_active_arcade_run():
		_show_arcade_resume()
	else:
		_show_arcade_modes()


func _show_arcade_resume() -> void:
	_arcade_lbl_title.text = "TORRE EN CURSO"
	_arcade_lbl_summary.text = GameState.get_active_arcade_summary()
	_arcade_lbl_summary.visible = true
	_arcade_resume_box.visible = true
	_arcade_mode_box.visible = false
	_trap_vertical([_btn_arc_continue, _btn_arc_new, _btn_arc_resume_back])
	if _btn_arc_continue != null:
		_btn_arc_continue.grab_focus()


func _show_arcade_modes() -> void:
	_arcade_lbl_title.text = "ELIGE MODO TORRE"
	_arcade_lbl_summary.visible = false
	_arcade_resume_box.visible = false
	_arcade_mode_box.visible = true
	if _btn_arc_coop != null:
		var can_2p := GameState.can_play_local_2p()
		_btn_arc_coop.disabled = not can_2p
		_btn_arc_coop.modulate = Color.WHITE if can_2p else Color(0.55, 0.52, 0.65, 0.85)
		if _lbl_arc_coop_sub != null:
			_lbl_arc_coop_sub.text = "2 Mandos vs CPU · Relevo [RB] y Asistencia [X]" if can_2p else "Conecta otro mando (o mando + teclado) para 2J Co-op"
	_trap_vertical([_btn_arc_1v1, _btn_arc_2v2, _btn_arc_coop, _btn_arc_back])
	if _btn_arc_1v1 != null:
		_btn_arc_1v1.grab_focus()


func _make_mode_choice_btn(tex_path: String, subtext: String, sub_col: Color, cb: Callable, btn_sz: Vector2 = Vector2(310, 114)) -> VBoxContainer:
	var wrap := VBoxContainer.new()
	wrap.add_theme_constant_override("separation", 2)
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER

	var tb := TextureButton.new()
	tb.custom_minimum_size = btn_sz
	tb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tb.pivot_offset = btn_sz * 0.5
	tb.focus_mode = Control.FOCUS_ALL
	tb.ignore_texture_size = true
	tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(tex_path):
		tb.texture_normal = load(tex_path) as Texture2D
	_wire_button(tb, cb)
	wrap.add_child(tb)
	wrap.set_meta("btn", tb)

	var lbl := Label.new()
	lbl.text = subtext
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", sub_col)
	lbl.add_theme_color_override("font_outline_color", Color("0b0614"))
	lbl.add_theme_constant_override("outline_size", 3)
	wrap.add_child(lbl)
	wrap.set_meta("sub", lbl)
	return wrap


func _build_tournament_modal() -> void:
	_tournament_overlay = ColorRect.new()
	_tournament_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tournament_overlay.color = Color(0.04, 0.02, 0.10, 0.80)
	_tournament_overlay.visible = false
	_tournament_overlay.z_index = 20
	add_child(_tournament_overlay)

	var panel := PanelContainer.new()
	panel.position = Vector2(330.0, 68.0)
	panel.size = Vector2(620.0, 584.0)
	panel.add_theme_stylebox_override("panel", _make_center_frame_style(48.0, 76.0, 50.0))
	_tournament_overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	_lbl_tourney_title = Label.new()
	_lbl_tourney_title.text = "MODO TORNEO"
	_lbl_tourney_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_tourney_title.add_theme_font_size_override("font_size", 32)
	_lbl_tourney_title.add_theme_color_override("font_color", Color("ffd166"))
	_lbl_tourney_title.add_theme_color_override("font_outline_color", Color("0b0614"))
	_lbl_tourney_title.add_theme_constant_override("outline_size", 6)
	vbox.add_child(_lbl_tourney_title)

	_lbl_tourney_summary = Label.new()
	_lbl_tourney_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_tourney_summary.add_theme_font_size_override("font_size", 17)
	_lbl_tourney_summary.add_theme_color_override("font_color", Color("70f3ff"))
	_lbl_tourney_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_lbl_tourney_summary)

	_tourney_mode_box = VBoxContainer.new()
	_tourney_mode_box.add_theme_constant_override("separation", 8)
	_tourney_mode_box.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(_tourney_mode_box)

	_btn_tourney_local = _make_tourney_tex_btn("res://assets/ui/btn_local.png", Vector2(280, 96), func() -> void:
		if GameState.has_active_tournament():
			_show_tournament_main()
		else:
			_tournament_overlay.visible = false
			SceneTransition.change_scene("res://scenes/tournament_setup.tscn"))
	_tourney_mode_box.add_child(_btn_tourney_local)

	var local_sub := Label.new()
	local_sub.text = "1 PC · Juega todo el torneo en esta pantalla"
	local_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	local_sub.add_theme_font_size_override("font_size", 13)
	local_sub.add_theme_color_override("font_color", Color("cbd5e1"))
	_tourney_mode_box.add_child(local_sub)

	_btn_tourney_lan = _make_tourney_tex_btn("res://assets/ui/btn_lan.png", Vector2(280, 96), func() -> void:
		_tournament_overlay.visible = false
		SceneTransition.change_scene("res://scenes/tournament_lan_lobby.tscn"))
	_tourney_mode_box.add_child(_btn_tourney_lan)

	var lan_sub := Label.new()
	lan_sub.text = "2 o 3 PCs en paralelo + Solo Pantalla (TV) en vivo"
	lan_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lan_sub.add_theme_font_size_override("font_size", 13)
	lan_sub.add_theme_color_override("font_color", Color("cbd5e1"))
	_tourney_mode_box.add_child(lan_sub)

	_btn_tourney_mode_back = _make_tourney_tex_btn("res://assets/ui/btn_cancelar.png", Vector2(196, 68), func() -> void:
		_tournament_overlay.visible = false
		_btn_torneo.grab_focus())
	_tourney_mode_box.add_child(_btn_tourney_mode_back)
	_trap_vertical([_btn_tourney_local, _btn_tourney_lan, _btn_tourney_mode_back])

	_tourney_main_box = VBoxContainer.new()
	_tourney_main_box.add_theme_constant_override("separation", 12)
	_tourney_main_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_tourney_main_box.visible = false
	vbox.add_child(_tourney_main_box)

	_btn_tourney_continue = _make_tourney_tex_btn("res://assets/ui/btn_continuar.png", Vector2(280, 100), func() -> void:
		GameState.tournament_mode = true
		_tournament_overlay.visible = false
		SceneTransition.change_scene("res://scenes/tournament_bracket.tscn"))
	_tourney_main_box.add_child(_btn_tourney_continue)

	_btn_tourney_new = _make_tourney_tex_btn("res://assets/ui/btn_nuevo_torneo.png", Vector2(280, 100), func() -> void:
		_show_tournament_confirm(true))
	_tourney_main_box.add_child(_btn_tourney_new)

	_btn_tourney_back = _make_tourney_tex_btn("res://assets/ui/btn_cancelar.png", Vector2(196, 68), func() -> void:
		_open_tournament_modal())
	_tourney_main_box.add_child(_btn_tourney_back)
	_trap_vertical([_btn_tourney_continue, _btn_tourney_new, _btn_tourney_back])

	_tourney_confirm_box = VBoxContainer.new()
	_tourney_confirm_box.add_theme_constant_override("separation", 18)
	_tourney_confirm_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_tourney_confirm_box.visible = false
	vbox.add_child(_tourney_confirm_box)

	var confirm_lbl := Label.new()
	confirm_lbl.text = "¿Seguro que quieres descartar el torneo actual\ny crear uno nuevo?"
	confirm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	confirm_lbl.add_theme_font_size_override("font_size", 18)
	confirm_lbl.add_theme_color_override("font_color", Color.WHITE)
	_tourney_confirm_box.add_child(confirm_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 22)
	_tourney_confirm_box.add_child(btn_row)

	_btn_tourney_confirm_yes = _make_tourney_tex_btn("res://assets/ui/btn_confirmar.png", Vector2(220, 82), func() -> void:
		GameState.reset_tournament()
		_tournament_overlay.visible = false
		SceneTransition.change_scene("res://scenes/tournament_setup.tscn"))
	btn_row.add_child(_btn_tourney_confirm_yes)

	_btn_tourney_confirm_no = _make_tourney_tex_btn("res://assets/ui/btn_cancelar.png", Vector2(220, 82), func() -> void:
		_show_tournament_confirm(false))
	btn_row.add_child(_btn_tourney_confirm_no)
	_trap_horizontal([_btn_tourney_confirm_yes, _btn_tourney_confirm_no])


func _trap_vertical(items: Array) -> void:
	var valid: Array[Control] = []
	for item in items:
		var c := item as Control
		if c == null:
			continue
		if c is BaseButton and (c as BaseButton).disabled:
			c.focus_mode = Control.FOCUS_NONE
			continue
		c.focus_mode = Control.FOCUS_ALL
		valid.append(c)
	GF.wire_vertical(valid)
	for c: Control in valid:
		c.focus_neighbor_left = c.get_path_to(c)
		c.focus_neighbor_right = c.get_path_to(c)


func _trap_horizontal(items: Array) -> void:
	var valid: Array[Control] = []
	for item in items:
		var c := item as Control
		if c == null:
			continue
		if c is BaseButton and (c as BaseButton).disabled:
			c.focus_mode = Control.FOCUS_NONE
			continue
		c.focus_mode = Control.FOCUS_ALL
		valid.append(c)
	GF.wire_horizontal(valid)
	for c: Control in valid:
		c.focus_neighbor_top = c.get_path_to(c)
		c.focus_neighbor_bottom = c.get_path_to(c)


func _make_tourney_tex_btn(tex_path: String, sz: Vector2, cb: Callable) -> TextureButton:
	var tb := TextureButton.new()
	tb.custom_minimum_size = sz
	tb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tb.pivot_offset = sz * 0.5
	tb.focus_mode = Control.FOCUS_ALL
	tb.ignore_texture_size = true
	tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(tex_path):
		tb.texture_normal = load(tex_path) as Texture2D
	_wire_button(tb, cb)
	return tb


func _open_tournament_modal() -> void:
	_lbl_tourney_title.text = "MODO TORNEO"
	_lbl_tourney_summary.text = "Elige jugar en esta PC o conectar pantallas por LAN"
	_tourney_mode_box.visible = true
	_tourney_main_box.visible = false
	_tourney_confirm_box.visible = false
	_tournament_overlay.visible = true
	_btn_tourney_local.grab_focus()


func _show_tournament_main() -> void:
	_lbl_tourney_title.text = "TORNEO EN CURSO"
	_lbl_tourney_summary.text = GameState.get_active_tournament_summary()
	_tourney_mode_box.visible = false
	_tourney_confirm_box.visible = false
	_tourney_main_box.visible = true
	_btn_tourney_continue.grab_focus()


func _show_tournament_confirm(show_confirm: bool) -> void:
	_tourney_mode_box.visible = false
	_tourney_main_box.visible = not show_confirm
	_tourney_confirm_box.visible = show_confirm
	if show_confirm:
		_btn_tourney_confirm_no.grab_focus()
	elif _tournament_overlay.visible:
		_show_tournament_main()


func _build_first_tutorial_modal() -> void:
	_first_tutorial_overlay = ColorRect.new()
	_first_tutorial_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_first_tutorial_overlay.color = Color(0.04, 0.02, 0.10, 0.80)
	_first_tutorial_overlay.visible = false
	_first_tutorial_overlay.z_index = 25
	add_child(_first_tutorial_overlay)

	var panel := PanelContainer.new()
	panel.position = Vector2(300.0, 170.0)
	panel.size = Vector2(680.0, 380.0)
	panel.add_theme_stylebox_override("panel", _make_center_frame_style(48.0, 74.0, 48.0))
	_first_tutorial_overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "¿PRIMERA VEZ EN PARCHE FIGHTER?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("ffd166"))
	title.add_theme_color_override("font_outline_color", Color("0b0614"))
	title.add_theme_constant_override("outline_size", 6)
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "Aprende golpes, bloqueo, objetos, Dominio y relevo 2v2\ncon controles adaptados automáticamente a tu dispositivo."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color("e2e8f0"))
	sub.add_theme_color_override("font_outline_color", Color("0b0614"))
	sub.add_theme_constant_override("outline_size", 4)
	vbox.add_child(sub)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	vbox.add_child(row)

	_btn_first_tut_yes = Button.new()
	_btn_first_tut_yes.text = "PROBAR TUTORIAL"
	_btn_first_tut_yes.custom_minimum_size = Vector2(240, 56)
	ArcadeButtonStyle.apply(_btn_first_tut_yes, "green", 18)
	_btn_first_tut_yes.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_first_tutorial_overlay.visible = false
		GameState.start_tutorial())
	row.add_child(_btn_first_tut_yes)

	_btn_first_tut_no = Button.new()
	_btn_first_tut_no.text = "IR AL MENÚ"
	_btn_first_tut_no.custom_minimum_size = Vector2(220, 56)
	ArcadeButtonStyle.apply(_btn_first_tut_no, "blue", 18)
	_btn_first_tut_no.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		GameState.tutorial_completed = true
		GameState.save_tutorial_progress()
		_first_tutorial_overlay.visible = false
		_btn_versus.grab_focus())
	row.add_child(_btn_first_tut_no)
	_trap_horizontal([_btn_first_tut_yes, _btn_first_tut_no])
