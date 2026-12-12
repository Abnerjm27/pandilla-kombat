extends Control
## Pantalla de configuración e inscripción de jugadores para el Modo Torneo.
## Selector hexagonal con ShaderMaterial, SpriteRig animado en vivo y navegación completa por mando.

const GF := preload("res://ui/gamepad_focus.gd")
const RosterShared := preload("res://ui/ui_roster_shared.gd")
const ChromeHelper := preload("res://ui/ui_chrome_helper.gd")
const GLOW_TEX := preload("res://assets/ui/particula_glow.png")
const HEX_SHADER := preload("res://shaders/hex_portrait.gdshader")

const GOLD := Color("ffd166")
const CYAN := Color("00e5ff")
const EMERALD := Color("80ed99")
const CREAM := Color("fff5d6")
const HEX_UNSEL := Color(0.38, 0.42, 0.56, 0.95)
const HEX_BG_IDLE := Color(0.055, 0.075, 0.145, 0.96)

const HEX_COLS := 9
const HEX_W := 50.0
const HEX_H := 58.0
const HEX_STEP_X := 50.0
const HEX_STEP_Y := 52.0

@onready var _glow_canvas: Control = $GlowCanvas
@onready var _btn_volver: TextureButton = $TopBar/BtnVolver
@onready var _title_lbl: Label = $TopBar/TitleLabel
@onready var _hint_lbl: Label = $TopBar/HintLabel
@onready var _btn_hall: TextureButton = $TopBar/BtnHall

@onready var _btn_hum_minus5: Button = $LeftPanel/ConfigVBox/HumRow/BtnHumMinus5
@onready var _btn_hum_minus: Button = $LeftPanel/ConfigVBox/HumRow/BtnHumMinus
@onready var _hum_count_lbl: Label = $LeftPanel/ConfigVBox/HumRow/HumCountLbl
@onready var _btn_hum_plus: Button = $LeftPanel/ConfigVBox/HumRow/BtnHumPlus
@onready var _btn_hum_plus5: Button = $LeftPanel/ConfigVBox/HumRow/BtnHumPlus5
@onready var _mobile_lock_lbl: Label = $LeftPanel/ConfigVBox/MobileLockLbl

@onready var _btn_mode_with_ai: Button = $LeftPanel/ConfigVBox/AiModeRow/BtnModeWithAi
@onready var _btn_mode_no_ai: Button = $LeftPanel/ConfigVBox/AiModeRow/BtnModeNoAi

@onready var _btn_size4: Button = $LeftPanel/ConfigVBox/SizeRow/BtnSize4
@onready var _btn_size8: Button = $LeftPanel/ConfigVBox/SizeRow/BtnSize8
@onready var _btn_size16: Button = $LeftPanel/ConfigVBox/SizeRow/BtnSize16
@onready var _btn_size32: Button = $LeftPanel/ConfigVBox/SizeRow/BtnSize32
@onready var _btn_size64: Button = $LeftPanel/ConfigVBox/SizeRow/BtnSize64
@onready var _bracket_summary_lbl: Label = $LeftPanel/ConfigVBox/BracketSummaryLbl

@onready var _btn_bo3: Button = $LeftPanel/ConfigVBox/FormatRow/BtnFormatBo3
@onready var _btn_bo1: Button = $LeftPanel/ConfigVBox/FormatRow/BtnFormatBo1

@onready var _btn_diff1: Button = $LeftPanel/ConfigVBox/DiffGrid/BtnDiff1
@onready var _btn_diff2: Button = $LeftPanel/ConfigVBox/DiffGrid/BtnDiff2
@onready var _btn_diff3: Button = $LeftPanel/ConfigVBox/DiffGrid/BtnDiff3
@onready var _btn_diff4: Button = $LeftPanel/ConfigVBox/DiffGrid/BtnDiff4

@onready var _btn_stage_prev: Button = $LeftPanel/ConfigVBox/StageRow/BtnStagePrev
@onready var _stage_name_lbl: Label = $LeftPanel/ConfigVBox/StageRow/StageNameLbl
@onready var _btn_stage_next: Button = $LeftPanel/ConfigVBox/StageRow/BtnStageNext
@onready var _shuffle_check: CheckBox = $LeftPanel/ConfigVBox/ShuffleCheck

@onready var _reg_header_lbl: Label = $CenterPanel/RegHeaderLbl
@onready var _name_input: LineEdit = $CenterPanel/NameInput
@onready var _pedestal: Polygon2D = $CenterPanel/HeroPreview/Pedestal
@onready var _sprite_anchor: Node2D = $CenterPanel/HeroPreview/SpriteAnchor
@onready var _fallback_portrait: TextureRect = $CenterPanel/HeroPreview/FallbackPortrait
@onready var _selected_char_name: Label = $CenterPanel/HeroPreview/SelectedCharName
@onready var _stats_vbox: VBoxContainer = $CenterPanel/HeroPreview/StatsVBox
@onready var _domain_label: Label = $CenterPanel/HeroPreview/DomainLabel
@onready var _btn_random_char: TextureButton = $CenterPanel/HeroPreview/BtnRandomChar
@onready var _hex_roster: Control = $CenterPanel/HexRoster
@onready var _btn_prev_player: Button = $CenterPanel/NavRow/BtnPrevPlayer
@onready var _btn_next_player: Button = $CenterPanel/NavRow/BtnNextPlayer

@onready var _roster_list_title: Label = $RightPanel/RosterListTitle
@onready var _players_vbox: VBoxContainer = $RightPanel/PlayersScroll/PlayersVBox
@onready var _ai_summary_lbl: Label = $RightPanel/AiSummaryLbl
@onready var _btn_iniciar: TextureButton = $RightPanel/BtnIniciar

@onready var _hall_overlay: ColorRect = $HallOverlay
@onready var _hall_empty_lbl: Label = $HallOverlay/HallPanel/HallEmptyLbl
@onready var _hall_vbox: VBoxContainer = $HallOverlay/HallPanel/HallScroll/HallVBox
@onready var _btn_clear_hall: TextureButton = $HallOverlay/HallPanel/BtnClearHall
@onready var _btn_close_hall: TextureButton = $HallOverlay/HallPanel/BtnCloseHall

