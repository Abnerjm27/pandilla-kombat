extends RefCounted
## Submódulo de ejecuciones Fatality para MatchController.


static func play(mc: Node2D, w: Fighter, l: Fighter) -> void:
	mc.mode = mc.M.OVER
	if mc.touch_controls != null:
		mc.touch_controls.set_finish_mode(false)
		mc.touch_controls.set_domain_guard_mode(false)
	mc.hud.clear_banner()
	var t: Tween = mc.create_tween()
	t.tween_property(mc.overlay, "color", Color(0, 0, 0, 0.7), 0.3)
	w.position.x = clampf(l.position.x - w.facing * 110.0, -mc.STAGE_HALF, mc.STAGE_HALF)
	w.state = Fighter.S.SCRIPTED
	w.scripted_anim = "espresso" if w.rig != null and w.rig.sprite_frames.has_animation("espresso") else "cast_code"
	await mc.get_tree().create_timer(0.5).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w) or not is_instance_valid(l):
		return
	var used_video := false
	if DisplayServer.get_name() != "headless" and not mc.MatchIntroClass.find_fatality_video(w.data.sprite_dir, w.domain_on or w.transform_time > 0.0 or bool(mc._winner_was_transformed)).is_empty():
		used_video = true
		if w.data.id == "c6":
			w.pose_text = "¡ME TIEMBLAN LAS PIERNAS!"
			w.pose_timer = 0.75
			mc._on_spark(w.position + Vector2(0, -205), "¡ME TIEMBLAN LAS PIERNAS! 💔", Color("fb7185"))
			var base_wx := w.position.x
			for k in 8:
				w.position.x = base_wx + (-7.0 if k % 2 == 0 else 7.0)
				await mc.get_tree().create_timer(0.04).timeout
			w.position.x = base_wx
		w.scripted_anim = "heavy"
		l.flash = 1.0
		l.vel.y = -280.0
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0
		await mc.get_tree().create_timer(0.25).timeout
		var fat_fx: Node = mc.MatchIntroClass.new()
		mc.add_child(fat_fx)
		await fat_fx.play_fatality_video(mc, w, l, mc.hud)
		l.visible = true
		if w.data.id == "c6":
			mc._on_spark(l.position + Vector2(0, -195), "*TIEMBLA*", Color("f59e0b"))
			var base_lx := l.position.x
			for k in 8:
				l.position.x = base_lx + (-6.0 if k % 2 == 0 else 6.0)
				await mc.get_tree().create_timer(0.035).timeout
			l.position.x = base_lx
		l.state = Fighter.S.KO
		l.scripted_anim = "ko"
		l.vel = Vector2(-l.facing * 320.0, -560.0)
		if l.rig != null and l.rig.sprite_frames != null and l.rig.sprite_frames.has_animation("ko"):
			l.rig.play("ko")
		Sfx.play("ko")
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 90, w.data.accent)
		explode(mc, l)
		mc.shake_amt = 26.0
		await mc.get_tree().create_timer(0.75).timeout
	elif w.data.fatality_style == "fork_bomb":
		await _fork_bomb(mc, w, l)
	elif w.data.fatality_style == "card_storm":
		await _card_storm(mc, w, l)
	elif w.data.fatality_style == "duo_speech":
		await _duo_speech(mc, w, l)
	elif w.data.fatality_style == "soccer_frenzy":
		await _soccer_frenzy(mc, w, l)
	elif w.data.fatality_style == "moto_frenzy":
		await _moto_frenzy(mc, w, l)
	elif w.data.fatality_style == "drunk_frenzy":
		await _drunk_frenzy(mc, w, l)
	elif w.data.fatality_style == "profe_fail":
		await _profe_fail(mc, w, l)
	elif w.data.fatality_style == "cat_barista":
		await _cat_barista(mc, w, l)
	elif w.data.fatality_style == "disco_fever":
		await _disco_fever(mc, w, l)
	elif w.data.fatality_style == "mugetsu_final":
		await _mugetsu_final(mc, w, l)
	elif w.data.fatality_style == "titan_smash":
		await _titan_smash(mc, w, l)
	elif w.data.fatality_style == "angel_judgment":
		await _angel_judgment(mc, w, l)
	elif w.data.fatality_style == "summit_rush":
		await _summit_rush(mc, w, l)
	elif w.data.fatality_style == "requiem_39":
		await _requiem_39(mc, w, l)
	elif w.data.fatality_style == "final_oral_exam":
		await _final_oral_exam(mc, w, l)
	elif w.data.fatality_style == "absolute_zero":
		await _absolute_zero(mc, w, l)
	elif w.data.fatality_style == "final_verdict":
		await _final_verdict(mc, w, l)
	elif w.data.fatality_style == "segfault_crash":
		await _segfault_crash(mc, w, l)
	elif w.data.fatality_style == "deadline_zero":
		await _deadline_zero(mc, w, l)
	else:
		var n := 7
		for i in n:
			w.scripted_anim = ["l1", "l2", "l3", "heavy"][i % 4]
			w.pose_text = w.data.fatality_name
			w.pose_timer = 0.4
			l.flash = 1.0
			l.vel.y = -250.0
			mc._on_spark(l.position + Vector2(0, -120), "¡%d!" % (i + 1), w.data.accent)
			mc.shake_amt = 10.0 + float(i) * 2.0
			await mc.get_tree().create_timer(0.2).timeout
		l.state = Fighter.S.KO
		await mc.get_tree().create_timer(0.35).timeout
		explode(mc, l)
	w.scripted_anim = ""
	if not used_video:
		l.visible = false
	mc.shake_amt = 30.0
	mc.hud.banner("REMATE FINAL", Color("ff1111"), w.data.fatality_name, 0.0)
	t = mc.create_tween()
	t.tween_property(mc.overlay, "color", Color(0, 0, 0, 0.0), 0.8)
	await mc.get_tree().create_timer(2.2).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w):
		return
	mc._match_over(w, true)


