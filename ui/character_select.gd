extends Control
## Selector de personaje estilo Guilty Gear / Arena Cyber:
## Panal hexagonal central con navegación en 3 zonas (Panal / Slots 2v2 / ¡A Pelear!),
## edición individual de cada personaje seleccionado y previews transformados a los costados.

enum NavZone { HEX, TAG_SLOTS, FIGHT_BTN, TOP_BAR }

const CYAN := Color("00e5ff")
const CRIMSON := Color("ff3366")
const GOLD := Color("ffd166")
const P1_LOCKED := Color("00ff99")
const P2_LOCKED := Color("ff9e00")
const BOTH_LOCKED := Color("ffe066")
const HEX_UNSEL := Color(0.50, 0.47, 0.44, 0.96)
const HEX_BG_IDLE := Color(0.055, 0.075, 0.145, 0.96)
const HEX_W := 86.0
const HEX_H := 98.0
const HEX_POSITIONS: Array[Vector2] = [
	Vector2(156.0, 62.0), Vector2(244.0, 62.0), Vector2(332.0, 62.0), Vector2(420.0, 62.0),
	Vector2(112.0, 136.0), Vector2(200.0, 136.0), Vector2(288.0, 136.0), Vector2(376.0, 136.0), Vector2(464.0, 136.0),
	Vector2(156.0, 210.0), Vector2(244.0, 210.0), Vector2(332.0, 210.0), Vector2(420.0, 210.0),
]
const HEX_CENTER_POS := Vector2(288.0, 276.0)
const HEX_ROW_MAP := [
	[0, 1, 2, 3],
	[4, 5, 6, 7, 8],
	[9, 10, 11, 12],
	[-1],
]
const HEX_SHADER := preload("res://shaders/hex_portrait.gdshader")

var _nav_zone: int = NavZone.HEX
var _top_cursor: int = 1
var _tag_slot_cursor: int = 0
var _p1_locked_slots: Array[bool] = [false, false]
var _p2_locked_slots: Array[bool] = [false, false]
var _p1_edit_slot: int = 0
var _p2_edit_slot: int = 0
var _p1_on_random: bool = false
var _p2_on_random: bool = false

var _roster: Array = []
var _cards: Array[Button] = []
var _card_tags: Array[Label] = []
var _hex_materials: Array[ShaderMaterial] = []
var _center_hex_btn: Button
var _p1_idx: int = 0
var _p2_idx: int = 1
var _p1_partner_idx: int = 2
var _p2_partner_idx: int = 3
var _p1_rig: SpriteRig
var _p2_rig: SpriteRig
var _p1_portrait: Sprite2D
var _p2_portrait: Sprite2D
var _p1_preview_dir: String = ""
var _p2_preview_dir: String = ""
var _prewarm_queue: Array[String] = []
var _slot_btns: Array[Button] = []
var _slot_thumbs: Array[TextureRect] = []
var _slot_names: Array[Label] = []
var _ctrl_tweens: Dictionary = {}
var _fx_time: float = 0.0
var _p1_bars: Dictionary = {}
var _p2_bars: Dictionary = {}
var _p1_accent: Color = CYAN
var _p2_accent: Color = CRIMSON
var _btn_styles: Dictionary = {}
var _tag_styles: Dictionary = {}
var _focus_sb: StyleBoxFlat
var _empty_tex: Texture2D

@onready var _fx_canvas: Control = $FxCanvas
@onready var _top_bar: Panel = $TopBar
@onready var _btn_volver: BaseButton = $TopBar/BtnVolver
@onready var _title: Label = $TopBar/HeaderCenter/TitleLabel
@onready var _subtitle: Label = $TopBar/HeaderCenter/SubtitleLabel
@onready var _mode_btn: Button = $TopBar/ModeToggleBtn
@onready var _cpu_diff_btn: Button = $TopBar/CpuDiffBtn

@onready var _p1_panel: Control = $P1Panel
@onready var _p1_slot: Node2D = $P1Panel/StageArea/SpriteSlot
@onready var _p1_name: Label = $P1Panel/NameLabel
@onready var _p1_stats_row: HBoxContainer = $P1Panel/StatsRow
@onready var _p1_domain: Label = $P1Panel/InfoFooter/DomainLabel
@onready var _p1_meta: Label = $P1Panel/InfoFooter/MetaLabel
@onready var _p1_badge: Label = $P1Panel/BadgeLabel
@onready var _p1_placeholder: Panel = $P1Panel/StageArea/Placeholder

@onready var _p2_panel: Control = $P2Panel
@onready var _p2_slot: Node2D = $P2Panel/StageArea/SpriteSlot
@onready var _p2_name: Label = $P2Panel/NameLabel
@onready var _p2_stats_row: HBoxContainer = $P2Panel/StatsRow
@onready var _p2_domain: Label = $P2Panel/InfoFooter/DomainLabel
@onready var _p2_meta: Label = $P2Panel/InfoFooter/MetaLabel
@onready var _p2_badge: Label = $P2Panel/BadgeLabel
@onready var _p2_placeholder: Panel = $P2Panel/StageArea/Placeholder

@onready var _hex_roster: Control = $HexRoster
@onready var _center_hub: Control = $CenterHub
@onready var _vs_badge: Label = $CenterHub/VsBadge
@onready var _tag_deck: GridContainer = $CenterHub/TagDeck
@onready var _btn_confirmar: BaseButton = $CenterHub/BtnConfirmar

@onready var _p1_prev: BaseButton = $NavStrip/P1Controls/P1PrevBtn
@onready var _p1_next: BaseButton = $NavStrip/P1Controls/P1NextBtn
@onready var _p2_prev: BaseButton = $NavStrip/P2Controls/P2PrevBtn
@onready var _p2_next: BaseButton = $NavStrip/P2Controls/P2NextBtn
@onready var _p2_tag: Label = $NavStrip/P2Controls/P2Tag
@onready var _roster_count: Label = $NavStrip/RosterCountLabel
@onready var _hint_label: Label = $BottomHintBar/HintLabel


func _ready() -> void:
	var empty_img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	empty_img.fill(Color(0, 0, 0, 0))
	_empty_tex = ImageTexture.create_from_image(empty_img)

	_focus_sb = StyleBoxFlat.new()
	_focus_sb.bg_color = Color(1.0, 0.88, 0.40, 0.10)
	_focus_sb.border_color = GOLD
	_focus_sb.set_border_width_all(3)
	_focus_sb.set_corner_radius_all(18)

	_build_cached_styles()
	_apply_cyber_buttons()
	_p1_bars = _build_stat_bars(_p1_stats_row, CYAN)
	_p2_bars = _build_stat_bars(_p2_stats_row, CRIMSON)
	_fx_canvas.draw.connect(_draw_fx)

	for btn in [_btn_volver, _btn_confirmar, _p1_prev, _p1_next, _p2_prev, _p2_next, _mode_btn, _cpu_diff_btn]:
		btn.focus_mode = Control.FOCUS_NONE
		btn.set_meta("base_scale", btn.scale)

	_wire_cyber_btn(_btn_volver, func() -> void:
		SceneTransition.change_scene("res://scenes/main_menu.tscn"))
	_wire_cyber_btn(_btn_confirmar, _confirm_match, 1.06)
	_wire_cyber_btn(_p1_prev, func() -> void: _shift_player(1, -1), 1.08)
	_wire_cyber_btn(_p1_next, func() -> void: _shift_player(1, 1), 1.08)
	_wire_cyber_btn(_p2_prev, func() -> void: _shift_player(2, -1), 1.08)
	_wire_cyber_btn(_p2_next, func() -> void: _shift_player(2, 1), 1.08)
	_wire_cyber_btn(_mode_btn, func() -> void:
		_cycle_versus_mode())
	if not GameState.tag_mode:
		GameState.coop_mode = false
	if not GameState.can_play_local_2p():
		GameState.vs_cpu = true
		GameState.coop_mode = false
	_wire_cyber_btn(_cpu_diff_btn, func() -> void:
		GameState.cpu_level = (GameState.cpu_level % 4) + 1
		_refresh())

	_roster = Roster.get_all()
	_p1_idx = _find_idx(GameState.p1_id, 0)
	if not GameState.input_schemes_changed.is_connected(_refresh):
		GameState.input_schemes_changed.connect(_refresh)
	_p2_idx = _find_idx(GameState.p2_id, mini(1, maxi(0, _roster.size() - 1)))
	_p1_partner_idx = _find_idx(GameState.p1_partner_id, mini(2, maxi(0, _roster.size() - 1)))
	_p2_partner_idx = _find_idx(GameState.p2_partner_id, mini(3, maxi(0, _roster.size() - 1)))

	_p1_panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			Sfx.play("ui_click")
			_unlock_player(1))
	_p2_panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			Sfx.play("ui_click")
			_unlock_player(2))

	_populate_hex_roster()
	_build_tag_slot_buttons()

	if not _roster.is_empty():
		_apply_player(1, _p1_idx, false)
		_apply_player(2, _p2_idx, false)
		for i in _roster.size():
			var pdir: String = _get_preview_sprite_dir(_roster[i])
			if not pdir.is_empty() and not SpriteRig.has_preview_cache(pdir):
				if i == _p1_idx or i == _p2_idx:
					SpriteRig.request_preview_threaded(pdir)
				else:
					_prewarm_queue.append(pdir)

	_refresh()
	_play_intro_entrance()


func _is_p1_locked() -> bool:
	return _p1_locked_slots[0] and (not GameState.tag_mode or _p1_locked_slots[1])


func _is_p2_locked() -> bool:
	return _p2_locked_slots[0] and (not GameState.tag_mode or _p2_locked_slots[1])


func _all_locked() -> bool:
	return _is_p1_locked() and _is_p2_locked()


func _unlock_player(player: int) -> void:
	_nav_zone = NavZone.HEX
	if player == 1:
		_p1_locked_slots[0] = false
		if GameState.tag_mode:
			_p1_locked_slots[1] = false
		_p1_edit_slot = 0
		_p1_on_random = false
		_apply_player(1, _p1_idx)
	else:
		_p2_locked_slots[0] = false
		if GameState.tag_mode:
			_p2_locked_slots[1] = false
		_p2_edit_slot = 0
		_p2_on_random = false
		_apply_player(2, _p2_idx)
	_refresh()


func _get_preview_sprite_dir(c: CharacterData) -> String:
	if c == null or c.sprite_dir.is_empty():
		return ""
	var dom_dir := "%s_domain" % c.sprite_dir
	var probe := "res://assets/characters/%s/idle/idle_00.png" % dom_dir
	if ResourceLoader.exists(probe):
		return dom_dir
	return c.sprite_dir


func _build_cached_styles() -> void:
	var make_flat := func(bg: Color, border: Color, bw: int = 2, bb: int = 3, r: int = 10) -> StyleBoxFlat:
		var s := StyleBoxFlat.new()
		s.bg_color = bg
		s.border_color = border
		s.set_border_width_all(bw)
		s.border_width_bottom = bb
		s.set_corner_radius_all(r)
		return s

	if ResourceLoader.exists("res://assets/ui/btn_pill_blue.png"):
		var pill_tex := load("res://assets/ui/btn_pill_blue.png") as Texture2D
		var make_pill := func(tint: Color) -> StyleBoxTexture:
			var st := StyleBoxTexture.new()
			st.texture = pill_tex
			st.modulate_color = tint
			st.texture_margin_left = 38.0
			st.texture_margin_right = 38.0
			st.texture_margin_top = 16.0
			st.texture_margin_bottom = 16.0
			st.content_margin_left = 14.0
			st.content_margin_right = 14.0
			return st
		_btn_styles["normal"] = make_pill.call(Color(1.0, 1.0, 1.0, 1.0))
		_btn_styles["hover"] = make_pill.call(Color(1.16, 1.16, 1.22, 1.0))
		_btn_styles["pressed"] = make_pill.call(Color(0.86, 0.88, 0.96, 1.0))
	else:
		_btn_styles["normal"] = make_flat.call(Color(0.067, 0.106, 0.216, 0.92), Color(0, 0.898, 1, 0.52), 2, 3, 10)
		_btn_styles["hover"] = make_flat.call(Color(0.105, 0.17, 0.33, 0.98), Color(0, 0.94, 1, 0.95), 2, 3, 10)
		_btn_styles["pressed"] = make_flat.call(Color(0.04, 0.065, 0.14, 0.98), GOLD, 2, 2, 10)

	for state_name: String in ["p1_act", "p1_idle", "p1_lock", "p2_act", "p2_idle", "p2_lock"]:
		var is_p1: bool = state_name.begins_with("p1")
		var active: bool = state_name.ends_with("act")
		var locked: bool = state_name.ends_with("lock")
		var border := (P1_LOCKED if is_p1 else P2_LOCKED) if locked else (GOLD if active else (CYAN if is_p1 else CRIMSON))
		var bg := (Color(0.04, 0.18, 0.14, 0.86) if is_p1 else Color(0.20, 0.11, 0.04, 0.86)) if locked else (Color(0.11, 0.16, 0.30, 0.78) if active else Color(0.045, 0.065, 0.14, 0.62))
		var st: StyleBoxFlat = make_flat.call(bg, Color(border, 0.96 if (active or locked) else 0.55), 2, 4 if (active or locked) else 3, 10)
		var st_h: StyleBoxFlat = st.duplicate()
		st_h.bg_color = bg.lightened(0.08)
		st_h.border_color = border
		_tag_styles[state_name] = {"normal": st, "hover": st_h}


