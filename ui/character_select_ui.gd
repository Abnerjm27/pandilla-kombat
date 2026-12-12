extends RefCounted
## Submódulo de construcción de panel hexagonal, previews de luchador, tarjetas Tag y refresco de UI para CharacterSelect.


static func populate_hex_roster(cs: Control) -> void:
	for ch in cs._hex_roster.get_children():
		ch.queue_free()
	cs._cards.clear()
	cs._card_tags.clear()
	cs._hex_materials.clear()
	cs._hex_positions.clear()
	cs._hex_row_map.clear()

	var count: int = cs._roster.size()
	var row_idx := 0
	var cursor := 0
	while cursor < count:
		var cap := 7 if (row_idx % 2 == 0) else 8
		var n_in_row := mini(cap, count - cursor)
		var row_cells: Array = []
		var y := 38.0 + float(row_idx) * 52.0
		var start_x := 256.0 - (float(n_in_row - 1) * 0.5) * 61.0
		for col in n_in_row:
			cs._hex_positions.append(Vector2(start_x + float(col) * 61.0, y))
			row_cells.append(cursor)
			cursor += 1
		cs._hex_row_map.append(row_cells)
		row_idx += 1
	cs._hex_row_map.append([-1])

	var scroll := ScrollContainer.new()
	scroll.position = Vector2.ZERO
	scroll.size = Vector2(512.0, cs.HEX_SCROLL_H)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.clip_contents = true
	cs._hex_roster.add_child(scroll)
	cs._hex_scroll = scroll

	var last_y := (38.0 + float(maxi(0, row_idx - 1)) * 52.0) if row_idx > 0 else 38.0
	var content := Control.new()
	content.custom_minimum_size = Vector2(500.0, maxf(cs.HEX_SCROLL_H, last_y + 42.0))
	content.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(content)
	cs._hex_content = content

	for i in count:
		var hex_btn := create_hex_fighter_button(cs, cs._roster[i], i, cs._hex_positions[i])
		hex_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		content.add_child(hex_btn)
		cs._cards.append(hex_btn)

	cs._center_hex_btn = create_center_emblem_hex(cs, cs.HEX_CENTER_POS)
	cs._hex_roster.add_child(cs._center_hex_btn)

	cs._roster_count.text = "PLANTEL · %d LUCHADORES" % count


static func create_hex_fighter_button(cs: Control, c: CharacterData, idx: int, center_pos: Vector2) -> Button:
	var b := Button.new()
	var sz := Vector2(cs.HEX_W, cs.HEX_H)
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
	mat.shader = cs.HEX_SHADER
	mat.set_shader_parameter("bg_color", cs.HEX_BG_IDLE)
	mat.set_shader_parameter("accent_color", c.accent)
	mat.set_shader_parameter("border_color", cs.HEX_UNSEL)
	mat.set_shader_parameter("border_width", 0.085)
	mat.set_shader_parameter("uv_zoom", 0.44)
	mat.set_shader_parameter("uv_offset", Vector2(0.28, 0.04))
	mat.set_shader_parameter("glow_strength", 0.22)
	cs._hex_materials.append(mat)

	var port_tex := SpriteRig.get_portrait_texture(c.sprite_dir)
	var tr := TextureRect.new()
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.texture = port_tex if port_tex != null else cs._empty_tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.material = mat
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tr)

	var tag := Label.new()
	tag.text = ""
	tag.position = Vector2(6.0, 7.0)
	tag.size = Vector2(cs.HEX_W - 12.0, 16.0)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 10)
	tag.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
	tag.add_theme_constant_override("outline_size", 4)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tag)
	cs._card_tags.append(tag)

	b.mouse_entered.connect(func() -> void:
		Sfx.play("ui_hover", -4.0)
		b.z_index = 4
		cs._tween_scale(b, Vector2(1.10, 1.10)))
	b.mouse_exited.connect(func() -> void:
		var active_card: bool = cs.i_selected(idx)
		b.z_index = 2 if active_card else 0
		cs._tween_scale(b, Vector2(1.06, 1.06) if active_card else Vector2.ONE))
	b.button_down.connect(func() -> void: cs._tween_scale(b, Vector2(0.96, 0.96), 0.07))
	b.button_up.connect(func() -> void:
		cs._tween_scale(b, Vector2(1.10, 1.10) if b.is_hovered() else Vector2.ONE))
	b.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		cs._pick(idx))
	b.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
			Sfx.play("ui_click")
			cs._pick_for_player(2, idx))
	return b


