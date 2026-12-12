extends RefCounted
## Submódulo de tarjetas del bracket, overlay de campeón y Salón de la Fama para TournamentBracket.

const PLATE_FRAME_TEX := preload("res://assets/ui/cyber_plate_frame.png")


static func _make_card_style(variant: String) -> StyleBoxTexture:
	var path := "res://assets/ui/frame_matchcard%s.png" % (("_" + variant) if variant != "" else "")
	var sb := StyleBoxTexture.new()
	sb.texture = load(path) as Texture2D
	sb.draw_center = false
	sb.texture_margin_left = 20.0
	sb.texture_margin_right = 20.0
	sb.texture_margin_top = 16.0
	sb.texture_margin_bottom = 16.0
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	return sb

static func build_bracket_cards(tb: Control) -> void:
	for ch in tb._cards_layer.get_children():
		ch.queue_free()
	tb._connector_pairs.clear()
	tb._in_progress_timers.clear()
	tb._host_release_btns.clear()

	var st: Dictionary = GameState.tournament_state
	var bsize := int(st.get("bracket_size", 4))
	var rounds: Array = st.get("rounds", [])
	if rounds.is_empty():
		tb._lines_layer.queue_redraw()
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
	tb._bracket_canvas.custom_minimum_size = Vector2(canvas_w, canvas_h)

	var avail := TournamentData.get_available_matches(st)
	if avail.is_empty():
		tb._selected_match_idx = 0
	else:
		tb._selected_match_idx = clampi(int(tb._selected_match_idx), 0, avail.size() - 1)
	var active: Dictionary = avail[int(tb._selected_match_idx)] if not avail.is_empty() else {}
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
		r_hdr.add_theme_color_override("font_color", tb.GOLD if r == total_r - 1 else tb.CYAN)
		r_hdr.add_theme_color_override("font_outline_color", Color("0b0614"))
		r_hdr.add_theme_constant_override("outline_size", 4)
		tb._cards_layer.add_child(r_hdr)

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
			var is_ready := is_match_in_avail(avail, r, m)
			var card := create_match_card(tb, md, r, m, Vector2(x, cy - card_h * 0.5), Vector2(card_w, card_h), is_active, is_ready)
			tb._cards_layer.add_child(card)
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
				tb._connector_pairs.append({
					"from": from_pt,
					"to": to_pt,
					"done": bool(md.get("played", false)),
					"active": (r == active_r and m == active_m) or (m_st == "in_progress"),
				})
	tb._lines_layer.queue_redraw()


static func is_match_in_avail(avail: Array[Dictionary], r_idx: int, m_idx: int) -> bool:
	for item: Dictionary in avail:
		if int(item["round_idx"]) == r_idx and int(item["match_idx"]) == m_idx:
			return true
	return false


