extends Control
## Selector Cyber-Hexagonal para la Torre Arcade (formas transformadas, avance automático J1 -> Aliado -> Dificultad y vitrina).
## Los nodos visuales principales viven en res://scenes/arcade_select.tscn.

const GF := preload("res://ui/gamepad_focus.gd")
const HEX_SHADER := preload("res://shaders/hex_portrait.gdshader")
const VOLVER_TEX := preload("res://assets/ui/btn_volver.png")

const GOLD := Color("ffd166")
const CYAN := Color("00e5ff")
const EMERALD := Color("80ed99")
const ERR_RED := Color("ff4d6d")
const HEX_UNSEL := Color(0.38, 0.42, 0.54, 0.95)
const HEX_BG_IDLE := Color(0.055, 0.075, 0.145, 0.96)
const COLS := 7
const HEX_W := 102.0
const HEX_H := 114.0

@onready var _fx_canvas: Control = $FxCanvas
@onready var _btn_volver: TextureButton = $TopBar/BtnVolver
@onready var _title_lbl: Label = $TopBar/TitleLabel
@onready var _hint_lbl: Label = $TopBar/HintLabel
@onready var _btn_trophies: Button = $TopBar/BtnTrophies

@onready var _sprite_anchor: Node2D = $HeroStage/SpriteAnchor
@onready var _step_banner: Label = $HeroStage/StepBanner
@onready var _name_banner: Label = $HeroStage/NameBanner
@onready var _fighter_tag: Label = $HeroStage/FighterCard/FighterTag
@onready var _fighter_role: Label = $HeroStage/FighterCard/FighterRole
@onready var _stats_vbox: VBoxContainer = $HeroStage/FighterCard/StatsVBox
@onready var _fighter_domain: Label = $HeroStage/FighterCard/FighterDomain
@onready var _action_prompt: Label = $HeroStage/FighterCard/ActionPrompt

@onready var _record_badge: Label = $HeroStage/TowerCard/TowerMargin/TowerVBox/RecordBadge
@onready var _record_value: Label = $HeroStage/TowerCard/TowerMargin/TowerVBox/RecordValue
@onready var _team_panel: PanelContainer = $HeroStage/TowerCard/TowerMargin/TowerVBox/TeamPanel
@onready var _p1_mini_thumb: TextureRect = $HeroStage/TowerCard/TowerMargin/TowerVBox/TeamPanel/TeamHBox/P1MiniThumb
@onready var _p1_mini_lbl: Label = $HeroStage/TowerCard/TowerMargin/TowerVBox/TeamPanel/TeamHBox/TeamInfoVBox/P1MiniLabel
@onready var _ally_mini_lbl: Label = $HeroStage/TowerCard/TowerMargin/TowerVBox/TeamPanel/TeamHBox/TeamInfoVBox/AllyMiniLabel

@onready var _roster_grid: Control = $HexRoster

@onready var _diff_overlay: ColorRect = $DifficultyOverlay
@onready var _diff_title: Label = $DifficultyOverlay/DiffPanel/DiffTitle
@onready var _diff_subtitle: Label = $DifficultyOverlay/DiffPanel/DiffSubtitle
@onready var _diff_vbox: VBoxContainer = $DifficultyOverlay/DiffPanel/DiffVBox

@onready var _trophy_overlay: ColorRect = $TrophyOverlay
@onready var _trophy_list: VBoxContainer = $TrophyOverlay/TrophyPanel/TrophyList
@onready var _btn_close_trophies: Button = $TrophyOverlay/TrophyPanel/BtnCloseTrophies

var _chars: Array = []
var _cards: Array[Button] = []
var _hex_materials: Array[ShaderMaterial] = []
var _card_tags: Array[Label] = []
var _card_medals: Array[Label] = []
var _stat_bars: Dictionary = {}

var _is_tag: bool = false
var _cursor_idx: int = 0
var _p1_idx: int = 0
var _partner_idx: int = 1
var _p1_locked: bool = false
var _picking_ally: bool = false
var _diff_open: bool = false
var _diff_buttons: Array[Button] = []
var _diff_card_ui: Array[Dictionary] = []
var _btn_diff_cancel: BaseButton

var _hero_rig: SpriteRig = null
var _hero_portrait: Sprite2D = null
var _pending_preview_dir: String = ""
var _prewarm_queue: Array[String] = []
var _fx_time: float = 0.0
var _hero_accent: Color = CYAN
var _shake_time: float = 0.0
var _card_sparkles: Array[Dictionary] = []
var _sparkle_cd: float = 0.0
var _empty_tex: Texture2D


