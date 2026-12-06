extends Control
## Pantalla de llaves (bracket), siguiente combate y coronación del campeón del Modo Torneo.
## Todos los nodos estáticos viven en res://scenes/tournament_bracket.tscn.

const GF := preload("res://ui/gamepad_focus.gd")
const BracketCards := preload("res://ui/tournament_bracket_cards.gd")
const BracketLan := preload("res://ui/tournament_bracket_lan.gd")
const ChromeHelper := preload("res://ui/ui_chrome_helper.gd")
const GLOW_TEX := preload("res://assets/ui/particula_glow.png")

const GOLD := Color("ffd166")
const CYAN := Color("00e5ff")
const EMERALD := Color("33ff73")
const MUTED := Color("64748b")

@onready var _glow_canvas: Control = $GlowCanvas
@onready var _btn_abandonar: TextureButton = $TopBar/BtnAbandonar
@onready var _summary_lbl: Label = $TopBar/SummaryLabel
@onready var _lan_status_lbl: Label = $TopBar/LanStatusLbl
@onready var _btn_toggle_live: Button = $TopBar/BtnToggleLive
@onready var _btn_reiniciar: TextureButton = $TopBar/BtnReiniciar
@onready var _btn_hall: TextureButton = $TopBar/BtnHall

@onready var _bracket_panel: Panel = $BracketPanel
@onready var _bracket_canvas: Control = $BracketPanel/BracketScroll/BracketCanvas
@onready var _lines_layer: Control = $BracketPanel/BracketScroll/BracketCanvas/LinesLayer
@onready var _cards_layer: Control = $BracketPanel/BracketScroll/BracketCanvas/CardsLayer

@onready var _live_panel: Panel = $LiveArenaPanel
@onready var _live_header_lbl: Label = $LiveArenaPanel/LiveHeaderLbl
@onready var _zoom_back_btn: Button = $LiveArenaPanel/ZoomBackBtn
@onready var _live_empty_lbl: Label = $LiveArenaPanel/LiveEmptyLbl
@onready var _live_grid: GridContainer = $LiveArenaPanel/LiveGrid

@onready var _next_card: Panel = $NextMatchCard
@onready var _prev_match_btn: Button = $NextMatchCard/PrevMatchBtn
@onready var _round_title_lbl: Label = $NextMatchCard/RoundTitleLbl
@onready var _next_match_btn: Button = $NextMatchCard/NextMatchBtn
@onready var _waiting_lbl: Label = $NextMatchCard/WaitingLbl
@onready var _p1_portrait: TextureRect = $NextMatchCard/P1Portrait
@onready var _p1_name_lbl: Label = $NextMatchCard/P1NameLbl
@onready var _p1_char_lbl: Label = $NextMatchCard/P1CharLbl
@onready var _p1_ctrl_lbl: Label = $NextMatchCard/P1CtrlLbl
@onready var _vs_lbl: Label = $NextMatchCard/VsLbl
@onready var _p2_portrait: TextureRect = $NextMatchCard/P2Portrait
@onready var _p2_name_lbl: Label = $NextMatchCard/P2NameLbl
@onready var _p2_char_lbl: Label = $NextMatchCard/P2CharLbl
@onready var _p2_ctrl_lbl: Label = $NextMatchCard/P2CtrlLbl
@onready var _ai_sim_lbl: Label = $NextMatchCard/AiSimLbl
@onready var _btn_pelear: TextureButton = $NextMatchCard/BtnPelear

@onready var _champ_overlay: ColorRect = $ChampionOverlay
@onready var _champ_slot: Node2D = $ChampionOverlay/ChampPanel/ChampStage/ChampSpriteSlot
@onready var _champ_name_lbl: Label = $ChampionOverlay/ChampPanel/ChampNameLbl
@onready var _champ_char_lbl: Label = $ChampionOverlay/ChampPanel/ChampCharLbl
@onready var _runner_up_lbl: Label = $ChampionOverlay/ChampPanel/RunnerUpLbl
@onready var _champ_meta_lbl: Label = $ChampionOverlay/ChampPanel/ChampMetaLbl
@onready var _btn_new_tournament: TextureButton = $ChampionOverlay/ChampPanel/BtnNewTournament
@onready var _btn_main_menu: TextureButton = $ChampionOverlay/ChampPanel/BtnMainMenu

