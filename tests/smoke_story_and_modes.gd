extends RefCounted
## Sub-suite de humo: Historia, Crónicas, Cap. 12 Consejo, Guardia/Props, Torre Arcade, Co-op, BGM y Presets táctiles.


static func run(t: SceneTree) -> void:
	var gs: Node = t.root.get_node("GameState")

	# --- Modo Historia OOP: Ruta de Abner (c1) + story_hub + story_cutscene ---
	var ab_route: StoryRouteData = StoryRoutes.get_route("c1")
	t._check(ab_route != null and ab_route.get_chapter_count() == 12, "Modo Historia: ruta de Abner carga sus 12 capítulos OOP")
	var valid_chapters := true
	for i in ab_route.get_chapter_count():
		var ch: StoryChapterData = ab_route.get_chapter(i)
		if ch == null or ch.rival_id.is_empty() or ch.stage_layers.is_empty() or ch.intro_lines.is_empty():
			valid_chapters = false
	t._check(valid_chapters, "Modo Historia: los 12 capítulos de Abner tienen rival, escenario y diálogos válidos")
	var prev_story_diff: int = gs.story_difficulty
	var prev_story_prog: Dictionary = gs.story_progress.duplicate()
	gs.story_progress.clear()
	gs.story_progress["c1_d1"] = 2
	gs.story_progress["c1_d3"] = 7
	gs.story_difficulty = 1
	var diff_save_ok: bool = gs.get_story_completed("c1", 1) == 2 and gs.get_story_completed("c1", 3) == 7 and gs.get_story_completed("c1") == 2 and gs.get_story_completed("c1", 2) == 0
	t._check(diff_save_ok, "Modo Historia guarda partidas independientes por cada dificultad (Fácil vs Difícil)")
	gs.story_difficulty = 4
	var ch_cfg_ok: bool = gs.start_story_chapter("c1", 0) and gs.story_mode and gs.p1_id == "c1" and gs.p2_id == "c8" and gs.vs_cpu and gs.cpu_level == 4
	t._check(ch_cfg_ok, "GameState.start_story_chapter('c1', 0) respeta dificultad elegida y configura combate vs Carito")
	gs.story_progress = prev_story_prog
	gs.story_difficulty = prev_story_diff

	var car_route: StoryRouteData = StoryRoutes.get_route("c8")
	t._check(car_route != null and car_route.get_chapter_count() == 8, "Modo Historia: ruta de Carito carga sus 8 capítulos OOP")
	var car_valid := true
	for i in car_route.get_chapter_count():
		var ch_c: StoryChapterData = car_route.get_chapter(i)
		if ch_c == null or ch_c.rival_id.is_empty() or ch_c.stage_layers.is_empty() or ch_c.intro_lines.is_empty():
			car_valid = false
	t._check(car_valid, "Modo Historia: los 8 capítulos de Carito tienen rival, escenario y diálogos válidos")
	var car_duo_1: bool = gs.start_story_chapter("c8", 4) and gs.tag_mode and gs.p1_id == "c8" and gs.p1_partner_id == "c9" and gs.p2_id == "c2" and gs.p2_partner_id == "c4"
	var car_duo_2: bool = gs.start_story_chapter("c8", 7) and gs.tag_mode and gs.p1_id == "c8" and gs.p1_partner_id == "c1" and gs.p2_id == "c7" and gs.p2_partner_id == "c12"
	t._check(car_duo_1 and car_duo_2, "Modo Historia Carito: Cap. 5 (con Ronald) y Cap. 8 (con Abner) activan 2v2 correctamente")

	var tri_ok := true
	for tri_id: String in ["c2", "c3", "c5"]:
		var tr: StoryRouteData = StoryRoutes.get_route(tri_id)
		if tr == null or tr.get_chapter_count() != 5:
			tri_ok = false
			break
		for ci in tr.get_chapter_count():
			var tch: StoryChapterData = tr.get_chapter(ci)
			if tch == null or tch.rival_id.is_empty() or tch.stage_layers.is_empty() or tch.intro_lines.is_empty():
				tri_ok = false
	var tri_duo_ok: bool = gs.start_story_chapter("c3", 4) and gs.tag_mode and gs.p1_id == "c3" and gs.p1_partner_id == "c5" and gs.p2_id == "c7" and gs.p2_partner_id == "c10"
	tri_duo_ok = tri_duo_ok and gs.start_story_chapter("c2", 4) and gs.tag_mode and gs.p1_id == "c2" and gs.p1_partner_id == "c3" and gs.p2_id == "c7" and gs.p2_partner_id == "c10"
	tri_duo_ok = tri_duo_ok and gs.start_story_chapter("c5", 4) and gs.tag_mode and gs.p1_id == "c5" and gs.p1_partner_id == "c2" and gs.p2_id == "c7" and gs.p2_partner_id == "c10"
	t._check(tri_ok and tri_duo_ok, "Trilogía Aldana/Juls/Negro: 3 rutas de 5 caps y finales 2v2 vs Cristian+Fabián")
	gs.story_mode = false
	gs.tag_mode = false
	gs.story_route_id = "c1"
	gs.story_chapter_idx = 0

	var ss: Node = load("res://scenes/story_select.tscn").instantiate()
	t.root.add_child(ss)
	await t._frames(4)
	var ss_grid_ok: bool = ss._roster_grid.get_child_count() == 12
	ss.select_character_by_id("c4")
	ss._try_open_difficulty()
	var ss_locked_ok: bool = not bool(ss._diff_open)
	ss.select_character_by_id("c1")
	ss._on_confirm_character()
	var ss_act_ok: bool = bool(ss._act_open) and ss._act_overlay.visible and ss._act_buttons.size() == 3
	ss._close_act_modal(false)
	ss._try_open_difficulty()
	var ss_open_ok: bool = bool(ss._diff_open) and ss._diff_overlay.visible and ss._diff_buttons.size() == 4
	t._check(ss_grid_ok and ss_locked_ok and ss_act_ok and ss_open_ok, "StorySelect muestra 12 personajes, bloquea los oscurecidos sin historia y abre selector de 3 Partes + 4 dificultades para Abner")
	ss.queue_free()
	await t._frames(2)

	var sh: Node = load("res://scenes/story_hub.tscn").instantiate()
	t.root.add_child(sh)
	await t._frames(4)
	t._check(sh._road_path.get_point_count() == 12 and sh._clouds_layer.get_child_count() >= 12 and sh._title_label.text.contains("ABNER") and sh._map_viewport.offset_top == 62.0, "StoryHub limpio muestra mapa completo con 12 nodos, título de protagonista/dificultad y nubes dinámicas")
	var cloud0: Control = sh._clouds_layer.get_child(0)
	sh._center_map_on(Vector2(220, 140))
	await t._frames(2)
	var a_before: float = cloud0.modulate.a
	sh._center_map_on(Vector2(1900, 220))
	await t._frames(2)
	t._check(sh._map_canvas.position.x < -100.0 and cloud0.modulate.a > a_before, "Mapa scrolleable mueve cámara y despeja/opaca nubes dinámicamente")
	var ab_map_ok: bool = (sh._map_bg.texture != null and sh._map_bg.texture.resource_path.ends_with("story_map_bg.png") and sh._road_path.get_point_count() == 12)
	sh._select_route("c8")
	await t._frames(2)
	var car_map_ok: bool = (sh._map_bg.texture != null and sh._map_bg.texture.resource_path.ends_with("story_map_carito.png") and sh._road_path.get_point_count() == 8)
	sh._select_route("c3")
	await t._frames(2)
	var tri_map_ok: bool = (sh._map_bg.texture != null and sh._map_bg.texture.resource_path.ends_with("story_map_trio.png") and sh._road_path.get_point_count() == 5 and StoryRoutes.get_route("c2").map_texture_path == "res://assets/ui/story_map_trio.png" and StoryRoutes.get_route("c5").map_texture_path == "res://assets/ui/story_map_trio.png")
	sh._select_route("c1_p2")
	await t._frames(2)
	var ab2_route: StoryRouteData = StoryRoutes.get_route("c1_p2")
	var ab2_map_ok: bool = (sh._map_bg.texture != null and sh._map_bg.texture.resource_path.ends_with("story_map_abner_2.png") and sh._road_path.get_point_count() == 7 and ab2_route.get_protagonist_id() == "c1" and gs.start_story_chapter("c1_p2", 4) and gs.p1_id == "c1" and gs.p2_id == "c19" and gs.story_stage_layers == "res://assets/stages/story_abner_p2_entrega" and gs.start_story_chapter("c1_p2", 0) and gs.p1_id == "c1" and gs.p2_id == "c13")
	gs.story_mode = false
	gs.story_route_id = "c1"
	t._check(ab_map_ok and car_map_ok and tri_map_ok and ab2_map_ok, "StoryHub usa mapas propios para Abner P1 (12), Abner P2 (7 con c19), Carito (8) y Trío (5)")
	sh.queue_free()
	await t._frames(2)
	var all_vids_ok := ResourceLoader.exists(ab_route.ending_video_path)
	for i in ab_route.get_chapter_count():
		if not ResourceLoader.exists(ab_route.get_chapter(i).video_path):
			all_vids_ok = false
	t._check(all_vids_ok, "Los 12 videos de capítulos + ending .ogv están instalados en assets/story/videos/abner/")
	gs.start_story_chapter("c1", 0)
	var sc: Node = load("res://scenes/story_cutscene.tscn").instantiate()
	t.root.add_child(sc)
	await t._frames(4)
	t._check(bool(sc._showing_video) and sc._video_layer.visible and not sc._dialogue_layer.visible, "StoryCutscene reproduce video intro .ogv cuando está instalado")
	sc._stop_video_and_continue()
	await t._frames(2)
	t._check(not bool(sc._showing_video) and not sc._dialogue_layer.visible, "Al saltar/terminar el video avanza directo al combate sin diálogo estático")
	sc.queue_free()
	await t._frames(2)

	# --- Crónicas del Parche: Biblioteca y Cuento ilustrado de Abner ---
	var ab_book: StoryBookData = StoryBooks.get_book("c1")
	t._check(ab_book != null and not ab_book.hook.is_empty() and ab_book.get_spread_count() >= 5, "StoryBooks carga el cuento de Abner con gancho inicial y %d láminas" % (ab_book.get_spread_count() if ab_book != null else 0))
	var car_book: StoryBookData = StoryBooks.get_book("c8")
	t._check(car_book != null and not car_book.hook.is_empty() and car_book.get_spread_count() >= 4, "StoryBooks carga el cuento de Carito con gancho inicial y %d láminas" % (car_book.get_spread_count() if car_book != null else 0))
	var tri_books_ok := true
	for tb_id: String in ["c2", "c3", "c5"]:
		var tb: StoryBookData = StoryBooks.get_book(tb_id)
		if tb == null or tb.hook.is_empty() or tb.get_spread_count() < 3:
			tri_books_ok = false
	t._check(tri_books_ok, "StoryBooks carga los cuentos de Juls, Aldana y Negro con 3 láminas cada uno")
	t._check(StoryBooks.is_unlocked("c1", gs) and not StoryBooks.is_unlocked("c2", gs), "StoryBooks tiene a Abner desbloqueado para vista previa y el resto sellados")
	var sb: Node = load("res://scenes/story_books.tscn").instantiate()
	t.root.add_child(sb)
	await t._frames(4)
	var sb_shelf_ok: bool = sb._books_grid.get_child_count() == 12
	sb.select_book_by_id("c1")
	sb._try_open_selected_book()
	await t._frames(3)
	var sb_open_ok: bool = bool(sb._book_open) and int(sb._spread_idx) == 0
	sb._turn_page(1)
	await t._frames(2)
	var sb_turn_ok: bool = int(sb._spread_idx) == 1
	sb._close_book()
	await t._frames(2)
	var sb_close_ok: bool = not bool(sb._book_open)
	t._check(sb_shelf_ok and sb_open_ok and sb_turn_ok and sb_close_ok, "StoryBooks abre libro animado, pasa páginas y vuelve a la estantería")
	sb.queue_free()
	await t._frames(2)

	# --- Cap. 12 Consejo del Parche (5 jefes estilo Hollow Knight + incursiones) ---
	var ch12: StoryChapterData = ab_route.get_chapter(11)
	t._check(ch12.gauntlet_ids == ["c2", "c3", "c5", "c10", "c7"], "Cap. 12 tiene la fila exacta de 5 jefes: Juls, David, Negro, Fabian, Cristian")
	t._check(gs.start_story_chapter("c1", 11) and gs.story_gauntlet_ids.size() == 5 and gs.tag_mode, "GameState inicia Cap. 12 en modo Tag (Abner+Carito) vs 5 jefes")
	var m_g: Node = load("res://scenes/match.tscn").instantiate()
	m_g.skip_intro = true
	t.root.add_child(m_g)
	await t._frames(100)
	t._check(m_g.gauntlet != null and int(m_g.gauntlet.current_idx) == 0 and m_g.f2.data.id == "c2" and m_g.gauntlet.boss_fighters.size() == 5, "Consejo del Parche precarga 5 jefes y arranca con Juls en arena")
	var council_z_ok: bool = (m_g.gauntlet._bg.z_index < m_g.f1.z_index)
	for bf_z: Fighter in m_g.gauntlet.boss_fighters:
		if bf_z.z_index <= m_g.gauntlet._bg.z_index or bf_z.z_index != 10:
			council_z_ok = false
	t._check(council_z_ok, "Tronos del Consejo quedan detrás de P1 y todos los jefes (z_index %d < 10)" % m_g.gauntlet._bg.z_index)
	m_g.gauntlet._spawn_raid_wave(m_g, 1)
	await t._frames(6)
	var has_raid := false
	for child in m_g.get_children():
		if child is BossRaidStriker:
			has_raid = true
	t._check(has_raid, "BossRaidStriker lanza incursión telegrafiada desde el Consejo")
	# Regresión 1: KO a jefe dentro de M.DOMAIN cambia al siguiente jefe sin cortar la pelea ni dar victoria anticipada
	m_g.mode = m_g.M.DOMAIN
	var dom_swap_ok: bool = await m_g.gauntlet.handle_boss_ko(m_g, m_g.f2)
	m_g.mode = m_g.M.FIGHT
	m_g.f2.active = true
	t._check(dom_swap_ok and int(m_g.gauntlet.current_idx) == 1 and m_g.f2.data.id == "c3" and int(m_g.mode) == m_g.M.FIGHT, "Al caer Juls (incluso en Dominio) entra Aldana (David) precargado sin cortar la pelea")
	# Regresión 2: si caen Abner y Carito en Oportunidad 1, P1 tiene 2da oportunidad conservando el jefe actual (#2 David)
	m_g.f2.hp = 220.0
	m_g.teams[0][0].hp = 0.0
	m_g.teams[0][1].hp = 1.0
	m_g.active_idx[0] = 1
	m_g.f1 = m_g.teams[0][1]
	m_g.f1.tag_invuln = 0.0
	m_g.f1.take_hit(m_g.f2, m_g.f2.data.moves["heavy"])
	await t.create_timer(3.2).timeout
	t._check(int(m_g.wins[1]) == 1 and int(m_g.round_no) == 2 and int(m_g.mode) == m_g.M.FIGHT and int(m_g.gauntlet.current_idx) == 1 and m_g.f1.hp > 0.0 and is_equal_approx(m_g.f2.hp, 220.0), "Cap. 12 da 2 oportunidades a Abner+Carito y conserva el avance contra el jefe actual")
	# Regresión 3: derrotar al jefe 5/5 termina el combate en victoria
	m_g.gauntlet.current_idx = 4
	m_g.f2 = m_g.gauntlet.boss_fighters[4]
	m_g.f2.hp = 1.0
	m_g.f2.tag_invuln = 0.0
	m_g.f2.take_hit(m_g.f1, m_g.f1.data.moves["heavy"])
	await t._frames(4)
	t._check(int(m_g.wins[0]) == 2 and int(m_g.mode) == m_g.M.OVER, "Derrotar al 5to jefe cierra el Consejo del Parche en victoria")
	var btn_final_ok: bool = (m_g.hud._btn_story_next != null and m_g.hud._btn_story_next.visible and not m_g.hud._btn_revancha.visible and m_g.hud._btn_story_next.texture_normal != null and "VER FINAL" in m_g.hud._btn_story_next.tooltip_text)
	gs.story_chapter_idx = 0
	m_g._match_over(m_g.f1)
	var btn_next_ok: bool = (m_g.hud._btn_story_next != null and m_g.hud._btn_story_next.visible and not m_g.hud._btn_revancha.visible and m_g.hud._btn_story_next.texture_normal != null and "SIGUIENTE NIVEL" in m_g.hud._btn_story_next.tooltip_text)
	gs.story_chapter_idx = 11
	t._check(btn_final_ok and btn_next_ok, "Historia muestra botones estilizados 'SIGUIENTE NIVEL' entre capítulos y 'VER FINAL' tras Cap. 12")
	# Regresión flujo Siguiente nivel -> video del siguiente capítulo (.ogv) antes de pelear
	t._check(gs.start_story_chapter("c1", 1) and gs.story_cutscene_phase == "intro", "Avanzar al Cap. 2 prepara fase 'intro' con el video del capítulo")
	var sc_next: Node = load("res://scenes/story_cutscene.tscn").instantiate()
	t.root.add_child(sc_next)
	await t._frames(4)
	t._check(bool(sc_next._showing_video) and sc_next._video_layer.visible and not sc_next._dialogue_layer.visible, "Al pulsar Siguiente nivel se reproduce el video del siguiente capítulo antes del combate")
	sc_next.queue_free()
	await t._frames(2)
	gs.start_story_chapter("c1", 11)
	# Regresión 4: timeout en Cap. 12 congela y muestra menú final
	m_g.mode = m_g.M.FIGHT
	m_g.f1.active = true
	m_g.f2.active = true
	m_g.teams[0][0].hp = 120.0
	m_g.teams[0][1].hp = 80.0
	m_g.f2.hp = 500.0
	m_g._time_over()
	await t.create_timer(1.85).timeout
	var leftover_raid := false
	for child in m_g.get_children():
		if child is BossRaidStriker:
			leftover_raid = true
	t._check(int(m_g.mode) == m_g.M.OVER and not m_g.f1.active and not m_g.f2.active and not leftover_raid and m_g.hud._menu.visible, "Tiempo agotado en Cap. 12 congela luchadores, limpia incursiones y habilita botones finales")
	m_g.queue_free()
	await t._frames(3)
	gs.story_mode = false
	gs.story_gauntlet_ids.clear()

	# --- Barra de Guardia, Rompeguardia y Objetos del Escenario (1v1 y 2v2) ---
	gs.story_mode = false
	gs.tag_mode = true
	gs.vs_cpu = false
	gs.p1_id = "c1"
	gs.p2_id = "c2"
	gs.p1_partner_id = "c3"
	gs.p2_partner_id = "c4"
	gs.selected_stage_layers = "res://assets/stages/campus_cafe"
	var m_int: Node = load("res://scenes/match.tscn").instantiate()
	m_int.skip_intro = true
	t.root.add_child(m_int)
	await t.create_timer(1.65).timeout
	var f1_i: Fighter = m_int.f1
	var f2_i: Fighter = m_int.f2
	f2_i.state = Fighter.S.IDLE
	f2_i.position = Vector2(220.0, float(m_int.GROUND_Y))
	f2_i.facing = -1
	f2_i._ai_block = true
	f2_i._parry_window = 0.0
	f2_i.guard = Fighter.MAX_GUARD
	var g_hp_before := f2_i.hp
	f2_i.take_hit(f1_i, f1_i.data.moves["heavy"])
	t._check(f2_i.guard < Fighter.MAX_GUARD and f2_i.state == Fighter.S.BLOCKSTUN, "Bloqueo drena barra de guardia (%.1f)" % f2_i.guard)
	f2_i.guard = 8.0
	f2_i.state = Fighter.S.IDLE
	f2_i.take_hit(f1_i, f1_i.data.moves["heavy"])
	t._check(f2_i.state == Fighter.S.HITSTUN and is_equal_approx(f2_i.guard, Fighter.MAX_GUARD), "Guardia en 0 rompe bloqueo con aturdimiento y reinicia barra")
	f2_i.state = Fighter.S.IDLE
	f2_i.hp = g_hp_before
	f2_i._ai_block = true
	f2_i._parry_window = 0.0
	f2_i.take_hit(f1_i, f1_i.data.moves["guard_break"])
	t._check(f2_i.state == Fighter.S.HITSTUN and f2_i.hp < g_hp_before - 25.0 and f2_i.guard < Fighter.MAX_GUARD, "Ataque Rompeguardia atraviesa bloqueo y daña completo")
	f2_i._ai_block = false
	t._check(m_int._stage_props.size() == 2 and m_int._stage_props[0].state == StageInteractable.State.READY, "Versus genera 2 objetos interactivos listos en el escenario")
	var prop0: StageInteractable = m_int._stage_props[0]
	f1_i.state = Fighter.S.IDLE
	f1_i.position = Vector2(prop0.position.x, float(m_int.GROUND_Y))
	f2_i.state = Fighter.S.IDLE
	f2_i.position = Vector2(prop0.position.x + 280.0, float(m_int.GROUND_Y))
	f2_i.facing = -1
	f2_i.guard = Fighter.MAX_GUARD
	f2_i._ai_block = true
	f2_i._parry_window = 0.0
	f1_i.hit_stop = 0
	f1_i.ib.inject("interact")
	f1_i._physics_process(1.0 / 60.0)
	await t._frames(3)
	t._check(prop0.state != StageInteractable.State.READY, "Luchador recoge el objeto interactivo al pulsar interactuar")
	t._check(f1_i.state == Fighter.S.SCRIPTED and f1_i.rig != null and f1_i.rig.sprite_frames.has_animation("throw") and f1_i.scripted_anim == "throw" and f1_i.rig.animation == "throw", "Luchador reproduce animación propia 'throw' al recoger/lanzar objeto")
	await t.create_timer(0.85).timeout
	t._check(f2_i.guard <= Fighter.MAX_GUARD - 35.0 and prop0.state == StageInteractable.State.USED, "Objeto lanzado impacta guardia (-38) y queda USED hasta la siguiente ronda")
	var all_throw_ok := true
	for c_d: CharacterData in Roster.get_all():
		for dir_cand: String in [c_d.sprite_dir, c_d.sprite_dir + "_domain"]:
			var sf_t := SpriteRig.get_or_build_frames(dir_cand)
			if sf_t == null or not sf_t.has_animation("throw") or sf_t.get_frame_count("throw") != 8:
				all_throw_ok = false
	t._check(all_throw_ok, "Todos los 12 luchadores (base y dominio) cargan animación 'throw' de 8 frames")
	f2_i._ai_block = false
	prop0.reset_for_round()
	t._check(prop0.state == StageInteractable.State.READY and prop0.visible, "Nueva ronda restaura los objetos del escenario a READY")
	gs.test_mobile_override = true
	gs.test_joy_count_override = 0
	gs.refresh_input_bindings()
	m_int.touch_controls.set_combat_visible(true)
	f1_i.position.x = prop0.position.x
	m_int.domain_stage.visible = true
	m_int._set_stage_props_visible(false)
	await t._frames(2)
	m_int._on_interact_requested(f1_i)
	var domain_prop_blocked_ok: bool = (not m_int.touch_controls._interact_anchor.visible and prop0.state == StageInteractable.State.READY)
	m_int.hud.set_arcade_badge("TORRE PISO 4/8 · MODO PRUEBA")
	m_int.hud.banner("¡ENTRA J1!", Color("ffd166"), "Sub", 0.5, true)
	var badge_rect := Rect2(m_int.hud._arcade_badge.position, m_int.hud._arcade_badge.size)
	var pause_anchor := m_int.touch_controls._anchors.get("pause") as Node2D
	var hud_no_overlap_ok: bool = (pause_anchor != null and pause_anchor.z_index == 20 and int(m_int.touch_controls.layer) > int(m_int.hud.layer))
	if hud_no_overlap_ok:
		var pause_rect := Rect2(pause_anchor.position - Vector2(28.0, 28.0), Vector2(56.0, 56.0))
		if badge_rect.intersects(pause_rect):
			hud_no_overlap_ok = false
		if m_int.hud._banner.offset_top < badge_rect.position.y + badge_rect.size.y:
			hud_no_overlap_ok = false
		for pip_c in m_int.hud._pips:
			var pip_r := Rect2((pip_c as Control).position, (pip_c as Control).size)
			if badge_rect.intersects(pip_r):
				hud_no_overlap_ok = false
	m_int.hud.clear_banner()
	m_int.hud.set_arcade_badge("")
	m_int.domain_stage.visible = false
	m_int._set_stage_props_visible(true)
	m_int.touch_controls.set_combat_visible(false)
	gs.test_mobile_override = false
	gs.test_joy_count_override = -1
	gs.refresh_input_bindings()
	t._check(domain_prop_blocked_ok, "En Dominio se oculta botón táctil ¡LANZAR! y se bloquea recoger objetos bajo el escenario")
	t._check(hud_no_overlap_ok, "HUD Torre/Banners en móvil no tapan puntos de ronda ni botón de pausa")
	var ai_chk := CpuAI.new(f2_i, 3)
	var ai_out := ai_chk.tick(0.016)
	t._check(ai_out.has("block") and ai_chk._block_cd >= 0.0, "CpuAI balanceada con cooldown de bloqueo funciona sin errores")
	var all_stage_props_ok := true
	var no_domain_in_versus_ok := true
	var domain_stage_names := ["root_access", "mesa_final", "david_fury", "miguel_debate", "negro_stress", "cetina_cantina", "profe_domain", "carito_domain", "ronald_domain", "fabian_domain", "santiago_domain", "borrego_domain"]
	for st: Dictionary in gs.VERSUS_STAGES:
		var lp := str(st.get("layers", ""))
		if lp.is_empty():
			continue
		if lp.get_file() in domain_stage_names:
			no_domain_in_versus_ok = false
		var plist := StageProps.for_stage(lp)
		if plist.size() != 2:
			all_stage_props_ok = false
	t._check(all_stage_props_ok and no_domain_in_versus_ok, "Escenarios Versus tienen 2 StageProps válidos y 0 mapas de Dominio colados")
	m_int.queue_free()
	await t._frames(3)
	gs.tag_mode = false
	gs.selected_stage_layers = ""

	# --- Torre Arcade (8 pisos, 1v1/2v2 Relevo, modificadores, premios y mapa animado) ---
	var saved_arc_recs: Dictionary = gs.arcade_records.duplicate(true)
	var saved_arc_tr: Array[String] = gs.arcade_trophies.duplicate()
	gs.reset_arcade_progress()
	var fl_1v1 := ArcadeTowerData.build_tower("c1", "c8", false, 2)
	var fl_2v2 := ArcadeTowerData.build_tower("c1", "c8", true, 3)
	var seen_rivals: Dictionary = {}
	for fl: Dictionary in fl_1v1:
		seen_rivals[str(fl["rival_id"])] = true
	t._check(fl_1v1.size() == 8 and fl_2v2.size() == 8 and seen_rivals.size() == 8 and not seen_rivals.has("c1") and fl_1v1[6]["role"] == "SUB-JEFE" and fl_1v1[7]["role"] == "JEFE FINAL", "ArcadeTowerData genera 8 pisos sin repetir rivales, con Sub-Jefe y Jefe Final")

	var mm_arc: Node = load("res://scenes/main_menu.tscn").instantiate()
	t.root.add_child(mm_arc)
	await t._frames(3)
	t._check(mm_arc._arcade_overlay != null and mm_arc._btn_arc_1v1 != null and mm_arc._btn_arc_2v2 != null and mm_arc._btn_arc_coop is TextureButton and mm_arc._btn_arc_coop.texture_normal != null, "MainMenu incluye modal 1v1 / 2v2 / 2v2 Co-op con TextureButton gráfico para la Torre Arcade")
	mm_arc.queue_free()
	await t._frames(2)

	gs.arcade_tag_mode = false
	var arc_sel_1v1: Node = load("res://scenes/arcade_select.tscn").instantiate()
	t.root.add_child(arc_sel_1v1)
	await t._frames(4)
	var arc_hex_ok: bool = (arc_sel_1v1._cards.size() == Roster.get_all().size() and arc_sel_1v1._hex_materials.size() == Roster.get_all().size())
	var arc_trans_ok: bool = str(arc_sel_1v1._get_preview_sprite_dir(arc_sel_1v1._chars[0])).ends_with("_domain")
	arc_sel_1v1._confirm_current_slot()
	t._check(arc_hex_ok and arc_trans_ok and arc_sel_1v1._diff_overlay.visible, "ArcadeSelect 1v1 usa panal hexagonal, forma transformada y abre dificultad al confirmar")
	arc_sel_1v1.queue_free()
	await t._frames(2)

	gs.arcade_tag_mode = true
	var arc_sel_2v2: Node = load("res://scenes/arcade_select.tscn").instantiate()
	t.root.add_child(arc_sel_2v2)
	await t._frames(4)
	arc_sel_2v2._confirm_current_slot()
	var step2_ok: bool = (bool(arc_sel_2v2._picking_ally) and bool(arc_sel_2v2._p1_locked) and int(arc_sel_2v2._cursor_idx) != int(arc_sel_2v2._p1_idx) and arc_sel_2v2._team_panel.visible and not arc_sel_2v2._diff_overlay.visible)
	arc_sel_2v2._confirm_current_slot()
	var diff_auto_ok: bool = arc_sel_2v2._diff_overlay.visible
	arc_sel_2v2._close_difficulty_modal()
	arc_sel_2v2._unlock_p1_to_reselect()
	var unlock_ok: bool = (not bool(arc_sel_2v2._picking_ally) and not bool(arc_sel_2v2._p1_locked))
	t._check(step2_ok and diff_auto_ok and unlock_ok, "ArcadeSelect 2v2 avanza automático J1 -> Aliado -> Dificultad y permite reelegir J1")
	arc_sel_2v2.queue_free()
	await t._frames(2)
	gs.arcade_tag_mode = false

	gs.start_arcade_run("c1", "c8", true, 2)
	var arc_tower: Node = load("res://scenes/arcade_tower.tscn").instantiate()
	t.root.add_child(arc_tower)
	await t._frames(4)
	var arc_tower_ok: bool = (arc_tower._floor_panels.size() == 8 and not arc_tower._victory_overlay.visible and arc_tower._rival_ally_anchor.visible and arc_tower._p1_rig != null and arc_tower._rival_rig != null and arc_tower._rival_ally_rig != null and arc_tower._btn_fight is TextureButton and arc_tower._btn_new_tower is TextureButton and arc_tower._btn_main_menu is TextureButton and str(arc_tower._get_preview_sprite_dir(Roster.by_id("c1"))).ends_with("_domain"))
	t._check(arc_tower_ok, "ArcadeTower usa botones gráficos, formas transformadas y muestra al aliado rival en 2v2")
	arc_tower.queue_free()
	await t._frames(2)

	# Verificar modificadores en combate (domain_surge + turbo + glass_guard + critical_fury + boss_hp_mult)
	gs.arcade_active_mod = "domain_surge"
	gs.arcade_boss_hp_mult = 1.25
	var m_arc: Node = load("res://scenes/match.tscn").instantiate()
	m_arc.skip_intro = true
	t.root.add_child(m_arc)
	await t.create_timer(1.65).timeout
	t._check(m_arc.f1.meter >= 65.0 and m_arc.f2.data.max_hp > Roster.by_id(m_arc.f2.data.id).max_hp * 1.15 and m_arc.hud._arcade_badge != null and m_arc.hud._arcade_badge.visible, "Torre Arcade aplica Sobrecarga (65%% energía), vida de jefe y badge en HUD")
	gs.arcade_active_mod = "turbo"
	t._check(m_arc.f1.spd_mult() >= 1.19, "Modificador Modo Turbo acelera al luchador (x1.20)")
	gs.arcade_active_mod = "critical_fury"
	m_arc.f1.hp = 100.0
	t._check(m_arc.f1.dmg_mult() >= 1.15, "Modificador Furia Crítica potencia daño bajo 35%% de vida")
	m_arc.overlay.color = Color(1, 1, 1, 0.92)
	m_arc._clear_domain_overlay()
	var clr_ok: bool = m_arc.overlay.color.a <= 0.01
	m_arc.overlay.color = Color(1, 1, 1, 0.65)
	await t._frames(2)
	var wd_ok: bool = m_arc.overlay.color.a <= 0.01
	t._check(clr_ok and wd_ok, "Overlay blanco de Dominio se limpia por completo tras KO o fin de transición")
	# Regresión Torre Arcade: timeout compara % de vida y al ganar muestra Siguiente/Ver final (no Revancha)
	m_arc.wins = [1, 0]
	m_arc.mode = m_arc.M.FIGHT
	m_arc.f1.hp = m_arc.f1.data.max_hp * 0.90
	m_arc.f2.hp = m_arc.f2.data.max_hp * 0.85
	if m_arc.tag_mode and m_arc.teams.size() >= 2:
		m_arc.teams[0][1].hp = m_arc.teams[0][1].data.max_hp * 0.90
		m_arc.teams[1][1].hp = m_arc.teams[1][1].data.max_hp * 0.85
	m_arc._time_over()
	await t.create_timer(1.85).timeout
	t._check(int(m_arc.wins[0]) == 2 and m_arc.hud._btn_story_next.visible and not m_arc.hud._btn_revancha.visible, "Torre Arcade decide timeout por %% de vida y al ganar muestra Siguiente (sin Revancha)")
	m_arc.queue_free()
	await t._frames(3)

	# Persistencia de progreso activo en Torre Arcade (Continuar vs Nueva Torre)
	var saved_floor_before: int = gs.arcade_floor_idx
	var saved_score_before: int = gs.arcade_score
	gs.p1_id = "c5"
	gs.p2_id = "c6"
	gs.arcade_mode = false
	gs.load_arcade_progress()
	var arc_persisted_ok: bool = (gs.has_active_arcade_run() and gs.arcade_floor_idx == saved_floor_before and gs.arcade_score == saved_score_before and gs.arcade_p1_id == "c1")
	var mm_arc_res: Node = load("res://scenes/main_menu.tscn").instantiate()
	t.root.add_child(mm_arc_res)
	await t._frames(2)
	mm_arc_res._open_arcade_modal()
	var arc_modal_resume_ok: bool = (mm_arc_res._arcade_overlay.visible and mm_arc_res._arcade_resume_box.visible and not mm_arc_res._arcade_mode_box.visible and mm_arc_res._btn_arc_continue.texture_normal != null and mm_arc_res._btn_arc_new.texture_normal != null and not mm_arc_res._arcade_lbl_summary.text.is_empty())
	mm_arc_res._show_arcade_modes()
	var arc_modal_new_ok: bool = (not mm_arc_res._arcade_resume_box.visible and mm_arc_res._arcade_mode_box.visible)
	mm_arc_res.queue_free()
	await t._frames(2)
	var arc_resumed_ok: bool = gs.resume_arcade_run() and gs.arcade_mode and gs.p1_id == "c1" and gs.arcade_floor_idx == saved_floor_before
	t._check(arc_persisted_ok and arc_modal_resume_ok and arc_modal_new_ok and arc_resumed_ok, "Torre Arcade guarda progreso activo en disco y MainMenu ofrece Continuar o Nueva Torre")

	# Simular coronación del piso 8 -> medalla, trofeos y cierre de partida activa
	gs.arcade_floor_idx = 7
	var unlocked_tr: Array = gs.record_arcade_floor_win(24000, true, true)
	t._check(gs.arcade_completed and not gs.has_active_arcade_run() and gs.has_arcade_trophy("tower_champ") and gs.has_arcade_trophy("tag_master") and gs.has_arcade_trophy("perfect_round") and gs.has_arcade_trophy("guard_crusher") and not unlocked_tr.is_empty(), "Coronar Piso 8 registra medalla, récord y desbloquea trofeos permanentes")
	var arc_champ: Node = load("res://scenes/arcade_tower.tscn").instantiate()
	t.root.add_child(arc_champ)
	await t._frames(4)
	t._check(arc_champ._victory_overlay.visible, "ArcadeTower muestra pantalla de Campeón tras completar el Piso 8")
	arc_champ.queue_free()
	await t._frames(2)

	# --- Modo Co-op Local 2v2 (botón en modal Versus del Menú Principal + 2 Mandos vs CPU) ---
	gs.test_joy_count_override = 2
	gs.refresh_input_bindings()
	var mm_coop: Node = load("res://scenes/main_menu.tscn").instantiate()
	t.root.add_child(mm_coop)
	await t._frames(2)
	var mm_vs_coop_btn: TextureButton = mm_coop._btn_vs_coop
	var mm_vs_coop_ok: bool = (mm_vs_coop_btn != null and not mm_vs_coop_btn.disabled)
	mm_coop.queue_free()
	await t._frames(2)

	gs.tag_mode = true
	gs.vs_cpu = false
	gs.coop_mode = false
	var cs_toggle: Node = load("res://scenes/character_select.tscn").instantiate()
	t.root.add_child(cs_toggle)
	await t._frames(3)
	cs_toggle._cycle_versus_mode()
	var cs_toggle_ok: bool = (not gs.coop_mode and gs.vs_cpu and cs_toggle._mode_btn.text == "MODO: VS CPU")
	cs_toggle.queue_free()
	await t._frames(2)

	gs.tag_mode = true
	gs.coop_mode = true
	gs.vs_cpu = true
	var cs_coop: Node = load("res://scenes/character_select.tscn").instantiate()
	t.root.add_child(cs_coop)
	await t._frames(3)
	cs_coop._cycle_versus_mode()
	var cs_coop_ok: bool = (mm_vs_coop_ok and cs_toggle_ok and gs.coop_mode and gs.vs_cpu and cs_coop._mode_btn.text == "MODO: 2J CO-OP vs CPU" and cs_coop._mode_btn.disabled)
	cs_coop.queue_free()
	await t._frames(2)

	gs.p1_id = "c1"
	gs.p1_partner_id = "c8"
	gs.p2_id = "c2"
	gs.p2_partner_id = "c3"
	gs.arcade_mode = false
	gs.arcade_active_mod = "none"
	gs.arcade_boss_hp_mult = 1.0
	gs.tag_mode = true
	gs.coop_mode = true
	gs.vs_cpu = true
	var m_coop: Node = load("res://scenes/match.tscn").instantiate()
	m_coop.skip_intro = true
	t.root.add_child(m_coop)
	var coop_wait: int = 0
	while int(m_coop.mode) != 1 and coop_wait < 40:
		await t._frames(5)
		coop_wait += 1
	var prefixes_ok: bool = (m_coop.teams[0][0].pre == "p1_" and m_coop.teams[0][1].pre == "p2_" and m_coop.teams[1][0].is_cpu)
	m_coop.f1.position = Vector2(-120.0, float(m_coop.GROUND_Y))
	m_coop.f1.vel = Vector2.ZERO
	m_coop.f1.state = Fighter.S.IDLE
	m_coop.f1.facing = 1
	m_coop.f2.position = Vector2(60.0, float(m_coop.GROUND_Y))
	m_coop.f2.vel = Vector2.ZERO
	m_coop.f2.state = Fighter.S.IDLE
	m_coop.f2._parry_window = 0.0
	m_coop.f2._ai_block = false
	m_coop.f2.ghost = false
	m_coop.f2.tag_invuln = 0.0
	m_coop.f2.facing = -1
	var hp_before_asst: float = m_coop.f2.hp
	var asst1: bool = m_coop.trigger_coop_assist()
	var asst_spam: bool = m_coop.trigger_coop_assist()
	m_coop._assist_cd = 0.0
	var asst2: bool = m_coop.trigger_coop_assist()
	m_coop._assist_cd = 0.0
	var asst3_cap: bool = m_coop.trigger_coop_assist()
	var tag_swap_ok: bool = m_coop.execute_tag(0, false)
	var hud_coop_ok: bool = (m_coop.f1.pre == "p2_" and m_coop.hud._p1_name.text.begins_with("[J2]") and m_coop.hud._coop_assist_lbl != null and m_coop.hud._coop_assist_lbl.visible)
	t._check(cs_coop_ok and prefixes_ok and asst1 and not asst_spam and asst2 and not asst3_cap and m_coop.f2.hp < hp_before_asst and tag_swap_ok and hud_coop_ok, "Modo 2v2 Co-op separa mandos J1/J2 vs CPU, limita asistencias (2 cargas + cooldown) y etiqueta HUD")
	m_coop.queue_free()
	await t._frames(3)
	gs.coop_mode = false
	gs.test_joy_count_override = -1
	gs.refresh_input_bindings()

	# Restaurar estado previo del usuario
	gs.arcade_mode = false
	gs.tag_mode = false
	gs.selected_stage_layers = ""
	gs.arcade_records = saved_arc_recs
	gs.arcade_trophies = saved_arc_tr
	if saved_arc_recs.is_empty() and saved_arc_tr.is_empty():
		gs.reset_arcade_progress()
	else:
		gs.save_arcade_progress()

	var sfx_node: Node = t.root.get_node_or_null("SfxBus")
	var bgm_ogg_ok: bool = (sfx_node != null and sfx_node._streams.get("bgm_menu") is AudioStreamOggVorbis and sfx_node._streams.get("bgm_fight") is AudioStreamOggVorbis and sfx_node._streams["bgm_menu"].loop and sfx_node._streams["bgm_fight"].loop)
	t._check(bgm_ogg_ok, "Música de fondo carga pistas Ogg Vorbis en bucle (bgm_menu.ogg y bgm_fight.ogg)")

	# --- Presets táctiles (3 acomodaciones + botón ¡LANZAR! movible y sin solapamientos) ---
	var had_touch_cfg: bool = FileAccess.file_exists(gs.TOUCH_LAYOUT_PATH)
	var prev_active_preset: int = gs.touch_active_preset
	var prev_presets_bak: Array[Dictionary] = []
	for pi in range(gs.TOUCH_PRESET_COUNT):
		prev_presets_bak.append(gs.get_touch_preset(pi))
	var presets_clean_ok: bool = true
	for pi in range(gs.TOUCH_PRESET_COUNT):
		var pd: Dictionary = gs.get_default_touch_preset(pi)
		var ppos: Dictionary = pd.get("positions", {})
		var psc: float = float(pd.get("scale", 1.0))
		if not ppos.has("interact"):
			presets_clean_ok = false
			break
		var pkeys: Array = ppos.keys()
		for a_i in range(pkeys.size()):
			var ka: String = str(pkeys[a_i])
			var ra: float = (94.0 if ka == "dpad" else 44.0) * psc
			for b_i in range(a_i + 1, pkeys.size()):
				var kb: String = str(pkeys[b_i])
				var rb: float = (94.0 if kb == "dpad" else 44.0) * psc
				if (ppos[ka] as Vector2).distance_to(ppos[kb] as Vector2) < (ra + rb) * 0.92:
					presets_clean_ok = false
	gs.test_mobile_override = true
	gs.select_touch_preset(2, false)
	var p2_mode_ok: bool = (gs.touch_active_preset == 2 and gs.touch_move_mode == "joystick")
	var custom_lanzar := Vector2(812.0, 444.0)
	var p2_edit: Dictionary = gs.get_touch_preset(2)
	(p2_edit["positions"] as Dictionary)["interact"] = custom_lanzar
	gs.set_touch_preset(2, p2_edit)
	gs.save_touch_layout()
	gs.select_touch_preset(0, true)
	gs.load_touch_layout()
	var preset_persist_ok: bool = (gs.touch_active_preset == 0 and gs.touch_move_mode == "dpad" and (gs.get_touch_preset(2)["positions"] as Dictionary).get("interact", Vector2.ZERO) == custom_lanzar)
	gs.select_touch_preset(2, false)
	var tc_presets_node: TouchControls = load("res://scenes/touch_controls.tscn").instantiate()
	t.root.add_child(tc_presets_node)
	await t._frames(2)
	var tc_lanzar_ok: bool = (tc_presets_node._interact_anchor != null and tc_presets_node._interact_anchor.position == custom_lanzar)
	tc_presets_node.queue_free()
	var ed_presets_node: Node = load("res://scenes/touch_layout_editor.tscn").instantiate()
	t.root.add_child(ed_presets_node)
	await t._frames(2)
	var ed_ok: bool = (ed_presets_node._nodes.has("interact") and ed_presets_node._preset_btns.size() == 3)
	ed_presets_node.queue_free()
	await t._frames(2)
	t._check(presets_clean_ok and p2_mode_ok and preset_persist_ok and tc_lanzar_ok and ed_ok, "Presets táctiles (3 slots) y botón movible ¡LANZAR! guardan y aplican sin solapamientos")
	gs.test_mobile_override = false
	if had_touch_cfg:
		for pi in range(gs.TOUCH_PRESET_COUNT):
			gs.set_touch_preset(pi, prev_presets_bak[pi])
		gs.select_touch_preset(prev_active_preset, true)
	else:
		var udir := DirAccess.open("user://")
		if udir != null and udir.file_exists("touch_layout.cfg"):
			udir.remove("touch_layout.cfg")
		gs.load_touch_layout()

	# --- Regresión Lote 1: TournamentSetup hexágonos x15 sin solapamiento, HUD Game Over, has_active_arcade_run y multiplicador ---
	var ts_node: Node = load("res://scenes/tournament_setup.tscn").instantiate()
	t.root.add_child(ts_node)
	await t._frames(2)
	var ts_hex_ok: bool = (ts_node._roster_btns.size() >= 15)
	if ts_hex_ok:
		var centers: Array[Vector2] = []
		for hi in ts_node._roster_btns.size():
			centers.append(ts_node._hex_center_for(hi))
		for hi in centers.size():
			for hj in range(hi + 1, centers.size()):
				if centers[hi].distance_to(centers[hj]) < ts_node.HEX_W - 1.0:
					ts_hex_ok = false
					break
	ts_node.queue_free()
	await t._frames(2)

	var prev_p1: String = str(gs.arcade_p1_id)
	var prev_fl: Array[Dictionary] = []
	prev_fl.assign(gs.arcade_floors)
	var prev_comp: bool = bool(gs.arcade_completed)
	var prev_cred: int = int(gs.arcade_credits)
	var test_fl: Array[Dictionary] = [{"rival": "c2"}]
	gs.arcade_p1_id = "c1"
	gs.arcade_floors = test_fl
	gs.arcade_completed = false
	gs.arcade_credits = 0
	var zero_cred_active_ok: bool = bool(gs.has_active_arcade_run())
	gs.arcade_p1_id = prev_p1
	gs.arcade_floors = prev_fl
	gs.arcade_completed = prev_comp
	gs.arcade_credits = prev_cred

	var mult_ok := (
		is_equal_approx(ArcadeTowerData.score_mult_for_difficulty(1), 1.0)
		and is_equal_approx(ArcadeTowerData.score_mult_for_difficulty(2), 1.2)
		and is_equal_approx(ArcadeTowerData.score_mult_for_difficulty(3), 1.5)
		and is_equal_approx(ArcadeTowerData.score_mult_for_difficulty(4), 2.0)
	)

	var hud_go: Hud = load("res://scenes/hud.tscn").instantiate()
	t.root.add_child(hud_go)
	await t._frames(2)
	hud_go.show_menu({"Menú principal": func() -> void: pass})
	var hud_go_ok: bool = (hud_go._btn_menu.visible and not hud_go._btn_revancha.visible)
	hud_go.queue_free()
	await t._frames(2)
	t._check(ts_hex_ok and zero_cred_active_ok and mult_ok and hud_go_ok, "Regresión UI/Torre: 15 hexágonos sin solapamiento, has_active_arcade_run con 0 créditos, multiplicador y Game Over sin Revancha")

	# --- Modo Tutorial Interactivo (MainMenu BtnTutorial, pausa, adaptabilidad y avance) ---
	var mm_tut: Node = load("res://scenes/main_menu.tscn").instantiate()
	t.root.add_child(mm_tut)
	await t._frames(2)
	var mm_tut_btn: TextureButton = mm_tut._btn_tutorial
	var mm_tut_ok: bool = (mm_tut_btn != null and mm_tut_btn.texture_normal != null)
	mm_tut.queue_free()
	await t._frames(2)

	gs.reset_mode_flags()
	gs.tutorial_mode = true
	gs.tag_mode = true
	gs.vs_cpu = true
	gs.p1_id = "c1"
	gs.p1_partner_id = "c8"
	gs.p2_id = "c2"
	gs.p2_partner_id = "c3"
	var m_tut: Node = load("res://scenes/match.tscn").instantiate()
	t.root.add_child(m_tut)
	for _ti in 140:
		await t._frames(1)
		if int(m_tut.mode) == m_tut.M.FIGHT and m_tut.tutorial_overlay != null:
			break
	var ov: Node = m_tut.tutorial_overlay
	var tut_init_ok: bool = (
		mm_tut_ok
		and m_tut.tutorial_mode
		and m_tut.tutorial_paused
		and m_tut.f1.tutorial_freeze
		and ov != null
		and int(ov.call("get_current_step_index")) == 0
		and str(ov.call("get_phase")) == "wait"
	)
	ov.call("_trigger_step_success", "move_or_jump")
	var tut_play_ok: bool = (not m_tut.tutorial_paused and not m_tut.f1.tutorial_freeze and str(ov.call("get_phase")) == "play")
	ov.call("_advance_step")
	var tut_step2_ok: bool = (int(ov.call("get_current_step_index")) == 1 and m_tut.tutorial_paused)
	m_tut.queue_free()
	await t._frames(2)
	gs.reset_mode_flags()
	t._check(tut_init_ok and tut_play_ok and tut_step2_ok, "Modo Tutorial carga BtnTutorial, congela lección 1 y avanza al completar acción")
