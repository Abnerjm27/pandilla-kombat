extends RefCounted
## Submódulo LAN y Espectador en Vivo para la pantalla de llaves (`tournament_bracket.gd`).

const GF := preload("res://ui/gamepad_focus.gd")
const LiveFeedScript := preload("res://ui/tournament_live_feed.gd")

const GOLD := Color("ffd166")
const CYAN := Color("00e5ff")
const EMERALD := Color("33ff73")


static func connect_signals(b: Control) -> void:
	if not TournamentLan.state_synced.is_connected(b._on_lan_state_synced):
		TournamentLan.state_synced.connect(b._on_lan_state_synced)
	if not TournamentLan.stations_changed.is_connected(b._on_lan_stations_changed):
		TournamentLan.stations_changed.connect(b._on_lan_stations_changed)
	if not TournamentLan.match_claim_result.is_connected(b._on_lan_claim_result):
		TournamentLan.match_claim_result.connect(b._on_lan_claim_result)
	if not TournamentLan.connection_status_changed.is_connected(b._on_lan_connection_status):
		TournamentLan.connection_status_changed.connect(b._on_lan_connection_status)
	if not TournamentLan.disconnected_from_host.is_connected(b._on_lan_disconnected):
		TournamentLan.disconnected_from_host.connect(b._on_lan_disconnected)
	if not TournamentLan.live_video_frame_received.is_connected(b._on_live_video_frame_received):
		TournamentLan.live_video_frame_received.connect(b._on_live_video_frame_received)
	if not TournamentLan.live_matches_changed.is_connected(b._on_live_matches_changed):
		TournamentLan.live_matches_changed.connect(b._on_live_matches_changed)


static func disconnect_signals(b: Control) -> void:
	if TournamentLan.is_lan_active():
		TournamentLan.set_watch_mode("")
	if TournamentLan.state_synced.is_connected(b._on_lan_state_synced):
		TournamentLan.state_synced.disconnect(b._on_lan_state_synced)
	if TournamentLan.stations_changed.is_connected(b._on_lan_stations_changed):
		TournamentLan.stations_changed.disconnect(b._on_lan_stations_changed)
	if TournamentLan.match_claim_result.is_connected(b._on_lan_claim_result):
		TournamentLan.match_claim_result.disconnect(b._on_lan_claim_result)
	if TournamentLan.connection_status_changed.is_connected(b._on_lan_connection_status):
		TournamentLan.connection_status_changed.disconnect(b._on_lan_connection_status)
	if TournamentLan.disconnected_from_host.is_connected(b._on_lan_disconnected):
		TournamentLan.disconnected_from_host.disconnect(b._on_lan_disconnected)
	if TournamentLan.live_video_frame_received.is_connected(b._on_live_video_frame_received):
		TournamentLan.live_video_frame_received.disconnect(b._on_live_video_frame_received)
	if TournamentLan.live_matches_changed.is_connected(b._on_live_matches_changed):
		TournamentLan.live_matches_changed.disconnect(b._on_live_matches_changed)


static func collect_live_entries() -> Dictionary:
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


static func sync_watch_mode(b: Control) -> void:
	if not TournamentLan.is_lan_active():
		return
	if not b._show_live_view or b._champ_overlay.visible:
		TournamentLan.set_watch_mode("")
	elif not b._zoomed_live_key.is_empty():
		TournamentLan.set_watch_mode("zoom:" + b._zoomed_live_key)
	else:
		TournamentLan.set_watch_mode("grid")


static func apply_role_layout(b: Control) -> void:
	var is_tv := TournamentLan.spectator_only
	var is_client := TournamentLan.is_client()
	var lan_on := TournamentLan.is_lan_active()
	if not lan_on:
		b._show_live_view = false
	var live_entries := collect_live_entries()
	b._btn_toggle_live.visible = lan_on
	b._btn_toggle_live.disabled = not lan_on
	b._btn_toggle_live.text = "🏆 LLAVES [Y]" if b._show_live_view else "📺 EN VIVO (%d) [Y]" % live_entries.size()

	b._live_panel.visible = b._show_live_view
	b._bracket_panel.visible = not b._show_live_view
	b._next_card.visible = (not is_tv) and (not b._show_live_view)
	b._bracket_panel.offset_bottom = 704.0 if is_tv else 524.0

	var show_reset := (not is_tv) and (not is_client)
	b._btn_reiniciar.visible = show_reset
	b._btn_reiniciar.disabled = not show_reset

	var top_btns: Array[Control] = [b._btn_abandonar]
	if lan_on:
		top_btns.append(b._btn_toggle_live)
	if show_reset:
		top_btns.append(b._btn_reiniciar)
	top_btns.append(b._btn_hall)
	GF.wire_horizontal(top_btns)

	sync_watch_mode(b)
	if b._show_live_view:
		rebuild_live_grid(b)
	else:
		var down_target: Control = b._btn_abandonar if is_tv else b._btn_pelear
		for tb: Control in top_btns:
			tb.focus_neighbor_bottom = tb.get_path_to(tb if is_tv else down_target)


