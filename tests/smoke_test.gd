extends SceneTree
## Prueba de humo sin interfaz: godot --headless --path . -s tests/smoke_test.gd

var _fail := 0


func _check(cond: bool, msg: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + msg)
	if not cond:
		_fail += 1


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _initialize() -> void:
	create_timer(260.0).timeout.connect(func() -> void:
		push_error("smoke_test timeout (260s)")
		quit(1))
	_run()


func _run() -> void:
	var gs: Node = root.get_node("GameState")
	gs.p1_id = "c1"
	gs.p2_id = "c2"
	var m: Node = load("res://scenes/match.tscn").instantiate()
	root.add_child(m)
	await _frames(120)
	_check(m.mode == 1, "la pelea arranca (modo FIGHT)")
	var a: Fighter = m.f1
	var b: Fighter = m.f2
	_check(a.rig != null and a.rig.sprite_frames.has_animation("idle") and a.rig.sprite_frames.has_animation("l1") and a.rig.sprite_frames.has_animation("l2") and a.rig.sprite_frames.has_animation("l3") and a.rig.sprite_frames.has_animation("heavy") and a.rig.sprite_frames.has_animation("jump") and a.rig.sprite_frames.has_animation("crouch"), "Abner carga SpriteRig con animaciones")
	_check(b.rig != null and b.rig.sprite_frames.has_animation("idle") and b.rig.sprite_frames.has_animation("walk") and b.rig.sprite_frames.has_animation("crouch") and b.rig.sprite_frames.has_animation("block") and b.rig.sprite_frames.has_animation("jump") and b.rig.sprite_frames.has_animation("jump_fwd") and b.rig.sprite_frames.has_animation("jump_back") and b.rig.sprite_frames.has_animation("l1") and b.rig.sprite_frames.has_animation("l2") and b.rig.sprite_frames.has_animation("l3") and b.rig.sprite_frames.has_animation("heavy") and b.rig.sprite_frames.has_animation("cast_code") and b.rig.sprite_frames.has_animation("espresso"), "Juls carga SpriteRig con las 13 animaciones")
	a.position.x = -40.0
	b.position.x = 40.0
	var hp0 := b.hp
	a.start_attack("l1")
	await _frames(20)
	_check(b.hp < hp0, "golpe ligero hace daño (%.1f -> %.1f)" % [hp0, b.hp])
	_check(b.state == Fighter.S.HITSTUN or b.state == Fighter.S.IDLE, "rival reacciona")
	# Combo por cancel: l1 -> heavy
	await _frames(60)
	b.hp = b.data.max_hp
	a.position.x = -40.0
	b.position.x = 40.0
	a.start_attack("l1")
	await _frames(8)
	a.ib.inject("heavy")
	await _frames(40)
	_check(b.combo_taken >= 2 or b.hp < b.data.max_hp - 60.0, "cancel l1 -> heavy conecta combo")
	# Step-in forward nudge en ataques normales
	a.state = Fighter.S.IDLE
	a.vel = Vector2.ZERO
	a.start_attack("l1")
	_check(is_equal_approx(a.vel.x, 190.0 * a.facing * a.spd_mult()), "l1 aplica avance suave (190 px/s)")
	a.start_attack("heavy")
	_check(is_equal_approx(a.vel.x, 280.0 * a.facing * a.spd_mult()), "heavy aplica avance suave (280 px/s)")
	await _frames(a.atk.total() + 2)
	_check(is_equal_approx(a.vel.x, 0.0), "frenado suave en recovery detiene al luchador limpiamente")
	# Proyectil de código (Abner)
	await _frames(80)
	b.hp = b.data.max_hp
	a.position.x = -400.0
	b.position.x = 200.0
	a.start_attack("sa")
	await _frames(70)
	_check(b.hp < b.data.max_hp, "proyectil de código impacta (%.1f)" % b.hp)
	# Teletransporte
	await _frames(60)
	a.position.x = -300.0
	b.position.x = 200.0
	a.state = Fighter.S.IDLE
	a.teleport()
	await create_timer(0.6).timeout
	_check(a.position.x > b.position.x, "teletransporte: Abner reaparece detrás del rival (%.0f vs %.0f)" % [a.position.x, b.position.x])
	_check(a.state == Fighter.S.IDLE and not a.ghost, "vuelve a estado normal tras teletransportarse")
	# Espresso
	a.hp = 500.0
	a.start_attack("sc")
	await _frames(40)
	_check(a.hp > 500.0 and a.coffee_time > 0.0, "espresso cura y da velocidad")
	# Cold Brew
	await _frames(40)
	a.state = Fighter.S.IDLE
	a.position.x = -200.0
	a.facing = 1
	b.position.x = 60.0
	b.state = Fighter.S.IDLE
	a.start_attack("sd")
	await _frames(60)
	_check(b.slow_time > 0.0, "cold brew ralentiza al rival en el charco")
	# Juls mecánicas: El 16 Maldito (sc), Ráfaga de Cartas (sa) y Teletransporte en Cartas (tp)
	await _frames(40)
	b.start_attack("sc")
	await _frames(30)
	_check(b.curse_16_time > 0.0, "Juls activa 'Pide Carta': maldición del 16 activa (+40%% DMG)")
	# Juls dealer multi-card ranged attack (sa)
	a.hp = a.data.max_hp
	b.position.x = 250.0
	b.facing = -1
	a.position.x = -150.0
	b.state = Fighter.S.IDLE
	b.start_attack("sa")
	await _frames(60)
	_check(a.hp < a.data.max_hp, "Juls ráfaga de dealer (múltiples cartas) impacta (%.1f)" % a.hp)
	# Juls teletransporte en cartas
	await _frames(20)
	b.position.x = 250.0
	a.position.x = -150.0
	a.facing = 1
	b.state = Fighter.S.IDLE
	b.teleport()
	await create_timer(0.6).timeout
	_check(b.position.x < a.position.x, "Juls teletransporte en cartas reaparece detrás del rival (%.0f vs %.0f)" % [b.position.x, a.position.x])
	# Juls trampa de baraja (sd)
	b.position.x = 100.0
	b.facing = -1
	b.start_attack("sd")
	await _frames(40)
	a.position.x = -100.0
	await _frames(40)
	# Dominio Abner
	await _frames(80)
	a.meter = 100.0
	a.state = Fighter.S.IDLE
	b.hp = b.data.max_hp
	m._on_domain_requested(a)
	_check(m.mode == 2, "se activa la expansión de Abner (modo DOMAIN)")
	await create_timer(5.0).timeout
	_check(a.domain_on, "buff de dominio activo en Abner")
	_check(a.saiyan_aura != null and a.saiyan_aura.active, "Abner activa BinarySaiyanAura")
	_check(b.hp < b.data.max_hp - 100.0, "combo de dominio de Abner hizo daño (%.0f)" % b.hp)
	a.domain_time = 0.05
	a.hit_stop = 0
	await _frames(16)
	_check(not a.domain_on, "el dominio de Abner termina y vuelve a la normalidad")

	# Dominio Juls (Mesa Final con CardGamblerAura)
	await _frames(40)
	b.meter = 100.0
	b.state = Fighter.S.IDLE
	a.hp = a.data.max_hp
	m._on_domain_requested(b)
	_check(m.mode == 2, "se activa la expansión de Juls 'Mesa Final' (modo DOMAIN)")
	await create_timer(5.0).timeout
	_check(b.domain_on, "buff de dominio activo en Juls")
	_check(b.card_aura != null and b.card_aura.active, "Juls activa CardGamblerAura (tormenta de cartas y sumas de 16)")
	_check(a.hp < a.data.max_hp - 80.0, "combo de dominio de Juls hizo daño (%.0f)" % a.hp)
	b.domain_time = 0.05
	await _frames(10)
	_check(not b.domain_on, "el dominio de Juls termina y CardGamblerAura se apaga")
	# Modo VS Máquina (CpuAI)
	b.set_cpu(true, 3)
	a.position.x = -200.0
	b.position.x = 220.0
	var b_x0 := b.position.x
	await _frames(45)
	_check(b.is_cpu and (absf(b.position.x - b_x0) > 5.0 or b.state != Fighter.S.IDLE), "CpuAI controla a P2 en combate")
	b.set_cpu(false)
	# Negro (c5): sprites completos, teletransporte apagón y dominio "¡YA ME ESTRESÉ!"
	var negro_data := Roster.by_id("c5")
	a.setup(negro_data, 1, m.GROUND_Y, m.STAGE_HALF)
	a.opp = b
	a.active = true
	b.active = true
	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	a.position = Vector2(-180.0, m.GROUND_Y)
	b.position = Vector2(200.0, m.GROUND_Y)
	a.facing = 1
	b.facing = -1
	_check(a.rig != null and a.rig.sprite_frames.has_animation("cast_code") and a.rig.sprite_frames.has_animation("espresso") and a.rig.sprite_frames.has_animation("coldbrew"), "Negro carga SpriteRig con sus 16 animaciones")
	await a.teleport()
	_check(a.position.x > b.position.x and a.state == Fighter.S.IDLE, "Negro teletransporte 'Se fue la luz' reaparece detrás del rival (%.0f vs %.0f)" % [a.position.x, b.position.x])
	b.hp = b.data.max_hp
	var opp_hp_before := b.hp
	a.meter = 100.0
	m._on_domain_requested(a)
	await create_timer(4.8).timeout
	_check(a.domain_on and a.stress_aura != null and a.stress_aura.active, "Negro activa dominio 'YA ME ESTRESÉ' y StressPurpleAura")
	_check(b.hp < opp_hp_before - 80.0, "combo de dominio y balonazos de Negro hizo daño (%.0f -> %.0f)" % [opp_hp_before, b.hp])
	a.domain_time = 0.05
	await _frames(10)
	_check(not a.domain_on and a.transform_time > 0.0 and a.transform_time <= 5.0 and a.stress_aura.active, "el dominio de Negro termina pero mantiene Transformación Demonio Morado (5.0s)")
	a.rage_time = 0.0
	a.transform_time = 0.01
	await _frames(10)
	_check(not a.domain_on and not a.stress_aura.active, "expira la transformación de Negro y StressPurpleAura se apaga")
	# David: Ráfaga All-In (sa), House Rules (sc), "¿Tienes moto?" (sb), Split the Pot (sd), Dominio y Fatality
	a.setup(Roster.by_id("c3"), 1, m.GROUND_Y, m.STAGE_HALF)
	b.setup(Roster.by_id("c1"), 2, m.GROUND_Y, m.STAGE_HALF)
	a.opp = b
	b.opp = a
	a.position = Vector2(-120.0, m.GROUND_Y)
	b.position = Vector2(180.0, m.GROUND_Y)
	a.facing = 1
	b.facing = -1
	var d_sa_before := b.hp
	a.start_attack("sa")
	await _frames(48)
	_check(b.hp < d_sa_before - 45.0, "David 'All-In' ráfaga de 3 fichas impacta (%.0f -> %.0f)" % [d_sa_before, b.hp])

	a.state = Fighter.S.IDLE
	a.hp = 600.0
	a.meter = 20.0
	a.start_attack("sc")
	await _frames(22)
	_check(a.hp > 600.0 and a.meter > 20.0 and a.fury_aura != null and a.fury_aura.active, "David 'House Rules' cura, da medidor y activa FuryDealerAura")

	a.rage_time = 0.0
	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	b.hp = b.data.max_hp
	a.position = Vector2(-120.0, m.GROUND_Y)
	b.position = Vector2(180.0, m.GROUND_Y)
	var d_sb_before := b.hp
	a.start_attack("sb")
	await _frames(38)
	_check(b.hp < d_sb_before - 90.0, "David '¿Tienes moto?' + moto en pique impacta fuerte (%.0f -> %.0f)" % [d_sb_before, b.hp])

	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	b.position = Vector2(120.0, m.GROUND_Y)
	a.position = Vector2(-40.0, m.GROUND_Y)
	var d_sd_before := b.hp
	a.start_attack("sd")
	await _frames(25)
	_check(b.hp <= d_sd_before - 70.0 and b.slow_time > 0.0, "David 'Split the Pot' mina detona y frena al rival (%.0f -> %.0f)" % [d_sd_before, b.hp])

	b.hp = b.data.max_hp
	b.slow_time = 0.0
	b.state = Fighter.S.IDLE
	a.state = Fighter.S.IDLE
	a.meter = 100.0
	m._on_domain_requested(a)
	await create_timer(4.6).timeout
	_check(a.domain_on and a.fury_aura != null and a.fury_aura.active, "David activa dominio 'Fury of the Dealer' y FuryDealerAura")
	_check(b.hp < b.data.max_hp - 200.0, "combo de dominio de David + moto en pique hizo daño (%.0f)" % b.hp)
	a.domain_time = 0.05
	a.rage_time = 0.0
	await _frames(10)
	_check(not a.domain_on and a.transform_time > 0.0 and a.transform_time <= 5.0 and a.fury_aura.active, "el dominio de David termina pero mantiene Transformación Piloto Infernal (5.0s)")
	a.transform_time = 0.01
	await _frames(10)
	_check(not a.domain_on and not a.fury_aura.active, "expira la transformación de David y FuryDealerAura se apaga")

	m.mode = m.M.FINISH
	b.visible = true
	await m._do_fatality(a, b)
	_check(not b.visible and m.mode == m.M.OVER, "fatality de David '¡A Todo Pique!' completa")

	a.setup(Roster.by_id("c1"), 1, m.GROUND_Y, m.STAGE_HALF)
	b.setup(Roster.by_id("c2"), 2, m.GROUND_Y, m.STAGE_HALF)
	a.opp = b
	b.opp = a
	m.mode = m.M.FIGHT
	b.visible = true
	# Fatality automático de la CPU al ganar
	b.set_cpu(true, 4)
	a.position.x = -120.0
	b.position.x = 120.0
	m._begin_finish(b, a)
	await create_timer(1.0).timeout
	_check(m.mode == m.M.OVER, "CPU activa fatality automáticamente en FINISH")
	b.set_cpu(false)
	a.visible = true
	a.modulate = Color.WHITE
	# Fatality Fork Bomb
	m.mode = m.M.FINISH
	b.visible = true
	await m._do_fatality(a, b)
	_check(not b.visible and m.mode == m.M.OVER, "fatality Fork Bomb completa")

	# MatchIntro: coreografía híbrida + salto (skip) limpio
	a.setup(Roster.by_id("c3"), 1, m.GROUND_Y, m.STAGE_HALF)
	b.setup(Roster.by_id("c5"), 2, m.GROUND_Y, m.STAGE_HALF)
	a.opp = b
	b.opp = a
	a.reset_round(-260.0, 1)
	b.reset_round(260.0, -1)
	m.mode = m.M.INTRO
	gs.story_mode = false
	var intro_cls := preload("res://core/match/match_intro.gd")
	var intro: Node = intro_cls.new()
	m.add_child(intro)
	var card_shown_vs := [false]
	create_timer(0.28).timeout.connect(func() -> void:
		if is_instance_valid(intro):
			card_shown_vs[0] = bool(intro._card != null and intro._card.visible and not str(intro._line_lbl.text).is_empty())
			intro.skip())
	await intro.play_match_intro(m, a, b, m.hud)
	_check(card_shown_vs[0] and not m.cam_override_active and is_equal_approx(a.position.x, -260.0) and is_equal_approx(b.position.x, 260.0) and a.state == Fighter.S.IDLE and b.state == Fighter.S.IDLE, "MatchIntro híbrido muestra guión en VS, oculta en historia y skip restaura posiciones")

	# Cetina ('c6'): celular (+medidor), botellazos, visto_trap, teleport, dominio (tanque lento/fuerte) y fatality
	m.mode = m.M.FIGHT
	a.active = true
	b.active = true
	a.setup(Roster.by_id("c6"), 1, m.GROUND_Y, m.STAGE_HALF)
	b.setup(Roster.by_id("c1"), 2, m.GROUND_Y, m.STAGE_HALF)
	a.opp = b
	b.opp = a
	a.position = Vector2(-120.0, m.GROUND_Y)
	b.position = Vector2(180.0, m.GROUND_Y)
	a.facing = 1
	b.facing = -1
	a.hp = 600.0
	a.meter = 10.0
	a.start_attack("sc")
	await _frames(22)
	_check(a.hp > 600.0 and a.meter >= 25.0 and a.drunk_aura != null and a.drunk_aura.active, "Cetina 'Celular y Tusa' recarga barra, cura y activa DrunkHeartbreakAura")

	a.rage_time = 0.0
	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	b.hp = b.data.max_hp
	var c_bot_before := b.hp
	a.start_attack("sa")
	await _frames(40)
	_check(b.hp < c_bot_before - 40.0, "Cetina '¡Botellazo!' impacta al rival (%.0f -> %.0f)" % [c_bot_before, b.hp])

	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	a.position = Vector2(-40.0, m.GROUND_Y)
	b.position = Vector2(120.0, m.GROUND_Y)
	var c_tr_before := b.hp
	a.start_attack("sd")
	await _frames(25)
	_check(b.hp <= c_tr_before - 60.0 and b.slow_time > 0.0, "Cetina '¡Visto ✓✓!' detona y ralentiza al rival (%.0f -> %.0f)" % [c_tr_before, b.hp])

	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	a.position = Vector2(-200.0, m.GROUND_Y)
	b.position = Vector2(150.0, m.GROUND_Y)
	await a.teleport()
	_check(a.position.x > b.position.x and a.state == Fighter.S.IDLE, "Cetina '¡Laguna Mental!' reaparece detrás del rival (%.0f vs %.0f)" % [a.position.x, b.position.x])

	b.hp = b.data.max_hp
	b.slow_time = 0.0
	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	a.meter = 100.0
	m._on_domain_requested(a)
	await create_timer(5.2).timeout
	var tank_hp_before := a.hp
	a.take_hit(b, b.data.moves["heavy"])
	var tank_dmg := tank_hp_before - a.hp
	_check(a.domain_on and a.spd_mult() < 1.0 and a.dmg_mult() > 1.5 and tank_dmg < 70.0, "Dominio de Cetina: más fuerte (%.2fx), más lento (%.2fx) y recibe menos daño (%.1f)" % [a.dmg_mult(), a.spd_mult(), tank_dmg])
	a.domain_time = 0.05
	a.rage_time = 0.0
	a.hit_stop = 0
	await _frames(20)
	_check(not a.domain_on and a.transform_time > 0.0 and a.transform_time <= 5.0 and a.rig.sprite_frames == a._domain_frames and a.drunk_aura.active, "el dominio de Cetina termina pero mantiene Transformación Despecho (5.0s)")
	a.transform_time = 0.02
	await _frames(10)
	_check(not a.domain_on and a.transform_time <= 0.0 and not a.drunk_aura.active and a.rig.sprite_frames == a._base_frames, "expira transformación de Cetina y DrunkHeartbreakAura se apaga")

	m.mode = m.M.FINISH
	b.visible = true
	await m._do_fatality(a, b)
	_check(not b.visible and m.mode == m.M.OVER, "fatality de Cetina '¡Me Tiemblan Las Piernas!' completa")

	# --- Modo 2v2 Tag Team (estilo MK) ---
	gs.tag_mode = true
	gs.p1_id = "c1"
	gs.p1_partner_id = "c3"
	gs.p2_id = "c2"
	gs.p2_partner_id = "c6"
	gs.vs_cpu = false
	m.queue_free()
	await _frames(3)
	var m_tag: Node = load("res://scenes/match.tscn").instantiate()
	m_tag.skip_intro = true
	root.add_child(m_tag)
	await _frames(100)
	_check(m_tag.tag_mode and m_tag.teams[0].size() == 2 and m_tag.teams[1].size() == 2, "modo 2v2 Tag instancia 2 luchadores por equipo")
	m_tag.f1.meter = 100.0
	var tag_ok: bool = m_tag.execute_tag(0, false)
	_check(tag_ok and m_tag.f1.data.id == "c3" and m_tag.tag_cd[0] > 2.5 and m_tag.f1.meter == 100.0, "relevo Tag de P1 cambia a su compañero (David), conserva medidor y activa cooldown")
	await _frames(35)
	m_tag.f1.ib.inject("domain")
	await _frames(320)
	_check(m_tag.f1.domain_on and m_tag.mode == m_tag.M.FIGHT, "Dominio funciona en 2v2 tras hacer relevo")
	m_tag.f1.end_domain()
	await create_timer(0.55).timeout
	# Regresión: 1er KO dentro de Dominio en 2v2 hace relevo automático del compañero sin quedarse congelado
	var orig_p1_dom: Fighter = m_tag.f1
	m_tag.f1.position = Vector2(-120.0, m_tag.f1.ground_y)
	m_tag.f2.position = Vector2(120.0, m_tag.f2.ground_y)
	m_tag.f1.facing = 1
	m_tag.f2.facing = -1
	m_tag.f1.active = true
	m_tag.f2.active = true
	m_tag.f1.state = Fighter.S.IDLE
	m_tag.f2.state = Fighter.S.IDLE
	m_tag.f1.tag_invuln = 0.0
	m_tag.f1.hp = 15.0
	m_tag.f1.meter = 0.0
	m_tag.f2.meter = 100.0
	m_tag._on_domain_requested(m_tag.f2)
	while m_tag._domain_busy or m_tag._ko_swap_pending:
		await _frames(2)
	_check(m_tag.mode == m_tag.M.FIGHT and m_tag.f1 != orig_p1_dom and m_tag.f1.hp > 0.0 and m_tag.f1.active and m_tag.f2.active and m_tag.f1.state == Fighter.S.IDLE, "1er KO dentro de Dominio en 2v2 hace relevo automático sin trabarse")
	m_tag.f2.end_domain()
	await create_timer(0.55).timeout
	m_tag.f1.active = true
	m_tag.f2.active = true
	m_tag.f1.state = Fighter.S.IDLE
	m_tag.f2.state = Fighter.S.IDLE
	m_tag.f2.position.x = m_tag.f2.stage_half - 40.0
	m_tag.f2.state = Fighter.S.HITSTUN
	m_tag.f2.combo_taken = 8
	m_tag.f2.stun_frames = 30
	await _frames(3)
	_check(m_tag.f2.state == Fighter.S.IDLE and m_tag.f2.combo_taken == 0, "Combo Breaker libera al jugador atrapado en combo largo/esquina")
	m_tag.f2.tag_invuln = 0.0
	m_tag.f2.hp = 1.0
	m_tag.f2.take_hit(m_tag.f1, m_tag.f1.data.moves["heavy"])
	await _frames(60)
	_check(m_tag.f2.data.id == "c6" and m_tag.wins[0] == 0 and m_tag.mode == m_tag.M.FIGHT, "1er KO en 2v2 activa relevo automático del compañero rival (Cetina) sin dar ronda aún")
	m_tag.wins[0] = 1
	m_tag.f2.hp = 1.0
	m_tag.f2.tag_invuln = 0.0
	m_tag.f2.take_hit(m_tag.f1, m_tag.f1.data.moves["heavy"])
	await _frames(120)
	_check(m_tag.wins[0] == 2 and m_tag.mode == m_tag.M.FINISH, "2do KO en 2v2 suma ronda y activa FINISH para Fatality final")
	gs.tag_mode = false

	# --- Cristian ("El Profe · Jefe Final", c7) ---
	m_tag.queue_free()
	await _frames(3)
	gs.p1_id = "c7"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	gs.selected_stage_layers = "res://assets/stages/campus_cafe"
	var m_profe: Node = load("res://scenes/match.tscn").instantiate()
	m_profe.skip_intro = true
	root.add_child(m_profe)
	await _frames(100)
	var p7: Fighter = m_profe.f1
	var opp7: Fighter = m_profe.f2
	p7.hp = 900.0
	p7.meter = 10.0
	p7.position.x = -120.0
	opp7.position.x = 120.0
	p7._profe_coffee()
	_check(p7.hp > 900.0 and p7.meter > 10.0 and p7.profe_aura.active, "Cristian 'Un Sorbo y Sigan' cura, da medidor y activa ProfeBossAura")
	var hp_p7_0 := opp7.hp
	p7.start_attack("sa")
	await _frames(40)
	_check(opp7.hp < hp_p7_0, "Cristian '¡Build Failed!' impacta al rival (%.0f -> %.0f)" % [hp_p7_0, opp7.hp])
	var hp_p7_1 := opp7.hp
	p7.position.x = -60.0
	opp7.position.x = 140.0
	p7._quiz_trap()
	await _frames(5)
	_check(opp7.hp < hp_p7_1 and opp7.slow_time > 0.0, "Cristian '¡Parcial Sorpresa!' detona y ralentiza al rival (%.0f -> %.0f)" % [hp_p7_1, opp7.hp])
	p7.teleport()
	await _frames(12)
	_check(p7.position.x > opp7.position.x, "Cristian 'Revisión de Código' reaparece detrás del rival (%.0f vs %.0f)" % [p7.position.x, opp7.position.x])
	p7.meter = 100.0
	p7.state = Fighter.S.IDLE
	p7.ib.inject("domain")
	await _frames(300)
	_check(p7.domain_on and p7.dmg_mult() > 1.3 and p7.spd_mult() > 1.15, "Dominio de Cristian 'SUSTENTACIÓN FINAL' activo (%.2fx DMG, %.2fx vel)" % [p7.dmg_mult(), p7.spd_mult()])
	p7.end_domain()
	_check(not p7.domain_on and p7.transform_time > 0.0 and p7.profe_aura.active and p7.rig.sprite_frames == p7._domain_frames, "Cristian mantiene su transformación Gear 5 + SSJ activa tras acabar el dominio (%.1fs)" % p7.transform_time)
	# Puño Gigante de Cristian Gear 5 (hitbox 420x240 y sacudida 14.0)
	p7.active = true
	opp7.active = true
	p7.tag_invuln = 0.0
	opp7.tag_invuln = 0.0
	p7.position = Vector2(-150.0, p7.ground_y)
	p7.vel = Vector2.ZERO
	p7.state = Fighter.S.IDLE
	opp7.position = Vector2(100.0, opp7.ground_y)
	opp7.vel = Vector2.ZERO
	opp7.state = Fighter.S.IDLE
	opp7.hp = 1000.0
	p7.facing = 1
	opp7.facing = -1
	var last_shake := [0.0]
	var shake_cb := func(amt: float) -> void: last_shake[0] = amt
	p7.shake.connect(shake_cb)
	p7.start_attack("heavy")
	var hb7 := p7.hitbox()
	_check(hb7.size == Vector2(420, 240), "Cristian Gear 5 Puño Gigante expande hitbox a 420x240 (%.0fx%.0f)" % [hb7.size.x, hb7.size.y])
	await _frames(25)
	_check(opp7.hp < 1000.0 and last_shake[0] >= 14.0, "Puño Gigante de Cristian impacta a 250px con sacudida fuerte (%.1f)" % last_shake[0])
	p7.shake.disconnect(shake_cb)
	_check(not MatchIntro.find_fatality_video("profe").is_empty(), "Video de Fatality de Cristian instalado en assets/fatalities/profe/")
	m_profe.mode = m_profe.M.FINISH
	opp7.visible = true
	await m_profe._do_fatality(p7, opp7)
	_check(not opp7.visible and m_profe.mode == m_profe.M.OVER, "Fatality de Cristian '¡Nos Vemos en Habilitación!' completa")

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
	_check(joy_ok, "Mando remapeado (A=Patada/Aceptar, B=Puño, X=Lanzar, Y=Bloq, RB=Relevo, LT+RT=Dominio)")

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
	)
	_check(one_gp_ok, "Con 1 mando: J1 usa Mando (sin teclas) y J2 acepta WASD y Flechas")

	m_profe.pause_menu.setup(p7, opp7, func() -> bool: return false)
	await _frames(2)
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
	_check(found_gp_badge and found_kb_badge, "PauseMenu muestra íconos de mando para J1 y teclas WASD para J2 con 1 mando")

	gs.test_joy_count_override = 0
	gs.refresh_input_bindings()
	var zero_gp_ok: bool = gs.get_player_input_scheme(1) == "wasd" and gs.get_player_input_scheme(2) == "arrows" and has_key.call("p1_left", KEY_A) and has_key.call("p2_left", KEY_LEFT)
	_check(zero_gp_ok, "Con 0 mandos: J1 vuelve a WASD y J2 vuelve a Flechas")
	gs.test_joy_count_override = -1
	gs.refresh_input_bindings()

	# --- Controles táctiles móviles (TouchScreenButton), reglas 2P y editor de layout ---
	var tc: TouchControls = m_profe.touch_controls
	var desktop_hidden_ok: bool = (tc != null and not tc.visible)
	gs.test_mobile_override = true
	gs.test_joy_count_override = 0
	gs.refresh_input_bindings()
	tc.set_combat_visible(true)
	await _frames(2)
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
	)
	_check(mob_touch_ok, "En móvil sin mando se muestran TouchScreenButton p1_* y se oculta en PC")

	# Regresión móvil: botón táctil de Fatality en FINISH y botón BLOQ ampliado en Dominio rival
	tc.set_finish_mode(true)
	var fat_vis_ok: bool = (tc._fatality_anchor != null and tc._fatality_anchor.visible and tc.visible)
	tc.set_finish_mode(false)
	tc.set_domain_guard_mode(true)
	var dom_guard_ok: bool = (tc._anchors["block"].visible and not tc._dpad_root.visible and not tc._anchors["light"].visible and tc._guard_hint_lbl.visible)
	tc.set_domain_guard_mode(false)
	_check(fat_vis_ok and dom_guard_ok, "Móvil habilita botón táctil ¡FATALITY! en FINISH y resalta Escudo BLOQ durante Dominio rival")

	gs.test_joy_count_override = 2
	gs.refresh_input_bindings()
	await _frames(2)
	_check(gs.can_play_local_2p() and not tc.visible, "En móvil con 2 mandos se habilita 2P y se ocultan los controles táctiles")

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
	await _frames(2)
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
	_check(joy_vis_ok and joy_press_ok and joy_rel_ok, "Alternativa Joystick virtual activa p1_right y oculta D-pad en móvil")

	gs.reset_touch_layout()
	await _frames(2)
	var reset_dpad_ok: bool = (
		gs.touch_move_mode == "dpad"
		and tc._dpad_root != null
		and tc._dpad_root.visible
		and tc._joy_root != null
		and not tc._joy_root.visible
	)
	var ed_node: Node = load("res://scenes/touch_layout_editor.tscn").instantiate()
	root.add_child(ed_node)
	await _frames(2)
	_check(persist_ok and reset_dpad_ok and ed_node is TouchLayoutEditor and is_equal_approx(gs.touch_opacity, 0.38), "TouchLayoutEditor y GameState guardan, cargan y restablecen posición, escala, opacidad y modo")
	ed_node.queue_free()

	# Móvil UX: cámara inteligente en esquinas + auto-transparencia de controles + banner compacto
	var prev_p7_pos: Vector2 = p7.position
	var prev_opp7_pos: Vector2 = opp7.position
	m_profe.cam_override_active = false
	p7.position.x = -m_profe.STAGE_HALF
	opp7.position.x = -m_profe.STAGE_HALF + 80.0
	for _i_cam in 60:
		m_profe._update_camera(0.05)
	var mob_cam_ok: bool = (m_profe.cam.position.x < -560.0 and m_profe.cam.position.y > 350.0 and m_profe.cam.zoom.x < 0.96)
	# Poner a p7 justo sobre la zona izquierda de pantalla del D-pad/Joystick y correr tick de auto-fade
	m_profe.cam.position = Vector2(0.0, 325.0)
	m_profe.cam.zoom = Vector2.ONE
	await _frames(1)
	p7.active = true
	p7.visible = true
	p7.position = Vector2(-460.0, m_profe.GROUND_Y)
	for _i_fade in 25:
		tc._process(0.03)
	var mob_fade_ok: bool = (tc._left_fade < 0.80)
	m_profe.hud.banner("TEST COMPACTO", Color.WHITE, "Subtítulo", 0.7, true)
	var mob_banner_ok: bool = (m_profe.hud._banner.offset_top < 100.0)
	m_profe.hud.clear_banner()
	p7.position = prev_p7_pos
	opp7.position = prev_opp7_pos
	_check(mob_cam_ok and mob_fade_ok and mob_banner_ok, "Móvil: cámara sigue hasta esquinas, controles hacen auto-fade al acercarse y banners compactos arriba")

	tc.set_combat_visible(false)
	gs.test_mobile_override = false
	gs.test_joy_count_override = -1
	gs.refresh_input_bindings()

	var floor_px := m_profe.stage.get_node_or_null("FloorParallax") as Parallax2D
	var dom_floor_px := m_profe.domain_stage.get_node_or_null("FloorParallax") as Parallax2D
	_check(floor_px != null and floor_px.has_meta("seamless_applied") and floor_px.repeat_size.x > 2500.0 and dom_floor_px != null and dom_floor_px.has_meta("seamless_applied") and dom_floor_px.repeat_size.x > 2500.0, "Escenarios base y de dominio aplican repetición en espejo sin costuras")
	gs.selected_stage_layers = ""

	# --- Prueba de selección de personajes Panal Hexagonal (13 luchadores + previews transformados) ---
	gs.tag_mode = false
	gs.vs_cpu = false
	var cs: Node = load("res://scenes/character_select.tscn").instantiate()
	root.add_child(cs)
	await _frames(5)
	var hex_roster: Control = cs.get_node_or_null("HexRoster") as Control
	var grid_ok: bool = hex_roster != null and cs._cards.size() == 13
	var volver_r: Rect2 = (cs.get_node("TopBar/BtnVolver") as Control).get_global_rect()
	var title_r: Rect2 = (cs.get_node("TopBar/HeaderCenter/TitleLabel") as Control).get_global_rect()
	var mode_r: Rect2 = (cs.get_node("TopBar/ModeToggleBtn") as Control).get_global_rect()
	var p1_r: Rect2 = (cs.get_node("P1Panel") as Control).get_global_rect()
	var p2_r: Rect2 = (cs.get_node("P2Panel") as Control).get_global_rect()
	var dom_r: Rect2 = (cs.get_node("P1Panel/InfoFooter/DomainLabel") as Control).get_global_rect()
	var meta_r: Rect2 = (cs.get_node("P1Panel/InfoFooter/MetaLabel") as Control).get_global_rect()
	var hex_r: Rect2 = hex_roster.get_global_rect()
	var p1_prev_dir: String = cs._get_preview_sprite_dir(cs._roster[cs._p1_idx])
	var p2_prev_dir: String = cs._get_preview_sprite_dir(cs._roster[cs._p2_idx])
	var transformed_ok: bool = p1_prev_dir.ends_with("_domain") and p2_prev_dir.ends_with("_domain")
	var no_overlap_1v1: bool = (not title_r.intersects(volver_r)) and (not title_r.intersects(mode_r)) and p1_r.encloses(dom_r) and p1_r.encloses(meta_r) and Rect2(0, 0, 1280, 720).encloses(hex_r) and (not hex_r.intersects(p1_r)) and (not hex_r.intersects(p2_r))
	gs.test_joy_count_override = 1
	gs.refresh_input_bindings()
	await _frames(2)
	var hint_1gp: String = cs._hint_label.text
	gs.test_joy_count_override = 2
	gs.refresh_input_bindings()
	await _frames(2)
	var hint_2gp: String = cs._hint_label.text
	gs.test_joy_count_override = -1
	gs.refresh_input_bindings()
	var cs_adapt_ok := hint_1gp.contains("WASD") and hint_1gp.contains("Mando") and hint_2gp.contains("J1/J2")
	# Bloqueo de 2P en móvil sin 2 mandos
	gs.test_mobile_override = true
	gs.test_joy_count_override = 0
	gs.refresh_input_bindings()
	cs._mode_btn.pressed.emit()
	await _frames(2)
	var mob_cpu_forced: bool = gs.vs_cpu and cs._hint_label.text.contains("Toca")
	gs.test_joy_count_override = 2
	gs.refresh_input_bindings()
	cs._mode_btn.pressed.emit()
	await _frames(2)
	var mob_2p_ok: bool = not gs.vs_cpu
	gs.test_mobile_override = false
	gs.test_joy_count_override = -1
	gs.vs_cpu = false
	gs.refresh_input_bindings()
	_check(grid_ok and transformed_ok and no_overlap_1v1 and cs_adapt_ok and mob_cpu_forced and mob_2p_ok, "Pantalla de selección: panal hexagonal (13 luchadores), previews transformados y avisos adaptables a mandos/móvil")
	# Selector de escenario estilo Injustice con temporizador y respaldo aleatorio
	cs._confirm_match()
	await _frames(2)
	var st_ov_ok: bool = (cs._stage_overlay != null and cs._stage_overlay.visible and cs._stage_cards.size() == gs.VERSUS_STAGES.size())
	cs._stage_idx = 2
	cs._refresh_stage_overlay()
	gs.selected_stage_layers = str(gs.VERSUS_STAGES[2].get("layers", ""))
	var st_pick_ok: bool = (gs.resolve_versus_stage_layers() == "res://assets/stages/carito_cafe")
	gs.selected_stage_layers = ""
	var st_rand_ok: bool = (not gs.resolve_versus_stage_layers().is_empty())
	cs._start_battle_background_preload("res://assets/stages/carito_cafe")
	cs._close_stage_select()
	_check(st_ov_ok and st_pick_ok and st_rand_ok and not cs._stage_animating, "Selector de escenario 1v1/2v2 elige mapa específico o aleatorio y precarga en segundo plano")
	cs.queue_free()
	await _frames(5)
	gs.tag_mode = true
	gs.vs_cpu = true
	var cs_tag: Node = load("res://scenes/character_select.tscn").instantiate()
	root.add_child(cs_tag)
	await _frames(5)
	var tag_p1_r: Rect2 = (cs_tag.get_node("P1Panel") as Control).get_global_rect()
	var tag_p2_r: Rect2 = (cs_tag.get_node("P2Panel") as Control).get_global_rect()
	var slots_ok: bool = cs_tag._slot_btns.size() == 4
	for sb in cs_tag._slot_btns:
		var sr: Rect2 = (sb as Control).get_global_rect()
		if sr.intersects(tag_p1_r) or sr.intersects(tag_p2_r):
			slots_ok = false
	_check(slots_ok, "Pantalla de selección 2v2 Tag: 4 slots centrales sin solapar paneles P1/P2")
	cs_tag.queue_free()
	await _frames(5)

	# --- Carito ("La Barista Felina", c8) ---
	gs.tag_mode = false
	gs.p1_id = "c8"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_caro: Node = load("res://scenes/match.tscn").instantiate()
	m_caro.skip_intro = true
	root.add_child(m_caro)
	await _frames(100)
	var p8: Fighter = m_caro.f1
	var opp8: Fighter = m_caro.f2
	p8.position.x = -120.0
	opp8.position.x = 120.0
	_check(p8.rig != null and p8._domain_frames != null and p8.carito_aura != null, "Carito carga sprites base, Transformación Gatuna y CaritoAura")
	p8.hp = 850.0
	p8._coffee_cat()
	_check(p8.hp > 850.0 and p8.coffee_time > 0.0 and p8.carito_aura.active, "Carito 'Arte Latte Perfecto' cura, da velocidad y activa CaritoAura")
	var hp_c8_0 := opp8.hp
	p8.start_attack("sa")
	await _frames(40)
	_check(opp8.hp < hp_c8_0, "Carito 'Zarpazo Latte' impacta al rival (%.0f -> %.0f)" % [hp_c8_0, opp8.hp])
	var hp_c8_1 := opp8.hp
	p8.start_attack("sd")
	await _frames(20)
	opp8.position.x = p8.position.x + 190.0
	await _frames(15)
	_check(opp8.hp < hp_c8_1, "Carito '¡Michi al Ataque!' hace que el gatito salte y arañe al rival (%.0f -> %.0f)" % [hp_c8_1, opp8.hp])
	p8.meter = 100.0
	p8.start_domain()
	_check(p8.domain_on and p8.carito_aura.neko_mode and p8.rig.sprite_frames == p8._domain_frames, "Dominio de Carito 'Santuario Neko-Barista' activa Transformación Gatuna")
	p8.end_domain()
	_check(not p8.domain_on and p8.transform_time > 0.0 and p8.rig.sprite_frames == p8._domain_frames, "Carito mantiene su Transformación Gatuna tras acabar el dominio (%.1fs)" % p8.transform_time)
	_check(not MatchIntro.find_intro_video("carito").is_empty() and not MatchIntro.find_domain_video("carito").is_empty() and not MatchIntro.find_fatality_video("carito").is_empty(), "Videos de Carito instalados (intro, domain, fatality .ogv)")
	m_caro.mode = m_caro.M.FINISH
	opp8.visible = true
	await m_caro._do_fatality(p8, opp8)
	_check(not opp8.visible and m_caro.mode == m_caro.M.OVER, "Fatality de Carito 'Nueve Vidas en Taza' completa")
	m_caro.queue_free()
	await _frames(3)

	var intro_ok := true
	var all_chars := Roster.get_all()
	for ch in all_chars:
		if str(ch.intro_line).strip_edges().is_empty():
			intro_ok = false
		for opp_ch in all_chars:
			if opp_ch.id != ch.id and str(ch.intro_vs.get(opp_ch.id, "")).strip_edges().is_empty():
				intro_ok = false
	_check(intro_ok, "Todos los %d luchadores tienen frase base y diálogos personalizados intro_vs contra todo el roster" % all_chars.size())

	# --- Juls nueva habilidad 10 + 6 convergen -> ataque tocho GETSUGA 16 ---
	gs.tag_mode = false
	gs.p1_id = "c2"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_j16: Node = load("res://scenes/match.tscn").instantiate()
	m_j16.skip_intro = true
	root.add_child(m_j16)
	await _frames(100)
	var pj: Fighter = m_j16.f1
	var oppj: Fighter = m_j16.f2
	pj.position.x = -120.0
	oppj.position.x = 120.0
	var hp_j0 := oppj.hp
	pj._curse_16()
	_check(pj.fusion_16_active and pj.fusion_16_timer > 0.0, "Juls activa convergencia de 10♠ y 6♥")
	await _frames(120)
	_check(not pj.fusion_16_active and oppj.hp < hp_j0 - 140.0, "Juls fusiona 10 + 6 = 16 y dispara GETSUGA 16 impactando fuerte (%.0f -> %.0f)" % [hp_j0, oppj.hp])
	m_j16.queue_free()
	await _frames(3)

	# --- Ronald ("El Rey del Flow / Disco 80s", c9) ---
	gs.tag_mode = false
	gs.p1_id = "c9"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_ron: Node = load("res://scenes/match.tscn").instantiate()
	m_ron.skip_intro = true
	root.add_child(m_ron)
	await _frames(100)
	var p9: Fighter = m_ron.f1
	var opp9: Fighter = m_ron.f2
	p9.position.x = -120.0
	opp9.position.x = 120.0
	_check(p9.rig != null and p9._domain_frames != null and p9.ronald_aura != null, "Ronald carga sprites base, Transformación Disco 80s y RonaldAura")
	p9.hp = 850.0
	p9._disco_beat()
	_check(p9.hp > 850.0 and p9.coffee_time > 0.0 and p9.ronald_aura.active, "Ronald 'Subir el Beat' cura, da velocidad y activa RonaldAura")
	var hp_c9_0 := opp9.hp
	p9.start_attack("sa")
	await _frames(40)
	_check(opp9.hp < hp_c9_0, "Ronald 'Onda Groove' impacta al rival (%.0f -> %.0f)" % [hp_c9_0, opp9.hp])
	var hp_c9_1 := opp9.hp
	p9.start_attack("sd")
	await _frames(20)
	opp9.position.x = p9.position.x + 190.0
	await _frames(15)
	_check(opp9.hp < hp_c9_1, "Ronald 'Pista Electrizante' detona y lanza al rival (%.0f -> %.0f)" % [hp_c9_1, opp9.hp])
	p9.meter = 100.0
	p9.start_domain()
	_check(p9.domain_on and p9.ronald_aura.active and p9.rig.sprite_frames == p9._domain_frames, "Dominio de Ronald 'Fiebre Disco 80s' activa Transformación 80s")
	p9.end_domain()
	_check(not p9.domain_on and p9.transform_time > 0.0 and p9.rig.sprite_frames == p9._domain_frames, "Ronald mantiene su Transformación Disco 80s tras acabar el dominio (%.1fs)" % p9.transform_time)
	_check(not MatchIntro.find_intro_video("ronald").is_empty() and not MatchIntro.find_domain_video("ronald").is_empty() and not MatchIntro.find_fatality_video("ronald").is_empty(), "Videos de Ronald instalados (intro, domain, fatality .ogv)")
	m_ron.mode = m_ron.M.FINISH
	opp9.visible = true
	await m_ron._do_fatality(p9, opp9)
	_check(not opp9.visible and m_ron.mode == m_ron.M.OVER, "Fatality de Ronald 'Último Baile Mortal' completa")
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
	_check(opp9.hp == hp_parry_before and opp9.meter == 15.0 and opp9.state == Fighter.S.BLOCKSTUN, "Bloqueo perfecto (Parry) anula daño y suma +15 de barra")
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
	_check(dmg_blocked > 0.0 and dmg_blocked < 130.0 and p9.meter < 60.0 and p9.state == Fighter.S.BLOCKSTUN, "Bloqueo durante combo inicial de Dominio reduce el daño (%.1f), gasta energía (60 -> %.0f) y evita lanzamiento" % [dmg_blocked, p9.meter])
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
	await create_timer(4.2).timeout
	_check(p9.domain_on and opp9.hp == opp_hp_whiff and opp9.state == Fighter.S.IDLE, "Activar Dominio mirando al lado contrario activa el Dominio sin agarrar el combo inicial")
	p9.end_domain()
	await create_timer(0.55).timeout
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
		await _frames(2)
	_check(p9.domain_on and opp9.hp < opp_hp_before_cpu_dom and not opp9._ai_block, "CPU con bloqueo/tp residual recibe el combo inicial de Dominio del jugador")
	opp9.is_cpu = false
	p9.end_domain()
	await create_timer(0.55).timeout
	p9.reset_round(-120.0, 1)
	opp9.reset_round(120.0, -1)
	p9.active = true
	opp9.active = true
	p9.start_attack("sa")
	opp9.start_attack("sa")
	await _frames(30)
	_check(root.get_tree().get_nodes_in_group("projectiles").is_empty(), "Choque de proyectiles (Clash) destruye ambos proyectiles en el aire")
	m_ron.queue_free()
	await _frames(3)
	# --- Miguel Transformación en 2 Capas (Miguel Mago + Diosa Amor) ---
	gs.p1_id = "c4"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_mig: Node = load("res://scenes/match.tscn").instantiate()
	m_mig.skip_intro = true
	root.add_child(m_mig)
	await _frames(100)
	var pmig: Fighter = m_mig.f1
	pmig.meter = 100.0
	m_mig._on_domain_requested(pmig)
	await _frames(20)
	_check(m_mig.mode == m_mig.M.DOMAIN and pmig.rig.sprite_frames == pmig._domain_frames and pmig.goddess_rig != null and pmig.goddess_rig.visible, "Miguel inicia el combo de dominio ya transformado con Diosa Amor visible")
	await create_timer(4.6).timeout
	_check(pmig.domain_on and pmig.rig.sprite_frames == pmig._domain_frames and pmig.goddess_rig.visible, "Miguel carga miguel_domain y muestra Diosa Amor flotante")
	pmig.state = Fighter.S.HITSTUN
	pmig._sync_rig()
	_check(not pmig.goddess_rig.visible, "Diosa Amor se oculta cuando Miguel entra en HITSTUN")
	pmig.state = Fighter.S.IDLE
	pmig.end_domain()
	_check(not pmig.domain_on and pmig.transform_time > 0.0 and pmig.transform_time <= 5.0 and pmig.rig.sprite_frames == pmig._domain_frames and pmig.eloquence_aura.active, "Miguel mantiene Transformación Arcano + Diosa tras acabar el dominio (5.0s)")
	_check(not MatchIntro.find_domain_video("miguel").is_empty() and not MatchIntro.find_fatality_video("miguel", true).is_empty(), "Videos de Miguel transformado instalados (domain, fatality_domain .ogv)")
	m_mig.queue_free()
	await _frames(3)

	# --- Fabian ("El Relajado", c10: Aura separada + Mugetsu) ---
	gs.p1_id = "c10"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_fab: Node = load("res://scenes/match.tscn").instantiate()
	m_fab.skip_intro = true
	root.add_child(m_fab)
	await _frames(100)
	var pfab: Fighter = m_fab.f1
	var oppf: Fighter = m_fab.f2
	pfab.position.x = -120.0
	oppf.position.x = 120.0
	_check(pfab.rig != null and pfab._domain_frames != null and pfab.fabian_aura != null, "Fabian carga sprites base, Transformación Mugetsu y FabianAura separada")
	pfab.hp = 850.0
	pfab._fabian_zen()
	_check(pfab.hp > 850.0 and pfab.coffee_time > 0.0 and pfab.fabian_aura.active and not pfab.fabian_aura.mugetsu_mode, "Fabian 'Arquitectura Zen' cura, da velocidad y activa FabianAura base encima")
	var hp_f0 := oppf.hp
	pfab.start_attack("sa")
	await _frames(40)
	_check(oppf.hp < hp_f0, "Fabian 'Nodo Matriz' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_f0, oppf.hp])
	var hp_f1 := oppf.hp
	pfab.start_attack("sd")
	await _frames(15)
	oppf.position.x = pfab.position.x + 190.0
	await _frames(20)
	_check(oppf.hp < hp_f1, "Fabian 'Arquitectura de Variables' trampa detona y lanza al rival (%.0f -> %.0f)" % [hp_f1, oppf.hp])
	pfab.meter = 100.0
	pfab.start_domain()
	_check(pfab.domain_on and pfab.fabian_aura.active and pfab.fabian_aura.mugetsu_mode and pfab.rig.sprite_frames == pfab._domain_frames, "Dominio de Fabian 'Arquitectura Final: Mugetsu' activa Transformación y aura Mugetsu")
	pfab.end_domain()
	_check(not pfab.domain_on and pfab.transform_time > 0.0 and pfab.rig.sprite_frames == pfab._domain_frames and pfab.fabian_aura.mugetsu_mode, "Fabian mantiene Transformación Mugetsu tras acabar dominio (%.1fs)" % pfab.transform_time)
	_check(not MatchIntro.find_intro_video("fabian").is_empty() and not MatchIntro.find_domain_video("fabian").is_empty() and not MatchIntro.find_fatality_video("fabian", false).is_empty() and not MatchIntro.find_fatality_video("fabian", true).is_empty(), "Videos de Fabian instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_fab.mode = m_fab.M.FINISH
	oppf.visible = true
	await m_fab._do_fatality(pfab, oppf)
	_check(not oppf.visible and m_fab.mode == m_fab.M.OVER, "Fatality de Fabian 'Cero Absoluto: Mugetsu' completa")
	m_fab.queue_free()
	await _frames(3)

	# --- Santiago ("El Titán del Hierro", c11: Toji/Titán + aura y objetos separados) ---
	gs.p1_id = "c11"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_san: Node = load("res://scenes/match.tscn").instantiate()
	m_san.skip_intro = true
	root.add_child(m_san)
	await _frames(100)
	var psan: Fighter = m_san.f1
	var oppsan: Fighter = m_san.f2
	psan.position.x = -120.0
	oppsan.position.x = 120.0
	_check(psan.rig != null and psan._domain_frames != null and psan.santiago_aura != null and psan.santiago_aura.z_index == -1, "Santiago carga sprites base, Transformación Titán y SantiagoAura detrás del sprite")
	psan.hp = 900.0
	psan._santiago_preworkout()
	_check(psan.hp > 900.0 and psan.coffee_time > 0.0 and psan.santiago_aura.active and not psan.santiago_aura.titan_mode, "Santiago 'Pre-Entreno' cura, da velocidad y activa SantiagoAura base detrás")
	var hp_s0 := oppsan.hp
	psan.start_attack("sa")
	await _frames(40)
	_check(oppsan.hp < hp_s0, "Santiago 'Disco de 45 lb' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_s0, oppsan.hp])
	var hp_s1 := oppsan.hp
	psan.start_attack("sd")
	await _frames(15)
	oppsan.position.x = psan.position.x + 190.0
	await _frames(20)
	_check(oppsan.hp < hp_s1, "Santiago 'Récord Personal' trampa detona y lanza al rival (%.0f -> %.0f)" % [hp_s1, oppsan.hp])
	psan.meter = 100.0
	psan.start_domain()
	_check(psan.domain_on and psan.santiago_aura.active and psan.santiago_aura.titan_mode and psan.rig.sprite_frames == psan._domain_frames, "Dominio de Santiago 'Templo del Hierro' activa Transformación Toji/Titán y aura")
	psan.end_domain()
	_check(not psan.domain_on and psan.transform_time > 0.0 and psan.rig.sprite_frames == psan._domain_frames and psan.santiago_aura.titan_mode, "Santiago mantiene Transformación Titán tras acabar dominio (%.1fs)" % psan.transform_time)
	_check(not MatchIntro.find_intro_video("santiago").is_empty() and not MatchIntro.find_domain_video("santiago").is_empty() and not MatchIntro.find_fatality_video("santiago", false).is_empty() and not MatchIntro.find_fatality_video("santiago", true).is_empty(), "Videos de Santiago instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_san.mode = m_san.M.FINISH
	oppsan.visible = true
	await m_san._do_fatality(psan, oppsan)
	_check(not oppsan.visible and m_san.mode == m_san.M.OVER, "Fatality de Santiago 'Impacto Sísmico: PR Máximo' completa")
	m_san.queue_free()
	await _frames(3)

	# --- Borrego ("El Ángel Perezoso", c12: Ángel Sereno + aura/alas separadas) ---
	gs.p1_id = "c12"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_bor: Node = load("res://scenes/match.tscn").instantiate()
	m_bor.skip_intro = true
	root.add_child(m_bor)
	await _frames(100)
	var pbor: Fighter = m_bor.f1
	var oppbor: Fighter = m_bor.f2
	pbor.position.x = -120.0
	oppbor.position.x = 120.0
	_check(pbor.rig != null and pbor._domain_frames != null and pbor.borrego_aura != null and pbor.borrego_aura.z_index == -1, "Borrego carga sprites base, Transformación Serafín y BorregoAura detrás del sprite")
	pbor.hp = 900.0
	pbor._borrego_siesta()
	_check(pbor.hp > 900.0 and pbor.coffee_time > 0.0 and pbor.borrego_aura.active and not pbor.borrego_aura.angel_mode, "Borrego 'Siesta Estratégica' cura, da velocidad y activa BorregoAura base detrás")
	var hp_b0 := oppbor.hp
	pbor.start_attack("sa")
	await _frames(40)
	_check(oppbor.hp < hp_b0, "Borrego 'Pluma Celestial' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_b0, oppbor.hp])
	var hp_b1 := oppbor.hp
	pbor.start_attack("sd")
	await _frames(15)
	oppbor.position.x = pbor.position.x + 190.0
	await _frames(20)
	_check(oppbor.hp < hp_b1, "Borrego 'Sello Celestial' trampa detona y lanza al rival (%.0f -> %.0f)" % [hp_b1, oppbor.hp])
	pbor.meter = 100.0
	pbor.start_domain()
	_check(pbor.domain_on and pbor.borrego_aura.active and pbor.borrego_aura.angel_mode and pbor.rig.sprite_frames == pbor._domain_frames, "Dominio de Borrego 'Santuario del Séptimo Descanso' activa Ángel Sereno y alas aura")
	pbor.end_domain()
	_check(not pbor.domain_on and pbor.transform_time > 0.0 and pbor.rig.sprite_frames == pbor._domain_frames and pbor.borrego_aura.angel_mode, "Borrego mantiene Transformación Serafín tras acabar dominio (%.1fs)" % pbor.transform_time)
	_check(not MatchIntro.find_intro_video("borrego").is_empty() and not MatchIntro.find_domain_video("borrego").is_empty() and not MatchIntro.find_fatality_video("borrego", false).is_empty() and not MatchIntro.find_fatality_video("borrego", true).is_empty(), "Videos de Borrego instalados (intro, domain, fatality, fatality_domain .ogv)")
	pbor.meter = 40.0
	m_bor._on_domain_requested(pbor)
	_check(not pbor.domain_on and not m_bor._domain_busy, "Guard de Dominio rechaza activar si barra < 100%%")
	pbor.meter = 100.0
	oppbor.domain_on = true
	m_bor._on_domain_requested(pbor)
	_check(not pbor.domain_on and not m_bor._domain_busy, "Guard de Dominio rechaza activar dentro de otro Dominio")
	oppbor.domain_on = false
	pbor.hp = 0.0
	m_bor._on_domain_requested(pbor)
	_check(not m_bor._domain_busy, "Guard de Dominio rechaza activar si el luchador ya está en 0 HP")
	pbor.hp = 10.0
	pbor.state = Fighter.S.IDLE
	oppbor.start_attack("sa")
	await _frames(8)
	m_bor._on_domain_requested(pbor)
	await _frames(2)
	var proj_cleared := true
	for pr in get_nodes_in_group("projectiles"):
		if is_instance_valid(pr) and not pr.is_queued_for_deletion():
			proj_cleared = false
	pbor.take_hit(oppbor, oppbor.data.moves["heavy"])
	var invuln_ok: bool = (m_bor._domain_busy and pbor.domain_invuln and is_equal_approx(pbor.hp, 10.0) and proj_cleared)
	while m_bor._domain_busy:
		await _frames(2)
	pbor.end_domain()
	pbor.transform_time = 0.0
	pbor.domain_invuln = false
	m_bor.domain_stage.visible = false
	m_bor.stage.visible = true
	m_bor.overlay.color = Color(0, 0, 0, 0)
	oppbor.hp = oppbor.data.max_hp
	_check(invuln_ok, "Al activar Dominio limpia proyectiles e invulnerabiliza al usuario para evitar muerte buggeada")
	m_bor.mode = m_bor.M.FINISH
	oppbor.visible = true
	await m_bor._do_fatality(pbor, oppbor)
	_check(not oppbor.visible and m_bor.mode == m_bor.M.OVER, "Fatality de Borrego 'Juicio del Descanso' completa")
	m_bor.queue_free()
	await _frames(3)

	# --- Wilson ("Cumbre Sin Caretas", c13: Versus + Arcade únicamente, excluido de Modo Historia) ---
	var story_ids := []
	for sc_c: CharacterData in Roster.get_story_roster():
		story_ids.append(sc_c.id)
	_check(Roster.get_all().size() == 13 and not ("c13" in story_ids), "Wilson (c13) entra en plantel general (13) pero queda excluido de Modo Historia (12)")
	gs.p1_id = "c13"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	var m_wil: Node = load("res://scenes/match.tscn").instantiate()
	m_wil.skip_intro = true
	root.add_child(m_wil)
	await _frames(100)
	var pwil: Fighter = m_wil.f1
	var oppwil: Fighter = m_wil.f2
	pwil.position.x = -120.0
	oppwil.position.x = 120.0
	_check(pwil.rig != null and pwil._domain_frames != null and pwil.wilson_aura != null and pwil.wilson_aura.z_index == -1 and pwil._base_frames.has_animation("intro") and pwil._base_frames.has_animation("throw") and pwil._domain_frames.has_animation("throw"), "Wilson carga sprites base, Transformación Cumbre, throw y WilsonAura detrás del sprite")
	pwil.hp = 900.0
	pwil._wilson_segundo_aire()
	_check(pwil.hp > 900.0 and pwil.coffee_time > 0.0 and pwil.wilson_aura.active and not pwil.wilson_aura.summit_mode, "Wilson 'Segundo Aire' cura, da velocidad y activa WilsonAura base detrás")
	var hp_w0 := oppwil.hp
	pwil.start_attack("sa")
	await _frames(40)
	_check(oppwil.hp < hp_w0, "Wilson '¡Sin Excusas!' proyectil separado impacta al rival (%.0f -> %.0f)" % [hp_w0, oppwil.hp])
	var hp_w1 := oppwil.hp
	pwil.start_attack("sd")
	await _frames(15)
	oppwil.position.x = pwil.position.x + 190.0
	await _frames(20)
	_check(oppwil.hp < hp_w1, "Wilson '¡Fuera Caretas!' trampa detona y lanza al rival (%.0f -> %.0f)" % [hp_w1, oppwil.hp])
	pwil.meter = 100.0
	pwil.start_domain()
	_check(pwil.domain_on and pwil.wilson_aura.active and pwil.wilson_aura.summit_mode and pwil.rig.sprite_frames == pwil._domain_frames and ResourceLoader.exists("res://assets/stages/wilson_domain/sky.png") and ResourceLoader.exists("res://assets/stages/wilson_domain/floor.png"), "Dominio de Wilson 'Cumbre Sin Caretas' activa transformación, aura y escenario andino")
	pwil.end_domain()
	_check(not pwil.domain_on and pwil.transform_time > 0.0 and pwil.rig.sprite_frames == pwil._domain_frames and pwil.wilson_aura.summit_mode, "Wilson mantiene Transformación Cumbre tras acabar dominio (%.1fs)" % pwil.transform_time)
	_check(not MatchIntro.find_intro_video("wilson").is_empty() and not MatchIntro.find_domain_video("wilson").is_empty() and not MatchIntro.find_fatality_video("wilson", false).is_empty() and not MatchIntro.find_fatality_video("wilson", true).is_empty(), "Videos de Wilson instalados (intro, domain, fatality, fatality_domain .ogv)")
	m_wil.mode = m_wil.M.FINISH
	oppwil.visible = true
	await m_wil._do_fatality(pwil, oppwil)
	_check(not oppwil.visible and m_wil.mode == m_wil.M.OVER, "Fatality de Wilson 'Avalancha Sin Filtros' completa")
	m_wil.queue_free()
	await _frames(3)

	# --- Modo Historia OOP: Ruta de Abner (c1) + story_hub + story_cutscene ---
	var ab_route: StoryRouteData = StoryRoutes.get_route("c1")
	_check(ab_route != null and ab_route.get_chapter_count() == 12, "Modo Historia: ruta de Abner carga sus 12 capítulos OOP")
	var valid_chapters := true
	for i in ab_route.get_chapter_count():
		var ch: StoryChapterData = ab_route.get_chapter(i)
		if ch == null or ch.rival_id.is_empty() or ch.stage_layers.is_empty() or ch.intro_lines.is_empty():
			valid_chapters = false
	_check(valid_chapters, "Modo Historia: los 12 capítulos de Abner tienen rival, escenario y diálogos válidos")
	var prev_story_diff: int = gs.story_difficulty
	var prev_story_prog: Dictionary = gs.story_progress.duplicate()
	gs.story_progress.clear()
	gs.story_progress["c1_d1"] = 2
	gs.story_progress["c1_d3"] = 7
	gs.story_difficulty = 1
	var diff_save_ok: bool = gs.get_story_completed("c1", 1) == 2 and gs.get_story_completed("c1", 3) == 7 and gs.get_story_completed("c1") == 2 and gs.get_story_completed("c1", 2) == 0
	_check(diff_save_ok, "Modo Historia guarda partidas independientes por cada dificultad (Fácil vs Difícil)")
	gs.story_difficulty = 4
	var ch_cfg_ok: bool = gs.start_story_chapter("c1", 0) and gs.story_mode and gs.p1_id == "c1" and gs.p2_id == "c8" and gs.vs_cpu and gs.cpu_level == 4
	_check(ch_cfg_ok, "GameState.start_story_chapter('c1', 0) respeta dificultad elegida y configura combate vs Carito")
	gs.story_progress = prev_story_prog
	gs.story_difficulty = prev_story_diff

	var car_route: StoryRouteData = StoryRoutes.get_route("c8")
	_check(car_route != null and car_route.get_chapter_count() == 8, "Modo Historia: ruta de Carito carga sus 8 capítulos OOP")
	var car_valid := true
	for i in car_route.get_chapter_count():
		var ch_c: StoryChapterData = car_route.get_chapter(i)
		if ch_c == null or ch_c.rival_id.is_empty() or ch_c.stage_layers.is_empty() or ch_c.intro_lines.is_empty():
			car_valid = false
	_check(car_valid, "Modo Historia: los 8 capítulos de Carito tienen rival, escenario y diálogos válidos")
	var car_duo_1: bool = gs.start_story_chapter("c8", 4) and gs.tag_mode and gs.p1_id == "c8" and gs.p1_partner_id == "c9" and gs.p2_id == "c2" and gs.p2_partner_id == "c4"
	var car_duo_2: bool = gs.start_story_chapter("c8", 7) and gs.tag_mode and gs.p1_id == "c8" and gs.p1_partner_id == "c1" and gs.p2_id == "c7" and gs.p2_partner_id == "c12"
	_check(car_duo_1 and car_duo_2, "Modo Historia Carito: Cap. 5 (con Ronald) y Cap. 8 (con Abner) activan 2v2 correctamente")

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
	_check(tri_ok and tri_duo_ok, "Trilogía Aldana/Juls/Negro: 3 rutas de 5 caps y finales 2v2 vs Cristian+Fabián")
	gs.story_mode = false
	gs.tag_mode = false
	gs.story_route_id = "c1"
	gs.story_chapter_idx = 0

	var ss: Node = load("res://scenes/story_select.tscn").instantiate()
	root.add_child(ss)
	await _frames(4)
	var ss_grid_ok: bool = ss._roster_grid.get_child_count() == 12
	ss.select_character_by_id("c4")
	ss._try_open_difficulty()
	var ss_locked_ok: bool = not ss._diff_open
	ss.select_character_by_id("c1")
	ss._try_open_difficulty()
	var ss_open_ok: bool = ss._diff_open and ss._diff_overlay.visible and ss._diff_buttons.size() == 4
	_check(ss_grid_ok and ss_locked_ok and ss_open_ok, "StorySelect muestra 12 personajes, bloquea los oscurecidos sin historia y abre modal de 4 dificultades para Abner")
	ss.queue_free()
	await _frames(2)

	var sh: Node = load("res://scenes/story_hub.tscn").instantiate()
	root.add_child(sh)
	await _frames(4)
	_check(sh._road_path.get_point_count() == 12 and sh._clouds_layer.get_child_count() >= 12 and sh._title_label.text.contains("ABNER") and sh._map_viewport.offset_top == 62.0, "StoryHub limpio muestra mapa completo con 12 nodos, título de protagonista/dificultad y nubes dinámicas")
	var cloud0: Control = sh._clouds_layer.get_child(0)
	sh._center_map_on(Vector2(220, 140))
	await _frames(2)
	var a_before: float = cloud0.modulate.a
	sh._center_map_on(Vector2(1900, 220))
	await _frames(2)
	_check(sh._map_canvas.position.x < -100.0 and cloud0.modulate.a > a_before, "Mapa scrolleable mueve cámara y despeja/opaca nubes dinámicamente")
	var ab_map_ok: bool = (sh._map_bg.texture != null and sh._map_bg.texture.resource_path.ends_with("story_map_bg.png") and sh._road_path.get_point_count() == 12)
	sh._select_route("c8")
	await _frames(2)
	var car_map_ok: bool = (sh._map_bg.texture != null and sh._map_bg.texture.resource_path.ends_with("story_map_carito.png") and sh._road_path.get_point_count() == 8)
	sh._select_route("c3")
	await _frames(2)
	var tri_map_ok: bool = (sh._map_bg.texture != null and sh._map_bg.texture.resource_path.ends_with("story_map_trio.png") and sh._road_path.get_point_count() == 5 and StoryRoutes.get_route("c2").map_texture_path == "res://assets/ui/story_map_trio.png" and StoryRoutes.get_route("c5").map_texture_path == "res://assets/ui/story_map_trio.png")
	_check(ab_map_ok and car_map_ok and tri_map_ok, "StoryHub usa mapa personalizado para Carito (8 nodos) y para el Trío (5 nodos) sin usar el de 12 de Abner")
	sh.queue_free()
	await _frames(2)
	var all_vids_ok := ResourceLoader.exists(ab_route.ending_video_path)
	for i in ab_route.get_chapter_count():
		if not ResourceLoader.exists(ab_route.get_chapter(i).video_path):
			all_vids_ok = false
	_check(all_vids_ok, "Los 12 videos de capítulos + ending .ogv están instalados en assets/story/videos/abner/")
	gs.start_story_chapter("c1", 0)
	var sc: Node = load("res://scenes/story_cutscene.tscn").instantiate()
	root.add_child(sc)
	await _frames(4)
	_check(sc._showing_video and sc._video_layer.visible and not sc._dialogue_layer.visible, "StoryCutscene reproduce video intro .ogv cuando está instalado")
	sc._stop_video_and_continue()
	await _frames(2)
	_check(not sc._showing_video and not sc._dialogue_layer.visible, "Al saltar/terminar el video avanza directo al combate sin diálogo estático")
	sc.queue_free()
	await _frames(2)

	# --- Crónicas del Parche: Biblioteca y Cuento ilustrado de Abner ---
	var ab_book: StoryBookData = StoryBooks.get_book("c1")
	_check(ab_book != null and not ab_book.hook.is_empty() and ab_book.get_spread_count() >= 5, "StoryBooks carga el cuento de Abner con gancho inicial y %d láminas" % (ab_book.get_spread_count() if ab_book != null else 0))
	var car_book: StoryBookData = StoryBooks.get_book("c8")
	_check(car_book != null and not car_book.hook.is_empty() and car_book.get_spread_count() >= 4, "StoryBooks carga el cuento de Carito con gancho inicial y %d láminas" % (car_book.get_spread_count() if car_book != null else 0))
	var tri_books_ok := true
	for tb_id: String in ["c2", "c3", "c5"]:
		var tb: StoryBookData = StoryBooks.get_book(tb_id)
		if tb == null or tb.hook.is_empty() or tb.get_spread_count() < 3:
			tri_books_ok = false
	_check(tri_books_ok, "StoryBooks carga los cuentos de Juls, Aldana y Negro con 3 láminas cada uno")
	_check(StoryBooks.is_unlocked("c1", gs) and not StoryBooks.is_unlocked("c2", gs), "StoryBooks tiene a Abner desbloqueado para vista previa y el resto sellados")
	var sb: Node = load("res://scenes/story_books.tscn").instantiate()
	root.add_child(sb)
	await _frames(4)
	var sb_shelf_ok: bool = sb._books_grid.get_child_count() == 12
	sb.select_book_by_id("c1")
	sb._try_open_selected_book()
	await _frames(3)
	var sb_open_ok: bool = sb._book_open and sb._spread_idx == 0
	sb._turn_page(1)
	await _frames(2)
	var sb_turn_ok: bool = sb._spread_idx == 1
	sb._close_book()
	await _frames(2)
	var sb_close_ok: bool = not sb._book_open
	_check(sb_shelf_ok and sb_open_ok and sb_turn_ok and sb_close_ok, "StoryBooks abre libro animado, pasa páginas y vuelve a la estantería")
	sb.queue_free()
	await _frames(2)

	# --- Cap. 12 Consejo del Parche (5 jefes estilo Hollow Knight + incursiones) ---
	var ch12: StoryChapterData = ab_route.get_chapter(11)
	_check(ch12.gauntlet_ids == ["c2", "c3", "c5", "c10", "c7"], "Cap. 12 tiene la fila exacta de 5 jefes: Juls, David, Negro, Fabian, Cristian")
	_check(gs.start_story_chapter("c1", 11) and gs.story_gauntlet_ids.size() == 5 and gs.tag_mode, "GameState inicia Cap. 12 en modo Tag (Abner+Carito) vs 5 jefes")
	var m_g: Node = load("res://scenes/match.tscn").instantiate()
	m_g.skip_intro = true
	root.add_child(m_g)
	await _frames(100)
	_check(m_g.gauntlet != null and m_g.gauntlet.current_idx == 0 and m_g.f2.data.id == "c2" and m_g.gauntlet.boss_fighters.size() == 5, "Consejo del Parche precarga 5 jefes y arranca con Juls en arena")
	var council_z_ok: bool = (m_g.gauntlet._bg.z_index < m_g.f1.z_index)
	for bf_z: Fighter in m_g.gauntlet.boss_fighters:
		if bf_z.z_index <= m_g.gauntlet._bg.z_index or bf_z.z_index != 10:
			council_z_ok = false
	_check(council_z_ok, "Tronos del Consejo quedan detrás de P1 y todos los jefes (z_index %d < 10)" % m_g.gauntlet._bg.z_index)
	m_g.gauntlet._spawn_raid_wave(m_g, 1)
	await _frames(6)
	var has_raid := false
	for child in m_g.get_children():
		if child is BossRaidStriker:
			has_raid = true
	_check(has_raid, "BossRaidStriker lanza incursión telegrafiada desde el Consejo")
	# Regresión 1: KO a jefe dentro de M.DOMAIN cambia al siguiente jefe sin cortar la pelea ni dar victoria anticipada
	m_g.mode = m_g.M.DOMAIN
	var dom_swap_ok: bool = await m_g.gauntlet.handle_boss_ko(m_g, m_g.f2)
	m_g.mode = m_g.M.FIGHT
	m_g.f2.active = true
	_check(dom_swap_ok and m_g.gauntlet.current_idx == 1 and m_g.f2.data.id == "c3" and m_g.mode == m_g.M.FIGHT, "Al caer Juls (incluso en Dominio) entra Aldana (David) precargado sin cortar la pelea")
	# Regresión 2: si caen Abner y Carito en Oportunidad 1, P1 tiene 2da oportunidad conservando el jefe actual (#2 David)
	m_g.f2.hp = 220.0
	m_g.teams[0][0].hp = 0.0
	m_g.teams[0][1].hp = 1.0
	m_g.active_idx[0] = 1
	m_g.f1 = m_g.teams[0][1]
	m_g.f1.tag_invuln = 0.0
	m_g.f1.take_hit(m_g.f2, m_g.f2.data.moves["heavy"])
	await create_timer(3.2).timeout
	_check(m_g.wins[1] == 1 and m_g.round_no == 2 and m_g.mode == m_g.M.FIGHT and m_g.gauntlet.current_idx == 1 and m_g.f1.hp > 0.0 and is_equal_approx(m_g.f2.hp, 220.0), "Cap. 12 da 2 oportunidades a Abner+Carito y conserva el avance contra el jefe actual")
	# Regresión 3: derrotar al jefe 5/5 termina el combate en victoria
	m_g.gauntlet.current_idx = 4
	m_g.f2 = m_g.gauntlet.boss_fighters[4]
	m_g.f2.hp = 1.0
	m_g.f2.tag_invuln = 0.0
	m_g.f2.take_hit(m_g.f1, m_g.f1.data.moves["heavy"])
	await _frames(4)
	_check(m_g.wins[0] == 2 and m_g.mode == m_g.M.OVER, "Derrotar al 5to jefe cierra el Consejo del Parche en victoria")
	var btn_final_ok: bool = (m_g.hud._btn_story_next != null and m_g.hud._btn_story_next.visible and not m_g.hud._btn_revancha.visible and m_g.hud._btn_story_next.texture_normal != null and "VER FINAL" in m_g.hud._btn_story_next.tooltip_text)
	gs.story_chapter_idx = 0
	m_g._match_over(m_g.f1)
	var btn_next_ok: bool = (m_g.hud._btn_story_next != null and m_g.hud._btn_story_next.visible and not m_g.hud._btn_revancha.visible and m_g.hud._btn_story_next.texture_normal != null and "SIGUIENTE NIVEL" in m_g.hud._btn_story_next.tooltip_text)
	gs.story_chapter_idx = 11
	_check(btn_final_ok and btn_next_ok, "Historia muestra botones estilizados 'SIGUIENTE NIVEL' entre capítulos y 'VER FINAL' tras Cap. 12")
	# Regresión flujo Siguiente nivel -> video del siguiente capítulo (.ogv) antes de pelear
	_check(gs.start_story_chapter("c1", 1) and gs.story_cutscene_phase == "intro", "Avanzar al Cap. 2 prepara fase 'intro' con el video del capítulo")
	var sc_next: Node = load("res://scenes/story_cutscene.tscn").instantiate()
	root.add_child(sc_next)
	await _frames(4)
	_check(sc_next._showing_video and sc_next._video_layer.visible and not sc_next._dialogue_layer.visible, "Al pulsar Siguiente nivel se reproduce el video del siguiente capítulo antes del combate")
	sc_next.queue_free()
	await _frames(2)
	gs.start_story_chapter("c1", 11)
	# Regresión 4: timeout en Cap. 12 congela y muestra menú final
	m_g.mode = m_g.M.FIGHT
	m_g.f1.active = true
	m_g.f2.active = true
	m_g.teams[0][0].hp = 120.0
	m_g.teams[0][1].hp = 80.0
	m_g.f2.hp = 500.0
	m_g._time_over()
	await create_timer(1.85).timeout
	var leftover_raid := false
	for child in m_g.get_children():
		if child is BossRaidStriker:
			leftover_raid = true
	_check(m_g.mode == m_g.M.OVER and not m_g.f1.active and not m_g.f2.active and not leftover_raid and m_g.hud._menu.visible, "Tiempo agotado en Cap. 12 congela luchadores, limpia incursiones y habilita botones finales")
	m_g.queue_free()
	await _frames(3)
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
	root.add_child(m_int)
	await create_timer(1.65).timeout
	var f1_i: Fighter = m_int.f1
	var f2_i: Fighter = m_int.f2
	f2_i.state = Fighter.S.IDLE
	f2_i.position = Vector2(220.0, m_int.GROUND_Y)
	f2_i.facing = -1
	f2_i._ai_block = true
	f2_i._parry_window = 0.0
	f2_i.guard = Fighter.MAX_GUARD
	var g_hp_before := f2_i.hp
	f2_i.take_hit(f1_i, f1_i.data.moves["heavy"])
	_check(f2_i.guard < Fighter.MAX_GUARD and f2_i.state == Fighter.S.BLOCKSTUN, "Bloqueo drena barra de guardia (%.1f)" % f2_i.guard)
	f2_i.guard = 8.0
	f2_i.state = Fighter.S.IDLE
	f2_i.take_hit(f1_i, f1_i.data.moves["heavy"])
	_check(f2_i.state == Fighter.S.HITSTUN and is_equal_approx(f2_i.guard, Fighter.MAX_GUARD), "Guardia en 0 rompe bloqueo con aturdimiento y reinicia barra")
	f2_i.state = Fighter.S.IDLE
	f2_i.hp = g_hp_before
	f2_i._ai_block = true
	f2_i._parry_window = 0.0
	f2_i.take_hit(f1_i, f1_i.data.moves["guard_break"])
	_check(f2_i.state == Fighter.S.HITSTUN and f2_i.hp < g_hp_before - 25.0 and f2_i.guard < Fighter.MAX_GUARD, "Ataque Rompeguardia atraviesa bloqueo y daña completo")
	f2_i._ai_block = false
	_check(m_int._stage_props.size() == 2 and m_int._stage_props[0].state == StageInteractable.State.READY, "Versus genera 2 objetos interactivos listos en el escenario")
	var prop0: StageInteractable = m_int._stage_props[0]
	f1_i.state = Fighter.S.IDLE
	f1_i.position = Vector2(prop0.position.x, m_int.GROUND_Y)
	f2_i.state = Fighter.S.IDLE
	f2_i.position = Vector2(prop0.position.x + 280.0, m_int.GROUND_Y)
	f2_i.facing = -1
	f2_i.guard = Fighter.MAX_GUARD
	f2_i._ai_block = true
	f2_i._parry_window = 0.0
	m_int._on_interact_requested(f1_i)
	_check(prop0.state != StageInteractable.State.READY, "Luchador recoge el objeto interactivo al pulsar interactuar")
	_check(f1_i.rig != null and f1_i.rig.sprite_frames.has_animation("throw") and f1_i.scripted_anim == "throw", "Luchador reproduce animación propia 'throw' al recoger/lanzar objeto")
	await create_timer(0.85).timeout
	_check(f2_i.guard <= Fighter.MAX_GUARD - 35.0 and prop0.state == StageInteractable.State.USED, "Objeto lanzado impacta guardia (-38) y queda USED hasta la siguiente ronda")
	var all_throw_ok := true
	for c_d: CharacterData in Roster.get_all():
		for dir_cand: String in [c_d.sprite_dir, c_d.sprite_dir + "_domain"]:
			var sf_t := SpriteRig.get_or_build_frames(dir_cand)
			if sf_t == null or not sf_t.has_animation("throw") or sf_t.get_frame_count("throw") != 8:
				all_throw_ok = false
	_check(all_throw_ok, "Todos los 12 luchadores (base y dominio) cargan animación 'throw' de 8 frames")
	f2_i._ai_block = false
	prop0.reset_for_round()
	_check(prop0.state == StageInteractable.State.READY and prop0.visible, "Nueva ronda restaura los objetos del escenario a READY")
	gs.test_mobile_override = true
	gs.test_joy_count_override = 0
	gs.refresh_input_bindings()
	m_int.touch_controls.set_combat_visible(true)
	f1_i.position.x = prop0.position.x
	m_int.domain_stage.visible = true
	m_int._set_stage_props_visible(false)
	await _frames(2)
	m_int._on_interact_requested(f1_i)
	var domain_prop_blocked_ok: bool = (not m_int.touch_controls._interact_anchor.visible and prop0.state == StageInteractable.State.READY)
	m_int.domain_stage.visible = false
	m_int._set_stage_props_visible(true)
	m_int.touch_controls.set_combat_visible(false)
	gs.test_mobile_override = false
	gs.test_joy_count_override = -1
	gs.refresh_input_bindings()
	_check(domain_prop_blocked_ok, "En Dominio se oculta botón táctil ¡LANZAR! y se bloquea recoger objetos bajo el escenario")
	var ai_chk := CpuAI.new(f2_i, 3)
	var ai_out := ai_chk.tick(0.016)
	_check(ai_out.has("block") and ai_chk._block_cd >= 0.0, "CpuAI balanceada con cooldown de bloqueo funciona sin errores")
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
	_check(all_stage_props_ok and no_domain_in_versus_ok, "Escenarios Versus tienen 2 StageProps válidos y 0 mapas de Dominio colados")
	m_int.queue_free()
	await _frames(3)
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
	_check(fl_1v1.size() == 8 and fl_2v2.size() == 8 and seen_rivals.size() == 8 and not seen_rivals.has("c1") and fl_1v1[6]["role"] == "SUB-JEFE" and fl_1v1[7]["role"] == "JEFE FINAL", "ArcadeTowerData genera 8 pisos sin repetir rivales, con Sub-Jefe y Jefe Final")

	var mm_arc: Node = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(mm_arc)
	await _frames(3)
	_check(mm_arc._arcade_overlay != null and mm_arc._btn_arc_1v1 != null and mm_arc._btn_arc_2v2 != null and mm_arc._btn_arc_coop is TextureButton and mm_arc._btn_arc_coop.texture_normal != null, "MainMenu incluye modal 1v1 / 2v2 / 2v2 Co-op con TextureButton gráfico para la Torre Arcade")
	mm_arc.queue_free()
	await _frames(2)

	gs.arcade_tag_mode = false
	var arc_sel_1v1: Node = load("res://scenes/arcade_select.tscn").instantiate()
	root.add_child(arc_sel_1v1)
	await _frames(4)
	var arc_hex_ok: bool = (arc_sel_1v1._cards.size() == 13 and arc_sel_1v1._hex_materials.size() == 13)
	var arc_trans_ok: bool = str(arc_sel_1v1._get_preview_sprite_dir(arc_sel_1v1._chars[0])).ends_with("_domain")
	arc_sel_1v1._confirm_current_slot()
	_check(arc_hex_ok and arc_trans_ok and arc_sel_1v1._diff_overlay.visible, "ArcadeSelect 1v1 usa panal hexagonal, forma transformada y abre dificultad al confirmar")
	arc_sel_1v1.queue_free()
	await _frames(2)

	gs.arcade_tag_mode = true
	var arc_sel_2v2: Node = load("res://scenes/arcade_select.tscn").instantiate()
	root.add_child(arc_sel_2v2)
	await _frames(4)
	arc_sel_2v2._confirm_current_slot()
	var step2_ok: bool = (arc_sel_2v2._picking_ally and arc_sel_2v2._p1_locked and arc_sel_2v2._cursor_idx != arc_sel_2v2._p1_idx and arc_sel_2v2._team_panel.visible and not arc_sel_2v2._diff_overlay.visible)
	arc_sel_2v2._confirm_current_slot()
	var diff_auto_ok: bool = arc_sel_2v2._diff_overlay.visible
	arc_sel_2v2._close_difficulty_modal()
	arc_sel_2v2._unlock_p1_to_reselect()
	var unlock_ok: bool = (not arc_sel_2v2._picking_ally and not arc_sel_2v2._p1_locked)
	_check(step2_ok and diff_auto_ok and unlock_ok, "ArcadeSelect 2v2 avanza automático J1 -> Aliado -> Dificultad y permite reelegir J1")
	arc_sel_2v2.queue_free()
	await _frames(2)
	gs.arcade_tag_mode = false

	gs.start_arcade_run("c1", "c8", true, 2)
	var arc_tower: Node = load("res://scenes/arcade_tower.tscn").instantiate()
	root.add_child(arc_tower)
	await _frames(4)
	var arc_tower_ok: bool = (arc_tower._floor_panels.size() == 8 and not arc_tower._victory_overlay.visible and arc_tower._rival_ally_anchor.visible and arc_tower._btn_fight is TextureButton and arc_tower._btn_new_tower is TextureButton and arc_tower._btn_main_menu is TextureButton and str(arc_tower._get_preview_sprite_dir(Roster.by_id("c1"))).ends_with("_domain"))
	_check(arc_tower_ok, "ArcadeTower usa botones gráficos, formas transformadas y muestra al aliado rival en 2v2")
	arc_tower.queue_free()
	await _frames(2)

	# Verificar modificadores en combate (domain_surge + turbo + glass_guard + critical_fury + boss_hp_mult)
	gs.arcade_active_mod = "domain_surge"
	gs.arcade_boss_hp_mult = 1.25
	var m_arc: Node = load("res://scenes/match.tscn").instantiate()
	m_arc.skip_intro = true
	root.add_child(m_arc)
	await create_timer(1.65).timeout
	_check(m_arc.f1.meter >= 65.0 and m_arc.f2.data.max_hp > Roster.by_id(m_arc.f2.data.id).max_hp * 1.15 and m_arc.hud._arcade_badge != null and m_arc.hud._arcade_badge.visible, "Torre Arcade aplica Sobrecarga (65%% energía), vida de jefe y badge en HUD")
	gs.arcade_active_mod = "turbo"
	_check(m_arc.f1.spd_mult() >= 1.19, "Modificador Modo Turbo acelera al luchador (x1.20)")
	gs.arcade_active_mod = "critical_fury"
	m_arc.f1.hp = 100.0
	_check(m_arc.f1.dmg_mult() >= 1.15, "Modificador Furia Crítica potencia daño bajo 35%% de vida")
	m_arc.overlay.color = Color(1, 1, 1, 0.92)
	m_arc._clear_domain_overlay()
	var clr_ok: bool = m_arc.overlay.color.a <= 0.01
	m_arc.overlay.color = Color(1, 1, 1, 0.65)
	await _frames(2)
	var wd_ok: bool = m_arc.overlay.color.a <= 0.01
	_check(clr_ok and wd_ok, "Overlay blanco de Dominio se limpia por completo tras KO o fin de transición")
	m_arc.queue_free()
	await _frames(3)

	# Simular coronación del piso 8 -> medalla y trofeos
	gs.arcade_floor_idx = 7
	var unlocked_tr: Array = gs.record_arcade_floor_win(24000, true, true)
	_check(gs.arcade_completed and gs.has_arcade_trophy("tower_champ") and gs.has_arcade_trophy("tag_master") and gs.has_arcade_trophy("perfect_round") and gs.has_arcade_trophy("guard_crusher") and not unlocked_tr.is_empty(), "Coronar Piso 8 registra medalla, récord y desbloquea trofeos permanentes")
	var arc_champ: Node = load("res://scenes/arcade_tower.tscn").instantiate()
	root.add_child(arc_champ)
	await _frames(4)
	_check(arc_champ._victory_overlay.visible, "ArcadeTower muestra pantalla de Campeón tras completar el Piso 8")
	arc_champ.queue_free()
	await _frames(2)

	# --- Modo Co-op Local 2v2 (botón en modal Versus del Menú Principal + 2 Mandos vs CPU) ---
	gs.test_joy_count_override = 2
	gs.refresh_input_bindings()
	var mm_coop: Node = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(mm_coop)
	await _frames(2)
	var mm_vs_coop_btn: TextureButton = mm_coop._btn_vs_coop
	var mm_vs_coop_ok: bool = (mm_vs_coop_btn != null and not mm_vs_coop_btn.disabled)
	mm_coop.queue_free()
	await _frames(2)

	gs.tag_mode = true
	gs.vs_cpu = false
	gs.coop_mode = false
	var cs_toggle: Node = load("res://scenes/character_select.tscn").instantiate()
	root.add_child(cs_toggle)
	await _frames(3)
	cs_toggle._cycle_versus_mode()
	var cs_toggle_ok: bool = (not gs.coop_mode and gs.vs_cpu and cs_toggle._mode_btn.text == "MODO: VS CPU")
	cs_toggle.queue_free()
	await _frames(2)

	gs.tag_mode = true
	gs.coop_mode = true
	gs.vs_cpu = true
	var cs_coop: Node = load("res://scenes/character_select.tscn").instantiate()
	root.add_child(cs_coop)
	await _frames(3)
	cs_coop._cycle_versus_mode()
	var cs_coop_ok: bool = (mm_vs_coop_ok and cs_toggle_ok and gs.coop_mode and gs.vs_cpu and cs_coop._mode_btn.text == "MODO: 2J CO-OP vs CPU" and cs_coop._mode_btn.disabled)
	cs_coop.queue_free()
	await _frames(2)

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
	root.add_child(m_coop)
	await create_timer(1.65).timeout
	var prefixes_ok: bool = (m_coop.teams[0][0].pre == "p1_" and m_coop.teams[0][1].pre == "p2_" and m_coop.teams[1][0].is_cpu)
	m_coop.f1.position.x = -120.0
	m_coop.f1.facing = 1
	m_coop.f2.position.x = 60.0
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
	_check(cs_coop_ok and prefixes_ok and asst1 and not asst_spam and asst2 and not asst3_cap and m_coop.f2.hp < hp_before_asst and tag_swap_ok and hud_coop_ok, "Modo 2v2 Co-op separa mandos J1/J2 vs CPU, limita asistencias (2 cargas + cooldown) y etiqueta HUD")
	m_coop.queue_free()
	await _frames(3)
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

	var sfx_node: Node = root.get_node_or_null("SfxBus")
	var bgm_ogg_ok: bool = (sfx_node != null and sfx_node._streams.get("bgm_menu") is AudioStreamOggVorbis and sfx_node._streams.get("bgm_fight") is AudioStreamOggVorbis and sfx_node._streams["bgm_menu"].loop and sfx_node._streams["bgm_fight"].loop)
	_check(bgm_ogg_ok, "Música de fondo carga pistas Ogg Vorbis en bucle (bgm_menu.ogg y bgm_fight.ogg)")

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
	root.add_child(tc_presets_node)
	await _frames(2)
	var tc_lanzar_ok: bool = (tc_presets_node._interact_anchor != null and tc_presets_node._interact_anchor.position == custom_lanzar)
	tc_presets_node.queue_free()
	var ed_presets_node: Node = load("res://scenes/touch_layout_editor.tscn").instantiate()
	root.add_child(ed_presets_node)
	await _frames(2)
	var ed_ok: bool = (ed_presets_node._nodes.has("interact") and ed_presets_node._preset_btns.size() == 3)
	ed_presets_node.queue_free()
	await _frames(2)
	_check(presets_clean_ok and p2_mode_ok and preset_persist_ok and tc_lanzar_ok and ed_ok, "Presets táctiles (3 slots) y botón movible ¡LANZAR! guardan y aplican sin solapamientos")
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

	print("RESULT: ", "OK" if _fail == 0 else "%d FALLOS" % _fail)
	quit(_fail)
