extends SceneTree
## Pruebas automatizadas del Modo Torneo (llaves, siembra, IA, HUD, escenas y Salón de la Fama).

var _fail := 0


func _check(cond: bool, msg: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + msg)
	if not cond:
		_fail += 1


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _initialize() -> void:
	create_timer(120.0).timeout.connect(func() -> void:
		push_error("test_tournament timeout")
		quit(1))
	_run()


func _make_humans(cnt: int) -> Array:
	var out: Array = []
	var chars := Roster.get_all()
	for i in cnt:
		var c: CharacterData = chars[i % chars.size()]
		out.append({"name": "Player%d" % (i + 1), "char_id": c.id})
	return out


func _verify_human_p1_invariant(st: Dictionary, label: String) -> void:
	var rounds: Array = st.get("rounds", [])
	for r in rounds.size():
		var r_matches: Array = rounds[r]
		for m in r_matches.size():
			var md: Dictionary = r_matches[m]
			var p1: Variant = md.get("p1")
			var p2: Variant = md.get("p2")
			if p1 is Dictionary and p2 is Dictionary:
				if bool(p1.get("is_cpu", false)) and not bool(p2.get("is_cpu", false)):
					_check(false, "%s R%d M%d tiene CPU en P1 y Humano en P2" % [label, r, m])
					return
	_check(true, "%s mantiene humano siempre en P1 en duelos vs IA" % label)