static func create_center_emblem_hex(cs: Control, center_pos: Vector2) -> Button:
	var b := Button.new()
	var sz := Vector2(156.0, 32.0)
	b.position = center_pos - sz * 0.5
	b.size = sz
	b.custom_minimum_size = sz
	b.pivot_offset = sz * 0.5
	b.focus_mode = Control.FOCUS_NONE
	ArcadeButtonStyle.apply(b, "gold", -1, true)

	var hb := HBoxContainer.new()
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(hb)

	var lbl_vs := Label.new()
	lbl_vs.text = "⚔ VS ·"
	lbl_vs.add_theme_font_size_override("font_size", 12)
	lbl_vs.add_theme_color_override("font_color", cs.GOLD)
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
		cs._tween_scale(b, Vector2(1.08, 1.08)))
	b.mouse_exited.connect(func() -> void:
		cs._tween_scale(b, Vector2.ONE))
	b.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		cs._randomize_selection())
	return b


static func build_stat_bars(container: HBoxContainer, accent: Color) -> Dictionary:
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


static func build_tag_slot_buttons(cs: Control) -> void:
	for ch in cs._tag_deck.get_children():
		ch.queue_free()
	cs._slot_btns.clear()
	cs._slot_thumbs.clear()
	cs._slot_names.clear()
	cs._slot_roles.clear()

	cs._vs_badge.visible = false
	cs._tag_deck.visible = true
	cs._btn_confirmar.offset_left = 192.0
	cs._btn_confirmar.offset_right = 364.0
	cs._btn_confirmar.offset_top = 96.0
	cs._btn_confirmar.offset_bottom = 166.0
	cs._btn_confirmar.pivot_offset = Vector2(86.0, 35.0)

	var specs: Array = []
	var card_size := Vector2(134.0, 90.0)
	if GameState.tag_mode:
		cs._tag_deck.columns = 4
		cs._tag_deck.offset_left = 2.0
		cs._tag_deck.offset_right = 554.0
		cs._tag_deck.offset_top = -2.0
		cs._tag_deck.offset_bottom = 88.0
		cs._tag_deck.add_theme_constant_override("h_separation", 4)
		cs._tag_deck.add_theme_constant_override("v_separation", 4)
		card_size = Vector2(132.0, 90.0)
		var p2_prefix := "CPU" if GameState.vs_cpu else "J2"
		specs = [
			[1, 0, "J1 · 1° TITULAR"],
			[2, 0, "%s · 1° TITULAR" % p2_prefix],
			[1, 1, "J1 · 2° RELEVO"],
			[2, 1, "%s · 2° RELEVO" % p2_prefix],
		]
	else:
		cs._tag_deck.columns = 2
		cs._tag_deck.offset_left = 82.0
		cs._tag_deck.offset_right = 474.0
		cs._tag_deck.offset_top = -2.0
		cs._tag_deck.offset_bottom = 90.0
		cs._tag_deck.add_theme_constant_override("h_separation", 16)
		card_size = Vector2(188.0, 92.0)
		specs = [
			[1, 0, "J1 · TU LUCHADOR" if GameState.vs_cpu else "J1 · JUGADOR 1"],
			[2, 0, "CPU · RIVAL" if GameState.vs_cpu else "J2 · RIVAL"],
		]

	for si in specs.size():
		var sp: Array = specs[si]
		var owner_p: int = sp[0]
		var target_st: int = sp[1]
		var role_txt: String = sp[2]
		var b := Button.new()
		b.custom_minimum_size = card_size
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_contents = true
		b.pivot_offset = card_size * 0.5
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.mouse_entered.connect(func() -> void:
			Sfx.play("ui_hover", -4.0)
			cs._tween_scale(b, Vector2(1.05, 1.05)))
		b.mouse_exited.connect(func() -> void:
			cs._tween_scale(b, Vector2.ONE))
		b.button_down.connect(func() -> void: cs._tween_scale(b, Vector2(0.95, 0.95), 0.08))
		b.button_up.connect(func() -> void:
			cs._tween_scale(b, Vector2(1.05, 1.05) if b.is_hovered() else Vector2.ONE))
		b.pressed.connect(func() -> void:
			Sfx.play("ui_click")
			cs._tag_slot_cursor = si
			cs._edit_tag_slot(owner_p, target_st))

		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.offset_left = 8
		vb.offset_right = -8
		vb.offset_top = 8
		vb.offset_bottom = -8
		vb.add_theme_constant_override("separation", 4)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(vb)

		var role_lbl := Label.new()
		role_lbl.text = role_txt
		role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		role_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		role_lbl.clip_text = true
		role_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		role_lbl.add_theme_font_size_override("font_size", 10)
		role_lbl.add_theme_color_override("font_color", cs.CYAN if owner_p == 1 else cs.CRIMSON)
		role_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(row)

		var tr := TextureRect.new()
		tr.custom_minimum_size = Vector2(46, 46) if not GameState.tag_mode else Vector2(40, 40)
		tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(tr)

		var nm := Label.new()
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.max_lines_visible = 2
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nm.add_theme_font_size_override("font_size", 12)
		nm.add_theme_color_override("font_color", Color.WHITE)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if GameState.tag_mode:
			nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			vb.add_child(role_lbl)
			vb.move_child(role_lbl, 0)
			row.add_child(nm)
		else:
			tr.custom_minimum_size = Vector2(56, 56)
			row.add_theme_constant_override("separation", 12)
			var txt := VBoxContainer.new()
			txt.add_theme_constant_override("separation", 2)
			txt.alignment = BoxContainer.ALIGNMENT_CENTER
			txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
			role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			txt.add_child(role_lbl)
			txt.add_child(nm)
			row.add_child(txt)

		cs._tag_deck.add_child(b)
		b.set_meta("owner_p", owner_p)
		b.set_meta("target_st", target_st)
		cs._slot_btns.append(b)
		cs._slot_thumbs.append(tr)
		cs._slot_names.append(nm)
		cs._slot_roles.append(role_lbl)