static func create_match_card(tb: Control, md: Dictionary, round_idx: int, match_idx: int, pos: Vector2, sz: Vector2, is_active: bool, is_ready: bool = false) -> PanelContainer:
	var card := PanelContainer.new()
	card.position = pos
	card.size = sz
	card.clip_contents = false
	var played := bool(md.get("played", false))
	var is_bye := bool(md.get("is_bye", false))
	var m_status := TournamentData.get_match_status(md)
	var in_prog := (m_status == "in_progress")
	var tint := Color(0.68, 0.74, 0.86, 0.92)
	if in_prog:
		var info: Dictionary = tb._fmt_elapsed(int(md.get("started_at_ms", 0)))
		tint = Color(1.15, 0.95, 0.65, 1.0) if bool(info["delayed"]) else Color(0.85, 1.12, 1.2, 1.0)
	elif is_active:
		tint = Color(1.15, 1.02, 0.72, 1.0)
	elif is_bye:
		tint = Color(0.75, 0.92, 1.05, 0.88)
	elif played:
		tint = Color(0.72, 1.08, 0.85, 0.96)
	elif is_ready:
		tint = Color(0.95, 1.05, 1.15, 1.0)
	var variant := "slate"
	var fill := Color(0.03, 0.05, 0.10, 0.55)
	if in_prog:
		variant = ""
		fill = Color(0.03, 0.10, 0.16, 0.62)
	elif is_active:
		variant = "gold"
		fill = Color(0.12, 0.09, 0.03, 0.62)
	elif played:
		variant = "green"
		fill = Color(0.03, 0.12, 0.08, 0.58)
	elif is_ready:
		variant = ""
	var sb := _make_card_style(variant)
	card.add_theme_stylebox_override("panel", sb)

	if is_ready and not TournamentLan.spectator_only:
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				Sfx.play("ui_hover", -3.0)
				tb._select_match_coords(round_idx, match_idx))

	var fill_m := MarginContainer.new()
	fill_m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill_m.add_theme_constant_override("margin_left", 5)
	fill_m.add_theme_constant_override("margin_right", 5)
	fill_m.add_theme_constant_override("margin_top", 5)
	fill_m.add_theme_constant_override("margin_bottom", 5)
	var fill_rect := ColorRect.new()
	fill_rect.color = fill
	fill_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill_m.add_child(fill_rect)
	card.add_child(fill_m)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	card.add_child(vb)

	var win_v: Variant = md.get("winner")
	var win_id := int(win_v.get("id", -1)) if win_v is Dictionary else -99
	vb.add_child(create_slot_row(tb, md.get("p1"), win_id, played))
	var div := ColorRect.new()
	div.custom_minimum_size = Vector2(0, 1)
	div.color = Color(0.32, 0.42, 0.60, 0.42)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(div)
	vb.add_child(create_slot_row(tb, md.get("p2"), win_id, played))

	if in_prog:
		var badge := PanelContainer.new()
		badge.position = Vector2(6.0, -14.0)
		badge.z_index = 4
		var b_sb := StyleBoxFlat.new()
		b_sb.bg_color = Color(0.04, 0.08, 0.18, 0.96)
		b_sb.border_color = tb.CYAN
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
		var info: Dictionary = tb._fmt_elapsed(int(md.get("started_at_ms", 0)))
		var st_lbl := Label.new()
		st_lbl.text = "%s %s · %s" % ["⚠" if bool(info["delayed"]) else "🔥", st_nm, str(info["text"])]
		st_lbl.add_theme_font_size_override("font_size", 10)
		st_lbl.add_theme_color_override("font_color", tb.GOLD if bool(info["delayed"]) else tb.CYAN)
		bhb.add_child(st_lbl)

		if TournamentLan.is_host():
			var rel_btn := Button.new()
			rel_btn.text = "LIBERAR"
			rel_btn.focus_mode = Control.FOCUS_ALL
			ArcadeButtonStyle.apply(rel_btn, "red", 9, true)
			rel_btn.pressed.connect(func() -> void:
				Sfx.play("ui_click")
				TournamentLan.host_release_match(round_idx, match_idx))
			bhb.add_child(rel_btn)
			tb._host_release_btns.append(rel_btn)

		card.add_child(badge)
		tb._in_progress_timers.append({
			"lbl": st_lbl,
			"started_at_ms": int(md.get("started_at_ms", 0)),
			"station": st_nm,
			"sb": sb,
		})

	return card


static func wire_host_release_focus(tb: Control) -> void:
	if not TournamentLan.is_host() or bool(tb._show_live_view) or tb._host_release_btns.is_empty():
		return
	tb.GF.wire_horizontal(tb._host_release_btns)
	var top_anchor: Control = tb._btn_toggle_live if tb._btn_toggle_live.visible else tb._btn_abandonar
	var has_fight: bool = tb._next_card.visible and tb._btn_pelear.visible and not tb._btn_pelear.disabled
	var bot_anchor: Control = tb._btn_pelear if has_fight else top_anchor
	for rb: Button in tb._host_release_btns:
		rb.focus_neighbor_top = rb.get_path_to(top_anchor)
		rb.focus_neighbor_bottom = rb.get_path_to(bot_anchor)
	var first_rb: Button = tb._host_release_btns[0]
	for tbtn: Control in [tb._btn_abandonar, tb._btn_toggle_live, tb._btn_reiniciar, tb._btn_hall]:
		if tbtn.visible:
			tbtn.focus_neighbor_bottom = tbtn.get_path_to(first_rb)
	if has_fight:
		tb._btn_pelear.focus_neighbor_top = tb._btn_pelear.get_path_to(first_rb)


static func create_slot_row(tb: Control, slot_v: Variant, win_id: int, played: bool) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)

	if not (slot_v is Dictionary):
		var tbd := Label.new()
		tbd.text = "· Por definir"
		tbd.add_theme_font_size_override("font_size", 12)
		tbd.add_theme_color_override("font_color", tb.MUTED)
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

	var strip := ColorRect.new()
	strip.custom_minimum_size = Vector2(3, 20)
	strip.color = tb.EMERALD if is_winner else (Color(0.35, 0.38, 0.45, 0.5) if is_loser else cdata.accent)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(strip)

	var pf := PanelContainer.new()
	pf.custom_minimum_size = Vector2(24, 24)
	pf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pf_sb := StyleBoxFlat.new()
	pf_sb.bg_color = Color(0.03, 0.04, 0.08, 0.95)
	pf_sb.border_color = tb.EMERALD if is_winner else (Color(0.35, 0.38, 0.45, 0.55) if is_loser else cdata.accent)
	pf_sb.set_border_width_all(1)
	pf_sb.set_corner_radius_all(4)
	pf.add_theme_stylebox_override("panel", pf_sb)

	var port := TextureRect.new()
	port.custom_minimum_size = Vector2(22, 22)
	port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	port.texture = SpriteRig.get_portrait_texture(cdata.sprite_dir)
	if is_loser:
		port.modulate = Color(0.45, 0.45, 0.5, 0.55)
	pf.add_child(port)
	hb.add_child(pf)

	var lbl := Label.new()
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.clip_text = true
	var nm := str(slot.get("name", "Jugador"))
	lbl.text = ("✓ " + nm) if is_winner else nm
	lbl.add_theme_font_size_override("font_size", 13)
	if is_winner:
		lbl.add_theme_color_override("font_color", tb.EMERALD)
	elif is_loser:
		lbl.add_theme_color_override("font_color", tb.MUTED)
	elif bool(slot.get("is_cpu", false)):
		lbl.add_theme_color_override("font_color", Color("94a3b8"))
	else:
		lbl.add_theme_color_override("font_color", Color.WHITE)
	hb.add_child(lbl)
	return hb


