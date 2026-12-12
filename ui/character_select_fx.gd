extends RefCounted
## Submódulo de estilos, dibujo FX del canvas y entrada animada para CharacterSelect.


static func build_cached_styles(cs: Control) -> void:
	var make_flat := func(bg: Color, border: Color, bw: int = 2, bb: int = 3, r: int = 10) -> StyleBoxFlat:
		var s := StyleBoxFlat.new()
		s.bg_color = bg
		s.border_color = border
		s.set_border_width_all(bw)
		s.border_width_bottom = bb
		s.set_corner_radius_all(r)
		return s

	var pill_tex: Texture2D = null
	if ResourceLoader.exists("res://assets/ui/btn_pill_blue.png"):
		pill_tex = load("res://assets/ui/btn_pill_blue.png") as Texture2D
		var make_pill := func(tint: Color) -> StyleBoxTexture:
			var st := StyleBoxTexture.new()
			st.texture = pill_tex
			st.modulate_color = tint
			st.texture_margin_left = 26.0
			st.texture_margin_right = 26.0
			st.texture_margin_top = 14.0
			st.texture_margin_bottom = 14.0
			st.content_margin_left = 14.0
			st.content_margin_right = 14.0
			st.content_margin_top = 5.0
			st.content_margin_bottom = 5.0
			return st
		cs._btn_styles["normal"] = make_pill.call(Color(1.0, 1.0, 1.0, 1.0))
		cs._btn_styles["hover"] = make_pill.call(Color(1.16, 1.16, 1.24, 1.0))
		cs._btn_styles["focus"] = cs._btn_styles["hover"]
		cs._btn_styles["pressed"] = make_pill.call(Color(0.86, 0.88, 0.96, 1.0))
		cs._btn_styles["disabled"] = make_pill.call(Color(0.55, 0.58, 0.68, 0.65))
	else:
		cs._btn_styles["normal"] = make_flat.call(Color(0.067, 0.106, 0.216, 0.92), Color(0, 0.898, 1, 0.52), 2, 3, 10)
		cs._btn_styles["hover"] = make_flat.call(Color(0.105, 0.17, 0.33, 0.98), Color(0, 0.94, 1, 0.95), 2, 3, 10)
		cs._btn_styles["focus"] = cs._btn_styles["hover"]
		cs._btn_styles["pressed"] = make_flat.call(Color(0.04, 0.065, 0.14, 0.98), cs.GOLD, 2, 2, 10)
		cs._btn_styles["disabled"] = make_flat.call(Color(0.05, 0.06, 0.12, 0.60), Color(0.25, 0.3, 0.4, 0.4), 2, 2, 10)

	var card_tex: Texture2D = null
	if ResourceLoader.exists("res://assets/ui/card_slot_frame.png"):
		card_tex = load("res://assets/ui/card_slot_frame.png") as Texture2D

	for state_name: String in ["p1_act", "p1_idle", "p1_lock", "p2_act", "p2_idle", "p2_lock"]:
		var is_p1: bool = state_name.begins_with("p1")
		var active: bool = state_name.ends_with("act")
		var locked: bool = state_name.ends_with("lock")
		if card_tex != null:
			var tint := Color(0.72, 1.12, 0.96, 1.0) if (locked and is_p1) else (Color(1.18, 0.85, 0.62, 1.0) if locked else (Color(1.08, 1.16, 1.24, 1.0) if (active and is_p1) else (Color(1.25, 0.72, 0.78, 1.0) if active else (Color(0.84, 0.90, 0.98, 0.95) if is_p1 else Color(1.02, 0.68, 0.74, 0.95)))))
			var st := StyleBoxTexture.new()
			st.texture = card_tex
			st.modulate_color = tint
			st.texture_margin_left = 18.0
			st.texture_margin_right = 18.0
			st.texture_margin_top = 18.0
			st.texture_margin_bottom = 18.0
			st.expand_margin_left = 18.0
			st.expand_margin_right = 18.0
			st.expand_margin_top = 14.0
			st.expand_margin_bottom = 14.0
			st.content_margin_left = 14.0
			st.content_margin_right = 14.0
			st.content_margin_top = 12.0
			st.content_margin_bottom = 12.0
			var st_h := st.duplicate() as StyleBoxTexture
			st_h.modulate_color = tint * Color(1.12, 1.12, 1.14, 1.0)
			cs._tag_styles[state_name] = {"normal": st, "hover": st_h}
		else:
			var border: Color = (cs.P1_LOCKED if is_p1 else cs.P2_LOCKED) if locked else (cs.GOLD if active else (cs.CYAN if is_p1 else cs.CRIMSON))
			var bg := (Color(0.05, 0.16, 0.16, 0.90) if is_p1 else Color(0.20, 0.10, 0.06, 0.90)) if locked else (Color(0.09, 0.14, 0.26, 0.92) if active else Color(0.05, 0.08, 0.15, 0.86))
			var st: StyleBoxFlat = make_flat.call(bg, Color(border, 0.96 if (active or locked) else 0.72), 2, 4 if (active or locked) else 3, 10)
			st.content_margin_left = 10.0
			st.content_margin_right = 10.0
			st.content_margin_top = 6.0
			st.content_margin_bottom = 6.0
			var st_h: StyleBoxFlat = st.duplicate()
			st_h.bg_color = bg.lightened(0.10)
			st_h.border_color = border
			cs._tag_styles[state_name] = {"normal": st, "hover": st_h}