## Fatality de Cristian ("¡Nos Vemos en Habilitación!"): cierra la plataforma a las 00:00 y llueven 0.0 sobre el rival.
static func _profe_fail(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "23:59 -> 00:00"
	w.pose_timer = 1.6
	w.set_aura_state(true)
	mc.hud.banner("ENTREGA CERRADA · 00:00", Color("fbbf24"), "Sin excusas... ¡nos vemos en habilitación!", 1.1)
	await mc.get_tree().create_timer(0.8).timeout
	var grades := ["0.0", "REPROBADO", "BUILD FAILED", "SIN TESTS", "0.0"]
	for i in 6:
		w.scripted_anim = ["cast_sudo", "heavy"][i % 2]
		l.flash = 1.0
		l.vel.y = -240.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), grades[i % grades.size()], Color("ef4444") if i % 2 == 0 else Color("fbbf24"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 12, Color("fbbf24"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.0
		await mc.get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



## Fatality de Carito ("Nueve Vidas en Taza"): 9 michis arañan en ráfaga y remata con arte latte gigante.
static func _cat_barista(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡NUEVE VIDAS!"
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.hud.banner("NUEVE VIDAS EN TAZA", Color("ff8fab"), "¡Hoy la cuenta se paga con arañazos!", 1.0)
	await mc.get_tree().create_timer(0.6).timeout
	var claws := ["¡MIAU!", "¡ZAS!", "¡GARRA!", "¡LATTE!", "¡9 VIDAS!"]
	for i in 6:
		w.scripted_anim = ["l1", "l2", "l3", "cast_sudo"][i % 4]
		l.flash = 1.0
		l.vel.y = -240.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), claws[i % claws.size()], Color("ff8fab") if i % 2 == 0 else Color("f3c68f"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 14, Color("ff8fab"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.0
		await mc.get_tree().create_timer(0.2).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



## Fatality de Ronald ("Último Baile Mortal"): luces 80s, pasos disco y explosión de bola de espejos.
static func _disco_fever(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡FIEBRE 80s!"
	w.pose_timer = 1.4
	w.set_aura_state(true)
	mc.hud.banner("ÚLTIMO BAILE MORTAL", Color("22d3ee"), "¡Nadie sobrevive al ritmo de los 80!", 1.0)
	await mc.get_tree().create_timer(0.6).timeout
	var steps := ["¡MOONWALK!", "¡SPIN!", "¡GROOVE!", "¡LÁSER!", "¡DISCO!"]
	for i in 6:
		w.scripted_anim = ["l1", "l2", "l3", "cast_sudo"][i % 4]
		l.flash = 1.0
		l.vel.y = -240.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("22d3ee") if i % 2 == 0 else Color("f472b6"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 14, Color("22d3ee"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.0
		await mc.get_tree().create_timer(0.2).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



static func _mugetsu_final(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "VACÍO FINAL..."
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.02, 0.02, 0.04, 0.85), 0.35)
	mc.hud.banner("CORTE FINAL: VACÍO", Color("2dd4bf"), "¡Variables en cero... tajo final del vacío!", 1.0)
	await mc.get_tree().create_timer(0.6).timeout
	var steps := ["¡VARIABLE CERO!", "¡GRAFO!", "¡DOMINIO!", "¡TAJO FINAL!", "¡VACÍO TOTAL!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "heavy", "cast_sudo"][i % 4]
		l.flash = 1.0
		l.vel.y = -240.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("e63946") if i >= 3 else Color("2dd4bf"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 16, Color("e63946") if i >= 3 else Color("2dd4bf"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 15.0 + float(i) * 2.5
		await mc.get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



static func _titan_smash(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡PR MÁXIMO!"
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.08, 0.02, 0.01, 0.85), 0.35)
	mc.hud.banner("IMPACTO SÍSMICO: PR MÁXIMO", Color("fb923c"), "¡Camisa rasgada y golpe titánico al fallo!", 1.0)
	await mc.get_tree().create_timer(0.6).timeout
	var steps := ["¡CALENTAMIENTO!", "¡DROP SET!", "¡SIN CAMISA!", "¡FURIA TITÁN!", "¡PR MÁXIMO!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "heavy", "l3"][i % 4]
		l.flash = 1.0
		l.vel.y = -250.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("ea580c") if i >= 3 else Color("fb923c"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 16, Color("fb923c"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 16.0 + float(i) * 2.5
		await mc.get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



static func _angel_judgment(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡AMÉN!"
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.08, 0.06, 0.02, 0.80), 0.35)
	mc.hud.banner("JUICIO DEL DESCANSO", Color("facc15"), "¡Plumas de luz y descanso eterno sin esfuerzo!", 1.0)
	await mc.get_tree().create_timer(0.6).timeout
	var steps := ["¡BOSTEZO!", "¡PLUMA BLANCA!", "¡HALO JUSTO!", "¡SERAFÍN!", "¡AMÉN!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "cast_sudo", "heavy"][i % 4]
		l.flash = 1.0
		l.vel.y = -245.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("facc15") if i >= 3 else Color("38bdf8"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 16, Color("facc15") if i >= 3 else Color("38bdf8"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.4
		await mc.get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



static func _summit_rush(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡SIN CARETAS!"
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.01, 0.08, 0.05, 0.80), 0.35)
	mc.hud.banner("AVALANCHA SIN FILTROS", Color("10b981"), "¡Ritmo de cumbre a toda velocidad y sin excusas!", 1.0)
	await mc.get_tree().create_timer(0.6).timeout
	var steps := ["¡SIN EXCUSAS!", "¡PASO FIRME!", "¡FUERA CARETAS!", "¡VIENTO ANDINO!", "¡CIMA!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "l3", "heavy"][i % 4]
		l.flash = 1.0
		l.vel.y = -245.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("fbbf24") if i >= 3 else Color("10b981"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 16, Color("fbbf24") if i >= 3 else Color("10b981"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.4
		await mc.get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



static func _requiem_39(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡RÉQUIEM 39!"
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.01, 0.06, 0.08, 0.80), 0.35)
	mc.hud.banner("RÉQUIEM 39", Color("00f0d4"), "¡Crescendo turquesa y cadenas de plata al máximo!", 1.0)
	await mc.get_tree().create_timer(0.6).timeout
	var steps := ["¡FRECUENCIA 39!", "¡ECUALIZADOR!", "¡PLATA NEÓN!", "¡CADENAS!", "¡CRESCENDO!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "l3", "heavy"][i % 4]
		l.flash = 1.0
		l.vel.y = -245.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("e2e8f0") if i >= 3 else Color("00f0d4"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 16, Color("e2e8f0") if i >= 3 else Color("00f0d4"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.4
		await mc.get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



static func _final_oral_exam(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡FINAL ORAL EXAM!"
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.08, 0.03, 0.05, 0.80), 0.35)
	mc.hud.banner("FINAL ORAL EXAM!", Color("facc15"), "¡Campanazo del Big Ben y lluvia de verbos irregulares!", 1.0)
	await mc.get_tree().create_timer(0.6).timeout
	var steps := ["EXCUSE ME?!", "VERB TO BE!", "SPEAKING!", "POP QUIZ!", "TIME'S UP!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "l3", "heavy"][i % 4]
		l.flash = 1.0
		l.vel.y = -245.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("ef4444") if i >= 3 else Color("facc15"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 16, Color("ef4444") if i >= 3 else Color("facc15"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.4
		await mc.get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



static func _absolute_zero(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡CERO ABSOLUTO!"
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.02, 0.06, 0.12, 0.82), 0.35)
	mc.hud.banner("ESCULTURA DE CERO ABSOLUTO", Color("38bdf8"), "¡Sangre fría, ventisca glacial y estallido de cristal!", 1.0)
	await mc.get_tree().create_timer(0.6).timeout
	var steps := ["¡SANGRE FRÍA!", "¡LANZA GLACIAR!", "¡CONGELACIÓN!", "¡CERO ABSOLUTO!", "¡AÑICOS!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "heavy", "cast_sudo"][i % 4]
		l.flash = 1.0
		l.vel.y = -245.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("bae6fd") if i >= 3 else Color("38bdf8"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 16, Color("bae6fd") if i >= 3 else Color("38bdf8"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.5
		await mc.get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



static func _final_verdict(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡REPROBADO!"
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.10, 0.02, 0.03, 0.84), 0.35)
	mc.hud.banner("SENTENCIA DE AULA 404", Color("ef4444"), "¡Bolígrafo carmesí, reloj a cero y 0.0 definitivo!", 1.0)
	await mc.get_tree().create_timer(0.6).timeout
	var steps := ["¡TIEMPO!", "¡HOJA EN ROJO!", "¡0.0!", "¡SELLO FINAL!", "¡REPROBADO!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "heavy", "cast_sudo"][i % 4]
		l.flash = 1.0
		l.vel.y = -245.0
		mc._on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("facc15") if i >= 3 else Color("ef4444"))
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 16, Color("facc15") if i >= 3 else Color("ef4444"))
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.5
		await mc.get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout



static func _segfault_crash(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡KERNEL PANIC!"
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.02, 0.08, 0.22, 0.85), 0.35)
	mc.hud.banner("SEGMENTATION FAULT", Color("22c55e"), "0x0000DEAD · ¡Core dumped en producción!", 1.0)
	await mc.get_tree().create_timer(0.55).timeout
	var steps := ["¡NULL POINTER!", "¡STACK OVERFLOW!", "¡MEMORY LEAK!", "¡0x0000DEAD!", "¡CORE DUMPED!"]
	for i in 5:
		if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w) or not is_instance_valid(l):
			return
		w.scripted_anim = ["l1", "l2", "heavy", "cast_sudo"][i % 4]
		l.flash = 1.0
		l.vel.y = -250.0
		var col := Color("0ea5e9") if i >= 3 else Color("22c55e")
		mc._on_spark(l.position + Vector2(randf_range(-42, 42), -130), steps[i % steps.size()], col)
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 18, col)
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.5
		await mc.get_tree().create_timer(0.22).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w) or not is_instance_valid(l):
		return
	l.state = Fighter.S.KO


static func _deadline_zero(mc: Node2D, w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡00:00!"
	w.pose_timer = 1.4
	w.set_aura_state(true, true)
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.14, 0.03, 0.08, 0.85), 0.35)
	mc.hud.banner("PLATAFORMA CERRADA 00:00", Color("ef4444"), "¡23:59 expirado — enlace bloqueado permanentemente!", 1.0)
	await mc.get_tree().create_timer(0.55).timeout
	var steps := ["¡23:59!", "¡SIN SUBIR!", "¡ARCHIVO CORRUPTO!", "¡00:00!", "¡ENTREGA CERRADA!"]
	for i in 5:
		if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w) or not is_instance_valid(l):
			return
		w.scripted_anim = ["l1", "l2", "l3", "heavy"][i % 4]
		l.flash = 1.0
		l.vel.y = -250.0
		var col := Color("ef4444") if i >= 3 else Color("f59e0b")
		mc._on_spark(l.position + Vector2(randf_range(-42, 42), -130), steps[i % steps.size()], col)
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 18, col)
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 2.5
		await mc.get_tree().create_timer(0.22).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w) or not is_instance_valid(l):
		return
	l.state = Fighter.S.KO
	Sfx.play("ko")
	BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 70, Color("22c55e"))
	explode(mc, l)
	w.set_aura_state(false)
	await mc.get_tree().create_timer(0.45).timeout


## Fatality de Abner: una horda de monstruos-comando verdes devora al rival y lo deshace en 0 y 1.
static func _fork_bomb(mc: Node2D, w: Fighter, l: Fighter) -> void:
	var green := Color(0.2, 1.0, 0.45)
	w.scripted_anim = "cast_sudo"
	w.pose_text = "$ :(){ :|:& };:"
	w.pose_timer = 2.5
	mc.create_tween().tween_property(mc.overlay, "color", Color(0, 0.12, 0.03, 0.75), 0.4)
	mc.shake_amt = 12.0
	await mc.get_tree().create_timer(0.8).timeout
	var target := l.position + Vector2(0, -20)
	var count := 48
	for i in count:
		var m := CmdMonster.new()
		var side := -1.0 if i % 2 == 0 else 1.0
		m.position = Vector2(mc.cam.position.x + side * randf_range(700.0, 900.0), mc.GROUND_Y + randf_range(-10.0, 25.0))
		mc.add_child(m)
		var tw: Tween = mc.create_tween()
		tw.tween_interval(i * 0.035)
		tw.tween_property(m, "position", target + Vector2(randf_range(-30, 30), randf_range(-60, 40)),
			randf_range(0.6, 1.1)).set_trans(Tween.TRANS_QUAD)
		tw.tween_callback(func() -> void:
			BinaryBurst.spawn(mc, m.position + Vector2(0, -40), 5, green)
			l.flash = 1.0
			mc.shake_amt = maxf(float(mc.shake_amt), 10.0)
			m.queue_free())
	await mc.get_tree().create_timer(count * 0.035 + 1.1).timeout
	l.state = Fighter.S.KO
	await mc.get_tree().create_timer(0.45).timeout

	BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 140, green)
	mc.shake_amt = 25.0
	await mc.get_tree().create_timer(0.3).timeout


## Fatality de Juls ("52 Pick-Up"): ráfaga de naipes giratorios y remate final de 10♠ + 6♥ = 16.
static func _card_storm(mc: Node2D, w: Fighter, l: Fighter) -> void:
	var crimson := Color("e63946")
	var gold := Color("ffbe0b")
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.14, 0.01, 0.04, 0.78), 0.35)
	var anims := ["cast_code", "l1", "l3", "heavy", "cast_code", "cast_sudo"]
	var callouts := ["¡BARAJAR!", "¡EL FLOP!", "¡EL TURN!", "¡EL RIVER!", "¡ALL-IN!", "¡10♠ + 6♥ = 16!"]
	for i in anims.size():
		w.scripted_anim = anims[i]
		w.pose_text = callouts[i]
		w.pose_timer = 0.45
		l.flash = 1.0
		l.vel.y = -240.0 if i < anims.size() - 1 else -420.0
		CardBurst.spawn(mc, l.position + Vector2(0, -110), 10, false)
		mc._on_spark(l.position + Vector2(0, -130), callouts[i], gold if i == anims.size() - 1 else crimson)
		mc.shake_amt = 12.0 + float(i) * 2.5
		await mc.get_tree().create_timer(0.28).timeout
	l.state = Fighter.S.KO
	await mc.get_tree().create_timer(0.45).timeout

	CardBurst.spawn(mc, l.position + Vector2(0, -100), 52, false)
	explode(mc, l)
	mc.shake_amt = 28.0
	await mc.get_tree().create_timer(0.25).timeout


## Fatality de Miguel ("Discurso Final"): elocuencia imparable + remate en dúo con Amor.
static func _duo_speech(mc: Node2D, w: Fighter, l: Fighter) -> void:
	var gold := Color("ffd166")
	var blue := Color("2563eb")
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.03, 0.07, 0.22, 0.78), 0.35)
	var phrases := ["¡ESCÚCHAME!", "PUNTO 1...", "SIN EXCUSAS", "¡AMOR, MÍRALO!", "¡CASO CERRADO!"]
	for i in phrases.size():
		w.pose_text = phrases[i]
		w.pose_timer = 0.45
		l.flash = 1.0
		l.vel.y = -240.0 if i < phrases.size() - 1 else -440.0
		if i == 3 or i == 4:
			AmorStriker.spawn(mc, Vector2(l.position.x + w.facing * 70.0, mc.GROUND_Y), -w.facing, "finisher", w.domain_on or w.transform_time > 0.0)
		mc._on_spark(l.position + Vector2(0, -135), phrases[i], gold if i >= 3 else blue)
		Sfx.play("hit_heavy")
		mc.shake_amt = 12.0 + float(i) * 2.5
		await mc.get_tree().create_timer(0.32).timeout
	l.state = Fighter.S.KO
	await mc.get_tree().create_timer(0.45).timeout

	explode(mc, l)
	mc.shake_amt = 28.0
	await mc.get_tree().create_timer(0.25).timeout


## Fatality de Negro ("¡Tiro Libre al Arco!"): pausa incómoda -> se pone morado -> lluvia de balonazos y golazo final.
static func _soccer_frenzy(mc: Node2D, w: Fighter, l: Fighter) -> void:
	var purple := Color("9333ea")
	var neon := Color("e879f9")
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.14, 0.02, 0.25, 0.80), 0.35)
	w.scripted_anim = "espresso"
	w.pose_text = "..."
	w.pose_timer = 0.60
	await mc.get_tree().create_timer(0.55).timeout
	w.rage_time = 3.0
	w.set_aura_state(true)
	w.pose_text = "¡YA ME ESTRESÉ!"
	w.pose_timer = 0.8
	mc._on_spark(w.position + Vector2(0, -210), "¡YA ME ESTRESÉ!", neon)
	mc.shake_amt = 16.0
	await mc.get_tree().create_timer(0.35).timeout
	var anims := ["cast_code", "l3", "cast_code", "heavy"]
	var shouts := ["¡FALTA!", "¡BALONAZO!", "¡AL ÁNGULO!", "¡GOOOOLAZO!"]
	var ball_atk: AttackData = w.data.moves.get("sa")
	for i in anims.size():
		w.scripted_anim = anims[i]
		w.pose_text = shouts[i]
		w.pose_timer = 0.45
		if ball_atk != null:
			var pb := Projectile.new()
			pb.visual_only = true
			pb.setup(w, ball_atk, w.facing, 0.0)
			pb.position = w.position + Vector2(w.facing * 55.0, -108.0)
			mc.add_child(pb)
		l.flash = 1.0
		l.vel.y = -220.0 if i < anims.size() - 1 else -480.0
		mc._on_spark(l.position + Vector2(0, -135), shouts[i], neon if i == anims.size() - 1 else purple)
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 3.5
		await mc.get_tree().create_timer(0.30).timeout
		if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w) or not is_instance_valid(l):
			return
	l.state = Fighter.S.KO
	await mc.get_tree().create_timer(0.45).timeout

	BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 110, neon)
	explode(mc, l)
	mc.shake_amt = 32.0
	await mc.get_tree().create_timer(0.25).timeout


## Fatality de David ("¡A Todo Pique!"): aparece la chica ("¿Tienes moto?"), David estalla en furia y arrolla al rival con motos en pique.
static func _moto_frenzy(mc: Node2D, w: Fighter, l: Fighter) -> void:
	var gold := Color("ffd166")
	var fire := Color("ff5500")
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.20, 0.03, 0.01, 0.80), 0.35)
	w.set_aura_state(true)
	mc.MotoGirlStrikerClass.spawn(mc, Vector2(w.position.x + w.facing * 45.0, mc.GROUND_Y), w.facing)
	w.pose_text = "¡SÍ TENGO MOTO!"
	w.pose_timer = 0.7
	mc._on_spark(w.position + Vector2(0, -210), "¿TIENES MOTO?", gold)
	Sfx.play("powerup")
	mc.shake_amt = 14.0
	await mc.get_tree().create_timer(0.55).timeout
	var anims := ["cast_code", "l3", "cast_code", "heavy"]
	var shouts := ["¡ALL IN!", "¡DOBLE PIQUE!", "¡SIN FRENOS!", "¡A TODO PIQUE!"]
	var moto_atk: AttackData = w.data.moves.get("sb")
	for i in anims.size():
		w.scripted_anim = anims[i]
		w.pose_text = shouts[i]
		w.pose_timer = 0.45
		if moto_atk != null:
			var pm := Projectile.new()
			pm.visual_only = true
			pm.setup(w, moto_atk, w.facing, 0.0, "moto_wheelie")
			pm.position = Vector2(w.position.x + w.facing * 60.0, mc.GROUND_Y - 76.0)
			mc.add_child(pm)
			var tw_m: Tween = mc.create_tween()
			tw_m.tween_property(pm, "position:x", l.position.x + w.facing * 240.0, 0.28)
			tw_m.tween_callback(pm.queue_free)
		l.flash = 1.0
		l.vel.y = -240.0 if i < anims.size() - 1 else -500.0
		CardBurst.spawn(mc, l.position + Vector2(0, -110), 14, false, true)
		BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 18, fire)
		mc._on_spark(l.position + Vector2(0, -135), shouts[i], gold if i == anims.size() - 1 else fire)
		Sfx.play("hit_heavy")
		mc.shake_amt = 14.0 + float(i) * 4.0
		await mc.get_tree().create_timer(0.30).timeout
		if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w) or not is_instance_valid(l):
			return
	l.state = Fighter.S.KO
	await mc.get_tree().create_timer(0.45).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(l):
		return

	CardBurst.spawn(mc, l.position + Vector2(0, -100), 40, false, true)
	BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 90, fire)
	explode(mc, l)
	mc.shake_amt = 32.0
	await mc.get_tree().create_timer(0.25).timeout