static func set_live_view(b: Control, active: bool) -> void:
	if active and not TournamentLan.is_lan_active():
		return
	b._show_live_view = active
	if not active:
		b._zoomed_live_key = ""
		b._live_grid_sig = ""
	b._refresh_view()
	if b._show_live_view:
		var keys: Array = collect_live_entries().keys()
		keys.sort()
		if not keys.is_empty() and b._live_tiles.has(keys[0]):
			var f0: Control = b._live_tiles[keys[0]].call("get_focus_control")
			if f0 != null:
				f0.grab_focus()
		else:
			b._btn_toggle_live.grab_focus()


static func rebuild_live_grid(b: Control) -> void:
	var entries := collect_live_entries()
	var keys: Array = entries.keys()
	keys.sort()
	if not b._zoomed_live_key.is_empty() and not entries.has(b._zoomed_live_key):
		b._zoomed_live_key = ""
		sync_watch_mode(b)

	var display_keys: Array = [b._zoomed_live_key] if not b._zoomed_live_key.is_empty() else keys
	var sig := "%s|%s" % [b._zoomed_live_key, ",".join(keys)]
	b._live_empty_lbl.visible = display_keys.is_empty()
	b._zoom_back_btn.visible = not b._zoomed_live_key.is_empty()
	b._live_header_lbl.text = (
		"📺 EN DIRECTO · MODO ZOOM ([A] / [B] VOLVER AL MOSAICO)"
		if not b._zoomed_live_key.is_empty() else
		"📺 PANTALLAS EN VIVO (%d ACTIVAS) · ELIGE UNA CON MANDO PARA ZOOM [A] · [Y] LLAVES" % keys.size()
	)

	if sig != b._live_grid_sig:
		b._live_grid_sig = sig
		for ch in b._live_grid.get_children():
			ch.queue_free()
		b._live_tiles.clear()
		b._live_grid.columns = 1 if display_keys.size() <= 1 else 2

		for k_v: Variant in display_keys:
			var k := str(k_v)
			var feed := LiveFeedScript.new() as PanelContainer
			feed.custom_minimum_size = Vector2(580, 540) if not b._zoomed_live_key.is_empty() else Vector2(580, 260)
			feed.call("set_zoom_mode", not b._zoomed_live_key.is_empty())
			var info: Dictionary = entries.get(k, {}) as Dictionary
			feed.call("setup_match", k, str(info.get("station", "Cabina")), str(info.get("title", "Duelo")))
			feed.connect("feed_activated", b._on_live_feed_activated)
			b._live_grid.add_child(feed)
			b._live_tiles[k] = feed
			if TournamentLan.live_video_frames.has(k):
				var v_entry: Dictionary = TournamentLan.live_video_frames[k] as Dictionary
				feed.call("apply_video_frame", v_entry.get("jpg", PackedByteArray()) as PackedByteArray, v_entry.get("meta", {}) as Dictionary)

		wire_live_grid_focus(b, display_keys)


