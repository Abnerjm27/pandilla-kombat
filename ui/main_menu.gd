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
var _btn_arc_1v1: TextureButton
var _btn_arc_2v2: TextureButton
var _btn_arc_coop: TextureButton
var _lbl_arc_coop_sub: Label
var _btn_arc_back: TextureButton


func _ready() -> void:
	GameState.story_mode = false
	GameState.arcade_mode = false
	GameState.coop_mode = false
	GameState.story_gauntlet_ids.clear()
	Sfx.play_bgm("bgm_menu")
	GF.attach_glow(self)
	_build_versus_modal()
	_build_arcade_modal()

	_wire_button(_btn_versus, func() -> void:
		if _btn_vs_coop != null:
			var can_2p := GameState.can_play_local_2p()
			_btn_vs_coop.disabled = not can_2p
			_btn_vs_coop.modulate = Color.WHITE if can_2p else Color(0.55, 0.52, 0.65, 0.85)
			if _lbl_vs_coop_sub != null:
				_lbl_vs_coop_sub.text = "2J Co-op vs CPU · Relevo [RB] y Asistencia [X]" if can_2p else "Conecta otro mando (o mando + teclado) para 2J Co-op"
		_versus_overlay.visible = true
		if _btn_1v1 != null:
			_btn_1v1.grab_focus())
	_wire_button(_btn_historia, func() -> void:
		SceneTransition.change_scene("res://scenes/story_select.tscn"))
	_wire_button(_btn_cronicas, func() -> void:
		SceneTransition.change_scene("res://scenes/story_books.tscn"))
	_wire_button(_btn_torre, func() -> void:
		if _btn_arc_coop != null:
			var can_2p := GameState.can_play_local_2p()
			_btn_arc_coop.disabled = not can_2p
			_btn_arc_coop.modulate = Color.WHITE if can_2p else Color(0.55, 0.52, 0.65, 0.85)
			if _lbl_arc_coop_sub != null:
				_lbl_arc_coop_sub.text = "2 Mandos vs CPU · Relevo [RB] y Asistencia [X]" if can_2p else "Conecta otro mando (o mando + teclado) para 2J Co-op"
		_arcade_overlay.visible = true
		if _btn_arc_1v1 != null:
			_btn_arc_1v1.grab_focus())
	_wire_button(_btn_salir, func() -> void: get_tree().quit())
	_wire_button(_btn_opciones, func() -> void:
		if _btn_touch_cfg != null:
			_btn_touch_cfg.visible = GameState.is_mobile()
		_options_overlay.visible = true
		_music_slider.grab_focus())

	var opt_vbox := _options_overlay.get_node_or_null("OptionsPanel/OptionsVBox") as VBoxContainer
	if opt_vbox != null:
		_btn_touch_cfg = Button.new()
		_btn_touch_cfg.text = "AJUSTAR CONTROLES TÁCTILES (MÓVIL)"
		_btn_touch_cfg.custom_minimum_size = Vector2(460, 44)
		_btn_touch_cfg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var tsb := StyleBoxFlat.new()
		tsb.bg_color = Color("1e3a5f")
		tsb.border_color = Color("38bdf8")
		tsb.set_border_width_all(2)
		tsb.set_corner_radius_all(10)
		_btn_touch_cfg.add_theme_stylebox_override("normal", tsb)
		_btn_touch_cfg.add_theme_stylebox_override("hover", tsb)
		_btn_touch_cfg.add_theme_stylebox_override("pressed", tsb)
		_btn_touch_cfg.add_theme_font_size_override("font_size", 16)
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

	GF.wire_horizontal([_btn_versus, _btn_historia, _btn_opciones, _btn_salir])
	_btn_cronicas.focus_mode = Control.FOCUS_ALL
	_btn_torre.focus_mode = Control.FOCUS_ALL
	_btn_versus.focus_neighbor_bottom = _btn_versus.get_path_to(_btn_cronicas)
	_btn_historia.focus_neighbor_bottom = _btn_historia.get_path_to(_btn_cronicas)
	_btn_opciones.focus_neighbor_bottom = _btn_opciones.get_path_to(_btn_torre)
	_btn_salir.focus_neighbor_bottom = _btn_salir.get_path_to(_btn_torre)
	_btn_versus.focus_neighbor_top = _btn_versus.get_path_to(_btn_cronicas)
	_btn_historia.focus_neighbor_top = _btn_historia.get_path_to(_btn_cronicas)
	_btn_opciones.focus_neighbor_top = _btn_opciones.get_path_to(_btn_torre)
	_btn_salir.focus_neighbor_top = _btn_salir.get_path_to(_btn_torre)
	_btn_cronicas.focus_neighbor_top = _btn_cronicas.get_path_to(_btn_historia)
	_btn_cronicas.focus_neighbor_bottom = _btn_cronicas.get_path_to(_btn_historia)
	_btn_cronicas.focus_neighbor_left = _btn_cronicas.get_path_to(_btn_versus)
	_btn_cronicas.focus_neighbor_right = _btn_cronicas.get_path_to(_btn_torre)
	_btn_torre.focus_neighbor_top = _btn_torre.get_path_to(_btn_opciones)
	_btn_torre.focus_neighbor_bottom = _btn_torre.get_path_to(_btn_opciones)
	_btn_torre.focus_neighbor_left = _btn_torre.get_path_to(_btn_cronicas)
	_btn_torre.focus_neighbor_right = _btn_torre.get_path_to(_btn_salir)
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

	_music_slider.focus_mode = Control.FOCUS_ALL
	_sfx_slider.focus_mode = Control.FOCUS_ALL
	_btn_resetear.focus_mode = Control.FOCUS_ALL
	_btn_volver.focus_mode = Control.FOCUS_ALL
	GF.wire_vertical([_music_slider, _sfx_slider, _btn_resetear])
	GF.wire_horizontal([_btn_resetear, _btn_volver])
	_btn_volver.focus_neighbor_top = _btn_volver.get_path_to(_sfx_slider)
	_btn_volver.focus_neighbor_bottom = _btn_volver.get_path_to(_music_slider)

	_wire_button(_btn_confirmar, func() -> void:
		GameState.reset_story_progress()
		_reset_confirm_overlay.visible = false
		_btn_resetear.grab_focus())
	_wire_button(_btn_cancelar, func() -> void:
		_reset_confirm_overlay.visible = false
		_btn_resetear.grab_focus())
	GF.wire_horizontal([_btn_confirmar, _btn_cancelar])


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _reset_confirm_overlay.visible:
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
			_arcade_overlay.visible = false
			_btn_torre.grab_focus()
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
		Sfx.play("ui_click")
		cb.call())