func _apply_cyber_buttons() -> void:
	for btn in [_btn_volver, _p1_prev, _p1_next, _p2_prev, _p2_next, _mode_btn, _cpu_diff_btn]:
		if btn is Button:
			btn.add_theme_stylebox_override("normal", _btn_styles["normal"])
			btn.add_theme_stylebox_override("hover", _btn_styles["hover"])
			btn.add_theme_stylebox_override("pressed", _btn_styles["pressed"])


func _populate_hex_roster() -> void:
	var count := _roster.size()
	for i in mini(count, HEX_POSITIONS.size()):
		var hex_btn := _create_hex_fighter_button(_roster[i], i, HEX_POSITIONS[i])
		_hex_roster.add_child(hex_btn)
		_cards.append(hex_btn)

	_center_hex_btn = _create_center_emblem_hex(HEX_CENTER_POS)
	_hex_roster.add_child(_center_hex_btn)

	var total_slots := HEX_POSITIONS.size()
	var locked := maxi(0, total_slots - count)
	_roster_count.text = "PLANTEL ACTIVO · %d LUCHADORES · %d PRÓXIMAMENTE" % [count, locked] if locked > 0 else "PLANTEL COMPLETO · %d LUCHADORES" % count


func _create_hex_fighter_button(c: CharacterData, idx: int, center_pos: Vector2) -> Button:
	var b := Button.new()
	var sz := Vector2(HEX_W, HEX_H)
	b.position = center_pos - sz * 0.5
	b.size = sz
	b.custom_minimum_size = sz
	b.pivot_offset = sz * 0.5
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = false
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var empty_sb := StyleBoxEmpty.new()
	b.add_theme_stylebox_override("normal", empty_sb)
	b.add_theme_stylebox_override("hover", empty_sb)
	b.add_theme_stylebox_override("pressed", empty_sb)
	b.add_theme_stylebox_override("focus", empty_sb)

	var mat := ShaderMaterial.new()
	mat.shader = HEX_SHADER
	mat.set_shader_parameter("bg_color", HEX_BG_IDLE)
	mat.set_shader_parameter("accent_color", c.accent)
	mat.set_shader_parameter("border_color", HEX_UNSEL)
	mat.set_shader_parameter("border_width", 0.085)
	mat.set_shader_parameter("uv_zoom", 0.56)
	mat.set_shader_parameter("uv_offset", Vector2(0.22, 0.05))
	mat.set_shader_parameter("glow_strength", 0.22)
	_hex_materials.append(mat)

	var port_tex := SpriteRig.get_portrait_texture(c.sprite_dir)
	var tr := TextureRect.new()
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.texture = port_tex if port_tex != null else _empty_tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.material = mat
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tr)

	var tag := Label.new()
	tag.text = ""
	tag.position = Vector2(10.0, 11.0)
	tag.size = Vector2(HEX_W - 20.0, 18.0)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
	tag.add_theme_constant_override("outline_size", 4)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tag)
	_card_tags.append(tag)

	var name_bg := ColorRect.new()
	name_bg.position = Vector2(14.0, HEX_H - 30.0)
	name_bg.size = Vector2(HEX_W - 28.0, 16.0)
	name_bg.color = Color(0.03, 0.04, 0.09, 0.78)
	name_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(name_bg)

	var nm := Label.new()
	nm.text = c.display_name.to_upper()
	nm.position = Vector2(8.0, HEX_H - 31.0)
	nm.size = Vector2(HEX_W - 16.0, 18.0)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.add_theme_font_size_override("font_size", 10)
	nm.add_theme_color_override("font_color", Color.WHITE)
	nm.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
	nm.add_theme_constant_override("outline_size", 3)
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(nm)

	b.mouse_entered.connect(func() -> void:
		Sfx.play("ui_hover", -4.0)
		b.z_index = 4
		_tween_scale(b, Vector2(1.10, 1.10)))
	b.mouse_exited.connect(func() -> void:
		var active_card := i_selected(idx)
		b.z_index = 2 if active_card else 0
		_tween_scale(b, Vector2(1.06, 1.06) if active_card else Vector2.ONE))
	b.button_down.connect(func() -> void: _tween_scale(b, Vector2(0.96, 0.96), 0.07))
	b.button_up.connect(func() -> void:
		_tween_scale(b, Vector2(1.10, 1.10) if b.is_hovered() else Vector2.ONE))
	b.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_pick(idx))
	b.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
			Sfx.play("ui_click")
			_pick_for_player(2, idx))
	return b


func _create_center_emblem_hex(center_pos: Vector2) -> Button:
	var b := Button.new()
	var sz := Vector2(156.0, 30.0)
	b.position = center_pos - sz * 0.5
	b.size = sz
	b.custom_minimum_size = sz
	b.pivot_offset = sz * 0.5
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var mk_sb := func(bg: Color, border: Color, bw: int) -> StyleBoxFlat:
		var st := StyleBoxFlat.new()
		st.bg_color = bg
		st.border_color = border
		st.set_border_width_all(bw)
		st.set_corner_radius_all(12)
		st.shadow_color = Color(0, 0, 0, 0.5)
		st.shadow_size = 4
		return st

	b.add_theme_stylebox_override("normal", mk_sb.call(Color(0.16, 0.08, 0.07, 0.96), GOLD, 2))
	b.add_theme_stylebox_override("hover", mk_sb.call(Color(0.24, 0.12, 0.09, 0.99), Color(1, 0.92, 0.60, 1), 2))
	b.add_theme_stylebox_override("pressed", mk_sb.call(Color(0.10, 0.05, 0.05, 1.0), CYAN, 2))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var hb := HBoxContainer.new()
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(hb)

	var lbl_vs := Label.new()
	lbl_vs.text = "⚔ VS ·"
	lbl_vs.add_theme_font_size_override("font_size", 12)
	lbl_vs.add_theme_color_override("font_color", GOLD)
	lbl_vs.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.02, 1.0))
	lbl_vs.add_theme_constant_override("outline_size", 3)
	lbl_vs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(lbl_vs)

	var lbl_rnd := Label.new()
	lbl_rnd.text = "? AZAR"
	lbl_rnd.add_theme_font_size_override("font_size", 12)
	lbl_rnd.add_theme_color_override("font_color", Color(1, 0.94, 0.78, 1))
	lbl_rnd.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.02, 1.0))
	lbl_rnd.add_theme_constant_override("outline_size", 3)
	lbl_rnd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(lbl_rnd)

	b.mouse_entered.connect(func() -> void:
		Sfx.play("ui_hover", -4.0)
		_tween_scale(b, Vector2(1.08, 1.08)))
	b.mouse_exited.connect(func() -> void:
		_tween_scale(b, Vector2.ONE))
	b.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_randomize_selection())
	return b


func _build_stat_bars(container: HBoxContainer, accent: Color) -> Dictionary:
	var result := {}
	for stat_key: String in ["VIDA", "VEL", "PODER"]:
		var col := VBoxContainer.new()
		col.custom_minimum_size = Vector2(94, 28)
		col.add_theme_constant_override("separation", 2)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		container.add_child(col)

		var top := HBoxContainer.new()
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(top)

		var lbl := Label.new()
		lbl.text = stat_key
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.add_theme_color_override("font_color", Color("94a3b8"))
		lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.1, 0.95))
		lbl.add_theme_constant_override("outline_size", 3)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(lbl)

		var val_lbl := Label.new()
		val_lbl.text = "80"
		val_lbl.add_theme_font_size_override("font_size", 10)
		val_lbl.add_theme_color_override("font_color", Color.WHITE)
		val_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.1, 0.95))
		val_lbl.add_theme_constant_override("outline_size", 3)
		val_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(val_lbl)

		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(94, 7)
		bar.show_percentage = false
		bar.min_value = 0.0
		bar.max_value = 100.0
		bar.value = 75.0
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bg_s := StyleBoxFlat.new()
		bg_s.bg_color = Color(0.06, 0.09, 0.18, 0.95)
		bg_s.set_corner_radius_all(3)
		var fill_s := StyleBoxFlat.new()
		fill_s.bg_color = accent
		fill_s.set_corner_radius_all(3)
		bar.add_theme_stylebox_override("background", bg_s)
		bar.add_theme_stylebox_override("fill", fill_s)
		col.add_child(bar)

		result[stat_key] = {"bar": bar, "label": val_lbl, "fill": fill_s}
	return result


func _build_tag_slot_buttons() -> void:
	if not GameState.tag_mode:
		_tag_deck.visible = false
		_vs_badge.visible = false
		_btn_confirmar.offset_left = 188.0
		_btn_confirmar.offset_right = 368.0
		_btn_confirmar.offset_top = 80.0
		_btn_confirmar.offset_bottom = 156.0
		_btn_confirmar.pivot_offset = Vector2(90.0, 38.0)
		return
	_vs_badge.visible = false
	_tag_deck.visible = true
	_btn_confirmar.offset_left = 192.0
	_btn_confirmar.offset_right = 364.0
	_btn_confirmar.offset_top = 114.0
	_btn_confirmar.offset_bottom = 186.0
	_btn_confirmar.pivot_offset = Vector2(86.0, 36.0)

	var specs := [
		[1, 0, "J1 · 1° TITULAR"],
		[2, 0, "J2 · 1° TITULAR"],
		[1, 1, "J1 · 2° RELEVO"],
		[2, 1, "J2 · 2° RELEVO"],
	]
	for si in specs.size():
		var sp: Array = specs[si]
		var owner_p: int = sp[0]
		var target_st: int = sp[1]
		var role_txt: String = sp[2]
		var b := Button.new()
		b.custom_minimum_size = Vector2(128.0, 88.0)
		b.pivot_offset = Vector2(64.0, 44.0)
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.mouse_entered.connect(func() -> void:
			Sfx.play("ui_hover", -4.0)
			_tween_scale(b, Vector2(1.05, 1.05)))
		b.mouse_exited.connect(func() -> void:
			_tween_scale(b, Vector2.ONE))
		b.button_down.connect(func() -> void: _tween_scale(b, Vector2(0.95, 0.95), 0.08))
		b.button_up.connect(func() -> void:
			_tween_scale(b, Vector2(1.05, 1.05) if b.is_hovered() else Vector2.ONE))
		b.pressed.connect(func() -> void:
			Sfx.play("ui_click")
			_tag_slot_cursor = si
			_edit_tag_slot(owner_p, target_st))

		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.offset_left = 6
		vb.offset_right = -6
		vb.offset_top = 5
		vb.offset_bottom = -5
		vb.add_theme_constant_override("separation", 2)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(vb)

		var role_lbl := Label.new()
		role_lbl.text = role_txt
		role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		role_lbl.add_theme_font_size_override("font_size", 9)
		role_lbl.add_theme_color_override("font_color", CYAN if owner_p == 1 else CRIMSON)
		role_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(role_lbl)

		var tr := TextureRect.new()
		tr.custom_minimum_size = Vector2(38, 38)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(tr)

		var nm := Label.new()
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.clip_text = true
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nm.add_theme_font_size_override("font_size", 11)
		nm.add_theme_color_override("font_color", Color.WHITE)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(nm)

		_tag_deck.add_child(b)
		b.set_meta("owner_p", owner_p)
		b.set_meta("target_st", target_st)
		_slot_btns.append(b)
		_slot_thumbs.append(tr)
		_slot_names.append(nm)


