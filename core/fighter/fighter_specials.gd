extends RefCounted
## Submódulo de ataques especiales, trampas, buffs y teletransporte para Fighter.

const MotoGirlStrikerClass = preload("res://core/combat/moto_girl_striker.gd")
const BlackoutTeleportClass = preload("res://core/combat/blackout_teleport.gd")
const EloquenceBurstClass = preload("res://core/combat/eloquence_burst.gd")
const TeleportBurstClass = preload("res://core/combat/teleport_burst.gd")
const RedCardTrapClass = preload("res://core/combat/red_card_trap.gd")
const CardTrapClass = preload("res://core/combat/card_trap.gd")
const AmorTrapClass = preload("res://core/combat/amor_trap.gd")
const VistoTrapClass = preload("res://core/combat/visto_trap.gd")
const QuizTrapClass = preload("res://core/combat/quiz_trap.gd")
const MichiTrapClass = preload("res://core/combat/michi_trap.gd")
const DanceTrapClass = preload("res://core/combat/dance_trap.gd")
const VarTrapClass = preload("res://core/combat/var_trap.gd")
const GymTrapClass = preload("res://core/combat/gym_trap.gd")
const HaloTrapClass = preload("res://core/combat/halo_trap.gd")
const TrailTrapClass = preload("res://core/combat/trail_trap.gd")
const SynthTrapClass = preload("res://core/combat/synth_trap.gd")
const EnglishQuizTrapClass = preload("res://core/combat/english_quiz_trap.gd")
const FrostTrapClass = preload("res://core/combat/frost_trap.gd")
const HourglassTrapClass = preload("res://core/combat/hourglass_trap.gd")
const MemoryLeakTrapClass = preload("res://core/combat/memory_leak_trap.gd")
const DeadlineTrapClass = preload("res://core/combat/deadline_trap.gd")
const AstridTrapClass = preload("res://core/combat/astrid_trap.gd")


static func dispatch_effect(f: Node2D, effect: String) -> bool:
	## Despacha `atk.effect` por tabla única; marca `lunged = true` salvo en `amor_combo`.
	match effect:
		"coffee":
			f.lunged = true
			drink(f)
		"coldbrew":
			f.lunged = true
			pour(f)
		"curse_16":
			f.lunged = true
			curse_16(f)
		"card_trap":
			f.lunged = true
			card_trap(f)
		"rage_buff":
			f.lunged = true
			rage_buff(f)
		"chip_mine":
			f.lunged = true
			chip_mine(f)
		"amor_combo":
			amor_combo(f)
		"eloquence_buff":
			f.lunged = true
			eloquence_buff(f)
		"amor_trap":
			f.lunged = true
			amor_trap(f)
		"stress_buff":
			f.lunged = true
			stress_buff(f)
		"redcard_trap":
			f.lunged = true
			redcard_trap(f)
		"phone_recharge":
			f.lunged = true
			phone_recharge(f)
		"visto_trap":
			f.lunged = true
			visto_trap(f)
		"profe_coffee":
			f.lunged = true
			profe_coffee(f)
		"quiz_trap":
			f.lunged = true
			quiz_trap(f)
		"coffee_cat":
			f.lunged = true
			coffee_cat(f)
		"michi_trap":
			f.lunged = true
			michi_trap(f)
		"disco_beat":
			f.lunged = true
			disco_beat(f)
		"dance_trap":
			f.lunged = true
			dance_trap(f)
		"fabian_zen":
			f.lunged = true
			fabian_zen(f)
		"var_trap":
			f.lunged = true
			var_trap(f)
		"santiago_preworkout":
			f.lunged = true
			santiago_preworkout(f)
		"gym_trap":
			f.lunged = true
			gym_trap(f)
		"borrego_siesta":
			f.lunged = true
			borrego_siesta(f)
		"halo_trap":
			f.lunged = true
			halo_trap(f)
		"wilson_segundo_aire":
			f.lunged = true
			wilson_segundo_aire(f)
		"trail_trap":
			f.lunged = true
			trail_trap(f)
		"sergio_playlist":
			f.lunged = true
			sergio_playlist(f)
		"synth_trap":
			f.lunged = true
			synth_trap(f)
		"miss_english_break":
			f.lunged = true
			miss_english_break(f)
		"english_quiz_trap":
			f.lunged = true
			english_quiz_trap(f)
		"rrota_sangre_fria":
			f.lunged = true
			rrota_sangre_fria(f)
		"frost_trap":
			f.lunged = true
			frost_trap(f)
		"parcial_tiempo":
			f.lunged = true
			parcial_tiempo(f)
		"hourglass_trap":
			f.lunged = true
			hourglass_trap(f)
		"bug_hotfix":
			f.lunged = true
			bug_hotfix(f)
		"memory_leak_trap":
			f.lunged = true
			memory_leak_trap(f)
		"deadline_overdrive":
			f.lunged = true
			deadline_overdrive(f)
		"deadline_trap":
			f.lunged = true
			deadline_trap(f)
		"astrid_combo":
			astrid_combo(f)
		"astrid_trap":
			f.lunged = true
			astrid_trap(f)
		_:
			return false
	return true