func _ready() -> void:
	var empty_img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	empty_img.fill(Color(0, 0, 0, 0))
	_empty_tex = ImageTexture.create_from_image(empty_img)

	GameState.story_mode = false
	GameState.arcade_mode = false
	Sfx.play_bgm("bgm_menu")

	_chars = Roster.get_all()
	_is_tag = GameState.arcade_tag_mode

	for i in _chars.size():
		var c: CharacterData = _chars[i]
		if c.id == GameState.p1_id:
			_p1_idx = i
		if c.id == GameState.p1_partner_id:
			_partner_idx = i
	if _partner_idx == _p1_idx and not _chars.is_empty():
		_partner_idx = (_p1_idx + 1) % _chars.size()
	_cursor_idx = _p1_idx

	for c: CharacterData in _chars:
		var pdir := _get_preview_sprite_dir(c)
		if not pdir.is_empty() and not SpriteRig.has_preview_cache(pdir) and not (pdir in _prewarm_queue):
			_prewarm_queue.append(pdir)

	_btn_volver.focus_mode = Control.FOCUS_NONE
	_btn_volver.pressed.connect(_go_back_to_menu)
	_btn_trophies.focus_mode = Control.FOCUS_NONE
	_style_pill_btn(_btn_trophies, Color("422006"), GOLD)
	_style_pill_btn(_btn_close_trophies, Color("334155"), Color("94a3b8"))
	_btn_trophies.pressed.connect(_open_trophies)
	_btn_close_trophies.pressed.connect(_close_trophies)
	_fx_canvas.draw.connect(_on_fx_draw)

	_build_stat_bars()
	_build_roster_grid()
	_build_difficulty_modal()
	GF.attach_glow(_diff_overlay)
	GF.attach_glow(_trophy_overlay)

	_refresh_mode_copy()
	_refresh_hero_stage(false)
	_refresh_card_highlights()


func _process(delta: float) -> void:
	_fx_time += delta
	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
		if _shake_time <= 0.0:
			_sprite_anchor.position.x = 640.0
		else:
			_sprite_anchor.position.x = 640.0 + sin(_fx_time * 60.0) * 8.0 * (_shake_time / 0.25)

	if not _diff_open and not _trophy_overlay.visible and _cursor_idx >= 0 and _cursor_idx < _cards.size():
		_sparkle_cd -= delta
		if _sparkle_cd <= 0.0:
			_sparkle_cd = 0.07
			_spawn_card_sparkle(_cards[_cursor_idx])
	GF.step_sparkles(_card_sparkles, delta)
	_fx_canvas.queue_redraw()

	if not _pending_preview_dir.is_empty():
		var frames := SpriteRig.poll_preview_frames(_pending_preview_dir)
		if frames != null:
			_attach_hero_rig(frames)
			_pending_preview_dir = ""

	if not _prewarm_queue.is_empty() and DisplayServer.get_name() != "headless":
		var next_dir: String = _prewarm_queue[0]
		if SpriteRig.has_preview_cache(next_dir):
			_prewarm_queue.pop_front()
		else:
			var f := SpriteRig.poll_preview_frames(next_dir)
			if f != null:
				_prewarm_queue.pop_front()
			else:
				SpriteRig.request_preview_threaded(next_dir)