func _edit_tag_slot(owner_p: int, slot_idx: int) -> void:
	if owner_p == 1:
		_p1_locked_slots[slot_idx] = false
		_p1_edit_slot = slot_idx
		_p1_on_random = false
	else:
		_p2_locked_slots[slot_idx] = false
		_p2_edit_slot = slot_idx
		_p2_on_random = false
	_nav_zone = NavZone.HEX
	_apply_player(owner_p, _get_player_cursor(owner_p))
	_refresh()


func _process(delta: float) -> void:
	_fx_time += delta
	_fx_canvas.queue_redraw()

	if not _p1_preview_dir.is_empty():
		var f1 := SpriteRig.poll_preview_frames(_p1_preview_dir)
		if f1 != null:
			_attach_animated_rig(1, f1)
			_p1_preview_dir = ""
	if not _p2_preview_dir.is_empty():
		var f2 := SpriteRig.poll_preview_frames(_p2_preview_dir)
		if f2 != null:
			_attach_animated_rig(2, f2)
			_p2_preview_dir = ""
	if not _prewarm_queue.is_empty():
		var dir: String = _prewarm_queue.pop_front()
		SpriteRig.request_preview_threaded(dir)

	if _stage_overlay != null and _stage_overlay.visible and not _stage_animating:
		_stage_timer = maxf(0.0, _stage_timer - delta)
		if _stage_timer_lbl != null:
			_stage_timer_lbl.text = "%ds" % maxi(0, ceili(_stage_timer))
			_stage_timer_lbl.add_theme_color_override("font_color", Color("ff4d4d") if _stage_timer <= 5.0 else Color("ffd166"))
		if _stage_timer <= 0.0:
			_stage_idx = 0
			_launch_selected_stage()


func _draw_fx() -> void:
	var w := size.x
	var h := size.y
	var scan_col := Color(0, 0.9, 1, 0.022)
	for sy in range(68, int(h), 12):
		_fx_canvas.draw_line(Vector2(0, sy), Vector2(w, sy), scan_col, 1.0)

	_draw_hero_backdrop(Vector2(176.0, 270.0), P1_LOCKED if _is_p1_locked() else _p1_accent, 1.0)
	_draw_hero_backdrop(Vector2(1104.0, 270.0), P2_LOCKED if _is_p2_locked() else _p2_accent, -1.0)

	_draw_chain(Vector2(454.0, 62.0), Vector2(476.0, 78.0))
	_draw_chain(Vector2(826.0, 62.0), Vector2(804.0, 78.0))
	_draw_chain(Vector2(524.0, 62.0), Vector2(538.0, 78.0))
	_draw_chain(Vector2(756.0, 62.0), Vector2(742.0, 78.0))

	var crest := PackedVector2Array([
		Vector2(468.0, 76.0), Vector2(812.0, 76.0),
		Vector2(886.0, 210.0),
		Vector2(812.0, 344.0),
		Vector2(726.0, 368.0), Vector2(554.0, 368.0),
		Vector2(468.0, 344.0),
		Vector2(394.0, 210.0),
	])
	_fx_canvas.draw_colored_polygon(crest, Color(0.035, 0.045, 0.095, 0.86))
	var crest_loop := crest.duplicate()
	crest_loop.append(crest[0])
	_fx_canvas.draw_polyline(crest_loop, Color(GOLD, 0.55), 3.0)
	_fx_canvas.draw_polyline(crest_loop, Color(CYAN, 0.25), 1.5)

	var oval_y := 524.0 if GameState.tag_mode else 492.0
	_draw_crest_medallion(Vector2(640.0, oval_y))

	_draw_pedestal_halo(Vector2(176.0, 420.0), P1_LOCKED if _is_p1_locked() else _p1_accent, not _is_p1_locked())
	_draw_pedestal_halo(Vector2(1104.0, 420.0), P2_LOCKED if _is_p2_locked() else _p2_accent, not _is_p2_locked() and (_is_p1_locked() or not GameState.vs_cpu))

	_draw_nameplate_slash(Vector2(176.0, 469.0), P1_LOCKED if _is_p1_locked() else _p1_accent, 1.0)
	_draw_nameplate_slash(Vector2(1104.0, 469.0), P2_LOCKED if _is_p2_locked() else _p2_accent, -1.0)

	# Brillo sutil según la zona de navegación actual
	if _nav_zone == NavZone.HEX:
		if not _is_p1_locked():
			if _p1_on_random and _center_hex_btn != null:
				_focus_sb.set_corner_radius_all(12)
				_focus_sb.border_color = GOLD
				_focus_sb.bg_color = Color(1.0, 0.82, 0.20, 0.14)
				_fx_canvas.draw_style_box(_focus_sb, _center_hex_btn.get_global_rect().grow(4.0))
			else:
				var pos1 := HEX_POSITIONS[_get_player_cursor(1)] if _get_player_cursor(1) < HEX_POSITIONS.size() else HEX_POSITIONS[0]
				_draw_hex_glow(_hex_roster.position + pos1, CYAN)
		if not _is_p2_locked() and (not GameState.vs_cpu or _is_p1_locked()):
			if _p2_on_random and _center_hex_btn != null:
				_focus_sb.set_corner_radius_all(12)
				_focus_sb.border_color = GOLD
				_focus_sb.bg_color = Color(1.0, 0.82, 0.20, 0.14)
				_fx_canvas.draw_style_box(_focus_sb, _center_hex_btn.get_global_rect().grow(4.0))
			else:
				var pos2 := HEX_POSITIONS[_get_player_cursor(2)] if _get_player_cursor(2) < HEX_POSITIONS.size() else HEX_POSITIONS[0]
				_draw_hex_glow(_hex_roster.position + pos2, CRIMSON)
	elif _nav_zone == NavZone.TAG_SLOTS and _tag_slot_cursor >= 0 and _tag_slot_cursor < _slot_btns.size():
		var pulse := 0.5 + 0.5 * sin(_fx_time * 5.2)
		_focus_sb.set_corner_radius_all(12)
		_focus_sb.border_color = Color(1.0, 0.88, 0.42, 0.72 + 0.28 * pulse)
		_focus_sb.bg_color = Color(0.0, 0.90, 1.0, 0.08 + 0.08 * pulse)
		_fx_canvas.draw_style_box(_focus_sb, _slot_btns[_tag_slot_cursor].get_global_rect().grow(4.0))
	elif _nav_zone == NavZone.FIGHT_BTN:
		var pulse := 0.5 + 0.5 * sin(_fx_time * 5.6)
		_focus_sb.set_corner_radius_all(34)
		_focus_sb.border_color = Color(1.0, 0.92, 0.48, 0.75 + 0.25 * pulse)
		_focus_sb.bg_color = Color(1.0, 0.82, 0.20, 0.10 + 0.09 * pulse)
		_fx_canvas.draw_style_box(_focus_sb, _btn_confirmar.get_global_rect().grow(5.0))


func _draw_hex_glow(center: Vector2, col: Color) -> void:
	var pulse := 0.5 + 0.5 * sin(_fx_time * 5.2)
	for pass_i in 2:
		var r_v := (53.0 + float(pass_i) * 4.5) + pulse * 2.2
		var r_h := r_v * 0.8660254
		var pts := PackedVector2Array([
			center + Vector2(0.0, -r_v),
			center + Vector2(r_h, -r_v * 0.5),
			center + Vector2(r_h, r_v * 0.5),
			center + Vector2(0.0, r_v),
			center + Vector2(-r_h, r_v * 0.5),
			center + Vector2(-r_h, -r_v * 0.5),
			center + Vector2(0.0, -r_v),
		])
		var a := (0.65 - float(pass_i) * 0.32) * (0.65 + 0.35 * pulse)
		_fx_canvas.draw_polyline(pts, Color(col.lerp(GOLD, 0.35), a), 3.0 if pass_i == 0 else 5.0)


func _draw_hero_backdrop(center: Vector2, accent: Color, dir_sign: float) -> void:
	for i in 3:
		var r := 155.0 - float(i) * 32.0
		_fx_canvas.draw_circle(center, r, Color(accent, 0.055 + float(i) * 0.025))
	var dx := 70.0 * dir_sign
	var beam1 := PackedVector2Array([
		Vector2(center.x - 165.0, 68.0),
		Vector2(center.x - 45.0, 68.0),
		Vector2(center.x + 115.0 + dx, 540.0),
		Vector2(center.x - 15.0 + dx, 540.0),
	])
	_fx_canvas.draw_colored_polygon(beam1, Color(accent, 0.07))


func _draw_chain(from_pt: Vector2, to_pt: Vector2) -> void:
	var links := 5
	for i in links:
		var t0 := float(i) / float(links)
		var t1 := float(i + 1) / float(links)
		var p0 := from_pt.lerp(to_pt, t0)
		var p1 := from_pt.lerp(to_pt, t1)
		_fx_canvas.draw_line(p0, p1, Color(0.28, 0.30, 0.36, 0.95), 7.0)
		_fx_canvas.draw_line(p0, p1, Color(0.68, 0.72, 0.80, 0.85), 2.5)
		_fx_canvas.draw_circle(p0.lerp(p1, 0.5), 4.0, Color(0.12, 0.14, 0.20, 0.95))


func _draw_crest_medallion(center: Vector2) -> void:
	var pulse := 0.85 + sin(_fx_time * 2.2) * 0.15
	_fx_canvas.draw_set_transform(center, 0.0, Vector2(1.0, 0.34))
	_fx_canvas.draw_circle(Vector2.ZERO, 218.0, Color(0.05, 0.07, 0.14, 0.78))
	_fx_canvas.draw_circle(Vector2.ZERO, 196.0, Color(GOLD, 0.09 * pulse))
	_fx_canvas.draw_arc(Vector2.ZERO, 218.0, 0.0, TAU, 56, Color(GOLD, 0.55 * pulse), 3.0)
	_fx_canvas.draw_arc(Vector2.ZERO, 200.0, _fx_time * 0.35, _fx_time * 0.35 + PI * 1.4, 40, Color(CYAN, 0.42), 2.0)
	_fx_canvas.draw_arc(Vector2.ZERO, 178.0, -_fx_time * 0.4, -_fx_time * 0.4 + PI * 1.2, 36, Color(CRIMSON, 0.35), 2.0)
	_fx_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_nameplate_slash(center: Vector2, accent: Color, skew_sign: float) -> void:
	var skew := 18.0 * skew_sign
	var poly := PackedVector2Array([
		center + Vector2(-162.0 + skew, -24.0),
		center + Vector2(162.0 + skew, -24.0),
		center + Vector2(162.0 - skew, 24.0),
		center + Vector2(-162.0 - skew, 24.0),
	])
	_fx_canvas.draw_colored_polygon(poly, Color(0.025, 0.035, 0.08, 0.92))
	var loop := poly.duplicate()
	loop.append(poly[0])
	_fx_canvas.draw_polyline(loop, Color(accent, 0.92), 2.5)
	_fx_canvas.draw_line(
		center + Vector2(-156.0 - skew * 0.7, 20.0),
		center + Vector2(156.0 - skew * 0.7, 20.0),
		Color(GOLD, 0.55),
		1.5
	)


func _draw_pedestal_halo(center: Vector2, accent: Color, active: bool) -> void:
	var pulse := 0.85 + sin(_fx_time * 3.0) * 0.15
	var alpha := (0.55 if active else 0.36) * pulse
	_fx_canvas.draw_set_transform(center, 0.0, Vector2(1.0, 0.24))
	_fx_canvas.draw_circle(Vector2.ZERO, 128.0, Color(accent, alpha * 0.32))
	_fx_canvas.draw_arc(Vector2.ZERO, 118.0, 0.0, TAU, 40, Color(accent, alpha), 3.0)
	_fx_canvas.draw_arc(Vector2.ZERO, 140.0, _fx_time, _fx_time + PI * 1.35, 32, Color(GOLD if active else accent, alpha * 0.75), 2.0)
	_fx_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _cycle_versus_mode() -> void:
	if not GameState.can_play_local_2p():
		GameState.vs_cpu = true
		GameState.coop_mode = false
		_refresh()
		return
	if GameState.tag_mode and GameState.coop_mode:
		GameState.vs_cpu = true
		_refresh()
		return
	GameState.coop_mode = false
	GameState.vs_cpu = not GameState.vs_cpu
	if GameState.tag_mode:
		_p1_locked_slots = [false, false]
		_p2_locked_slots = [false, false]
		_p1_edit_slot = 0
		_p2_edit_slot = 0
	_refresh()


