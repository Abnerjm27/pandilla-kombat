extends RefCounted
## Submódulo de Expansión de Dominio (inicio, fin y combo cinematográfico) para Fighter.


static func start_domain(f: Node2D) -> void:
	f.domain_on = true
	f.domain_time = float(f.data.domain.get("duration", 10.0))
	f.meter = 100.0
	if f.saiyan_aura != null:
		f.saiyan_aura.domain_mode = true
		f.saiyan_aura.active = true
	if f.card_aura != null:
		f.card_aura.active = true
	if f.fury_aura != null:
		f.fury_aura.domain_mode = true
		f.fury_aura.active = true
	if f.eloquence_aura != null:
		f.eloquence_aura.domain_mode = true
		f.eloquence_aura.active = true
	if f.stress_aura != null:
		f.stress_aura.demon_mode = true
		f.stress_aura.active = true
	if f.drunk_aura != null:
		f.drunk_aura.domain_mode = true
		f.drunk_aura.active = true
	if f.profe_aura != null:
		f.profe_aura.active = true
	if f.carito_aura != null:
		f.carito_aura.neko_mode = true
		f.carito_aura.active = true
	if f.ronald_aura != null:
		f.ronald_aura.active = true
	if f.fabian_aura != null:
		f.fabian_aura.mugetsu_mode = true
		f.fabian_aura.active = true
	if f.santiago_aura != null:
		f.santiago_aura.titan_mode = true
		f.santiago_aura.active = true
	if f.borrego_aura != null:
		f.borrego_aura.angel_mode = true
		f.borrego_aura.active = true
	if f.wilson_aura != null:
		f.wilson_aura.summit_mode = true
		f.wilson_aura.active = true
	if f.rig != null and f._domain_frames != null:
		f.rig.sprite_frames = f._domain_frames
		if f.rig.sprite_frames.has_animation("idle"):
			f.rig.play("idle")
	f.domain_changed.emit(f, true)


static func end_domain(f: Node2D) -> void:
	if not bool(f.domain_on):
		return
	f.domain_on = false
	f.meter = 0.0
	if f.saiyan_aura != null:
		f.saiyan_aura.active = false
	if f.card_aura != null:
		f.card_aura.active = false
	if f.fury_aura != null:
		f.fury_aura.active = false
	if f.eloquence_aura != null:
		f.eloquence_aura.active = false
	if f.stress_aura != null:
		f.stress_aura.active = false
	if f.drunk_aura != null:
		f.drunk_aura.active = false
	if f._domain_frames != null:
		f.transform_time = 5.0
		if f.profe_aura != null:
			f.profe_aura.active = true
		if f.carito_aura != null:
			f.carito_aura.neko_mode = true
			f.carito_aura.active = true
		if f.ronald_aura != null:
			f.ronald_aura.active = true
		if f.fabian_aura != null:
			f.fabian_aura.mugetsu_mode = true
			f.fabian_aura.active = true
		if f.santiago_aura != null:
			f.santiago_aura.titan_mode = true
			f.santiago_aura.active = true
		if f.borrego_aura != null:
			f.borrego_aura.angel_mode = true
			f.borrego_aura.active = true
		if f.wilson_aura != null:
			f.wilson_aura.summit_mode = true
			f.wilson_aura.active = true
		if f.fury_aura != null:
			f.fury_aura.domain_mode = true
			f.fury_aura.active = true
		if f.saiyan_aura != null:
			f.saiyan_aura.domain_mode = true
			f.saiyan_aura.active = true
		if f.stress_aura != null:
			f.stress_aura.demon_mode = true
			f.stress_aura.active = true
		if f.drunk_aura != null:
			f.drunk_aura.domain_mode = true
			f.drunk_aura.active = true
		if f.eloquence_aura != null:
			f.eloquence_aura.domain_mode = true
			f.eloquence_aura.active = true
	else:
		if f.eloquence_aura != null:
			f.eloquence_aura.domain_mode = false
		if f.drunk_aura != null:
			f.drunk_aura.domain_mode = false
		if f.profe_aura != null:
			f.profe_aura.active = false
		if f.carito_aura != null:
			f.carito_aura.neko_mode = false
			f.carito_aura.active = false
		if f.ronald_aura != null:
			f.ronald_aura.active = false
		if f.fabian_aura != null:
			f.fabian_aura.mugetsu_mode = false
			f.fabian_aura.active = false
		if f.santiago_aura != null:
			f.santiago_aura.titan_mode = false
			f.santiago_aura.active = false
		if f.borrego_aura != null:
			f.borrego_aura.angel_mode = false
			f.borrego_aura.active = false
		if f.wilson_aura != null:
			f.wilson_aura.summit_mode = false
			f.wilson_aura.active = false
		if f.rig != null and f._base_frames != null:
			f.rig.sprite_frames = f._base_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
	f.domain_changed.emit(f, false)