var _chars: Array = []
var _roster_btns: Array[Button] = []
var _hex_materials: Array[ShaderMaterial] = []
var _hex_tags: Array[Label] = []
var _player_btns: Array[Button] = []
var _stat_bars: Dictionary = {}
var _particles: Array[Dictionary] = []
var _fx_t: float = 0.0
var _empty_tex: Texture2D = null

var _hero_rig: SpriteRig = null
var _pending_hero_dir: String = ""
var _prewarm_queue: Array[String] = []
var _preview_char_id: String = "c1"

var _human_count: int = 4
var _no_ai: bool = false
var _bracket_size: int = 4
var _wins_needed: int = 2
var _difficulty: int = 2
var _stage_idx: int = 0
var _active_slot: int = 0
var _entries: Array[Dictionary] = []


func _ready() -> void:
	var empty_img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	empty_img.fill(Color(0, 0, 0, 0))
	_empty_tex = ImageTexture.create_from_image(empty_img)

	GameState.story_mode = false
	GameState.arcade_mode = false
	GameState.tournament_mode = false
	Sfx.play_bgm("bgm_menu")
	GF.attach_glow(self)

	_glow_canvas.draw.connect(_on_glow_draw)
	_particles = ChromeHelper.init_glow_particles(20, Vector2(-32.0, -12.0), Vector2(0.22, 0.64))

	_chars = Roster.get_all()
	for c: CharacterData in _chars:
		if not c.sprite_dir.is_empty() and not SpriteRig.has_preview_cache(c.sprite_dir) and not (c.sprite_dir in _prewarm_queue):
			_prewarm_queue.append(c.sprite_dir)

	var can_2p := GameState.can_play_local_2p() or TournamentLan.is_host()
	if not can_2p:
		_human_count = 1
		_no_ai = false
		_bracket_size = 4
		_mobile_lock_lbl.visible = true
		_btn_hum_minus5.disabled = true
		_btn_hum_minus.disabled = true
		_btn_hum_plus.disabled = true
		_btn_hum_plus5.disabled = true
	else:
		_human_count = 4
		_bracket_size = 4

	_ensure_entries_size()
	_build_stat_bars()
	_build_roster_cards()
	_wire_controls()
	if not TournamentLan.stations_changed.is_connected(_on_lan_stations_changed):
		TournamentLan.stations_changed.connect(_on_lan_stations_changed)
	_refresh_all()
	_refresh_lan_header()
	_focus_active_hex()


func _process(delta: float) -> void:
	_fx_t += delta
	ChromeHelper.step_glow_particles(_particles, _fx_t, delta, 64.0)
	_glow_canvas.queue_redraw()

	if not _pending_hero_dir.is_empty():
		var frames := SpriteRig.poll_preview_frames(_pending_hero_dir)
		if frames != null:
			_attach_hero_rig(frames)
			_pending_hero_dir = ""
	elif DisplayServer.get_name() != "headless" and not _prewarm_queue.is_empty():
		var nxt_dir: String = _prewarm_queue[0]
		if SpriteRig.has_preview_cache(nxt_dir):
			_prewarm_queue.remove_at(0)
		else:
			var pf := SpriteRig.poll_preview_frames(nxt_dir)
			if pf != null:
				_prewarm_queue.remove_at(0)
			else:
				SpriteRig.request_preview_threaded(nxt_dir)


func _on_glow_draw() -> void:
	ChromeHelper.draw_glow_particles(_glow_canvas, _particles, GLOW_TEX, Color(1.0, 0.85, 0.45, 1.0))


func _ensure_entries_size() -> void:
	while _entries.size() < maxi(16, _human_count):
		var idx := _entries.size()
		var c: CharacterData = _chars[idx % _chars.size()] if not _chars.is_empty() else null
		_entries.append({
			"name": "",
			"char_id": c.id if c != null else "c1",
		})