func _resolve_move_target(from_p1_input: bool) -> int:
	if GameState.tag_mode and GameState.coop_mode:
		if not from_p1_input and not _p1_locked_slots[1]:
			_p1_edit_slot = 1
			return 1
		if not _is_p1_locked():
			return 1
		if not _is_p2_locked():
			return 2
		return 0
	if GameState.vs_cpu:
		if not _is_p1_locked():
			return 1
		if not _is_p2_locked():
			return 2
		return 0
	if from_p1_input:
		return 1 if not _is_p1_locked() else 0
	return 2 if not _is_p2_locked() else 0


func _unhandled_input(event: InputEvent) -> void:
	if _stage_overlay != null and _stage_overlay.visible:
		_handle_stage_overlay_input(event)
		return
	if _roster.is_empty():
		return
	var dir_inputs := [
		["p1_left", true, -1, 0],
		["p1_right", true, 1, 0],
		["p1_up", true, 0, -1],
		["p1_down", true, 0, 1],
		["p2_left", false, -1, 0],
		["p2_right", false, 1, 0],
		["p2_up", false, 0, -1],
		["p2_down", false, 0, 1],
	]
	for item in dir_inputs:
		if event.is_action_pressed(item[0]):
			_handle_zone_move(bool(item[1]), int(item[2]), int(item[3]))
			get_viewport().set_input_as_handled()
			return
	var ui_dirs := [
		["ui_left", -1, 0],
		["ui_right", 1, 0],
		["ui_up", 0, -1],
		["ui_down", 0, 1],
	]
	for uitem in ui_dirs:
		if event.is_action_pressed(uitem[0]):
			_handle_zone_move(true, int(uitem[1]), int(uitem[2]))
			get_viewport().set_input_as_handled()
			return

	if event is InputEventKey and event.pressed and not event.echo:
		var jc := GameState.get_joypad_count()
		if event.is_action_pressed("p1_light") and GameState.get_player_input_scheme(1) != "gamepad":
			get_viewport().set_input_as_handled()
			_handle_zone_accept(0, true)
			return
		elif event.is_action_pressed("p2_light") and (not GameState.vs_cpu or (GameState.tag_mode and GameState.coop_mode)) and GameState.get_player_input_scheme(2) != "gamepad":
			get_viewport().set_input_as_handled()
			_handle_zone_accept(1, true)
			return
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			_confirm_match()
		elif event.keycode == KEY_SPACE:
			get_viewport().set_input_as_handled()
			var space_dev := 1 if (jc == 1 and (not GameState.vs_cpu or (GameState.tag_mode and GameState.coop_mode))) else 0
			_handle_zone_accept(space_dev, true)
		elif event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			SceneTransition.change_scene("res://scenes/main_menu.tscn")
		elif event.keycode == KEY_TAB or (event.keycode == KEY_R and not (jc == 1 and not GameState.vs_cpu)):
			get_viewport().set_input_as_handled()
			Sfx.play("ui_click")
			_randomize_selection()
	elif event is InputEventJoypadButton and event.pressed:
		var jp_dev := GameState.get_joypad_player(event.device) - 1
		if event.button_index == JOY_BUTTON_A:
			get_viewport().set_input_as_handled()
			_handle_zone_accept(jp_dev, false)
		elif event.button_index == JOY_BUTTON_B:
			get_viewport().set_input_as_handled()
			Sfx.play("ui_click")
			_handle_zone_back(jp_dev)
		elif event.button_index == JOY_BUTTON_X:
			get_viewport().set_input_as_handled()
			Sfx.play("ui_click")
			_randomize_selection()
		elif event.button_index == JOY_BUTTON_Y:
			get_viewport().set_input_as_handled()
			Sfx.play("ui_click")
			_cycle_versus_mode()
		elif event.button_index == JOY_BUTTON_LEFT_SHOULDER and GameState.vs_cpu:
			get_viewport().set_input_as_handled()
			Sfx.play("ui_click")
			GameState.cpu_level = (GameState.cpu_level % 4) + 1
			_refresh()
		elif event.button_index == JOY_BUTTON_START:
			get_viewport().set_input_as_handled()
			_confirm_match()


func _get_top_bar_buttons() -> Array[BaseButton]:
	var out: Array[BaseButton] = []
	for btn: BaseButton in [_btn_volver, _mode_btn, _cpu_diff_btn]:
		if btn != null and btn.visible and not btn.disabled:
			out.append(btn)
	return out


func _handle_zone_move(from_p1: bool, dx: int, dy: int) -> void:
	if _nav_zone == NavZone.TOP_BAR:
		var top_btns := _get_top_bar_buttons()
		if dx != 0 and not top_btns.is_empty():
			_top_cursor = posmod(_top_cursor + dx, top_btns.size())
			Sfx.play("ui_hover", -4.0)
			_refresh()
		elif dy > 0:
			_nav_zone = NavZone.HEX
			_ensure_editable_for_hex()
			Sfx.play("ui_hover", -4.0)
			_refresh()
		return
	if _nav_zone == NavZone.TAG_SLOTS:
		if dx != 0:
			_tag_slot_cursor = posmod(_tag_slot_cursor + dx, maxi(1, _slot_btns.size()))
			Sfx.play("ui_hover", -4.0)
			_refresh()
		elif dy < 0:
			_nav_zone = NavZone.HEX
			_ensure_editable_for_hex()
			Sfx.play("ui_hover", -4.0)
			_refresh()
		elif dy > 0:
			_nav_zone = NavZone.FIGHT_BTN
			Sfx.play("ui_hover", -4.0)
			_refresh()
		return
	if _nav_zone == NavZone.FIGHT_BTN:
		if dy < 0:
			_nav_zone = NavZone.TAG_SLOTS if GameState.tag_mode else NavZone.HEX
			if _nav_zone == NavZone.HEX:
				_ensure_editable_for_hex()
			Sfx.play("ui_hover", -4.0)
			_refresh()
		return

	var target_p := _resolve_move_target(from_p1)
	if target_p > 0:
		_shift_player_2d(target_p, dx, dy)
	elif dy < 0:
		_nav_zone = NavZone.TOP_BAR
		var top_btns := _get_top_bar_buttons()
		if not top_btns.is_empty():
			_top_cursor = clampi(_top_cursor, 0, top_btns.size() - 1)
		Sfx.play("ui_hover", -4.0)
		_refresh()
	elif dy > 0:
		_nav_zone = NavZone.TAG_SLOTS if GameState.tag_mode else NavZone.FIGHT_BTN
		Sfx.play("ui_hover", -4.0)
		_refresh()


func _ensure_editable_for_hex() -> void:
	if not _all_locked():
		return
	if GameState.tag_mode:
		_p2_locked_slots[1] = false
		_p2_edit_slot = 1
	else:
		_p2_locked_slots[0] = false
		_p2_edit_slot = 0


func _handle_zone_accept(dev_id: int, _from_kb: bool) -> void:
	if _nav_zone == NavZone.TOP_BAR:
		var top_btns := _get_top_bar_buttons()
		if _top_cursor >= 0 and _top_cursor < top_btns.size():
			var tb := top_btns[_top_cursor]
			Sfx.play("ui_click")
			if tb == _btn_volver:
				SceneTransition.change_scene("res://scenes/main_menu.tscn")
			elif tb == _mode_btn:
				_cycle_versus_mode()
			elif tb == _cpu_diff_btn:
				GameState.cpu_level = (GameState.cpu_level % 4) + 1
				_refresh()
		return
	if _nav_zone == NavZone.FIGHT_BTN:
		Sfx.play("ui_click")
		_confirm_match()
		return
	if _nav_zone == NavZone.TAG_SLOTS and _tag_slot_cursor >= 0 and _tag_slot_cursor < _slot_btns.size():
		Sfx.play("ui_click")
		var sb := _slot_btns[_tag_slot_cursor]
		_edit_tag_slot(int(sb.get_meta("owner_p", 1)), int(sb.get_meta("target_st", 0)))
		return

	var owner_p := 1 if GameState.vs_cpu or dev_id == 0 else 2
	if GameState.tag_mode and GameState.coop_mode:
		if not _p1_locked_slots[1] and (dev_id != 0 or _p1_locked_slots[0]):
			_p1_edit_slot = 1
			owner_p = 1
		elif not _is_p1_locked():
			owner_p = 1
		elif not _is_p2_locked():
			owner_p = 2
		else:
			owner_p = 0
	elif GameState.vs_cpu:
		owner_p = 1 if not _is_p1_locked() else (2 if not _is_p2_locked() else 0)
	if owner_p == 0:
		_nav_zone = NavZone.FIGHT_BTN
		_refresh()
		return
	var on_rand := _p1_on_random if owner_p == 1 else _p2_on_random
	Sfx.play("ui_click")
	if on_rand:
		_randomize_selection()
	else:
		_confirm_player_pick(owner_p)


func _handle_zone_back(dev_id: int) -> void:
	if _nav_zone == NavZone.TOP_BAR:
		_nav_zone = NavZone.HEX
		_refresh()
		return
	if _nav_zone == NavZone.TAG_SLOTS:
		_nav_zone = NavZone.HEX
		_refresh()
		return
	if _nav_zone == NavZone.FIGHT_BTN:
		if GameState.tag_mode:
			_nav_zone = NavZone.TAG_SLOTS
			_refresh()
			return
		_p2_locked_slots[0] = false
		_p2_edit_slot = 0
		_nav_zone = NavZone.HEX
		_apply_player(2, _get_player_cursor(2))
		_refresh()
		return

	if GameState.vs_cpu:
		if GameState.tag_mode and _p2_locked_slots[1]:
			_edit_tag_slot(2, 1)
			return
		if _p2_locked_slots[0]:
			_edit_tag_slot(2, 0)
			return
		if GameState.tag_mode and _p1_locked_slots[1]:
			_edit_tag_slot(1, 1)
			return
		if _p1_locked_slots[0]:
			_edit_tag_slot(1, 0)
			return
		SceneTransition.change_scene("res://scenes/main_menu.tscn")
		return

	var owner_p := 1 if dev_id == 0 else 2
	if owner_p == 1:
		if GameState.tag_mode and _p1_locked_slots[1]:
			_edit_tag_slot(1, 1)
		elif _p1_locked_slots[0]:
			_edit_tag_slot(1, 0)
		else:
			SceneTransition.change_scene("res://scenes/main_menu.tscn")
	else:
		if GameState.tag_mode and _p2_locked_slots[1]:
			_edit_tag_slot(2, 1)
		elif _p2_locked_slots[0]:
			_edit_tag_slot(2, 0)
		else:
			SceneTransition.change_scene("res://scenes/main_menu.tscn")


func _confirm_player_pick(player: int) -> void:
	if player == 1:
		_p1_locked_slots[_p1_edit_slot] = true
		_p1_on_random = false
		if GameState.tag_mode:
			var other := 1 - _p1_edit_slot
			if not _p1_locked_slots[other]:
				_p1_edit_slot = other
				if other == 1 and _p1_partner_idx == _p1_idx:
					_p1_partner_idx = (_p1_idx + 1) % _roster.size()
				_apply_player(1, _get_player_cursor(1))
	else:
		_p2_locked_slots[_p2_edit_slot] = true
		_p2_on_random = false
		if GameState.tag_mode:
			var other := 1 - _p2_edit_slot
			if not _p2_locked_slots[other]:
				_p2_edit_slot = other
				if other == 1 and _p2_partner_idx == _p2_idx:
					_p2_partner_idx = (_p2_idx + 1) % _roster.size()
				_apply_player(2, _get_player_cursor(2))

	if _all_locked():
		_nav_zone = NavZone.FIGHT_BTN
	_refresh()


func _find_idx(id: String, fallback: int) -> int:
	for i in _roster.size():
		if _roster[i].id == id:
			return i
	return fallback


