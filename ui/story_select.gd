extends Control
## Selector de protagonista para el Modo Historia en estilo Cyber-Hexagonal + tarjetas de dificultad arcade.
## Los nodos visuales principales son editables desde res://scenes/story_select.tscn.

const GF := preload("res://ui/gamepad_focus.gd")
const RosterShared := preload("res://ui/ui_roster_shared.gd")
const HEX_SHADER := preload("res://shaders/hex_portrait.gdshader")
const LOCK_TEX := preload("res://assets/ui/icono_candado.png")
const GLOW_TEX := preload("res://assets/ui/particula_glow.png")
const VOLVER_TEX := preload("res://assets/ui/btn_volver.png")

const GOLD := Color("ffd166")
const CYAN := Color("00e5ff")
const EMERALD := Color("80ed99")
const LOCKED_RED := Color("ff4d6d")
const HEX_UNSEL := Color(0.38, 0.40, 0.48, 0.95)
const HEX_BG_IDLE := Color(0.055, 0.075, 0.145, 0.96)
const HEX_BG_LOCKED := Color(0.035, 0.04, 0.075, 0.96)
const COLS := 6
const HEX_W := 104.0
const HEX_H := 118.0

@onready var _fx_canvas: Control = $FxCanvas
@onready var _btn_volver: TextureButton = $TopBar/BtnVolver
@onready var _sprite_anchor: Node2D = $HeroStage/SpriteAnchor
@onready var _name_banner: Label = $HeroStage/NameBanner
@onready var _locked_hero_badge: Control = $HeroStage/LockedHeroBadge
@onready var _fighter_role: Label = $HeroStage/FighterCard/FighterRole
@onready var _stats_vbox: VBoxContainer = $HeroStage/FighterCard/StatsVBox
@onready var _fighter_domain: Label = $HeroStage/FighterCard/FighterDomain
@onready var _action_prompt: Label = $HeroStage/FighterCard/ActionPrompt
@onready var _status_badge: Label = $HeroStage/RouteCard/StatusBadge
@onready var _route_title: Label = $HeroStage/RouteCard/RouteTitle
@onready var _route_desc: Label = $HeroStage/RouteCard/RouteDesc
@onready var _diff_summary: Label = $HeroStage/RouteCard/DiffSummary
@onready var _roster_grid: Control = $HexRoster

@onready var _diff_overlay: ColorRect = $DifficultyOverlay
@onready var _diff_title: Label = $DifficultyOverlay/DiffPanel/DiffTitle
@onready var _diff_vbox: VBoxContainer = $DifficultyOverlay/DiffPanel/DiffVBox
@onready var _act_overlay: ColorRect = $ActOverlay
@onready var _act_title: Label = $ActOverlay/ActPanel/ActTitle
@onready var _act_vbox: VBoxContainer = $ActOverlay/ActPanel/ActVBox

var _chars: Array = []
var _cursor_idx: int = 0
var _cards: Array[Button] = []
var _hex_materials: Array[ShaderMaterial] = []
var _card_tags: Array[Label] = []
var _stat_bars: Dictionary = {}
var _diff_open: bool = false
var _act_open: bool = false
var _selected_route_id: String = ""
var _diff_buttons: Array[Button] = []
var _diff_card_ui: Array[Dictionary] = []
var _act_buttons: Array[Button] = []
var _act_card_ui: Array[Dictionary] = []
var _btn_diff_cancel: BaseButton
var _btn_act_cancel: BaseButton

var _hero_rig: SpriteRig
var _hero_portrait: Sprite2D
var _pending_preview_dir: String = ""
var _prewarm_queue: Array[String] = []
var _fx_time: float = 0.0
var _hero_accent: Color = CYAN
var _hero_unlocked: bool = true
var _shake_time: float = 0.0
var _card_sparkles: Array[Dictionary] = []
var _sparkle_cd: float = 0.0
var _empty_tex: Texture2D


