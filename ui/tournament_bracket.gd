extends Control
## Pantalla de llaves (bracket), siguiente combate y coronación del campeón del Modo Torneo.
## Todos los nodos estáticos viven en res://scenes/tournament_bracket.tscn.

const GF := preload("res://ui/gamepad_focus.gd")
const LiveFeedScript := preload("res://ui/tournament_live_feed.gd")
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
	for i in 22:
		_particles.append({
			"pos": Vector2(randf_range(20.0, 1260.0), randf_range(70.0, 710.0)),
			"vy": randf_range(-34.0, -14.0),
			"sc": randf_range(0.10, 0.24),
			"a": randf_range(0.24, 0.68),
		})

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
	_prev_match_btn.pressed.connect(func() -> void:
		Sfx.play("ui_hover", -3.0)
		_cycle_selected_match(-1))
	_next_match_btn.pressed.connect(func() -> void:
		Sfx.play("ui_hover", -3.0)
		_cycle_selected_match(1))
	_wire_tex_btn(_btn_new_tournament, func() -> void:
		GameState.reset_tournament()
		if TournamentLan.is_host():
			TournamentLan.broadcast_state()
		SceneTransition.change_scene("res://scenes/tournament_setup.tscn"))
	_wire_tex_btn(_btn_main_menu, func() -> void:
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

	if not TournamentLan.state_synced.is_connected(_on_lan_state_synced):
		TournamentLan.state_synced.connect(_on_lan_state_synced)
	if not TournamentLan.stations_changed.is_connected(_on_lan_stations_changed):
		TournamentLan.stations_changed.connect(_on_lan_stations_changed)
	if not TournamentLan.match_claim_result.is_connected(_on_lan_claim_result):
		TournamentLan.match_claim_result.connect(_on_lan_claim_result)
	if not TournamentLan.connection_status_changed.is_connected(_on_lan_connection_status):
		TournamentLan.connection_status_changed.connect(_on_lan_connection_status)
	if not TournamentLan.disconnected_from_host.is_connected(_on_lan_disconnected):
		TournamentLan.disconnected_from_host.connect(_on_lan_disconnected)
	if not TournamentLan.live_video_frame_received.is_connected(_on_live_video_frame_received):
		TournamentLan.live_video_frame_received.connect(_on_live_video_frame_received)
	if not TournamentLan.live_matches_changed.is_connected(_on_live_matches_changed):
		TournamentLan.live_matches_changed.connect(_on_live_matches_changed)

	if TournamentLan.spectator_only and (not _collect_live_entries().is_empty()):
		_show_live_view = true
		_auto_entered_live = true

	_refresh_view()
	if not TournamentLan.pending_disconnect_reason.is_empty() and not TournamentLan.is_lan_active():
		var disc_msg := TournamentLan.pending_disconnect_reason
		TournamentLan.pending_disconnect_reason = ""
		_on_lan_disconnected(disc_msg)


func _exit_tree() -> void:
	if TournamentLan.is_lan_active():
		TournamentLan.set_watch_mode("")
	if TournamentLan.state_synced.is_connected(_on_lan_state_synced):
		TournamentLan.state_synced.disconnect(_on_lan_state_synced)
	if TournamentLan.stations_changed.is_connected(_on_lan_stations_changed):
		TournamentLan.stations_changed.disconnect(_on_lan_stations_changed)
	if TournamentLan.match_claim_result.is_connected(_on_lan_claim_result):
		TournamentLan.match_claim_result.disconnect(_on_lan_claim_result)
	if TournamentLan.connection_status_changed.is_connected(_on_lan_connection_status):
		TournamentLan.connection_status_changed.disconnect(_on_lan_connection_status)
	if TournamentLan.disconnected_from_host.is_connected(_on_lan_disconnected):
		TournamentLan.disconnected_from_host.disconnect(_on_lan_disconnected)
	if TournamentLan.live_video_frame_received.is_connected(_on_live_video_frame_received):
		TournamentLan.live_video_frame_received.disconnect(_on_live_video_frame_received)
	if TournamentLan.live_matches_changed.is_connected(_on_live_matches_changed):
		TournamentLan.live_matches_changed.disconnect(_on_live_matches_changed)


func _process(delta: float) -> void:
	_fx_t += delta
	for p: Dictionary in _particles:
		p["pos"] = (p["pos"] as Vector2) + Vector2(sin(_fx_t + float(p["sc"]) * 12.0) * 8.0 * delta, float(p["vy"]) * delta)
		if (p["pos"] as Vector2).y < 64.0:
			p["pos"] = Vector2(randf_range(20.0, 1260.0), 715.0)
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
	for p: Dictionary in _particles:
		var pos: Vector2 = p["pos"]
		var sc: float = float(p["sc"])
		var sz := Vector2(64, 64) * sc
		_glow_canvas.draw_texture_rect(GLOW_TEX, Rect2(pos - sz * 0.5, sz), false, Color(0.55, 0.85, 1.0, float(p["a"])))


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
	var was_client := TournamentLan.is_client() or not _lan_disconnected_msg.is_empty() or _reconnect_overlay.visible
	if TournamentLan.is_lan_active():
		TournamentLan.stop_all()
	if was_client:
		GameState.leave_lan_client_tournament()
	else:
		GameState.leave_tournament_keep_progress()
	SceneTransition.change_scene("res://scenes/main_menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Sfx.play("ui_click")
		if _reconnect_overlay.visible:
			_leave_to_main_menu()
		elif _confirm_overlay.visible:
			_close_confirm_discard()
		elif _hall_overlay.visible:
			_close_hall()
		elif _show_live_view and not _zoomed_live_key.is_empty():
			_zoomed_live_key = ""
			_sync_watch_mode()
			_rebuild_live_grid()
		elif _show_live_view:
			_set_live_view(false)
		elif not _champ_overlay.visible:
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
		var sb: StyleBoxFlat = entry.get("sb")
		if lbl == null or not is_instance_valid(lbl):
			continue
		var st_nm := str(entry.get("station", ""))
		var info := _fmt_elapsed(int(entry.get("started_at_ms", 0)))
		var is_delayed := bool(info["delayed"])
		lbl.text = ("%s %s · %s" % ["⚠" if is_delayed else "🔥", st_nm, str(info["text"])]).strip_edges()
		lbl.add_theme_color_override("font_color", GOLD if is_delayed else CYAN)
		if sb != null:
			sb.border_color = GOLD if is_delayed else CYAN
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
	## Devuelve key ("r_m") -> {"station": String, "title": String, "round": int} combinando partidas en progreso y frames recibidos.
	var out: Dictionary = {}
	var in_prog := TournamentData.get_in_progress_matches(GameState.tournament_state)
	var bsize := int(GameState.tournament_state.get("bracket_size", 4))
	for item: Dictionary in in_prog:
		var r_idx := int(item.get("round_idx", 0))
		var m_idx := int(item.get("match_idx", 0))
		var k := "%d_%d" % [r_idx, m_idx]
		var m: Dictionary = item.get("match", {})
		var p1_nm := str((m.get("p1", {}) as Dictionary).get("name", "P1")) if m.get("p1") is Dictionary else "P1"
		var p2_nm := str((m.get("p2", {}) as Dictionary).get("name", "P2")) if m.get("p2") is Dictionary else "P2"
		var rnd_lbl := TournamentData.round_short_name(bsize, r_idx)
		out[k] = {
			"station": str(item.get("station", "Cabina")),
			"title": "%s · %s vs %s" % [rnd_lbl, p1_nm, p2_nm],
			"round": 1,
		}
	for k_v: Variant in TournamentLan.live_video_frames.keys():
		var k := str(k_v)
		if out.has(k):
			continue
		var entry: Dictionary = TournamentLan.live_video_frames[k] as Dictionary
		var meta: Dictionary = entry.get("meta", {}) as Dictionary
		out[k] = {
			"station": str(meta.get("station", "Cabina")),
			"title": str(meta.get("title", "Duelo " + k)),
			"round": int(meta.get("round", 1)),
		}
	return out


func _sync_watch_mode() -> void:
	if not TournamentLan.is_lan_active():
		return
	if not _show_live_view or _champ_overlay.visible:
		TournamentLan.set_watch_mode("")
	elif not _zoomed_live_key.is_empty():
		TournamentLan.set_watch_mode("zoom:" + _zoomed_live_key)
	else:
		TournamentLan.set_watch_mode("grid")


func _apply_role_layout() -> void:
	var is_tv := TournamentLan.spectator_only
	var is_client := TournamentLan.is_client()
	var lan_on := TournamentLan.is_lan_active()
	if not lan_on:
		_show_live_view = false
	var live_entries := _collect_live_entries()
	_btn_toggle_live.visible = lan_on
	_btn_toggle_live.disabled = not lan_on
	_btn_toggle_live.text = "🏆 LLAVES [Y]" if _show_live_view else "📺 EN VIVO (%d) [Y]" % live_entries.size()

	_live_panel.visible = _show_live_view
	_bracket_panel.visible = not _show_live_view
	_next_card.visible = (not is_tv) and (not _show_live_view)
	_bracket_panel.offset_bottom = 704.0 if is_tv else 524.0

	var show_reset := (not is_tv) and (not is_client)
	_btn_reiniciar.visible = show_reset
	_btn_reiniciar.disabled = not show_reset

	var top_btns: Array[Control] = [_btn_abandonar]
	if lan_on:
		top_btns.append(_btn_toggle_live)
	if show_reset:
		top_btns.append(_btn_reiniciar)
	top_btns.append(_btn_hall)
	GF.wire_horizontal(top_btns)

	_sync_watch_mode()
	if _show_live_view:
		_rebuild_live_grid()
	else:
		var down_target: Control = _btn_abandonar if is_tv else _btn_pelear
		for tb: Control in top_btns:
			tb.focus_neighbor_bottom = tb.get_path_to(tb if is_tv else down_target)


func _set_live_view(active: bool) -> void:
	if active and not TournamentLan.is_lan_active():
		return
	_show_live_view = active
	if not active:
		_zoomed_live_key = ""
		_live_grid_sig = ""
	_refresh_view()
	if _show_live_view:
		var keys: Array = _collect_live_entries().keys()
		keys.sort()
		if not keys.is_empty() and _live_tiles.has(keys[0]):
			var f0: Control = _live_tiles[keys[0]].call("get_focus_control")
			if f0 != null:
				f0.grab_focus()
		else:
			_btn_toggle_live.grab_focus()


func _rebuild_live_grid() -> void:
	var entries := _collect_live_entries()
	var keys: Array = entries.keys()
	keys.sort()
	if not _zoomed_live_key.is_empty() and not entries.has(_zoomed_live_key):
		_zoomed_live_key = ""
		_sync_watch_mode()

	var display_keys: Array = [_zoomed_live_key] if not _zoomed_live_key.is_empty() else keys
	var sig := "%s|%s" % [_zoomed_live_key, ",".join(keys)]
	_live_empty_lbl.visible = display_keys.is_empty()
	_zoom_back_btn.visible = not _zoomed_live_key.is_empty()
	_live_header_lbl.text = (
		"📺 EN DIRECTO · MODO ZOOM ([A] / [B] VOLVER AL MOSAICO)"
		if not _zoomed_live_key.is_empty() else
		"📺 PANTALLAS EN VIVO (%d ACTIVAS) · ELIGE UNA CON MANDO PARA ZOOM [A] · [Y] LLAVES" % keys.size()
	)

	if sig != _live_grid_sig:
		_live_grid_sig = sig
		for ch in _live_grid.get_children():
			ch.queue_free()
		_live_tiles.clear()
		_live_grid.columns = 1 if display_keys.size() <= 1 else 2

		for k_v: Variant in display_keys:
			var k := str(k_v)
			var feed := LiveFeedScript.new() as PanelContainer
			feed.custom_minimum_size = Vector2(580, 540) if not _zoomed_live_key.is_empty() else Vector2(580, 260)
			feed.call("set_zoom_mode", not _zoomed_live_key.is_empty())
			var info: Dictionary = entries.get(k, {}) as Dictionary
			feed.call("setup_match", k, str(info.get("station", "Cabina")), str(info.get("title", "Duelo")))
			feed.connect("feed_activated", _on_live_feed_activated)
			_live_grid.add_child(feed)
			_live_tiles[k] = feed
			if TournamentLan.live_video_frames.has(k):
				var v_entry: Dictionary = TournamentLan.live_video_frames[k] as Dictionary
				feed.call("apply_video_frame", v_entry.get("jpg", PackedByteArray()) as PackedByteArray, v_entry.get("meta", {}) as Dictionary)

		_wire_live_grid_focus(display_keys)


func _wire_live_grid_focus(display_keys: Array) -> void:
	var cols := maxi(1, _live_grid.columns)
	var n := display_keys.size()
	var top_anchor: Control = _btn_toggle_live if _btn_toggle_live.visible else _btn_abandonar
	if n == 0:
		top_anchor.focus_neighbor_bottom = top_anchor.get_path_to(_btn_hall)
		_btn_abandonar.focus_neighbor_bottom = _btn_abandonar.get_path_to(_btn_abandonar)
		_btn_hall.focus_neighbor_bottom = _btn_hall.get_path_to(_btn_hall)
		return

	var first_fc: Control = _live_tiles[str(display_keys[0])].call("get_focus_control")
	_btn_abandonar.focus_neighbor_bottom = _btn_abandonar.get_path_to(first_fc)
	_btn_toggle_live.focus_neighbor_bottom = _btn_toggle_live.get_path_to(_zoom_back_btn if _zoom_back_btn.visible else first_fc)
	_btn_hall.focus_neighbor_bottom = _btn_hall.get_path_to(_zoom_back_btn if _zoom_back_btn.visible else first_fc)

	if _zoom_back_btn.visible:
		_zoom_back_btn.focus_neighbor_top = _zoom_back_btn.get_path_to(top_anchor)
		_zoom_back_btn.focus_neighbor_bottom = _zoom_back_btn.get_path_to(first_fc)
		_zoom_back_btn.focus_neighbor_left = _zoom_back_btn.get_path_to(first_fc)
		_zoom_back_btn.focus_neighbor_right = _zoom_back_btn.get_path_to(first_fc)

	for i in n:
		var feed: Node = _live_tiles[str(display_keys[i])]
		var fc: Control = feed.call("get_focus_control")
		var left_fc: Control = _live_tiles[str(display_keys[posmod(i - 1, n)])].call("get_focus_control")
		var right_fc: Control = _live_tiles[str(display_keys[posmod(i + 1, n)])].call("get_focus_control")
		fc.focus_neighbor_left = fc.get_path_to(left_fc)
		fc.focus_neighbor_right = fc.get_path_to(right_fc)
		if i - cols >= 0:
			var up_fc: Control = _live_tiles[str(display_keys[i - cols])].call("get_focus_control")
			fc.focus_neighbor_top = fc.get_path_to(up_fc)
		else:
			fc.focus_neighbor_top = fc.get_path_to(_zoom_back_btn if _zoom_back_btn.visible else top_anchor)
		if i + cols < n:
			var dn_fc: Control = _live_tiles[str(display_keys[i + cols])].call("get_focus_control")
			fc.focus_neighbor_bottom = fc.get_path_to(dn_fc)
		else:
			fc.focus_neighbor_bottom = fc.get_path_to(top_anchor)

	if _zoom_back_btn.visible:
		first_fc.grab_focus()
	elif top_anchor.has_focus() or _btn_abandonar.has_focus():
		first_fc.grab_focus()


func _on_live_feed_activated(key: String) -> void:
	if _zoomed_live_key == key:
		_zoomed_live_key = ""
	else:
		_zoomed_live_key = key
	_sync_watch_mode()
	_rebuild_live_grid()


func _on_live_video_frame_received(key: String, meta: Dictionary, jpg: PackedByteArray) -> void:
	if not is_inside_tree():
		return
	if TournamentLan.spectator_only and not _auto_entered_live and not _champ_overlay.visible:
		_auto_entered_live = true
		_set_live_view(true)
		return
	if _show_live_view:
		if not _live_tiles.has(key) and _zoomed_live_key.is_empty():
			_rebuild_live_grid()
		elif _live_tiles.has(key):
			var feed: Node = _live_tiles[key]
			if is_instance_valid(feed):
				feed.call("apply_video_frame", jpg, meta)
	elif TournamentLan.is_lan_active():
		_btn_toggle_live.text = "📺 EN VIVO (%d) [Y]" % _collect_live_entries().size()


func _on_live_matches_changed() -> void:
	if not is_inside_tree():
		return
	if TournamentLan.spectator_only and not _auto_entered_live and not _champ_overlay.visible and not _collect_live_entries().is_empty():
		_auto_entered_live = true
		_set_live_view(true)
		return
	if TournamentLan.is_lan_active():
		_btn_toggle_live.text = "🏆 LLAVES [Y]" if _show_live_view else "📺 EN VIVO (%d) [Y]" % _collect_live_entries().size()
	if _show_live_view:
		_rebuild_live_grid()


func _refresh_lan_status() -> void:
	if not _lan_disconnected_msg.is_empty():
		_summary_lbl.offset_top = 4.0
		_summary_lbl.offset_bottom = 34.0
		_lan_status_lbl.visible = true
		_lan_status_lbl.text = "⚠ %s" % _lan_disconnected_msg
		_lan_status_lbl.add_theme_color_override("font_color", Color("ff5c77"))
		return
	if not TournamentLan.is_lan_active():
		_summary_lbl.offset_top = 8.0
		_summary_lbl.offset_bottom = 56.0
		_lan_status_lbl.visible = false
		return
	_summary_lbl.offset_top = 4.0
	_summary_lbl.offset_bottom = 34.0
	_lan_status_lbl.visible = true
	var sts := TournamentLan.get_all_station_names()
	if TournamentLan.is_host():
		_lan_status_lbl.text = "HOST LAN (%s) · %s · %d PANTALLA(S): %s" % [
			TournamentLan.get_host_ip_display(), TournamentLan.station_name, sts.size(), ", ".join(sts)
		]
		_lan_status_lbl.add_theme_color_override("font_color", GOLD)
	elif TournamentLan.spectator_only:
		_lan_status_lbl.text = "📺 SOLO PANTALLA (TV) · %s conectado a %s · %d pantalla(s)" % [
			TournamentLan.station_name, TournamentLan.host_ip, sts.size()
		]
		_lan_status_lbl.add_theme_color_override("font_color", CYAN)
	else:
		_lan_status_lbl.text = "🎮 %s · CONECTADO A HOST %s · %d pantalla(s)" % [
			TournamentLan.station_name, TournamentLan.host_ip, sts.size()
		]
		_lan_status_lbl.add_theme_color_override("font_color", EMERALD)


func _build_bracket_cards() -> void:
	for ch in _cards_layer.get_children():
		ch.queue_free()
	_connector_pairs.clear()
	_in_progress_timers.clear()
	_host_release_btns.clear()

	var st := GameState.tournament_state
	var bsize := int(st.get("bracket_size", 4))
	var rounds: Array = st.get("rounds", [])
	if rounds.is_empty():
		_lines_layer.queue_redraw()
		return

	var total_r := rounds.size()
	var r1_matches: int = (rounds[0] as Array).size()
	var row_h := 74.0 if r1_matches >= 8 else (90.0 if r1_matches >= 4 else (140.0 if r1_matches == 2 else 220.0))
	var card_h := 62.0 if r1_matches >= 8 else (76.0 if total_r >= 2 else 118.0)
	var header_h := 38.0
	var canvas_h := maxf(420.0, header_h + float(r1_matches) * row_h + 16.0)
	var card_w := 320.0 if total_r == 1 else (238.0 if total_r <= 3 else 218.0)
	var col_gap := 0.0
	var start_x := 18.0
	if total_r == 1:
		start_x = (1216.0 - card_w) * 0.5
	elif total_r == 2:
		start_x = 180.0
		col_gap = 360.0
	elif total_r == 3:
		start_x = 60.0
		col_gap = 190.0
	else:
		start_x = 16.0
		col_gap = 92.0

	var canvas_w := maxf(1216.0, start_x * 2.0 + float(total_r) * card_w + float(maxi(0, total_r - 1)) * col_gap)
	_bracket_canvas.custom_minimum_size = Vector2(canvas_w, canvas_h)

	var avail := TournamentData.get_available_matches(st)
	if avail.is_empty():
		_selected_match_idx = 0
	else:
		_selected_match_idx = clampi(_selected_match_idx, 0, avail.size() - 1)
	var active: Dictionary = avail[_selected_match_idx] if not avail.is_empty() else {}
	var active_r := int(active.get("round_idx", -1))
	var active_m := int(active.get("match_idx", -1))

	var centers: Array = []
	for r in total_r:
		var x := start_x + float(r) * (card_w + col_gap)
		var r_hdr := Label.new()
		r_hdr.position = Vector2(x, 4.0)
		r_hdr.size = Vector2(card_w, 28.0)
		r_hdr.text = TournamentData.round_short_name(bsize, r)
		r_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r_hdr.add_theme_font_size_override("font_size", 16)
		r_hdr.add_theme_color_override("font_color", GOLD if r == total_r - 1 else CYAN)
		r_hdr.add_theme_color_override("font_outline_color", Color("0b0614"))
		r_hdr.add_theme_constant_override("outline_size", 4)
		_cards_layer.add_child(r_hdr)

		var r_matches: Array = rounds[r]
		var r_centers: Array[Vector2] = []
		for m in r_matches.size():
			var cy := (canvas_h * 0.5 + 10.0) if total_r == 1 else (header_h + (float(m) + 0.5) * row_h)
			if r > 0:
				var prev: Array = centers[r - 1]
				cy = (prev[m * 2].y + prev[m * 2 + 1].y) * 0.5
			r_centers.append(Vector2(x + card_w * 0.5, cy))

			var md: Dictionary = r_matches[m]
			var is_active := (r == active_r and m == active_m)
			var is_ready := _is_match_in_avail(avail, r, m)
			var card := _create_match_card(md, r, m, Vector2(x, cy - card_h * 0.5), Vector2(card_w, card_h), is_active, is_ready)
			_cards_layer.add_child(card)
		centers.append(r_centers)

	for r in range(total_r - 1):
		var cur_c: Array = centers[r]
		var nxt_c: Array = centers[r + 1]
		var r_matches: Array = rounds[r]
		for m in cur_c.size():
			var md: Dictionary = r_matches[m]
			var p_idx := m >> 1
			if p_idx < nxt_c.size():
				var from_pt := Vector2(cur_c[m].x + card_w * 0.5, cur_c[m].y)
				var to_pt := Vector2(nxt_c[p_idx].x - card_w * 0.5, nxt_c[p_idx].y)
				var m_st := TournamentData.get_match_status(md)
				_connector_pairs.append({
					"from": from_pt,
					"to": to_pt,
					"done": bool(md.get("played", false)),
					"active": (r == active_r and m == active_m) or (m_st == "in_progress"),
				})
	_lines_layer.queue_redraw()


func _is_match_in_avail(avail: Array[Dictionary], r_idx: int, m_idx: int) -> bool:
	for item: Dictionary in avail:
		if int(item["round_idx"]) == r_idx and int(item["match_idx"]) == m_idx:
			return true
	return false


func _create_match_card(md: Dictionary, round_idx: int, match_idx: int, pos: Vector2, sz: Vector2, is_active: bool, is_ready: bool = false) -> PanelContainer:
	var card := PanelContainer.new()
	card.position = pos
	card.size = sz
	card.clip_contents = false
	var played := bool(md.get("played", false))
	var is_bye := bool(md.get("is_bye", false))
	var m_status := TournamentData.get_match_status(md)
	var in_prog := (m_status == "in_progress")
	var sb := StyleBoxFlat.new()
	if in_prog:
		var info := _fmt_elapsed(int(md.get("started_at_ms", 0)))
		sb.bg_color = Color(0.05, 0.16, 0.28, 0.96)
		sb.border_color = GOLD if bool(info["delayed"]) else CYAN
		sb.border_width_left = 3
		sb.border_width_top = 3
		sb.border_width_right = 3
		sb.border_width_bottom = 5
	elif is_active:
		sb.bg_color = Color(0.18, 0.13, 0.36, 0.97)
		sb.border_color = GOLD
		sb.border_width_left = 3
		sb.border_width_top = 3
		sb.border_width_right = 3
		sb.border_width_bottom = 5
	elif is_bye:
		sb.bg_color = Color(0.05, 0.12, 0.20, 0.88)
		sb.border_color = Color(0.25, 0.72, 0.9, 0.65)
		sb.set_border_width_all(2)
	elif played:
		sb.bg_color = Color(0.05, 0.16, 0.14, 0.93)
		sb.border_color = EMERALD
		sb.border_width_left = 2
		sb.border_width_top = 2
		sb.border_width_right = 2
		sb.border_width_bottom = 4
	elif is_ready:
		sb.bg_color = Color(0.10, 0.12, 0.26, 0.92)
		sb.border_color = Color(0.45, 0.82, 1.0, 0.85)
		sb.border_width_left = 2
		sb.border_width_top = 2
		sb.border_width_right = 2
		sb.border_width_bottom = 4
	else:
		sb.bg_color = Color(0.07, 0.08, 0.18, 0.90)
		sb.border_color = Color(0.35, 0.42, 0.62, 0.78)
		sb.border_width_left = 2
		sb.border_width_top = 2
		sb.border_width_right = 2
		sb.border_width_bottom = 4
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	card.add_theme_stylebox_override("panel", sb)

	if is_ready and not TournamentLan.spectator_only:
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				Sfx.play("ui_hover", -3.0)
				_select_match_coords(round_idx, match_idx))

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 3)
	card.add_child(vb)

	var win_v: Variant = md.get("winner")
	var win_id := int(win_v.get("id", -1)) if win_v is Dictionary else -99
	vb.add_child(_create_slot_row(md.get("p1"), win_id, played))
	vb.add_child(_create_slot_row(md.get("p2"), win_id, played))

	if in_prog:
		var badge := PanelContainer.new()
		badge.position = Vector2(6.0, -14.0)
		badge.z_index = 4
		var b_sb := StyleBoxFlat.new()
		b_sb.bg_color = Color(0.04, 0.08, 0.18, 0.96)
		b_sb.border_color = CYAN
		b_sb.set_border_width_all(1)
		b_sb.set_corner_radius_all(7)
		b_sb.content_margin_left = 6
		b_sb.content_margin_right = 6
		b_sb.content_margin_top = 1
		b_sb.content_margin_bottom = 1
		badge.add_theme_stylebox_override("panel", b_sb)

		var bhb := HBoxContainer.new()
		bhb.add_theme_constant_override("separation", 6)
		badge.add_child(bhb)

		var st_nm := str(md.get("station", "Cabina"))
		var info := _fmt_elapsed(int(md.get("started_at_ms", 0)))
		var st_lbl := Label.new()
		st_lbl.text = "%s %s · %s" % ["⚠" if bool(info["delayed"]) else "🔥", st_nm, str(info["text"])]
		st_lbl.add_theme_font_size_override("font_size", 10)
		st_lbl.add_theme_color_override("font_color", GOLD if bool(info["delayed"]) else CYAN)
		bhb.add_child(st_lbl)

		if TournamentLan.is_host():
			var rel_btn := Button.new()
			rel_btn.text = "LIBERAR"
			rel_btn.focus_mode = Control.FOCUS_ALL
			rel_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			rel_btn.add_theme_font_size_override("font_size", 9)
			rel_btn.add_theme_color_override("font_color", Color("ff8fa3"))
			var rel_norm := StyleBoxFlat.new()
			rel_norm.bg_color = Color(0.24, 0.06, 0.12, 0.9)
			rel_norm.border_color = Color(0.85, 0.32, 0.45, 0.8)
			rel_norm.set_border_width_all(1)
			rel_norm.set_corner_radius_all(5)
			rel_norm.content_margin_left = 5
			rel_norm.content_margin_right = 5
			var rel_focus := StyleBoxFlat.new()
			rel_focus.bg_color = Color(0.45, 0.10, 0.18, 0.98)
			rel_focus.border_color = GOLD
			rel_focus.set_border_width_all(2)
			rel_focus.set_corner_radius_all(5)
			rel_focus.content_margin_left = 5
			rel_focus.content_margin_right = 5
			rel_btn.add_theme_stylebox_override("normal", rel_norm)
			rel_btn.add_theme_stylebox_override("hover", rel_focus)
			rel_btn.add_theme_stylebox_override("pressed", rel_focus)
			rel_btn.add_theme_stylebox_override("focus", rel_focus)
			rel_btn.pressed.connect(func() -> void:
				Sfx.play("ui_click")
				TournamentLan.host_release_match(round_idx, match_idx))
			bhb.add_child(rel_btn)
			_host_release_btns.append(rel_btn)

		card.add_child(badge)
		_in_progress_timers.append({
			"lbl": st_lbl,
			"started_at_ms": int(md.get("started_at_ms", 0)),
			"station": st_nm,
			"sb": sb,
		})

	return card