func _get_player_cursor(player: int) -> int:
	if GameState.tag_mode:
		if player == 1:
			return _p1_partner_idx if _p1_edit_slot == 1 else _p1_idx
		return _p2_partner_idx if _p2_edit_slot == 1 else _p2_idx
	return _p1_idx if player == 1 else _p2_idx


func _shift_player(player: int, delta: int) -> void:
	if _roster.is_empty():
		return
	if player == 1:
		_p1_locked_slots[_p1_edit_slot] = false
		_p1_on_random = false
	else:
		_p2_locked_slots[_p2_edit_slot] = false
		_p2_on_random = false
	_nav_zone = NavZone.HEX
	var cur := _get_player_cursor(player)
	_apply_index_to_player(player, posmod(cur + delta, _roster.size()))


func _hex_x_for_cell(cell_id: int) -> float:
	if cell_id < 0:
		return HEX_CENTER_POS.x
	if cell_id < HEX_POSITIONS.size():
		return HEX_POSITIONS[cell_id].x
	return HEX_CENTER_POS.x


func _nearest_cell_in_row(from_x: float, row_idx: int) -> int:
	var row_arr: Array = HEX_ROW_MAP[row_idx]
	var best_id: int = int(row_arr[0])
	var best_d := 99999.0
	for cid in row_arr:
		var cid_int := int(cid)
		if cid_int >= _roster.size():
			continue
		var d := absf(_hex_x_for_cell(cid_int) - from_x)
		if d < best_d:
			best_d = d
			best_id = cid_int
	return best_id


func _shift_player_2d(player: int, dx: int, dy: int) -> void:
	if _roster.is_empty():
		return
	var on_rand := _p1_on_random if player == 1 else _p2_on_random
	var cur := -1 if on_rand else _get_player_cursor(player)
	var row := 3 if cur == -1 else 0
	var col := 0
	if cur != -1:
		for r in HEX_ROW_MAP.size():
			var found_c: int = HEX_ROW_MAP[r].find(cur)
			if found_c >= 0:
				row = r
				col = found_c
				break
	if dx != 0:
		var row_arr: Array = HEX_ROW_MAP[row]
		var next_col := posmod(col + dx, row_arr.size())
		var target := int(row_arr[next_col])
		if target == -1:
			_set_on_random(player, true)
		else:
			_set_on_random(player, false)
			_apply_index_to_player(player, mini(target, _roster.size() - 1))
		return
	if dy != 0:
		if dy < 0 and row == 0:
			_set_on_random(player, false)
			_nav_zone = NavZone.TOP_BAR
			var top_btns := _get_top_bar_buttons()
			if not top_btns.is_empty():
				_top_cursor = clampi(_top_cursor, 0, top_btns.size() - 1)
			Sfx.play("ui_hover", -4.0)
			_refresh()
			return
		if dy > 0 and row == HEX_ROW_MAP.size() - 1:
			_set_on_random(player, false)
			_nav_zone = NavZone.TAG_SLOTS if GameState.tag_mode else NavZone.FIGHT_BTN
			Sfx.play("ui_hover", -4.0)
			_refresh()
			return
		var next_row := posmod(row + dy, HEX_ROW_MAP.size())
		var target := _nearest_cell_in_row(_hex_x_for_cell(cur), next_row)
		if target == -1:
			_set_on_random(player, true)
		else:
			_set_on_random(player, false)
			_apply_index_to_player(player, mini(target, _roster.size() - 1))


func _set_on_random(player: int, on_rand: bool) -> void:
	if player == 1:
		_p1_on_random = on_rand
	else:
		_p2_on_random = on_rand
	if on_rand:
		Sfx.play("ui_hover", -4.0)
		_refresh()


func _randomize_selection() -> void:
	if _roster.size() < 2:
		return
	_p1_on_random = false
	_p2_on_random = false
	_p1_locked_slots[0] = true
	_p1_locked_slots[1] = GameState.tag_mode
	_p2_locked_slots[0] = true
	_p2_locked_slots[1] = GameState.tag_mode
	_p1_edit_slot = 0
	_p2_edit_slot = 0
	_nav_zone = NavZone.FIGHT_BTN
	_p1_idx = randi() % _roster.size()
	_p2_idx = randi() % _roster.size()
	if _p2_idx == _p1_idx:
		_p2_idx = (_p1_idx + 1) % _roster.size()
	if GameState.tag_mode:
		_p1_partner_idx = (_p1_idx + 2) % _roster.size()
		_p2_partner_idx = (_p2_idx + 2) % _roster.size()
	_apply_player(1, _p1_idx)
	_apply_player(2, _p2_idx)
	_refresh()


func _apply_index_to_player(player: int, new_idx: int) -> void:
	Sfx.play("ui_hover", -3.0)
	if GameState.tag_mode:
		if player == 1:
			if _p1_edit_slot == 1:
				_p1_partner_idx = new_idx
			else:
				_p1_idx = new_idx
			_apply_player(1, new_idx)
		else:
			if _p2_edit_slot == 1:
				_p2_partner_idx = new_idx
			else:
				_p2_idx = new_idx
			_apply_player(2, new_idx)
		_refresh()
		return
	if player == 1:
		_p1_idx = new_idx
		_apply_player(1, _p1_idx)
	else:
		_p2_idx = new_idx
		_apply_player(2, _p2_idx)
	_refresh()


func _apply_player(player: int, idx: int, animate: bool = true) -> void:
	var c: CharacterData = _roster[idx]
	if player == 1:
		GameState.p1_id = _roster[_p1_idx].id
		GameState.p1_partner_id = _roster[_p1_partner_idx].id
	else:
		GameState.p2_id = _roster[_p2_idx].id
		GameState.p2_partner_id = _roster[_p2_partner_idx].id
	_show_preview(player, c, animate)


var _stage_overlay: Control = null
var _stage_panel: PanelContainer = null
var _stage_zoom_card: PanelContainer = null
var _stage_timer: float = 15.0
var _stage_timer_lbl: Label = null
var _stage_name_lbl: Label = null
var _stage_preview_tex: TextureRect = null
var _stage_preview_box: PanelContainer = null
var _stage_cards: Array[Button] = []
var _stage_frame_styles: Array[StyleBoxFlat] = []
var _stage_preview_cache: Dictionary = {}
var _stage_idx: int = 0
var _stage_animating: bool = false


func _confirm_match() -> void:
	if not _roster.is_empty():
		GameState.p1_id = _roster[_p1_idx].id
		GameState.p2_id = _roster[_p2_idx].id
		GameState.p1_partner_id = _roster[_p1_partner_idx].id
		GameState.p2_partner_id = _roster[_p2_partner_idx].id
	_open_stage_select()


func _open_stage_select() -> void:
	if _stage_overlay == null:
		_build_stage_overlay()
	_stage_animating = false
	if _stage_panel != null:
		_stage_panel.modulate = Color.WHITE
	if is_instance_valid(_stage_zoom_card):
		_stage_zoom_card.queue_free()
		_stage_zoom_card = null
	_stage_timer = 15.0
	_stage_idx = 0
	for i in GameState.VERSUS_STAGES.size():
		if str(GameState.VERSUS_STAGES[i].get("layers", "")) == GameState.selected_stage_layers and not GameState.selected_stage_layers.is_empty():
			_stage_idx = i
			break
	_stage_overlay.visible = true
	_refresh_stage_overlay()
	var fo := get_viewport().gui_get_focus_owner()
	if fo != null:
		fo.release_focus()


func _close_stage_select() -> void:
	if _stage_animating:
		return
	if _stage_overlay != null:
		_stage_overlay.visible = false
	_refresh()


func _start_battle_background_preload(layers_dir: String) -> void:
	ResourceLoader.load_threaded_request("res://scenes/match.tscn")
	var ids: Array[String] = [GameState.p1_id, GameState.p2_id]
	if GameState.tag_mode:
		ids.append(GameState.p1_partner_id)
		ids.append(GameState.p2_partner_id)
	var seen_dirs: Dictionary = {}
	for id: String in ids:
		var cd: CharacterData = Roster.by_id(id)
		if cd != null and not cd.sprite_dir.is_empty():
			for dir: String in [cd.sprite_dir, cd.sprite_dir + "_domain"]:
				if not seen_dirs.has(dir):
					seen_dirs[dir] = true
					SpriteRig.request_threaded_dir(dir)
	if not layers_dir.is_empty():
		for base_name: String in ["sky", "mid", "floor", "fg"]:
			for ext: String in [".jpg", ".png"]:
				var lp: String = "%s/%s%s" % [layers_dir, base_name, ext]
				if ResourceLoader.exists(lp):
					ResourceLoader.load_threaded_request(lp)


func _launch_selected_stage() -> void:
	if _stage_animating:
		return
	_stage_animating = true
	var total_stages: int = GameState.VERSUS_STAGES.size()
	if total_stages <= 1:
		_stage_animating = false
		if _stage_overlay != null:
			_stage_overlay.visible = false
		SceneTransition.change_scene("res://scenes/match.tscn")
		return

	var is_random: bool = (_stage_idx == 0)
	var win_idx: int = randi_range(1, total_stages - 1) if is_random else clampi(_stage_idx, 1, total_stages - 1)
	var st_win: Dictionary = GameState.VERSUS_STAGES[win_idx]
	GameState.selected_stage_layers = str(st_win.get("layers", ""))

	if DisplayServer.get_name() == "headless":
		_start_battle_background_preload(GameState.selected_stage_layers)
		_stage_idx = win_idx
		_stage_animating = false
		if _stage_overlay != null:
			_stage_overlay.visible = false
		SceneTransition.change_scene("res://scenes/match.tscn")
		return

	if is_random:
		var steps: int = 14
		var cur_step_idx: int = randi_range(1, total_stages - 1)
		for s in steps:
			if not is_instance_valid(self) or _stage_overlay == null or not _stage_overlay.visible:
				_stage_animating = false
				return
			if s == steps - 1:
				cur_step_idx = win_idx
			else:
				var next_cand: int = 1 + ((cur_step_idx - 1 + randi_range(1, 3)) % (total_stages - 1))
				if next_cand == cur_step_idx or (s == steps - 2 and next_cand == win_idx):
					next_cand = 1 + (cur_step_idx % (total_stages - 1))
				cur_step_idx = next_cand
			_stage_idx = cur_step_idx
			_refresh_stage_overlay()
			if _stage_idx < _stage_cards.size():
				var c := _stage_cards[_stage_idx]
				c.pivot_offset = c.size * 0.5
				c.scale = Vector2(1.06, 1.06)
				_tween_scale(c, Vector2.ONE, 0.10)
			Sfx.play("ui_hover", -3.0)
			var t_frac: float = float(s) / float(maxi(1, steps - 1))
			var step_dur: float = lerpf(0.042, 0.145, t_frac * t_frac * t_frac)
			await get_tree().create_timer(step_dur).timeout
		if not is_instance_valid(self) or _stage_overlay == null:
			_stage_animating = false
			return
		await get_tree().create_timer(0.16).timeout
	else:
		_stage_idx = win_idx
		_refresh_stage_overlay()

	if not is_instance_valid(self) or _stage_overlay == null:
		_stage_animating = false
		return

	_start_battle_background_preload(GameState.selected_stage_layers)
	Sfx.play("round_start")
	await _play_stage_zoom_animation(win_idx, st_win)
	if not is_instance_valid(self):
		return
	if _stage_overlay != null:
		_stage_overlay.visible = false
	_stage_animating = false
	SceneTransition.change_scene("res://scenes/match.tscn")