func _unhandled_input(event: InputEvent) -> void:
	if _trophy_overlay.visible:
		if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE, KEY_TAB]):
			_close_trophies()
			get_viewport().set_input_as_handled()
		return

	if _diff_open:
		if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
			_close_difficulty_modal()
			get_viewport().set_input_as_handled()
		return

	if (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB) or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_Y):
		_open_trophies()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		if _is_tag and _picking_ally:
			_unlock_p1_to_reselect()
		else:
			_go_back_to_menu()
		get_viewport().set_input_as_handled()
		return

	var p2_turn := (GameState.coop_mode and _is_tag and _picking_ally)
	if event.is_action_pressed("ui_left") or event.is_action_pressed("p1_left") or (p2_turn and event.is_action_pressed("p2_left")):
		_move_cursor(-1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("p1_right") or (p2_turn and event.is_action_pressed("p2_right")):
		_move_cursor(1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("p1_up") or (p2_turn and event.is_action_pressed("p2_up")):
		_move_cursor(0, -1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("p1_down") or (p2_turn and event.is_action_pressed("p2_down")):
		_move_cursor(0, 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("p1_light") or (p2_turn and event.is_action_pressed("p2_light")) or (event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]):
		_confirm_current_slot()
		get_viewport().set_input_as_handled()


func _get_preview_sprite_dir(c: CharacterData) -> String:
	if c == null or c.sprite_dir.is_empty():
		return ""
	var dom_dir := "%s_domain" % c.sprite_dir
	var probe := "res://assets/characters/%s/idle/idle_00.png" % dom_dir
	if ResourceLoader.exists(probe):
		return dom_dir
	return c.sprite_dir


func _move_cursor(dx: int, dy: int) -> void:
	if _chars.is_empty():
		return
	var total := _chars.size()
	var col := _cursor_idx % COLS
	var row := _cursor_idx / COLS
	var rows := ceili(float(total) / float(COLS))
	if dx != 0:
		var row_len := mini(COLS, total - row * COLS)
		col = posmod(col + dx, maxi(1, row_len))
	if dy != 0:
		row = posmod(row + dy, rows)
	var next_idx := clampi(row * COLS + col, 0, total - 1)
	if next_idx != _cursor_idx:
		_set_cursor(next_idx, true)


func _set_cursor(idx: int, play_sfx: bool = true) -> void:
	if idx < 0 or idx >= _chars.size():
		return
	_cursor_idx = idx
	if not _picking_ally:
		_p1_idx = idx
	else:
		_partner_idx = idx
	if play_sfx:
		Sfx.play("ui_hover", -4.0)
	_refresh_mode_copy()
	_refresh_hero_stage(true)
	_refresh_card_highlights()


func _confirm_current_slot() -> void:
	if _chars.is_empty():
		return
	if not _is_tag:
		_p1_idx = _cursor_idx
		_open_difficulty_modal()
		return

	if not _picking_ally:
		_p1_idx = _cursor_idx
		_p1_locked = true
		_picking_ally = true
		Sfx.play("ui_click")
		var next_ally := (_p1_idx + 1) % _chars.size()
		_partner_idx = next_ally
		_cursor_idx = next_ally
		_refresh_mode_copy()
		_refresh_hero_stage(true)
		_refresh_card_highlights()
	else:
		if _cursor_idx == _p1_idx:
			Sfx.play("ui_hover", -8.0)
			_shake_time = 0.25
			return
		_partner_idx = _cursor_idx
		_open_difficulty_modal()


func _unlock_p1_to_reselect() -> void:
	Sfx.play("ui_click")
	_p1_locked = false
	_picking_ally = false
	_cursor_idx = _p1_idx
	_refresh_mode_copy()
	_refresh_hero_stage(true)
	_refresh_card_highlights()


func _toggle_mode() -> void:
	Sfx.play("ui_click")
	_is_tag = not _is_tag
	GameState.arcade_tag_mode = _is_tag
	_p1_locked = false
	_picking_ally = false
	if _partner_idx == _p1_idx and not _chars.is_empty():
		_partner_idx = (_p1_idx + 1) % _chars.size()
	_refresh_mode_copy()
	_refresh_hero_stage(false)
	_refresh_card_highlights()


func _refresh_mode_copy() -> void:
	var is_coop := (_is_tag and GameState.coop_mode)
	_title_lbl.text = "TORRE ARCADE · 2v2 CO-OP (J1 + J2)" if is_coop else ("TORRE ARCADE · 2v2 RELEVO" if _is_tag else "TORRE ARCADE · 1v1 SOLO")
	_btn_trophies.text = "🏆 PREMIOS %d/%d" % [GameState.arcade_trophies.size(), ArcadeTowerData.TROPHIES.size()]
	if _is_tag and _picking_ally:
		_hint_lbl.text = "Mando 2: Elegir J2 · A/Enter: Dificultad · B/Esc: Cambiar J1" if is_coop else "D-Pad/Stick: Aliado · A/Enter: Dificultad · B/Esc: Cambiar J1"
		_step_banner.text = "PASO 2/2 · J2 ELIGE SU LUCHADOR (MANDO 2)" if is_coop else "PASO 2/2 · ELIGE TU ALIADO DE RELEVO"
		_step_banner.add_theme_color_override("font_color", EMERALD)
		_fighter_tag.text = ("SELECCIONANDO J2 (MANDO 2)" if is_coop else "SELECCIONANDO ALIADO") + " · FORMA DESATADA"
		_fighter_tag.add_theme_color_override("font_color", EMERALD)
		_action_prompt.text = "▶ Jugador 2 confirma con [A] o clic para elegir dificultad. [B] cambia J1." if is_coop else "▶ Pulsa [A] o clic para confirmar aliado y elegir dificultad. [B] cambia J1."
		_action_prompt.add_theme_color_override("font_color", EMERALD)
	elif _is_tag:
		_hint_lbl.text = "Mando 1: Elegir J1 · A/Enter: Fijar J1 · B/Esc: Menú" if is_coop else "D-Pad/Stick: J1 · A/Enter: Fijar J1 · B/Esc: Menú"
		_step_banner.text = "PASO 1/2 · J1 ELIGE SU LUCHADOR (MANDO 1)" if is_coop else "PASO 1/2 · ELIGE TU LUCHADOR PRINCIPAL"
		_step_banner.add_theme_color_override("font_color", CYAN)
		_fighter_tag.text = ("JUGADOR 1 (MANDO 1)" if is_coop else "LUCHADOR PRINCIPAL") + " · FORMA DESATADA"
		_fighter_tag.add_theme_color_override("font_color", CYAN)
		_action_prompt.text = "▶ Pulsa [A] o clic para fijar a J1 y pasar a Jugador 2." if is_coop else "▶ Pulsa [A] o clic para fijar a J1 y pasar directo al Aliado."
		_action_prompt.add_theme_color_override("font_color", CYAN)
	else:
		_hint_lbl.text = "D-Pad/Stick: Elegir · A/Enter: Dificultad · B/Esc: Menú"
		_step_banner.text = "ELIGE TU LUCHADOR · FORMA DESATADA"
		_step_banner.add_theme_color_override("font_color", GOLD)
		_fighter_tag.text = "PERFIL DEL LUCHADOR · FORMA DESATADA"
		_fighter_tag.add_theme_color_override("font_color", CYAN)
		_action_prompt.text = "▶ Pulsa [A] o clic para elegir dificultad y subir la Torre."
		_action_prompt.add_theme_color_override("font_color", EMERALD)

	_team_panel.visible = _is_tag
	if _is_tag and not _chars.is_empty():
		var p1_c: CharacterData = _chars[_p1_idx]
		_p1_mini_thumb.texture = SpriteRig.get_portrait_texture(_get_preview_sprite_dir(p1_c))
		var lock_mark := "🔒 " if _p1_locked else ""
		_p1_mini_lbl.text = "%sJ1: %s" % [lock_mark, p1_c.display_name.to_upper()]
		var ally_prefix := "J2" if is_coop else "ALIADO"
		if _picking_ally:
			var cur_c: CharacterData = _chars[_cursor_idx]
			if _cursor_idx == _p1_idx:
				_ally_mini_lbl.text = "%s: ELIGE OTRO LUCHADOR" % ally_prefix
				_ally_mini_lbl.add_theme_color_override("font_color", ERR_RED)
			else:
				_ally_mini_lbl.text = "%s: %s" % [ally_prefix, cur_c.display_name.to_upper()]
				_ally_mini_lbl.add_theme_color_override("font_color", EMERALD)
		else:
			_ally_mini_lbl.text = "%s: SIGUIENTE PASO..." % ally_prefix
			_ally_mini_lbl.add_theme_color_override("font_color", Color(0.70, 0.84, 0.96))


func _build_stat_bars() -> void:
	for ch in _stats_vbox.get_children():
		ch.queue_free()
	_stat_bars.clear()

	for stat_name: String in ["VIDA", "VEL", "PODER"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)

		var k_lbl := Label.new()
		k_lbl.custom_minimum_size = Vector2(54, 18)
		k_lbl.text = stat_name
		k_lbl.add_theme_font_size_override("font_size", 11)
		k_lbl.add_theme_color_override("font_color", Color(0.68, 0.86, 1.0, 1.0))
		row.add_child(k_lbl)

		var bar := ProgressBar.new()
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(0, 14)
		bar.show_percentage = false
		bar.max_value = 100.0
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.06, 0.08, 0.16, 0.92)
		bg.set_corner_radius_all(5)
		var fill := StyleBoxFlat.new()
		fill.bg_color = CYAN
		fill.set_corner_radius_all(5)
		bar.add_theme_stylebox_override("background", bg)
		bar.add_theme_stylebox_override("fill", fill)
		row.add_child(bar)

		var v_lbl := Label.new()
		v_lbl.custom_minimum_size = Vector2(40, 18)
		v_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v_lbl.add_theme_font_size_override("font_size", 11)
		v_lbl.add_theme_color_override("font_color", Color.WHITE)
		row.add_child(v_lbl)

		_stats_vbox.add_child(row)
		_stat_bars[stat_name] = {"bar": bar, "fill": fill, "label": v_lbl}


func _update_stat_bars(c: CharacterData, animate: bool) -> void:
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
		var item: Dictionary = _stat_bars[k]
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


func _hex_center_for(idx: int) -> Vector2:
	var row := idx / COLS
	var col := idx % COLS
	var base_x := 316.0 if row == 0 else 370.0
	var y := 80.0 if row == 0 else 173.0
	return Vector2(base_x + float(col) * 108.0, y)


func _build_roster_grid() -> void:
	for ch in _roster_grid.get_children():
		ch.queue_free()
	_cards.clear()
	_hex_materials.clear()
	_card_tags.clear()
	_card_medals.clear()

	for i in _chars.size():
		var c: CharacterData = _chars[i]
		var pdir := _get_preview_sprite_dir(c)
		var center_pos := _hex_center_for(i)
		var sz := Vector2(HEX_W, HEX_H)

		var card := Button.new()
		card.position = center_pos - sz * 0.5
		card.size = sz
		card.custom_minimum_size = sz
		card.pivot_offset = Vector2(HEX_W * 0.5, HEX_H * 0.80)
		card.focus_mode = Control.FOCUS_NONE
		card.clip_contents = false
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.text = ""

		var empty_sb := StyleBoxEmpty.new()
		card.add_theme_stylebox_override("normal", empty_sb)
		card.add_theme_stylebox_override("hover", empty_sb)
		card.add_theme_stylebox_override("pressed", empty_sb)
		card.add_theme_stylebox_override("focus", empty_sb)

		var mat := ShaderMaterial.new()
		mat.shader = HEX_SHADER
		mat.set_shader_parameter("bg_color", HEX_BG_IDLE)
		mat.set_shader_parameter("accent_color", c.accent)
		mat.set_shader_parameter("border_color", GOLD)
		mat.set_shader_parameter("border_width", 0.085)
		mat.set_shader_parameter("uv_zoom", 0.56)
		mat.set_shader_parameter("uv_offset", Vector2(0.22, 0.05))
		mat.set_shader_parameter("glow_strength", 0.34)
		_hex_materials.append(mat)

		var port_tex := SpriteRig.get_portrait_texture(pdir)
		var tr := TextureRect.new()
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.texture = port_tex if port_tex != null else _empty_tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.material = mat
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(tr)

		var tag := Label.new()
		tag.position = Vector2(14.0, 14.0)
		tag.size = Vector2(HEX_W - 28.0, 16.0)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.add_theme_font_size_override("font_size", 10)
		tag.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
		tag.add_theme_constant_override("outline_size", 4)
		card.add_child(tag)
		_card_tags.append(tag)

		var medal_lbl := Label.new()
		medal_lbl.position = Vector2(14.0, 28.0)
		medal_lbl.size = Vector2(HEX_W - 28.0, 14.0)
		medal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		medal_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		medal_lbl.add_theme_font_size_override("font_size", 9)
		medal_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
		medal_lbl.add_theme_constant_override("outline_size", 4)
		card.add_child(medal_lbl)
		_card_medals.append(medal_lbl)

		var name_bg := ColorRect.new()
		name_bg.position = Vector2(16.0, HEX_H - 32.0)
		name_bg.size = Vector2(HEX_W - 32.0, 16.0)
		name_bg.color = Color(0.03, 0.04, 0.09, 0.84)
		name_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(name_bg)

		var nm := Label.new()
		nm.text = c.display_name.to_upper()
		nm.position = Vector2(10.0, HEX_H - 33.0)
		nm.size = Vector2(HEX_W - 20.0, 18.0)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.clip_text = true
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nm.add_theme_font_size_override("font_size", 10)
		nm.add_theme_color_override("font_color", Color.WHITE)
		nm.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
		nm.add_theme_constant_override("outline_size", 3)
		card.add_child(nm)

		var idx_copy := i
		card.mouse_entered.connect(func() -> void:
			if not _diff_open and not _trophy_overlay.visible and _cursor_idx != idx_copy:
				_set_cursor(idx_copy, true))
		card.pressed.connect(func() -> void:
			if not _diff_open and not _trophy_overlay.visible:
				_set_cursor(idx_copy, false)
				_confirm_current_slot())

		_roster_grid.add_child(card)
		_cards.append(card)


func _refresh_card_highlights() -> void:
	for i in _cards.size():
		var c: CharacterData = _chars[i]
		var card := _cards[i]
		var mat := _hex_materials[i]
		var tag := _card_tags[i]
		var mdl_lbl := _card_medals[i]

		var rec: Dictionary = GameState.get_arcade_best(c.id, _is_tag)
		var mdl_txt := str(rec.get("medal", ""))
		mdl_lbl.text = ("★ " + mdl_txt) if not mdl_txt.is_empty() else ""
		mdl_lbl.add_theme_color_override("font_color", ArcadeTowerData.medal_color(mdl_txt))

		var is_cur := (i == _cursor_idx)
		var is_p1 := (_is_tag and _p1_locked and i == _p1_idx) or (not _picking_ally and i == _cursor_idx)
		var is_ally := (_is_tag and _picking_ally and i == _cursor_idx and i != _p1_idx)

		var b_col := HEX_UNSEL
		if is_p1 and _is_tag and _p1_locked:
			b_col = ERR_RED if is_cur else CYAN
			tag.text = "J1 🔒"
			tag.add_theme_color_override("font_color", CYAN)
		elif is_ally:
			b_col = EMERALD
			tag.text = "ALIADO"
			tag.add_theme_color_override("font_color", EMERALD)
		elif is_cur:
			b_col = CYAN
			tag.text = "J1" if _is_tag else "▶"
			tag.add_theme_color_override("font_color", GOLD)
		else:
			tag.text = ""

		var bw := 0.118 if (is_cur or is_p1) else 0.085
		var gs_val := 0.62 if is_cur else (0.45 if is_p1 else 0.24)
		mat.set_shader_parameter("border_color", b_col)
		mat.set_shader_parameter("border_width", bw)
		mat.set_shader_parameter("glow_strength", gs_val)

		card.z_index = 6 if is_cur else (3 if is_p1 else 1)
		var target_scale := Vector2(1.13, 1.13) if is_cur else (Vector2(1.04, 1.04) if is_p1 else Vector2.ONE)
		var target_mod := Color(1.16, 1.16, 1.22, 1.0) if is_cur else Color.WHITE
		if DisplayServer.get_name() == "headless":
			card.scale = target_scale
			card.self_modulate = target_mod
		else:
			var tw := card.create_tween().set_parallel(true)
			tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(card, "scale", target_scale, 0.14)
			tw.tween_property(card, "self_modulate", target_mod, 0.14)
		if is_cur and not _diff_open and not _trophy_overlay.visible:
			for k in 5:
				_spawn_card_sparkle(card)


func _spawn_card_sparkle(card: Control) -> void:
	var r := Rect2(card.global_position - _fx_canvas.global_position, card.size)
	if r.size.x <= 2.0:
		return
	var pos := r.position + Vector2(randf_range(-4.0, r.size.x + 4.0), randf_range(-4.0, r.size.y * 0.72))
	var palette := [GOLD, EMERALD if _picking_ally else CYAN, Color.WHITE]
	_card_sparkles.append({
		"pos": pos,
		"vel": Vector2(randf_range(-16.0, 16.0), randf_range(-46.0, -20.0)),
		"age": 0.0,
		"life": randf_range(0.35, 0.62),
		"size": randf_range(4.5, 8.5),
		"rot": randf_range(0.0, PI),
		"color": palette[randi() % palette.size()],
	})
	if _card_sparkles.size() > 28:
		_card_sparkles.pop_front()


func _refresh_hero_stage(animate: bool) -> void:
	if _cursor_idx < 0 or _cursor_idx >= _chars.size():
		return
	var c: CharacterData = _chars[_cursor_idx]
	var pdir := _get_preview_sprite_dir(c)
	_hero_accent = c.accent

	if SpriteRig.has_preview_cache(pdir):
		var frames := SpriteRig.get_preview_frames(pdir)
		if frames != null:
			_attach_hero_rig(frames)
			_pending_preview_dir = ""
	else:
		if _hero_rig != null:
			_hero_rig.visible = false
		if _hero_portrait == null:
			_hero_portrait = Sprite2D.new()
			_hero_portrait.offset = Vector2(0, -232)
			_hero_portrait.scale = Vector2(0.66, 0.66)
			_sprite_anchor.add_child(_hero_portrait)
		_hero_portrait.texture = SpriteRig.get_portrait_texture(pdir)
		_hero_portrait.visible = true
		_pending_preview_dir = pdir
		if DisplayServer.get_name() != "headless":
			SpriteRig.request_preview_threaded(pdir)

	if animate and DisplayServer.get_name() != "headless":
		_sprite_anchor.scale = Vector2(0.92, 0.92)
		var tw := _sprite_anchor.create_tween()
		tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_sprite_anchor, "scale", Vector2.ONE, 0.22)

	_name_banner.text = c.display_name.to_upper()
	_fighter_role.text = c.display_name.to_upper()
	_fighter_role.add_theme_color_override("font_color", c.accent)
	_update_stat_bars(c, animate)
	var dom_name := str(c.domain.get("name", "—")).to_upper()
	_fighter_domain.text = "DOMINIO · %s\nFATALITY · %s" % [dom_name, c.fatality_name.to_upper()]

	_record_badge.text = "RÉCORD EN TORRE · %s" % ("2v2 RELEVO" if _is_tag else "1v1 SOLO")
	var best: Dictionary = GameState.get_arcade_best(c.id, _is_tag)
	var bscore := int(best.get("score", 0))
	var bmedal := str(best.get("medal", ""))
	if bscore > 0:
		_record_value.text = "%d PTS · ★ %s" % [bscore, bmedal]
		_record_value.add_theme_color_override("font_color", ArcadeTowerData.medal_color(bmedal))
	else:
		_record_value.text = "SIN COMPLETAR"
		_record_value.add_theme_color_override("font_color", Color("70f3ff"))


func _attach_hero_rig(frames: SpriteFrames) -> void:
	if _hero_rig == null:
		_hero_rig = SpriteRig.new()
		_hero_rig.offset = Vector2(0, -232)
		_hero_rig.scale = Vector2(0.66, 0.66)
		_sprite_anchor.add_child(_hero_rig)
	if _hero_portrait != null:
		_hero_portrait.visible = false
	_hero_rig.sprite_frames = frames
	_hero_rig.visible = true
	_hero_rig.frame = 0
	_hero_rig.play("idle")


func _build_difficulty_modal() -> void:
	for ch in _diff_vbox.get_children():
		ch.queue_free()
	_diff_buttons.clear()
	_diff_card_ui.clear()

	var diff_meta := {
		1: {"col": Color("22c55e"), "bg": Color(0.05, 0.16, 0.11, 0.96), "bg_hi": Color(0.08, 0.24, 0.16, 1.0), "stars": "★", "sub": "IA relajada · Ideal para practicar la Torre", "mult": "PUNTAJE x1.0"},
		2: {"col": Color("00e5ff"), "bg": Color(0.05, 0.12, 0.24, 0.96), "bg_hi": Color(0.08, 0.19, 0.36, 1.0), "stars": "★★", "sub": "IA equilibrada · Experiencia arcade clásica", "mult": "PUNTAJE x1.2"},
		3: {"col": Color("ffb703"), "bg": Color(0.18, 0.11, 0.04, 0.96), "bg_hi": Color(0.27, 0.17, 0.06, 1.0), "stars": "★★★", "sub": "IA agresiva · Combos, presión y castigo", "mult": "PUNTAJE x1.5"},
		4: {"col": Color("ff3366"), "bg": Color(0.20, 0.04, 0.10, 0.96), "bg_hi": Color(0.30, 0.06, 0.15, 1.0), "stars": "★★★★", "sub": "IA despiadada · Trofeo exclusivo al coronar", "mult": "PUNTAJE x2.0"},
	}

	for diff in [1, 2, 3, 4]:
		var meta: Dictionary = diff_meta[diff]
		var col: Color = meta["col"]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(520, 74)
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.text = ""

		for st_info in [
			["normal", meta["bg"], Color(col.r, col.g, col.b, 0.72), 2],
			["hover", meta["bg_hi"], Color.WHITE, 3],
			["focus", meta["bg_hi"], GOLD, 3],
			["pressed", Color(0.03, 0.05, 0.10, 1.0), col, 2],
		]:
			var st := StyleBoxFlat.new()
			st.bg_color = st_info[1]
			st.border_color = st_info[2]
			st.set_border_width_all(int(st_info[3]))
			st.border_width_bottom = int(st_info[3]) + 2
			st.set_corner_radius_all(12)
			st.shadow_color = Color(0, 0, 0, 0.45)
			st.shadow_size = 4
			st.shadow_offset = Vector2(0, 3)
			btn.add_theme_stylebox_override(st_info[0], st)

		var stripe := ColorRect.new()
		stripe.position = Vector2(10, 10)
		stripe.size = Vector2(7, 52)
		stripe.color = col
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(stripe)

		var title_lbl := Label.new()
		title_lbl.position = Vector2(28, 10)
		title_lbl.size = Vector2(270, 28)
		title_lbl.text = "%s   %s" % [GameState.get_difficulty_name(diff), meta["stars"]]
		title_lbl.add_theme_font_size_override("font_size", 20)
		title_lbl.add_theme_color_override("font_color", col)
		title_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08, 1.0))
		title_lbl.add_theme_constant_override("outline_size", 4)
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(title_lbl)

		var sub_lbl := Label.new()
		sub_lbl.position = Vector2(28, 40)
		sub_lbl.size = Vector2(320, 20)
		sub_lbl.text = str(meta["sub"])
		sub_lbl.add_theme_font_size_override("font_size", 11)
		sub_lbl.add_theme_color_override("font_color", Color(0.84, 0.90, 0.98, 0.92))
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(sub_lbl)

		var mult_lbl := Label.new()
		mult_lbl.position = Vector2(352, 16)
		mult_lbl.size = Vector2(152, 22)
		mult_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		mult_lbl.text = str(meta["mult"])
		mult_lbl.add_theme_font_size_override("font_size", 13)
		mult_lbl.add_theme_color_override("font_color", Color.WHITE)
		mult_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08, 1.0))
		mult_lbl.add_theme_constant_override("outline_size", 3)
		mult_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(mult_lbl)

		var info_lbl := Label.new()
		info_lbl.position = Vector2(352, 40)
		info_lbl.size = Vector2(152, 20)
		info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		info_lbl.text = "8 Pisos · 3 Créditos"
		info_lbl.add_theme_font_size_override("font_size", 11)
		info_lbl.add_theme_color_override("font_color", GOLD)
		info_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(info_lbl)

		var d_copy: int = diff
		btn.pressed.connect(func() -> void:
			_choose_difficulty(d_copy))
		_diff_vbox.add_child(btn)
		_diff_buttons.append(btn)
		_diff_card_ui.append({"mult": mult_lbl, "info": info_lbl})

	var back_tb := TextureButton.new()
	back_tb.custom_minimum_size = Vector2(160, 52)
	back_tb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_tb.pivot_offset = Vector2(80, 26)
	back_tb.focus_mode = Control.FOCUS_ALL
	back_tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	back_tb.ignore_texture_size = true
	back_tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	back_tb.texture_normal = VOLVER_TEX
	back_tb.pressed.connect(_close_difficulty_modal)
	_btn_diff_cancel = back_tb
	_diff_vbox.add_child(back_tb)

	var nav_items: Array = []
	for b in _diff_buttons:
		nav_items.append(b)
	nav_items.append(_btn_diff_cancel)
	GF.wire_vertical(nav_items)