func _wire_host_release_focus() -> void:
	if not TournamentLan.is_host() or _show_live_view or _host_release_btns.is_empty():
		return
	GF.wire_horizontal(_host_release_btns)
	var top_anchor: Control = _btn_toggle_live if _btn_toggle_live.visible else _btn_abandonar
	var has_fight := _next_card.visible and _btn_pelear.visible and not _btn_pelear.disabled
	var bot_anchor: Control = _btn_pelear if has_fight else top_anchor
	for rb: Button in _host_release_btns:
		rb.focus_neighbor_top = rb.get_path_to(top_anchor)
		rb.focus_neighbor_bottom = rb.get_path_to(bot_anchor)
	var first_rb := _host_release_btns[0]
	for tb: Control in [_btn_abandonar, _btn_toggle_live, _btn_reiniciar, _btn_hall]:
		if tb.visible:
			tb.focus_neighbor_bottom = tb.get_path_to(first_rb)
	if has_fight:
		_btn_pelear.focus_neighbor_top = _btn_pelear.get_path_to(first_rb)


func _create_slot_row(slot_v: Variant, win_id: int, played: bool) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)

	if not (slot_v is Dictionary):
		var tbd := Label.new()
		tbd.text = "· Por definir"
		tbd.add_theme_font_size_override("font_size", 12)
		tbd.add_theme_color_override("font_color", MUTED)
		hb.add_child(tbd)
		return hb

	var slot: Dictionary = slot_v
	if bool(slot.get("is_bye", false)):
		var bye_lbl := Label.new()
		bye_lbl.text = "★ PASE DIRECTO"
		bye_lbl.add_theme_font_size_override("font_size", 12)
		bye_lbl.add_theme_color_override("font_color", Color("7dd3fc"))
		hb.add_child(bye_lbl)
		return hb

	var sid := int(slot.get("id", -1))
	var is_winner := played and (sid == win_id)
	var is_loser := played and (sid != win_id)
	var cdata := Roster.by_id(str(slot.get("char_id", "c1")))

	var port := TextureRect.new()
	port.custom_minimum_size = Vector2(22, 22)
	port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	port.texture = SpriteRig.get_portrait_texture(cdata.sprite_dir)
	if is_loser:
		port.modulate = Color(0.5, 0.5, 0.5, 0.6)
	hb.add_child(port)

	var lbl := Label.new()
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.clip_text = true
	var nm := str(slot.get("name", "Jugador"))
	lbl.text = ("✓ " + nm) if is_winner else nm
	lbl.add_theme_font_size_override("font_size", 13)
	if is_winner:
		lbl.add_theme_color_override("font_color", EMERALD)
	elif is_loser:
		lbl.add_theme_color_override("font_color", MUTED)
	elif bool(slot.get("is_cpu", false)):
		lbl.add_theme_color_override("font_color", Color("94a3b8"))
	else:
		lbl.add_theme_color_override("font_color", Color.WHITE)
	hb.add_child(lbl)
	return hb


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
		_round_title_lbl.offset_left = 24.0
		_round_title_lbl.text = "SIN DUELOS LIBRES POR AHORA"
		_waiting_lbl.visible = true
		_waiting_lbl.text = _build_waiting_summary()
		if _btn_abandonar.focus_mode != Control.FOCUS_NONE:
			_btn_hall.grab_focus()
		return

	_waiting_lbl.visible = false
	_set_next_match_fighters_visible(true)
	_btn_pelear.visible = true

	var multi := avail.size() > 1
	_prev_match_btn.visible = multi
	_next_match_btn.visible = multi
	_round_title_lbl.offset_left = 64.0 if multi else 24.0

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
	if TournamentLan.spectator_only or _claim_pending or not _lan_disconnected_msg.is_empty():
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