static func attach_animated_rig(cs: Control, player: int, frames: SpriteFrames) -> void:
	var is_p1 := (player == 1)
	var slot: Node2D = cs._p1_slot if is_p1 else cs._p2_slot
	var portrait: Sprite2D = cs._p1_portrait if is_p1 else cs._p2_portrait
	var rig: SpriteRig = cs._p1_rig if is_p1 else cs._p2_rig
	if rig == null:
		rig = SpriteRig.new()
		rig.offset = Vector2(0, -232)
		rig.scale = Vector2(0.54, 0.54)
		slot.scale = Vector2(1.05, 1.05)
		slot.add_child(rig)
		if is_p1:
			cs._p1_rig = rig
		else:
			cs._p2_rig = rig
	if portrait != null:
		portrait.visible = false
	rig.sprite_frames = frames
	rig.flip_h = not is_p1
	rig.visible = true
	rig.frame = 0
	rig.play("idle")
	if not is_p1:
		rig.modulate = Fighter.ALT_PALETTE_MOD if (int(cs._p1_idx) == int(cs._p2_idx)) else Color.WHITE


static func show_preview(cs: Control, player: int, c: CharacterData, animate: bool = true) -> void:
	var is_p1 := (player == 1)
	var slot: Node2D = cs._p1_slot if is_p1 else cs._p2_slot
	var name_lbl: Label = cs._p1_name if is_p1 else cs._p2_name
	var domain_lbl: Label = cs._p1_domain if is_p1 else cs._p2_domain
	var meta_lbl: Label = cs._p1_meta if is_p1 else cs._p2_meta
	var placeholder: Panel = cs._p1_placeholder if is_p1 else cs._p2_placeholder
	var rig: SpriteRig = cs._p1_rig if is_p1 else cs._p2_rig
	var portrait: Sprite2D = cs._p1_portrait if is_p1 else cs._p2_portrait
	var preview_dir := str(cs._get_preview_sprite_dir(c))

	if is_p1:
		cs._p1_accent = c.accent
	else:
		cs._p2_accent = c.accent

	if SpriteRig.has_preview_cache(preview_dir):
		var frames := SpriteRig.get_preview_frames(preview_dir)
		if frames != null:
			attach_animated_rig(cs, player, frames)
			if is_p1:
				cs._p1_preview_dir = ""
			else:
				cs._p2_preview_dir = ""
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
					cs._p1_portrait = portrait
				else:
					cs._p2_portrait = portrait
			portrait.texture = port_tex
			portrait.flip_h = not is_p1
			portrait.visible = true
			placeholder.visible = false
			if is_p1:
				cs._p1_preview_dir = preview_dir
			else:
				cs._p2_preview_dir = preview_dir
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
		var tw: Tween = slot.create_tween().set_parallel(true)
		tw.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		tw.tween_property(slot, "position:x", 166.0, 0.18)
		tw.tween_property(slot, "modulate:a", 1.0, 0.18)

	var upper_name := c.display_name.to_upper()
	name_lbl.text = upper_name
	var nlen := upper_name.length()
	var fsz := 32 if nlen <= 8 else (26 if nlen <= 11 else (21 if nlen <= 14 else 18))
	name_lbl.add_theme_font_size_override("font_size", fsz)
	name_lbl.add_theme_color_override("font_color", Color.WHITE)
	domain_lbl.text = "DOMINIO · %s" % c.domain.get("name", "—").to_upper()
	if GameState.tag_mode:
		var tag_key := "IA" if (not is_p1 and GameState.vs_cpu) else GameState.get_action_prompt(1 if is_p1 else 2, "tag")
		meta_lbl.text = "REMATE · %s  |  RELEVO [%s]" % [c.fatality_name.to_upper(), tag_key]
	else:
		meta_lbl.text = "REMATE · %s" % c.fatality_name.to_upper()

	update_stat_bars(cs._p1_bars if is_p1 else cs._p2_bars, c, animate)