func _open_difficulty_modal() -> void:
	if _p1_idx < 0 or _p1_idx >= _chars.size():
		return
	Sfx.play("ui_click")
	_diff_open = true
	_diff_overlay.visible = true
	var p1_c: CharacterData = _chars[_p1_idx]
	if _is_tag:
		var ally_c: CharacterData = _chars[_partner_idx]
		_diff_title.text = "ELIGE DIFICULTAD · %s + %s" % [p1_c.display_name.to_upper(), ally_c.display_name.to_upper()]
	else:
		_diff_title.text = "ELIGE DIFICULTAD · %s" % p1_c.display_name.to_upper()

	var best: Dictionary = GameState.get_arcade_best(p1_c.id, _is_tag)
	var bscore := int(best.get("score", 0))
	var bmedal := str(best.get("medal", ""))
	if bscore > 0:
		_diff_subtitle.text = "Tu récord actual (%s): %d pts · Medalla %s" % ["2v2" if _is_tag else "1v1", bscore, bmedal]
	else:
		_diff_subtitle.text = "8 pisos con modificadores aleatorios · Sub-Jefe Piso 7 · Jefe Final Piso 8"

	var focus_idx := clampi(GameState.arcade_difficulty - 1, 0, _diff_buttons.size() - 1)
	_diff_buttons[focus_idx].grab_focus()