func _build_versus_modal() -> void:
	_versus_overlay = ColorRect.new()
	_versus_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_versus_overlay.color = Color(0.04, 0.02, 0.10, 0.78)
	_versus_overlay.visible = false
	_versus_overlay.z_index = 20
	add_child(_versus_overlay)

	var panel := PanelContainer.new()
	panel.position = Vector2(350.0, 56.0)
	panel.size = Vector2(580.0, 608.0)
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(0.11, 0.08, 0.24, 0.97)
	pst.border_color = Color("ffd166")
	pst.set_border_width_all(4)
	pst.set_corner_radius_all(22)
	pst.content_margin_left = 34
	pst.content_margin_right = 34
	pst.content_margin_top = 18
	pst.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", pst)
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

	GF.wire_vertical([_btn_1v1, _btn_2v2, _btn_vs_coop, _btn_vs_back])


func _build_arcade_modal() -> void:
	_arcade_overlay = ColorRect.new()
	_arcade_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_arcade_overlay.color = Color(0.04, 0.02, 0.10, 0.78)
	_arcade_overlay.visible = false
	_arcade_overlay.z_index = 20
	add_child(_arcade_overlay)

	var panel := PanelContainer.new()
	panel.position = Vector2(350.0, 56.0)
	panel.size = Vector2(580.0, 608.0)
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(0.11, 0.08, 0.24, 0.97)
	pst.border_color = Color("ffd166")
	pst.set_border_width_all(4)
	pst.set_corner_radius_all(22)
	pst.content_margin_left = 34
	pst.content_margin_right = 34
	pst.content_margin_top = 18
	pst.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", pst)
	_arcade_overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "ELIGE MODO TORRE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("ffd166"))
	title.add_theme_color_override("font_outline_color", Color("0b0614"))
	title.add_theme_constant_override("outline_size", 6)
	vbox.add_child(title)

	var arc_btn_sz := Vector2(280, 96)
	var row1v1 := _make_mode_choice_btn("res://assets/ui/btn_1v1.png", "Torre 1 Jugador · 8 pisos en solitario", Color("8ecae6"), func() -> void:
		GameState.arcade_tag_mode = false
		GameState.coop_mode = false
		_arcade_overlay.visible = false
		SceneTransition.change_scene("res://scenes/arcade_select.tscn"), arc_btn_sz)
	_btn_arc_1v1 = row1v1.get_meta("btn") as TextureButton
	vbox.add_child(row1v1)

	var row2v2 := _make_mode_choice_btn("res://assets/ui/btn_2v2.png", "Torre 2v2 Relevo · 1 Jugador con 2 luchadores", Color("80ed99"), func() -> void:
		GameState.arcade_tag_mode = true
		GameState.coop_mode = false
		_arcade_overlay.visible = false
		SceneTransition.change_scene("res://scenes/arcade_select.tscn"), arc_btn_sz)
	_btn_arc_2v2 = row2v2.get_meta("btn") as TextureButton
	vbox.add_child(row2v2)

	var row_coop := _make_mode_choice_btn("res://assets/ui/btn_coop.png", "2 Mandos vs CPU · Relevo [RB] y Asistencia [X]", Color("70f3ff"), func() -> void:
		GameState.arcade_tag_mode = true
		GameState.coop_mode = true
		GameState.vs_cpu = true
		_arcade_overlay.visible = false
		SceneTransition.change_scene("res://scenes/arcade_select.tscn"), arc_btn_sz)
	_btn_arc_coop = row_coop.get_meta("btn") as TextureButton
	_lbl_arc_coop_sub = row_coop.get_meta("sub") as Label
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
		_arcade_overlay.visible = false
		_btn_torre.grab_focus())
	_btn_arc_back = back
	vbox.add_child(back)

	GF.wire_vertical([_btn_arc_1v1, _btn_arc_2v2, _btn_arc_coop, _btn_arc_back])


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