func _wire_controls() -> void:
	_wire_tex_btn(_btn_volver, func() -> void:
		if SceneTransition._busy:
			return
		if TournamentLan.is_lan_active():
			TournamentLan.stop_all()
		SceneTransition.change_scene("res://scenes/main_menu.tscn"))

	_wire_tex_btn(_btn_random_char, _pick_random_for_active)

	_wire_tex_btn(_btn_hall, _open_hall)
	_wire_tex_btn(_btn_close_hall, func() -> void:
		_hall_overlay.visible = false
		_focus_active_hex())
	_wire_tex_btn(_btn_clear_hall, func() -> void:
		GameState.clear_tournament_hall_of_fame()
		_refresh_hall_list()
		_btn_close_hall.grab_focus())

	_btn_hum_minus5.pressed.connect(func() -> void:
		if not (GameState.can_play_local_2p() or TournamentLan.is_host()):
			return
		Sfx.play("ui_click")
		_save_current_name()
		_human_count = maxi(1, _human_count - 5)
		if _human_count < 2:
			_no_ai = false
		_active_slot = clampi(_active_slot, 0, _human_count - 1)
		_refresh_all())
	_btn_hum_minus.pressed.connect(func() -> void:
		if not (GameState.can_play_local_2p() or TournamentLan.is_host()):
			return
		Sfx.play("ui_click")
		_save_current_name()
		_human_count = maxi(1, _human_count - 1)
		if _human_count < 2:
			_no_ai = false
		_active_slot = clampi(_active_slot, 0, _human_count - 1)
		_refresh_all())
	_btn_hum_plus.pressed.connect(func() -> void:
		if not (GameState.can_play_local_2p() or TournamentLan.is_host()):
			return
		Sfx.play("ui_click")
		_save_current_name()
		_human_count += 1
		_ensure_entries_size()
		_bracket_size = TournamentData.normalize_bracket_size(_bracket_size, _human_count, _no_ai)
		_refresh_all())
	_btn_hum_plus5.pressed.connect(func() -> void:
		if not (GameState.can_play_local_2p() or TournamentLan.is_host()):
			return
		Sfx.play("ui_click")
		_save_current_name()
		_human_count += 5
		_ensure_entries_size()
		_bracket_size = TournamentData.normalize_bracket_size(_bracket_size, _human_count, _no_ai)
		_refresh_all())

	_btn_mode_with_ai.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_no_ai = false
		_bracket_size = TournamentData.normalize_bracket_size(_bracket_size, _human_count, false)
		_refresh_config_buttons())
	_btn_mode_no_ai.pressed.connect(func() -> void:
		if _human_count < 2:
			return
		Sfx.play("ui_click")
		_no_ai = true
		_bracket_size = TournamentData.min_bracket_size(_human_count, true)
		_refresh_config_buttons())

	_btn_size4.pressed.connect(func() -> void: _set_bracket_size(4))
	_btn_size8.pressed.connect(func() -> void: _set_bracket_size(8))
	_btn_size16.pressed.connect(func() -> void: _set_bracket_size(16))
	_btn_size32.pressed.connect(func() -> void: _set_bracket_size(32))
	_btn_size64.pressed.connect(func() -> void: _set_bracket_size(64))

	_btn_bo3.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_wins_needed = 2
		_refresh_config_buttons())
	_btn_bo1.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_wins_needed = 1
		_refresh_config_buttons())

	var diff_btns: Array[Button] = [_btn_diff1, _btn_diff2, _btn_diff3, _btn_diff4]
	for i in diff_btns.size():
		var lvl := i + 1
		diff_btns[i].pressed.connect(func() -> void:
			Sfx.play("ui_click")
			_difficulty = lvl
			_refresh_config_buttons())

	_btn_stage_prev.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_stage_idx = (_stage_idx - 1 + GameState.VERSUS_STAGES.size()) % GameState.VERSUS_STAGES.size()
		_refresh_stage_label())
	_btn_stage_next.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_stage_idx = (_stage_idx + 1) % GameState.VERSUS_STAGES.size()
		_refresh_stage_label())

	_name_input.text_changed.connect(func(new_text: String) -> void:
		_entries[_active_slot]["name"] = new_text
		_refresh_player_list_texts())
	_name_input.text_submitted.connect(func(_t: String) -> void:
		_name_input.release_focus()
		_focus_active_hex())
	_name_input.gui_input.connect(func(ev: InputEvent) -> void:
		if ev.is_action_pressed("ui_down") or ev.is_action_pressed("ui_cancel"):
			_name_input.release_focus()
			_focus_active_hex()
			get_viewport().set_input_as_handled())

	_btn_prev_player.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_prev_player_slot())
	_btn_next_player.pressed.connect(func() -> void:
		_advance_player_slot())

	ArcadeButtonStyle.apply(_btn_hum_minus5, "blue", -1, true)
	ArcadeButtonStyle.apply(_btn_hum_minus, "blue", -1, true)
	ArcadeButtonStyle.apply(_btn_hum_plus, "blue", -1, true)
	ArcadeButtonStyle.apply(_btn_hum_plus5, "blue", -1, true)
	ArcadeButtonStyle.apply(_btn_stage_prev, "blue", -1, true)
	ArcadeButtonStyle.apply(_btn_stage_next, "blue", -1, true)
	ArcadeButtonStyle.apply(_btn_prev_player, "blue")
	ArcadeButtonStyle.apply(_btn_next_player, "green")

	_wire_tex_btn(_btn_iniciar, _start_tournament)


func _unhandled_input(event: InputEvent) -> void:
	if _hall_overlay.visible:
		if event.is_action_pressed("ui_cancel"):
			Sfx.play("ui_click")
			_hall_overlay.visible = false
			_focus_active_hex()
			get_viewport().set_input_as_handled()
		return

	if event is InputEventJoypadButton and event.pressed and not _name_input.has_focus():
		match event.button_index:
			JOY_BUTTON_LEFT_SHOULDER:
				Sfx.play("ui_click")
				_prev_player_slot()
				get_viewport().set_input_as_handled()
				return
			JOY_BUTTON_RIGHT_SHOULDER:
				Sfx.play("ui_click")
				_next_player_slot_only()
				get_viewport().set_input_as_handled()
				return
			JOY_BUTTON_Y:
				Sfx.play("ui_click")
				_pick_random_for_active()
				get_viewport().set_input_as_handled()
				return
			JOY_BUTTON_START:
				_start_tournament()
				get_viewport().set_input_as_handled()
				return

	if event.is_action_pressed("ui_cancel"):
		Sfx.play("ui_click")
		if TournamentLan.is_lan_active():
			TournamentLan.stop_all()
		SceneTransition.change_scene("res://scenes/main_menu.tscn")
		get_viewport().set_input_as_handled()


func _pick_random_for_active() -> void:
	if _chars.is_empty():
		return
	var ridx := randi() % _chars.size()
	var c: CharacterData = _chars[ridx]
	_entries[_active_slot]["char_id"] = c.id
	_preview_char_id = c.id
	_refresh_active_editor()
	_refresh_player_list_texts()
	if ridx < _roster_btns.size():
		_roster_btns[ridx].grab_focus()


func _prev_player_slot() -> void:
	_save_current_name()
	_active_slot = (_active_slot - 1 + _human_count) % _human_count
	_refresh_active_editor()
	_refresh_player_list_styles()
	_focus_active_hex()


func _next_player_slot_only() -> void:
	_save_current_name()
	_active_slot = (_active_slot + 1) % _human_count
	_refresh_active_editor()
	_refresh_player_list_styles()
	_focus_active_hex()


func _set_bracket_size(sz: int) -> void:
	if _no_ai or sz < TournamentData.min_bracket_size(_human_count, false):
		return
	Sfx.play("ui_click")
	_bracket_size = sz
	_refresh_config_buttons()


func _save_current_name() -> void:
	if _active_slot >= 0 and _active_slot < _entries.size():
		_entries[_active_slot]["name"] = _name_input.text


