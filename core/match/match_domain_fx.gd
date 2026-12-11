extends RefCounted
## Submódulo de secuencia cinematográfica de Expansión de Dominio para MatchController.


static func run(mc: Node2D, f: Fighter) -> void:
	mc._domain_busy = true
	mc._clear_domain_overlay()
	var skip_combo_reason := ""
	if is_instance_valid(f.opp):
		var dx := f.opp.position.x - f.position.x
		var facing_away := absf(dx) > 12.0 and (f.facing != (1 if dx >= 0.0 else -1))
		var tp_behind_active := (not f.opp.is_cpu) and f.opp.tp_evade_win > 0.0 and facing_away
		var tp_evaded := f.opp.ghost or tp_behind_active
		var pre_blocked := (not f.opp.is_cpu) and f.opp.is_blocking() and f.opp._parry_window > 0.0
		if tp_evaded:
			skip_combo_reason = "¡ESQUIVE TELETRANSPORTE!" if (f.opp.ghost or f.opp.tp_evade_win > 0.0) else "¡DOMINIO SIN AGARRE!"
		elif facing_away:
			skip_combo_reason = "¡DOMINIO SIN AGARRE!"
		elif pre_blocked:
			skip_combo_reason = "¡BLOQUEO JUSTO A TIEMPO!"
	mc.mode = mc.M.DOMAIN
	mc._set_stage_props_visible(false)
	if mc.touch_controls != null:
		mc.touch_controls.set_interact_available(false)
		mc.touch_controls.set_combat_visible(false)
	mc.get_tree().call_group("projectiles", "queue_free")
	f.domain_invuln = true
	f.state = Fighter.S.SCRIPTED
	f.vel = Vector2.ZERO
	if is_instance_valid(f.opp):
		f.opp.vel = Vector2.ZERO
	mc.f1.active = false
	mc.f2.active = false
	mc.f1._ai_block = false
	mc.f2._ai_block = false
	mc.f1._ai_h = 0.0
	mc.f2._ai_h = 0.0
	mc.f1.ib.clear()
	mc.f2.ib.clear()
	f.meter = 0.0
	var aborted := await run_transform_intro(mc, f)
	if aborted:
		_restore_caster(f)
		if is_instance_valid(mc):
			mc._domain_busy = false
		return

	var d: Dictionary = f.data.domain
	# Reconstruir el escenario de dominio con la paleta del personaje
	for c in mc.domain_stage.get_children():
		c.queue_free()
	mc.domain_stage.setup(d.palette)
	Sfx.play("domain_activate")
	mc.hud.banner("DOMINIO TOTAL", f.data.accent, "", 0.0)
	if mc._domain_fade_tween != null and mc._domain_fade_tween.is_valid():
		mc._domain_fade_tween.kill()
	var t: Tween = mc.create_tween()
	mc._domain_fade_tween = t
	t.tween_property(mc.overlay, "color", Color(1, 1, 1, 0.92), 0.15)
	t.tween_callback(func() -> void:
		mc.stage.visible = false
		mc.domain_stage.visible = true
		if mc.gauntlet != null:
			mc.gauntlet.set_council_visible(false))
	t.tween_property(mc.overlay, "color", Color(0, 0, 0, 0.0), 0.4)
	t.tween_callback(func() -> void:
		if mc._domain_fade_tween == t:
			mc._domain_fade_tween = null)
	mc.shake_amt = 18.0
	await mc.get_tree().create_timer(1.2).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or mc._is_domain_aborted(f):
		_restore_caster(f)
		if is_instance_valid(mc):
			mc._domain_busy = false
			mc._on_domain_changed(f, false)
		return
	mc.hud.banner(d.name.to_upper(), f.data.accent, d.tagline, 1.2)
	await mc.get_tree().create_timer(1.4).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or mc._is_domain_aborted(f):
		_restore_caster(f)
		if is_instance_valid(mc):
			mc._domain_busy = false
			mc._on_domain_changed(f, false)
		return
	f.scripted_anim = ""
	var orig_opp: Fighter = f.opp
	if skip_combo_reason.is_empty():
		if mc.touch_controls != null and is_instance_valid(f.opp) and not f.opp.is_cpu:
			mc.touch_controls.set_domain_guard_mode(true)
		await f.run_domain_combo()
		if mc.touch_controls != null:
			mc.touch_controls.set_domain_guard_mode(false)
	else:
		if is_instance_valid(f.opp):
			mc._on_spark(f.opp.position + Vector2(0, -185), skip_combo_reason, Color("70f3ff"))
		Sfx.play("block")
		await mc.get_tree().create_timer(0.45).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(f) or not is_instance_valid(f.opp):
		_restore_caster(f)
		if is_instance_valid(mc):
			mc._domain_busy = false
		return
	if f.opp.hp <= 0.0 and f.opp.state != Fighter.S.KO:
		f.opp.state = Fighter.S.KO
		f.opp.knocked_out.emit(f.opp)
	while is_instance_valid(mc) and mc.is_inside_tree() and (mc._ko_swap_pending or (mc.gauntlet != null and mc.gauntlet._swapping)):
		await mc.get_tree().process_frame
	if not is_instance_valid(mc) or not mc.is_inside_tree() or mc.mode != mc.M.DOMAIN or not is_instance_valid(f.opp) or f.opp.state == Fighter.S.KO or mc._is_domain_aborted(f):
		_restore_caster(f)
		if is_instance_valid(mc):
			mc._domain_busy = false
			mc._on_domain_changed(f, false)
		return
	_restore_caster(f)
	f.start_domain()
	mc.f1.active = true
	mc.f2.active = true
	mc.f1.ib.clear()
	mc.f2.ib.clear()
	if is_instance_valid(f.opp) and f.opp.state != Fighter.S.KO:
		f.opp.ghost = false
	f.opp.state = Fighter.S.IDLE if (not skip_combo_reason.is_empty() or f.opp != orig_opp) else Fighter.S.HITSTUN
	mc._domain_busy = false
	mc.mode = mc.M.FIGHT
	if mc.touch_controls != null:
		mc.touch_controls.setup(mc.f1, mc.tag_mode, mc.f2)
		mc.touch_controls.set_combat_visible(true)