func _ready() -> void:
	var empty_img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	empty_img.fill(Color(0, 0, 0, 0))
	_empty_tex = ImageTexture.create_from_image(empty_img)

	GameState.story_mode = false
	Sfx.play_bgm("bgm_menu")
	_chars = Roster.get_story_roster()
	_btn_volver.focus_mode = Control.FOCUS_NONE
	_btn_volver.pressed.connect(_go_back_to_menu)
	_fx_canvas.draw.connect(_on_fx_draw)

	var target_hero_id := StoryRoutes.get_route(GameState.story_route_id).get_protagonist_id()
	for i in _chars.size():
		var ch: CharacterData = _chars[i]
		if ch.id == target_hero_id:
			_cursor_idx = i
			break
	for c: CharacterData in _chars:
		var sdir: String = c.sprite_dir
		if not sdir.is_empty() and not SpriteRig.has_preview_cache(sdir) and not (sdir in _prewarm_queue):
			_prewarm_queue.append(sdir)

	_build_stat_bars()
	_build_roster_grid()
	_build_act_modal()
	_build_difficulty_modal()
	GF.attach_glow(_act_overlay)
	GF.attach_glow(_diff_overlay)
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

	if not _diff_open and not _act_open and _cursor_idx >= 0 and _cursor_idx < _cards.size():
		_sparkle_cd -= delta
		if _sparkle_cd <= 0.0:
			_sparkle_cd = 0.07
			_spawn_card_sparkle(_cards[_cursor_idx])
	GF.step_sparkles(_card_sparkles, delta)
	if not _diff_open and not _act_open:
		_fx_canvas.queue_redraw()

	if not _pending_preview_dir.is_empty():
		var frames := SpriteRig.poll_preview_frames(_pending_preview_dir)
		if frames != null:
			_attach_hero_rig(frames)
			_pending_preview_dir = ""

	if not _prewarm_queue.is_empty() and DisplayServer.get_name() != "headless":
		var next_dir := _prewarm_queue[0]
		if SpriteRig.has_preview_cache(next_dir):
			_prewarm_queue.pop_front()
		else:
			var f := SpriteRig.poll_preview_frames(next_dir)
			if f != null:
				_prewarm_queue.pop_front()
			else:
				SpriteRig.request_preview_threaded(next_dir)


