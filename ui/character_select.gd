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
const HEX_W := 104.0
const HEX_H := 118.0
const HEX_SCROLL_H := 256.0
const HEX_CENTER_POS := Vector2(288.0, 277.0)
const HEX_SHADER := preload("res://shaders/hex_portrait.gdshader")
const SelectStage := preload("res://ui/character_select_stage.gd")
const SelectFx := preload("res://ui/character_select_fx.gd")
const SelectUi := preload("res://ui/character_select_ui.gd")
const RosterShared := preload("res://ui/ui_roster_shared.gd")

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
var _hex_positions: Array[Vector2] = []
var _hex_row_map: Array = []
var _hex_scroll: ScrollContainer = null
var _hex_content: Control = null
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
var _slot_roles: Array[Label] = []
var _active_slot_owner: int = 1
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
		if not SceneTransition._busy:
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
	_active_slot_owner = player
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
	return RosterShared.get_preview_sprite_dir(c)


func _build_cached_styles() -> void:
	SelectFx.build_cached_styles(self)


func _apply_cyber_buttons() -> void:
	for btn in [_btn_volver, _p1_prev, _p1_next, _p2_prev, _p2_next, _mode_btn, _cpu_diff_btn]:
		if btn is Button:
			btn.add_theme_stylebox_override("normal", _btn_styles["normal"])
			btn.add_theme_stylebox_override("hover", _btn_styles["hover"])
			btn.add_theme_stylebox_override("pressed", _btn_styles["pressed"])


func _populate_hex_roster() -> void:
	SelectUi.populate_hex_roster(self)


func _build_stat_bars(container: HBoxContainer, accent: Color) -> Dictionary:
	return SelectUi.build_stat_bars(container, accent)


func _build_tag_slot_buttons() -> void:
	SelectUi.build_tag_slot_buttons(self)


func _edit_tag_slot(owner_p: int, slot_idx: int) -> void:
	_active_slot_owner = owner_p
	if owner_p == 1:
		_p1_locked_slots[slot_idx] = false
		_p1_edit_slot = slot_idx
		_p1_on_random = false
	else:
		_p2_locked_slots[slot_idx] = false
		_p2_edit_slot = slot_idx
		_p2_on_random = false
	_nav_zone = NavZone.HEX
	var cur := _get_player_cursor(owner_p)
	_scroll_hex_into_view(cur)
	_apply_player(owner_p, cur)
	_refresh()


func _process(delta: float) -> void:
	_fx_time += delta
	if _stage_overlay == null or not _stage_overlay.visible:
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
	if not _prewarm_queue.is_empty() and DisplayServer.get_name() != "headless":
		var next_dir: String = _prewarm_queue[0]
		if SpriteRig.has_preview_cache(next_dir):
			_prewarm_queue.pop_front()
		else:
			var pf := SpriteRig.poll_preview_frames(next_dir)
			if pf != null:
				_prewarm_queue.pop_front()
			else:
				SpriteRig.request_preview_threaded(next_dir)

	if _stage_overlay != null and _stage_overlay.visible and not _stage_animating:
		_stage_timer = maxf(0.0, _stage_timer - delta)
		if _stage_timer_lbl != null:
			_stage_timer_lbl.text = "%ds" % maxi(0, ceili(_stage_timer))
			_stage_timer_lbl.add_theme_color_override("font_color", Color("ff4d4d") if _stage_timer <= 5.0 else Color("ffd166"))
		if _stage_timer <= 0.0:
			_stage_idx = 0
			_launch_selected_stage()


func _draw_fx() -> void:
	SelectFx.draw_fx(self)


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
	else:
		_active_slot_owner = 1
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
		if _active_slot_owner == 2 and not _is_p2_locked():
			return 2
		if not _is_p1_locked():
			return 1
		if not _is_p2_locked():
			return 2
		return 0
	if from_p1_input:
		return 1 if not _is_p1_locked() else 0
	return 2 if not _is_p2_locked() else 0