static func fire(f: Node2D) -> void:
	if not is_instance_valid(f) or f.get_parent() == null:
		return
	Sfx.play("proj_card" if (f.data != null and f.data.id in ["c2", "c3"]) else "proj_code")
	var atk: AttackData = f.atk
	var face: int = int(f.facing)
	if f.data != null and f.data.id == "c2":
		var is_heavy: bool = (atk.key == "sb")
		var angles := [-14.0, -8.5, -3.0, 3.0, 8.5, 14.0] if is_heavy else [-8.0, 0.0, 8.0]
		var textures := [
			"res://assets/vfx/cards/card_10s.png",
			"res://assets/vfx/cards/card_6h.png",
			"res://assets/vfx/cards/card_9d.png",
			"res://assets/vfx/cards/card_7c.png",
			"res://assets/vfx/cards/card_as.png",
			"res://assets/vfx/cards/card_6h.png",
		]
		for i in angles.size():
			var p := Projectile.new()
			p.setup(f, atk, face, angles[i], textures[i % textures.size()])
			var y_off := (float(i) - float(angles.size() - 1) * 0.5) * 9.0
			p.position = f.position + Vector2(float(face) * (58.0 + float(i % 2) * 14.0), atk.offset.y + y_off)
			f.get_parent().add_child(p)
		if is_heavy:
			f.spark.emit(f.position + Vector2(0, -195), "¡10 + 6 = 16!", Color("e63946"))
		return

	if f.data != null and f.data.id == "c3":
		if atk.key == "sb":
			MotoGirlStrikerClass.spawn(f.get_parent(), Vector2(f.position.x + float(face) * 42.0, float(f.ground_y)), face)
			var moto_atk: AttackData = atk.clone_with_damage(72.0) if bool(f.domain_on) else atk
			var p_moto := Projectile.new()
			p_moto.setup(f, moto_atk, face, 0.0, "moto_wheelie")
			p_moto.position = Vector2(f.position.x + float(face) * 74.0, float(f.ground_y) - 76.0)
			f.get_parent().add_child(p_moto)
			if bool(f.domain_on):
				var p_moto2 := Projectile.new()
				p_moto2.setup(f, moto_atk, face, -4.0, "moto_wheelie")
				p_moto2.position = Vector2(f.position.x + float(face) * 12.0, float(f.ground_y) - 94.0)
				f.get_parent().add_child(p_moto2)
				f.spark.emit(f.position + Vector2(0, -195), "¡PIQUE TURBO!", Color("ff4500"))
			else:
				f.spark.emit(f.position + Vector2(0, -195), "¿TIENES MOTO?", Color("ffaa00"))
			return
		var chip_angles: Array[float] = [-3.5, 0.0, 3.5]
		for i in chip_angles.size():
			var p_chip := Projectile.new()
			p_chip.setup(f, atk, face, chip_angles[i], "res://assets/vfx/cards/casino_chip.png")
			var y_off: float = (float(i) - 1.0) * 14.0
			var x_off: float = 76.0 if i == 1 else 54.0
			p_chip.position = f.position + Vector2(float(face) * x_off, atk.offset.y + y_off)
			f.get_parent().add_child(p_chip)
		return

	if f.data != null and f.data.id == "c5":
		if atk.key == "sb":
			for i in 3:
				var pb := Projectile.new()
				pb.setup(f, atk, face, (float(i) - 1.0) * 9.5)
				pb.position = f.position + Vector2(float(face) * 64.0, atk.offset.y + (float(i) - 1.0) * 14.0)
				f.get_parent().add_child(pb)
			f.spark.emit(f.position + Vector2(0, -198), "¡HAT-TRICK DE RABIA!", Color("e879f9"))
			return
		var p_ball := Projectile.new()
		p_ball.setup(f, atk, face)
		p_ball.position = f.position + Vector2(float(face) * 62.0, atk.offset.y)
		f.get_parent().add_child(p_ball)
		return

	if f.data != null and f.data.id == "c6":
		var jitter_max: float = 16.0 if bool(f.domain_on) else 0.0
		if atk.key == "sb":
			var base_angs: Array[float] = [-12.0, 0.0, 12.0]
			for i in base_angs.size():
				var p_bot := Projectile.new()
				var ang: float = base_angs[i] + (randf_range(-jitter_max, jitter_max) if jitter_max > 0.0 else 0.0)
				p_bot.setup(f, atk, face, ang)
				p_bot.position = f.position + Vector2(float(face) * 64.0, atk.offset.y + (float(i) - 1.0) * 14.0)
				f.get_parent().add_child(p_bot)
			f.spark.emit(f.position + Vector2(0, -198), "¡RONDA DE TRAGOS!", Color("f59e0b"))
			return
		var p_b := Projectile.new()
		var ang_single: float = randf_range(-jitter_max, jitter_max) if jitter_max > 0.0 else 0.0
		p_b.setup(f, atk, face, ang_single)
		p_b.position = f.position + Vector2(float(face) * 62.0, atk.offset.y)
		f.get_parent().add_child(p_b)
		return

	if f.data != null and f.data.id == "c7":
		if atk.key == "sb":
			var p_angs: Array[float] = [-10.0, 0.0, 10.0]
			for i in p_angs.size():
				var pp := Projectile.new()
				pp.setup(f, atk, face, p_angs[i])
				pp.position = f.position + Vector2(float(face) * 64.0, atk.offset.y + (float(i) - 1.0) * 14.0)
				f.get_parent().add_child(pp)
			f.spark.emit(f.position + Vector2(0, -198), "¡NOTA 0.0!", Color("fbbf24"))
			return
		var p_err := Projectile.new()
		p_err.setup(f, atk, face)
		p_err.position = f.position + Vector2(float(face) * 62.0, atk.offset.y)
		f.get_parent().add_child(p_err)
		return

	if f.data != null and f.data.id == "c1" and atk.key == "sb":
		var cmd_atk: AttackData = atk.clone_with_damage(74.0 if bool(f.domain_on) else 58.0)
		var pm1 := Projectile.new()
		pm1.setup(f, cmd_atk, face, 0.0)
		pm1.position = Vector2(f.position.x + float(face) * 66.0, float(f.ground_y) - 74.0)
		f.get_parent().add_child(pm1)
		var opp_x: float = f.opp.position.x if f.opp != null else (f.position.x + float(face) * 220.0)
		var pm2 := Projectile.new()
		pm2.setup(f, cmd_atk, -face, 0.0)
		pm2.position = Vector2(clampf(opp_x + float(face) * 250.0, -float(f.stage_half), float(f.stage_half)), float(f.ground_y) - 82.0)
		f.get_parent().add_child(pm2)
		f.spark.emit(f.position + Vector2(0, -195), "¡SUDO FORK BOMB!", Color("33ff73"))
		return

	var p := Projectile.new()
	p.setup(f, atk, face)
	p.position = f.position + Vector2(float(face) * 60.0, atk.offset.y)
	f.get_parent().add_child(p)