func _advance_player_slot() -> void:
	_save_current_name()
	if _active_slot + 1 < _human_count:
		Sfx.play("ui_click")
		_active_slot += 1
		_refresh_active_editor()
		_refresh_player_list_styles()
		_focus_active_hex()
	else:
		_start_tournament()


func _build_stat_bars() -> void:
	_stat_bars = RosterShared.build_stat_bars(_stats_vbox, Vector2(48.0, 16.0), Vector2(38.0, 16.0), 12.0)


func _update_stat_bars(c: CharacterData, animate: bool) -> void:
	RosterShared.update_stat_bars(_stat_bars, c, animate, true, 0.20)


func _hex_center_for(idx: int) -> Vector2:
	return RosterShared.hex_center_for(idx, HEX_COLS, 42.0, 67.0, 56.0, HEX_STEP_X, HEX_STEP_Y)


func _build_roster_cards() -> void:
	for ch in _hex_roster.get_children():
		ch.queue_free()
	_roster_btns.clear()
	_hex_materials.clear()
	_hex_tags.clear()

	for i in _chars.size():
		var c: CharacterData = _chars[i]
		var center_pos := _hex_center_for(i)
		var sz := Vector2(HEX_W, HEX_H)

		var card := Button.new()
		card.position = center_pos - sz * 0.5
		card.size = sz
		card.custom_minimum_size = sz
		card.pivot_offset = Vector2(HEX_W * 0.5, HEX_H * 0.80)
		card.focus_mode = Control.FOCUS_ALL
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
		mat.set_shader_parameter("border_color", HEX_UNSEL)
		mat.set_shader_parameter("border_width", 0.085)
		mat.set_shader_parameter("uv_zoom", 0.44)
		mat.set_shader_parameter("uv_offset", Vector2(0.28, 0.04))
		mat.set_shader_parameter("glow_strength", 0.30)
		_hex_materials.append(mat)

		var port_tex := SpriteRig.get_portrait_texture(c.sprite_dir)
		var tr := TextureRect.new()
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.texture = port_tex if port_tex != null else _empty_tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.material = mat
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(tr)

		var tag := Label.new()
		tag.position = Vector2(10.0, 9.0)
		tag.size = Vector2(HEX_W - 20.0, 14.0)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.add_theme_font_size_override("font_size", 9)
		tag.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
		tag.add_theme_constant_override("outline_size", 4)
		card.add_child(tag)
		_hex_tags.append(tag)

		var idx_copy := i
		var cid := c.id
		card.mouse_entered.connect(func() -> void:
			if not _hall_overlay.visible:
				if not card.has_focus():
					card.grab_focus()
				_on_hex_hovered(idx_copy, true))
		card.focus_entered.connect(func() -> void:
			_on_hex_hovered(idx_copy, false))
		card.pressed.connect(func() -> void:
			Sfx.play("ui_click")
			_entries[_active_slot]["char_id"] = cid
			_preview_char_id = cid
			_refresh_active_editor()
			_refresh_player_list_texts())

		card.set_meta("char_id", cid)
		card.set_meta("accent", c.accent)
		_hex_roster.add_child(card)
		_roster_btns.append(card)


func _on_hex_hovered(idx: int, play_sfx: bool) -> void:
	if idx < 0 or idx >= _chars.size():
		return
	var c: CharacterData = _chars[idx]
	if play_sfx:
		Sfx.play("ui_hover", -5.0)
	_preview_char_id = c.id
	_refresh_hero_preview(c, true)
	_refresh_hex_highlights()


func _refresh_hero_preview(c: CharacterData, animate: bool) -> void:
	if c == null:
		return
	var upper_nm := c.display_name.to_upper()
	_selected_char_name.text = upper_nm
	var fsz := 22 if upper_nm.length() <= 9 else (18 if upper_nm.length() <= 13 else 15)
	_selected_char_name.add_theme_font_size_override("font_size", fsz)
	_selected_char_name.add_theme_color_override("font_color", Color.WHITE)
	_pedestal.color = Color(c.accent.r, c.accent.g, c.accent.b, 0.36)
	var dom_name := str(c.domain.get("name", "Expansión"))
	_domain_label.text = "Dominio: %s" % dom_name
	_update_stat_bars(c, animate)

	_fallback_portrait.texture = SpriteRig.get_portrait_texture(c.sprite_dir)
	_request_hero_rig(c.sprite_dir)


func _request_hero_rig(sprite_dir: String) -> void:
	if sprite_dir.is_empty():
		_fallback_portrait.visible = true
		return
	if SpriteRig.has_preview_cache(sprite_dir):
		_pending_hero_dir = ""
		_attach_hero_rig(SpriteRig.get_preview_frames(sprite_dir))
	elif DisplayServer.get_name() != "headless":
		_fallback_portrait.visible = true
		if _hero_rig != null:
			_hero_rig.visible = false
		_pending_hero_dir = sprite_dir
		SpriteRig.request_preview_threaded(sprite_dir)
	else:
		_fallback_portrait.visible = true


func _attach_hero_rig(frames: SpriteFrames) -> void:
	if frames == null:
		_fallback_portrait.visible = true
		return
	_hero_rig = RosterShared.attach_hero_rig(_sprite_anchor, _hero_rig, _fallback_portrait, frames, 0.42)


func _focus_active_hex() -> void:
	var cid := str(_entries[_active_slot].get("char_id", "c1"))
	for i in _roster_btns.size():
		if str(_roster_btns[i].get_meta("char_id", "")) == cid:
			_roster_btns[i].grab_focus()
			return
	if not _roster_btns.is_empty():
		_roster_btns[0].grab_focus()