func _close_difficulty_modal() -> void:
	Sfx.play("ui_click")
	_diff_open = false
	_diff_overlay.visible = false
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()
	_refresh_mode_copy()
	_refresh_card_highlights()


func _choose_difficulty(diff: int) -> void:
	if _p1_idx < 0 or _p1_idx >= _chars.size():
		return
	Sfx.play("ui_click")
	var p1_id: String = _chars[_p1_idx].id
	var ally_id: String = _chars[_partner_idx].id
	_diff_open = false
	_diff_overlay.visible = false
	GameState.start_arcade_run(p1_id, ally_id, _is_tag, clampi(diff, 1, 4))
	SceneTransition.change_scene("res://scenes/arcade_tower.tscn")


func _open_trophies() -> void:
	Sfx.play("ui_click")
	for c in _trophy_list.get_children():
		c.queue_free()
	for t: Dictionary in ArcadeTowerData.TROPHIES:
		var unlocked := GameState.has_arcade_trophy(str(t["id"]))
		var row := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.10, 0.08, 0.24, 0.95) if unlocked else Color(0.04, 0.04, 0.10, 0.85)
		st.border_color = GOLD if unlocked else Color(0.25, 0.28, 0.38, 0.7)
		st.set_border_width_all(2)
		st.set_corner_radius_all(10)
		st.content_margin_left = 16
		st.content_margin_right = 16
		st.content_margin_top = 8
		st.content_margin_bottom = 8
		row.add_theme_stylebox_override("panel", st)

		var lbl := Label.new()
		var status := "DESBLOQUEADO" if unlocked else "BLOQUEADO"
		lbl.text = "%s  %s — %s  [%s]" % [str(t["icon"]), str(t["name"]), str(t["desc"]), status]
		lbl.add_theme_font_size_override("font_size", 15)
		lbl.add_theme_color_override("font_color", GOLD if unlocked else Color(0.55, 0.58, 0.68))
		row.add_child(lbl)
		_trophy_list.add_child(row)
	_trophy_overlay.visible = true
	_btn_close_trophies.grab_focus()