func _play_stage_zoom_animation(win_idx: int, st_win: Dictionary) -> void:
	if _stage_overlay == null:
		return
	if is_instance_valid(_stage_zoom_card):
		_stage_zoom_card.queue_free()
		_stage_zoom_card = null

	var start_rect := Rect2(Vector2(440.0, 280.0), Vector2(400.0, 160.0))
	if win_idx >= 0 and win_idx < _stage_cards.size():
		var win_card := _stage_cards[win_idx]
		start_rect = Rect2(win_card.global_position - _stage_overlay.global_position, win_card.size)

	var acc := Color(str(st_win.get("accent", "#ffd166")))
	var zc := PanelContainer.new()
	zc.position = start_rect.position
	zc.size = start_rect.size
	zc.clip_contents = true
	zc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zc.z_index = 120
	var zst := StyleBoxFlat.new()
	zst.bg_color = Color(0.03, 0.02, 0.09, 1.0)
	zst.border_color = acc
	zst.set_border_width_all(4)
	zst.set_corner_radius_all(14)
	zc.add_theme_stylebox_override("panel", zst)

	var tex_rect := TextureRect.new()
	tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ppath := str(st_win.get("preview", ""))
	if not ppath.is_empty() and ResourceLoader.exists(ppath):
		tex_rect.texture = load(ppath) as Texture2D
	zc.add_child(tex_rect)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.02, 0.06, 0.28)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zc.add_child(shade)

	var lbl_box := VBoxContainer.new()
	lbl_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	lbl_box.alignment = BoxContainer.ALIGNMENT_CENTER
	lbl_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zc.add_child(lbl_box)

	var sub_lbl := Label.new()
	sub_lbl.text = "PRÓXIMO COMBATE"
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 18)
	sub_lbl.add_theme_color_override("font_color", Color("ffd166"))
	sub_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	sub_lbl.add_theme_constant_override("outline_size", 5)
	lbl_box.add_child(sub_lbl)

	var nm_lbl := Label.new()
	nm_lbl.text = str(st_win.get("name", "")).to_upper()
	nm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm_lbl.add_theme_font_size_override("font_size", 36)
	nm_lbl.add_theme_color_override("font_color", Color.WHITE)
	nm_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	nm_lbl.add_theme_constant_override("outline_size", 7)
	lbl_box.add_child(nm_lbl)

	_stage_overlay.add_child(zc)
	_stage_zoom_card = zc

	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if _stage_panel != null:
		tw.tween_property(_stage_panel, "modulate:a", 0.14, 0.42)
	tw.tween_property(zc, "position", Vector2(40.0, 24.0), 0.52)
	tw.tween_property(zc, "size", Vector2(1200.0, 672.0), 0.52)
	await tw.finished

	if not is_instance_valid(zc):
		return
	zc.pivot_offset = zc.size * 0.5
	var tw2 := create_tween()
	tw2.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw2.tween_property(zc, "scale", Vector2(1.04, 1.04), 0.18)
	await tw2.finished


func _build_stage_overlay() -> void:
	var ov := Control.new()
	ov.name = "StageSelectOverlay"
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.z_index = 100
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)
	_stage_overlay = ov

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.01, 0.06, 0.88)
	ov.add_child(bg)

	var panel := PanelContainer.new()
	panel.position = Vector2(90.0, 54.0)
	panel.size = Vector2(1100.0, 612.0)
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(0.06, 0.04, 0.14, 0.96)
	pst.border_color = Color("ffd166")
	pst.set_border_width_all(3)
	pst.set_corner_radius_all(18)
	pst.content_margin_left = 22
	pst.content_margin_right = 22
	pst.content_margin_top = 14
	pst.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", pst)
	ov.add_child(panel)
	_stage_panel = panel

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var title := Label.new()
	title.text = "ELIGE EL ESCENARIO"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("ffd166"))
	hdr.add_child(title)

	_stage_timer_lbl = Label.new()
	_stage_timer_lbl.text = "15s"
	_stage_timer_lbl.add_theme_font_size_override("font_size", 28)
	_stage_timer_lbl.add_theme_color_override("font_color", Color("ffd166"))
	hdr.add_child(_stage_timer_lbl)

	var prev_box := PanelContainer.new()
	prev_box.custom_minimum_size = Vector2(0.0, 146.0)
	var pbox_st := StyleBoxFlat.new()
	pbox_st.bg_color = Color(0.03, 0.02, 0.09, 1.0)
	pbox_st.border_color = Color("38bdf8")
	pbox_st.set_border_width_all(3)
	pbox_st.set_corner_radius_all(12)
	prev_box.add_theme_stylebox_override("panel", pbox_st)
	vb.add_child(prev_box)
	_stage_preview_box = prev_box

	_stage_preview_tex = TextureRect.new()
	_stage_preview_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage_preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_stage_preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	prev_box.add_child(_stage_preview_tex)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.0, 0.0, 0.0, 0.34)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prev_box.add_child(shade)

	_stage_name_lbl = Label.new()
	_stage_name_lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_stage_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage_name_lbl.add_theme_font_size_override("font_size", 32)
	_stage_name_lbl.add_theme_color_override("font_color", Color.WHITE)
	_stage_name_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	_stage_name_lbl.add_theme_constant_override("outline_size", 6)
	prev_box.add_child(_stage_name_lbl)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(grid)

	_stage_cards.clear()
	_stage_frame_styles.clear()
	_stage_preview_cache.clear()
	for i in GameState.VERSUS_STAGES.size():
		var st: Dictionary = GameState.VERSUS_STAGES[i]
		var ppath := str(st.get("preview", ""))
		if not ppath.is_empty() and not _stage_preview_cache.has(ppath) and ResourceLoader.exists(ppath):
			_stage_preview_cache[ppath] = load(ppath) as Texture2D
		var card := Button.new()
		card.custom_minimum_size = Vector2(200.0, 82.0)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.clip_contents = true
		card.flat = true
		card.focus_mode = Control.FOCUS_NONE
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		if i == 0:
			var rand_bg := ColorRect.new()
			rand_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			rand_bg.color = Color(0.11, 0.08, 0.24, 1.0)
			rand_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(rand_bg)
			var dice_lbl := Label.new()
			dice_lbl.text = "🎲 ?"
			dice_lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
			dice_lbl.position.y = 8.0
			dice_lbl.size = Vector2(200.0, 44.0)
			dice_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			dice_lbl.add_theme_font_size_override("font_size", 28)
			dice_lbl.add_theme_color_override("font_color", Color("ffd166"))
			dice_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(dice_lbl)
		else:
			var thumb := TextureRect.new()
			thumb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if _stage_preview_cache.has(ppath):
				thumb.texture = _stage_preview_cache[ppath] as Texture2D
			card.add_child(thumb)

		var bar := ColorRect.new()
		bar.anchor_left = 0.0
		bar.anchor_right = 1.0
		bar.anchor_top = 1.0
		bar.anchor_bottom = 1.0
		bar.offset_top = -24.0
		bar.offset_bottom = 0.0
		bar.color = Color(0.03, 0.02, 0.08, 0.86)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(bar)

		var nm_lbl := Label.new()
		nm_lbl.text = str(st.get("name", ""))
		nm_lbl.anchor_left = 0.0
		nm_lbl.anchor_right = 1.0
		nm_lbl.anchor_top = 1.0
		nm_lbl.anchor_bottom = 1.0
		nm_lbl.offset_top = -23.0
		nm_lbl.offset_bottom = -1.0
		nm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm_lbl.add_theme_font_size_override("font_size", 12)
		nm_lbl.add_theme_color_override("font_color", Color("ffd166") if i == 0 else Color.WHITE)
		nm_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		nm_lbl.add_theme_constant_override("outline_size", 4)
		nm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(nm_lbl)

		var frame := Panel.new()
		frame.name = "SelFrame"
		frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fsb := StyleBoxFlat.new()
		fsb.bg_color = Color(0.0, 0.0, 0.0, 0.28)
		fsb.border_color = Color("334155")
		fsb.set_border_width_all(2)
		fsb.set_corner_radius_all(8)
		frame.add_theme_stylebox_override("panel", fsb)
		_stage_frame_styles.append(fsb)
		card.add_child(frame)

		var idx_copy := i
		card.pressed.connect(func() -> void:
			if _stage_animating:
				return
			Sfx.play("ui_click")
			if _stage_idx == idx_copy:
				_launch_selected_stage()
			else:
				_stage_idx = idx_copy
				_refresh_stage_overlay())
		grid.add_child(card)
		_stage_cards.append(card)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 24)
	vb.add_child(foot)

	var btn_back := Button.new()
	btn_back.text = "VOLVER"
	btn_back.custom_minimum_size = Vector2(210.0, 48.0)
	btn_back.focus_mode = Control.FOCUS_NONE
	btn_back.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_back.add_theme_font_size_override("font_size", 20)
	btn_back.pressed.connect(func() -> void:
		if _stage_animating:
			return
		Sfx.play("ui_click")
		_close_stage_select())
	foot.add_child(btn_back)

	var btn_go := Button.new()
	btn_go.text = "¡PELEAR! ▶"
	btn_go.custom_minimum_size = Vector2(260.0, 48.0)
	btn_go.focus_mode = Control.FOCUS_NONE
	btn_go.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_go.add_theme_font_size_override("font_size", 22)
	var go_sb := StyleBoxFlat.new()
	go_sb.bg_color = Color("15803d")
	go_sb.border_color = Color("ffd166")
	go_sb.set_border_width_all(3)
	go_sb.set_corner_radius_all(12)
	btn_go.add_theme_stylebox_override("normal", go_sb)
	btn_go.add_theme_stylebox_override("hover", go_sb)
	btn_go.add_theme_stylebox_override("pressed", go_sb)
	btn_go.pressed.connect(func() -> void:
		if _stage_animating:
			return
		Sfx.play("ui_click")
		_launch_selected_stage())
	foot.add_child(btn_go)


func _refresh_stage_overlay() -> void:
	if _stage_overlay == null:
		return
	var st: Dictionary = GameState.VERSUS_STAGES[clampi(_stage_idx, 0, GameState.VERSUS_STAGES.size() - 1)]
	var acc := Color(str(st.get("accent", "#ffd166")))
	if _stage_name_lbl != null:
		_stage_name_lbl.text = "🎲 ALEATORIO (CUALQUIER MAPA)" if _stage_idx == 0 else str(st.get("name", "")).to_upper()
		_stage_name_lbl.add_theme_color_override("font_color", acc)
	if _stage_preview_tex != null:
		var ppath := str(st.get("preview", ""))
		_stage_preview_tex.texture = (_stage_preview_cache.get(ppath, null) as Texture2D) if not ppath.is_empty() else null
	for i in _stage_cards.size():
		var sel := (i == _stage_idx)
		if i < _stage_frame_styles.size():
			var fsb := _stage_frame_styles[i]
			fsb.bg_color = Color(0.0, 0.0, 0.0, 0.0) if sel else Color(0.0, 0.0, 0.0, 0.28)
			fsb.border_color = acc if sel else Color("334155")
			fsb.set_border_width_all(4 if sel else 2)


func _handle_stage_overlay_input(event: InputEvent) -> void:
	if _stage_animating:
		return
	var cols := 5
	var total := _stage_cards.size()
	if total == 0:
		return
	var moved := false
	if event.is_action_pressed("ui_right") or event.is_action_pressed("p1_right") or event.is_action_pressed("p2_right"):
		_stage_idx = (_stage_idx + 1) % total
		moved = true
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("p1_left") or event.is_action_pressed("p2_left"):
		_stage_idx = posmod(_stage_idx - 1, total)
		moved = true
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("p1_down") or event.is_action_pressed("p2_down"):
		_stage_idx = (_stage_idx + cols) % total
		moved = true
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("p1_up") or event.is_action_pressed("p2_up"):
		_stage_idx = posmod(_stage_idx - cols, total)
		moved = true
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("p1_light") or event.is_action_pressed("p2_light") or (event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_A, JOY_BUTTON_START]) or (event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]):
		Sfx.play("ui_click")
		_launch_selected_stage()
		get_viewport().set_input_as_handled()
		return
	elif event.is_action_pressed("ui_cancel") or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B) or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		Sfx.play("ui_click")
		_close_stage_select()
		get_viewport().set_input_as_handled()
		return
	if moved:
		Sfx.play("ui_hover", -4.0)
		_refresh_stage_overlay()
		get_viewport().set_input_as_handled()


func _tween_scale(ctrl: Control, target: Vector2, dur: float = 0.14) -> void:
	if not is_instance_valid(ctrl) or DisplayServer.get_name() == "headless":
		ctrl.scale = target
		return
	var id := ctrl.get_instance_id()
	if _ctrl_tweens.has(id):
		var old_tw: Tween = _ctrl_tweens[id]
		if is_instance_valid(old_tw) and old_tw.is_running():
			old_tw.kill()
	var tw := ctrl.create_tween()
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "scale", target, dur)
	_ctrl_tweens[id] = tw


