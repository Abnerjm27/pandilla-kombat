extends RefCounted
## Submódulo de selección de escenario (overlay, ruleta aleatoria, precarga y zoom) para CharacterSelect.

const CENTER_FRAME_TEX := preload("res://assets/ui/setup_center_frame.png")


static func open_stage_select(cs: Control) -> void:
	if cs._stage_overlay == null:
		build_stage_overlay(cs)
	cs._stage_animating = false
	if cs._stage_panel != null:
		cs._stage_panel.modulate = Color.WHITE
	if is_instance_valid(cs._stage_zoom_card):
		cs._stage_zoom_card.queue_free()
		cs._stage_zoom_card = null
	cs._stage_timer = 15.0
	cs._stage_idx = 0
	for i in GameState.VERSUS_STAGES.size():
		if str(GameState.VERSUS_STAGES[i].get("layers", "")) == GameState.selected_stage_layers and not GameState.selected_stage_layers.is_empty():
			cs._stage_idx = i
			break
	cs._stage_overlay.visible = true
	refresh_stage_overlay(cs)
	var fo: Control = cs.get_viewport().gui_get_focus_owner()
	if fo != null:
		fo.release_focus()


static func close_stage_select(cs: Control) -> void:
	if bool(cs._stage_animating):
		return
	if cs._stage_overlay != null:
		cs._stage_overlay.visible = false
	cs._refresh()


static func start_battle_background_preload(layers_dir: String) -> void:
	ResourceLoader.load_threaded_request("res://scenes/match.tscn")
	var ids: Array[String] = [GameState.p1_id, GameState.p2_id]
	if GameState.tag_mode:
		ids.append(GameState.p1_partner_id)
		ids.append(GameState.p2_partner_id)
	var seen_dirs: Dictionary = {}
	for id: String in ids:
		var cd: CharacterData = Roster.by_id(id)
		if cd != null and not cd.sprite_dir.is_empty():
			for dir: String in [cd.sprite_dir, cd.sprite_dir + "_domain"]:
				if not seen_dirs.has(dir):
					seen_dirs[dir] = true
					SpriteRig.request_threaded_dir(dir)
	if not layers_dir.is_empty():
		for base_name: String in ["sky", "mid", "floor", "fg"]:
			for ext: String in [".jpg", ".png"]:
				var lp: String = "%s/%s%s" % [layers_dir, base_name, ext]
				if ResourceLoader.exists(lp):
					ResourceLoader.load_threaded_request(lp)


static func launch_selected_stage(cs: Control) -> void:
	if SceneTransition._busy or bool(cs._stage_animating):
		return
	cs._stage_animating = true
	var total_stages: int = GameState.VERSUS_STAGES.size()
	if total_stages <= 1:
		cs._stage_animating = false
		if cs._stage_overlay != null:
			cs._stage_overlay.visible = false
		SceneTransition.change_scene("res://scenes/match.tscn")
		return

	var is_random: bool = (int(cs._stage_idx) == 0)
	var win_idx: int = randi_range(1, total_stages - 1) if is_random else clampi(int(cs._stage_idx), 1, total_stages - 1)
	var st_win: Dictionary = GameState.VERSUS_STAGES[win_idx]
	GameState.selected_stage_layers = str(st_win.get("layers", ""))

	if DisplayServer.get_name() == "headless":
		start_battle_background_preload(GameState.selected_stage_layers)
		cs._stage_idx = win_idx
		cs._stage_animating = false
		if cs._stage_overlay != null:
			cs._stage_overlay.visible = false
		SceneTransition.change_scene("res://scenes/match.tscn")
		return

	if is_random:
		var steps: int = 14
		var cur_step_idx: int = randi_range(1, total_stages - 1)
		for s in steps:
			if not is_instance_valid(cs) or cs._stage_overlay == null or not cs._stage_overlay.visible:
				cs._stage_animating = false
				return
			if s == steps - 1:
				cur_step_idx = win_idx
			else:
				var next_cand: int = 1 + ((cur_step_idx - 1 + randi_range(1, 3)) % (total_stages - 1))
				if next_cand == cur_step_idx or (s == steps - 2 and next_cand == win_idx):
					next_cand = 1 + (cur_step_idx % (total_stages - 1))
				cur_step_idx = next_cand
			cs._stage_idx = cur_step_idx
			refresh_stage_overlay(cs)
			var s_idx: int = int(cs._stage_idx)
			if s_idx < cs._stage_cards.size():
				var c: Button = cs._stage_cards[s_idx]
				c.pivot_offset = c.size * 0.5
				c.scale = Vector2(1.06, 1.06)
				cs._tween_scale(c, Vector2.ONE, 0.10)
			Sfx.play("ui_hover", -3.0)
			var t_frac: float = float(s) / float(maxi(1, steps - 1))
			var step_dur: float = lerpf(0.042, 0.145, t_frac * t_frac * t_frac)
			await cs.get_tree().create_timer(step_dur).timeout
		if not is_instance_valid(cs) or cs._stage_overlay == null:
			cs._stage_animating = false
			return
		await cs.get_tree().create_timer(0.16).timeout
	else:
		cs._stage_idx = win_idx
		refresh_stage_overlay(cs)

	if not is_instance_valid(cs) or cs._stage_overlay == null:
		cs._stage_animating = false
		return

	start_battle_background_preload(GameState.selected_stage_layers)
	Sfx.play("round_start")
	await play_stage_zoom_animation(cs, win_idx, st_win)
	if not is_instance_valid(cs):
		return
	if cs._stage_overlay != null:
		cs._stage_overlay.visible = false
	cs._stage_animating = false
	SceneTransition.change_scene("res://scenes/match.tscn")