@onready var _hall_overlay: ColorRect = $HallOverlay
@onready var _hall_empty_lbl: Label = $HallOverlay/HallPanel/HallEmptyLbl
@onready var _hall_vbox: VBoxContainer = $HallOverlay/HallPanel/HallScroll/HallVBox
@onready var _btn_close_hall: TextureButton = $HallOverlay/HallPanel/BtnCloseHall

@onready var _confirm_overlay: ColorRect = $ConfirmDiscardOverlay
@onready var _btn_confirm_discard: TextureButton = $ConfirmDiscardOverlay/ConfirmPanel/BtnConfirmDiscard
@onready var _btn_cancel_discard: TextureButton = $ConfirmDiscardOverlay/ConfirmPanel/BtnCancelDiscard

@onready var _reconnect_overlay: ColorRect = $ReconnectOverlay
@onready var _reconnect_status_lbl: Label = $ReconnectOverlay/ReconnectPanel/ReconnectStatusLbl
@onready var _btn_reconnect: Button = $ReconnectOverlay/ReconnectPanel/BtnReconnect
@onready var _btn_disconnect_menu: TextureButton = $ReconnectOverlay/ReconnectPanel/BtnDisconnectMenu

var _connector_pairs: Array[Dictionary] = []
var _pending_champ_dir: String = ""
var _champ_rig: SpriteRig = null
var _ai_sim_queued: bool = false
var _particles: Array[Dictionary] = []
var _fx_t: float = 0.0
var _selected_match_idx: int = 0
var _claim_pending: bool = false
var _was_waiting_matches: bool = false
var _lan_disconnected_msg: String = ""
var _in_progress_timers: Array[Dictionary] = []
var _timer_refresh_accum: float = 0.0
var _show_live_view: bool = false
var _zoomed_live_key: String = ""
var _live_tiles: Dictionary = {}
var _live_grid_sig: String = ""
var _auto_entered_live: bool = false
var _host_release_btns: Array[Button] = []