## Fatality de El Virgen ("¡Me Tiemblan Las Piernas!"): tiembla nervioso, estalla en rabia y remata a botellazos.
static func _drunk_frenzy(mc: Node2D, w: Fighter, l: Fighter) -> void:
	var amber := Color("f59e0b")
	var pink := Color("fb7185")
	mc.create_tween().tween_property(mc.overlay, "color", Color(0.14, 0.03, 0.22, 0.80), 0.35)
	w.scripted_anim = "espresso"
	w.pose_text = "¡ME TIEMBLAN LAS PIERNAS!"
	w.pose_timer = 0.75
	mc._on_spark(w.position + Vector2(0, -210), "¡ME TIEMBLAN LAS PIERNAS! 💔", pink)
	var base_wx := w.position.x
	for k in 10:
		if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w):
			return
		w.position.x = base_wx + (-7.0 if k % 2 == 0 else 7.0)
		await mc.get_tree().create_timer(0.045).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w) or not is_instance_valid(l):
		return
	w.position.x = base_wx
	w.set_aura_state(true)
	var anims := ["cast_code", "l1", "l3", "heavy"]
	var shouts := ["¡SALUD!", "¡BOTELLAZO!", "¡NO ME AMAN!", "¡PA' LA CASA!"]
	var bot_atk: AttackData = w.data.moves.get("sa")
	for i in anims.size():
		w.scripted_anim = anims[i]
		w.pose_text = shouts[i]
		w.pose_timer = 0.45
		if bot_atk != null:
			var pb := Projectile.new()
			pb.visual_only = true
			pb.setup(w, bot_atk, w.facing, 0.0)
			pb.position = w.position + Vector2(w.facing * 55.0, -110.0)
			mc.add_child(pb)
			var tw_b: Tween = mc.create_tween()
			tw_b.tween_property(pb, "position:x", l.position.x + w.facing * 60.0, 0.24)
			tw_b.tween_callback(pb.queue_free)
		l.flash = 1.0
		l.vel.y = -220.0 if i < anims.size() - 1 else -480.0
		mc._on_spark(l.position + Vector2(0, -135), shouts[i], amber if i == anims.size() - 1 else pink)
		Sfx.play("hit_heavy")
		mc.shake_amt = 13.0 + float(i) * 3.5
		await mc.get_tree().create_timer(0.28).timeout
		if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(w) or not is_instance_valid(l):
			return
	l.state = Fighter.S.KO
	await mc.get_tree().create_timer(0.42).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(l):
		return
	BinaryBurst.spawn(mc, l.position + Vector2(0, -100), 100, amber)
	explode(mc, l)
	mc.shake_amt = 30.0
	await mc.get_tree().create_timer(0.25).timeout


static func explode(mc: Node2D, l: Fighter) -> void:
	var p := CPUParticles2D.new()
	p.position = l.position + Vector2(0, -100)
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 80
	p.lifetime = 1.4
	p.spread = 180.0
	p.initial_velocity_min = 250.0
	p.initial_velocity_max = 750.0
	p.gravity = Vector2(0, 1400)
	p.scale_amount_min = 6.0
	p.scale_amount_max = 16.0
	p.color = l.data.color
	p.z_index = 20
	p.finished.connect(p.queue_free)
	mc.add_child(p)