static func draw_fx(cs: Control) -> void:
	var w := cs.size.x
	var h := cs.size.y
	var scan_col := Color(0, 0.9, 1, 0.022)
	for sy in range(68, int(h), 12):
		cs._fx_canvas.draw_line(Vector2(0, sy), Vector2(w, sy), scan_col, 1.0)

	var p1_locked := bool(cs._is_p1_locked())
	var p2_locked := bool(cs._is_p2_locked())
	var p1_col: Color = cs.P1_LOCKED if p1_locked else cs._p1_accent
	var p2_col: Color = cs.P2_LOCKED if p2_locked else cs._p2_accent
	draw_hero_backdrop(cs, Vector2(176.0, 270.0), p1_col, 1.0)
	draw_hero_backdrop(cs, Vector2(1104.0, 270.0), p2_col, -1.0)

	var active_owner := int(cs._active_slot_owner)
	var show_p1_cursor := (not p1_locked) and (not GameState.vs_cpu or active_owner == 1 or p2_locked)
	var show_p2_cursor := (not p2_locked) and (not GameState.vs_cpu or p1_locked or active_owner == 2)

	draw_pedestal_halo(cs, Vector2(176.0, 404.0), p1_col, show_p1_cursor)
	draw_pedestal_halo(cs, Vector2(1104.0, 404.0), p2_col, show_p2_cursor)

	var fx_time := float(cs._fx_time)
	var nav_zone := int(cs._nav_zone)
	var focus_sb: StyleBoxFlat = cs._focus_sb
	if nav_zone == cs.NavZone.HEX:
		var scroll_y := float(cs._hex_scroll.scroll_vertical) if cs._hex_scroll != null else 0.0
		if show_p1_cursor:
			if bool(cs._p1_on_random) and cs._center_hex_btn != null:
				focus_sb.set_corner_radius_all(12)
				focus_sb.border_color = cs.GOLD
				focus_sb.bg_color = Color(1.0, 0.82, 0.20, 0.14)
				cs._fx_canvas.draw_style_box(focus_sb, cs._center_hex_btn.get_global_rect().grow(4.0))
			elif not cs._hex_positions.is_empty():
				var c1 := int(cs._get_player_cursor(1))
				var pos1: Vector2 = (cs._hex_positions[c1] if c1 < cs._hex_positions.size() else cs._hex_positions[0]) - Vector2(0.0, scroll_y)
				if pos1.y >= 16.0 and pos1.y <= cs.HEX_SCROLL_H - 16.0:
					draw_hex_glow(cs, cs._hex_roster.position + pos1, cs.CYAN)
		if show_p2_cursor:
			if bool(cs._p2_on_random) and cs._center_hex_btn != null:
				focus_sb.set_corner_radius_all(12)
				focus_sb.border_color = cs.GOLD
				focus_sb.bg_color = Color(1.0, 0.82, 0.20, 0.14)
				cs._fx_canvas.draw_style_box(focus_sb, cs._center_hex_btn.get_global_rect().grow(4.0))
			elif not cs._hex_positions.is_empty():
				var c2 := int(cs._get_player_cursor(2))
				var pos2: Vector2 = (cs._hex_positions[c2] if c2 < cs._hex_positions.size() else cs._hex_positions[0]) - Vector2(0.0, scroll_y)
				if pos2.y >= 16.0 and pos2.y <= cs.HEX_SCROLL_H - 16.0:
					draw_hex_glow(cs, cs._hex_roster.position + pos2, cs.CRIMSON)
	elif nav_zone == cs.NavZone.TAG_SLOTS and int(cs._tag_slot_cursor) >= 0 and int(cs._tag_slot_cursor) < cs._slot_btns.size():
		var pulse := 0.5 + 0.5 * sin(fx_time * 5.2)
		focus_sb.set_corner_radius_all(12)
		focus_sb.border_color = Color(1.0, 0.88, 0.42, 0.72 + 0.28 * pulse)
		focus_sb.bg_color = Color(0.0, 0.90, 1.0, 0.08 + 0.08 * pulse)
		cs._fx_canvas.draw_style_box(focus_sb, cs._slot_btns[int(cs._tag_slot_cursor)].get_global_rect().grow(4.0))
	elif nav_zone == cs.NavZone.FIGHT_BTN:
		var pulse := 0.5 + 0.5 * sin(fx_time * 5.6)
		focus_sb.set_corner_radius_all(34)
		focus_sb.border_color = Color(1.0, 0.92, 0.48, 0.75 + 0.25 * pulse)
		focus_sb.bg_color = Color(1.0, 0.82, 0.20, 0.10 + 0.09 * pulse)
		cs._fx_canvas.draw_style_box(focus_sb, cs._btn_confirmar.get_global_rect().grow(5.0))