static func _spawn_trap(f: Node2D, trap_cls: GDScript, min_d: float, max_d: float, def_d: float, text: String, col: Color, chip_flag: bool = false) -> void:
	if not is_instance_valid(f) or f.get_parent() == null:
		return
	var t: Node2D = trap_cls.new()
	if chip_flag:
		t.setup(f, true)
	else:
		t.setup(f)
	var dist := clampf(absf(f.opp.position.x - f.position.x), min_d, max_d) if f.opp != null else def_d
	var x := clampf(f.position.x + float(f.facing) * dist, -float(f.stage_half), float(f.stage_half))
	t.position = Vector2(x, float(f.ground_y))
	f.get_parent().add_child(t)
	Sfx.play("trap_set")
	f.spark.emit(f.position + Vector2(0, -200), text, col)


static func pour(f: Node2D) -> void:
	if not is_instance_valid(f) or f.get_parent() == null:
		return
	var p := CoffeePuddle.new()
	p.setup(f)
	var dist := clampf(absf(f.opp.position.x - f.position.x), 110.0, 260.0) if f.opp != null else 200.0
	var x := clampf(f.position.x + float(f.facing) * dist, -float(f.stage_half), float(f.stage_half))
	p.position = Vector2(x, float(f.ground_y))
	f.get_parent().add_child(p)
	Sfx.play("puddle_splash")
	f.spark.emit(f.position + Vector2(0, -200), "COLD BREW", Color("4cc9f0"))