func _on_lan_state_synced(_st: Dictionary) -> void:
	if not is_inside_tree():
		return
	_lan_disconnected_msg = ""
	if _reconnect_overlay.visible:
		_reconnect_overlay.visible = false
		_btn_reconnect.disabled = false
	var had_waiting := _was_waiting_matches
	if TournamentLan.spectator_only and not _auto_entered_live and not bool(_st.get("completed", false)) and not _collect_live_entries().is_empty():
		_auto_entered_live = true
		_show_live_view = true
	_refresh_view()
	var avail := TournamentData.get_available_matches(GameState.tournament_state)
	if had_waiting and not avail.is_empty() and not TournamentLan.spectator_only:
		_was_waiting_matches = false
		Sfx.play("ui_hover")


func _on_lan_stations_changed(_stations: Array) -> void:
	if is_inside_tree():
		_refresh_lan_status()


func _on_lan_connection_status(connected: bool, message: String) -> void:
	if not is_inside_tree():
		return
	if _reconnect_overlay.visible:
		_reconnect_status_lbl.text = message
		_btn_reconnect.disabled = false
		if connected:
			_lan_disconnected_msg = ""
			_reconnect_overlay.visible = false
			_refresh_view()


func _on_lan_claim_result(ok: bool, round_idx: int, match_idx: int, reason: String) -> void:
	if not is_inside_tree():
		return
	_claim_pending = false
	if ok:
		var nxt := GameState.prepare_tournament_match(round_idx, match_idx)
		if nxt.is_empty():
			TournamentLan.request_release_match(round_idx, match_idx)
			_refresh_view()
			return
		SceneTransition.change_scene("res://scenes/match.tscn")
	else:
		_ai_sim_lbl.visible = true
		_ai_sim_lbl.text = reason if not reason.is_empty() else "YA RESERVADO"
		_refresh_view()