static func play_stage_zoom_animation(cs: Control, win_idx: int, st_win: Dictionary) -> void:
	if cs._stage_overlay == null:
		return
	if is_instance_valid(cs._stage_zoom_card):
		cs._stage_zoom_card.queue_free()
		cs._stage_zoom_card = null

	var start_rect := Rect2(Vector2(440.0, 280.0), Vector2(400.0, 160.0))
	if win_idx >= 0 and win_idx < cs._stage_cards.size():
		var win_card: Button = cs._stage_cards[win_idx]
		start_rect = Rect2(win_card.global_position - cs._stage_overlay.global_position, win_card.size)

	var acc := Color(str(st_win.get("accent", "#ffd166")))
	var zc := PanelContainer.new()
	zc.position = start_rect.position
	zc.size = start_rect.size
	zc.clip_contents = true
	zc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zc.z_index = 120
	var zst := StyleBoxFlat.new()
	zst.bg_color = Color(0.03, 0.02, 0.09, 1.0)
	zst.border_color = acc
	zst.set_border_width_all(4)
	zst.set_corner_radius_all(14)
	zc.add_theme_stylebox_override("panel", zst)

	var tex_rect := TextureRect.new()
	tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ppath := str(st_win.get("preview", ""))
	if not ppath.is_empty() and ResourceLoader.exists(ppath):
		tex_rect.texture = load(ppath) as Texture2D
	zc.add_child(tex_rect)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.02, 0.06, 0.28)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zc.add_child(shade)

	var lbl_box := VBoxContainer.new()
	lbl_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	lbl_box.alignment = BoxContainer.ALIGNMENT_CENTER
	lbl_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zc.add_child(lbl_box)

	var sub_lbl := Label.new()
	sub_lbl.text = "PRÓXIMO COMBATE"
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 18)
	sub_lbl.add_theme_color_override("font_color", Color("ffd166"))
	sub_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	sub_lbl.add_theme_constant_override("outline_size", 5)
	lbl_box.add_child(sub_lbl)

	var nm_lbl := Label.new()
	nm_lbl.text = str(st_win.get("name", "")).to_upper()
	nm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm_lbl.add_theme_font_size_override("font_size", 36)
	nm_lbl.add_theme_color_override("font_color", Color.WHITE)
	nm_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	nm_lbl.add_theme_constant_override("outline_size", 7)
	lbl_box.add_child(nm_lbl)

	cs._stage_overlay.add_child(zc)
	cs._stage_zoom_card = zc

	var tw: Tween = cs.create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if cs._stage_panel != null:
		tw.tween_property(cs._stage_panel, "modulate:a", 0.14, 0.42)
	tw.tween_property(zc, "position", Vector2(40.0, 24.0), 0.52)
	tw.tween_property(zc, "size", Vector2(1200.0, 672.0), 0.52)
	await tw.finished

	if not is_instance_valid(zc):
		return
	zc.pivot_offset = zc.size * 0.5
	var tw2: Tween = cs.create_tween()
	tw2.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw2.tween_property(zc, "scale", Vector2(1.04, 1.04), 0.18)
	await tw2.finished