static func draw_hex_glow(cs: Control, center: Vector2, col: Color) -> void:
	var pulse := 0.5 + 0.5 * sin(float(cs._fx_time) * 5.2)
	for pass_i in 2:
		var r_v := (37.0 + float(pass_i) * 3.5) + pulse * 1.8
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
		cs._fx_canvas.draw_polyline(pts, Color(col.lerp(cs.GOLD, 0.35), a), 3.0 if pass_i == 0 else 5.0)


static func draw_hero_backdrop(cs: Control, center: Vector2, accent: Color, dir_sign: float) -> void:
	for i in 3:
		var r := 155.0 - float(i) * 32.0
		cs._fx_canvas.draw_circle(center, r, Color(accent, 0.055 + float(i) * 0.025))
	var dx := 70.0 * dir_sign
	var beam1 := PackedVector2Array([
		Vector2(center.x - 165.0, 68.0),
		Vector2(center.x - 45.0, 68.0),
		Vector2(center.x + 115.0 + dx, 540.0),
		Vector2(center.x - 15.0 + dx, 540.0),
	])
	cs._fx_canvas.draw_colored_polygon(beam1, Color(accent, 0.07))


static func draw_chain(cs: Control, from_pt: Vector2, to_pt: Vector2) -> void:
	var links := 5
	for i in links:
		var t0 := float(i) / float(links)
		var t1 := float(i + 1) / float(links)
		var p0 := from_pt.lerp(to_pt, t0)
		var p1 := from_pt.lerp(to_pt, t1)
		cs._fx_canvas.draw_line(p0, p1, Color(0.28, 0.30, 0.36, 0.95), 7.0)
		cs._fx_canvas.draw_line(p0, p1, Color(0.68, 0.72, 0.80, 0.85), 2.5)
		cs._fx_canvas.draw_circle(p0.lerp(p1, 0.5), 4.0, Color(0.12, 0.14, 0.20, 0.95))