func _wire_cyber_btn(btn: BaseButton, cb: Callable, hover_sc: float = 1.04) -> void:
	var base_sc: Vector2 = btn.scale
	btn.mouse_entered.connect(func() -> void:
		Sfx.play("ui_hover", -4.0)
		_tween_scale(btn, base_sc * hover_sc))
	btn.mouse_exited.connect(func() -> void:
		_tween_scale(btn, base_sc))
	btn.button_down.connect(func() -> void:
		_tween_scale(btn, base_sc * 0.95, 0.07))
	btn.button_up.connect(func() -> void:
		_tween_scale(btn, (base_sc * hover_sc) if btn.is_hovered() else base_sc, 0.10))
	btn.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		cb.call())


func _play_intro_entrance() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var p1_x := _p1_panel.position.x
	var p2_x := _p2_panel.position.x
	_top_bar.modulate.a = 0.0
	_top_bar.position.y = -24.0
	_p1_panel.modulate.a = 0.0
	_p1_panel.position.x = p1_x - 44.0
	_p2_panel.modulate.a = 0.0
	_p2_panel.position.x = p2_x + 44.0
	_hex_roster.pivot_offset = _hex_roster.size * 0.5
	_hex_roster.modulate.a = 0.0
	_hex_roster.scale = Vector2(0.92, 0.92)

	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(_top_bar, "modulate:a", 1.0, 0.24)
	tw.tween_property(_top_bar, "position:y", 0.0, 0.24)
	tw.tween_property(_p1_panel, "modulate:a", 1.0, 0.28)
	tw.tween_property(_p1_panel, "position:x", p1_x, 0.28)
	tw.tween_property(_p2_panel, "modulate:a", 1.0, 0.28)
	tw.tween_property(_p2_panel, "position:x", p2_x, 0.28)
	tw.tween_property(_hex_roster, "modulate:a", 1.0, 0.30).set_delay(0.04)
	tw.tween_property(_hex_roster, "scale", Vector2.ONE, 0.30).set_delay(0.04)


func i_selected(idx: int) -> bool:
	if GameState.tag_mode:
		return idx in [_p1_idx, _p1_partner_idx, _p2_idx, _p2_partner_idx]
	return idx == _p1_idx or idx == _p2_idx


func _attach_animated_rig(player: int, frames: SpriteFrames) -> void:
	var is_p1 := (player == 1)
	var slot := _p1_slot if is_p1 else _p2_slot
	var portrait := _p1_portrait if is_p1 else _p2_portrait
	var rig := _p1_rig if is_p1 else _p2_rig
	if rig == null:
		rig = SpriteRig.new()
		rig.offset = Vector2(0, -232)
		rig.scale = Vector2(0.54, 0.54)
		slot.scale = Vector2(1.05, 1.05)
		slot.add_child(rig)
		if is_p1:
			_p1_rig = rig
		else:
			_p2_rig = rig
	if portrait != null:
		portrait.visible = false
	rig.sprite_frames = frames
	rig.flip_h = not is_p1
	rig.visible = true
	rig.frame = 0
	rig.play("idle")
	if not is_p1:
		rig.modulate = Fighter.ALT_PALETTE_MOD if (_p1_idx == _p2_idx) else Color.WHITE


func _show_preview(player: int, c: CharacterData, animate: bool = true) -> void:
	var is_p1 := (player == 1)
	var slot := _p1_slot if is_p1 else _p2_slot
	var name_lbl := _p1_name if is_p1 else _p2_name
	var domain_lbl := _p1_domain if is_p1 else _p2_domain
	var meta_lbl := _p1_meta if is_p1 else _p2_meta
	var placeholder := _p1_placeholder if is_p1 else _p2_placeholder
	var rig := _p1_rig if is_p1 else _p2_rig
	var portrait := _p1_portrait if is_p1 else _p2_portrait
	var preview_dir := _get_preview_sprite_dir(c)

	if is_p1:
		_p1_accent = c.accent
	else:
		_p2_accent = c.accent

	if SpriteRig.has_preview_cache(preview_dir):
		var frames := SpriteRig.get_preview_frames(preview_dir)
		if frames != null:
			_attach_animated_rig(player, frames)
			if is_p1:
				_p1_preview_dir = ""
			else:
				_p2_preview_dir = ""
			placeholder.visible = false
	else:
		var port_tex := SpriteRig.get_portrait_texture(preview_dir)
		if port_tex != null:
			if rig != null:
				rig.visible = false
			if portrait == null:
				portrait = Sprite2D.new()
				portrait.offset = Vector2(0, -232)
				portrait.scale = Vector2(0.54, 0.54)
				slot.scale = Vector2(1.05, 1.05)
				slot.add_child(portrait)
				if is_p1:
					_p1_portrait = portrait
				else:
					_p2_portrait = portrait
			portrait.texture = port_tex
			portrait.flip_h = not is_p1
			portrait.visible = true
			placeholder.visible = false
			if is_p1:
				_p1_preview_dir = preview_dir
			else:
				_p2_preview_dir = preview_dir
			SpriteRig.request_preview_threaded(preview_dir)
		else:
			if rig != null:
				rig.visible = false
			if portrait != null:
				portrait.visible = false
			placeholder.visible = true

	if animate and DisplayServer.get_name() != "headless":
		var dir_x := -24.0 if is_p1 else 24.0
		slot.position.x = 166.0 + dir_x
		slot.modulate.a = 0.25
		var tw := slot.create_tween().set_parallel(true)
		tw.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		tw.tween_property(slot, "position:x", 166.0, 0.18)
		tw.tween_property(slot, "modulate:a", 1.0, 0.18)

	name_lbl.text = c.display_name.to_upper()
	name_lbl.add_theme_color_override("font_color", Color.WHITE)
	domain_lbl.text = "DOMINIO · %s" % c.domain.get("name", "—").to_upper()
	if GameState.tag_mode:
		var tag_key := "RB / Q" if is_p1 else ("IA" if GameState.vs_cpu else "RB / U")
		meta_lbl.text = "FATALITY · %s  |  RELEVO [%s]" % [c.fatality_name.to_upper(), tag_key]
	else:
		meta_lbl.text = "FATALITY · %s" % c.fatality_name.to_upper()

	_update_stat_bars(_p1_bars if is_p1 else _p2_bars, c, animate)


func _update_stat_bars(bars: Dictionary, c: CharacterData, animate: bool) -> void:
	if bars.is_empty():
		return
	var hp_pct := clampf((c.max_hp - 1100.0) / 600.0 * 100.0, 35.0, 100.0)
	var vel_pct := clampf((c.walk_speed - 290.0) / 130.0 * 100.0, 35.0, 100.0)
	var heavy: AttackData = c.moves.get("heavy", null)
	var dmg_base := (heavy.damage if heavy != null else 75.0) * float(c.domain.get("dmg_mult", 1.4))
	var pow_pct := clampf((dmg_base - 80.0) / 55.0 * 100.0, 40.0, 100.0)

	var vals := {
		"VIDA": [hp_pct, "%d" % int(roundf(c.max_hp))],
		"VEL": [vel_pct, "%d" % int(roundf(vel_pct))],
		"PODER": [pow_pct, "%d" % int(roundf(pow_pct))],
	}
	for k: String in vals:
		var item: Dictionary = bars[k]
		var bar: ProgressBar = item["bar"]
		var lbl: Label = item["label"]
		var fill: StyleBoxFlat = item["fill"]
		fill.bg_color = c.accent
		lbl.text = vals[k][1]
		var target_v: float = vals[k][0]
		if animate and DisplayServer.get_name() != "headless":
			var tw := bar.create_tween()
			tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(bar, "value", target_v, 0.22)
		else:
			bar.value = target_v