func _rebuild_player_list() -> void:
	for ch in _players_vbox.get_children():
		ch.queue_free()
	_player_btns.clear()

	for i in _human_count:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(224, 44)
		btn.text = ""
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var row := HBoxContainer.new()
		row.name = "TicketRow"
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 6.0
		row.offset_top = 4.0
		row.offset_right = -6.0
		row.offset_bottom = -4.0
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 8)
		btn.add_child(row)

		var accent_bar := ColorRect.new()
		accent_bar.name = "AccentBar"
		accent_bar.custom_minimum_size = Vector2(4, 36)
		accent_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(accent_bar)

		var seed_lbl := Label.new()
		seed_lbl.name = "SeedLbl"
		seed_lbl.custom_minimum_size = Vector2(28, 36)
		seed_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		seed_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		seed_lbl.add_theme_font_size_override("font_size", 12)
		seed_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		seed_lbl.add_theme_constant_override("outline_size", 3)
		seed_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(seed_lbl)

		var port_frame := PanelContainer.new()
		port_frame.name = "PortFrame"
		port_frame.custom_minimum_size = Vector2(36, 36)
		port_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pf_tex := StyleBoxTexture.new()
		if ResourceLoader.exists("res://assets/ui/hud_portrait_p1.png"):
			pf_tex.texture = load("res://assets/ui/hud_portrait_p1.png") as Texture2D
			pf_tex.content_margin_left = 4.0
			pf_tex.content_margin_right = 4.0
			pf_tex.content_margin_top = 4.0
			pf_tex.content_margin_bottom = 4.0
			port_frame.add_theme_stylebox_override("panel", pf_tex)
		var port := TextureRect.new()
		port.name = "Portrait"
		port.custom_minimum_size = Vector2(28, 28)
		port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		port.mouse_filter = Control.MOUSE_FILTER_IGNORE
		port_frame.add_child(port)
		row.add_child(port_frame)

		var txt_vb := VBoxContainer.new()
		txt_vb.name = "TxtVBox"
		txt_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		txt_vb.add_theme_constant_override("separation", 0)
		txt_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var nm_lbl := Label.new()
		nm_lbl.name = "NameLbl"
		nm_lbl.clip_text = true
		nm_lbl.add_theme_font_size_override("font_size", 13)
		nm_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		nm_lbl.add_theme_constant_override("outline_size", 3)
		nm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ch_lbl := Label.new()
		ch_lbl.name = "CharLbl"
		ch_lbl.clip_text = true
		ch_lbl.add_theme_font_size_override("font_size", 11)
		ch_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		txt_vb.add_child(nm_lbl)
		txt_vb.add_child(ch_lbl)
		row.add_child(txt_vb)

		var slot_idx := i
		btn.pressed.connect(func() -> void:
			Sfx.play("ui_click")
			_save_current_name()
			_active_slot = slot_idx
			_refresh_active_editor()
			_refresh_player_list_styles())
		_players_vbox.add_child(btn)
		_player_btns.append(btn)

	_refresh_player_list_texts()
	_refresh_player_list_styles()
	_wire_gamepad_focus()


func _refresh_all() -> void:
	_hum_count_lbl.text = str(_human_count)
	if _human_count < 2 or not GameState.can_play_local_2p():
		_no_ai = false
	_bracket_size = TournamentData.normalize_bracket_size(_bracket_size, _human_count, _no_ai)
	_refresh_config_buttons()
	_refresh_stage_label()
	_rebuild_player_list()
	_refresh_active_editor()


func _refresh_config_buttons() -> void:
	var can_no_ai := (_human_count >= 2) and (GameState.can_play_local_2p() or TournamentLan.is_host())
	_btn_mode_no_ai.disabled = not can_no_ai
	_style_toggle(_btn_mode_with_ai, not _no_ai, CYAN)
	_style_toggle(_btn_mode_no_ai, _no_ai, EMERALD)

	var min_sz := TournamentData.min_bracket_size(_human_count, _no_ai)
	var size_map := {4: _btn_size4, 8: _btn_size8, 16: _btn_size16, 32: _btn_size32, 64: _btn_size64}
	for sz: int in size_map.keys():
		var b: Button = size_map[sz]
		b.disabled = _no_ai or (sz < min_sz)
		_style_toggle(b, (not _no_ai) and (_bracket_size == sz), GOLD if _bracket_size == sz else CYAN)

	var rounds := TournamentData.round_count(_bracket_size)
	if _no_ai:
		var byes := maxi(0, _bracket_size - _human_count)
		if _human_count == 2:
			_bracket_summary_lbl.text = "2 humanos · Gran Final directa (Sin IA)"
		elif byes > 0:
			_bracket_summary_lbl.text = "%d humanos · %d rondas · %d pase directo" % [_human_count, rounds, byes]
		else:
			_bracket_summary_lbl.text = "%d humanos · %d rondas (Sin IA)" % [_human_count, rounds]
		_ai_summary_lbl.text = "Sin IA · Solo compiten los inscritos"
	else:
		var ai_cnt := maxi(0, _bracket_size - _human_count)
		_bracket_summary_lbl.text = "%d cupos · %d rondas · %d IA" % [_bracket_size, rounds, ai_cnt]
		_ai_summary_lbl.text = "+ %d rivales IA automáticos" % ai_cnt if ai_cnt > 0 else "Torneo 100% jugadores humanos"

	_roster_list_title.text = "INSCRITOS (%d HUMANOS)" % _human_count

	_style_toggle(_btn_bo3, _wins_needed == 2, CYAN)
	_style_toggle(_btn_bo1, _wins_needed == 1, EMERALD)

	var diff_btns: Array[Button] = [_btn_diff1, _btn_diff2, _btn_diff3, _btn_diff4]
	for i in diff_btns.size():
		diff_btns[i].disabled = _no_ai
		_style_toggle(diff_btns[i], (not _no_ai) and (_difficulty == (i + 1)), GOLD)

	_wire_gamepad_focus()


func _refresh_stage_label() -> void:
	var st: Dictionary = GameState.VERSUS_STAGES[_stage_idx]
	_stage_name_lbl.text = str(st.get("name", "ALEATORIO"))