static func drink(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -200), "ESPRESSO", Color("c8873a"))


static func curse_16(f: Node2D) -> void:
	f.curse_16_time = 6.0
	f.fusion_16_active = true
	f.fusion_16_timer = 1.6
	f.meter = minf(100.0, float(f.meter) + 15.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -200), "¡10♠ y 6♥ CONVERGEN...!", Color("e63946"))
	f.shake.emit(6.0)


static func fire_getsuga_16(f: Node2D) -> void:
	if f.get_parent() == null or int(f.state) == f.S.KO:
		return
	var ga := AttackData.new()
	ga.key = "getsuga_16"
	ga.damage = 110.0 if bool(f.domain_on) else 72.0
	ga.hitstun = 34
	ga.blockstun = 18
	ga.knockback = 540.0
	ga.launch = 620.0
	ga.proj_speed = 1050.0
	ga.size = Vector2(180, 180)
	ga.offset = Vector2(0, -110)
	ga.proj_text = "16"
	var p := Projectile.new()
	p.setup(f, ga, int(f.facing), 0.0)
	p.position = f.position + Vector2(float(f.facing) * 80.0, -110.0)
	f.get_parent().add_child(p)
	CardBurst.spawn(f.get_parent(), f.position + Vector2(0, -145), 22, false)
	BinaryBurst.spawn(f.get_parent(), f.position + Vector2(0, -145), 16, Color("e63946"))
	Sfx.play("hit_heavy")
	f.shake.emit(16.0)
	f.spark.emit(f.position + Vector2(0, -210), "¡10 + 6 = 16! ¡TAJO DEL 16!", Color("ffd166"))


static func card_trap(f: Node2D) -> void:
	if not is_instance_valid(f) or f.get_parent() == null:
		return
	var t: Node2D = CardTrapClass.new()
	t.setup(f)
	var x := clampf(f.position.x + float(f.facing) * 240.0, -float(f.stage_half), float(f.stage_half))
	t.position = Vector2(x, float(f.ground_y))
	f.get_parent().add_child(t)
	Sfx.play("trap_set")
	f.spark.emit(f.position + Vector2(0, -200), "TRAMPA [10+6=16]", Color("e63946"))


static func rage_buff(f: Node2D) -> void:
	f.rage_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, true)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -200), "¡HOUSE RULES! (+12% DMG)", Color("ff6b00"))
	f.shake.emit(6.0)


static func chip_mine(f: Node2D) -> void:
	_spawn_trap(f, CardTrapClass, 110.0, 250.0, 200.0, "¡SPLIT THE POT!", Color("ffaa00"), true)


static func amor_combo(f: Node2D) -> void:
	if not is_instance_valid(f) or f.get_parent() == null:
		return
	if bool(f.domain_on) or float(f.transform_time) > 0.0:
		EloquenceBurstClass.spawn(f.get_parent(), f.position + Vector2(float(f.facing) * 75.0, -90.0), 22, true)
		f.spark.emit(f.position + Vector2(0, -205), "¡JUICIO DIVINO!", Color("ffd166"))
	else:
		var target_x := clampf(f.position.x + float(f.facing) * 95.0, -float(f.stage_half), float(f.stage_half))
		AmorStriker.spawn(f.get_parent(), Vector2(target_x, float(f.ground_y)), int(f.facing), "combo", false)
		f.spark.emit(f.position + Vector2(0, -205), "¡AMOR, MÍRALO!", Color("ffd166"))
	Sfx.play("powerup")