func _unhandled_input(event: InputEvent) -> void:
	if SceneTransition._busy:
		return
	if _diff_open:
		if event.is_action_pressed("ui_cancel"):
			_close_difficulty_modal()
			get_viewport().set_input_as_handled()
		return
	if _act_open:
		if event.is_action_pressed("ui_cancel"):
			_close_act_modal()
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_cancel"):
		_go_back_to_menu()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_left"):
		_move_cursor(-1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_move_cursor(1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_move_cursor(0, -1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_move_cursor(0, 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		_on_confirm_character()
		get_viewport().set_input_as_handled()


func _move_cursor(dx: int, dy: int) -> void:
	if _chars.is_empty():
		return
	var total := _chars.size()
	var col := _cursor_idx % COLS
	var row := _cursor_idx / COLS
	var rows := ceili(float(total) / float(COLS))
	if dx != 0:
		col = posmod(col + dx, COLS)
	if dy != 0:
		row = posmod(row + dy, rows)
	var next_idx := clampi(row * COLS + col, 0, total - 1)
	if next_idx != _cursor_idx:
		_set_cursor(next_idx, true)


func _set_cursor(idx: int, play_sfx: bool = true) -> void:
	if idx < 0 or idx >= _chars.size():
		return
	_cursor_idx = idx
	if play_sfx:
		Sfx.play("ui_hover", -4.0)
	_refresh_hero_stage(true)
	_refresh_card_highlights()


func select_character_by_id(char_id: String) -> bool:
	for i in _chars.size():
		var c: CharacterData = _chars[i]
		if c.id == char_id:
			_set_cursor(i, false)
			return true
	return false


func _build_stat_bars() -> void:
	_stat_bars = RosterShared.build_stat_bars(_stats_vbox)


func _update_stat_bars(c: CharacterData, unlocked: bool, animate: bool) -> void:
	RosterShared.update_stat_bars(_stat_bars, c, animate, unlocked)


func _hex_center_for(idx: int) -> Vector2:
	return RosterShared.hex_center_for(idx, COLS, 343.0, 397.0, 80.0, 108.0, 93.0)


func _build_roster_grid() -> void:
	for ch in _roster_grid.get_children():
		ch.queue_free()
	_cards.clear()
	_hex_materials.clear()
	_card_tags.clear()

	for i in _chars.size():
		var c: CharacterData = _chars[i]
		var unlocked := StoryRoutes.has_route(c.id)
		var total := StoryRoutes.get_chapter_count(c.id)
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
		mat.set_shader_parameter("bg_color", HEX_BG_IDLE if unlocked else HEX_BG_LOCKED)
		mat.set_shader_parameter("accent_color", c.accent if unlocked else Color(0.28, 0.30, 0.38, 1.0))
		mat.set_shader_parameter("border_color", GOLD if unlocked else HEX_UNSEL)
		mat.set_shader_parameter("border_width", 0.085)
		mat.set_shader_parameter("uv_zoom", 0.56)
		mat.set_shader_parameter("uv_offset", Vector2(0.22, 0.05))
		mat.set_shader_parameter("glow_strength", 0.34 if unlocked else 0.08)
		_hex_materials.append(mat)

		var port_tex := SpriteRig.get_portrait_texture(c.sprite_dir)
		var tr := TextureRect.new()
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.texture = port_tex if port_tex != null else _empty_tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.material = mat
		tr.modulate = Color.WHITE if unlocked else Color(0.36, 0.38, 0.46, 0.96)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(tr)

		if not unlocked:
			var lock_icon := TextureRect.new()
			lock_icon.position = Vector2(74.0, 72.0)
			lock_icon.size = Vector2(16.0, 16.0)
			lock_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			lock_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			lock_icon.texture = LOCK_TEX
			lock_icon.modulate = Color(1.0, 0.82, 0.88, 0.92)
			lock_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(lock_icon)

		var name_bg := ColorRect.new()
		name_bg.position = Vector2(14.0, HEX_H - 44.0)
		name_bg.size = Vector2(HEX_W - 28.0, 15.0)
		name_bg.color = Color(0.03, 0.04, 0.09, 0.86)
		name_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(name_bg)

		var nm := Label.new()
		nm.text = c.display_name.to_upper()
		nm.position = Vector2(10.0, HEX_H - 45.0)
		nm.size = Vector2(HEX_W - 20.0, 16.0)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.clip_text = true
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nm.add_theme_font_size_override("font_size", 10)
		nm.add_theme_color_override("font_color", Color.WHITE if unlocked else Color(0.60, 0.64, 0.72, 0.90))
		nm.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
		nm.add_theme_constant_override("outline_size", 3)
		card.add_child(nm)

		var tag_pill := Panel.new()
		tag_pill.position = Vector2(23.0, HEX_H - 27.0)
		tag_pill.size = Vector2(HEX_W - 46.0, 13.0)
		tag_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pill_sb := StyleBoxFlat.new()
		pill_sb.bg_color = Color(0.03, 0.08, 0.12, 0.92) if unlocked else Color(0.07, 0.04, 0.08, 0.90)
		pill_sb.border_color = Color(0.35, 0.92, 0.62, 0.70) if unlocked else Color(0.75, 0.40, 0.50, 0.55)
		pill_sb.set_border_width_all(1)
		pill_sb.set_corner_radius_all(6)
		tag_pill.add_theme_stylebox_override("panel", pill_sb)
		card.add_child(tag_pill)

		var tag := Label.new()
		tag.position = Vector2(23.0, HEX_H - 28.0)
		tag.size = Vector2(HEX_W - 46.0, 14.0)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.add_theme_font_size_override("font_size", 8)
		tag.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
		tag.add_theme_constant_override("outline_size", 3)
		if unlocked:
			var acts := StoryRoutes.get_acts_for_character(c.id)
			tag.text = "★ TRILOGÍA" if not acts.is_empty() else ("★ %d CAP." % total)
			tag.add_theme_color_override("font_color", EMERALD)
		else:
			tag.text = "PRÓX."
			tag.add_theme_color_override("font_color", Color(0.85, 0.62, 0.70, 0.92))
		card.add_child(tag)
		_card_tags.append(tag)

		var idx_copy := i
		card.mouse_entered.connect(func() -> void:
			if not _diff_open and not _act_open and _cursor_idx != idx_copy:
				_set_cursor(idx_copy, true))
		card.pressed.connect(func() -> void:
			if not _diff_open and not _act_open:
				_set_cursor(idx_copy, false)
				_on_confirm_character())

		_roster_grid.add_child(card)
		_cards.append(card)


func _refresh_card_highlights() -> void:
	for i in _cards.size():
		var c: CharacterData = _chars[i]
		var unlocked := StoryRoutes.has_route(c.id)
		var card := _cards[i]
		var mat := _hex_materials[i]
		var is_sel := (i == _cursor_idx)

		var b_col := (CYAN if is_sel else GOLD) if unlocked else (LOCKED_RED if is_sel else HEX_UNSEL)
		mat.set_shader_parameter("border_color", b_col)
		mat.set_shader_parameter("border_width", 0.115 if is_sel else 0.085)
		mat.set_shader_parameter("glow_strength", (0.58 if unlocked else 0.24) if is_sel else (0.32 if unlocked else 0.08))

		card.z_index = 6 if is_sel else (2 if unlocked else 0)
		var target_scale := Vector2(1.13, 1.13) if is_sel else (Vector2(1.02, 1.02) if unlocked else Vector2.ONE)
		var target_mod := Color(1.16, 1.16, 1.22, 1.0) if is_sel else Color.WHITE
		if DisplayServer.get_name() == "headless":
			card.scale = target_scale
			card.self_modulate = target_mod
		else:
			var tw := card.create_tween().set_parallel(true)
			tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(card, "scale", target_scale, 0.14)
			tw.tween_property(card, "self_modulate", target_mod, 0.14)
		if is_sel and not _diff_open and not _act_open:
			for k in 5:
				_spawn_card_sparkle(card)


func _spawn_card_sparkle(card: Control) -> void:
	if card == null or _fx_canvas == null:
		return
	var palette := [GOLD, CYAN, Color.WHITE] if _hero_unlocked else [LOCKED_RED, Color(1.0, 0.8, 0.85, 1.0)]
	var r := Rect2(card.global_position - _fx_canvas.global_position, card.size)
	if r.size.x <= 2.0:
		return
	# Spawn sparkles strictly around the outer rim of the hex so they never overlap the portrait face
	var angle := randf_range(-PI * 0.92, -PI * 0.08)
	var rx := r.size.x * 0.52 + randf_range(2.0, 9.0)
	var ry := r.size.y * 0.48 + randf_range(2.0, 9.0)
	var pos := r.get_center() + Vector2(cos(angle) * rx, sin(angle) * ry)
	_card_sparkles.append({
		"pos": pos,
		"vel": Vector2(cos(angle) * randf_range(6.0, 18.0), randf_range(-42.0, -18.0)),
		"age": 0.0,
		"life": randf_range(0.35, 0.60),
		"size": randf_range(4.5, 8.0),
		"rot": randf_range(0.0, PI),
		"color": palette[randi() % palette.size()],
	})
	if _card_sparkles.size() > 28:
		_card_sparkles.pop_front()


func _refresh_hero_stage(animate: bool) -> void:
	if _cursor_idx < 0 or _cursor_idx >= _chars.size():
		return
	var c: CharacterData = _chars[_cursor_idx]
	var unlocked := StoryRoutes.has_route(c.id)
	var route := StoryRoutes.get_route(c.id)
	var total := route.get_chapter_count()

	_hero_accent = c.accent
	_hero_unlocked = unlocked
	var tint := Color.WHITE if unlocked else Color(0.26, 0.28, 0.35, 0.90)

	if SpriteRig.has_preview_cache(c.sprite_dir):
		var frames := SpriteRig.get_preview_frames(c.sprite_dir)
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
		_hero_portrait.texture = SpriteRig.get_portrait_texture(c.sprite_dir)
		_hero_portrait.modulate = tint
		_hero_portrait.visible = true
		_pending_preview_dir = c.sprite_dir
		SpriteRig.request_preview_threaded(c.sprite_dir)

	if _hero_rig != null and _hero_rig.visible:
		_hero_rig.modulate = tint
	if _hero_portrait != null and _hero_portrait.visible:
		_hero_portrait.modulate = tint

	if animate and DisplayServer.get_name() != "headless":
		_sprite_anchor.scale = Vector2(0.92, 0.92)
		var tw := _sprite_anchor.create_tween()
		tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_sprite_anchor, "scale", Vector2.ONE, 0.22)

	var upper_nm := c.display_name.to_upper()
	_name_banner.text = upper_nm
	var fsz := 30 if upper_nm.length() <= 9 else (24 if upper_nm.length() <= 13 else 19)
	_name_banner.add_theme_font_size_override("font_size", fsz)
	_name_banner.add_theme_color_override("font_color", Color.WHITE if unlocked else Color(0.65, 0.68, 0.76, 0.92))
	_locked_hero_badge.visible = not unlocked

	_fighter_role.text = c.display_name.to_upper()
	_fighter_role.add_theme_color_override("font_color", c.accent if unlocked else Color(0.65, 0.68, 0.76, 1.0))
	_update_stat_bars(c, unlocked, animate)
	var dom_name := str(c.domain.get("name", "—")).to_upper()
	_fighter_domain.text = "DOMINIO · %s\nREMATE · %s" % [dom_name, c.fatality_name.to_upper()]

	if unlocked:
		var acts := StoryRoutes.get_acts_for_character(c.id)
		if not acts.is_empty():
			_action_prompt.text = "▶ Pulsa [A] o clic para elegir Parte (1, 2 o 3)."
			_action_prompt.add_theme_color_override("font_color", EMERALD)
			_status_badge.text = "★ TRILOGÍA · PARTE 1 + 2 DISPONIBLES"
			_status_badge.add_theme_color_override("font_color", EMERALD)
			_route_title.text = "Trilogía de Abner (3 Partes)"
			_route_title.add_theme_color_override("font_color", GOLD)
			_route_desc.text = "28 luchadores repartidos en 3 mapas independientes: El Parche (Parte 1), Nuevo Semestre (Parte 2) y Gran Final (Parte 3)."
			var p1_best := _best_act_progress("c1")
			var p2_best := _best_act_progress("c1_p2")
			_diff_summary.text = "• Parte 1 (12 caps): %s\n• Parte 2 (7+1 caps): %s\n• Parte 3 (8 caps): Próximamente" % [p1_best, p2_best]
		else:
			_action_prompt.text = "▶ Pulsa [A] o clic para elegir dificultad y jugar."
			_action_prompt.add_theme_color_override("font_color", EMERALD)
			_status_badge.text = "★ CAMPAÑA DISPONIBLE · %d CAPÍTULOS" % total
			_status_badge.add_theme_color_override("font_color", EMERALD)
			_route_title.text = route.title
			_route_title.add_theme_color_override("font_color", GOLD)
			_route_desc.text = route.subtitle
			var lines: Array[String] = []
			for diff in [1, 2, 3, 4]:
				var done := mini(total, GameState.get_story_completed(c.id, diff))
				var state_txt := "★ COMPLETADA" if done >= total else ("Cap. %d / %d" % [done, total])
				lines.append("• %-9s  %s" % [GameState.get_difficulty_name(diff) + ":", state_txt])
			_diff_summary.text = "\n".join(lines)
	else:
		_action_prompt.text = "Este personaje aún no tiene historia desbloqueable."
		_action_prompt.add_theme_color_override("font_color", LOCKED_RED)
		_status_badge.text = "HISTORIA PRÓXIMAMENTE"
		_status_badge.add_theme_color_override("font_color", LOCKED_RED)
		_route_title.text = "Campaña en desarrollo"
		_route_title.add_theme_color_override("font_color", Color(0.68, 0.72, 0.80, 1.0))
		_route_desc.text = "Los capítulos, escenarios y cinemáticas de %s llegarán en próximas actualizaciones." % c.display_name
		_diff_summary.text = "Sin capítulos disponibles todavía.\nSelecciona un luchador iluminado\npara comenzar tu partida."


func _attach_hero_rig(frames: SpriteFrames) -> void:
	var tint := Color.WHITE if _hero_unlocked else Color(0.26, 0.28, 0.35, 0.90)
	_hero_rig = RosterShared.attach_hero_rig(_sprite_anchor, _hero_rig, _hero_portrait, frames, 0.66, -232.0, tint)


func _best_act_progress(route_id: String) -> String:
	var total := StoryRoutes.get_chapter_count(route_id)
	if total <= 0:
		return "Próximamente"
	var best := 0
	for diff in [1, 2, 3, 4]:
		best = maxi(best, mini(total, GameState.get_story_completed(route_id, diff)))
	return "★ COMPLETADA" if best >= total else ("%d / %d" % [best, total])


func _make_modal_card_style(bg: Color, border: Color, bw: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(bw)
	st.border_width_bottom = bw + 2
	st.set_corner_radius_all(12)
	st.shadow_color = Color(0, 0, 0, 0.45)
	st.shadow_size = 4
	st.shadow_offset = Vector2(0, 3)
	return st


func _variant_for(col: Color) -> String:
	var h := col.h
	if col.s < 0.2:
		return "slate"
	if h > 0.9 or h < 0.03:
		return "red"
	if h < 0.2:
		return "gold"
	if h < 0.5:
		return "green"
	return ""


func _card_tex(variant: String, mod: Color) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load("res://assets/ui/frame_matchcard%s.png" % (("_" + variant) if variant != "" else "")) as Texture2D
	sb.draw_center = false
	sb.texture_margin_left = 20.0
	sb.texture_margin_right = 20.0
	sb.texture_margin_top = 16.0
	sb.texture_margin_bottom = 16.0
	sb.modulate_color = mod
	return sb


func _card_fill(btn: Button, c: Color) -> void:
	var r := ColorRect.new()
	r.color = c
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.offset_left = 7.0
	r.offset_top = 7.0
	r.offset_right = -7.0
	r.offset_bottom = -7.0
	btn.add_child(r)

func _build_act_modal() -> void:
	for ch in _act_vbox.get_children():
		ch.queue_free()
	_act_buttons.clear()
	_act_card_ui.clear()

	var acts := StoryRoutes.get_acts_for_character("c1")
	for i in acts.size():
		var act: Dictionary = acts[i]
		var col: Color = act.get("accent", CYAN)
		var is_open := bool(act.get("unlocked", false))
		var bg := Color(col.r * 0.14 + 0.03, col.g * 0.14 + 0.04, col.b * 0.18 + 0.08, 0.96) if is_open else Color(0.08, 0.05, 0.08, 0.92)
		var bg_hi := Color(col.r * 0.22 + 0.05, col.g * 0.22 + 0.06, col.b * 0.26 + 0.10, 1.0) if is_open else Color(0.11, 0.07, 0.10, 0.96)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(580, 96)
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if is_open else Control.CURSOR_FORBIDDEN
		btn.text = ""
		var av := _variant_for(col) if is_open else "slate"
		btn.add_theme_stylebox_override("normal", _card_tex(av, Color(1, 1, 1, 0.95 if is_open else 0.6)))
		btn.add_theme_stylebox_override("hover", _card_tex(av, Color(1.35, 1.35, 1.35, 1.0) if is_open else Color(1, 0.7, 0.7, 0.8)))
		btn.add_theme_stylebox_override("focus", _card_tex("gold" if is_open else av, Color(1.3, 1.3, 1.3, 1.0)))
		btn.add_theme_stylebox_override("pressed", _card_tex(av, Color(0.75, 0.75, 0.75, 1.0)))
		_card_fill(btn, bg)

		var stripe := ColorRect.new()
		stripe.position = Vector2(12, 12)
		stripe.size = Vector2(8, 70)
		stripe.color = col
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(stripe)

		var tag_lbl := Label.new()
		tag_lbl.position = Vector2(32, 10)
		tag_lbl.size = Vector2(340, 20)
		tag_lbl.text = str(act.get("act_label", ""))
		tag_lbl.add_theme_font_size_override("font_size", 12)
		tag_lbl.add_theme_color_override("font_color", col)
		tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(tag_lbl)

		var title_lbl := Label.new()
		title_lbl.position = Vector2(32, 30)
		title_lbl.size = Vector2(360, 28)
		title_lbl.text = str(act.get("title", ""))
		title_lbl.add_theme_font_size_override("font_size", 20)
		title_lbl.add_theme_color_override("font_color", Color.WHITE if is_open else Color(0.65, 0.68, 0.76, 0.90))
		title_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08, 1.0))
		title_lbl.add_theme_constant_override("outline_size", 4)
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(title_lbl)

		var sub_lbl := Label.new()
		sub_lbl.position = Vector2(32, 60)
		sub_lbl.size = Vector2(375, 24)
		sub_lbl.text = str(act.get("subtitle", ""))
		sub_lbl.clip_text = true
		sub_lbl.add_theme_font_size_override("font_size", 11)
		sub_lbl.add_theme_color_override("font_color", Color(0.84, 0.90, 0.98, 0.92))
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(sub_lbl)

		var prog_lbl := Label.new()
		prog_lbl.position = Vector2(414, 18)
		prog_lbl.size = Vector2(150, 24)
		prog_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		prog_lbl.text = "PRÓXIMAMENTE"
		prog_lbl.add_theme_font_size_override("font_size", 13)
		prog_lbl.add_theme_color_override("font_color", Color.WHITE if is_open else LOCKED_RED)
		prog_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08, 1.0))
		prog_lbl.add_theme_constant_override("outline_size", 3)
		prog_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(prog_lbl)

		var bar := ProgressBar.new()
		bar.position = Vector2(418, 52)
		bar.size = Vector2(144, 14)
		bar.max_value = 12.0
		bar.value = 0.0
		bar.show_percentage = false
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var b_bg := StyleBoxFlat.new()
		b_bg.bg_color = Color(0.03, 0.04, 0.09, 0.92)
		b_bg.set_corner_radius_all(6)
		b_bg.set_border_width_all(2)
		b_bg.border_color = Color(col.r, col.g, col.b, 0.55)
		var b_fill := StyleBoxFlat.new()
		b_fill.bg_color = col
		b_fill.set_corner_radius_all(5)
		bar.add_theme_stylebox_override("background", b_bg)
		bar.add_theme_stylebox_override("fill", b_fill)
		btn.add_child(bar)

		var rid_copy := str(act.get("route_id", ""))
		var open_copy := is_open
		btn.pressed.connect(func() -> void:
			if not open_copy or not StoryRoutes.has_route(rid_copy):
				Sfx.play("ui_hover", -8.0)
				return
			_close_act_modal(false)
			_try_open_difficulty(rid_copy))
		_act_vbox.add_child(btn)
		_act_buttons.append(btn)
		_act_card_ui.append({"route_id": rid_copy, "unlocked": is_open, "prog": prog_lbl, "bar": bar})

	var back_tb := TextureButton.new()
	back_tb.custom_minimum_size = Vector2(160, 52)
	back_tb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_tb.pivot_offset = Vector2(80, 26)
	back_tb.focus_mode = Control.FOCUS_ALL
	back_tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	back_tb.ignore_texture_size = true
	back_tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	back_tb.texture_normal = VOLVER_TEX
	back_tb.pressed.connect(_close_act_modal)
	_btn_act_cancel = back_tb
	_act_vbox.add_child(back_tb)

	var nav_items: Array = []
	for b in _act_buttons:
		nav_items.append(b)
	nav_items.append(_btn_act_cancel)
	GF.wire_vertical(nav_items)