static func draw_crest_medallion(cs: Control, center: Vector2) -> void:
	var fx_time := float(cs._fx_time)
	var pulse := 0.85 + sin(fx_time * 2.2) * 0.15
	cs._fx_canvas.draw_set_transform(center, 0.0, Vector2(1.0, 0.34))
	cs._fx_canvas.draw_circle(Vector2.ZERO, 218.0, Color(0.05, 0.07, 0.14, 0.78))
	cs._fx_canvas.draw_circle(Vector2.ZERO, 196.0, Color(cs.GOLD, 0.09 * pulse))
	cs._fx_canvas.draw_arc(Vector2.ZERO, 218.0, 0.0, TAU, 56, Color(cs.GOLD, 0.55 * pulse), 3.0)
	cs._fx_canvas.draw_arc(Vector2.ZERO, 200.0, fx_time * 0.35, fx_time * 0.35 + PI * 1.4, 40, Color(cs.CYAN, 0.42), 2.0)
	cs._fx_canvas.draw_arc(Vector2.ZERO, 178.0, -fx_time * 0.4, -fx_time * 0.4 + PI * 1.2, 36, Color(cs.CRIMSON, 0.35), 2.0)
	cs._fx_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func draw_nameplate_slash(cs: Control, center: Vector2, accent: Color, skew_sign: float) -> void:
	var skew := 18.0 * skew_sign
	var poly := PackedVector2Array([
		center + Vector2(-162.0 + skew, -24.0),
		center + Vector2(162.0 + skew, -24.0),
		center + Vector2(162.0 - skew, 24.0),
		center + Vector2(-162.0 - skew, 24.0),
	])
	cs._fx_canvas.draw_colored_polygon(poly, Color(0.025, 0.035, 0.08, 0.92))
	var loop := poly.duplicate()
	loop.append(poly[0])
	cs._fx_canvas.draw_polyline(loop, Color(accent, 0.92), 2.5)
	cs._fx_canvas.draw_line(
		center + Vector2(-156.0 - skew * 0.7, 20.0),
		center + Vector2(156.0 - skew * 0.7, 20.0),
		Color(cs.GOLD, 0.55),
		1.5
	)


static func draw_pedestal_halo(cs: Control, center: Vector2, accent: Color, active: bool) -> void:
	var fx_time := float(cs._fx_time)
	var pulse := 0.85 + sin(fx_time * 3.0) * 0.15
	var alpha := (0.55 if active else 0.36) * pulse
	cs._fx_canvas.draw_set_transform(center, 0.0, Vector2(1.0, 0.24))
	cs._fx_canvas.draw_circle(Vector2.ZERO, 128.0, Color(accent, alpha * 0.32))
	cs._fx_canvas.draw_arc(Vector2.ZERO, 118.0, 0.0, TAU, 40, Color(accent, alpha), 3.0)
	cs._fx_canvas.draw_arc(Vector2.ZERO, 140.0, fx_time, fx_time + PI * 1.35, 32, Color(cs.GOLD if active else accent, alpha * 0.75), 2.0)
	cs._fx_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func play_intro_entrance(cs: Control) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var p1_x: float = cs._p1_panel.position.x
	var p2_x: float = cs._p2_panel.position.x
	cs._top_bar.modulate.a = 0.0
	cs._top_bar.position.y = -24.0
	cs._p1_panel.modulate.a = 0.0
	cs._p1_panel.position.x = p1_x - 44.0
	cs._p2_panel.modulate.a = 0.0
	cs._p2_panel.position.x = p2_x + 44.0
	cs._hex_roster.pivot_offset = cs._hex_roster.size * 0.5
	cs._hex_roster.modulate.a = 0.0
	cs._hex_roster.scale = Vector2(0.92, 0.92)

	var tw: Tween = cs.create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(cs._top_bar, "modulate:a", 1.0, 0.24)
	tw.tween_property(cs._top_bar, "position:y", 0.0, 0.24)
	tw.tween_property(cs._p1_panel, "modulate:a", 1.0, 0.28)
	tw.tween_property(cs._p1_panel, "position:x", p1_x, 0.28)
	tw.tween_property(cs._p2_panel, "modulate:a", 1.0, 0.28)
	tw.tween_property(cs._p2_panel, "position:x", p2_x, 0.28)
	tw.tween_property(cs._hex_roster, "modulate:a", 1.0, 0.30).set_delay(0.04)
	tw.tween_property(cs._hex_roster, "scale", Vector2.ONE, 0.30).set_delay(0.04)