static func eloquence_buff(f: Node2D) -> void:
	f.rage_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -200), "¡CONVENCIDO! (+12% DMG)", Color("ffd166"))


static func amor_trap(f: Node2D) -> void:
	_spawn_trap(f, AmorTrapClass, 110.0, 240.0, 200.0, "¡EMBOSCADA DE PAREJA!", Color("ffd166"))


static func astrid_combo(f: Node2D) -> void:
	if not is_instance_valid(f) or f.get_parent() == null:
		return
	var dom := bool(f.domain_on) or float(f.transform_time) > 0.0
	var target_x := clampf(f.position.x + float(f.facing) * 95.0, -float(f.stage_half), float(f.stage_half))
	AmorStriker.spawn(f.get_parent(), Vector2(target_x, float(f.ground_y)), int(f.facing), "combo", dom, "miguel")
	f.rage_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, dom)
	f.spark.emit(f.position + Vector2(0, -205), "¡MIGUEL, CÚBREME!", Color("38bdf8"))
	Sfx.play("powerup")


static func astrid_trap(f: Node2D) -> void:
	_spawn_trap(f, AstridTrapClass, 110.0, 240.0, 200.0, "¡SELLO DEL SANTUARIO!", Color("f59e0b"))


static func stress_buff(f: Node2D) -> void:
	f.rage_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡YA ME ESTRESÉ! (+12% DMG)", Color("e879f9"))
	f.shake.emit(6.0)


static func redcard_trap(f: Node2D) -> void:
	_spawn_trap(f, RedCardTrapClass, 110.0, 240.0, 200.0, "¡TARJETA ROJA!", Color("ef4444"))


static func phone_recharge(f: Node2D) -> void:
	f.rage_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, true)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡QUÉ LINDAS... POR QUÉ NO ME AMAN! 💔", Color("fb7185"))
	f.shake.emit(5.0)


static func visto_trap(f: Node2D) -> void:
	_spawn_trap(f, VistoTrapClass, 110.0, 240.0, 200.0, "¡VISTO ✓✓!", Color("38bdf8"))


static func profe_coffee(f: Node2D) -> void:
	f.rage_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡UN SORBO Y SIGAN! 🤙", Color("fbbf24"))
	f.shake.emit(5.0)


static func quiz_trap(f: Node2D) -> void:
	_spawn_trap(f, QuizTrapClass, 110.0, 240.0, 200.0, "¡PARCIAL SORPRESA!", Color("fbbf24"))