static func wire_live_grid_focus(b: Control, display_keys: Array) -> void:
	var cols := maxi(1, b._live_grid.columns)
	var n := display_keys.size()
	var top_anchor: Control = b._btn_toggle_live if b._btn_toggle_live.visible else b._btn_abandonar
	if n == 0:
		top_anchor.focus_neighbor_bottom = top_anchor.get_path_to(b._btn_hall)
		b._btn_abandonar.focus_neighbor_bottom = b._btn_abandonar.get_path_to(b._btn_abandonar)
		b._btn_hall.focus_neighbor_bottom = b._btn_hall.get_path_to(b._btn_hall)
		return

	var first_fc: Control = b._live_tiles[str(display_keys[0])].call("get_focus_control")
	b._btn_abandonar.focus_neighbor_bottom = b._btn_abandonar.get_path_to(first_fc)
	b._btn_toggle_live.focus_neighbor_bottom = b._btn_toggle_live.get_path_to(b._zoom_back_btn if b._zoom_back_btn.visible else first_fc)
	b._btn_hall.focus_neighbor_bottom = b._btn_hall.get_path_to(b._zoom_back_btn if b._zoom_back_btn.visible else first_fc)

	if b._zoom_back_btn.visible:
		b._zoom_back_btn.focus_neighbor_top = b._zoom_back_btn.get_path_to(top_anchor)
		b._zoom_back_btn.focus_neighbor_bottom = b._zoom_back_btn.get_path_to(first_fc)
		b._zoom_back_btn.focus_neighbor_left = b._zoom_back_btn.get_path_to(first_fc)
		b._zoom_back_btn.focus_neighbor_right = b._zoom_back_btn.get_path_to(first_fc)

	for i in n:
		var feed: Node = b._live_tiles[str(display_keys[i])]
		var fc: Control = feed.call("get_focus_control")
		var left_fc: Control = b._live_tiles[str(display_keys[posmod(i - 1, n)])].call("get_focus_control")
		var right_fc: Control = b._live_tiles[str(display_keys[posmod(i + 1, n)])].call("get_focus_control")
		fc.focus_neighbor_left = fc.get_path_to(left_fc)
		fc.focus_neighbor_right = fc.get_path_to(right_fc)
		if i - cols >= 0:
			var up_fc: Control = b._live_tiles[str(display_keys[i - cols])].call("get_focus_control")
			fc.focus_neighbor_top = fc.get_path_to(up_fc)
		else:
			fc.focus_neighbor_top = fc.get_path_to(b._zoom_back_btn if b._zoom_back_btn.visible else top_anchor)
		if i + cols < n:
			var dn_fc: Control = b._live_tiles[str(display_keys[i + cols])].call("get_focus_control")
			fc.focus_neighbor_bottom = fc.get_path_to(dn_fc)
		else:
			fc.focus_neighbor_bottom = fc.get_path_to(top_anchor)

	if b._zoom_back_btn.visible:
		first_fc.grab_focus()
	elif top_anchor.has_focus() or b._btn_abandonar.has_focus():
		first_fc.grab_focus()


static func on_live_feed_activated(b: Control, key: String) -> void:
	if b._zoomed_live_key == key:
		b._zoomed_live_key = ""
	else:
		b._zoomed_live_key = key
	sync_watch_mode(b)
	rebuild_live_grid(b)


static func on_live_video_frame_received(b: Control, key: String, meta: Dictionary, jpg: PackedByteArray) -> void:
	if not b.is_inside_tree():
		return
	if TournamentLan.spectator_only and not b._auto_entered_live and not b._champ_overlay.visible:
		b._auto_entered_live = true
		set_live_view(b, true)
		return
	if b._show_live_view:
		if not b._live_tiles.has(key) and b._zoomed_live_key.is_empty():
			rebuild_live_grid(b)
		elif b._live_tiles.has(key):
			var feed: Node = b._live_tiles[key]
			if is_instance_valid(feed):
				feed.call("apply_video_frame", jpg, meta)
	elif TournamentLan.is_lan_active():
		b._btn_toggle_live.text = "📺 EN VIVO (%d) [Y]" % collect_live_entries().size()


static func on_live_matches_changed(b: Control) -> void:
	if not b.is_inside_tree():
		return
	if TournamentLan.spectator_only and not b._auto_entered_live and not b._champ_overlay.visible and not collect_live_entries().is_empty():
		b._auto_entered_live = true
		set_live_view(b, true)
		return
	if TournamentLan.is_lan_active():
		b._btn_toggle_live.text = "🏆 LLAVES [Y]" if b._show_live_view else "📺 EN VIVO (%d) [Y]" % collect_live_entries().size()
	if b._show_live_view:
		rebuild_live_grid(b)