func _build_difficulty_modal() -> void:
	for ch in _diff_vbox.get_children():
		ch.queue_free()
	_diff_buttons.clear()
	_diff_card_ui.clear()

	var diff_meta := {
		1: {"col": Color("22c55e"), "bg": Color(0.05, 0.16, 0.11, 0.96), "bg_hi": Color(0.08, 0.24, 0.16, 1.0), "stars": "★", "sub": "IA relajada · Ideal para seguir la historia"},
		2: {"col": Color("00e5ff"), "bg": Color(0.05, 0.12, 0.24, 0.96), "bg_hi": Color(0.08, 0.19, 0.36, 1.0), "stars": "★★", "sub": "IA equilibrada · Experiencia arcade clásica"},
		3: {"col": Color("ffb703"), "bg": Color(0.18, 0.11, 0.04, 0.96), "bg_hi": Color(0.27, 0.17, 0.06, 1.0), "stars": "★★★", "sub": "IA agresiva · Combos, presión y castigo"},
		4: {"col": Color("ff3366"), "bg": Color(0.20, 0.04, 0.10, 0.96), "bg_hi": Color(0.30, 0.06, 0.15, 1.0), "stars": "★★★★", "sub": "IA despiadada · Solo para leyendas"},
	}

	for diff in [1, 2, 3, 4]:
		var meta: Dictionary = diff_meta[diff]
		var col: Color = meta["col"]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(520, 74)
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.text = ""

		var dv := _variant_for(col)
		btn.add_theme_stylebox_override("normal", _card_tex(dv, Color(1, 1, 1, 0.95)))
		btn.add_theme_stylebox_override("hover", _card_tex(dv, Color(1.35, 1.35, 1.35, 1.0)))
		btn.add_theme_stylebox_override("focus", _card_tex("gold", Color(1.3, 1.3, 1.3, 1.0)))
		btn.add_theme_stylebox_override("pressed", _card_tex(dv, Color(0.75, 0.75, 0.75, 1.0)))
		_card_fill(btn, meta["bg"])
		var stripe := ColorRect.new()
		stripe.position = Vector2(10, 10)
		stripe.size = Vector2(7, 52)
		stripe.color = col
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(stripe)

		var title_lbl := Label.new()
		title_lbl.position = Vector2(28, 10)
		title_lbl.size = Vector2(260, 28)
		title_lbl.text = "%s   %s" % [GameState.get_difficulty_name(diff), meta["stars"]]
		title_lbl.add_theme_font_size_override("font_size", 20)
		title_lbl.add_theme_color_override("font_color", col)
		title_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08, 1.0))
		title_lbl.add_theme_constant_override("outline_size", 4)
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(title_lbl)

		var sub_lbl := Label.new()
		sub_lbl.position = Vector2(28, 40)
		sub_lbl.size = Vector2(310, 20)
		sub_lbl.text = str(meta["sub"])
		sub_lbl.add_theme_font_size_override("font_size", 11)
		sub_lbl.add_theme_color_override("font_color", Color(0.84, 0.90, 0.98, 0.92))
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(sub_lbl)

		var prog_lbl := Label.new()
		prog_lbl.position = Vector2(352, 12)
		prog_lbl.size = Vector2(152, 24)
		prog_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		prog_lbl.text = "Cap. 0 / 12"
		prog_lbl.add_theme_font_size_override("font_size", 14)
		prog_lbl.add_theme_color_override("font_color", Color.WHITE)
		prog_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08, 1.0))
		prog_lbl.add_theme_constant_override("outline_size", 3)
		prog_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(prog_lbl)

		var bar := ProgressBar.new()
		bar.position = Vector2(360, 44)
		bar.size = Vector2(144, 12)
		bar.max_value = 12.0
		bar.value = 0.0
		bar.show_percentage = false
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var b_bg := StyleBoxFlat.new()
		b_bg.bg_color = Color(0.03, 0.04, 0.09, 0.92)
		b_bg.set_corner_radius_all(6)
		b_bg.set_border_width_all(2)
		b_bg.border_color = Color(col.r, col.g, col.b, 0.55)
		var b_fill := StyleBoxFlat.new()
		b_fill.bg_color = col
		b_fill.set_corner_radius_all(5)
		bar.add_theme_stylebox_override("background", b_bg)
		bar.add_theme_stylebox_override("fill", b_fill)
		btn.add_child(bar)

		var d_copy: int = diff
		btn.pressed.connect(func() -> void:
			_choose_difficulty(d_copy))
		_diff_vbox.add_child(btn)
		_diff_buttons.append(btn)
		_diff_card_ui.append({"prog": prog_lbl, "bar": bar})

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