func _refresh_active_editor() -> void:
	_reg_header_lbl.text = "REGISTRAR PARTICIPANTE %d DE %d" % [_active_slot + 1, _human_count]
	var entry: Dictionary = _entries[_active_slot]
	if _name_input.text != str(entry.get("name", "")):
		_name_input.text = str(entry.get("name", ""))
	var cid := str(entry.get("char_id", "c1"))
	_preview_char_id = cid
	var cdata := Roster.by_id(cid)
	_refresh_hero_preview(cdata, false)

	_btn_prev_player.disabled = (_human_count <= 1)
	_btn_next_player.text = "¡CREAR TORNEO!" if _active_slot + 1 >= _human_count else "SIGUIENTE JUGADOR ▶"

	_refresh_hex_highlights()
	_wire_gamepad_focus()


func _refresh_hex_highlights() -> void:
	var chosen_cid := str(_entries[_active_slot].get("char_id", "c1"))
	for i in _roster_btns.size():
		var card := _roster_btns[i]
		var mat := _hex_materials[i]
		var tag := _hex_tags[i]
		var c: CharacterData = _chars[i]
		var is_chosen := (c.id == chosen_cid)
		var is_hover := (c.id == _preview_char_id) or card.has_focus()

		if is_chosen and is_hover:
			mat.set_shader_parameter("border_color", GOLD)
			mat.set_shader_parameter("border_width", 0.115)
			mat.set_shader_parameter("glow_strength", 0.58)
			tag.text = "★ J%d" % (_active_slot + 1)
			tag.add_theme_color_override("font_color", GOLD)
		elif is_chosen:
			mat.set_shader_parameter("border_color", EMERALD)
			mat.set_shader_parameter("border_width", 0.105)
			mat.set_shader_parameter("glow_strength", 0.48)
			tag.text = "★ J%d" % (_active_slot + 1)
			tag.add_theme_color_override("font_color", EMERALD)
		elif is_hover:
			mat.set_shader_parameter("border_color", CREAM)
			mat.set_shader_parameter("border_width", 0.105)
			mat.set_shader_parameter("glow_strength", 0.46)
			tag.text = ""
		else:
			mat.set_shader_parameter("border_color", HEX_UNSEL)
			mat.set_shader_parameter("border_width", 0.080)
			mat.set_shader_parameter("glow_strength", 0.24)
			tag.text = ""


func _refresh_player_list_texts() -> void:
	for i in _player_btns.size():
		var btn := _player_btns[i]
		var entry: Dictionary = _entries[i]
		var nm := str(entry.get("name", "")).strip_edges()
		if nm.is_empty():
			nm = "Jugador %d" % (i + 1)
		var cdata := Roster.by_id(str(entry.get("char_id", "c1")))
		var row := btn.get_node_or_null("TicketRow")
		if row == null:
			btn.text = "  %d. %s — %s" % [i + 1, nm, cdata.display_name]
			continue
		(row.get_node("AccentBar") as ColorRect).color = cdata.accent
		(row.get_node("SeedLbl") as Label).text = "#%02d" % (i + 1)
		var raw_tex := SpriteRig.get_portrait_texture(cdata.sprite_dir)
		var port_tr := row.get_node("PortFrame/Portrait") as TextureRect
		if raw_tex != null and float(raw_tex.get_width()) >= 400.0:
			var atlas := AtlasTexture.new()
			atlas.atlas = raw_tex
			var tw := float(raw_tex.get_width())
			var th := float(raw_tex.get_height())
			atlas.region = Rect2(tw * 0.285, th * 0.055, tw * 0.43, th * 0.43)
			port_tr.texture = atlas
		else:
			port_tr.texture = raw_tex
		(row.get_node("TxtVBox/NameLbl") as Label).text = nm
		var ch_lbl := row.get_node("TxtVBox/CharLbl") as Label
		ch_lbl.text = cdata.display_name.to_upper()
		ch_lbl.add_theme_color_override("font_color", cdata.accent.lightened(0.25))


func _refresh_player_list_styles() -> void:
	for i in _player_btns.size():
		var btn := _player_btns[i]
		var active := (i == _active_slot)
		var entry: Dictionary = _entries[i]
		var cdata := Roster.by_id(str(entry.get("char_id", "c1")))
		var row := btn.get_node_or_null("TicketRow")
		if row != null:
			(row.get_node("SeedLbl") as Label).add_theme_color_override("font_color", GOLD if active else CYAN)
			(row.get_node("TxtVBox/NameLbl") as Label).add_theme_color_override("font_color", GOLD if active else Color.WHITE)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.11, 0.09, 0.04, 0.94) if active else Color(0.05, 0.075, 0.14, 0.90)
		sb.border_color = GOLD if active else Color(cdata.accent.r, cdata.accent.g, cdata.accent.b, 0.52)
		sb.set_border_width_all(2 if active else 1)
		sb.border_width_bottom = 4 if active else 2
		sb.set_corner_radius_all(8)
		var sb_hover := sb.duplicate() as StyleBoxFlat
		sb_hover.bg_color = sb.bg_color.lightened(0.08)
		sb_hover.border_color = GOLD if active else CYAN
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb_hover)
		btn.add_theme_stylebox_override("pressed", sb_hover)
		btn.add_theme_stylebox_override("focus", sb_hover)


func _style_toggle(btn: Button, active: bool, accent: Color) -> void:
	var variant := "slate"
	if active and not btn.disabled:
		if accent == GOLD:
			variant = "gold"
		elif accent == EMERALD:
			variant = "green"
		else:
			variant = "blue"
	var compact := (btn in [_btn_size4, _btn_size8, _btn_size16, _btn_size32, _btn_size64, _btn_hum_minus5, _btn_hum_minus, _btn_hum_plus, _btn_hum_plus5, _btn_stage_prev, _btn_stage_next, _btn_mode_with_ai, _btn_mode_no_ai, _btn_bo3, _btn_bo1, _btn_diff1, _btn_diff2, _btn_diff3, _btn_diff4])
	ArcadeButtonStyle.apply(btn, variant, -1, compact)