func _on_reconnect_pressed() -> void:
	Sfx.play("ui_click")
	_btn_reconnect.disabled = true
	_reconnect_status_lbl.text = "⏳ Intentando reconectar con el Host..."
	var err := TournamentLan.reconnect_last_host()
	if err != OK:
		_btn_reconnect.disabled = false
		_reconnect_status_lbl.text = "⚠ No se pudo conectar aún. Revisa que el Host haya reabierto la sala."


func _on_lan_disconnected(reason: String) -> void:
	if not is_inside_tree():
		return
	_claim_pending = false
	_auto_entered_live = false
	_lan_disconnected_msg = reason if not reason.is_empty() else "Se perdió la conexión con el Host."
	_refresh_view()
	_reconnect_status_lbl.text = _lan_disconnected_msg
	_btn_reconnect.disabled = false
	_reconnect_overlay.visible = true
	_btn_reconnect.grab_focus()


func _show_champion_overlay() -> void:
	if TournamentLan.is_lan_active():
		TournamentLan.set_watch_mode("")
	var champ: Variant = GameState.tournament_state.get("champion")
	var runner: Variant = GameState.tournament_state.get("runner_up")
	if not (champ is Dictionary):
		return
	var cid := str(champ.get("char_id", "c1"))
	var cdata := Roster.by_id(cid)
	_champ_name_lbl.text = str(champ.get("name", "CAMPEÓN")).to_upper()
	_champ_name_lbl.add_theme_color_override("font_color", cdata.accent)
	_champ_char_lbl.text = "Luchador: %s" % cdata.display_name
	if runner is Dictionary:
		var rc := Roster.by_id(str(runner.get("char_id", "c2")))
		_runner_up_lbl.text = "2.º Puesto (Subcampeón): %s (%s)" % [str(runner.get("name", "Subcampeón")), rc.display_name]
	else:
		_runner_up_lbl.text = ""
	var bsize := int(GameState.tournament_state.get("bracket_size", 4))
	var humans := int(GameState.tournament_state.get("human_count", 1))
	var no_ai := bool(GameState.tournament_state.get("no_ai", false))
	_champ_meta_lbl.text = (
		"Torneo Solo Humanos (%d participantes)\nRegistrado en el Salón de la Fama." % humans
		if no_ai else
		"Torneo de %d participantes (%d humanos)\nRegistrado en el Salón de la Fama." % [bsize, humans]
	)

	_champ_overlay.visible = true
	if TournamentLan.is_client():
		_btn_new_tournament.visible = false
		_btn_new_tournament.disabled = true
		_btn_main_menu.focus_neighbor_left = _btn_main_menu.get_path_to(_btn_main_menu)
		_btn_main_menu.focus_neighbor_right = _btn_main_menu.get_path_to(_btn_main_menu)
		_btn_main_menu.grab_focus()
	else:
		_btn_new_tournament.visible = true
		_btn_new_tournament.disabled = false
		GF.wire_horizontal([_btn_new_tournament, _btn_main_menu])
		_btn_new_tournament.grab_focus()
	_request_champ_rig(cdata.sprite_dir)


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
	for ch in _hall_vbox.get_children():
		ch.queue_free()
	var items := GameState.tournament_hall_of_fame
	_hall_empty_lbl.visible = items.is_empty()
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

	_hall_overlay.visible = true
	_btn_close_hall.focus_mode = Control.FOCUS_ALL
	_btn_close_hall.focus_neighbor_left = _btn_close_hall.get_path_to(_btn_close_hall)
	_btn_close_hall.focus_neighbor_right = _btn_close_hall.get_path_to(_btn_close_hall)
	_btn_close_hall.focus_neighbor_top = _btn_close_hall.get_path_to(_btn_close_hall)
	_btn_close_hall.focus_neighbor_bottom = _btn_close_hall.get_path_to(_btn_close_hall)
	_btn_close_hall.grab_focus()


func _wire_tex_btn(tb: TextureButton, cb: Callable) -> void:
	tb.mouse_entered.connect(func() -> void:
		if not tb.disabled:
			Sfx.play("ui_hover", -4.0)
			if tb.focus_mode != Control.FOCUS_NONE and not tb.has_focus():
				tb.grab_focus())
	tb.button_down.connect(func() -> void:
		if not tb.disabled:
			tb.scale = Vector2(0.95, 0.95))
	tb.button_up.connect(func() -> void:
		if not tb.disabled:
			tb.scale = Vector2(1.06, 1.06) if tb.has_focus() else Vector2.ONE)
	tb.focus_exited.connect(func() -> void:
		tb.scale = Vector2.ONE)
	tb.pressed.connect(func() -> void:
		if not tb.disabled:
			Sfx.play("ui_click")
			cb.call())