static func build_stage_overlay(cs: Control) -> void:
	var ov := Control.new()
	ov.name = "StageSelectOverlay"
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.z_index = 100
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	cs.add_child(ov)
	cs._stage_overlay = ov

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.01, 0.06, 0.88)
	ov.add_child(bg)

	var panel := PanelContainer.new()
	panel.position = Vector2(80.0, 38.0)
	panel.size = Vector2(1120.0, 644.0)
	var pst := StyleBoxTexture.new()
	pst.texture = CENTER_FRAME_TEX
	pst.texture_margin_left = 68.0
	pst.texture_margin_top = 84.0
	pst.texture_margin_right = 68.0
	pst.texture_margin_bottom = 68.0
	pst.content_margin_left = 64.0
	pst.content_margin_right = 64.0
	pst.content_margin_top = 56.0
	pst.content_margin_bottom = 44.0
	panel.add_theme_stylebox_override("panel", pst)
	ov.add_child(panel)
	cs._stage_panel = panel

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var title := Label.new()
	title.text = "ELIGE EL ESCENARIO"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("ffd166"))
	title.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.10, 1.0))
	title.add_theme_constant_override("outline_size", 5)
	hdr.add_child(title)

	var timer_lbl := Label.new()
	timer_lbl.text = "15s"
	timer_lbl.add_theme_font_size_override("font_size", 24)
	timer_lbl.add_theme_color_override("font_color", Color("ffd166"))
	timer_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.10, 1.0))
	timer_lbl.add_theme_constant_override("outline_size", 5)
	hdr.add_child(timer_lbl)
	cs._stage_timer_lbl = timer_lbl

	var prev_box := PanelContainer.new()
	prev_box.custom_minimum_size = Vector2(0.0, 134.0)
	prev_box.clip_contents = true
	var pbox_st := StyleBoxFlat.new()
	pbox_st.bg_color = Color(0.05, 0.04, 0.14, 1.0)
	pbox_st.border_color = Color("00e5ff")
	pbox_st.set_border_width_all(3)
	pbox_st.set_corner_radius_all(12)
	pbox_st.content_margin_left = 0.0
	pbox_st.content_margin_right = 0.0
	pbox_st.content_margin_top = 0.0
	pbox_st.content_margin_bottom = 0.0
	prev_box.add_theme_stylebox_override("panel", pbox_st)
	vb.add_child(prev_box)
	cs._stage_preview_box = prev_box

	var prev_tex := TextureRect.new()
	prev_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	prev_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	prev_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	prev_box.add_child(prev_tex)
	cs._stage_preview_tex = prev_tex

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.02, 0.08, 0.36)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prev_box.add_child(shade)

	var prev_frame := Panel.new()
	prev_frame.name = "PrevBorder"
	prev_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	prev_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pframe_st := StyleBoxFlat.new()
	pframe_st.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	pframe_st.border_color = Color(0.0, 0.90, 1.0, 0.85)
	pframe_st.set_border_width_all(3)
	pframe_st.set_corner_radius_all(12)
	prev_frame.add_theme_stylebox_override("panel", pframe_st)
	prev_box.add_child(prev_frame)

	var nm_lbl_main := Label.new()
	nm_lbl_main.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	nm_lbl_main.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm_lbl_main.add_theme_font_size_override("font_size", 30)
	nm_lbl_main.add_theme_color_override("font_color", Color.WHITE)
	nm_lbl_main.add_theme_color_override("font_outline_color", Color.BLACK)
	nm_lbl_main.add_theme_constant_override("outline_size", 6)
	prev_box.add_child(nm_lbl_main)
	cs._stage_name_lbl = nm_lbl_main

	var scroll := ScrollContainer.new()
	scroll.name = "StageScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)

	cs._stage_cards.clear()
	cs._stage_frame_styles.clear()
	cs._stage_preview_cache.clear()
	for i in GameState.VERSUS_STAGES.size():
		var st: Dictionary = GameState.VERSUS_STAGES[i]
		var ppath := str(st.get("preview", ""))
		if not ppath.is_empty() and not cs._stage_preview_cache.has(ppath) and ResourceLoader.exists(ppath):
			cs._stage_preview_cache[ppath] = load(ppath) as Texture2D
		var card := Button.new()
		card.custom_minimum_size = Vector2(178.0, 66.0)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.clip_contents = true
		card.flat = true
		card.focus_mode = Control.FOCUS_NONE
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		if i == 0:
			var rand_bg := ColorRect.new()
			rand_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			rand_bg.color = Color(0.09, 0.08, 0.22, 1.0)
			rand_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(rand_bg)
			var dice_lbl := Label.new()
			dice_lbl.text = "🎲  ?"
			dice_lbl.anchor_left = 0.0
			dice_lbl.anchor_right = 1.0
			dice_lbl.anchor_top = 0.0
			dice_lbl.anchor_bottom = 1.0
			dice_lbl.offset_top = 4.0
			dice_lbl.offset_bottom = -20.0
			dice_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			dice_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			dice_lbl.add_theme_font_size_override("font_size", 26)
			dice_lbl.add_theme_color_override("font_color", Color("ffd166"))
			dice_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
			dice_lbl.add_theme_constant_override("outline_size", 4)
			dice_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(dice_lbl)
		else:
			var thumb := TextureRect.new()
			thumb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if cs._stage_preview_cache.has(ppath):
				thumb.texture = cs._stage_preview_cache[ppath] as Texture2D
			card.add_child(thumb)

		var dim := ColorRect.new()
		dim.name = "SelDim"
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dim.color = Color(0.0, 0.0, 0.0, 0.24)
		card.add_child(dim)

		var bar := ColorRect.new()
		bar.anchor_left = 0.0
		bar.anchor_right = 1.0
		bar.anchor_top = 1.0
		bar.anchor_bottom = 1.0
		bar.offset_top = -22.0
		bar.offset_bottom = 0.0
		bar.color = Color(0.03, 0.03, 0.10, 0.88)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(bar)

		var nm_lbl := Label.new()
		nm_lbl.text = str(st.get("name", ""))
		nm_lbl.anchor_left = 0.0
		nm_lbl.anchor_right = 1.0
		nm_lbl.anchor_top = 1.0
		nm_lbl.anchor_bottom = 1.0
		nm_lbl.offset_top = -22.0
		nm_lbl.offset_bottom = -2.0
		nm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm_lbl.add_theme_font_size_override("font_size", 12)
		nm_lbl.add_theme_color_override("font_color", Color("ffd166") if i == 0 else Color.WHITE)
		nm_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		nm_lbl.add_theme_constant_override("outline_size", 4)
		nm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(nm_lbl)

		var frame := Panel.new()
		frame.name = "SelFrame"
		frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fsb := StyleBoxFlat.new()
		fsb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		fsb.border_color = Color(0.32, 0.42, 0.62, 0.88)
		fsb.set_border_width_all(2)
		fsb.set_corner_radius_all(8)
		frame.add_theme_stylebox_override("panel", fsb)
		card.add_child(frame)

		var idx_copy := i
		card.pressed.connect(func() -> void:
			if bool(cs._stage_animating):
				return
			Sfx.play("ui_click")
			if int(cs._stage_idx) == idx_copy:
				launch_selected_stage(cs)
			else:
				cs._stage_idx = idx_copy
				refresh_stage_overlay(cs))
		grid.add_child(card)
		cs._stage_cards.append(card)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 24)
	vb.add_child(foot)

	var make_tex_foot := func(tex_path: String, fallback_text: String, cb: Callable) -> Control:
		if ResourceLoader.exists(tex_path):
			var tb := TextureButton.new()
			var sz := Vector2(190.0, 56.0)
			tb.custom_minimum_size = sz
			tb.pivot_offset = sz * 0.5
			tb.focus_mode = Control.FOCUS_NONE
			tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			tb.ignore_texture_size = true
			tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			tb.texture_normal = load(tex_path) as Texture2D
			tb.mouse_entered.connect(func() -> void:
				Sfx.play("ui_hover", -4.0)
				tb.scale = Vector2(1.06, 1.06))
			tb.mouse_exited.connect(func() -> void: tb.scale = Vector2.ONE)
			tb.button_down.connect(func() -> void: tb.scale = Vector2(0.95, 0.95))
			tb.button_up.connect(func() -> void: tb.scale = Vector2(1.06, 1.06) if tb.is_hovered() else Vector2.ONE)
			tb.pressed.connect(cb)
			return tb
		var fb := Button.new()
		fb.text = fallback_text
		fb.custom_minimum_size = Vector2(210.0, 52.0)
		fb.focus_mode = Control.FOCUS_NONE
		ArcadeButtonStyle.apply(fb, "green" if fallback_text.contains("PELEAR") else "blue", 20)
		fb.pressed.connect(cb)
		return fb

	var btn_back: Control = make_tex_foot.call("res://assets/ui/btn_volver.png", "VOLVER", func() -> void:
		if bool(cs._stage_animating):
			return
		Sfx.play("ui_click")
		close_stage_select(cs))
	foot.add_child(btn_back)

	var btn_go: Control = make_tex_foot.call("res://assets/ui/btn_pelear.png", "¡PELEAR! ▶", func() -> void:
		if bool(cs._stage_animating):
			return
		Sfx.play("ui_click")
		launch_selected_stage(cs))
	foot.add_child(btn_go)