func _refresh() -> void:
	if not GameState.tag_mode:
		GameState.coop_mode = false
	if not GameState.can_play_local_2p():
		GameState.vs_cpu = true
		GameState.coop_mode = false
	var mode_txt := "MODO: VS CPU (2P = 2 MANDOS)"
	if GameState.can_play_local_2p():
		if GameState.tag_mode and GameState.coop_mode:
			mode_txt = "MODO: 2J CO-OP vs CPU"
		elif GameState.vs_cpu:
			mode_txt = "MODO: VS CPU"
		else:
			mode_txt = "MODO: 2 JUGADORES"
	_mode_btn.text = mode_txt
	_mode_btn.disabled = (GameState.tag_mode and GameState.coop_mode) or (not GameState.can_play_local_2p())
	_cpu_diff_btn.visible = GameState.vs_cpu
	var diff_names := {1: "IA: FÁCIL", 2: "IA: NORMAL", 3: "IA: DIFÍCIL", 4: "IA: IMPOSIBLE"}
	_cpu_diff_btn.text = diff_names.get(GameState.cpu_level, "IA: NORMAL")
	_cpu_diff_btn.add_theme_color_override("font_color", Color("ff4d5e") if GameState.cpu_level == 4 else CYAN)
	_p2_tag.text = "CPU" if GameState.vs_cpu else "J2"

	if _nav_zone == NavZone.FIGHT_BTN and not _btn_confirmar.is_hovered():
		_tween_scale(_btn_confirmar, Vector2(1.07, 1.07), 0.12)
	elif not _btn_confirmar.is_hovered():
		_tween_scale(_btn_confirmar, Vector2.ONE, 0.12)

	var top_btns := _get_top_bar_buttons()
	if not top_btns.is_empty():
		_top_cursor = clampi(_top_cursor, 0, top_btns.size() - 1)
	for tb: BaseButton in [_btn_volver, _mode_btn, _cpu_diff_btn]:
		if tb == null:
			continue
		var base_sc: Vector2 = tb.get_meta("base_scale", Vector2.ONE)
		var is_top_focus := (_nav_zone == NavZone.TOP_BAR and not top_btns.is_empty() and top_btns[_top_cursor] == tb)
		if is_top_focus:
			tb.modulate = Color(1.25, 1.20, 1.34, 1.0)
			if not tb.is_hovered():
				_tween_scale(tb, base_sc * 1.09, 0.10)
		else:
			tb.modulate = Color.WHITE if not tb.disabled else Color(0.55, 0.55, 0.65, 0.75)
			if not tb.is_hovered():
				_tween_scale(tb, base_sc, 0.10)

	if GameState.tag_mode and not _roster.is_empty() and _slot_btns.size() == 4:
		var slot_chars: Array = [
			_roster[_p1_idx],
			_roster[_p2_idx],
			_roster[_p1_partner_idx],
			_roster[_p2_partner_idx],
		]
		for si in 4:
			var sc: CharacterData = slot_chars[si]
			var sb := _slot_btns[si]
			var owner_p: int = sb.get_meta("owner_p", 1)
			var target_st: int = sb.get_meta("target_st", 0)
			var slot_locked := _p1_locked_slots[target_st] if owner_p == 1 else _p2_locked_slots[target_st]
			var is_editing_this := (not slot_locked) and (_p1_edit_slot == target_st if owner_p == 1 else _p2_edit_slot == target_st)
			var focused_here := (_nav_zone == NavZone.TAG_SLOTS and _tag_slot_cursor == si)
			_slot_names[si].text = ("✓ " + sc.display_name.to_upper()) if slot_locked else sc.display_name.to_upper()
			var ptex := SpriteRig.get_portrait_texture(sc.sprite_dir)
			if ptex != null:
				_slot_thumbs[si].texture = ptex
			var st_key := ("p1_" if owner_p == 1 else "p2_") + ("act" if (focused_here or is_editing_this) else ("lock" if slot_locked else "idle"))
			var pair: Dictionary = _tag_styles[st_key]
			sb.add_theme_stylebox_override("normal", pair["normal"])
			sb.add_theme_stylebox_override("hover", pair["hover"])
			sb.add_theme_stylebox_override("pressed", pair["normal"])
			if not sb.is_hovered():
				_tween_scale(sb, Vector2(1.05, 1.05) if focused_here else Vector2.ONE, 0.10)

	var s1 := GameState.get_player_input_scheme(1)
	var s2 := GameState.get_player_input_scheme(2)
	var k1 := "[A]" if s1 == "gamepad" else "[F]"
	var k2 := "[A]" if s2 == "gamepad" else ("[F]" if s2 == "wasd" else "[K]")
	var p2_word := "CPU" if GameState.vs_cpu else "J2"
	if GameState.tag_mode:
		if GameState.coop_mode:
			_p1_badge.text = "✓ J1 + J2 · EQUIPO LISTO" if _is_p1_locked() else ("J2 (MANDO 2) · ELIGE %s" % k2 if _p1_edit_slot == 1 else "J1 (MANDO 1) · ELIGE %s" % k1)
		else:
			_p1_badge.text = "✓ P1 · EQUIPO LISTO" if _is_p1_locked() else ("P1 · ELIGE 2° RELEVO %s" % k1 if _p1_edit_slot == 1 else "P1 · ELIGE 1° TITULAR %s" % k1)
		var p2_pick_key := k1 if GameState.vs_cpu else k2
		_p2_badge.text = ("✓ %s · EQUIPO LISTO" % p2_word) if _is_p2_locked() else ("%s · ELIGE 2° RELEVO %s" % [p2_word, p2_pick_key] if _p2_edit_slot == 1 else "%s · ELIGE 1° TITULAR %s" % [p2_word, p2_pick_key])
		if _all_locked():
			_title.text = "¡EQUIPOS LISTOS! PULSA %s PARA PELEAR O [↑] PARA EDITAR" % k1
		elif not _is_p1_locked():
			if GameState.coop_mode:
				_title.text = "2v2 CO-OP · ELIGE %s" % ("J2 (MANDO 2)" if _p1_edit_slot == 1 else "J1 (MANDO 1)")
			else:
				_title.text = "2v2 TAG · ELIGE J1 %s" % ("RELEVO (2°)" if _p1_edit_slot == 1 else "TITULAR (1°)")
		else:
			_title.text = "2v2 TAG · ELIGE %s %s" % [p2_word, "RELEVO (2°)" if _p2_edit_slot == 1 else "TITULAR (1°)"]
	else:
		_p1_badge.text = "✓ J1 · SELECCIONADO" if _is_p1_locked() else "J1 · ELIGIENDO %s" % k1
		_p2_badge.text = ("✓ %s · SELECCIONADO" % p2_word) if _is_p2_locked() else ("%s · RIVAL %s" % [p2_word, k1] if GameState.vs_cpu else "J2 · ELIGIENDO %s" % k2)
		if _all_locked():
			_title.text = "¡LISTO! PULSA %s EN ¡A PELEAR! O DESHAZ PARA CAMBIAR" % k1
		elif GameState.vs_cpu:
			_title.text = ("ELIGE RIVAL CPU %s" % k1) if _is_p1_locked() else ("ELIGE TU LUCHADOR %s" % k1)
		else:
			_title.text = "J1 %s Y J2 %s · ELIJAN LUCHADOR" % [k1, k2]
	_refresh_input_hints(s1, s2)

	_p1_badge.add_theme_color_override("font_color", P1_LOCKED if _is_p1_locked() else CYAN)
	_p2_badge.add_theme_color_override("font_color", P2_LOCKED if _is_p2_locked() else CRIMSON)
	_p1_panel.modulate = Color.WHITE
	_p2_panel.modulate = Color.WHITE if (not GameState.vs_cpu or _is_p1_locked()) else Color(0.88, 0.90, 0.96, 0.96)

	if _p2_rig != null and _p2_rig.visible:
		_p2_rig.modulate = Fighter.ALT_PALETTE_MOD if (_p1_idx == _p2_idx) else Color.WHITE
	if _p2_portrait != null and _p2_portrait.visible:
		_p2_portrait.modulate = Fighter.ALT_PALETTE_MOD if (_p1_idx == _p2_idx) else Color.WHITE

	for i in _cards.size():
		var card := _cards[i]
		var tag := _card_tags[i]
		var mat := _hex_materials[i]

		if GameState.tag_mode:
			var labels: Array[String] = []
			var p1_lock_here := false
			var p2_lock_here := false
			var p1_here := false
			var p2_here := false
			if i == _p1_idx:
				p1_here = true
				if _p1_locked_slots[0]:
					p1_lock_here = true
					labels.append("✓J1-1°")
				else:
					labels.append("J1-1°")
			if i == _p1_partner_idx and (_p1_locked_slots[1] or _p1_edit_slot == 1 or _p1_locked_slots[0]):
				p1_here = true
				if _p1_locked_slots[1]:
					p1_lock_here = true
					labels.append("✓J1-2°")
				else:
					labels.append("J1-2°")
			if i == _p2_idx:
				p2_here = true
				if _p2_locked_slots[0]:
					p2_lock_here = true
					labels.append("✓J2-1°")
				else:
					labels.append("J2-1°")
			if i == _p2_partner_idx and (_p2_locked_slots[1] or _p2_edit_slot == 1 or _p2_locked_slots[0]):
				p2_here = true
				if _p2_locked_slots[1]:
					p2_lock_here = true
					labels.append("✓J2-2°")
				else:
					labels.append("J2-2°")
			if not labels.is_empty():
				tag.text = " ".join(labels)
				var col := HEX_UNSEL
				var bg := HEX_BG_IDLE
				var glow := 0.42
				if p1_lock_here and p2_lock_here:
					col = BOTH_LOCKED
					bg = Color(0.18, 0.14, 0.04, 0.96)
					glow = 0.56
				elif p1_lock_here:
					col = P1_LOCKED
					bg = Color(0.03, 0.14, 0.10, 0.96)
					glow = 0.52
				elif p2_lock_here:
					col = P2_LOCKED
					bg = Color(0.17, 0.08, 0.03, 0.96)
					glow = 0.52
				elif p1_here and p2_here:
					col = GOLD
					bg = Color(0.14, 0.11, 0.04, 0.96)
				elif p1_here:
					col = CYAN
					bg = Color(0.04, 0.10, 0.18, 0.96)
				else:
					col = CRIMSON
					bg = Color(0.15, 0.04, 0.10, 0.96)
				tag.add_theme_color_override("font_color", col)
				mat.set_shader_parameter("border_color", col)
				mat.set_shader_parameter("bg_color", bg)
				mat.set_shader_parameter("glow_strength", glow)
				card.z_index = 2
				if not card.is_hovered():
					_tween_scale(card, Vector2(1.06, 1.06), 0.12)
			else:
				tag.text = ""
				mat.set_shader_parameter("border_color", HEX_UNSEL)
				mat.set_shader_parameter("bg_color", HEX_BG_IDLE)
				mat.set_shader_parameter("glow_strength", 0.20)
				card.z_index = 0
				if not card.is_hovered():
					_tween_scale(card, Vector2.ONE, 0.12)
			continue

		var is_p1 := (i == _p1_idx)
		var is_p2 := (i == _p2_idx)
		var p1_lock := is_p1 and _is_p1_locked()
		var p2_lock := is_p2 and _is_p2_locked()
		if is_p1 and is_p2:
			var col := BOTH_LOCKED if (p1_lock or p2_lock) else GOLD
			tag.text = ("✓ " if (p1_lock and p2_lock) else "") + "J1 · %s" % p2_word
			tag.add_theme_color_override("font_color", col)
			mat.set_shader_parameter("border_color", col)
			mat.set_shader_parameter("bg_color", Color(0.16, 0.12, 0.04, 0.96))
			mat.set_shader_parameter("glow_strength", 0.54 if (p1_lock or p2_lock) else 0.45)
			card.z_index = 2
			if not card.is_hovered():
				_tween_scale(card, Vector2(1.06, 1.06), 0.12)
		elif is_p1:
			var col := P1_LOCKED if p1_lock else CYAN
			tag.text = "✓ J1" if p1_lock else "J1"
			tag.add_theme_color_override("font_color", col)
			mat.set_shader_parameter("border_color", col)
			mat.set_shader_parameter("bg_color", Color(0.03, 0.14, 0.10, 0.96) if p1_lock else Color(0.04, 0.10, 0.18, 0.96))
			mat.set_shader_parameter("glow_strength", 0.54 if p1_lock else 0.40)
			card.z_index = 2
			if not card.is_hovered():
				_tween_scale(card, Vector2(1.06, 1.06), 0.12)
		elif is_p2:
			var col := P2_LOCKED if p2_lock else CRIMSON
			tag.text = ("✓ " if p2_lock else "") + p2_word
			tag.add_theme_color_override("font_color", col)
			mat.set_shader_parameter("border_color", col)
			mat.set_shader_parameter("bg_color", Color(0.17, 0.08, 0.03, 0.96) if p2_lock else Color(0.15, 0.04, 0.10, 0.96))
			mat.set_shader_parameter("glow_strength", 0.54 if p2_lock else 0.40)
			card.z_index = 2
			if not card.is_hovered():
				_tween_scale(card, Vector2(1.06, 1.06), 0.12)
		else:
			tag.text = ""
			mat.set_shader_parameter("border_color", HEX_UNSEL)
			mat.set_shader_parameter("bg_color", HEX_BG_IDLE)
			mat.set_shader_parameter("glow_strength", 0.20)
			card.z_index = 0
			if not card.is_hovered():
				_tween_scale(card, Vector2.ONE, 0.12)


func _pick(idx: int) -> void:
	var target_p := 1 if not _is_p1_locked() else (2 if not _is_p2_locked() else 1)
	if target_p == 1 and _is_p1_locked():
		_p1_locked_slots[_p1_edit_slot] = false
	_pick_for_player(target_p, idx)


func _pick_for_player(player: int, idx: int) -> void:
	if player == 1:
		if _is_p1_locked():
			_p1_locked_slots[_p1_edit_slot] = false
		if GameState.tag_mode and _p1_edit_slot == 1:
			_p1_partner_idx = idx
		else:
			_p1_idx = idx
		_apply_player(1, idx)
		_confirm_player_pick(1)
	else:
		if _is_p2_locked():
			_p2_locked_slots[_p2_edit_slot] = false
		if GameState.tag_mode and _p2_edit_slot == 1:
			_p2_partner_idx = idx
		else:
			_p2_idx = idx
		_apply_player(2, idx)
		_confirm_player_pick(2)


func _refresh_input_hints(s1: String, s2: String) -> void:
	var jc := GameState.get_joypad_count()
	var sub := ""
	var bot := ""
	if jc == 1:
		if GameState.vs_cpu:
			sub = "🎮 Mando: D-Pad/Stick (↑ Modo/Volver · ↓ Pelear) · [A] Fijar · [B] Deshacer · [X] Azar"
			bot = "🎮 J1 Mando: D-Pad (↑ Modo/IA · ↓ ¡A Pelear!) · [A] Fijar · [B] Volver · [X] Azar · [Start] Pelear"
		else:
			sub = "🎮 J1 Mando ([A] Fijar)  |  ⌨ J2 Teclado: WASD+F o Flechas+K (Clic Der)"
			bot = "🎮 J1 Mando: D-Pad + [A] · [B] Volver  |  ⌨ J2: WASD+F o Flechas+K  |  [Tab] Azar · [Start]/[Enter] Pelear"
	elif jc >= 2:
		sub = "🎮 J1 y J2 con Mando: D-Pad/Stick (↑ Modo/Volver · ↓ Pelear) · [A] Fijar · [B] Deshacer"
		bot = "🎮 Mandos J1/J2: D-Pad (↑ Modo/IA · ↓ ¡A Pelear!) · [A] Fijar · [B] Volver · [X] Azar · [Start] Pelear"
	elif s1 == "touch":
		sub = "📱 Toca un luchador para elegir · 2P en móvil requiere 2 mandos"
		bot = "📱 Toca carta para fijar · Toca panel para cambiar · Toca ¡A Pelear! para iniciar"
	else:
		if GameState.vs_cpu:
			sub = "⌨ Teclado: WASD + [F]/[Espacio] Fijar · Clic · [R] Azar · [Enter] Pelear"
			bot = "⌨ J1: WASD + [F] Fijar (↓ ¡A Pelear!) · [Esc] Volver · [R] Azar · [Enter] Pelear"
		else:
			sub = "⌨ J1: WASD + [F]  |  ⌨ J2: Flechas + [K]  |  Clic Izq/Der · [Enter] Pelear"
			bot = "⌨ J1: WASD + [F]  |  ⌨ J2: Flechas + [K]  |  [R] Azar · [Esc] Volver · [Enter] Pelear"
	if _subtitle != null:
		_subtitle.text = sub
	if _hint_label != null:
		_hint_label.text = bot
	if s1.is_empty() and s2.is_empty():
		pass