static func run_domain_combo(f: Node2D) -> void:
	f.state = f.S.SCRIPTED
	f.opp.state = f.S.HITSTUN
	f.opp.vel = Vector2.ZERO
	if not bool(f.opp.is_cpu):
		f.opp.spark.emit(f.opp.position + Vector2(0, -185), "¡BLOQ (-EN)!", Color("70f3ff"))
	var hits: Array = f.data.domain.get("combo", [])
	var anim_seq := ["l1", "l2", "l3", "heavy"]
	var last_blocked := false
	for i in hits.size():
		var h: Dictionary = hits[i]
		f._face_opp()
		f.position.x = clampf(f.opp.position.x - float(f.facing) * 85.0, -float(f.stage_half), float(f.stage_half))
		f.position.y = float(f.ground_y)
		f.atk = f.data.moves.get(anim_seq[i % anim_seq.size()], null)
		f.state = f.S.ATTACK
		if f.rig != null:
			f.rig.frame = 0
		f.pose_text = h.name
		f.pose_timer = 0.3
		var wants_guard: bool = (not bool(f.opp.is_cpu)) and (bool(f.opp._in_block()) or (float(f.opp._in_axis_h()) * float(f.opp.facing) < -0.5) or bool(f.opp._ai_block))
		var guarding: bool = wants_guard and float(f.opp.meter) >= 6.0
		var guard_broken: bool = wants_guard and not guarding
		var raw_dmg: float = float(h.dmg) * float(f.dmg_mult()) * (0.82 if bool(f.is_cpu) else 1.0)
		f.opp.facing = -int(f.facing)
		f.opp.sf = 0.0
		if guarding:
			last_blocked = true
			f.opp.meter = maxf(0.0, float(f.opp.meter) - 6.0)
			f.opp.hp = maxf(0.0, float(f.opp.hp) - raw_dmg * 0.25)
			f.opp.state = f.S.BLOCKSTUN
			f.opp.scripted_anim = "block"
			f.opp.flash = 0.25
			f.opp.vel = Vector2(float(f.facing) * 38.0, 0.0)
			if f.opp.rig != null and f.opp.rig.sprite_frames != null and f.opp.rig.sprite_frames.has_animation("block"):
				f.opp.rig.play("block")
				f.opp.rig.frame = 0
			Sfx.play("block")
		else:
			last_blocked = false
			f.opp.hp = maxf(0.0, float(f.opp.hp) - raw_dmg)
			f.opp.state = f.S.HITSTUN
			f.opp.scripted_anim = "hitstun"
			f.opp.flash = 1.0
			f.opp.vel = Vector2(float(f.facing) * 95.0, -240.0)
			if f.opp.rig != null and f.opp.rig.sprite_frames != null:
				var hit_anim := "hitstun" if f.opp.rig.sprite_frames.has_animation("hitstun") else "block"
				if f.opp.rig.sprite_frames.has_animation(hit_anim):
					f.opp.rig.play(hit_anim)
					f.opp.rig.frame = 0
			f.opp.combo_taken = int(f.opp.combo_taken) + 1
			Sfx.play("hit_heavy")
		if f.data != null and f.data.id == "c1" and i >= 2:
			var pm_dom := Projectile.new()
			var raw_sb: AttackData = f.data.moves.get("sb", f.atk)
			var sb_atk: AttackData = raw_sb.clone_with_guard(4.0) if raw_sb != null else null
			var mode_m: int = i % 3
			if mode_m == 0:
				pm_dom.setup(f, sb_atk, -int(f.facing), 0.0)
				pm_dom.position = Vector2(clampf(f.opp.position.x + float(f.facing) * 230.0, -float(f.stage_half), float(f.stage_half)), float(f.ground_y) - 78.0)
			elif mode_m == 1:
				pm_dom.setup(f, sb_atk, int(f.facing), 28.0)
				pm_dom.position = Vector2(clampf(f.opp.position.x - float(f.facing) * 180.0, -float(f.stage_half), float(f.stage_half)), float(f.ground_y) - 225.0)
			else:
				pm_dom.setup(f, sb_atk, int(f.facing), 0.0)
				pm_dom.position = Vector2(f.position.x + float(f.facing) * 60.0, float(f.ground_y) - 74.0)
			f.get_parent().add_child(pm_dom)
		elif f.data != null and f.data.id == "c3":
			if i == hits.size() - 2:
				f.MotoGirlStrikerClass.spawn(f.get_parent(), Vector2(f.opp.position.x - float(f.facing) * 95.0, float(f.ground_y)), int(f.facing))
			elif i == hits.size() - 1:
				var pm := Projectile.new()
				var ma: AttackData = f.data.moves.get("sb", f.atk)
				pm.setup(f, ma, int(f.facing), 0.0, "moto_wheelie")
				pm.position = Vector2(f.position.x + float(f.facing) * 65.0, float(f.ground_y) - 76.0)
				f.get_parent().add_child(pm)
				CardBurst.spawn(f.get_parent(), f.opp.position + Vector2(0, -110), 22, false, true)
				f.shake.emit(16.0)
		elif f.data != null and f.data.id == "c4" and (i == 2 or i == hits.size() - 1):
			f.EloquenceBurstClass.spawn(f.get_parent(), f.opp.position + Vector2(0, -100), 22, true)
			BinaryBurst.spawn(f.get_parent(), f.opp.position + Vector2(0, -100), 14, Color("ffd166"))
		elif f.data != null and f.data.id == "c5" and i >= 2:
			var pb := Projectile.new()
			var raw_ba: AttackData = f.data.moves.get("sa", f.atk)
			var ba: AttackData = raw_ba.clone_with_guard(4.0) if raw_ba != null else null
			pb.setup(f, ba, int(f.facing), (float(i % 3) - 1.0) * 8.0)
			pb.position = f.position + Vector2(float(f.facing) * 60.0, -110.0)
			f.get_parent().add_child(pb)
		elif f.data != null and f.data.id == "c6" and i >= 2:
			var pbot := Projectile.new()
			var raw_batk: AttackData = f.data.moves.get("sa", f.atk)
			var b_atk: AttackData = raw_batk.clone_with_guard(4.0) if raw_batk != null else null
			pbot.setup(f, b_atk, int(f.facing), randf_range(-10.0, 10.0))
			pbot.position = f.position + Vector2(float(f.facing) * 60.0, -110.0)
			f.get_parent().add_child(pbot)
		elif f.data != null and f.data.id == "c7":
			var is_giant: bool = (f.atk != null and f.atk.key in ["heavy", "sb"]) or i == hits.size() - 1
			if is_giant:
				BinaryBurst.spawn(f.get_parent(), f.opp.position + Vector2(0, -110), 28, Color("fbbf24"))
		if guarding:
			f.spark.emit(f.opp.position + Vector2(0, -135), "BLOQ (-6 EN)", Color("70f3ff"))
			f.shake.emit(3.5)
		elif guard_broken:
			f.spark.emit(f.opp.position + Vector2(0, -135), "¡GUARDIA ROTA!", Color("ff6b6b"))
			f.shake.emit(10.0)
		else:
			f.spark.emit(f.opp.position + Vector2(0, -120), h.name, f.data.accent)
			if f.data != null and f.data.id == "c7" and ((f.atk != null and f.atk.key in ["heavy", "sb"]) or i == hits.size() - 1):
				f.shake.emit(14.0)
			else:
				f.shake.emit(8.0)
		await f.get_tree().create_timer(0.22).timeout
	f.atk = null
	f.opp.scripted_anim = ""
	if last_blocked:
		f.opp.vel = Vector2(float(f.facing) * 140.0, 0.0)
		f.opp.state = f.S.BLOCKSTUN
		f.opp.stun_frames = 10
	else:
		f.opp.vel = Vector2(float(f.facing) * 500.0, -700.0)
		f.opp.state = f.S.HITSTUN
		f.opp.stun_frames = 45
	f.opp.sf = 0.0
	f.state = f.S.IDLE
	f.sf = 0.0
	if float(f.opp.hp) <= 0.0:
		f.opp.die()