static func refresh_stage_overlay(cs: Control) -> void:
	if cs._stage_overlay == null:
		return
	var s_idx := int(cs._stage_idx)
	var st: Dictionary = GameState.VERSUS_STAGES[clampi(s_idx, 0, GameState.VERSUS_STAGES.size() - 1)]
	var acc := Color(str(st.get("accent", "#ffd166")))
	if cs._stage_name_lbl != null:
		cs._stage_name_lbl.text = "🎲 ALEATORIO (CUALQUIER MAPA)" if s_idx == 0 else str(st.get("name", "")).to_upper()
		cs._stage_name_lbl.add_theme_color_override("font_color", acc)
	if cs._stage_preview_tex != null:
		var ppath := str(st.get("preview", ""))
		cs._stage_preview_tex.texture = (cs._stage_preview_cache.get(ppath, null) as Texture2D) if not ppath.is_empty() else null
	for i in cs._stage_cards.size():
		var card: Button = cs._stage_cards[i]
		var sel: bool = (i == s_idx)
		var dim := card.get_node_or_null("SelDim") as ColorRect
		if dim != null:
			dim.color = Color(0.0, 0.0, 0.0, 0.0) if sel else Color(0.0, 0.0, 0.0, 0.24)
		var frame := card.get_node_or_null("SelFrame") as Panel
		if frame != null:
			var fsb := frame.get_theme_stylebox("panel") as StyleBoxFlat
			if fsb != null:
				fsb.border_color = Color("ffd166") if sel else Color(0.32, 0.42, 0.62, 0.88)
				fsb.set_border_width_all(3 if sel else 2)
	if cs._stage_preview_box != null:
		var pb := cs._stage_preview_box.get_node_or_null("PrevBorder") as Panel
		if pb != null:
			var pbs := pb.get_theme_stylebox("panel") as StyleBoxFlat
			if pbs != null:
				pbs.border_color = acc
	if cs._stage_panel != null and s_idx >= 0 and s_idx < cs._stage_cards.size():
		var sc := cs._stage_panel.find_child("StageScroll", true, false) as ScrollContainer
		if sc != null:
			sc.ensure_control_visible(cs._stage_cards[s_idx])