func _unhandled_input(event: InputEvent) -> void:
	if SceneTransition._busy:
		return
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
			_nav_zone = NavZone.TAG_SLOTS if not _slot_btns.is_empty() else NavZone.HEX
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
		_nav_zone = NavZone.TAG_SLOTS if not _slot_btns.is_empty() else NavZone.FIGHT_BTN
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
				if not SceneTransition._busy:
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
		if _active_slot_owner == 2 and not _is_p2_locked():
			owner_p = 2
		elif not _is_p1_locked():
			owner_p = 1
		elif not _is_p2_locked():
			owner_p = 2
		else:
			owner_p = 0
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
		if not _slot_btns.is_empty():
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
		if not SceneTransition._busy:
			SceneTransition.change_scene("res://scenes/main_menu.tscn")
		return

	var owner_p := 1 if dev_id == 0 else 2
	if owner_p == 1:
		if GameState.tag_mode and _p1_locked_slots[1]:
			_edit_tag_slot(1, 1)
		elif _p1_locked_slots[0]:
			_edit_tag_slot(1, 0)
		else:
			if not SceneTransition._busy:
				SceneTransition.change_scene("res://scenes/main_menu.tscn")
	else:
		if GameState.tag_mode and _p2_locked_slots[1]:
			_edit_tag_slot(2, 1)
		elif _p2_locked_slots[0]:
			_edit_tag_slot(2, 0)
		else:
			if not SceneTransition._busy:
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
	elif player == 1 and _is_p1_locked() and not _is_p2_locked():
		_active_slot_owner = 2
	elif player == 2 and _is_p2_locked() and not _is_p1_locked():
		_active_slot_owner = 1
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
	var next_idx := posmod(cur + delta, _roster.size())
	_scroll_hex_into_view(next_idx)
	_apply_index_to_player(player, next_idx)


func _hex_x_for_cell(cell_id: int) -> float:
	if cell_id < 0:
		return HEX_CENTER_POS.x
	if cell_id < _hex_positions.size():
		return _hex_positions[cell_id].x
	return HEX_CENTER_POS.x


func _nearest_cell_in_row(from_x: float, row_idx: int) -> int:
	if row_idx < 0 or row_idx >= _hex_row_map.size():
		return 0
	var row_arr: Array = _hex_row_map[row_idx]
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


func _scroll_hex_into_view(cell_id: int) -> void:
	if _hex_scroll == null or cell_id < 0 or cell_id >= _hex_positions.size():
		return
	var cy := _hex_positions[cell_id].y
	var top_pad := cy - (HEX_H * 0.5 + 8.0)
	var bot_pad := cy + (HEX_H * 0.5 + 8.0)
	var cur_s := float(_hex_scroll.scroll_vertical)
	if top_pad < cur_s:
		_hex_scroll.scroll_vertical = maxi(0, int(floorf(top_pad)))
	elif bot_pad > cur_s + HEX_SCROLL_H:
		_hex_scroll.scroll_vertical = maxi(0, int(ceilf(bot_pad - HEX_SCROLL_H)))


func _shift_player_2d(player: int, dx: int, dy: int) -> void:
	if _roster.is_empty() or _hex_row_map.is_empty():
		return
	var on_rand := _p1_on_random if player == 1 else _p2_on_random
	var cur := -1 if on_rand else _get_player_cursor(player)
	var row := _hex_row_map.size() - 1 if cur == -1 else 0
	var col := 0
	if cur != -1:
		for r in _hex_row_map.size():
			var found_c: int = _hex_row_map[r].find(cur)
			if found_c >= 0:
				row = r
				col = found_c
				break
	if dx != 0:
		var row_arr: Array = _hex_row_map[row]
		var next_col := posmod(col + dx, row_arr.size())
		var target := int(row_arr[next_col])
		if target == -1:
			_set_on_random(player, true)
		else:
			_set_on_random(player, false)
			var clamped := mini(target, _roster.size() - 1)
			_scroll_hex_into_view(clamped)
			_apply_index_to_player(player, clamped)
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
		if dy > 0 and row == _hex_row_map.size() - 1:
			_set_on_random(player, false)
			_nav_zone = NavZone.TAG_SLOTS if not _slot_btns.is_empty() else NavZone.FIGHT_BTN
			Sfx.play("ui_hover", -4.0)
			_refresh()
			return
		var next_row := posmod(row + dy, _hex_row_map.size())
		var target := _nearest_cell_in_row(_hex_x_for_cell(cur), next_row)
		if target == -1:
			_set_on_random(player, true)
		else:
			_set_on_random(player, false)
			var clamped := mini(target, _roster.size() - 1)
			_scroll_hex_into_view(clamped)
			_apply_index_to_player(player, clamped)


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
	SelectStage.open_stage_select(self)