static func update_stat_bars(bars: Dictionary, c: CharacterData, animate: bool) -> void:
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
			var tw: Tween = bar.create_tween()
			tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(bar, "value", target_v, 0.22)
		else:
			bar.value = target_v


static func refresh_tag_cards(cs: Control) -> void:
	if cs._roster.is_empty() or cs._slot_btns.is_empty():
		return
	var slot_chars: Array = []
	if GameState.tag_mode:
		slot_chars = [
			cs._roster[int(cs._p1_idx)],
			cs._roster[int(cs._p2_idx)],
			cs._roster[int(cs._p1_partner_idx)],
			cs._roster[int(cs._p2_partner_idx)],
		]
	else:
		slot_chars = [
			cs._roster[int(cs._p1_idx)],
			cs._roster[int(cs._p2_idx)],
		]
	var count := mini(cs._slot_btns.size(), slot_chars.size())
	var single_turn_input := GameState.vs_cpu and not GameState.coop_mode
	for si in count:
		var sc: CharacterData = slot_chars[si]
		var sb: Button = cs._slot_btns[si]
		var owner_p: int = sb.get_meta("owner_p", 1)
		var target_st: int = sb.get_meta("target_st", 0)
		var slot_locked: bool = bool(cs._p1_locked_slots[target_st]) if owner_p == 1 else bool(cs._p2_locked_slots[target_st])
		var slot_matches_edit: bool = (int(cs._p1_edit_slot) == target_st) if owner_p == 1 else (int(cs._p2_edit_slot) == target_st)
		var is_editing_this: bool = (not slot_locked) and slot_matches_edit and ((not single_turn_input) or owner_p == int(cs._active_slot_owner))
		var focused_here: bool = (int(cs._nav_zone) == int(cs.NavZone.TAG_SLOTS) and int(cs._tag_slot_cursor) == si)
		if si < cs._slot_roles.size():
			if GameState.tag_mode:
				if owner_p == 1:
					cs._slot_roles[si].text = "J1 · 1° TITULAR" if target_st == 0 else "J1 · 2° RELEVO"
				else:
					var p2_prefix := "CPU" if GameState.vs_cpu else "J2"
					cs._slot_roles[si].text = "%s · %s" % [p2_prefix, "1° TITULAR" if target_st == 0 else "2° RELEVO"]
			else:
				if owner_p == 1:
					cs._slot_roles[si].text = "J1 · TU LUCHADOR" if GameState.vs_cpu else "J1 · JUGADOR 1"
				else:
					cs._slot_roles[si].text = "CPU · RIVAL" if GameState.vs_cpu else "J2 · RIVAL"
		cs._slot_names[si].text = ("✓ " + sc.display_name.to_upper()) if slot_locked else sc.display_name.to_upper()
		var _nlen: int = cs._slot_names[si].text.length()
		var _lim: int = 9 if GameState.tag_mode else 11
		cs._slot_names[si].add_theme_font_size_override("font_size", 12 if _nlen <= _lim else 10)
		var ptex := SpriteRig.get_portrait_texture(sc.sprite_dir)
		if ptex != null:
			cs._slot_thumbs[si].texture = ptex
		var st_key := ("p1_" if owner_p == 1 else "p2_") + ("act" if (focused_here or is_editing_this) else ("lock" if slot_locked else "idle"))
		var pair: Dictionary = cs._tag_styles[st_key]
		sb.add_theme_stylebox_override("normal", pair["normal"])
		sb.add_theme_stylebox_override("hover", pair["hover"])
		sb.add_theme_stylebox_override("pressed", pair["normal"])
		if not sb.is_hovered():
			cs._tween_scale(sb, Vector2(1.05, 1.05) if focused_here else Vector2.ONE, 0.10)


