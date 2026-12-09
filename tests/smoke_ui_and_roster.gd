extends RefCounted
## Sub-suite de humo: mandos/táctil, selector hexagonal, roster post-lanzamiento, parry y guards de dominio.


static func run(t: SceneTree, ctx: Dictionary) -> void:
	var gs: Node = t.root.get_node("GameState")
	var m_profe: Node = ctx["m_profe"]
	var p7: Fighter = ctx["p7"]
	var opp7: Fighter = ctx["opp7"]

	# --- Mando en InputMap y escenarios sin costuras ---
	var has_joy_btn := func(act_name: String, dev_id: int, btn_idx: int) -> bool:
		for ev in InputMap.action_get_events(act_name):
			if ev is InputEventJoypadButton and (ev.device == dev_id or ev.device == -1) and ev.button_index == btn_idx:
				return true
		return false
	var joy_ok: bool = (
		has_joy_btn.call("p1_light", 0, JOY_BUTTON_B)
		and has_joy_btn.call("p1_heavy", 0, JOY_BUTTON_A)
		and has_joy_btn.call("p1_special", 0, JOY_BUTTON_X)
		and has_joy_btn.call("p1_block", 0, JOY_BUTTON_Y)
		and has_joy_btn.call("p1_tag", 0, JOY_BUTTON_RIGHT_SHOULDER)
		and has_joy_btn.call("p2_light", 1, JOY_BUTTON_B)
		and has_joy_btn.call("p2_heavy", 1, JOY_BUTTON_A)
		and has_joy_btn.call("ui_accept", -1, JOY_BUTTON_A)
		and InputBuffer.is_both_triggers_pressed(0.8, 0.8)
		and not InputBuffer.is_both_triggers_pressed(0.8, 0.0)
	)
	t._check(joy_ok, "Mando remapeado (A=Patada/Aceptar, B=Puño, X=Lanzar, Y=Bloq, RB=Relevo, LT+RT=Dominio)")

	# --- 1 Mando conectado: J1 = Mando, J2 = WASD + PauseMenu adapta íconos y CharacterSelect adapta textos ---
	var has_key := func(act_name: String, kc: int) -> bool:
		for ev in InputMap.action_get_events(act_name):
			if ev is InputEventKey and ev.physical_keycode == kc:
				return true
		return false
	gs.test_joy_count_override = 1
	gs.refresh_input_bindings()
	var one_gp_ok: bool = (
		gs.get_player_input_scheme(1) == "gamepad"
		and gs.get_player_input_scheme(2) == "wasd"
		and not has_key.call("p1_left", KEY_A)
		and has_key.call("p2_left", KEY_A)
		and has_key.call("p2_left", KEY_LEFT)
		and has_key.call("p2_light", KEY_F)
		and has_key.call("p2_light", KEY_K)
		and has_joy_btn.call("p1_light", 0, JOY_BUTTON_B)
		and gs.get_action_prompt(1, "tag") in ["RB", "R1"]
		and gs.get_action_prompt(2, "tag") == "Q"
	)
	t._check(one_gp_ok, "Con 1 mando: J1 usa Mando (sin teclas) y J2 acepta WASD y Flechas")

	m_profe.pause_menu.setup(p7, opp7, func() -> bool: return false)
	await t._frames(2)
	var pm_cols: HBoxContainer = m_profe.pause_menu.get_node("Backdrop/CombosPanel/VBox/Cols")
	var found_gp_badge := false
	var found_kb_badge := false
	var badge_stack: Array[Node] = []
	if pm_cols.get_child_count() == 2:
		badge_stack.append(pm_cols.get_child(0))
		badge_stack.append(pm_cols.get_child(1))
	while not badge_stack.is_empty():
		var cur: Node = badge_stack.pop_back()
		if cur.has_meta("badge_token"):
			var tok := str(cur.get_meta("badge_token"))
			var igp := bool(cur.get_meta("is_gamepad"))
			if igp and tok == "B":
				found_gp_badge = true
			elif not igp and tok == "WASD":
				found_kb_badge = true
		for ch in cur.get_children():
			badge_stack.append(ch)
	t._check(found_gp_badge and found_kb_badge, "PauseMenu muestra íconos de mando para J1 y teclas WASD para J2 con 1 mando")

	gs.test_joy_count_override = 0
	gs.refresh_input_bindings()
	var zero_gp_ok: bool = gs.get_player_input_scheme(1) == "wasd" and gs.get_player_input_scheme(2) == "arrows" and has_key.call("p1_left", KEY_A) and has_key.call("p2_left", KEY_LEFT) and gs.get_action_prompt(1, "tag") == "Q" and gs.get_action_prompt(2, "tag") == "U"
	t._check(zero_gp_ok, "Con 0 mandos: J1 vuelve a WASD y J2 vuelve a Flechas")
	gs.test_joy_count_override = -1
	gs.refresh_input_bindings()

	# --- Controles táctiles móviles (TouchScreenButton), reglas 2P y editor de layout ---
	var tc: TouchControls = m_profe.touch_controls
	var desktop_hidden_ok: bool = (tc != null and not tc.visible)
	gs.test_mobile_override = true
	gs.test_joy_count_override = 0
	gs.refresh_input_bindings()
	tc.set_combat_visible(true)
	await t._frames(2)
	var btn_l: Node = tc._buttons.get("light")
	var btn_up: Node = tc._buttons.get("up")
	var mob_touch_ok: bool = (
		desktop_hidden_ok
		and tc.visible
		and (btn_l is TouchScreenButton)
		and (btn_l as TouchScreenButton).action == "p1_light"
		and (btn_up is TouchScreenButton)
		and (btn_up as TouchScreenButton).passby_press
		and not gs.can_play_local_2p()
		and gs.get_player_input_scheme(1) == "touch"
		and gs.get_action_prompt(1, "tag") == "TAG"
	)
	t._check(mob_touch_ok, "En móvil sin mando se muestran TouchScreenButton p1_* y se oculta en PC")

	# Regresión móvil: botón táctil de Fatality en FINISH y botón BLOQ ampliado en Dominio rival
	tc.set_finish_mode(true)
	var fat_vis_ok: bool = (tc._fatality_anchor != null and tc._fatality_anchor.visible and tc.visible)
	tc.set_finish_mode(false)
	tc.set_domain_guard_mode(true)
	var dom_guard_ok: bool = (tc._anchors["block"].visible and not tc._dpad_root.visible and not tc._anchors["light"].visible and tc._guard_hint_lbl.visible)
	tc.set_domain_guard_mode(false)
	t._check(fat_vis_ok and dom_guard_ok, "Móvil habilita botón táctil ¡FATALITY! en FINISH y resalta Escudo BLOQ durante Dominio rival")

	gs.test_joy_count_override = 2
	gs.refresh_input_bindings()
	await t._frames(2)
	t._check(gs.can_play_local_2p() and not tc.visible and gs.get_action_prompt(1, "tag") in ["RB", "R1"] and gs.get_action_prompt(2, "tag") in ["RB", "R1"], "En móvil con 2 mandos se habilita 2P y se ocultan los controles táctiles")

	gs.test_joy_count_override = 0
	gs.refresh_input_bindings()
	gs.touch_opacity = 0.65
	gs.touch_scale = 1.20
	gs.touch_move_mode = "joystick"
	gs.touch_positions["light"] = Vector2(960.0, 540.0)
	gs.save_touch_layout()
	gs.touch_opacity = 0.25
	gs.touch_scale = 0.75
	gs.touch_move_mode = "dpad"
	gs.load_touch_layout()
	await t._frames(2)
	var persist_ok: bool = (
		is_equal_approx(gs.touch_opacity, 0.65)
		and is_equal_approx(gs.touch_scale, 1.20)
		and gs.touch_move_mode == "joystick"
		and gs.get_touch_position("light").is_equal_approx(Vector2(960.0, 540.0))
	)
	var joy_vis_ok: bool = (
		tc._joy_root != null
		and tc._joy_root.visible
		and tc._dpad_root != null
		and not tc._dpad_root.visible
	)
	tc._update_joystick(tc._joy_root.global_position + Vector2(60.0, 0.0))
	var joy_press_ok: bool = Input.is_action_pressed("p1_right")
	tc._release_joystick()
	var joy_rel_ok: bool = not Input.is_action_pressed("p1_right")
	t._check(joy_vis_ok and joy_press_ok and joy_rel_ok, "Alternativa Joystick virtual activa p1_right y oculta D-pad en móvil")

	gs.reset_touch_layout()
	await t._frames(2)
	var reset_dpad_ok: bool = (
		gs.touch_move_mode == "dpad"
		and tc._dpad_root != null
		and tc._dpad_root.visible
		and tc._joy_root != null
		and not tc._joy_root.visible
	)
	var ed_node: Node = load("res://scenes/touch_layout_editor.tscn").instantiate()
	t.root.add_child(ed_node)
	await t._frames(2)
	t._check(persist_ok and reset_dpad_ok and ed_node is TouchLayoutEditor and is_equal_approx(gs.touch_opacity, 0.38), "TouchLayoutEditor y GameState guardan, cargan y restablecen posición, escala, opacidad y modo")
	ed_node.queue_free()

	# Móvil UX: cámara inteligente en esquinas + auto-transparencia de controles + banner compacto
	var prev_p7_pos: Vector2 = p7.position
	var prev_opp7_pos: Vector2 = opp7.position
	m_profe.cam_override_active = false
	p7.position.x = -float(m_profe.STAGE_HALF)
	opp7.position.x = -float(m_profe.STAGE_HALF) + 80.0
	for _i_cam in 60:
		m_profe._update_camera(0.05)
	var mob_cam_ok: bool = (m_profe.cam.position.x < -560.0 and m_profe.cam.position.y > 350.0 and m_profe.cam.zoom.x < 0.96)
	m_profe.cam.position = Vector2(0.0, 325.0)
	m_profe.cam.zoom = Vector2.ONE
	await t._frames(1)
	p7.active = true
	p7.visible = true
	p7.position = Vector2(-460.0, float(m_profe.GROUND_Y))
	for _i_fade in 25:
		tc._process(0.03)
	var mob_fade_ok: bool = (tc._left_fade < 0.80)
	m_profe.hud.banner("TEST COMPACTO", Color.WHITE, "Subtítulo", 0.7, true)
	var mob_banner_ok: bool = (m_profe.hud._banner.offset_top >= 150.0 and m_profe.hud._banner.offset_top <= 185.0)
	m_profe.hud.clear_banner()
	p7.position = prev_p7_pos
	opp7.position = prev_opp7_pos
	t._check(mob_cam_ok and mob_fade_ok and mob_banner_ok, "Móvil: cámara sigue hasta esquinas, controles hacen auto-fade al acercarse y banners compactos arriba")

	tc.set_combat_visible(false)
	gs.test_mobile_override = false
	gs.test_joy_count_override = -1
	gs.refresh_input_bindings()

	var floor_px := m_profe.stage.get_node_or_null("FloorParallax") as Parallax2D
	var dom_floor_px := m_profe.domain_stage.get_node_or_null("FloorParallax") as Parallax2D
	t._check(floor_px != null and floor_px.has_meta("seamless_applied") and floor_px.repeat_size.x >= 1800.0 and floor_px.get_child_count() >= 2 and dom_floor_px != null and dom_floor_px.has_meta("seamless_applied") and dom_floor_px.repeat_size.x >= 1800.0 and dom_floor_px.get_child_count() >= 2, "Escenarios base y de dominio aplican repetición en espejo sin costuras")
	gs.selected_stage_layers = ""

	# --- Prueba de selección de personajes Panal Hexagonal (17 luchadores + scroll vertical + previews transformados) ---
	gs.tag_mode = false
	gs.vs_cpu = false
	var cs: Node = load("res://scenes/character_select.tscn").instantiate()
	t.root.add_child(cs)
	await t._frames(5)
	var hex_roster: Control = cs.get_node_or_null("HexRoster") as Control
	var grid_ok: bool = hex_roster != null and cs._hex_scroll != null and cs._cards.size() == Roster.get_all().size() and cs.HEX_W >= 60.0
	var volver_r: Rect2 = (cs.get_node("TopBar/BtnVolver") as Control).get_global_rect()
	var title_r: Rect2 = (cs.get_node("TopBar/HeaderCenter/TitleLabel") as Control).get_global_rect()
	var mode_r: Rect2 = (cs.get_node("TopBar/ModeToggleBtn") as Control).get_global_rect()
	var p1_r: Rect2 = (cs.get_node("P1Panel") as Control).get_global_rect()
	var p2_r: Rect2 = (cs.get_node("P2Panel") as Control).get_global_rect()
	var dom_r: Rect2 = (cs.get_node("P1Panel/InfoFooter/DomainLabel") as Control).get_global_rect()
	var meta_r: Rect2 = (cs.get_node("P1Panel/InfoFooter/MetaLabel") as Control).get_global_rect()
	var hex_r: Rect2 = hex_roster.get_global_rect()
	var p1_prev_dir: String = cs._get_preview_sprite_dir(cs._roster[int(cs._p1_idx)])
	var p2_prev_dir: String = cs._get_preview_sprite_dir(cs._roster[int(cs._p2_idx)])
	var transformed_ok: bool = p1_prev_dir.ends_with("_domain") and p2_prev_dir.ends_with("_domain")
	var no_overlap_1v1: bool = (not title_r.intersects(volver_r)) and (not title_r.intersects(mode_r)) and p1_r.encloses(dom_r) and p1_r.encloses(meta_r) and Rect2(0, 0, 1280, 720).encloses(hex_r) and (not hex_r.intersects(p1_r)) and (not hex_r.intersects(p2_r))
	gs.test_joy_count_override = 1
	gs.refresh_input_bindings()
	await t._frames(2)
	var hint_1gp: String = cs._hint_label.text
	gs.test_joy_count_override = 2
	gs.refresh_input_bindings()
	await t._frames(2)
	var hint_2gp: String = cs._hint_label.text
	gs.test_joy_count_override = -1
	gs.refresh_input_bindings()
	var cs_adapt_ok := hint_1gp.contains("WASD") and hint_1gp.contains("Mando") and hint_2gp.contains("J1/J2")
	# Bloqueo de 2P en móvil sin 2 mandos
	gs.test_mobile_override = true
	gs.test_joy_count_override = 0
	gs.refresh_input_bindings()
	cs._mode_btn.pressed.emit()
	await t._frames(2)
	var mob_cpu_forced: bool = gs.vs_cpu and str(cs._hint_label.text).contains("Toca")
	gs.test_joy_count_override = 2
	gs.refresh_input_bindings()
	cs._mode_btn.pressed.emit()
	await t._frames(2)
	var mob_2p_ok: bool = not gs.vs_cpu
	gs.test_mobile_override = false
	gs.test_joy_count_override = -1
	gs.vs_cpu = false
	gs.refresh_input_bindings()
	t._check(grid_ok and transformed_ok and no_overlap_1v1 and cs_adapt_ok and mob_cpu_forced and mob_2p_ok, "Pantalla de selección: panal hexagonal compacto (sin nombres en hex, 28+ cupos), previews y avisos adaptables")
	# Selector de escenario estilo Injustice con temporizador y respaldo aleatorio
	cs._confirm_match()
	await t._frames(2)
	var st_ov_ok: bool = (cs._stage_overlay != null and cs._stage_overlay.visible and cs._stage_cards.size() == gs.VERSUS_STAGES.size())
	cs._stage_idx = 2
	cs._refresh_stage_overlay()
	gs.selected_stage_layers = str(gs.VERSUS_STAGES[2].get("layers", ""))
	var st_pick_ok: bool = (gs.resolve_versus_stage_layers() == "res://assets/stages/carito_cafe")
	gs.selected_stage_layers = ""
	var st_rand_ok: bool = (not gs.resolve_versus_stage_layers().is_empty())
	cs._start_battle_background_preload("res://assets/stages/carito_cafe")
	cs._close_stage_select()
	t._check(st_ov_ok and st_pick_ok and st_rand_ok and not bool(cs._stage_animating), "Selector de escenario 1v1/2v2 elige mapa específico o aleatorio y precarga en segundo plano")
	# Cuadros interactivos J1 / CPU en 1v1 para móvil
	var confirm_r: Rect2 = cs._btn_confirmar.get_global_rect()
	var slots_1v1_ok: bool = cs._tag_deck.visible and cs._slot_btns.size() == 2
	for sb1v1 in cs._slot_btns:
		var sr1: Rect2 = (sb1v1 as Control).get_global_rect()
		if sr1.intersects(p1_r) or sr1.intersects(p2_r) or sr1.intersects(confirm_r):
			slots_1v1_ok = false
	gs.vs_cpu = true
	cs._p1_locked_slots[0] = false
	cs._p2_locked_slots[0] = false
	cs._active_slot_owner = 1
	var prev_p1_idx: int = cs._p1_idx
	cs._slot_btns[1].pressed.emit()
	await t._frames(1)
	cs._pick(4)
	await t._frames(1)
	var pick_cpu_ok: bool = (cs._p2_idx == 4 and cs._p1_idx == prev_p1_idx)
	gs.vs_cpu = false
	t._check(slots_1v1_ok and pick_cpu_ok, "Selector 1v1 muestra 2 cuadros J1/CPU centrados y permite cambiar al rival CPU directamente")
	cs.queue_free()
	await t._frames(5)
	gs.tag_mode = true
	gs.vs_cpu = true
	var cs_tag: Node = load("res://scenes/character_select.tscn").instantiate()
	t.root.add_child(cs_tag)
	await t._frames(5)
	var tag_p1_r: Rect2 = (cs_tag.get_node("P1Panel") as Control).get_global_rect()
	var tag_p2_r: Rect2 = (cs_tag.get_node("P2Panel") as Control).get_global_rect()
	var slots_ok: bool = cs_tag._slot_btns.size() == 4
	for sb in cs_tag._slot_btns:
		var sr: Rect2 = (sb as Control).get_global_rect()
		if sr.intersects(tag_p1_r) or sr.intersects(tag_p2_r):
			slots_ok = false
	t._check(slots_ok, "Pantalla de selección 2v2 Tag: 4 slots centrales sin solapar paneles P1/P2")
	cs_tag.queue_free()
	await t._frames(5)

	# --- Carito ("La Barista Felina", c8) ---
	gs.tag_mode = false
	gs.p1_id = "c8"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_caro: Node = load("res://scenes/match.tscn").instantiate()
	m_caro.skip_intro = true
	t.root.add_child(m_caro)
	await t._frames(100)
	var p8: Fighter = m_caro.f1
	var opp8: Fighter = m_caro.f2
	p8.position.x = -120.0
	opp8.position.x = 120.0
	t._check(p8.rig != null and p8._domain_frames != null and p8.active_aura != null, "Carito carga sprites base, Transformación Gatuna y CaritoAura")
	p8.hp = 850.0
	p8.trigger_special_effect("coffee_cat")
	t._check(p8.hp > 850.0 and p8.coffee_time > 0.0 and bool(p8.active_aura.get("active")), "Carito 'Arte Latte Perfecto' cura, da velocidad y activa CaritoAura")
	var hp_c8_0 := opp8.hp
	p8.start_attack("sa")
	await t._frames(40)
	t._check(opp8.hp < hp_c8_0, "Carito 'Zarpazo Latte' impacta al rival (%.0f -> %.0f)" % [hp_c8_0, opp8.hp])
	var hp_c8_1 := opp8.hp
	p8.start_attack("sd")
	await t._frames(20)
	opp8.position.x = p8.position.x + 190.0
	await t._frames(15)
	t._check(opp8.hp < hp_c8_1, "Carito '¡Michi al Ataque!' hace que el gatito salte y arañe al rival (%.0f -> %.0f)" % [hp_c8_1, opp8.hp])
	p8.meter = 100.0
	p8.start_domain()
	t._check(p8.domain_on and p8.is_aura_domain_mode() and p8.rig.sprite_frames == p8._domain_frames, "Dominio de Carito 'Santuario Neko-Barista' activa Transformación Gatuna")
	p8.end_domain()
	t._check(not p8.domain_on and p8.transform_time > 0.0 and p8.rig.sprite_frames == p8._domain_frames, "Carito mantiene su Transformación Gatuna tras acabar el dominio (%.1fs)" % p8.transform_time)
	t._check(not MatchIntro.find_intro_video("carito").is_empty() and not MatchIntro.find_domain_video("carito").is_empty() and not MatchIntro.find_fatality_video("carito").is_empty(), "Videos de Carito instalados (intro, domain, fatality .ogv)")
	m_caro.mode = m_caro.M.FINISH
	opp8.visible = true
	await m_caro._do_fatality(p8, opp8)
	t._check(not opp8.visible and int(m_caro.mode) == m_caro.M.OVER, "Fatality de Carito 'Nueve Vidas en Taza' completa")
	m_caro.queue_free()
	await t._frames(3)

	var intro_ok := true
	var all_chars := Roster.get_all()
	for ch in all_chars:
		if str(ch.intro_line).strip_edges().is_empty():
			intro_ok = false
		for opp_ch in all_chars:
			if opp_ch.id != ch.id and str(ch.intro_vs.get(opp_ch.id, "")).strip_edges().is_empty():
				intro_ok = false
	t._check(intro_ok, "Todos los %d luchadores tienen frase base y diálogos personalizados intro_vs contra todo el roster" % all_chars.size())

	# --- Juls nueva habilidad 10 + 6 convergen -> ataque tocho GETSUGA 16 ---
	gs.tag_mode = false
	gs.p1_id = "c2"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_j16: Node = load("res://scenes/match.tscn").instantiate()
	m_j16.skip_intro = true
	t.root.add_child(m_j16)
	await t._frames(100)
	var pj: Fighter = m_j16.f1
	var oppj: Fighter = m_j16.f2
	pj.position.x = -120.0
	oppj.position.x = 120.0
	var hp_j0 := oppj.hp
	pj.trigger_special_effect("curse_16")
	t._check(pj.fusion_16_active and pj.fusion_16_timer > 0.0, "Juls activa convergencia de 10♠ y 6♥")
	await t._frames(120)
	t._check(not pj.fusion_16_active and oppj.hp < hp_j0 - 70.0, "Juls fusiona 10 + 6 = 16 y dispara GETSUGA 16 impactando fuerte (%.0f -> %.0f)" % [hp_j0, oppj.hp])
	m_j16.queue_free()
	await t._frames(3)

	# --- Ronald ("El Rey del Flow / Disco 80s", c9) ---
	gs.tag_mode = false
	gs.p1_id = "c9"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_ron: Node = load("res://scenes/match.tscn").instantiate()
	m_ron.skip_intro = true
	t.root.add_child(m_ron)
	await t._frames(100)
	var p9: Fighter = m_ron.f1
	var opp9: Fighter = m_ron.f2
	p9.position.x = -120.0
	opp9.position.x = 120.0
	t._check(p9.rig != null and p9._domain_frames != null and p9.active_aura != null, "Ronald carga sprites base, Transformación Disco 80s y RonaldAura")
	p9.hp = 850.0
	p9.trigger_special_effect("disco_beat")
	t._check(p9.hp > 850.0 and p9.coffee_time > 0.0 and bool(p9.active_aura.get("active")), "Ronald 'Subir el Beat' cura, da velocidad y activa RonaldAura")
	var hp_c9_0 := opp9.hp
	p9.start_attack("sa")
	await t._frames(40)
	t._check(opp9.hp < hp_c9_0, "Ronald 'Onda Groove' impacta al rival (%.0f -> %.0f)" % [hp_c9_0, opp9.hp])
	var hp_c9_1 := opp9.hp
	p9.start_attack("sd")
	await t._frames(20)
	opp9.position.x = p9.position.x + 190.0
	await t._frames(15)
	t._check(opp9.hp < hp_c9_1, "Ronald 'Pista Electrizante' detona y lanza al rival (%.0f -> %.0f)" % [hp_c9_1, opp9.hp])
	p9.meter = 100.0
	p9.start_domain()
	t._check(p9.domain_on and bool(p9.active_aura.get("active")) and p9.rig.sprite_frames == p9._domain_frames, "Dominio de Ronald 'Fiebre Disco 80s' activa Transformación 80s")
	p9.end_domain()
	t._check(not p9.domain_on and p9.transform_time > 0.0 and p9.rig.sprite_frames == p9._domain_frames, "Ronald mantiene su Transformación Disco 80s tras acabar el dominio (%.1fs)" % p9.transform_time)
	t._check(not MatchIntro.find_intro_video("ronald").is_empty() and not MatchIntro.find_domain_video("ronald").is_empty() and not MatchIntro.find_fatality_video("ronald").is_empty(), "Videos de Ronald instalados (intro, domain, fatality .ogv)")
	m_ron.mode = m_ron.M.FINISH
	opp9.visible = true
	await m_ron._do_fatality(p9, opp9)
	t._check(not opp9.visible and int(m_ron.mode) == m_ron.M.OVER, "Fatality de Ronald 'Último Baile Mortal' completa")
	# --- Parry y Choque de Proyectiles ---
	m_ron.mode = m_ron.M.FIGHT
	p9.reset_round(-120.0, 1)
	opp9.reset_round(120.0, -1)
	p9.active = true
	opp9.active = true
	opp9.visible = true
	opp9.is_cpu = true
	opp9._ai_block = true
	opp9._parry_window = 0.12
	opp9.meter = 0.0
	var hp_parry_before := opp9.hp
	opp9.take_hit(p9, p9.data.moves["heavy"])
	t._check(opp9.hp == hp_parry_before and opp9.meter == 15.0 and opp9.state == Fighter.S.BLOCKSTUN, "Bloqueo perfecto (Parry) anula daño y suma +15 de barra")
	opp9._ai_block = false
	opp9.is_cpu = false
	# Bloqueo del combo inicial de Dominio contra CPU (consume energía del jugador)
	opp9.is_cpu = true
	p9.is_cpu = false
	p9._ai_block = true
	p9.meter = 60.0
	var hp_dom_blk_before := p9.hp
	await opp9.run_domain_combo()
	var dmg_blocked := hp_dom_blk_before - p9.hp
	t._check(dmg_blocked > 0.0 and dmg_blocked < 130.0 and p9.meter < 60.0 and p9.state == Fighter.S.BLOCKSTUN, "Bloqueo durante combo inicial de Dominio reduce el daño (%.1f), gasta energía (60 -> %.0f) y evita lanzamiento" % [dmg_blocked, p9.meter])
	p9._ai_block = false
	opp9.is_cpu = false
	# Evasión de primer combo si el rival mira al lado contrario al activar Dominio
	m_ron.mode = m_ron.M.FIGHT
	p9.reset_round(-120.0, -1)
	opp9.reset_round(120.0, -1)
	p9.active = true
	opp9.active = true
	p9.meter = 100.0
	var opp_hp_whiff := opp9.hp
	m_ron._on_domain_requested(p9)
	await t.create_timer(4.2).timeout
	t._check(p9.domain_on and opp9.hp == opp_hp_whiff and opp9.state == Fighter.S.IDLE, "Activar Dominio mirando al lado contrario activa el Dominio sin agarrar el combo inicial")
	p9.end_domain()
	await t.create_timer(0.55).timeout
	# Regresión: CPU con _ai_block y tp_evade_win residuales NO bloquea ni evade el combo de Dominio del jugador
	m_ron.mode = m_ron.M.FIGHT
	p9.reset_round(-120.0, 1)
	opp9.reset_round(120.0, -1)
	p9.is_cpu = false
	opp9.is_cpu = true
	opp9._ai_block = true
	opp9.tp_evade_win = 0.25
	opp9.ghost = false
	opp9.combo_taken = 6
	p9.active = true
	opp9.active = true
	p9.meter = 100.0
	var opp_hp_before_cpu_dom := opp9.hp
	m_ron._on_domain_requested(p9)
	while m_ron._domain_busy:
		await t._frames(2)
	t._check(p9.domain_on and opp9.hp < opp_hp_before_cpu_dom and not opp9._ai_block, "CPU con bloqueo/tp residual recibe el combo inicial de Dominio del jugador")
	opp9.is_cpu = false
	p9.end_domain()
	await t.create_timer(0.55).timeout
	p9.reset_round(-120.0, 1)
	opp9.reset_round(120.0, -1)
	p9.active = true
	opp9.active = true
	p9.start_attack("sa")
	opp9.start_attack("sa")
	await t._frames(30)
	t._check(t.get_nodes_in_group("projectiles").is_empty(), "Choque de proyectiles (Clash) destruye ambos proyectiles en el aire")
	m_ron.queue_free()
	await t._frames(3)

	# --- Miguel Transformación en 2 Capas (Miguel Mago + Diosa Amor) ---
	gs.p1_id = "c4"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_mig: Node = load("res://scenes/match.tscn").instantiate()
	m_mig.skip_intro = true
	t.root.add_child(m_mig)
	await t._frames(100)
	var pmig: Fighter = m_mig.f1
	pmig.meter = 100.0
	m_mig._on_domain_requested(pmig)
	await t._frames(20)
	t._check(int(m_mig.mode) == m_mig.M.DOMAIN and pmig.rig.sprite_frames == pmig._domain_frames and pmig.goddess_rig != null and pmig.goddess_rig.visible, "Miguel inicia el combo de dominio ya transformado con Diosa Amor visible")
	await t.create_timer(4.6).timeout
	t._check(pmig.domain_on and pmig.rig.sprite_frames == pmig._domain_frames and pmig.goddess_rig.visible, "Miguel carga miguel_domain y muestra Diosa Amor flotante")
	pmig.state = Fighter.S.HITSTUN
	pmig._sync_rig()
	t._check(not pmig.goddess_rig.visible, "Diosa Amor se oculta cuando Miguel entra en HITSTUN")
	pmig.state = Fighter.S.IDLE
	pmig.end_domain()
	t._check(not pmig.domain_on and pmig.transform_time > 0.0 and pmig.transform_time <= 5.0 and pmig.rig.sprite_frames == pmig._domain_frames and bool(pmig.active_aura.get("active")), "Miguel mantiene Transformación Arcano + Diosa tras acabar el dominio (5.0s)")
	t._check(not MatchIntro.find_domain_video("miguel").is_empty() and not MatchIntro.find_fatality_video("miguel", true).is_empty(), "Videos de Miguel transformado instalados (domain, fatality_domain .ogv)")
	m_mig.queue_free()
	await t._frames(3)

	# --- Fabian ("El Relajado", c10: Aura separada + Mugetsu) ---
	gs.p1_id = "c10"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_fab: Node = load("res://scenes/match.tscn").instantiate()
	m_fab.skip_intro = true
	t.root.add_child(m_fab)
	await t._frames(100)
	var pfab: Fighter = m_fab.f1
	var oppf: Fighter = m_fab.f2
	pfab.position.x = -120.0
	oppf.position.x = 120.0
	t._check(pfab.rig != null and pfab._domain_frames != null and pfab.active_aura != null, "Fabian carga sprites base, Transformación Mugetsu y FabianAura separada")
	pfab.hp = 850.0
	pfab.trigger_special_effect("fabian_zen")
	t._check(pfab.hp > 850.0 and pfab.coffee_time > 0.0 and bool(pfab.active_aura.get("active")) and not pfab.is_aura_domain_mode(), "Fabian 'Arquitectura Zen' cura, da velocidad y activa FabianAura base encima")
	var hp_f0 := oppf.hp
	pfab.start_attack("sa")
	await t._frames(40)
	t._check(oppf.hp < hp_f0, "Fabian 'Nodo Matriz' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_f0, oppf.hp])
	var hp_f1 := oppf.hp
	pfab.start_attack("sd")
	await t._frames(15)
	oppf.position.x = pfab.position.x + 190.0
	await t._frames(20)
	t._check(oppf.hp < hp_f1, "Fabian 'Arquitectura de Variables' trampa detona y lanza al rival (%.0f -> %.0f)" % [hp_f1, oppf.hp])
	pfab.meter = 100.0
	pfab.start_domain()
	t._check(pfab.domain_on and bool(pfab.active_aura.get("active")) and pfab.is_aura_domain_mode() and pfab.rig.sprite_frames == pfab._domain_frames, "Dominio de Fabian 'Arquitectura Final: Mugetsu' activa Transformación y aura Mugetsu")
	pfab.end_domain()
	t._check(not pfab.domain_on and pfab.transform_time > 0.0 and pfab.rig.sprite_frames == pfab._domain_frames and pfab.is_aura_domain_mode(), "Fabian mantiene Transformación Mugetsu tras acabar dominio (%.1fs)" % pfab.transform_time)
	t._check(not MatchIntro.find_intro_video("fabian").is_empty() and not MatchIntro.find_domain_video("fabian").is_empty() and not MatchIntro.find_fatality_video("fabian", false).is_empty() and not MatchIntro.find_fatality_video("fabian", true).is_empty(), "Videos de Fabian instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_fab.mode = m_fab.M.FINISH
	oppf.visible = true
	await m_fab._do_fatality(pfab, oppf)
	t._check(not oppf.visible and int(m_fab.mode) == m_fab.M.OVER, "Fatality de Fabian 'Cero Absoluto: Mugetsu' completa")
	m_fab.queue_free()
	await t._frames(3)

	# --- Santiago ("El Titán del Hierro", c11: Toji/Titán + aura y objetos separados) ---
	gs.p1_id = "c11"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_san: Node = load("res://scenes/match.tscn").instantiate()
	m_san.skip_intro = true
	t.root.add_child(m_san)
	await t._frames(100)
	var psan: Fighter = m_san.f1
	var oppsan: Fighter = m_san.f2
	psan.position.x = -120.0
	oppsan.position.x = 120.0
	t._check(psan.rig != null and psan._domain_frames != null and psan.active_aura != null and psan.active_aura.z_index == -1, "Santiago carga sprites base, Transformación Titán y SantiagoAura detrás del sprite")
	psan.hp = 900.0
	psan.trigger_special_effect("santiago_preworkout")
	t._check(psan.hp > 900.0 and psan.coffee_time > 0.0 and bool(psan.active_aura.get("active")) and not psan.is_aura_domain_mode(), "Santiago 'Pre-Entreno' cura, da velocidad y activa SantiagoAura base detrás")
	var hp_s0 := oppsan.hp
	psan.start_attack("sa")
	await t._frames(40)
	t._check(oppsan.hp < hp_s0, "Santiago 'Disco de 45 lb' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_s0, oppsan.hp])
	var hp_s1 := oppsan.hp
	psan.start_attack("sd")
	await t._frames(15)
	oppsan.position.x = psan.position.x + 190.0
	await t._frames(20)
	t._check(oppsan.hp < hp_s1, "Santiago 'Récord Personal' trampa detona y lanza al rival (%.0f -> %.0f)" % [hp_s1, oppsan.hp])
	psan.meter = 100.0
	psan.start_domain()
	t._check(psan.domain_on and bool(psan.active_aura.get("active")) and psan.is_aura_domain_mode() and psan.rig.sprite_frames == psan._domain_frames, "Dominio de Santiago 'Templo del Hierro' activa Transformación Toji/Titán y aura")
	psan.end_domain()
	t._check(not psan.domain_on and psan.transform_time > 0.0 and psan.rig.sprite_frames == psan._domain_frames and psan.is_aura_domain_mode(), "Santiago mantiene Transformación Titán tras acabar dominio (%.1fs)" % psan.transform_time)
	t._check(not MatchIntro.find_intro_video("santiago").is_empty() and not MatchIntro.find_domain_video("santiago").is_empty() and not MatchIntro.find_fatality_video("santiago", false).is_empty() and not MatchIntro.find_fatality_video("santiago", true).is_empty(), "Videos de Santiago instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_san.mode = m_san.M.FINISH
	oppsan.visible = true
	await m_san._do_fatality(psan, oppsan)
	t._check(not oppsan.visible and int(m_san.mode) == m_san.M.OVER, "Fatality de Santiago 'Impacto Sísmico: PR Máximo' completa")
	m_san.queue_free()
	await t._frames(3)

	# --- Borrego ("El Ángel Perezoso", c12: Ángel Sereno + aura/alas separadas) ---
	gs.p1_id = "c12"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_bor: Node = load("res://scenes/match.tscn").instantiate()
	m_bor.skip_intro = true
	t.root.add_child(m_bor)
	await t._frames(100)
	var pbor: Fighter = m_bor.f1
	var oppbor: Fighter = m_bor.f2
	pbor.position.x = -120.0
	oppbor.position.x = 120.0
	t._check(pbor.rig != null and pbor._domain_frames != null and pbor.active_aura != null and pbor.active_aura.z_index == -1, "Borrego carga sprites base, Transformación Serafín y BorregoAura detrás del sprite")
	pbor.hp = 900.0
	pbor.trigger_special_effect("borrego_siesta")
	t._check(pbor.hp > 900.0 and pbor.coffee_time > 0.0 and bool(pbor.active_aura.get("active")) and not pbor.is_aura_domain_mode(), "Borrego 'Siesta Estratégica' cura, da velocidad y activa BorregoAura base detrás")
	var hp_b0 := oppbor.hp
	pbor.start_attack("sa")
	await t._frames(40)
	t._check(oppbor.hp < hp_b0, "Borrego 'Pluma Celestial' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_b0, oppbor.hp])
	var hp_b1 := oppbor.hp
	pbor.start_attack("sd")
	await t._frames(15)
	oppbor.position.x = pbor.position.x + 190.0
	await t._frames(20)
	t._check(oppbor.hp < hp_b1, "Borrego 'Sello Celestial' trampa detona y lanza al rival (%.0f -> %.0f)" % [hp_b1, oppbor.hp])
	pbor.meter = 100.0
	pbor.start_domain()
	t._check(pbor.domain_on and bool(pbor.active_aura.get("active")) and pbor.is_aura_domain_mode() and pbor.rig.sprite_frames == pbor._domain_frames, "Dominio de Borrego 'Santuario del Séptimo Descanso' activa Ángel Sereno y alas aura")
	pbor.end_domain()
	t._check(not pbor.domain_on and pbor.transform_time > 0.0 and pbor.rig.sprite_frames == pbor._domain_frames and pbor.is_aura_domain_mode(), "Borrego mantiene Transformación Serafín tras acabar dominio (%.1fs)" % pbor.transform_time)
	t._check(not MatchIntro.find_intro_video("borrego").is_empty() and not MatchIntro.find_domain_video("borrego").is_empty() and not MatchIntro.find_fatality_video("borrego", false).is_empty() and not MatchIntro.find_fatality_video("borrego", true).is_empty(), "Videos de Borrego instalados (intro, domain, fatality, fatality_domain .ogv)")
	pbor.meter = 40.0
	m_bor._on_domain_requested(pbor)
	t._check(not pbor.domain_on and not bool(m_bor._domain_busy), "Guard de Dominio rechaza activar si barra < 100%%")
	pbor.meter = 100.0
	oppbor.domain_on = true
	m_bor._on_domain_requested(pbor)
	t._check(not pbor.domain_on and not bool(m_bor._domain_busy), "Guard de Dominio rechaza activar dentro de otro Dominio")
	oppbor.domain_on = false
	pbor.hp = 0.0
	m_bor._on_domain_requested(pbor)
	t._check(not bool(m_bor._domain_busy), "Guard de Dominio rechaza activar si el luchador ya está en 0 HP")
	pbor.hp = 10.0
	pbor.state = Fighter.S.IDLE
	oppbor.start_attack("sa")
	await t._frames(8)
	m_bor._on_domain_requested(pbor)
	await t._frames(2)
	var proj_cleared := true
	for pr in t.get_nodes_in_group("projectiles"):
		if is_instance_valid(pr) and not pr.is_queued_for_deletion():
			proj_cleared = false
	pbor.take_hit(oppbor, oppbor.data.moves["heavy"])
	var invuln_ok: bool = (bool(m_bor._domain_busy) and pbor.domain_invuln and is_equal_approx(pbor.hp, 10.0) and proj_cleared)
	while m_bor._domain_busy:
		await t._frames(2)
	pbor.end_domain()
	pbor.transform_time = 0.0
	pbor.domain_invuln = false
	m_bor.domain_stage.visible = false
	m_bor.stage.visible = true
	m_bor.overlay.color = Color(0, 0, 0, 0)
	oppbor.hp = oppbor.data.max_hp
	t._check(invuln_ok, "Al activar Dominio limpia proyectiles e invulnerabiliza al usuario para evitar muerte buggeada")
	m_bor.mode = m_bor.M.FINISH
	oppbor.visible = true
	await m_bor._do_fatality(pbor, oppbor)
	t._check(not oppbor.visible and int(m_bor.mode) == m_bor.M.OVER, "Fatality de Borrego 'Juicio del Descanso' completa")
	m_bor.queue_free()
	await t._frames(3)

	# --- Wilson, Sergio, Miss English y Rrota (c13-c16: Versus + Arcade únicamente, excluidos de Modo Historia) ---
	var story_ids := []
	for sc_c: CharacterData in Roster.get_story_roster():
		story_ids.append(sc_c.id)
	t._check(Roster.get_all().size() == 19 and story_ids.size() == 12 and not ("c13" in story_ids) and not ("c14" in story_ids) and not ("c15" in story_ids) and not ("c16" in story_ids) and not ("c17" in story_ids) and not ("c18" in story_ids) and not ("c19" in story_ids), "Wilson (c13)..La Entrega Final (c19) entran en plantel general (19) pero quedan fuera de Modo Historia (12)")
	gs.p1_id = "c13"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_wil: Node = load("res://scenes/match.tscn").instantiate()
	m_wil.skip_intro = true
	t.root.add_child(m_wil)
	await t._frames(100)
	var pwil: Fighter = m_wil.f1
	var oppwil: Fighter = m_wil.f2
	pwil.position.x = -120.0
	oppwil.position.x = 120.0
	t._check(pwil.rig != null and pwil._domain_frames != null and pwil.active_aura != null and pwil.active_aura.z_index == -1 and pwil._base_frames.has_animation("throw") and pwil._domain_frames.has_animation("throw"), "Wilson carga sprites base, Transformación Cumbre, throw y WilsonAura detrás del sprite")
	pwil.hp = 900.0
	pwil.trigger_special_effect("wilson_segundo_aire")
	t._check(pwil.hp > 900.0 and pwil.coffee_time > 0.0 and bool(pwil.active_aura.get("active")) and not pwil.is_aura_domain_mode(), "Wilson 'Segundo Aire' cura, da velocidad y activa WilsonAura base detrás")
	var hp_w0 := oppwil.hp
	pwil.start_attack("sa")
	await t._frames(40)
	t._check(oppwil.hp < hp_w0, "Wilson '¡Sin Excusas!' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_w0, oppwil.hp])
	var hp_w1 := oppwil.hp
	pwil.start_attack("sd")
	await t._frames(15)
	oppwil.position.x = pwil.position.x + 190.0
	await t._frames(20)
	t._check(oppwil.hp < hp_w1, "Wilson '¡Fuera Caretas!' trampa detona y lanza al rival (%.0f -> %.0f)" % [hp_w1, oppwil.hp])
	pwil.meter = 100.0
	pwil.start_domain()
	t._check(pwil.domain_on and bool(pwil.active_aura.get("active")) and pwil.is_aura_domain_mode() and pwil.rig.sprite_frames == pwil._domain_frames and ResourceLoader.exists("res://assets/stages/wilson_domain/sky.png") and ResourceLoader.exists("res://assets/stages/wilson_domain/floor.png"), "Dominio de Wilson 'Cumbre Sin Caretas' activa transformación, aura y escenario andino")
	pwil.end_domain()
	t._check(not pwil.domain_on and pwil.transform_time > 0.0 and pwil.rig.sprite_frames == pwil._domain_frames and pwil.is_aura_domain_mode(), "Wilson mantiene Transformación Cumbre tras acabar dominio (%.1fs)" % pwil.transform_time)
	t._check(not MatchIntro.find_intro_video("wilson").is_empty() and not MatchIntro.find_domain_video("wilson").is_empty() and not MatchIntro.find_fatality_video("wilson", false).is_empty() and not MatchIntro.find_fatality_video("wilson", true).is_empty(), "Videos de Wilson instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_wil.mode = m_wil.M.FINISH
	oppwil.visible = true
	await m_wil._do_fatality(pwil, oppwil)
	t._check(not oppwil.visible and int(m_wil.mode) == m_wil.M.OVER, "Fatality de Wilson 'Avalancha Sin Filtros' completa")
	m_wil.queue_free()
	await t._frames(3)

	# --- Sergio ("Gótico Neón 39", c14) ---
	gs.p1_id = "c14"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_ser: Node = load("res://scenes/match.tscn").instantiate()
	m_ser.skip_intro = true
	t.root.add_child(m_ser)
	await t._frames(100)
	var pser: Fighter = m_ser.f1
	var oppser: Fighter = m_ser.f2
	pser.position.x = -120.0
	oppser.position.x = 120.0
	t._check(pser.rig != null and pser._domain_frames != null and pser.active_aura != null and pser.active_aura.z_index == -1 and pser._base_frames.has_animation("throw") and pser._domain_frames.has_animation("throw"), "Sergio carga sprites base, Transformación Gótico Neón 39, throw y SergioAura detrás del sprite")
	pser.hp = 900.0
	pser.trigger_special_effect("sergio_playlist")
	t._check(pser.hp > 900.0 and pser.coffee_time > 0.0 and bool(pser.active_aura.get("active")) and not pser.is_aura_domain_mode(), "Sergio 'Playlist Aesthetic' cura, da velocidad y activa SergioAura base detrás")
	var hp_sr0 := oppser.hp
	pser.start_attack("sa")
	await t._frames(40)
	t._check(oppser.hp < hp_sr0, "Sergio 'Frecuencia 39' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_sr0, oppser.hp])
	var hp_sr1 := oppser.hp
	pser.start_attack("sd")
	await t._frames(15)
	oppser.position.x = pser.position.x + 190.0
	await t._frames(20)
	t._check(oppser.hp < hp_sr1, "Sergio 'Sello Sintético' trampa detona y lanza al rival (%.0f -> %.0f)" % [hp_sr1, oppser.hp])
	pser.meter = 100.0
	pser.start_domain()
	t._check(pser.domain_on and bool(pser.active_aura.get("active")) and pser.is_aura_domain_mode() and pser.rig.sprite_frames == pser._domain_frames and ResourceLoader.exists("res://assets/stages/sergio_domain/sky.png") and ResourceLoader.exists("res://assets/stages/sergio_domain/floor.png"), "Dominio de Sergio 'Catedral Sintética 39' activa transformación, aura y escenario")
	pser.end_domain()
	t._check(not pser.domain_on and pser.transform_time > 0.0 and pser.rig.sprite_frames == pser._domain_frames and pser.is_aura_domain_mode(), "Sergio mantiene Transformación Gótico Neón 39 tras acabar dominio (%.1fs)" % pser.transform_time)
	t._check(not MatchIntro.find_intro_video("sergio").is_empty() and not MatchIntro.find_domain_video("sergio").is_empty() and not MatchIntro.find_fatality_video("sergio", false).is_empty() and not MatchIntro.find_fatality_video("sergio", true).is_empty(), "Videos de Sergio instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_ser.mode = m_ser.M.FINISH
	oppser.visible = true
	await m_ser._do_fatality(pser, oppser)
	t._check(not oppser.visible and int(m_ser.mode) == m_ser.M.OVER, "Fatality de Sergio 'Réquiem 39' completa")
	m_ser.queue_free()
	await t._frames(3)

	# --- Miss English ("Queen of English", c15) ---
	gs.p1_id = "c15"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_me: Node = load("res://scenes/match.tscn").instantiate()
	m_me.skip_intro = true
	t.root.add_child(m_me)
	await t._frames(100)
	var pme: Fighter = m_me.f1
	var oppme: Fighter = m_me.f2
	pme.position.x = -120.0
	oppme.position.x = 120.0
	t._check(pme.rig != null and pme._domain_frames != null and pme.active_aura != null and pme.active_aura.z_index == -1 and pme._base_frames.has_animation("throw") and pme._domain_frames.has_animation("throw"), "Miss English carga sprites base, Transformación Queen of English, throw y MissEnglishAura detrás")
	pme.hp = 900.0
	pme.trigger_special_effect("miss_english_break")
	t._check(pme.hp > 900.0 and pme.coffee_time > 0.0 and bool(pme.active_aura.get("active")) and not pme.is_aura_domain_mode(), "Miss English 'Break Time!' cura, da velocidad y activa MissEnglishAura base detrás")
	var hp_me0 := oppme.hp
	pme.start_attack("sa")
	await t._frames(40)
	t._check(oppme.hp < hp_me0, "Miss English '¡Verb To Be!' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_me0, oppme.hp])
	var hp_me1 := oppme.hp
	pme.start_attack("sd")
	await t._frames(15)
	oppme.position.x = pme.position.x + 190.0
	await t._frames(20)
	t._check(oppme.hp < hp_me1, "Miss English 'Pop Quiz!' trampa detona y lanza al rival (%.0f -> %.0f)" % [hp_me1, oppme.hp])
	pme.meter = 100.0
	pme.start_domain()
	t._check(pme.domain_on and bool(pme.active_aura.get("active")) and pme.is_aura_domain_mode() and pme.rig.sprite_frames == pme._domain_frames and ResourceLoader.exists("res://assets/stages/miss_english_domain/sky.png") and ResourceLoader.exists("res://assets/stages/miss_english_domain/floor.png"), "Dominio de Miss English 'London Classroom' activa transformación, aura y escenario")
	pme.end_domain()
	t._check(not pme.domain_on and pme.transform_time > 0.0 and pme.rig.sprite_frames == pme._domain_frames and pme.is_aura_domain_mode(), "Miss English mantiene Transformación Queen of English tras acabar dominio (%.1fs)" % pme.transform_time)
	t._check(not MatchIntro.find_intro_video("miss_english").is_empty() and not MatchIntro.find_domain_video("miss_english").is_empty() and not MatchIntro.find_fatality_video("miss_english", false).is_empty() and not MatchIntro.find_fatality_video("miss_english", true).is_empty(), "Videos de Miss English instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_me.mode = m_me.M.FINISH
	oppme.visible = true
	await m_me._do_fatality(pme, oppme)
	t._check(not oppme.visible and int(m_me.mode) == m_me.M.OVER, "Fatality de Miss English 'Final Oral Exam!' completa")
	m_me.queue_free()
	await t._frames(3)

	# --- Rrota ("Cero Absoluto", c16) ---
	t._check(Roster.get_all().size() == 19 and Roster.get_story_roster().size() == 12, "Roster incluye 19 luchadores (c13..c19 fuera de Modo Historia)")
	gs.p1_id = "c16"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_rr: Node = load("res://scenes/match.tscn").instantiate()
	m_rr.skip_intro = true
	t.root.add_child(m_rr)
	await t._frames(100)
	var prr: Fighter = m_rr.f1
	var opprr: Fighter = m_rr.f2
	prr.position.x = -120.0
	opprr.position.x = 120.0
	t._check(prr.rig != null and prr._domain_frames != null and prr.active_aura != null and prr.active_aura.z_index == -1 and prr._base_frames.has_animation("throw") and prr._domain_frames.has_animation("throw"), "Rrota carga sprites base, Transformación Cero Absoluto, throw y RrotaAura detrás")
	prr.hp = 900.0
	prr.trigger_special_effect("rrota_sangre_fria")
	t._check(prr.hp > 900.0 and prr.coffee_time > 0.0 and bool(prr.active_aura.get("active")) and not prr.is_aura_domain_mode(), "Rrota 'Sangre Fría' cura, da velocidad y activa RrotaAura base detrás")
	var hp_rr0: float = opprr.hp
	opprr.slow_time = 0.0
	prr.start_attack("sa")
	await t._frames(40)
	t._check(opprr.hp < hp_rr0 and opprr.slow_time > 0.0, "Rrota 'Lanza de Escarcha' proyectil separado impacta y ralentiza al rival (%.0f -> %.0f, slow %.1fs)" % [hp_rr0, opprr.hp, opprr.slow_time])
	opprr.slow_time = 0.0
	var hp_rr1: float = opprr.hp
	prr.start_attack("sd")
	await t._frames(15)
	opprr.position.x = prr.position.x + 190.0
	await t._frames(20)
	t._check(opprr.hp < hp_rr1, "Rrota 'Sello Glaciar' trampa detona, ralentiza y lanza al rival (%.0f -> %.0f)" % [hp_rr1, opprr.hp])
	prr.meter = 100.0
	prr.start_domain()
	t._check(prr.domain_on and bool(prr.active_aura.get("active")) and prr.is_aura_domain_mode() and prr.rig.sprite_frames == prr._domain_frames and ResourceLoader.exists("res://assets/stages/rrota_domain/sky.png") and ResourceLoader.exists("res://assets/stages/rrota_domain/floor.png"), "Dominio de Rrota 'Cero Absoluto' activa transformación, aura y escenario")
	prr.end_domain()
	t._check(not prr.domain_on and prr.transform_time > 0.0 and prr.rig.sprite_frames == prr._domain_frames and prr.is_aura_domain_mode(), "Rrota mantiene Transformación Cero Absoluto tras acabar dominio (%.1fs)" % prr.transform_time)
	t._check(not MatchIntro.find_intro_video("rrota").is_empty() and not MatchIntro.find_domain_video("rrota").is_empty() and not MatchIntro.find_fatality_video("rrota", false).is_empty() and not MatchIntro.find_fatality_video("rrota", true).is_empty(), "Videos de Rrota instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_rr.mode = m_rr.M.FINISH
	opprr.visible = true
	await m_rr._do_fatality(prr, opprr)
	t._check(not opprr.visible and int(m_rr.mode) == m_rr.M.OVER, "Remate de Rrota 'Escultura de Cero Absoluto' completa")
	m_rr.queue_free()
	await t._frames(3)

	# --- El Parcial ("Corte Final", c17) ---
	gs.p1_id = "c17"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_ep: Node = load("res://scenes/match.tscn").instantiate()
	m_ep.skip_intro = true
	t.root.add_child(m_ep)
	await t._frames(100)
	var pep: Fighter = m_ep.f1
	var oppep: Fighter = m_ep.f2
	pep.position.x = -120.0
	oppep.position.x = 120.0
	t._check(pep.rig != null and pep._domain_frames != null and pep.active_aura != null and pep.active_aura.z_index == -1 and pep._base_frames.has_animation("throw") and pep._domain_frames.has_animation("throw"), "El Parcial carga sprites base, Transformación Corte Final, throw y ElParcialAura detrás")
	pep.hp = 900.0
	pep.trigger_special_effect("parcial_tiempo")
	t._check(pep.hp > 900.0 and pep.coffee_time > 0.0 and bool(pep.active_aura.get("active")) and not pep.is_aura_domain_mode(), "El Parcial 'Falta Media Hora' cura, da velocidad y activa ElParcialAura base detrás")
	var hp_ep0: float = oppep.hp
	pep.start_attack("sa")
	await t._frames(40)
	t._check(oppep.hp < hp_ep0, "El Parcial '¡Hoja en Rojo!' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_ep0, oppep.hp])
	oppep.slow_time = 0.0
	var hp_ep1: float = oppep.hp
	pep.start_attack("sb")
	await t._frames(40)
	t._check(oppep.hp < hp_ep1 and oppep.slow_time > 0.0, "El Parcial '¡Reprobado!' sello carmesí impacta y ralentiza al rival (%.0f -> %.0f, slow %.1fs)" % [hp_ep1, oppep.hp, oppep.slow_time])
	var hp_ep2: float = oppep.hp
	pep.start_attack("sd")
	await t._frames(15)
	oppep.position.x = pep.position.x + 190.0
	await t._frames(20)
	t._check(oppep.hp < hp_ep2, "El Parcial 'Tiempo Agotado' trampa de reloj detona y lanza al rival (%.0f -> %.0f)" % [hp_ep2, oppep.hp])
	pep.meter = 100.0
	pep.start_domain()
	t._check(pep.domain_on and bool(pep.active_aura.get("active")) and pep.is_aura_domain_mode() and pep.rig.sprite_frames == pep._domain_frames and ResourceLoader.exists("res://assets/stages/el_parcial_domain/sky.png") and ResourceLoader.exists("res://assets/stages/el_parcial_domain/floor.png"), "Dominio de El Parcial 'Aula 404 · Corte Final' activa transformación, aura y escenario")
	pep.end_domain()
	t._check(not pep.domain_on and pep.transform_time > 0.0 and pep.rig.sprite_frames == pep._domain_frames and pep.is_aura_domain_mode(), "El Parcial mantiene Transformación Corte Final tras acabar dominio (%.1fs)" % pep.transform_time)
	t._check(not MatchIntro.find_intro_video("el_parcial").is_empty() and not MatchIntro.find_domain_video("el_parcial").is_empty() and not MatchIntro.find_fatality_video("el_parcial", false).is_empty() and not MatchIntro.find_fatality_video("el_parcial", true).is_empty(), "Videos de El Parcial instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_ep.mode = m_ep.M.FINISH
	oppep.visible = true
	await m_ep._do_fatality(pep, oppep)
	t._check(not oppep.visible and int(m_ep.mode) == m_ep.M.OVER, "Remate de El Parcial 'Sentencia de Aula 404' completa")
	m_ep.queue_free()
	await t._frames(3)

	# --- El Bug ("Kernel Panic 0x00", c18) ---
	gs.p1_id = "c18"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_bug: Node = load("res://scenes/match.tscn").instantiate()
	m_bug.skip_intro = true
	t.root.add_child(m_bug)
	await t._frames(100)
	var pbug: Fighter = m_bug.f1
	var oppbug: Fighter = m_bug.f2
	pbug.position.x = -120.0
	oppbug.position.x = 120.0
	t._check(pbug.rig != null and pbug._domain_frames != null and pbug.active_aura != null and pbug.active_aura.z_index == -1 and pbug._base_frames.has_animation("throw") and pbug._domain_frames.has_animation("throw"), "El Bug carga sprites base, Transformación Kernel Panic 0x00, throw y ElBugAura detrás")
	pbug.hp = 890.0
	pbug.trigger_special_effect("bug_hotfix")
	t._check(pbug.hp > 890.0 and pbug.coffee_time > 0.0 and bool(pbug.active_aura.get("active")) and not pbug.is_aura_domain_mode(), "El Bug 'Hotfix Overclock' cura, da velocidad y activa ElBugAura base detrás")
	var hp_bug0: float = oppbug.hp
	pbug.start_attack("sa")
	await t._frames(40)
	t._check(oppbug.hp < hp_bug0, "El Bug '¡NullPointer!' proyectil cubo ERR/404 impacta al rival (%.0f -> %.0f)" % [hp_bug0, oppbug.hp])
	oppbug.meter = 100.0
	var hp_bug1: float = oppbug.hp
	pbug.start_attack("sb")
	await t._frames(40)
	t._check(oppbug.hp < hp_bug1 and oppbug.meter <= 92.5, "El Bug '¡Stack Overflow!' orbe FATAL impacta y quema barra rival (%.0f -> %.0f, meter %.1f)" % [hp_bug1, oppbug.hp, oppbug.meter])
	oppbug.meter = 100.0
	var hp_bug2: float = oppbug.hp
	pbug.start_attack("sd")
	await t._frames(15)
	oppbug.position.x = pbug.position.x + 190.0
	await t._frames(20)
	t._check(oppbug.hp < hp_bug2 and oppbug.meter <= 82.5, "El Bug 'Memory Leak' trampa detona, daña y drena 18%% de barra rival (%.0f -> %.0f, meter %.1f)" % [hp_bug2, oppbug.hp, oppbug.meter])
	pbug.meter = 100.0
	pbug.start_domain()
	t._check(pbug.domain_on and bool(pbug.active_aura.get("active")) and pbug.is_aura_domain_mode() and pbug.rig.sprite_frames == pbug._domain_frames and ResourceLoader.exists("res://assets/stages/el_bug_domain/sky.png") and ResourceLoader.exists("res://assets/stages/el_bug_domain/floor.png"), "Dominio de El Bug 'Kernel Panic 0x00' activa transformación, aura y escenario")
	pbug.end_domain()
	t._check(not pbug.domain_on and pbug.transform_time > 0.0 and pbug.rig.sprite_frames == pbug._domain_frames and pbug.is_aura_domain_mode(), "El Bug mantiene Transformación Kernel Panic tras acabar dominio (%.1fs)" % pbug.transform_time)
	t._check(not MatchIntro.find_intro_video("el_bug").is_empty() and not MatchIntro.find_domain_video("el_bug").is_empty() and not MatchIntro.find_fatality_video("el_bug", false).is_empty() and not MatchIntro.find_fatality_video("el_bug", true).is_empty(), "Videos de El Bug instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_bug.mode = m_bug.M.FINISH
	oppbug.visible = true
	await m_bug._do_fatality(pbug, oppbug)
	t._check(not oppbug.visible and int(m_bug.mode) == m_bug.M.OVER, "Remate de El Bug 'Segmentation Fault' completa")
	m_bug.queue_free()
	await t._frames(3)

	# --- La Entrega Final ("00:00 · Plataforma Cerrada", c19) ---
	gs.p1_id = "c19"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_ef: Node = load("res://scenes/match.tscn").instantiate()
	m_ef.skip_intro = true
	t.root.add_child(m_ef)
	await t._frames(100)
	var pef: Fighter = m_ef.f1
	var oppef: Fighter = m_ef.f2
	pef.position.x = -120.0
	oppef.position.x = 120.0
	t._check(pef.rig != null and pef._domain_frames != null and pef.active_aura != null and pef.active_aura.z_index == -1 and pef._base_frames.has_animation("throw") and pef._domain_frames.has_animation("throw"), "La Entrega Final carga sprites base, Transformación 00:00, throw y EntregaFinalAura detrás")
	pef.hp = 890.0
	pef.trigger_special_effect("deadline_overdrive")
	t._check(pef.hp > 890.0 and pef.coffee_time > 0.0 and bool(pef.active_aura.get("active")) and not pef.is_aura_domain_mode(), "La Entrega Final 'Prórroga 23:59' cura, da velocidad y activa EntregaFinalAura base detrás")
	var hp_ef0: float = oppef.hp
	pef.start_attack("sa")
	await t._frames(40)
	t._check(oppef.hp < hp_ef0, "La Entrega Final '¡Archivo Corrupto!' proyectil engranaje-reloj impacta al rival (%.0f -> %.0f)" % [hp_ef0, oppef.hp])
	oppef.meter = 100.0
	var hp_ef1: float = oppef.hp
	pef.start_attack("sb")
	await t._frames(40)
	t._check(oppef.hp < hp_ef1 and oppef.meter <= 92.5 and oppef.slow_time > 0.0, "La Entrega Final '¡Cierre 00:00!' impacta, quema barra y ralentiza al rival (%.0f -> %.0f, meter %.1f)" % [hp_ef1, oppef.hp, oppef.meter])
	oppef.meter = 100.0
	var hp_ef2: float = oppef.hp
	pef.start_attack("sd")
	await t._frames(15)
	oppef.position.x = pef.position.x + 190.0
	await t._frames(20)
	t._check(oppef.hp < hp_ef2 and oppef.meter <= 84.5, "La Entrega Final 'Cierre de Plataforma' trampa detona, daña y drena 16%% de barra rival (%.0f -> %.0f, meter %.1f)" % [hp_ef2, oppef.hp, oppef.meter])
	pef.meter = 100.0
	pef.start_domain()
	t._check(pef.domain_on and bool(pef.active_aura.get("active")) and pef.is_aura_domain_mode() and pef.rig.sprite_frames == pef._domain_frames and ResourceLoader.exists("res://assets/stages/entrega_final_domain/sky.jpg") and ResourceLoader.exists("res://assets/stages/entrega_final_domain/floor.png"), "Dominio de La Entrega Final '00:00 Plataforma Cerrada' activa transformación, aura y escenario")
	pef.end_domain()
	t._check(not pef.domain_on and pef.transform_time > 0.0 and pef.rig.sprite_frames == pef._domain_frames and pef.is_aura_domain_mode(), "La Entrega Final mantiene Transformación 00:00 tras acabar dominio (%.1fs)" % pef.transform_time)
	t._check(not MatchIntro.find_intro_video("entrega_final").is_empty() and not MatchIntro.find_domain_video("entrega_final").is_empty() and not MatchIntro.find_fatality_video("entrega_final", false).is_empty() and not MatchIntro.find_fatality_video("entrega_final", true).is_empty(), "Videos de La Entrega Final instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_ef.mode = m_ef.M.FINISH
	oppef.visible = true
	await m_ef._do_fatality(pef, oppef)
	t._check(not oppef.visible and int(m_ef.mode) == m_ef.M.OVER, "Remate de La Entrega Final 'Plataforma Cerrada 00:00' completa")
	m_ef.queue_free()
	await t._frames(3)