func _enabled_controls(arr: Array) -> Array[Control]:
	var out: Array[Control] = []
	for item in arr:
		var c := item as Control
		if c == null:
			continue
		if c is BaseButton and (c as BaseButton).disabled:
			c.focus_mode = Control.FOCUS_NONE
			continue
		c.focus_mode = Control.FOCUS_ALL
		out.append(c)
	return out


func _wire_gamepad_focus() -> void:
	if _roster_btns.is_empty():
		return

	# TopBar & Nav
	_btn_volver.focus_mode = Control.FOCUS_ALL
	_btn_hall.focus_mode = Control.FOCUS_ALL
	_btn_random_char.focus_mode = Control.FOCUS_ALL
	_btn_iniciar.focus_mode = Control.FOCUS_ALL
	_shuffle_check.focus_mode = Control.FOCUS_ALL
	_name_input.focus_mode = Control.FOCUS_ALL
	GF.wire_horizontal([_btn_volver, _btn_hall])

	var hex_rows: Array = []
	var num_hex_rows := ceili(float(_roster_btns.size()) / float(HEX_COLS))
	for r_i in num_hex_rows:
		var r_arr: Array[Control] = []
		for c_i in HEX_COLS:
			var idx := r_i * HEX_COLS + c_i
			if idx < _roster_btns.size():
				r_arr.append(_roster_btns[idx])
		if not r_arr.is_empty():
			hex_rows.append(r_arr)
	var row0: Array[Control] = hex_rows[0]
	var last_hex_row: Array[Control] = hex_rows[hex_rows.size() - 1]

	var left_rows: Array = [
		_enabled_controls([_btn_hum_minus5, _btn_hum_minus, _btn_hum_plus, _btn_hum_plus5]),
		_enabled_controls([_btn_mode_with_ai, _btn_mode_no_ai]),
		_enabled_controls([_btn_size4, _btn_size8, _btn_size16, _btn_size32, _btn_size64]),
		_enabled_controls([_btn_bo3, _btn_bo1]),
		_enabled_controls([_btn_diff1, _btn_diff2]),
		_enabled_controls([_btn_diff3, _btn_diff4]),
		_enabled_controls([_btn_stage_prev, _btn_stage_next]),
		_enabled_controls([_shuffle_check]),
	]
	var active_left_rows: Array = []
	for r in left_rows:
		if not (r as Array).is_empty():
			active_left_rows.append(r)

	var first_hex := row0[0]
	var right_hex := row0[row0.size() - 1]
	var right_target: Control = _player_btns[clampi(_active_slot, 0, _player_btns.size() - 1)] if not _player_btns.is_empty() else _btn_iniciar
	var left_target: Control = active_left_rows[0][0] if not active_left_rows.is_empty() else _btn_volver

	# Wire LeftPanel rows horizontally, vertically, and Right -> HexRoster
	for r_idx in active_left_rows.size():
		var row: Array[Control] = active_left_rows[r_idx]
		var prev_row: Array[Control] = active_left_rows[posmod(r_idx - 1, active_left_rows.size())]
		var next_row: Array[Control] = active_left_rows[posmod(r_idx + 1, active_left_rows.size())]
		for c_idx in row.size():
			var btn := row[c_idx]
			btn.focus_neighbor_top = btn.get_path_to(_btn_volver) if r_idx == 0 else btn.get_path_to(prev_row[mini(c_idx, prev_row.size() - 1)])
			btn.focus_neighbor_bottom = btn.get_path_to(next_row[mini(c_idx, next_row.size() - 1)])
			btn.focus_neighbor_left = btn.get_path_to(row[c_idx - 1]) if c_idx > 0 else btn.get_path_to(right_target)
			btn.focus_neighbor_right = btn.get_path_to(row[c_idx + 1]) if c_idx + 1 < row.size() else btn.get_path_to(first_hex)

	# NavRow
	var nav_btns := _enabled_controls([_btn_prev_player, _btn_next_player])
	for i in nav_btns.size():
		var nb := nav_btns[i]
		var bot_hex: Control = last_hex_row[mini(i * 3, last_hex_row.size() - 1)]
		nb.focus_neighbor_top = nb.get_path_to(bot_hex)
		nb.focus_neighbor_bottom = nb.get_path_to(_btn_random_char)
		nb.focus_neighbor_left = nb.get_path_to(nav_btns[i - 1]) if i > 0 else nb.get_path_to(left_target)
		nb.focus_neighbor_right = nb.get_path_to(nav_btns[i + 1]) if i + 1 < nav_btns.size() else nb.get_path_to(_btn_iniciar)

	# Wire all HexRoster rows dynamically
	for r_idx in hex_rows.size():
		var h_row: Array[Control] = hex_rows[r_idx]
		for c_idx in h_row.size():
			var hx := h_row[c_idx]
			if r_idx == 0:
				hx.focus_neighbor_top = hx.get_path_to(_btn_random_char)
			else:
				var up_row: Array[Control] = hex_rows[r_idx - 1]
				hx.focus_neighbor_top = hx.get_path_to(up_row[mini(c_idx, up_row.size() - 1)])
			if r_idx + 1 < hex_rows.size():
				var dn_row: Array[Control] = hex_rows[r_idx + 1]
				hx.focus_neighbor_bottom = hx.get_path_to(dn_row[mini(c_idx, dn_row.size() - 1)])
			elif not nav_btns.is_empty():
				var nav_idx := 0 if (c_idx < h_row.size() / 2 or nav_btns.size() == 1) else (nav_btns.size() - 1)
				hx.focus_neighbor_bottom = hx.get_path_to(nav_btns[nav_idx])
			else:
				hx.focus_neighbor_bottom = hx.get_path_to(_btn_random_char)
			hx.focus_neighbor_left = hx.get_path_to(h_row[c_idx - 1]) if c_idx > 0 else hx.get_path_to(left_target)
			hx.focus_neighbor_right = hx.get_path_to(h_row[c_idx + 1]) if c_idx + 1 < h_row.size() else hx.get_path_to(right_target)

	# BtnRandomChar & NameInput
	_btn_random_char.focus_neighbor_top = _btn_random_char.get_path_to(_name_input)
	_btn_random_char.focus_neighbor_bottom = _btn_random_char.get_path_to(row0[mini(3, row0.size() - 1)])
	_btn_random_char.focus_neighbor_left = _btn_random_char.get_path_to(left_target)
	_btn_random_char.focus_neighbor_right = _btn_random_char.get_path_to(right_target)

	_name_input.focus_neighbor_top = _name_input.get_path_to(_btn_volver)
	_name_input.focus_neighbor_bottom = _name_input.get_path_to(_btn_random_char)

	# RightPanel vertical chain (_player_btns + _btn_iniciar)
	var right_col: Array[Control] = []
	for pb: Button in _player_btns:
		right_col.append(pb)
	right_col.append(_btn_iniciar)
	for i in right_col.size():
		var rc := right_col[i]
		rc.focus_neighbor_top = rc.get_path_to(_btn_hall) if i == 0 else rc.get_path_to(right_col[i - 1])
		rc.focus_neighbor_bottom = rc.get_path_to(right_col[(i + 1) % right_col.size()])
		rc.focus_neighbor_left = rc.get_path_to(right_hex)
		rc.focus_neighbor_right = rc.get_path_to(left_target)

	# TopBar down
	_btn_volver.focus_neighbor_bottom = _btn_volver.get_path_to(left_target)
	_btn_hall.focus_neighbor_bottom = _btn_hall.get_path_to(right_col[0])