static func refresh_hex_cards(cs: Control, p2_word: String) -> void:
	for i in cs._cards.size():
		var card: Button = cs._cards[i]
		var tag: Label = cs._card_tags[i]
		var mat: ShaderMaterial = cs._hex_materials[i]

		if GameState.tag_mode:
			var labels: Array[String] = []
			var p1_lock_here := false
			var p2_lock_here := false
			var p1_here := false
			var p2_here := false
			if i == int(cs._p1_idx):
				p1_here = true
				if bool(cs._p1_locked_slots[0]):
					p1_lock_here = true
					labels.append("✓J1-1°")
				else:
					labels.append("J1-1°")
			if i == int(cs._p1_partner_idx) and (bool(cs._p1_locked_slots[1]) or int(cs._p1_edit_slot) == 1 or bool(cs._p1_locked_slots[0])):
				p1_here = true
				if bool(cs._p1_locked_slots[1]):
					p1_lock_here = true
					labels.append("✓J1-2°")
				else:
					labels.append("J1-2°")
			if i == int(cs._p2_idx):
				p2_here = true
				if bool(cs._p2_locked_slots[0]):
					p2_lock_here = true
					labels.append("✓J2-1°")
				else:
					labels.append("J2-1°")
			if i == int(cs._p2_partner_idx) and (bool(cs._p2_locked_slots[1]) or int(cs._p2_edit_slot) == 1 or bool(cs._p2_locked_slots[0])):
				p2_here = true
				if bool(cs._p2_locked_slots[1]):
					p2_lock_here = true
					labels.append("✓J2-2°")
				else:
					labels.append("J2-2°")
			if not labels.is_empty():
				tag.text = " ".join(labels)
				var col: Color = cs.HEX_UNSEL
				var bg: Color = cs.HEX_BG_IDLE
				var glow := 0.42
				if p1_lock_here and p2_lock_here:
					col = cs.BOTH_LOCKED
					bg = Color(0.18, 0.14, 0.04, 0.96)
					glow = 0.56
				elif p1_lock_here:
					col = cs.P1_LOCKED
					bg = Color(0.03, 0.14, 0.10, 0.96)
					glow = 0.52
				elif p2_lock_here:
					col = cs.P2_LOCKED
					bg = Color(0.17, 0.08, 0.03, 0.96)
					glow = 0.52
				elif p1_here and p2_here:
					col = cs.GOLD
					bg = Color(0.14, 0.11, 0.04, 0.96)
				elif p1_here:
					col = cs.CYAN
					bg = Color(0.04, 0.10, 0.18, 0.96)
				else:
					col = cs.CRIMSON
					bg = Color(0.15, 0.04, 0.10, 0.96)
				tag.add_theme_color_override("font_color", col)
				mat.set_shader_parameter("border_color", col)
				mat.set_shader_parameter("bg_color", bg)
				mat.set_shader_parameter("glow_strength", glow)
				card.z_index = 2
				if not card.is_hovered():
					cs._tween_scale(card, Vector2(1.06, 1.06), 0.12)
			else:
				tag.text = ""
				mat.set_shader_parameter("border_color", cs.HEX_UNSEL)
				mat.set_shader_parameter("bg_color", cs.HEX_BG_IDLE)
				mat.set_shader_parameter("glow_strength", 0.20)
				card.z_index = 0
				if not card.is_hovered():
					cs._tween_scale(card, Vector2.ONE, 0.12)
			continue

		var is_p1: bool = (i == int(cs._p1_idx))
		var is_p2: bool = (i == int(cs._p2_idx))
		var p1_lock: bool = is_p1 and bool(cs._is_p1_locked())
		var p2_lock: bool = is_p2 and bool(cs._is_p2_locked())
		if is_p1 and is_p2:
			var col: Color = cs.BOTH_LOCKED if (p1_lock or p2_lock) else cs.GOLD
			tag.text = ("✓ " if (p1_lock and p2_lock) else "") + "J1 · %s" % p2_word
			tag.add_theme_color_override("font_color", col)
			mat.set_shader_parameter("border_color", col)
			mat.set_shader_parameter("bg_color", Color(0.16, 0.12, 0.04, 0.96))
			mat.set_shader_parameter("glow_strength", 0.54 if (p1_lock or p2_lock) else 0.45)
			card.z_index = 2
			if not card.is_hovered():
				cs._tween_scale(card, Vector2(1.06, 1.06), 0.12)
		elif is_p1:
			var col: Color = cs.P1_LOCKED if p1_lock else cs.CYAN
			tag.text = "✓ J1" if p1_lock else "J1"
			tag.add_theme_color_override("font_color", col)
			mat.set_shader_parameter("border_color", col)
			mat.set_shader_parameter("bg_color", Color(0.03, 0.14, 0.10, 0.96) if p1_lock else Color(0.04, 0.10, 0.18, 0.96))
			mat.set_shader_parameter("glow_strength", 0.54 if p1_lock else 0.40)
			card.z_index = 2
			if not card.is_hovered():
				cs._tween_scale(card, Vector2(1.06, 1.06), 0.12)
		elif is_p2:
			var col: Color = cs.P2_LOCKED if p2_lock else cs.CRIMSON
			tag.text = ("✓ " if p2_lock else "") + p2_word
			tag.add_theme_color_override("font_color", col)
			mat.set_shader_parameter("border_color", col)
			mat.set_shader_parameter("bg_color", Color(0.17, 0.08, 0.03, 0.96) if p2_lock else Color(0.15, 0.04, 0.10, 0.96))
			mat.set_shader_parameter("glow_strength", 0.54 if p2_lock else 0.40)
			card.z_index = 2
			if not card.is_hovered():
				cs._tween_scale(card, Vector2(1.06, 1.06), 0.12)
		else:
			tag.text = ""
			mat.set_shader_parameter("border_color", cs.HEX_UNSEL)
			mat.set_shader_parameter("bg_color", cs.HEX_BG_IDLE)
			mat.set_shader_parameter("glow_strength", 0.20)
			card.z_index = 0
			if not card.is_hovered():
				cs._tween_scale(card, Vector2.ONE, 0.12)


static func refresh_input_hints(cs: Control, s1: String, s2: String) -> void:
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
		sub = "📱 Toca J1 o CPU abajo para elegir a quién cambiar · 2P en móvil requiere 2 mandos"
		bot = "📱 Toca cuadro J1/CPU y luego un luchador · Toca ¡A Pelear! para iniciar"
	else:
		if GameState.vs_cpu:
			sub = "⌨ Teclado: WASD + [F]/[Espacio] Fijar · Clic · [R] Azar · [Enter] Pelear"
			bot = "⌨ J1: WASD + [F] Fijar (↓ ¡A Pelear!) · [Esc] Volver · [R] Azar · [Enter] Pelear"
		else:
			sub = "⌨ J1: WASD + [F]  |  ⌨ J2: Flechas + [K]  |  Clic Izq/Der · [Enter] Pelear"
			bot = "⌨ J1: WASD + [F]  |  ⌨ J2: Flechas + [K]  |  [R] Azar · [Esc] Volver · [Enter] Pelear"
	if cs._subtitle != null:
		cs._subtitle.text = sub
	if cs._hint_label != null:
		cs._hint_label.text = bot
	if s1.is_empty() and s2.is_empty():
		pass