static func show_champion_overlay(tb: Control) -> void:
	if TournamentLan.is_lan_active():
		TournamentLan.set_watch_mode("")
	var champ: Variant = GameState.tournament_state.get("champion")
	var runner: Variant = GameState.tournament_state.get("runner_up")
	if not (champ is Dictionary):
		return
	var cid := str(champ.get("char_id", "c1"))
	var cdata := Roster.by_id(cid)
	tb._champ_name_lbl.text = str(champ.get("name", "CAMPEÓN")).to_upper()
	tb._champ_name_lbl.add_theme_color_override("font_color", cdata.accent)
	tb._champ_char_lbl.text = "Luchador: %s" % cdata.display_name
	if runner is Dictionary:
		var rc := Roster.by_id(str(runner.get("char_id", "c2")))
		tb._runner_up_lbl.text = "2.º Puesto (Subcampeón): %s (%s)" % [str(runner.get("name", "Subcampeón")), rc.display_name]
	else:
		tb._runner_up_lbl.text = ""
	var bsize := int(GameState.tournament_state.get("bracket_size", 4))
	var humans := int(GameState.tournament_state.get("human_count", 1))
	var no_ai := bool(GameState.tournament_state.get("no_ai", false))
	tb._champ_meta_lbl.text = (
		"Torneo Solo Humanos (%d participantes)\nRegistrado en el Salón de la Fama." % humans
		if no_ai else
		"Torneo de %d participantes (%d humanos)\nRegistrado en el Salón de la Fama." % [bsize, humans]
	)

	tb._champ_overlay.visible = true
	if TournamentLan.is_client():
		tb._btn_new_tournament.visible = false
		tb._btn_new_tournament.disabled = true
		tb._btn_main_menu.focus_neighbor_left = tb._btn_main_menu.get_path_to(tb._btn_main_menu)
		tb._btn_main_menu.focus_neighbor_right = tb._btn_main_menu.get_path_to(tb._btn_main_menu)
		tb._btn_main_menu.grab_focus()
	else:
		tb._btn_new_tournament.visible = true
		tb._btn_new_tournament.disabled = false
		tb.GF.wire_horizontal([tb._btn_new_tournament, tb._btn_main_menu])
		tb._btn_new_tournament.grab_focus()
	tb._request_champ_rig(cdata.sprite_dir)


static func open_hall(tb: Control) -> void:
	for ch in tb._hall_vbox.get_children():
		ch.queue_free()
	var items := GameState.tournament_hall_of_fame
	tb._hall_empty_lbl.visible = items.is_empty()
	for i in items.size():
		var item: Dictionary = items[i]
		var card := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.11, 0.09, 0.24, 0.94) if i > 0 else Color(0.22, 0.16, 0.08, 0.96)
		sb.border_color = tb.GOLD if i == 0 else Color(0.4, 0.5, 0.75, 0.78)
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
		rank.add_theme_color_override("font_color", tb.GOLD if i == 0 else tb.CYAN)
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

		tb._hall_vbox.add_child(card)

	tb._hall_overlay.visible = true
	tb._btn_close_hall.focus_mode = Control.FOCUS_ALL
	tb._btn_close_hall.focus_neighbor_left = tb._btn_close_hall.get_path_to(tb._btn_close_hall)
	tb._btn_close_hall.focus_neighbor_right = tb._btn_close_hall.get_path_to(tb._btn_close_hall)
	tb._btn_close_hall.focus_neighbor_top = tb._btn_close_hall.get_path_to(tb._btn_close_hall)
	tb._btn_close_hall.focus_neighbor_bottom = tb._btn_close_hall.get_path_to(tb._btn_close_hall)
	tb._btn_close_hall.grab_focus()