static func run_transform_intro(mc: Node2D, f: Fighter) -> bool:
	"""Ejecuta transformación y video de dominio; retorna true si la secuencia fue abortada."""
	if f.data.id == "c5":
		f.scripted_anim = "espresso"
		f.pose_text = "..."
		f.pose_timer = 0.6
		mc.hud.banner("...", Color("e879f9"), "Espere un momento...", 0.5)
		await mc.get_tree().create_timer(0.58).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform(f)
	elif f.data.id == "c2":
		f.pose_text = "¡FILO DEL 16!"
		f.pose_timer = 0.75
		mc.hud.banner("¡FILO SUPREMO DEL 16!", Color("e63946"), "10 + 6 = 16... ¡sin escapatoria!", 0.7)
		f.set_aura_state(true)
		_apply_domain_transform(f)
	elif f.data.id == "c3":
		f.set_aura_state(true, true)
		_apply_domain_transform(f)
	elif f.data.id == "c1":
		f.scripted_anim = "espresso"
		f.pose_text = "¡ERROR 404!"
		f.pose_timer = 0.75
		mc.hud.banner("¡ERROR 404: MODO INCÓGNITO!", Color("00f0ff"), "Acceso root concedido...", 0.7)
		await mc.get_tree().create_timer(0.55).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform(f)
	elif f.data.id == "c6":
		f.scripted_anim = "espresso"
		f.pose_text = "¿Por qué no me quieren?!"
		f.pose_timer = 0.75
		mc.hud.banner("¿POR QUÉ NO ME QUIEREN?!", Color("f59e0b"), "*Mira el celular y se toma el trago*", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true)
	elif f.data.id == "c7":
		f.scripted_anim = "espresso"
		f.pose_text = "¡MODO EXIGENTE!"
		f.pose_timer = 0.75
		mc.hud.banner("¡MODO EXIGENTE!", Color("fbbf24"), "Abran el editor... hoy sustentan", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true)
		_apply_domain_transform(f)
	elif f.data.id == "c8":
		f.scripted_anim = "espresso"
		f.pose_text = "¡REINA NEKO-BARISTA!"
		f.pose_timer = 0.75
		mc.hud.banner("¡SANTUARIO NEKO-BARISTA!", Color("ff8fab"), "Espresso doble y nueve vidas...", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform(f)
	elif f.data.id == "c9":
		f.scripted_anim = "espresso"
		f.pose_text = "¡FIEBRE DISCO 80s!"
		f.pose_timer = 0.75
		mc.hud.banner("¡FIEBRE DISCO 80s!", Color("22d3ee"), "¡Sube el volumen y baila hasta el KO!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true)
		_apply_domain_transform(f)
	elif f.data.id == "c10":
		f.scripted_anim = "espresso"
		f.pose_text = "¡ARQUITECTURA DEL VACÍO!"
		f.pose_timer = 0.75
		mc.hud.banner("ARQUITECTURA FINAL: VACÍO", Color("2dd4bf"), "¡Variables en orden y tajo del vacío!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)
	elif f.data.id == "c11":
		f.scripted_anim = "espresso"
		f.pose_text = "¡TEMPLO DEL HIERRO!"
		f.pose_timer = 0.75
		mc.hud.banner("TEMPLO DEL HIERRO", Color("fb923c"), "¡Camisa rasgada · Titán Desatado!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)
	elif f.data.id == "c12":
		f.scripted_anim = "espresso"
		f.pose_text = "¡DESPERTAR SERAFÍN!"
		f.pose_timer = 0.75
		mc.hud.banner("SANTUARIO DEL SÉPTIMO DESCANSO", Color("facc15"), "¡Alas serafín y luz sin esfuerzo!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)
	elif f.data.id == "c13":
		f.scripted_anim = "espresso"
		f.pose_text = "¡CUMBRE SIN CARETAS!"
		f.pose_timer = 0.75
		mc.hud.banner("CUMBRE SIN CARETAS", Color("10b981"), "¡Cima andina, cero hipocresía y viento dorado!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)
	elif f.data.id == "c14":
		f.scripted_anim = "espresso"
		f.pose_text = "¡FRECUENCIA 39!"
		f.pose_timer = 0.75
		mc.hud.banner("CATEDRAL SINTÉTICA 39", Color("00f0d4"), "¡Gótico Neón, ecualizadores cian y cadenas de plata!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)
	elif f.data.id == "c15":
		f.scripted_anim = "espresso"
		f.pose_text = "¡ONLY ENGLISH!"
		f.pose_timer = 0.75
		mc.hud.banner("LONDON CLASSROOM", Color("facc15"), "¡Queen of English · Reglas reales y puro Flow británico!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)
	elif f.data.id == "c16":
		f.scripted_anim = "espresso"
		f.pose_text = "¡CERO ABSOLUTO!"
		f.pose_timer = 0.75
		mc.hud.banner("CERO ABSOLUTO", Color("38bdf8"), "¡Sangre fría, armadura glaciar y tormenta ártica!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)
	elif f.data.id == "c17":
		f.scripted_anim = "espresso"
		f.pose_text = "¡CORTE FINAL!"
		f.pose_timer = 0.75
		mc.hud.banner("AULA 404 · CORTE FINAL", Color("ef4444"), "¡Reloj a cero, sello carmesí y examen definitivo!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)
	elif f.data.id == "c18":
		f.scripted_anim = "espresso"
		f.pose_text = "¡KERNEL PANIC!"
		f.pose_timer = 0.75
		mc.hud.banner("KERNEL PANIC 0x00", Color("22c55e"), "¡Producción viernes 5 PM — sin backup ni rollback!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)
	elif f.data.id == "c19":
		f.scripted_anim = "espresso"
		f.pose_text = "¡00:00 CERRADO!"
		f.pose_timer = 0.75
		mc.hud.banner("00:00 · PLATAFORMA CERRADA", Color("ef4444"), "¡El reloj marcó cero — se acabaron las prórrogas!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)
	elif f.data.id == "c20":
		f.scripted_anim = "espresso"
		f.pose_text = "¡ÉGIDA CELESTIAL!"
		f.pose_timer = 0.75
		mc.hud.banner("SANTUARIO CELESTIAL", Color("f59e0b"), "¡Luz dorada y azul — la Diosa desciende al combate!", 0.7)
		await mc.get_tree().create_timer(0.65).timeout
		f.set_aura_state(true, true)
		_apply_domain_transform_frames(f)

	if mc._is_domain_aborted(f) or not is_instance_valid(mc) or not mc.is_inside_tree():
		return true

	_apply_domain_transform(f)

	if DisplayServer.get_name() != "headless" and not mc.MatchIntroClass.find_domain_video(f.data.sprite_dir).is_empty():
		var dom_fx: Node = mc.MatchIntroClass.new()
		mc.add_child(dom_fx)
		await dom_fx.play_domain_video(mc, f, mc.hud)
	if not is_instance_valid(mc) or not mc.is_inside_tree() or mc._is_domain_aborted(f):
		return true
	return false


static func _restore_caster(f: Fighter) -> void:
	if not is_instance_valid(f):
		return
	f.domain_invuln = false
	f.scripted_anim = ""
	if f.hp > 0.0 and f.state == Fighter.S.SCRIPTED:
		f.state = Fighter.S.IDLE
		f.sf = 0.0
		if is_instance_valid(f.opp):
			f._face_opp()


static func _apply_domain_transform(f: Fighter) -> void:
	if f.data != null and f.data.id in ["c4", "c6"]:
		f.set_aura_state(true, true)
	_apply_domain_transform_frames(f)


static func _apply_domain_transform_frames(f: Fighter) -> void:
	f.transform_time = maxf(f.transform_time, 12.0)
	if f.rig != null and f._domain_frames != null:
		f.rig.sprite_frames = f._domain_frames
		if f.rig.sprite_frames.has_animation("idle"):
			f.rig.play("idle")
	f._sync_rig()
