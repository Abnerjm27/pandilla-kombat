extends Control
## Pantalla de llaves (bracket), siguiente combate y coronación del campeón del Modo Torneo.
## Todos los nodos estáticos viven en res://scenes/tournament_bracket.tscn.

const GF := preload("res://ui/gamepad_focus.gd")
const GLOW_TEX := preload("res://assets/ui/particula_glow.png")

const GOLD := Color("ffd166")
const CYAN := Color("00e5ff")
const EMERALD := Color("33ff73")
const MUTED := Color("64748b")

@onready var _glow_canvas: Control = $GlowCanvas
@onready var _btn_abandonar: TextureButton = $TopBar/BtnAbandonar
@onready var _summary_lbl: Label = $TopBar/SummaryLabel
@onready var _btn_reiniciar: TextureButton = $TopBar/BtnReiniciar
@onready var _btn_hall: TextureButton = $TopBar/BtnHall

@onready var _bracket_canvas: Control = $BracketPanel/BracketScroll/BracketCanvas
@onready var _lines_layer: Control = $BracketPanel/BracketScroll/BracketCanvas/LinesLayer
@onready var _cards_layer: Control = $BracketPanel/BracketScroll/BracketCanvas/CardsLayer

@onready var _round_title_lbl: Label = $NextMatchCard/RoundTitleLbl
@onready var _p1_portrait: TextureRect = $NextMatchCard/P1Portrait
@onready var _p1_name_lbl: Label = $NextMatchCard/P1NameLbl
@onready var _p1_char_lbl: Label = $NextMatchCard/P1CharLbl
@onready var _p1_ctrl_lbl: Label = $NextMatchCard/P1CtrlLbl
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

var _connector_pairs: Array[Dictionary] = []
var _pending_champ_dir: String = ""
var _champ_rig: SpriteRig = null
var _ai_sim_queued: bool = false
var _particles: Array[Dictionary] = []
var _fx_t: float = 0.0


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
	_wire_tex_btn(_btn_abandonar, func() -> void:
		GameState.leave_tournament_keep_progress()
		SceneTransition.change_scene("res://scenes/main_menu.tscn"))
	_wire_tex_btn(_btn_pelear, _launch_next_match)
	_wire_tex_btn(_btn_new_tournament, func() -> void:
		GameState.reset_tournament()
		SceneTransition.change_scene("res://scenes/tournament_setup.tscn"))
	_wire_tex_btn(_btn_main_menu, func() -> void:
		GameState.reset_tournament()
		SceneTransition.change_scene("res://scenes/main_menu.tscn"))

	_btn_abandonar.focus_mode = Control.FOCUS_ALL
	_btn_reiniciar.focus_mode = Control.FOCUS_ALL
	_btn_hall.focus_mode = Control.FOCUS_ALL
	_btn_pelear.focus_mode = Control.FOCUS_ALL
	_btn_close_hall.focus_mode = Control.FOCUS_ALL
	_btn_confirm_discard.focus_mode = Control.FOCUS_ALL
	_btn_cancel_discard.focus_mode = Control.FOCUS_ALL
	GF.wire_horizontal([_btn_abandonar, _btn_reiniciar, _btn_hall])
	GF.wire_horizontal([_btn_new_tournament, _btn_main_menu])
	GF.wire_horizontal([_btn_confirm_discard, _btn_cancel_discard])
	for cb: Control in [_btn_confirm_discard, _btn_cancel_discard]:
		cb.focus_neighbor_top = cb.get_path_to(cb)
		cb.focus_neighbor_bottom = cb.get_path_to(cb)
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
		SceneTransition.change_scene("res://scenes/tournament_setup.tscn"))
	_wire_tex_btn(_btn_cancel_discard, _close_confirm_discard)

	_wire_tex_btn(_btn_hall, _open_hall)
	_wire_tex_btn(_btn_close_hall, _close_hall)

	_refresh_view()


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


func _on_glow_draw() -> void:
	for p: Dictionary in _particles:
		var pos: Vector2 = p["pos"]
		var sc: float = float(p["sc"])
		var sz := Vector2(64, 64) * sc
		_glow_canvas.draw_texture_rect(GLOW_TEX, Rect2(pos - sz * 0.5, sz), false, Color(0.55, 0.85, 1.0, float(p["a"])))