func _on_lan_stations_changed(_stations: Array) -> void:
	if is_inside_tree():
		_refresh_lan_header()


func _refresh_lan_header() -> void:
	if TournamentLan.is_host():
		var sts := TournamentLan.get_all_station_names()
		_title_lbl.text = "TORNEO LAN · HOST %s" % TournamentLan.host_ip
		_hint_lbl.text = "%d CABINA(S): %s" % [sts.size(), ", ".join(sts)]
	else:
		_title_lbl.text = "MODO TORNEO · INSCRIPCIÓN"
		_hint_lbl.text = "D-Pad/Stick: Navegar · A: Elegir · LB/RB: Jugador · Y: Aleatorio · Start: Iniciar"


func _start_tournament() -> void:
	if SceneTransition._busy:
		return
	Sfx.play("ui_click")
	_save_current_name()
	var participants: Array = []
	for i in _human_count:
		var e: Dictionary = _entries[i]
		var nm := str(e.get("name", "")).strip_edges()
		if nm.is_empty():
			nm = "Jugador %d" % (i + 1)
		participants.append({
			"name": nm,
			"char_id": str(e.get("char_id", "c1")),
		})
	var stage_dict: Dictionary = GameState.VERSUS_STAGES[_stage_idx]
	var stage_layers := str(stage_dict.get("layers", ""))
	GameState.start_tournament(
		participants,
		_bracket_size,
		_difficulty,
		_wins_needed,
		stage_layers,
		_shuffle_check.button_pressed,
		_no_ai
	)
	if TournamentLan.is_host():
		TournamentLan.broadcast_state()
	SceneTransition.change_scene("res://scenes/tournament_bracket.tscn")


func _open_hall() -> void:
	_refresh_hall_list()
	_hall_overlay.visible = true
	_lock_hall_focus()
	_btn_close_hall.grab_focus()


func _lock_hall_focus() -> void:
	var btns := _enabled_controls([_btn_clear_hall, _btn_close_hall])
	GF.wire_horizontal(btns)
	for b: Control in btns:
		b.focus_neighbor_top = b.get_path_to(b)
		b.focus_neighbor_bottom = b.get_path_to(b)


func _refresh_hall_list() -> void:
	for ch in _hall_vbox.get_children():
		ch.queue_free()
	var items := GameState.tournament_hall_of_fame
	_hall_empty_lbl.visible = items.is_empty()
	_btn_clear_hall.disabled = items.is_empty()
	_btn_clear_hall.modulate = Color(0.55, 0.55, 0.65, 0.65) if items.is_empty() else Color.WHITE
	if _hall_overlay.visible:
		_lock_hall_focus()
	for i in items.size():
		var item: Dictionary = items[i]
		var card := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.11, 0.09, 0.24, 0.94) if i > 0 else Color(0.22, 0.16, 0.08, 0.96)
		sb.border_color = GOLD if i == 0 else Color(0.4, 0.5, 0.75, 0.78)
		sb.border_width_left = 3
		sb.border_width_top = 3
		sb.border_width_right = 3
		sb.border_width_bottom = 6
		sb.set_corner_radius_all(12)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		card.add_theme_stylebox_override("panel", sb)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		card.add_child(hb)

		var rank := Label.new()
		rank.custom_minimum_size = Vector2(46, 0)
		rank.text = "#%d" % (i + 1)
		rank.add_theme_font_size_override("font_size", 20)
		rank.add_theme_color_override("font_color", GOLD if i == 0 else CYAN)
		hb.add_child(rank)

		var cid := str(item.get("char_id", "c1"))
		var port := TextureRect.new()
		port.custom_minimum_size = Vector2(44, 44)
		port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		port.texture = SpriteRig.get_portrait_texture(Roster.by_id(cid).sprite_dir)
		hb.add_child(port)

		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.text = "%s  (%s)" % [str(item.get("name", "Campeón")).to_upper(), str(item.get("char_name", ""))]
		info.add_theme_font_size_override("font_size", 18)
		info.add_theme_color_override("font_color", Color.WHITE)
		hb.add_child(info)

		var meta := Label.new()
		meta.text = "Torneo de %d (%d J) · %s" % [int(item.get("bracket_size", 4)), int(item.get("humans", 1)), str(item.get("date", ""))]
		meta.add_theme_font_size_override("font_size", 13)
		meta.add_theme_color_override("font_color", Color("cbd5e1"))
		hb.add_child(meta)

		_hall_vbox.add_child(card)


func _wire_tex_btn(tb: TextureButton, cb: Callable) -> void:
	ChromeHelper.wire_tex_btn(tb, cb)