func _close_stage_select() -> void:
	SelectStage.close_stage_select(self)


func _start_battle_background_preload(layers_dir: String) -> void:
	SelectStage.start_battle_background_preload(layers_dir)


func _launch_selected_stage() -> void:
	await SelectStage.launch_selected_stage(self)


func _play_stage_zoom_animation(win_idx: int, st_win: Dictionary) -> void:
	await SelectStage.play_stage_zoom_animation(self, win_idx, st_win)


func _build_stage_overlay() -> void:
	SelectStage.build_stage_overlay(self)


func _refresh_stage_overlay() -> void:
	SelectStage.refresh_stage_overlay(self)


func _handle_stage_overlay_input(event: InputEvent) -> void:
	SelectStage.handle_stage_overlay_input(self, event)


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
	SelectFx.play_intro_entrance(self)


func i_selected(idx: int) -> bool:
	if GameState.tag_mode:
		return idx in [_p1_idx, _p1_partner_idx, _p2_idx, _p2_partner_idx]
	return idx == _p1_idx or idx == _p2_idx


func _attach_animated_rig(player: int, frames: SpriteFrames) -> void:
	SelectUi.attach_animated_rig(self, player, frames)


func _show_preview(player: int, c: CharacterData, animate: bool = true) -> void:
	SelectUi.show_preview(self, player, c, animate)


func _update_stat_bars(bars: Dictionary, c: CharacterData, animate: bool) -> void:
	SelectUi.update_stat_bars(bars, c, animate)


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

	SelectUi.refresh_tag_cards(self)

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
			_title.text = "¡LISTO! PULSA %s EN ¡A PELEAR! O TOCA J1/%s PARA CAMBIAR" % [k1, p2_word]
		elif GameState.vs_cpu:
			var editing_p2 := (_active_slot_owner == 2 and not _is_p2_locked()) or (_is_p1_locked() and not _is_p2_locked())
			_title.text = ("ELIGE RIVAL CPU %s" % k1) if editing_p2 else ("ELIGE TU LUCHADOR %s" % k1)
		else:
			_title.text = "J1 %s Y J2 %s · ELIJAN LUCHADOR" % [k1, k2]
	_refresh_input_hints(s1, s2)

	_p1_badge.add_theme_color_override("font_color", P1_LOCKED if _is_p1_locked() else CYAN)
	_p2_badge.add_theme_color_override("font_color", P2_LOCKED if _is_p2_locked() else CRIMSON)
	_p1_panel.modulate = Color.WHITE
	var p2_focus_ok := (not GameState.vs_cpu) or _is_p1_locked() or (_active_slot_owner == 2)
	_p2_panel.modulate = Color.WHITE if p2_focus_ok else Color(0.88, 0.90, 0.96, 0.96)

	if _p2_rig != null and _p2_rig.visible:
		_p2_rig.modulate = Fighter.ALT_PALETTE_MOD if (_p1_idx == _p2_idx) else Color.WHITE
	if _p2_portrait != null and _p2_portrait.visible:
		_p2_portrait.modulate = Fighter.ALT_PALETTE_MOD if (_p1_idx == _p2_idx) else Color.WHITE

	SelectUi.refresh_hex_cards(self, p2_word)


func _pick(idx: int) -> void:
	var target_p := 1
	if _active_slot_owner == 2 and not _is_p2_locked():
		target_p = 2
	elif _active_slot_owner == 1 and not _is_p1_locked():
		target_p = 1
	elif not _is_p1_locked():
		target_p = 1
	elif not _is_p2_locked():
		target_p = 2
	else:
		target_p = _active_slot_owner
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
	SelectUi.refresh_input_hints(self, s1, s2)