static func coffee_cat(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡ARTE LATTE PERFECTO!", Color("f3c68f"))


static func michi_trap(f: Node2D) -> void:
	_spawn_trap(f, MichiTrapClass, 100.0, 230.0, 190.0, "¡MICHI AL ATAQUE!", Color("ff8fab"))


static func disco_beat(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡SUBIR EL BEAT!", Color("22d3ee"))


static func dance_trap(f: Node2D) -> void:
	_spawn_trap(f, DanceTrapClass, 100.0, 230.0, 190.0, "¡PISTA ELECTRIZANTE!", Color("f472b6"))


static func fabian_zen(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡ARQUITECTURA ZEN!", Color("2dd4bf"))


static func var_trap(f: Node2D) -> void:
	_spawn_trap(f, VarTrapClass, 100.0, 230.0, 190.0, "¡ARQUITECTURA DE VARIABLES!", Color("2dd4bf"))


static func santiago_preworkout(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡PRE-ENTRENO ACTIVO!", Color("fb923c"))


static func gym_trap(f: Node2D) -> void:
	_spawn_trap(f, GymTrapClass, 100.0, 230.0, 190.0, "¡RÉCORD PERSONAL!", Color("fb923c"))


static func borrego_siesta(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡SIESTA ESTRATÉGICA!", Color("38bdf8"))


static func halo_trap(f: Node2D) -> void:
	_spawn_trap(f, HaloTrapClass, 100.0, 230.0, 190.0, "¡SELLO CELESTIAL!", Color("facc15"))


static func wilson_segundo_aire(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡SEGUNDO AIRE!", Color("10b981"))


static func trail_trap(f: Node2D) -> void:
	_spawn_trap(f, TrailTrapClass, 100.0, 230.0, 190.0, "¡FUERA CARETAS!", Color("10b981"))


static func sergio_playlist(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡PLAYLIST AESTHETIC!", Color("00f0d4"))


static func synth_trap(f: Node2D) -> void:
	_spawn_trap(f, SynthTrapClass, 100.0, 230.0, 190.0, "¡SELLO SINTÉTICO!", Color("00f0d4"))


static func miss_english_break(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡BREAK TIME!", Color("facc15"))


static func english_quiz_trap(f: Node2D) -> void:
	_spawn_trap(f, EnglishQuizTrapClass, 100.0, 230.0, 190.0, "¡POP QUIZ!", Color("facc15"))


static func rrota_sangre_fria(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡SANGRE FRÍA!", Color("38bdf8"))


static func frost_trap(f: Node2D) -> void:
	_spawn_trap(f, FrostTrapClass, 100.0, 230.0, 190.0, "¡SELLO GLACIAR!", Color("38bdf8"))


static func parcial_tiempo(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 55.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡FALTA MEDIA HORA!", Color("facc15"))


static func hourglass_trap(f: Node2D) -> void:
	_spawn_trap(f, HourglassTrapClass, 100.0, 230.0, 190.0, "¡TIEMPO AGOTADO!", Color("ef4444"))


static func bug_hotfix(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.glitch_time = maxf(float(f.glitch_time), 0.36)
	f.hp = minf(f.data.max_hp, float(f.hp) + 50.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	if is_instance_valid(f.get_parent()):
		BinaryBurst.spawn_glitch(f.get_parent(), f.position + Vector2(0, -110), 16, Color("0ea5e9"))
	f.spark.emit(f.position + Vector2(0, -205), "¡HOTFIX OVERCLOCK!", Color("22c55e"))


static func memory_leak_trap(f: Node2D) -> void:
	_spawn_trap(f, MemoryLeakTrapClass, 100.0, 230.0, 190.0, "¡MEMORY LEAK!", Color("22c55e"))


static func deadline_overdrive(f: Node2D) -> void:
	f.coffee_time = 6.0
	f.hp = minf(f.data.max_hp, float(f.hp) + 50.0)
	f.meter = minf(100.0, float(f.meter) + 15.0)
	f.set_aura_state(true, bool(f.domain_on) or float(f.transform_time) > 0.0)
	Sfx.play("powerup")
	f.spark.emit(f.position + Vector2(0, -205), "¡PRÓRROGA 23:59!", Color("f59e0b"))


static func deadline_trap(f: Node2D) -> void:
	_spawn_trap(f, DeadlineTrapClass, 100.0, 230.0, 190.0, "¡CIERRE DE PLATAFORMA!", Color("f59e0b"))


static func teleport(f: Node2D) -> void:
	if not is_instance_valid(f) or f.get_parent() == null:
		return
	f.tp_cd = 1.6
	f.tp_evade_win = 0.42
	f.ib.clear()
	f.state = f.S.SCRIPTED
	f.ghost = true
	f.vel = Vector2.ZERO
	Sfx.play("teleport")
	# Si el personaje tiene teletransporte NB3 propio (hoja PNG), ese reemplaza a los efectos de codigo.
	var has_png_tp: bool = f.data != null and TeleportBurstClass.has_frames(str(f.data.id))
	var is_cards: bool = (f.data != null and f.data.id == "c2") and not has_png_tp
	var is_chips: bool = (f.data != null and f.data.id == "c3") and not has_png_tp
	var is_eloquence: bool = (f.data != null and f.data.id == "c4") and not has_png_tp
	var is_blackout: bool = (f.data != null and f.data.id == "c5") and not has_png_tp
	var is_drunk: bool = (f.data != null and f.data.id == "c6")
	var green := Color(0.2, 1.0, 0.45)
	var bo: Node = null
	var cid: String = f.data.id if f.data != null else ""
	if is_chips:
		CardBurst.spawn(f.get_parent(), f.position + Vector2(0, -90), 22, false, true)
		f.shake.emit(5.0)
	elif is_cards:
		CardBurst.spawn(f.get_parent(), f.position + Vector2(0, -90), 26, false)
	elif is_eloquence:
		EloquenceBurstClass.spawn(f.get_parent(), f.position + Vector2(0, -90), 20, false)
		f.shake.emit(4.0)
	elif is_blackout:
		bo = BlackoutTeleportClass.start(f.get_parent(), f.position)
		f.shake.emit(4.0)
	else:
		if not TeleportBurstClass.spawn(f.get_parent(), f.position + Vector2(0, -135), cid, false):
			BinaryBurst.spawn(f.get_parent(), f.position + Vector2(0, -90), 30, green)
		if is_drunk:
			f.spark.emit(f.position + Vector2(0, -190), "¿DÓNDE ESTOY?", Color("f59e0b"))
	await f.get_tree().create_timer(0.18).timeout
	if not is_instance_valid(f) or not is_instance_valid(f.opp) or f.get_parent() == null:
		if is_instance_valid(f):
			f.ghost = false
			if int(f.state) == f.S.SCRIPTED:
				f.state = f.S.IDLE
				f.sf = 0.0
		return
	var dest: float = f.opp.position.x - float(f.opp.facing) * 110.0
	if absf(dest) > float(f.stage_half):
		dest = f.opp.position.x + float(f.opp.facing) * 110.0
	f.position.x = clampf(dest, -float(f.stage_half), float(f.stage_half))
	if is_chips:
		CardBurst.spawn(f.get_parent(), f.position + Vector2(0, -90), 26, true, true)
		f.shake.emit(7.0)
	elif is_cards:
		CardBurst.spawn(f.get_parent(), f.position + Vector2(0, -90), 26, true)
	elif is_eloquence:
		EloquenceBurstClass.spawn(f.get_parent(), f.position + Vector2(0, -90), 22, true)
		f.shake.emit(5.0)
	elif is_blackout:
		if bo != null and is_instance_valid(bo):
			bo.switch_to_spotlight(f.position)
		BinaryBurst.spawn(f.get_parent(), f.position + Vector2(0, -90), 18, Color("c084fc"))
		f.shake.emit(6.0)
	else:
		if not TeleportBurstClass.spawn(f.get_parent(), f.position + Vector2(0, -135), cid, true):
			BinaryBurst.spawn(f.get_parent(), f.position + Vector2(0, -90), 30, green)
		if is_drunk:
			f.spark.emit(f.position + Vector2(0, -190), "¡AQUÍ ERA! *HIP*", Color("fb7185"))
		elif cid == "c7":
			f.spark.emit(f.position + Vector2(0, -195), "¡REVISIÓN DE CÓDIGO!", Color("fbbf24"))
			f.shake.emit(6.0)
		elif cid == "c16":
			f.spark.emit(f.position + Vector2(0, -195), "¡PASO DE ESCARCHA!", Color("38bdf8"))
			f.shake.emit(5.0)
		elif cid == "c17":
			f.spark.emit(f.position + Vector2(0, -195), "¡ENTREGA EL EXAMEN!", Color("ef4444"))
			f.shake.emit(5.0)
		elif cid == "c18":
			f.glitch_time = maxf(float(f.glitch_time), 0.28)
			if is_instance_valid(f.get_parent()):
				BinaryBurst.spawn_glitch(f.get_parent(), f.position + Vector2(0, -110), 14, Color("0ea5e9"))
			f.spark.emit(f.position + Vector2(0, -195), "¡HOTFIX GLITCH!", Color("22c55e"))
			f.shake.emit(5.0)
		elif cid == "c19":
			f.spark.emit(f.position + Vector2(0, -195), "¡ÚLTIMO MINUTO!", Color("f59e0b"))
			f.shake.emit(5.0)
		elif cid == "c20":
			f.spark.emit(f.position + Vector2(0, -195), "¡DESTELLO ASTRAL!", Color("f59e0b"))
			f.shake.emit(5.0)
	await f.get_tree().create_timer(0.14).timeout
	if not is_instance_valid(f):
		return
	f.ghost = false
	if int(f.state) == f.S.SCRIPTED:
		f.state = f.S.IDLE
		if is_instance_valid(f.opp):
			f._face_opp()
		f.sf = 0.0