func _run() -> void:
	var gs: Node = root.get_node("GameState")

	# 1. Bracket sizes and round counts
	var cases := [
		[1, 4, 2],
		[2, 4, 2],
		[3, 4, 2],
		[5, 8, 3],
		[8, 8, 3],
		[12, 16, 4],
	]
	for c_arr: Array in cases:
		var h := int(c_arr[0])
		var exp_sz := int(c_arr[1])
		var exp_r := int(c_arr[2])
		var sz := TournamentData.min_bracket_size(h)
		_check(sz == exp_sz, "min_bracket_size(%d) == %d" % [h, exp_sz])
		var st := TournamentData.build_tournament(_make_humans(h), sz, 2, 2, "", true)
		_check(int(st["bracket_size"]) == exp_sz, "%d humanos -> llave de %d" % [h, exp_sz])
		_check((st["rounds"] as Array).size() == exp_r, "llave de %d -> %d rondas" % [exp_sz, exp_r])
		_verify_human_p1_invariant(st, "Seed %dH/%d" % [h, exp_sz])

	# 2. Full tournament simulation (5 humans in 8-bracket) forcing human losses/wins to test next-round P1 swap
	gs.clear_tournament_hall_of_fame()
	gs.start_tournament(_make_humans(5), 8, 3, 1, "res://assets/stages/campus_cafe", false)
	var step_guard := 0
	while not bool(gs.tournament_state.get("completed", false)) and step_guard < 20:
		step_guard += 1
		var nxt: Dictionary = gs.prepare_next_tournament_match()
		_check(not nxt.is_empty(), "paso %d encuentra siguiente combate" % step_guard)
		var md: Dictionary = nxt["match"]
		_verify_human_p1_invariant(gs.tournament_state, "Sim paso %d" % step_guard)
		if TournamentData.is_ai_vs_ai(md):
			var w := TournamentData.simulate_ai_match(md)
			gs.record_tournament_match_winner(w)
		else:
			# Alternate winner side 1 and 2 to ensure both P1 and P2 advancements work
			var w := 1 if (step_guard % 2 == 1 or bool(md["p2"].get("is_cpu", false))) else 2
			gs.record_tournament_match_winner(w)

	_check(bool(gs.tournament_state.get("completed", false)), "torneo de 8 finaliza completo")
	_check(gs.tournament_state.get("champion") is Dictionary, "campeón asignado")
	_check(gs.tournament_state.get("runner_up") is Dictionary, "subcampeón asignado")
	_check(gs.tournament_hall_of_fame.size() == 1, "Salón de la Fama guarda el campeón")
	gs.load_tournament_hall_of_fame()
	_check(gs.tournament_hall_of_fame.size() == 1, "Salón de la Fama persiste en disco")
	gs.clear_tournament_hall_of_fame()
	_check(gs.tournament_hall_of_fame.is_empty(), "Salón de la Fama se limpia correctamente")

	# 3. Scene instantiation checks
	var menu_sc := load("res://scenes/main_menu.tscn") as PackedScene
	_check(menu_sc != null, "main_menu.tscn carga")
	var menu_inst := menu_sc.instantiate()
	root.add_child(menu_inst)
	await _frames(3)
	_check(menu_inst.get_node_or_null("BtnTorneo") != null, "BtnTorneo existe en main_menu.tscn")
	var b_1v1 := menu_inst._btn_1v1 as Control
	var b_arc := menu_inst._btn_arc_1v1 as Control
	var b_tcont := menu_inst._btn_tourney_continue as Control
	_check(b_1v1.focus_neighbor_left == b_1v1.get_path_to(b_1v1) and b_1v1.focus_neighbor_right == b_1v1.get_path_to(b_1v1), "Modal Versus encierra foco lateral")
	_check(b_arc.focus_neighbor_left == b_arc.get_path_to(b_arc) and b_arc.focus_neighbor_right == b_arc.get_path_to(b_arc), "Modal Torre encierra foco lateral")
	_check(b_tcont.focus_neighbor_left == b_tcont.get_path_to(b_tcont) and b_tcont.focus_neighbor_right == b_tcont.get_path_to(b_tcont), "Modal Torneo encierra foco lateral")
	menu_inst.queue_free()
	await _frames(2)

	var setup_sc := load("res://scenes/tournament_setup.tscn") as PackedScene
	_check(setup_sc != null, "tournament_setup.tscn carga")
	var setup_inst := setup_sc.instantiate()
	root.add_child(setup_inst)
	await _frames(3)
	_check(setup_inst.get_node_or_null("RightPanel/BtnIniciar") != null, "tournament_setup.tscn instancia sin errores")
	_check(setup_inst.get_node_or_null("CenterPanel/HeroPreview/SpriteAnchor") != null, "HeroPreview/SpriteAnchor existe en tournament_setup.tscn")
	var hex_box := setup_inst.get_node_or_null("CenterPanel/HexRoster")
	_check(hex_box != null and hex_box.get_child_count() == Roster.get_all().size(), "HexRoster genera %d hexágonos" % Roster.get_all().size())
	var first_hex := hex_box.get_child(0) as Button
	_check(first_hex != null and first_hex.focus_mode == Control.FOCUS_ALL and not first_hex.focus_neighbor_right.is_empty(), "Hexágonos tienen foco de mando y vecinos configurados")
	setup_inst.queue_free()
	await _frames(2)

	# 4. Bracket + Match 1-round integration check
	gs.start_tournament([
		{"name": "Carlos", "char_id": "c1"},
		{"name": "Sofía", "char_id": "c2"},
	], 4, 2, 1, "res://assets/stages/campus_cafe", false)
	var br_sc := load("res://scenes/tournament_bracket.tscn") as PackedScene
	_check(br_sc != null, "tournament_bracket.tscn carga")
	var br_inst := br_sc.instantiate()
	root.add_child(br_inst)
	await _frames(3)
	var btn_pelear := br_inst.get_node_or_null("NextMatchCard/BtnPelear") as Control
	var btn_ab := br_inst.get_node_or_null("TopBar/BtnAbandonar") as Control
	var btn_rein := br_inst.get_node_or_null("TopBar/BtnReiniciar") as Control
	var btn_hl := br_inst.get_node_or_null("TopBar/BtnHall") as Control
	_check(btn_pelear != null and btn_pelear.focus_mode == Control.FOCUS_ALL and not btn_pelear.focus_neighbor_top.is_empty(), "BtnPelear tiene navegación por mando en tournament_bracket")
	_check(btn_ab != null and btn_rein != null and btn_hl != null and not btn_ab.focus_neighbor_right.is_empty(), "TopBar tiene Reiniciar y navegación por mando en tournament_bracket")
	_check(br_inst.get_node_or_null("ConfirmDiscardOverlay") != null, "ConfirmDiscardOverlay existe en tournament_bracket.tscn")
	br_inst.queue_free()
	await _frames(2)

	var nxt_m: Dictionary = gs.prepare_next_tournament_match()
	_check(not nxt_m.is_empty(), "prepare_next_tournament_match prepara combate humano")
	var match_sc := load("res://scenes/match.tscn") as PackedScene
	var m_inst := match_sc.instantiate()
	root.add_child(m_inst)
	await _frames(80)
	_check(m_inst.mode == 1, "match.tscn entra en modo FIGHT en torneo")
	_check(not m_inst.hud._pips[1].visible and not m_inst.hud._pips[3].visible, "HUD oculta 2do pip en modo 1 ronda")
	_check(m_inst.hud._p1_name.text.contains("CARLOS"), "HUD muestra nombre registrado J1 (%s)" % m_inst.hud._p1_name.text)
	m_inst.queue_free()
	await _frames(2)

	# 5. Solo Humanos (Sin IA) mode checks
	var st_1_noai := TournamentData.build_tournament(_make_humans(1), 4, 2, 2, "", false, true)
	_check(not bool(st_1_noai.get("no_ai", true)), "1 humano con no_ai=true hace fallback seguro a modo con IA")

	var st_2_noai := TournamentData.build_tournament(_make_humans(2), 4, 2, 1, "", false, true)
	_check(bool(st_2_noai.get("no_ai", false)), "2 humanos sin IA activa no_ai")
	_check(int(st_2_noai["bracket_size"]) == 2 and (st_2_noai["rounds"] as Array).size() == 1, "2 humanos sin IA crea Gran Final directa (1 ronda)")
	gs.tournament_state = st_2_noai
	var br2 := br_sc.instantiate()
	root.add_child(br2)
	await _frames(3)
	_check(br2.get_node_or_null("NextMatchCard/BtnPelear") != null, "tournament_bracket.tscn renderiza Gran Final directa (2 humanos sin IA)")
	br2.queue_free()
	await _frames(2)

	var st_3_noai := TournamentData.build_tournament(_make_humans(3), 4, 2, 1, "", false, true)
	_check(int(st_3_noai["bracket_size"]) == 4 and (st_3_noai["rounds"] as Array).size() == 2, "3 humanos sin IA crea llave de 4 con 2 rondas")
	var r1_3: Array = st_3_noai["rounds"][0]
	var bye_count_3 := 0
	for md_3: Dictionary in r1_3:
		if bool(md_3.get("is_bye", false)):
			bye_count_3 += 1
	_check(bye_count_3 == 1, "3 humanos sin IA tiene exactamente 1 pase directo")
	gs.tournament_state = st_3_noai
	var br3 := br_sc.instantiate()
	root.add_child(br3)
	await _frames(3)
	_check(br3.get_node_or_null("NextMatchCard/BtnPelear") != null, "tournament_bracket.tscn renderiza BYE de 3 humanos sin IA")
	br3.queue_free()
	await _frames(2)

	gs.start_tournament(_make_humans(5), 8, 2, 1, "", false, true)
	var played_5 := 0
	while not bool(gs.tournament_state.get("completed", false)) and played_5 < 10:
		var nxt5: Dictionary = gs.prepare_next_tournament_match()
		_check(not nxt5.is_empty(), "5 humanos sin IA encuentra siguiente duelo humano (%d)" % (played_5 + 1))
		var m5: Dictionary = nxt5["match"]
		_check(not bool(m5["p1"].get("is_cpu", false)) and not bool(m5["p2"].get("is_cpu", false)), "5 humanos sin IA nunca mete CPU")
		gs.record_tournament_match_winner(1)
		played_5 += 1
	_check(played_5 == 4 and bool(gs.tournament_state.get("completed", false)), "5 humanos sin IA se completa en exactamente 4 duelos humanos")
	var champ5: Dictionary = gs.tournament_state.get("champion", {})
	_check(not bool(champ5.get("is_cpu", true)), "campeón sin IA es humano")
	gs.clear_tournament_hall_of_fame()

	# 6. Active tournament auto-save & safe-exit checks
	gs.reset_tournament()
	_check(not gs.has_active_tournament(), "sin torneo activo inicialmente")
	gs.start_tournament(_make_humans(4), 4, 2, 1, "", false, true)
	_check(gs.has_active_tournament(), "start_tournament activa torneo en curso")
	_check(FileAccess.file_exists("user://tournament_active.cfg"), "start_tournament guarda archivo activo en disco")
	gs.record_tournament_match_winner(1)
	_check(gs.has_active_tournament(), "tras Semifinal 1 el torneo sigue activo")
	gs.leave_tournament_keep_progress()
	_check(not gs.tournament_mode and gs.has_active_tournament(), "leave_tournament_keep_progress conserva el torneo activo")
	gs.tournament_state = {}
	gs.load_active_tournament()
	_check(gs.has_active_tournament() and int(gs.tournament_state.get("current_match", -1)) == 1, "load_active_tournament restaura avance exacto desde disco")
	gs.record_tournament_match_winner(2)
	gs.record_tournament_match_winner(1)
	_check(not gs.has_active_tournament(), "al completar la Gran Final se limpia el torneo activo")
	_check(not FileAccess.file_exists("user://tournament_active.cfg"), "archivo activo se elimina al terminar torneo")
	gs.clear_tournament_hall_of_fame()

	# 7. Button sprite assets & Versus gamepad TopBar navigation check
	for tex_path: String in [
		"res://assets/ui/btn_salon_fama.png",
		"res://assets/ui/btn_crear_torneo.png",
		"res://assets/ui/btn_reiniciar.png",
		"res://assets/ui/btn_continuar.png",
		"res://assets/ui/btn_nuevo_torneo.png",
	]:
		_check(ResourceLoader.exists(tex_path) and load(tex_path) is Texture2D, "sprite %s carga correctamente" % tex_path.get_file())

	gs.tag_mode = false
	gs.vs_cpu = true
	var cs_sc := load("res://scenes/character_select.tscn") as PackedScene
	_check(cs_sc != null, "character_select.tscn carga")
	var cs := cs_sc.instantiate()
	root.add_child(cs)
	await _frames(3)
	_check(cs._btn_volver.scale.is_equal_approx(Vector2(0.2, 0.2)), "BtnVolver en Versus conserva su escala pequeña (0.2, 0.2)")
	_check(cs._nav_zone == cs.NavZone.HEX, "Versus inicia en zona HEX")
	cs._handle_zone_move(true, 0, -1)
	_check(cs._nav_zone == cs.NavZone.TOP_BAR, "Versus entra a TOP_BAR al pulsar Arriba desde fila 0")
	var c0: int = cs._top_cursor
	cs._handle_zone_move(true, 1, 0)
	_check(cs._top_cursor != c0, "Versus navega izquierda/derecha dentro de TOP_BAR")
	cs._handle_zone_move(true, 0, 1)
	_check(cs._nav_zone == cs.NavZone.HEX, "Versus vuelve a HEX al pulsar Abajo desde TOP_BAR")
	_check(cs._btn_volver.scale.is_equal_approx(Vector2(0.2, 0.2)), "BtnVolver en Versus mantiene escala (0.2, 0.2) tras salir de TOP_BAR")
	cs.queue_free()
	await _frames(2)

	var setup_hall := setup_sc.instantiate()
	root.add_child(setup_hall)
	await _frames(2)
	setup_hall._open_hall()
	var btn_close_h := setup_hall._btn_close_hall as Control
	_check(btn_close_h.focus_neighbor_top == btn_close_h.get_path_to(btn_close_h) and btn_close_h.focus_neighbor_bottom == btn_close_h.get_path_to(btn_close_h), "Salón de la Fama encierra foco de mando dentro del modal")
	setup_hall.queue_free()
	await _frames(2)

	# 8. Large university tournaments (>16 human players, 32/64 brackets)
	_check(TournamentData.min_bracket_size(20) == 32, "20 humanos requiere llave mínima de 32")
	_check(TournamentData.min_bracket_size(40) == 64, "40 humanos requiere llave mínima de 64")
	var st_20 := TournamentData.build_tournament(_make_humans(20), 16, 2, 1, "", false, false)
	_check(int(st_20["bracket_size"]) == 32 and (st_20["rounds"] as Array).size() == 5, "20 humanos escala automáticamente a llave de 32 (5 rondas)")
	var hum20 := 0
	for md_20: Dictionary in st_20["rounds"][0]:
		if not bool(md_20["p1"].get("is_cpu", false)):
			hum20 += 1
		if not bool(md_20["p2"].get("is_cpu", false)):
			hum20 += 1
	_check(hum20 == 20, "los 20 humanos quedan inscritos sin tope de 16")
	gs.tournament_state = st_20
	var br32 := br_sc.instantiate()
	root.add_child(br32)
	await _frames(3)
	_check(br32.get_node_or_null("NextMatchCard/BtnPelear") != null, "tournament_bracket.tscn renderiza llave de 32 sin errores")
	br32.queue_free()
	await _frames(2)

	gs.reset_tournament()
	print("TOTAL_FAILS=%d" % _fail)
	quit(1 if _fail > 0 else 0)