func _on_confirm_character() -> void:
	if _cursor_idx < 0 or _cursor_idx >= _chars.size():
		return
	var c: CharacterData = _chars[_cursor_idx]
	if not StoryRoutes.has_route(c.id):
		Sfx.play("ui_hover", -8.0)
		_shake_time = 0.25
		return
	var acts := StoryRoutes.get_acts_for_character(c.id)
	if not acts.is_empty():
		_open_act_modal(c)
	else:
		_try_open_difficulty(c.id)


func _open_act_modal(c: CharacterData) -> void:
	Sfx.play("ui_click")
	_act_open = true
	_act_overlay.visible = true
	_act_title.text = "TRILOGÍA DE %s · ELIGE PARTE" % c.display_name.to_upper()
	var focus_idx := 0
	for i in _act_card_ui.size():
		var item: Dictionary = _act_card_ui[i]
		var rid := str(item["route_id"])
		var is_open := bool(item["unlocked"]) and StoryRoutes.has_route(rid)
		var prog_lbl: Label = item["prog"]
		var bar: ProgressBar = item["bar"]
		if is_open:
			var total := maxi(1, StoryRoutes.get_chapter_count(rid))
			var best := 0
			for diff in [1, 2, 3, 4]:
				best = maxi(best, mini(total, GameState.get_story_completed(rid, diff)))
			prog_lbl.text = "★ COMPLETADA" if best >= total else ("Mejor: %d / %d" % [best, total])
			bar.max_value = float(total)
			bar.value = float(best)
			if GameState.story_route_id == rid:
				focus_idx = i
		else:
			prog_lbl.text = "PRÓXIMAMENTE"
			bar.max_value = 8.0
			bar.value = 0.0
	_act_buttons[focus_idx].grab_focus()