static func handle_stage_overlay_input(cs: Control, event: InputEvent) -> void:
	if SceneTransition._busy or bool(cs._stage_animating):
		return
	var cols := 5
	var total: int = cs._stage_cards.size()
	if total == 0:
		return
	var moved := false
	if event.is_action_pressed("ui_right") or event.is_action_pressed("p1_right") or event.is_action_pressed("p2_right"):
		cs._stage_idx = (int(cs._stage_idx) + 1) % total
		moved = true
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("p1_left") or event.is_action_pressed("p2_left"):
		cs._stage_idx = posmod(int(cs._stage_idx) - 1, total)
		moved = true
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("p1_down") or event.is_action_pressed("p2_down"):
		cs._stage_idx = (int(cs._stage_idx) + cols) % total
		moved = true
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("p1_up") or event.is_action_pressed("p2_up"):
		cs._stage_idx = posmod(int(cs._stage_idx) - cols, total)
		moved = true
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("p1_light") or event.is_action_pressed("p2_light") or (event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_A, JOY_BUTTON_START]) or (event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]):
		Sfx.play("ui_click")
		launch_selected_stage(cs)
		cs.get_viewport().set_input_as_handled()
		return
	elif event.is_action_pressed("ui_cancel") or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B) or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		Sfx.play("ui_click")
		close_stage_select(cs)
		cs.get_viewport().set_input_as_handled()
		return
	if moved:
		Sfx.play("ui_hover", -4.0)
		refresh_stage_overlay(cs)
		cs.get_viewport().set_input_as_handled()