func _close_hall() -> void:
	_hall_overlay.visible = false
	if _champ_overlay.visible:
		_btn_new_tournament.grab_focus()
	elif not _btn_pelear.disabled:
		_btn_pelear.grab_focus()
	else:
		_btn_hall.grab_focus()


func _close_confirm_discard() -> void:
	_confirm_overlay.visible = false
	if not _btn_pelear.disabled:
		_btn_pelear.grab_focus()
	else:
		_btn_reiniciar.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Sfx.play("ui_click")
		if _confirm_overlay.visible:
			_close_confirm_discard()
		elif _hall_overlay.visible:
			_close_hall()
		elif not _champ_overlay.visible:
			GameState.leave_tournament_keep_progress()
			SceneTransition.change_scene("res://scenes/main_menu.tscn")
		get_viewport().set_input_as_handled()


func _refresh_view() -> void:
	var st := GameState.tournament_state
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

	_build_bracket_cards()
	if bool(st.get("completed", false)):
		_show_champion_overlay()
	else:
		_refresh_next_match_card()


func _build_bracket_cards() -> void:
	for ch in _cards_layer.get_children():
		ch.queue_free()
	_connector_pairs.clear()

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

	var active := TournamentData.get_next_pending_match(st)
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
			var card := _create_match_card(md, Vector2(x, cy - card_h * 0.5), Vector2(card_w, card_h), is_active)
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
				_connector_pairs.append({
					"from": from_pt,
					"to": to_pt,
					"done": bool(md.get("played", false)),
					"active": (r == active_r and m == active_m),
				})
	_lines_layer.queue_redraw()


func _create_match_card(md: Dictionary, pos: Vector2, sz: Vector2, is_active: bool) -> PanelContainer:
	var card := PanelContainer.new()
	card.position = pos
	card.size = sz
	var played := bool(md.get("played", false))
	var is_bye := bool(md.get("is_bye", false))
	var sb := StyleBoxFlat.new()
	if is_active:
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

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 3)
	card.add_child(vb)

	var win_v: Variant = md.get("winner")
	var win_id := int(win_v.get("id", -1)) if win_v is Dictionary else -99
	vb.add_child(_create_slot_row(md.get("p1"), win_id, played))
	vb.add_child(_create_slot_row(md.get("p2"), win_id, played))
	return card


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


func _refresh_next_match_card() -> void:
	var nxt := TournamentData.get_next_pending_match(GameState.tournament_state)
	if nxt.is_empty():
		return
	var md: Dictionary = nxt["match"]
	var r_idx := int(nxt["round_idx"])
	var m_idx := int(nxt["match_idx"])
	var bsize := int(GameState.tournament_state.get("bracket_size", 4))
	var r_name := TournamentData.round_name(bsize, r_idx)
	var total_r := TournamentData.round_count(bsize)
	_round_title_lbl.text = "SIGUIENTE COMBATE · %s" % (r_name if r_idx == total_r - 1 else ("%s · DUELO %d" % [r_name, m_idx + 1]))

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

	if TournamentData.is_ai_vs_ai(md):
		_ai_sim_lbl.visible = true
		_btn_pelear.disabled = true
		_btn_pelear.modulate = Color(0.55, 0.55, 0.65, 0.7)
		if not _ai_sim_queued:
			_ai_sim_queued = true
			var delay := 0.05 if DisplayServer.get_name() == "headless" else 0.85
			get_tree().create_timer(delay).timeout.connect(_resolve_ai_match)
	else:
		_ai_sim_lbl.visible = false
		_btn_pelear.disabled = false
		_btn_pelear.modulate = Color.WHITE
		_btn_pelear.grab_focus()


func _resolve_ai_match() -> void:
	_ai_sim_queued = false
	if not is_inside_tree():
		return
	var nxt := TournamentData.get_next_pending_match(GameState.tournament_state)
	if nxt.is_empty():
		return
	var md: Dictionary = nxt["match"]
	if not TournamentData.is_ai_vs_ai(md):
		return
	var win_side := TournamentData.simulate_ai_match(md)
	GameState.record_tournament_match_winner(win_side)
	_refresh_view()


func _launch_next_match() -> void:
	var nxt := GameState.prepare_next_tournament_match()
	if nxt.is_empty():
		return
	var md: Dictionary = nxt["match"]
	if TournamentData.is_ai_vs_ai(md):
		return
	SceneTransition.change_scene("res://scenes/match.tscn")


func _show_champion_overlay() -> void:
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
