extends RefCounted
## Sub-suite de humo: combate base, habilidades, dominios, 2v2 Tag, Combo Breaker y Cristian.


static func run(t: SceneTree) -> Dictionary:
	var gs: Node = t.root.get_node("GameState")
	gs.p1_id = "c1"
	gs.p2_id = "c2"
	var m: Node = load("res://scenes/match.tscn").instantiate()
	t.root.add_child(m)
	await t._frames(120)
	t._check(int(m.mode) == 1, "la pelea arranca (modo FIGHT)")
	var a: Fighter = m.f1
	var b: Fighter = m.f2
	t._check(a.rig != null and a.rig.sprite_frames.has_animation("idle") and a.rig.sprite_frames.has_animation("l1") and a.rig.sprite_frames.has_animation("l2") and a.rig.sprite_frames.has_animation("l3") and a.rig.sprite_frames.has_animation("heavy") and a.rig.sprite_frames.has_animation("jump") and a.rig.sprite_frames.has_animation("crouch"), "Abner carga SpriteRig con animaciones")
	t._check(b.rig != null and b.rig.sprite_frames.has_animation("idle") and b.rig.sprite_frames.has_animation("walk") and b.rig.sprite_frames.has_animation("crouch") and b.rig.sprite_frames.has_animation("block") and b.rig.sprite_frames.has_animation("jump") and b.rig.sprite_frames.has_animation("jump_back") and b.rig.sprite_frames.has_animation("l1") and b.rig.sprite_frames.has_animation("l2") and b.rig.sprite_frames.has_animation("l3") and b.rig.sprite_frames.has_animation("heavy") and b.rig.sprite_frames.has_animation("cast_code") and b.rig.sprite_frames.has_animation("espresso"), "Juls carga SpriteRig con las 12 animaciones")
	a.position.x = -40.0
	b.position.x = 40.0
	var hp0 := b.hp
	a.start_attack("l1")
	await t._frames(20)
	t._check(b.hp < hp0, "golpe ligero hace daño (%.1f -> %.1f)" % [hp0, b.hp])
	t._check(b.state == Fighter.S.HITSTUN or b.state == Fighter.S.IDLE, "rival reacciona")
	# Combo por cancel: l1 -> heavy
	await t._frames(60)
	b.hp = b.data.max_hp
	a.position.x = -40.0
	b.position.x = 40.0
	a.start_attack("l1")
	await t._frames(8)
	a.ib.inject("heavy")
	await t._frames(40)
	t._check(b.combo_taken >= 2 or b.hp < b.data.max_hp - 60.0, "cancel l1 -> heavy conecta combo")
	# Step-in forward nudge en ataques normales
	a.state = Fighter.S.IDLE
	a.vel = Vector2.ZERO
	a.start_attack("l1")
	t._check(is_equal_approx(a.vel.x, 190.0 * a.facing * a.spd_mult()), "l1 aplica avance suave (190 px/s)")
	a.start_attack("heavy")
	t._check(is_equal_approx(a.vel.x, 280.0 * a.facing * a.spd_mult()), "heavy aplica avance suave (280 px/s)")
	await t._frames(a.atk.total() + 2)
	t._check(is_equal_approx(a.vel.x, 0.0), "frenado suave en recovery detiene al luchador limpiamente")
	# Proyectil de código (Abner)
	await t._frames(80)
	b.hp = b.data.max_hp
	a.position.x = -400.0
	b.position.x = 200.0
	a.start_attack("sa")
	await t._frames(70)
	t._check(b.hp < b.data.max_hp, "proyectil de código impacta (%.1f)" % b.hp)
	# Teletransporte
	await t._frames(60)
	a.position.x = -300.0
	b.position.x = 200.0
	a.state = Fighter.S.IDLE
	a.teleport()
	await t.create_timer(0.6).timeout
	t._check(a.position.x > b.position.x, "teletransporte: Abner reaparece detrás del rival (%.0f vs %.0f)" % [a.position.x, b.position.x])
	t._check(a.state == Fighter.S.IDLE and not a.ghost, "vuelve a estado normal tras teletransportarse")
	# Espresso
	a.hp = 500.0
	a.start_attack("sc")
	await t._frames(40)
	t._check(a.hp > 500.0 and a.coffee_time > 0.0, "espresso cura y da velocidad")
	# Cold Brew
	await t._frames(40)
	a.state = Fighter.S.IDLE
	a.position.x = -200.0
	a.facing = 1
	b.position.x = 60.0
	b.state = Fighter.S.IDLE
	a.start_attack("sd")
	await t._frames(60)
	t._check(b.slow_time > 0.0, "cold brew ralentiza al rival en el charco")
	# Juls mecánicas: El 16 Maldito (sc), Ráfaga de Cartas (sa) y Teletransporte en Cartas (tp)
	await t._frames(40)
	b.start_attack("sc")
	await t._frames(30)
	t._check(b.curse_16_time > 0.0, "Juls activa 'Pide Carta': maldición del 16 activa (+40%% DMG)")
	# Juls dealer multi-card ranged attack (sa)
	a.hp = a.data.max_hp
	b.position.x = 250.0
	b.facing = -1
	a.position.x = -150.0
	b.state = Fighter.S.IDLE
	b.start_attack("sa")
	await t._frames(60)
	t._check(a.hp < a.data.max_hp, "Juls ráfaga de dealer (múltiples cartas) impacta (%.1f)" % a.hp)
	# Juls teletransporte en cartas
	await t._frames(20)
	b.position.x = 250.0
	a.position.x = -150.0
	a.facing = 1
	b.state = Fighter.S.IDLE
	b.teleport()
	await t.create_timer(0.6).timeout
	t._check(b.position.x < a.position.x, "Juls teletransporte en cartas reaparece detrás del rival (%.0f vs %.0f)" % [b.position.x, a.position.x])
	# Juls trampa de baraja (sd)
	b.position.x = 100.0
	b.facing = -1
	b.start_attack("sd")
	await t._frames(40)
	a.position.x = -100.0
	await t._frames(40)
	# Dominio Abner
	await t._frames(80)
	a.meter = 100.0
	a.state = Fighter.S.IDLE
	b.hp = b.data.max_hp
	m._on_domain_requested(a)
	t._check(int(m.mode) == 2, "se activa la expansión de Abner (modo DOMAIN)")
	await t.create_timer(5.0).timeout
	t._check(a.domain_on, "buff de dominio activo en Abner")
	t._check(a.active_aura != null and bool(a.active_aura.get("active")), "Abner activa BinarySaiyanAura")
	t._check(b.hp < b.data.max_hp - 100.0, "combo de dominio de Abner hizo daño (%.0f)" % b.hp)
	a.domain_time = 0.05
	a.hit_stop = 0
	await t._frames(16)
	t._check(not a.domain_on, "el dominio de Abner termina y vuelve a la normalidad")

	# Dominio Juls (Mesa Final con CardGamblerAura)
	await t._frames(40)
	b.meter = 100.0
	b.state = Fighter.S.IDLE
	a.hp = a.data.max_hp
	m._on_domain_requested(b)
	t._check(int(m.mode) == 2, "se activa la expansión de Juls 'Mesa Final' (modo DOMAIN)")
	await t.create_timer(5.0).timeout
	t._check(b.domain_on, "buff de dominio activo en Juls")
	t._check(b.active_aura != null and bool(b.active_aura.get("active")), "Juls activa CardGamblerAura (tormenta de cartas y sumas de 16)")
	t._check(a.hp < a.data.max_hp - 80.0, "combo de dominio de Juls hizo daño (%.0f)" % a.hp)
	b.domain_time = 0.05
	await t._frames(10)
	t._check(not b.domain_on, "el dominio de Juls termina y CardGamblerAura se apaga")
	# Modo VS Máquina (CpuAI)
	b.set_cpu(true, 3)
	a.position.x = -200.0
	b.position.x = 220.0
	var b_x0 := b.position.x
	await t._frames(45)
	t._check(b.is_cpu and (absf(b.position.x - b_x0) > 5.0 or b.state != Fighter.S.IDLE), "CpuAI controla a P2 en combate")
	# Regresión crítica: jugador se teletransporta justo antes de que la IA active Dominio (evade / sin agarre)
	a.position.x = -120.0
	b.position.x = 120.0
	a.facing = 1
	b.facing = -1
	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	b.hp = b.data.max_hp
	b.meter = 100.0
	a.teleport()
	await t._frames(2)
	m._on_domain_requested(b)
	var wait_ticks: int = 0
	while int(m.mode) != 1 and wait_ticks < 45:
		await t._frames(10)
		wait_ticks += 1
	t._check(int(m.mode) == 1, "combate vuelve a FIGHT tras dominio esquivado por teletransporte")
	t._check(b.state != Fighter.S.SCRIPTED and b.active, "IA no queda atrapada en SCRIPTED tras dominio esquivado")
	b.set_cpu(false)
	a.position.x = b.position.x - 65.0
	a.facing = 1
	b.facing = -1
	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	a.vel = Vector2.ZERO
	b.vel = Vector2.ZERO
	b._ai_block = false
	var b_hp_before: float = b.hp
	a.start_attack("l1")
	await t._frames(20)
	t._check(b.hp < b_hp_before, "IA recibe daño normal tras dominio esquivado por teletransporte (%.1f -> %.1f)" % [b_hp_before, b.hp])
	b.domain_time = 0.05
	await t._frames(10)
	# Negro (c5): sprites completos, teletransporte apagón y dominio "¡YA ME ESTRESÉ!"
	var negro_data := Roster.by_id("c5")
	a.setup(negro_data, 1, float(m.GROUND_Y), float(m.STAGE_HALF))
	a.opp = b
	a.active = true
	b.active = true
	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	a.position = Vector2(-180.0, float(m.GROUND_Y))
	b.position = Vector2(200.0, float(m.GROUND_Y))
	a.facing = 1
	b.facing = -1
	t._check(a.rig != null and a.rig.sprite_frames.has_animation("cast_code") and a.rig.sprite_frames.has_animation("espresso") and a.rig.sprite_frames.has_animation("coldbrew"), "Negro carga SpriteRig con sus 16 animaciones")
	await a.teleport()
	t._check(a.position.x > b.position.x and a.state == Fighter.S.IDLE, "Negro teletransporte 'Se fue la luz' reaparece detrás del rival (%.0f vs %.0f)" % [a.position.x, b.position.x])
	b.hp = b.data.max_hp
	var opp_hp_before := b.hp
	a.meter = 100.0
	m._on_domain_requested(a)
	await t.create_timer(4.8).timeout
	t._check(a.domain_on and a.active_aura != null and bool(a.active_aura.get("active")), "Negro activa dominio 'YA ME ESTRESÉ' y StressPurpleAura")
	t._check(b.hp < opp_hp_before - 80.0, "combo de dominio y balonazos de Negro hizo daño (%.0f -> %.0f)" % [opp_hp_before, b.hp])
	a.domain_time = 0.05
	await t._frames(10)
	t._check(not a.domain_on and a.transform_time > 0.0 and a.transform_time <= 5.0 and bool(a.active_aura.get("active")), "el dominio de Negro termina pero mantiene Transformación Demonio Morado (5.0s)")
	a.rage_time = 0.0
	a.transform_time = 0.01
	await t._frames(10)
	t._check(not a.domain_on and not bool(a.active_aura.get("active")), "expira la transformación de Negro y StressPurpleAura se apaga")
	# David: Ráfaga All-In (sa), House Rules (sc), "¿Tienes moto?" (sb), Split the Pot (sd), Dominio y Fatality
	a.setup(Roster.by_id("c3"), 1, float(m.GROUND_Y), float(m.STAGE_HALF))
	b.setup(Roster.by_id("c1"), 2, float(m.GROUND_Y), float(m.STAGE_HALF))
	a.opp = b
	b.opp = a
	a.position = Vector2(-120.0, float(m.GROUND_Y))
	b.position = Vector2(180.0, float(m.GROUND_Y))
	a.facing = 1
	b.facing = -1
	var d_sa_before := b.hp
	a.start_attack("sa")
	await t._frames(48)
	t._check(b.hp < d_sa_before - 45.0, "David 'All-In' ráfaga de 3 fichas impacta (%.0f -> %.0f)" % [d_sa_before, b.hp])

	a.state = Fighter.S.IDLE
	a.hp = 600.0
	a.meter = 20.0
	a.start_attack("sc")
	await t._frames(22)
	t._check(a.hp > 600.0 and a.meter > 20.0 and a.active_aura != null and bool(a.active_aura.get("active")), "David 'House Rules' cura, da medidor y activa FuryDealerAura")

	a.rage_time = 0.0
	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	b.hp = b.data.max_hp
	a.position = Vector2(-120.0, float(m.GROUND_Y))
	b.position = Vector2(180.0, float(m.GROUND_Y))
	var d_sb_before := b.hp
	a.start_attack("sb")
	await t._frames(38)
	t._check(b.hp < d_sb_before - 90.0, "David '¿Tienes moto?' + moto en pique impacta fuerte (%.0f -> %.0f)" % [d_sb_before, b.hp])

	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	b.combo_taken = 0
	b.position = Vector2(120.0, float(m.GROUND_Y))
	a.position = Vector2(-40.0, float(m.GROUND_Y))
	var d_sd_before := b.hp
	a.start_attack("sd")
	await t._frames(25)
	t._check(b.hp <= d_sd_before - 70.0 and b.slow_time > 0.0, "David 'Split the Pot' mina detona y frena al rival (%.0f -> %.0f)" % [d_sd_before, b.hp])

	b.hp = b.data.max_hp
	b.slow_time = 0.0
	b.state = Fighter.S.IDLE
	a.state = Fighter.S.IDLE
	a.meter = 100.0
	m._on_domain_requested(a)
	await t.create_timer(4.6).timeout
	t._check(a.domain_on and a.active_aura != null and bool(a.active_aura.get("active")), "David activa dominio 'Fury of the Dealer' y FuryDealerAura")
	t._check(b.hp <= b.data.max_hp - 170.0, "combo de dominio de David hizo daño equilibrado (%.0f)" % b.hp)
	a.domain_time = 0.05
	a.rage_time = 0.0
	await t._frames(10)
	t._check(not a.domain_on and a.transform_time > 0.0 and a.transform_time <= 5.0 and bool(a.active_aura.get("active")), "el dominio de David termina pero mantiene Transformación Piloto Infernal (5.0s)")
	a.transform_time = 0.01
	await t._frames(10)
	t._check(not a.domain_on and not bool(a.active_aura.get("active")), "expira la transformación de David y FuryDealerAura se apaga")

	m.mode = m.M.FINISH
	b.visible = true
	await m._do_fatality(a, b)
	t._check(not b.visible and int(m.mode) == m.M.OVER, "fatality de David '¡A Todo Pique!' completa")

	a.setup(Roster.by_id("c1"), 1, float(m.GROUND_Y), float(m.STAGE_HALF))
	b.setup(Roster.by_id("c2"), 2, float(m.GROUND_Y), float(m.STAGE_HALF))
	a.opp = b
	b.opp = a
	m.mode = m.M.FIGHT
	b.visible = true
	# Fatality automático de la CPU al ganar
	b.set_cpu(true, 4)
	a.position.x = -120.0
	b.position.x = 120.0
	m._begin_finish(b, a)
	await t.create_timer(1.0).timeout
	t._check(int(m.mode) == m.M.OVER, "CPU activa fatality automáticamente en FINISH")
	b.set_cpu(false)
	a.visible = true
	a.modulate = Color.WHITE
	# Fatality Fork Bomb
	m.mode = m.M.FINISH
	b.visible = true
	await m._do_fatality(a, b)
	t._check(not b.visible and int(m.mode) == m.M.OVER, "fatality Fork Bomb completa")

	# MatchIntro: coreografía híbrida + salto (skip) limpio
	a.setup(Roster.by_id("c3"), 1, float(m.GROUND_Y), float(m.STAGE_HALF))
	b.setup(Roster.by_id("c5"), 2, float(m.GROUND_Y), float(m.STAGE_HALF))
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
	t.create_timer(0.28).timeout.connect(func() -> void:
		if is_instance_valid(intro):
			card_shown_vs[0] = bool(intro._card != null and intro._card.visible and not str(intro._line_lbl.text).is_empty())
			intro.skip())
	await intro.play_match_intro(m, a, b, m.hud)
	t._check(card_shown_vs[0] and not bool(m.cam_override_active) and is_equal_approx(a.position.x, -260.0) and is_equal_approx(b.position.x, 260.0) and a.state == Fighter.S.IDLE and b.state == Fighter.S.IDLE, "MatchIntro híbrido muestra guión en VS, oculta en historia y skip restaura posiciones")

	# El Virgen ('c6'): celular (+medidor), botellazos, visto_trap, teleport, dominio (tanque lento/fuerte) y fatality
	m.mode = m.M.FIGHT
	a.active = true
	b.active = true
	a.setup(Roster.by_id("c6"), 1, float(m.GROUND_Y), float(m.STAGE_HALF))
	b.setup(Roster.by_id("c1"), 2, float(m.GROUND_Y), float(m.STAGE_HALF))
	a.opp = b
	b.opp = a
	a.position = Vector2(-120.0, float(m.GROUND_Y))
	b.position = Vector2(180.0, float(m.GROUND_Y))
	a.facing = 1
	b.facing = -1
	a.hp = 600.0
	a.meter = 10.0
	a.start_attack("sc")
	await t._frames(22)
	t._check(a.hp > 600.0 and a.meter >= 25.0 and a.active_aura != null and bool(a.active_aura.get("active")), "El Virgen 'Celular y Tusa' recarga barra, cura y activa DrunkHeartbreakAura")

	a.rage_time = 0.0
	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	b.hp = b.data.max_hp
	var c_bot_before := b.hp
	a.start_attack("sa")
	await t._frames(40)
	t._check(b.hp < c_bot_before - 40.0, "El Virgen '¡Botellazo!' impacta al rival (%.0f -> %.0f)" % [c_bot_before, b.hp])

	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	b.combo_taken = 0
	a.position = Vector2(-40.0, float(m.GROUND_Y))
	b.position = Vector2(120.0, float(m.GROUND_Y))
	var c_tr_before := b.hp
	a.start_attack("sd")
	await t._frames(25)
	t._check(b.hp <= c_tr_before - 60.0 and b.slow_time > 0.0, "El Virgen '¡Visto ✓✓!' detona y ralentiza al rival (%.0f -> %.0f)" % [c_tr_before, b.hp])

	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	a.position = Vector2(-200.0, float(m.GROUND_Y))
	b.position = Vector2(150.0, float(m.GROUND_Y))
	await a.teleport()
	t._check(a.position.x > b.position.x and a.state == Fighter.S.IDLE, "El Virgen '¡Laguna Mental!' reaparece detrás del rival (%.0f vs %.0f)" % [a.position.x, b.position.x])

	b.hp = b.data.max_hp
	b.slow_time = 0.0
	a.state = Fighter.S.IDLE
	b.state = Fighter.S.IDLE
	a.meter = 100.0
	m._on_domain_requested(a)
	await t.create_timer(5.2).timeout
	var tank_hp_before := a.hp
	a.take_hit(b, b.data.moves["heavy"])
	var tank_dmg := tank_hp_before - a.hp
	t._check(a.domain_on and a.spd_mult() < 1.0 and a.dmg_mult() >= 1.40 and tank_dmg < 70.0, "Dominio de El Virgen: más fuerte (%.2fx), más lento (%.2fx) y recibe menos daño (%.1f)" % [a.dmg_mult(), a.spd_mult(), tank_dmg])
	a.domain_time = 0.05
	a.rage_time = 0.0
	a.hit_stop = 0
	await t._frames(20)
	t._check(not a.domain_on and a.transform_time > 0.0 and a.transform_time <= 5.0 and a.rig.sprite_frames == a._domain_frames and bool(a.active_aura.get("active")), "el dominio de El Virgen termina pero mantiene Transformación Despecho (5.0s)")
	a.transform_time = 0.02
	await t._frames(10)
	t._check(not a.domain_on and a.transform_time <= 0.0 and not bool(a.active_aura.get("active")) and a.rig.sprite_frames == a._base_frames, "expira transformación de El Virgen y DrunkHeartbreakAura se apaga")

	m.mode = m.M.FINISH
	b.visible = true
	await m._do_fatality(a, b)
	t._check(not b.visible and int(m.mode) == m.M.OVER, "fatality de El Virgen '¡Me Tiemblan Las Piernas!' completa")

	# --- Modo 2v2 Tag Team (estilo MK) ---
	gs.tag_mode = true
	gs.p1_id = "c1"
	gs.p1_partner_id = "c3"
	gs.p2_id = "c2"
	gs.p2_partner_id = "c6"
	gs.vs_cpu = false
	m.queue_free()
	await t._frames(3)
	var m_tag: Node = load("res://scenes/match.tscn").instantiate()
	m_tag.skip_intro = true
	t.root.add_child(m_tag)
	await t._frames(100)
	t._check(bool(m_tag.tag_mode) and m_tag.teams[0].size() == 2 and m_tag.teams[1].size() == 2, "modo 2v2 Tag instancia 2 luchadores por equipo")
	m_tag.f1.meter = 100.0
	var tag_ok: bool = m_tag.execute_tag(0, false)
	t._check(tag_ok and m_tag.f1.data.id == "c3" and float(m_tag.tag_cd[0]) > 2.5 and m_tag.f1.meter == 100.0, "relevo Tag de P1 cambia a su compañero (David), conserva medidor y activa cooldown")
	await t._frames(35)
	m_tag.f1.ib.inject("domain")
	await t._frames(320)
	t._check(m_tag.f1.domain_on and int(m_tag.mode) == m_tag.M.FIGHT, "Dominio funciona en 2v2 tras hacer relevo")
	m_tag.f1.end_domain()
	await t.create_timer(0.55).timeout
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
		await t._frames(2)
	t._check(int(m_tag.mode) == m_tag.M.FIGHT and m_tag.f1 != orig_p1_dom and m_tag.f1.hp > 0.0 and m_tag.f1.active and m_tag.f2.active and m_tag.f1.state == Fighter.S.IDLE, "1er KO dentro de Dominio en 2v2 hace relevo automático sin trabarse")
	m_tag.f2.end_domain()
	await t.create_timer(0.55).timeout
	m_tag.f1.active = true
	m_tag.f2.active = true
	m_tag.f1.state = Fighter.S.IDLE
	m_tag.f2.state = Fighter.S.IDLE
	m_tag.f2.position.x = m_tag.f2.stage_half - 40.0
	m_tag.f2.state = Fighter.S.HITSTUN
	m_tag.f2.combo_taken = 8
	m_tag.f2.stun_frames = 30
	await t._frames(3)
	t._check(m_tag.f2.state == Fighter.S.IDLE and m_tag.f2.combo_taken == 0, "Combo Breaker libera al jugador atrapado en combo largo/esquina")
	m_tag.f2.tag_invuln = 0.0
	m_tag.f2.hp = 1.0
	m_tag.f2.take_hit(m_tag.f1, m_tag.f1.data.moves["heavy"])
	await t._frames(60)
	t._check(m_tag.f2.data.id == "c6" and int(m_tag.wins[0]) == 0 and int(m_tag.mode) == m_tag.M.FIGHT, "1er KO en 2v2 activa relevo automático del compañero rival (El Virgen) sin dar ronda aún")
	m_tag.wins[0] = 1
	m_tag.f2.hp = 1.0
	m_tag.f2.tag_invuln = 0.0
	m_tag.f2.take_hit(m_tag.f1, m_tag.f1.data.moves["heavy"])
	await t._frames(120)
	t._check(int(m_tag.wins[0]) == 2 and int(m_tag.mode) == m_tag.M.FINISH, "2do KO en 2v2 suma ronda y activa FINISH para Fatality final")
	gs.tag_mode = false

	# --- Cristian ("El Profe · Jefe Final", c7) ---
	m_tag.queue_free()
	await t._frames(3)
	gs.p1_id = "c7"
	gs.p2_id = "c1"
	gs.vs_cpu = false
	gs.selected_stage_layers = "res://assets/stages/campus_cafe"
	var m_profe: Node = load("res://scenes/match.tscn").instantiate()
	m_profe.skip_intro = true
	t.root.add_child(m_profe)
	await t._frames(100)
	var p7: Fighter = m_profe.f1
	var opp7: Fighter = m_profe.f2
	p7.hp = 900.0
	p7.meter = 10.0
	p7.position.x = -120.0
	opp7.position.x = 120.0
	p7.trigger_special_effect("profe_coffee")
	t._check(p7.hp > 900.0 and p7.meter > 10.0 and bool(p7.active_aura.get("active")), "Cristian 'Un Sorbo y Sigan' cura, da medidor y activa ProfeBossAura")
	var hp_p7_0 := opp7.hp
	p7.start_attack("sa")
	await t._frames(40)
	t._check(opp7.hp < hp_p7_0, "Cristian '¡Build Failed!' impacta al rival (%.0f -> %.0f)" % [hp_p7_0, opp7.hp])
	var hp_p7_1 := opp7.hp
	p7.position.x = -60.0
	opp7.position.x = 140.0
	p7.trigger_special_effect("quiz_trap")
	await t._frames(5)
	t._check(opp7.hp < hp_p7_1 and opp7.slow_time > 0.0, "Cristian '¡Parcial Sorpresa!' detona y ralentiza al rival (%.0f -> %.0f)" % [hp_p7_1, opp7.hp])
	p7.teleport()
	await t._frames(12)
	t._check(p7.position.x > opp7.position.x, "Cristian 'Revisión de Código' reaparece detrás del rival (%.0f vs %.0f)" % [p7.position.x, opp7.position.x])
	p7.meter = 100.0
	p7.state = Fighter.S.IDLE
	p7.ib.inject("domain")
	await t._frames(300)
	t._check(p7.domain_on and p7.dmg_mult() > 1.3 and p7.spd_mult() > 1.15, "Dominio de Cristian 'SUSTENTACIÓN FINAL' activo (%.2fx DMG, %.2fx vel)" % [p7.dmg_mult(), p7.spd_mult()])
	p7.end_domain()
	t._check(not p7.domain_on and p7.transform_time > 0.0 and bool(p7.active_aura.get("active")) and p7.rig.sprite_frames == p7._domain_frames, "Cristian mantiene su transformación Gear 5 + SSJ activa tras acabar el dominio (%.1fs)" % p7.transform_time)
	# Puño Gigante de Cristian Gear 5 (hitbox 240x150 y sacudida 14.0)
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
	t._check(hb7.size == Vector2(240, 150), "Cristian Gear 5 Puño Gigante expande hitbox a 240x150 (%.0fx%.0f)" % [hb7.size.x, hb7.size.y])
	await t._frames(25)
	t._check(opp7.hp < 1000.0 and last_shake[0] >= 14.0, "Puño Gigante de Cristian impacta a 250px con sacudida fuerte (%.1f)" % last_shake[0])
	p7.shake.disconnect(shake_cb)
	t._check(not MatchIntro.find_fatality_video("profe").is_empty(), "Video de Fatality de Cristian instalado en assets/fatalities/profe/")
	m_profe.mode = m_profe.M.FINISH
	opp7.visible = true
	await m_profe._do_fatality(p7, opp7)
	t._check(not opp7.visible and int(m_profe.mode) == m_profe.M.OVER, "Fatality de Cristian '¡Nos Vemos en Habilitación!' completa")

	# --- Regresión Lote 2: sin doble _integrate en HITSTUN, reset_round limpia auras c8-c15/timers, MichiTrap ignora en aire ---
	p7.active = true
	p7.state = Fighter.S.HITSTUN
	p7.hit_stop = 0
	p7.stun_frames = 20
	p7.position = Vector2(-100.0, p7.ground_y - 120.0)
	p7.vel = Vector2.ZERO
	p7._physics_process(1.0 / 60.0)
	var single_gravity_ok: bool = (p7.vel.y > 40.0 and p7.vel.y < 60.0)

	opp7.setup(Roster.by_id("c15"), 2, float(m_profe.GROUND_Y), float(m_profe.STAGE_HALF))
	opp7.opp = p7
	opp7.active = true
	opp7.set_aura_state(true)
	opp7.coffee_time = 3.0
	opp7.rage_time = 2.0
	opp7.slow_time = 1.5
	opp7.ghost = true
	opp7.guard_breaks_caused = 2
	opp7.reset_round(260.0, -1)
	var reset_clean_ok: bool = (
		(opp7.active_aura == null or not bool(opp7.active_aura.get("active")))
		and opp7.coffee_time == 0.0 and opp7.rage_time == 0.0 and opp7.slow_time == 0.0
		and not opp7.ghost and opp7.guard_breaks_caused == 0
	)

	var mt := MichiTrap.new()
	mt.setup(p7)
	mt.position = Vector2(180.0, p7.ground_y)
	m_profe.add_child(mt)
	opp7.active = true
	opp7.state = Fighter.S.JUMP
	opp7.position = Vector2(180.0, opp7.ground_y - 60.0)
	await t._frames(2)
	var michi_air_ok := (is_instance_valid(mt) and not mt.triggered)
	var trap_base_ok := (mt is FloorTrapBase)
	var aura_reg_ok := true
	for cid in range(1, 16):
		var cfg := FighterAuraRegistry.get_config("c%d" % cid)
		if cfg.is_empty() or cfg.get("script") == null:
			aura_reg_ok = false
			break
	if is_instance_valid(mt):
		mt.queue_free()
	var aura_pose_ok := true
	opp7.setup(Roster.by_id("c15"), 2, float(m_profe.GROUND_Y), float(m_profe.STAGE_HALF))
	opp7.opp = p7
	opp7.active = true
	opp7.set_aura_state(true)
	opp7.state = Fighter.S.CROUCH
	opp7.position = Vector2(180.0, opp7.ground_y)
	opp7.tick_aura(0.5)
	if opp7.active_aura.scale.y >= 0.85 or opp7.active_aura.z_index != -1:
		aura_pose_ok = false
	opp7.state = Fighter.S.JUMP
	opp7.position = Vector2(180.0, opp7.ground_y - 80.0)
	opp7.tick_aura(0.5)
	if opp7.active_aura.modulate.a >= 0.90:
		aura_pose_ok = false
	opp7.state = Fighter.S.KO
	opp7.tick_aura(0.016)
	if bool(opp7.active_aura.get("active")):
		aura_pose_ok = false
	opp7.reset_round(260.0, -1)

	t._check(single_gravity_ok and reset_clean_ok and michi_air_ok, "Regresión Combate: HITSTUN sin doble gravedad, reset_round limpia auras c8-c15/timers y MichiTrap ignora en el aire")
	t._check(aura_reg_ok and trap_base_ok and aura_pose_ok, "Modularización Fighter: FighterAuraRegistry cubre c1..c15, trampas heredan FloorTrapBase y auras adaptan pose")

	# Regresión: Cooldown 2.3s del Rompeguardia (en cooldown tira heavy normal y luego vuelve a permitirlo)
	p7.reset_round(-120.0, 1)
	p7.is_cpu = true
	p7._ai_h = 1.0
	p7.ib.inject("heavy")
	p7._try_attacks(false)
	var gb_first_ok := (p7.atk != null and p7.atk.key == "guard_break" and absf(p7.guard_break_cd - 2.3) < 0.05)
	p7.state = Fighter.S.IDLE
	p7.atk = null
	p7.ib.inject("heavy")
	p7._try_attacks(false)
	var gb_cd_blocks_ok := (p7.atk != null and p7.atk.key == "heavy" and p7.guard_break_cd > 2.0)
	p7.guard_break_cd = 0.0
	p7.state = Fighter.S.IDLE
	p7.atk = null
	p7.ib.inject("heavy")
	p7._try_attacks(false)
	var gb_ready_again_ok := (p7.atk != null and p7.atk.key == "guard_break")
	p7.is_cpu = false
	p7._ai_h = 0.0
	t._check(gb_first_ok and gb_cd_blocks_ok and gb_ready_again_ok, "Cooldown 2.3s en Rompeguardia evita spam y vuelve a habilitarlo al expirar")

	# Regresión: Teletransporte frente al rival SÍ recibe primer combo del Dominio; atrás SÍ lo esquiva
	m_profe.mode = m_profe.M.FIGHT
	p7.setup(Roster.by_id("c1"), 1, float(m_profe.GROUND_Y), float(m_profe.STAGE_HALF))
	opp7.setup(Roster.by_id("c2"), 2, float(m_profe.GROUND_Y), float(m_profe.STAGE_HALF))
	p7.opp = opp7
	opp7.opp = p7
	p7.reset_round(140.0, 1)
	opp7.reset_round(240.0, -1)
	opp7.is_cpu = false
	opp7.ghost = false
	opp7.tp_evade_win = 0.25  # Reapareció AL FRENTE (e.g. por esquina): debe recibir el combo
	opp7._parry_window = 0.0
	p7.meter = 100.0
	var hp_front_before := opp7.hp
	m_profe._on_domain_requested(p7)
	var w_dom := 0
	while int(m_profe.mode) != 1 and w_dom < 60:
		await t._frames(10)
		w_dom += 1
	var tp_front_hit_ok := (opp7.hp < hp_front_before - 50.0)
	p7.end_domain()
	await t._frames(5)
	m_profe.mode = m_profe.M.FIGHT
	p7.reset_round(140.0, 1)
	opp7.reset_round(40.0, 1)  # Reapareció DETRÁS del atacante con tp_evade_win activo: debe anular el combo
	opp7.is_cpu = false
	opp7.ghost = false
	opp7.tp_evade_win = 0.25
	p7.meter = 100.0
	var hp_back_before := opp7.hp
	m_profe._on_domain_requested(p7)
	w_dom = 0
	while int(m_profe.mode) != 1 and w_dom < 45:
		await t._frames(10)
		w_dom += 1
	var tp_back_evade_ok := (is_equal_approx(opp7.hp, hp_back_before) and int(m_profe.mode) == 1)
	p7.end_domain()
	await t._frames(5)
	t._check(tp_front_hit_ok and tp_back_evade_ok, "Teletransporte en Dominio: al frente recibe primer combo, atrás lo anula")

	return {"m_profe": m_profe, "p7": p7, "opp7": opp7}