func _ready() -> void:
	Sfx.play_bgm("bgm_menu")
	GF.attach_glow(self)

	_glow_canvas.draw.connect(_on_glow_draw)
	_particles = ChromeHelper.init_glow_particles(22, Vector2(-34.0, -14.0), Vector2(0.24, 0.68))

	if GameState.tournament_state.is_empty():
		GameState.start_tournament(
			[{"name": "Jugador 1", "char_id": GameState.p1_id}],
			4,
			2,
			2,
			"",
			false
		)

	_lines_layer.draw.connect(_on_lines_draw)
	_wire_tex_btn(_btn_abandonar, _leave_to_main_menu)
	_wire_tex_btn(_btn_pelear, _launch_next_match)
	ArcadeButtonStyle.apply(_btn_toggle_live, "purple", -1, true)
	ArcadeButtonStyle.apply(_zoom_back_btn, "blue", -1, true)
	ArcadeButtonStyle.apply(_prev_match_btn, "blue", -1, true)
	ArcadeButtonStyle.apply(_next_match_btn, "blue", -1, true)
	ArcadeButtonStyle.apply(_btn_reconnect, "gold")
	_prev_match_btn.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_cycle_selected_match(-1))
	_next_match_btn.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_cycle_selected_match(1))
	_wire_tex_btn(_btn_new_tournament, func() -> void:
		if SceneTransition._busy:
			return
		GameState.reset_tournament()
		if TournamentLan.is_host():
			TournamentLan.broadcast_state()
		SceneTransition.change_scene("res://scenes/tournament_setup.tscn"))
	_wire_tex_btn(_btn_main_menu, func() -> void:
		if SceneTransition._busy:
			return
		if TournamentLan.is_client():
			TournamentLan.stop_all()
			GameState.leave_lan_client_tournament()
		else:
			if TournamentLan.is_host():
				TournamentLan.stop_all()
			GameState.reset_tournament()
		SceneTransition.change_scene("res://scenes/main_menu.tscn"))

	_btn_abandonar.focus_mode = Control.FOCUS_ALL
	_btn_toggle_live.focus_mode = Control.FOCUS_ALL
	_btn_reiniciar.focus_mode = Control.FOCUS_ALL
	_btn_hall.focus_mode = Control.FOCUS_ALL
	_btn_pelear.focus_mode = Control.FOCUS_ALL
	_btn_close_hall.focus_mode = Control.FOCUS_ALL
	_btn_confirm_discard.focus_mode = Control.FOCUS_ALL
	_btn_cancel_discard.focus_mode = Control.FOCUS_ALL
	_btn_reconnect.focus_mode = Control.FOCUS_ALL
	_btn_disconnect_menu.focus_mode = Control.FOCUS_ALL
	GF.wire_horizontal([_btn_abandonar, _btn_reiniciar, _btn_hall])
	GF.wire_horizontal([_btn_new_tournament, _btn_main_menu])
	GF.wire_horizontal([_btn_confirm_discard, _btn_cancel_discard])
	for cb: Control in [_btn_confirm_discard, _btn_cancel_discard]:
		cb.focus_neighbor_top = cb.get_path_to(cb)
		cb.focus_neighbor_bottom = cb.get_path_to(cb)
	GF.wire_horizontal([_btn_reconnect, _btn_disconnect_menu])
	for rb: Control in [_btn_reconnect, _btn_disconnect_menu]:
		rb.focus_neighbor_top = rb.get_path_to(rb)
		rb.focus_neighbor_bottom = rb.get_path_to(rb)
	_btn_abandonar.focus_neighbor_bottom = _btn_abandonar.get_path_to(_btn_pelear)
	_btn_reiniciar.focus_neighbor_bottom = _btn_reiniciar.get_path_to(_btn_pelear)
	_btn_hall.focus_neighbor_bottom = _btn_hall.get_path_to(_btn_pelear)
	_btn_pelear.focus_neighbor_top = _btn_pelear.get_path_to(_btn_hall)
	_btn_pelear.focus_neighbor_bottom = _btn_pelear.get_path_to(_btn_abandonar)
	_btn_pelear.focus_neighbor_left = _btn_pelear.get_path_to(_btn_abandonar)
	_btn_pelear.focus_neighbor_right = _btn_pelear.get_path_to(_btn_hall)

	_wire_tex_btn(_btn_reiniciar, func() -> void:
		_confirm_overlay.visible = true
		_btn_cancel_discard.grab_focus())
	_wire_tex_btn(_btn_confirm_discard, func() -> void:
		GameState.reset_tournament()
		if TournamentLan.is_host():
			TournamentLan.broadcast_state()
		SceneTransition.change_scene("res://scenes/tournament_setup.tscn"))
	_wire_tex_btn(_btn_cancel_discard, _close_confirm_discard)
	_btn_reconnect.pressed.connect(_on_reconnect_pressed)
	_wire_tex_btn(_btn_disconnect_menu, _leave_to_main_menu)

	_wire_tex_btn(_btn_hall, _open_hall)
	_wire_tex_btn(_btn_close_hall, _close_hall)
	_btn_toggle_live.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_set_live_view(not _show_live_view))
	_zoom_back_btn.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_zoomed_live_key = ""
		_sync_watch_mode()
		_rebuild_live_grid())

	BracketLan.connect_signals(self)

	if TournamentLan.spectator_only and (not _collect_live_entries().is_empty()):
		_show_live_view = true
		_auto_entered_live = true

	_refresh_view()
	if not TournamentLan.pending_disconnect_reason.is_empty() and not TournamentLan.is_lan_active():
		var disc_msg := TournamentLan.pending_disconnect_reason
		TournamentLan.pending_disconnect_reason = ""
		_on_lan_disconnected(disc_msg)


func _exit_tree() -> void:
	BracketLan.disconnect_signals(self)


func _process(delta: float) -> void:
	_fx_t += delta
	var covered := _show_live_view or _champ_overlay.visible or _hall_overlay.visible or _confirm_overlay.visible or _reconnect_overlay.visible
	if not covered:
		ChromeHelper.step_glow_particles(_particles, _fx_t, delta, 64.0)
		_glow_canvas.queue_redraw()

	if not _pending_champ_dir.is_empty():
		var frames := SpriteRig.poll_preview_frames(_pending_champ_dir)
		if frames != null:
			_attach_champ_rig(frames)
			_pending_champ_dir = ""

	_timer_refresh_accum += delta
	if _timer_refresh_accum >= 0.5:
		_timer_refresh_accum = 0.0
		_update_live_timers()