func _close_trophies() -> void:
	Sfx.play("ui_click")
	_trophy_overlay.visible = false
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()


func _go_back_to_menu() -> void:
	Sfx.play("ui_click")
	SceneTransition.change_scene("res://scenes/main_menu.tscn")


func _on_fx_draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_fx_time * 3.2)
	var center := Vector2(640.0, 372.0)
	var accent := _hero_accent

	_fx_canvas.draw_circle(Vector2(640.0, 266.0), 152.0 + pulse * 10.0, Color(accent.r, accent.g, accent.b, 0.10))
	_fx_canvas.draw_circle(Vector2(640.0, 266.0), 104.0, Color(accent.r, accent.g, accent.b, 0.12))

	_fx_canvas.draw_set_transform(center, 0.0, Vector2(1.0, 0.24))
	_fx_canvas.draw_circle(Vector2.ZERO, 132.0 + pulse * 6.0, Color(accent.r, accent.g, accent.b, 0.16))
	_fx_canvas.draw_arc(Vector2.ZERO, 126.0 + pulse * 4.0, 0.0, TAU, 48, Color(accent.r, accent.g, accent.b, 0.78), 4.0)
	_fx_canvas.draw_arc(Vector2.ZERO, 96.0, _fx_time * 0.8, _fx_time * 0.8 + PI * 1.4, 32, Color(CYAN.r, CYAN.g, CYAN.b, 0.58), 2.5)
	_fx_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var slash := PackedVector2Array([
		Vector2(455.0, 382.0),
		Vector2(842.0, 382.0),
		Vector2(822.0, 422.0),
		Vector2(435.0, 422.0),
	])
	_fx_canvas.draw_colored_polygon(slash, Color(0.025, 0.04, 0.10, 0.86))
	_fx_canvas.draw_line(slash[0], slash[1], Color(accent.r, accent.g, accent.b, 0.85), 2.5)
	_fx_canvas.draw_line(slash[2], slash[3], Color(CYAN.r, CYAN.g, CYAN.b, 0.55), 2.0)

	_fx_canvas.draw_line(Vector2(246.0, 504.0), Vector2(278.0, 504.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.45), 2.0)
	_fx_canvas.draw_line(Vector2(246.0, 504.0), Vector2(246.0, 610.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.30), 2.0)
	_fx_canvas.draw_line(Vector2(1002.0, 504.0), Vector2(1034.0, 504.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.45), 2.0)
	_fx_canvas.draw_line(Vector2(1034.0, 504.0), Vector2(1034.0, 610.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.30), 2.0)

	if not _diff_open and not _trophy_overlay.visible:
		GF.draw_sparkles(_fx_canvas, _card_sparkles)


static func _style_pill_btn(btn: Button, bg: Color, border: Color) -> void:
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	var sb_h := sb.duplicate() as StyleBoxFlat
	sb_h.bg_color = bg.lightened(0.18)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_outline_color", Color.BLACK)
	btn.add_theme_constant_override("outline_size", 4)