static func refresh_lan_status(b: Control) -> void:
	if not b._lan_disconnected_msg.is_empty():
		b._summary_lbl.offset_top = 4.0
		b._summary_lbl.offset_bottom = 34.0
		b._lan_status_lbl.visible = true
		b._lan_status_lbl.text = "⚠ %s" % b._lan_disconnected_msg
		b._lan_status_lbl.add_theme_color_override("font_color", Color("ff5c77"))
		return
	if not TournamentLan.is_lan_active():
		b._summary_lbl.offset_top = 8.0
		b._summary_lbl.offset_bottom = 56.0
		b._lan_status_lbl.visible = false
		return
	b._summary_lbl.offset_top = 4.0
	b._summary_lbl.offset_bottom = 34.0
	b._lan_status_lbl.visible = true
	var sts := TournamentLan.get_all_station_names()
	if TournamentLan.is_host():
		b._lan_status_lbl.text = "HOST LAN (%s) · %s · %d PANTALLA(S): %s" % [
			TournamentLan.get_host_ip_display(), TournamentLan.station_name, sts.size(), ", ".join(sts)
		]
		b._lan_status_lbl.add_theme_color_override("font_color", GOLD)
	elif TournamentLan.spectator_only:
		b._lan_status_lbl.text = "📺 SOLO PANTALLA (TV) · %s conectado a %s · %d pantalla(s)" % [
			TournamentLan.station_name, TournamentLan.host_ip, sts.size()
		]
		b._lan_status_lbl.add_theme_color_override("font_color", CYAN)
	else:
		b._lan_status_lbl.text = "🎮 %s · CONECTADO A HOST %s · %d pantalla(s)" % [
			TournamentLan.station_name, TournamentLan.host_ip, sts.size()
		]
		b._lan_status_lbl.add_theme_color_override("font_color", EMERALD)


static func on_lan_state_synced(b: Control, _st: Dictionary) -> void:
	if not b.is_inside_tree():
		return
	b._lan_disconnected_msg = ""
	if b._reconnect_overlay.visible:
		b._reconnect_overlay.visible = false
		b._btn_reconnect.disabled = false
	var had_waiting: bool = bool(b._was_waiting_matches)
	if TournamentLan.spectator_only and not b._auto_entered_live and not bool(_st.get("completed", false)) and not collect_live_entries().is_empty():
		b._auto_entered_live = true
		b._show_live_view = true
	b._refresh_view()
	var avail := TournamentData.get_available_matches(GameState.tournament_state)
	if had_waiting and not avail.is_empty() and not TournamentLan.spectator_only:
		b._was_waiting_matches = false
		Sfx.play("ui_hover")


static func on_lan_stations_changed(b: Control, _stations: Array) -> void:
	if b.is_inside_tree():
		refresh_lan_status(b)


static func on_lan_connection_status(b: Control, connected: bool, message: String) -> void:
	if not b.is_inside_tree():
		return
	if b._reconnect_overlay.visible:
		b._reconnect_status_lbl.text = message
		b._btn_reconnect.disabled = false
		if connected:
			b._lan_disconnected_msg = ""
			b._reconnect_overlay.visible = false
			b._refresh_view()


static func on_lan_claim_result(b: Control, ok: bool, round_idx: int, match_idx: int, reason: String) -> void:
	if not b.is_inside_tree():
		return
	b._claim_pending = false
	if ok:
		if SceneTransition._busy:
			TournamentLan.request_release_match(round_idx, match_idx)
			return
		var nxt := GameState.prepare_tournament_match(round_idx, match_idx)
		if nxt.is_empty():
			TournamentLan.request_release_match(round_idx, match_idx)
			b._refresh_view()
			return
		SceneTransition.change_scene("res://scenes/match.tscn")
	else:
		b._ai_sim_lbl.visible = true
		b._ai_sim_lbl.text = reason if not reason.is_empty() else "YA RESERVADO"
		b._refresh_view()


static func on_reconnect_pressed(b: Control) -> void:
	Sfx.play("ui_click")
	b._btn_reconnect.disabled = true
	b._reconnect_status_lbl.text = "⏳ Intentando reconectar con el Host..."
	var err := TournamentLan.reconnect_last_host()
	if err != OK:
		b._btn_reconnect.disabled = false
		b._reconnect_status_lbl.text = "⚠ No se pudo conectar aún. Revisa que el Host haya reabierto la sala."


static func on_lan_disconnected(b: Control, reason: String) -> void:
	if not b.is_inside_tree():
		return
	b._claim_pending = false
	b._auto_entered_live = false
	b._lan_disconnected_msg = reason if not reason.is_empty() else "Se perdió la conexión con el Host."
	b._refresh_view()
	b._reconnect_status_lbl.text = b._lan_disconnected_msg
	b._btn_reconnect.disabled = false
	b._reconnect_overlay.visible = true
	b._btn_reconnect.grab_focus()