func _close_act_modal(play_sfx: bool = true) -> void:
	if play_sfx:
		Sfx.play("ui_click")
	_act_open = false
	_act_overlay.visible = false
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()


func _try_open_difficulty(route_id: String = "") -> void:
	if _cursor_idx < 0 or _cursor_idx >= _chars.size():
		return
	var c: CharacterData = _chars[_cursor_idx]
	var rid := route_id if not route_id.is_empty() else c.id
	if not StoryRoutes.has_route(rid):
		Sfx.play("ui_hover", -8.0)
		_shake_time = 0.25
		return

	Sfx.play("ui_click")
	_selected_route_id = rid
	_diff_open = true
	_diff_overlay.visible = true
	var r := StoryRoutes.get_route(rid)
	var act_suffix := (" · " + r.act_label) if not r.act_label.is_empty() else ""
	_diff_title.text = "ELIGE DIFICULTAD · %s%s" % [c.display_name.to_upper(), act_suffix]
	var total := maxi(1, StoryRoutes.get_chapter_count(rid))
	for i in _diff_buttons.size():
		var diff := i + 1
		var done := mini(total, GameState.get_story_completed(rid, diff))
		var ui: Dictionary = _diff_card_ui[i]
		var prog_lbl: Label = ui["prog"]
		var bar: ProgressBar = ui["bar"]
		prog_lbl.text = "★ COMPLETADA" if done >= total else ("Cap. %d / %d" % [done, total])
		bar.max_value = float(total)
		bar.value = float(done)

	var focus_idx := clampi(GameState.story_difficulty - 1, 0, _diff_buttons.size() - 1)
	_diff_buttons[focus_idx].grab_focus()