func _on_glow_draw() -> void:
	ChromeHelper.draw_glow_particles(_glow_canvas, _particles, GLOW_TEX, Color(0.55, 0.85, 1.0, 1.0))


func _close_hall() -> void:
	_hall_overlay.visible = false
	if _champ_overlay.visible:
		if _btn_new_tournament.visible and not _btn_new_tournament.disabled:
			_btn_new_tournament.grab_focus()
		else:
			_btn_main_menu.grab_focus()
	elif _next_card.visible and not _btn_pelear.disabled:
		_btn_pelear.grab_focus()
	else:
		_btn_hall.grab_focus()


func _close_confirm_discard() -> void:
	_confirm_overlay.visible = false
	if _next_card.visible and not _btn_pelear.disabled:
		_btn_pelear.grab_focus()
	else:
		_btn_reiniciar.grab_focus()


func _leave_to_main_menu() -> void:
	if SceneTransition._busy:
		return
	var was_client := TournamentLan.is_client() or not _lan_disconnected_msg.is_empty() or _reconnect_overlay.visible
	if TournamentLan.is_lan_active():
		TournamentLan.stop_all()
	if was_client:
		GameState.leave_lan_client_tournament()
	else:
		GameState.leave_tournament_keep_progress()
	SceneTransition.change_scene("res://scenes/main_menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if SceneTransition._busy:
		return
	if event.is_action_pressed("ui_cancel"):
		Sfx.play("ui_click")
		if _reconnect_overlay.visible:
			_leave_to_main_menu()
		elif _confirm_overlay.visible:
			_close_confirm_discard()
		elif _hall_overlay.visible:
			_close_hall()
		elif _champ_overlay.visible:
			_btn_main_menu.pressed.emit()
		elif _show_live_view and not _zoomed_live_key.is_empty():
			_zoomed_live_key = ""
			_sync_watch_mode()
			_rebuild_live_grid()
		elif _show_live_view:
			_set_live_view(false)
		else:
			if TournamentLan.is_lan_active():
				_btn_abandonar.grab_focus()
			else:
				_leave_to_main_menu()
		get_viewport().set_input_as_handled()
		return
	if _reconnect_overlay.visible or _confirm_overlay.visible or _hall_overlay.visible or _champ_overlay.visible:
		return
	var toggle_live_key: bool = (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB)
	var toggle_live_pad: bool = (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_Y)
	if (toggle_live_key or toggle_live_pad) and TournamentLan.is_lan_active():
		Sfx.play("ui_click")
		_set_live_view(not _show_live_view)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton and event.pressed and not TournamentLan.spectator_only and not _show_live_view:
		if event.button_index == JOY_BUTTON_LEFT_SHOULDER:
			_cycle_selected_match(-1)
			get_viewport().set_input_as_handled()
		elif event.button_index == JOY_BUTTON_RIGHT_SHOULDER:
			_cycle_selected_match(1)
			get_viewport().set_input_as_handled()


func _cycle_selected_match(delta: int) -> void:
	var avail := TournamentData.get_available_matches(GameState.tournament_state)
	if avail.size() <= 1:
		return
	_selected_match_idx = posmod(_selected_match_idx + delta, avail.size())
	_refresh_view()


func _select_match_coords(round_idx: int, match_idx: int) -> void:
	var avail := TournamentData.get_available_matches(GameState.tournament_state)
	for i in avail.size():
		var item: Dictionary = avail[i]
		if int(item["round_idx"]) == round_idx and int(item["match_idx"]) == match_idx:
			_selected_match_idx = i
			_refresh_view()
			return


func _delay_threshold_sec() -> int:
	var wins_req := int(GameState.tournament_state.get("wins_needed", 2))
	return 180 if wins_req <= 1 else 300


func _fmt_elapsed(started_at_ms: int) -> Dictionary:
	var now_ms := TournamentLan.get_server_now_ms()
	var elapsed_ms := maxi(0, now_ms - started_at_ms) if started_at_ms > 0 else 0
	var secs := elapsed_ms / 1000
	var mins := secs / 60
	var rem := secs % 60
	return {
		"secs": secs,
		"text": "%02d:%02d" % [mins, rem],
		"delayed": secs >= _delay_threshold_sec(),
	}


func _update_live_timers() -> void:
	for entry: Dictionary in _in_progress_timers:
		var lbl: Label = entry.get("lbl")
		var sb: StyleBox = entry.get("sb")
		if lbl == null or not is_instance_valid(lbl):
			continue
		var st_nm := str(entry.get("station", ""))
		var info := _fmt_elapsed(int(entry.get("started_at_ms", 0)))
		var is_delayed := bool(info["delayed"])
		lbl.text = ("%s %s · %s" % ["⚠" if is_delayed else "🔥", st_nm, str(info["text"])]).strip_edges()
		lbl.add_theme_color_override("font_color", GOLD if is_delayed else CYAN)
		if sb is StyleBoxFlat:
			(sb as StyleBoxFlat).border_color = GOLD if is_delayed else CYAN
		elif sb is StyleBoxTexture:
			(sb as StyleBoxTexture).modulate_color = Color(1.15, 0.95, 0.65, 1.0) if is_delayed else Color(0.85, 1.12, 1.2, 1.0)
	if _waiting_lbl.visible:
		_waiting_lbl.text = _build_waiting_summary()


func _build_waiting_summary() -> String:
	if TournamentLan.is_client() and GameState.tournament_state.is_empty():
		return "Espera un momento: las nuevas llaves aparecerán aquí automáticamente."
	var in_prog := TournamentData.get_in_progress_matches(GameState.tournament_state)
	if in_prog.is_empty():
		return "⏳ ESPERANDO NUEVOS DUELOS..."
	var parts: Array[String] = []
	for item: Dictionary in in_prog:
		var st_nm := str(item.get("station", "Cabina"))
		var info := _fmt_elapsed(int(item.get("started_at_ms", 0)))
		var tag := "⚠ DEMORADO" if bool(info["delayed"]) else "EN JUEGO"
		parts.append("%s (%s · %s)" % [st_nm, str(info["text"]), tag])
	return "⏳ ESPERANDO DUELOS EN CURSO · " + "  |  ".join(parts)


func _refresh_view() -> void:
	var st := GameState.tournament_state
	if TournamentLan.is_client() and st.is_empty():
		_show_live_view = false
		_auto_entered_live = false
		_champ_overlay.visible = false
		_summary_lbl.text = "⏳ EL HOST ESTÁ CONFIGURANDO UN NUEVO TORNEO..."
		_apply_role_layout()
		_refresh_lan_status()
		_build_bracket_cards()
		_refresh_next_match_card()
		return
	var bsize := int(st.get("bracket_size", 4))
	var humans := int(st.get("human_count", 1))
	var wins_req := int(st.get("wins_needed", 2))
	var no_ai := bool(st.get("no_ai", false))
	var fmt := "Modo Feria (1 Ronda)" if wins_req == 1 else "Mejor de 3"
	if no_ai:
		_summary_lbl.text = "TORNEO DE %d HUMANOS · SOLO HUMANOS (SIN IA) · %s" % [humans, fmt.to_upper()]
	else:
		_summary_lbl.text = "TORNEO DE %d (%d HUMANOS) · %s · IA %s" % [
			bsize, humans, fmt.to_upper(), GameState.get_difficulty_name(int(st.get("difficulty", 2))).to_upper()
		]

	_apply_role_layout()
	_refresh_lan_status()
	_build_bracket_cards()
	if bool(st.get("completed", false)):
		_show_champion_overlay()
	else:
		_champ_overlay.visible = false
		_refresh_next_match_card()
	_wire_host_release_focus()


func _collect_live_entries() -> Dictionary:
	return BracketLan.collect_live_entries()


func _sync_watch_mode() -> void:
	BracketLan.sync_watch_mode(self)


func _apply_role_layout() -> void:
	BracketLan.apply_role_layout(self)


func _set_live_view(active: bool) -> void:
	BracketLan.set_live_view(self, active)


func _rebuild_live_grid() -> void:
	BracketLan.rebuild_live_grid(self)


func _on_live_feed_activated(key: String) -> void:
	BracketLan.on_live_feed_activated(self, key)


func _on_live_video_frame_received(key: String, meta: Dictionary, jpg: PackedByteArray) -> void:
	BracketLan.on_live_video_frame_received(self, key, meta, jpg)


func _on_live_matches_changed() -> void:
	BracketLan.on_live_matches_changed(self)


func _refresh_lan_status() -> void:
	BracketLan.refresh_lan_status(self)


func _build_bracket_cards() -> void:
	BracketCards.build_bracket_cards(self)


func _is_match_in_avail(avail: Array[Dictionary], r_idx: int, m_idx: int) -> bool:
	return BracketCards.is_match_in_avail(avail, r_idx, m_idx)


func _create_match_card(md: Dictionary, round_idx: int, match_idx: int, pos: Vector2, sz: Vector2, is_active: bool, is_ready: bool = false) -> PanelContainer:
	return BracketCards.create_match_card(self, md, round_idx, match_idx, pos, sz, is_active, is_ready)


func _wire_host_release_focus() -> void:
	BracketCards.wire_host_release_focus(self)


func _create_slot_row(slot_v: Variant, win_id: int, played: bool) -> HBoxContainer:
	return BracketCards.create_slot_row(self, slot_v, win_id, played)


func _on_lines_draw() -> void:
	for conn: Dictionary in _connector_pairs:
		var a: Vector2 = conn["from"]
		var b: Vector2 = conn["to"]
		var mid_x := (a.x + b.x) * 0.5
		var col := GOLD if bool(conn.get("active", false)) else (EMERALD if bool(conn.get("done", false)) else Color(0.32, 0.42, 0.62, 0.65))
		var w := 3.0 if (bool(conn.get("active", false)) or bool(conn.get("done", false))) else 2.0
		_lines_layer.draw_line(a, Vector2(mid_x, a.y), col, w)
		_lines_layer.draw_line(Vector2(mid_x, a.y), Vector2(mid_x, b.y), col, w)
		_lines_layer.draw_line(Vector2(mid_x, b.y), b, col, w)


func _is_human_vs_human(md: Dictionary) -> bool:
	return (
		md.get("p1") is Dictionary
		and md.get("p2") is Dictionary
		and not bool((md["p1"] as Dictionary).get("is_cpu", false))
		and not bool((md["p2"] as Dictionary).get("is_cpu", false))
	)


func _set_next_match_fighters_visible(vis: bool) -> void:
	for n: CanvasItem in [
		_p1_portrait, _p1_name_lbl, _p1_char_lbl, _p1_ctrl_lbl,
		_vs_lbl, _p2_portrait, _p2_name_lbl, _p2_char_lbl, _p2_ctrl_lbl,
	]:
		n.visible = vis


func _refresh_next_match_card() -> void:
	if TournamentLan.spectator_only:
		_was_waiting_matches = false
		return
	var avail := TournamentData.get_available_matches(GameState.tournament_state)
	if avail.is_empty():
		_was_waiting_matches = true
		_prev_match_btn.visible = false
		_next_match_btn.visible = false
		_ai_sim_lbl.visible = false
		_set_next_match_fighters_visible(false)
		_btn_pelear.disabled = true
		_btn_pelear.visible = false
		_round_title_lbl.offset_left = 90.0
		_round_title_lbl.text = "SIN DUELOS LIBRES POR AHORA"
		_waiting_lbl.visible = true
		_waiting_lbl.text = _build_waiting_summary()
		if not _show_live_view and _btn_abandonar.focus_mode != Control.FOCUS_NONE:
			_btn_hall.grab_focus()
		return

	_waiting_lbl.visible = false
	_set_next_match_fighters_visible(true)
	_btn_pelear.visible = true

	var multi := avail.size() > 1
	_prev_match_btn.visible = multi
	_next_match_btn.visible = multi
	_round_title_lbl.offset_left = 132.0 if multi else 90.0

	_selected_match_idx = clampi(_selected_match_idx, 0, avail.size() - 1)
	var nxt: Dictionary = avail[_selected_match_idx]
	var md: Dictionary = nxt["match"]
	var r_idx := int(nxt["round_idx"])
	var m_idx := int(nxt["match_idx"])
	var bsize := int(GameState.tournament_state.get("bracket_size", 4))
	var r_name := TournamentData.round_name(bsize, r_idx)
	var total_r := TournamentData.round_count(bsize)
	var title_core := r_name if r_idx == total_r - 1 else ("%s · DUELO %d" % [r_name, m_idx + 1])
	if multi:
		_round_title_lbl.text = "COMBATE (%d/%d DISPONIBLES) · %s [LB/RB]" % [_selected_match_idx + 1, avail.size(), title_core]
	else:
		_round_title_lbl.text = "SIGUIENTE COMBATE · %s" % title_core

	var p1: Dictionary = md["p1"]
	var p2: Dictionary = md["p2"]
	var c1 := Roster.by_id(str(p1.get("char_id", "c1")))
	var c2 := Roster.by_id(str(p2.get("char_id", "c2")))

	_p1_portrait.texture = SpriteRig.get_portrait_texture(c1.sprite_dir)
	_p1_name_lbl.text = str(p1.get("name", "Jugador 1")).to_upper()
	_p1_name_lbl.add_theme_color_override("font_color", c1.accent)
	_p1_char_lbl.text = c1.display_name
	_p1_ctrl_lbl.text = "[CPU · IA]" if bool(p1.get("is_cpu", false)) else "[J1 · Izquierda]"

	_p2_portrait.texture = SpriteRig.get_portrait_texture(c2.sprite_dir)
	_p2_name_lbl.text = str(p2.get("name", "Jugador 2")).to_upper()
	_p2_name_lbl.add_theme_color_override("font_color", c2.accent)
	_p2_char_lbl.text = c2.display_name
	_p2_ctrl_lbl.text = "[CPU · IA]" if bool(p2.get("is_cpu", false)) else "[J2 · Derecha]"

	if not _lan_disconnected_msg.is_empty():
		_ai_sim_lbl.visible = true
		_ai_sim_lbl.text = "DESCONECTADO"
		_btn_pelear.disabled = true
		_btn_pelear.modulate = Color(0.55, 0.55, 0.65, 0.7)
	elif TournamentData.is_ai_vs_ai(md):
		if TournamentLan.is_client():
			_ai_sim_lbl.visible = true
			_ai_sim_lbl.text = "EL HOST SIMULA IA..."
			_btn_pelear.disabled = true
			_btn_pelear.modulate = Color(0.55, 0.55, 0.65, 0.7)
		elif TournamentLan.is_host():
			_ai_sim_lbl.visible = true
			_ai_sim_lbl.text = "SIMULANDO DUELO IA..."
			_btn_pelear.disabled = true
			_btn_pelear.modulate = Color(0.55, 0.55, 0.65, 0.7)
		else:
			_ai_sim_lbl.visible = true
			_ai_sim_lbl.text = "SIMULANDO DUELO IA..."
			_btn_pelear.disabled = true
			_btn_pelear.modulate = Color(0.55, 0.55, 0.65, 0.7)
			if not _ai_sim_queued:
				_ai_sim_queued = true
				var delay := 0.05 if DisplayServer.get_name() == "headless" else 0.85
				get_tree().create_timer(delay).timeout.connect(_resolve_ai_match)
	elif not GameState.can_play_local_2p() and _is_human_vs_human(md):
		_ai_sim_lbl.visible = true
		_ai_sim_lbl.text = "⚠ REQUIERE 2 MANDOS EN MÓVIL (2 HUMANOS)"
		_btn_pelear.disabled = true
		_btn_pelear.modulate = Color(0.55, 0.55, 0.65, 0.7)
	else:
		_ai_sim_lbl.visible = false
		_btn_pelear.disabled = _claim_pending
		_btn_pelear.modulate = Color(0.7, 0.7, 0.75, 0.85) if _claim_pending else Color.WHITE
		if not _hall_overlay.visible and not _confirm_overlay.visible and not _champ_overlay.visible and not _show_live_view:
			_btn_pelear.grab_focus()


func _resolve_ai_match() -> void:
	_ai_sim_queued = false
	if not is_inside_tree() or TournamentLan.is_client():
		return
	var avail := TournamentData.get_available_matches(GameState.tournament_state)
	var target := {}
	for item: Dictionary in avail:
		if TournamentData.is_ai_vs_ai(item["match"] as Dictionary):
			target = item
			break
	if target.is_empty():
		return
	var r_idx := int(target["round_idx"])
	var m_idx := int(target["match_idx"])
	var md: Dictionary = target["match"]
	var win_side := TournamentData.simulate_ai_match(md)
	if TournamentLan.is_host():
		TournamentLan.host_record_result(r_idx, m_idx, win_side)
	else:
		GameState.record_tournament_match_result_at(r_idx, m_idx, win_side)
	_refresh_view()


func _launch_next_match() -> void:
	if SceneTransition._busy or TournamentLan.spectator_only or _claim_pending or not _lan_disconnected_msg.is_empty():
		return
	var avail := TournamentData.get_available_matches(GameState.tournament_state)
	if avail.is_empty():
		return
	var idx := clampi(_selected_match_idx, 0, avail.size() - 1)
	var target: Dictionary = avail[idx]
	var r_idx := int(target["round_idx"])
	var m_idx := int(target["match_idx"])
	var md: Dictionary = target["match"]
	if TournamentData.is_ai_vs_ai(md):
		return
	if not GameState.can_play_local_2p() and _is_human_vs_human(md):
		_refresh_next_match_card()
		return

	if TournamentLan.is_host():
		if not TournamentLan.host_claim_match(r_idx, m_idx):
			_refresh_view()
			return
		var nxt := GameState.prepare_tournament_match(r_idx, m_idx)
		if nxt.is_empty():
			TournamentLan.host_release_match(r_idx, m_idx)
			_refresh_view()
			return
		SceneTransition.change_scene("res://scenes/match.tscn")
	elif TournamentLan.is_client():
		_claim_pending = true
		_btn_pelear.disabled = true
		_ai_sim_lbl.visible = true
		_ai_sim_lbl.text = "RESERVANDO DUELO..."
		TournamentLan.request_claim_match(r_idx, m_idx)
	else:
		var nxt := GameState.prepare_tournament_match(r_idx, m_idx)
		if nxt.is_empty():
			return
		SceneTransition.change_scene("res://scenes/match.tscn")


func _on_lan_state_synced(st: Dictionary) -> void:
	BracketLan.on_lan_state_synced(self, st)


func _on_lan_stations_changed(stations: Array) -> void:
	BracketLan.on_lan_stations_changed(self, stations)


func _on_lan_connection_status(connected: bool, message: String) -> void:
	BracketLan.on_lan_connection_status(self, connected, message)


func _on_lan_claim_result(ok: bool, round_idx: int, match_idx: int, reason: String) -> void:
	BracketLan.on_lan_claim_result(self, ok, round_idx, match_idx, reason)


func _on_reconnect_pressed() -> void:
	BracketLan.on_reconnect_pressed(self)


func _on_lan_disconnected(reason: String) -> void:
	BracketLan.on_lan_disconnected(self, reason)


func _show_champion_overlay() -> void:
	BracketCards.show_champion_overlay(self)


func _request_champ_rig(sprite_dir: String) -> void:
	if sprite_dir.is_empty():
		return
	if SpriteRig.has_preview_cache(sprite_dir):
		_attach_champ_rig(SpriteRig.get_preview_frames(sprite_dir))
	elif DisplayServer.get_name() != "headless":
		_pending_champ_dir = sprite_dir
		SpriteRig.request_preview_threaded(sprite_dir)


func _attach_champ_rig(frames: SpriteFrames) -> void:
	if frames == null:
		return
	if _champ_rig != null:
		_champ_rig.queue_free()
	_champ_rig = SpriteRig.new()
	_champ_rig.sprite_frames = frames
	_champ_rig.offset = Vector2(0, -232)
	_champ_rig.scale = Vector2(0.56, 0.56)
	_champ_rig.play("win" if frames.has_animation("win") else "idle")
	_champ_slot.add_child(_champ_rig)


func _open_hall() -> void:
	BracketCards.open_hall(self)


func _wire_tex_btn(tb: TextureButton, cb: Callable) -> void:
	ChromeHelper.wire_tex_btn(tb, cb)