func _close_difficulty_modal() -> void:
	Sfx.play("ui_click")
	_diff_open = false
	_diff_overlay.visible = false
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()
	if _cursor_idx >= 0 and _cursor_idx < _chars.size():
		var c: CharacterData = _chars[_cursor_idx]
		if not StoryRoutes.get_acts_for_character(c.id).is_empty() and _selected_route_id != "":
			_open_act_modal(c)


func _choose_difficulty(diff: int) -> void:
	if SceneTransition._busy or _cursor_idx < 0 or _cursor_idx >= _chars.size():
		return
	var c: CharacterData = _chars[_cursor_idx]
	var rid := _selected_route_id if not _selected_route_id.is_empty() else c.id
	if not StoryRoutes.has_route(rid):
		return
	Sfx.play("ui_click")
	GameState.story_route_id = rid
	GameState.story_difficulty = clampi(diff, 1, 4)
	GameState.save_story_progress()
	_diff_open = false
	_diff_overlay.visible = false
	SceneTransition.change_scene("res://scenes/story_hub.tscn")


func _go_back_to_menu() -> void:
	if SceneTransition._busy:
		return
	Sfx.play("ui_click")
	SceneTransition.change_scene("res://scenes/main_menu.tscn")


func _on_fx_draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_fx_time * 3.2)
	var center := Vector2(640.0, 356.0)
	var accent := _hero_accent if _hero_unlocked else Color(0.32, 0.36, 0.45, 1.0)

	# Spotlight detrás del protagonista
	_fx_canvas.draw_circle(Vector2(640.0, 266.0), 152.0 + pulse * 10.0, Color(accent.r, accent.g, accent.b, 0.09 if _hero_unlocked else 0.03))
	_fx_canvas.draw_circle(Vector2(640.0, 266.0), 104.0, Color(accent.r, accent.g, accent.b, 0.11 if _hero_unlocked else 0.04))

	# Pedestal futurista bajo el personaje
	_fx_canvas.draw_set_transform(center, 0.0, Vector2(1.0, 0.24))
	_fx_canvas.draw_circle(Vector2.ZERO, 132.0 + pulse * 6.0, Color(accent.r, accent.g, accent.b, 0.16 if _hero_unlocked else 0.07))
	_fx_canvas.draw_arc(Vector2.ZERO, 126.0 + pulse * 4.0, 0.0, TAU, 48, Color(accent.r, accent.g, accent.b, 0.75 if _hero_unlocked else 0.26), 4.0)
	_fx_canvas.draw_arc(Vector2.ZERO, 96.0, _fx_time * 0.8, _fx_time * 0.8 + PI * 1.4, 32, Color(CYAN.r, CYAN.g, CYAN.b, 0.55 if _hero_unlocked else 0.18), 2.5)
	_fx_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Líneas guía sutiles flanqueando el panal hexagonal inferior
	_fx_canvas.draw_line(Vector2(246.0, 504.0), Vector2(278.0, 504.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.45), 2.0)
	_fx_canvas.draw_line(Vector2(246.0, 504.0), Vector2(246.0, 610.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.30), 2.0)
	_fx_canvas.draw_line(Vector2(1002.0, 504.0), Vector2(1034.0, 504.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.45), 2.0)
	_fx_canvas.draw_line(Vector2(1034.0, 504.0), Vector2(1034.0, 610.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.30), 2.0)

	# Destellos ("brillitos") subiendo desde el hexágono seleccionado
	if not _diff_open and not _act_open:
		GF.draw_sparkles(_fx_canvas, _card_sparkles)
