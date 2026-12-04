extends RefCounted
## Lógica de relevo (Tag Team) y manejo de K.O. extraída de MatchController.


static func on_tag_requested(mc: Node2D, f: Fighter) -> void:
	if not mc.tag_mode or mc.mode != mc.M.FIGHT or mc._ko_swap_pending or mc._assist_busy:
		return
	if mc.gauntlet != null and f.pid == 2:
		return
	var side: int = 0 if f.pid == 1 else 1
	var side_team: Array = mc.teams[side]
	var a_idx: int = mc.active_idx[side]
	if f != side_team[a_idx]:
		return
	execute_tag(mc, side, false)


static func execute_tag(mc: Node2D, side: int, is_ko_forced: bool = false) -> bool:
	if not mc.tag_mode or bool(mc._tag_busy[side]):
		return false
	if not is_ko_forced and (mc.mode != mc.M.FIGHT or float(mc.tag_cd[side]) > 0.0 or mc._assist_busy or mc._ko_swap_pending):
		return false
	var cur_idx: int = mc.active_idx[side]
	var next_idx: int = 1 - cur_idx
	var side_team: Array = mc.teams[side]
	var outgoing: Fighter = side_team[cur_idx]
	var partner: Fighter = side_team[next_idx]
	if partner == null or partner.hp <= 0.0:
		return false
	mc._tag_busy[side] = true
	if outgoing.domain_on:
		outgoing.end_domain()
	mc.reserve_heal_cap[side] = minf(outgoing.data.max_hp, outgoing.hp + outgoing.data.max_hp * 0.25) if outgoing.hp > 0.0 else 0.0
	var out_x: float = outgoing.position.x
	var out_face: int = outgoing.facing
	outgoing.active = false
	outgoing.visible = false
	outgoing.process_mode = Node.PROCESS_MODE_DISABLED

	mc.active_idx[side] = next_idx
	var opp_f: Fighter = mc.f2 if side == 0 else mc.f1
	partner.process_mode = Node.PROCESS_MODE_INHERIT
	partner.visible = true
	partner.active = true
	partner.opp = opp_f
	opp_f.opp = partner
	partner.position = Vector2(clampf(out_x - out_face * 110.0, -mc.STAGE_HALF + 40.0, mc.STAGE_HALF - 40.0), mc.GROUND_Y)
	partner.facing = out_face
	partner.vel = Vector2.ZERO
	partner.hit_stop = 0
	partner.stun_frames = 0
	partner.state = Fighter.S.IDLE
	partner.ib.clear()
	partner._sync_rig()

	if side == 0:
		mc.f1 = partner
	else:
		mc.f2 = partner
	if not outgoing.domain_on:
		partner.meter = maxf(partner.meter, outgoing.meter)
		outgoing.meter = 0.0
	mc.pause_menu.setup(mc.f1, mc.f2, func() -> bool: return mc.mode == mc.M.FIGHT)
	if mc.touch_controls != null:
		mc.touch_controls.set_fighters(mc.f1, mc.f2)
	mc.tag_cd[side] = 3.0
	mc.hud.update_tag_state(side, partner, outgoing, float(mc.tag_cd[side]))
	if not is_ko_forced:
		partner.start_tag_attack()
		var enter_txt: String = "¡RELEVO!"
		if side == 0 and mc.coop_mode:
			enter_txt = "¡ENTRA J1!" if partner.pre == "p1_" else "¡ENTRA J2!"
		mc._on_spark(partner.position + Vector2(0, -195), enter_txt, partner.data.accent)
		Sfx.play("whoosh_heavy")
	else:
		partner.tag_invuln = 0.85
		partner.vel.x = partner.facing * 360.0
		var ko_enter_txt: String = "¡ENTRA EL RELEVO!"
		if side == 0 and mc.coop_mode:
			ko_enter_txt = "¡ENTRA J1!" if partner.pre == "p1_" else "¡ENTRA J2!"
		mc._on_spark(partner.position + Vector2(0, -195), ko_enter_txt, Color("ffd166"))
		Sfx.play("round_start")
	mc._tag_busy[side] = false
	if side == 0 and mc.coop_mode and is_instance_valid(outgoing):
		mc.hud.set_coop_assist(true, mc._assist_cd, mc._assist_left, outgoing.pre)
	return true


static func handle_ko(mc: Node2D, f: Fighter) -> void:
	if mc.mode == mc.M.ROUND_END or mc.mode == mc.M.FINISH or mc.mode == mc.M.OVER or mc._ko_swap_pending:
		return
	if mc.gauntlet != null and bool(mc.gauntlet._swapping):
		return
	if mc.gauntlet != null and f.pid == 2:
		if await mc.gauntlet.handle_boss_ko(mc, f):
			return
		if mc._lan_aborted or not mc.is_inside_tree() or not (mc.mode in [mc.M.FIGHT, mc.M.DOMAIN]):
			return
		mc._freeze_all_fighters()
		mc.wins[0] = 2
		mc.hud.set_wins(mc.wins)
		mc._match_over(mc.f1)
		return
	if mc.tag_mode and (mc.gauntlet == null or f.pid == 1):
		var side: int = 0 if f.pid == 1 else 1
		var side_team: Array = mc.teams[side]
		var partner: Fighter = side_team[1 - int(mc.active_idx[side])]
		if partner != null and is_instance_valid(partner) and partner.hp > 0.0:
			mc._ko_swap_pending = true
			Sfx.play("ko")
			mc.shake_amt = 18.0
			f.active = false
			var other_f: Fighter = f.opp
			var other_alive: bool = is_instance_valid(other_f) and other_f.hp > 0.0 and other_f.state != Fighter.S.KO
			if is_instance_valid(other_f):
				other_f.active = false
			mc.hud.banner("¡1ER K.O.!", Color("ffb703"), "Entra el relevo", 0.9, true)
			await mc.get_tree().create_timer(0.75).timeout
			if mc._lan_aborted or not mc.is_inside_tree() or (mc.mode != mc.M.FIGHT and mc.mode != mc.M.DOMAIN):
				mc._ko_swap_pending = false
				return
			var was_domain: bool = (mc.mode == mc.M.DOMAIN)
			other_alive = is_instance_valid(other_f) and other_f.hp > 0.0 and other_f.state != Fighter.S.KO
			if other_alive and not was_domain:
				other_f.active = true
			mc._ko_swap_pending = false
			execute_tag(mc, side, true)
			var updated_team: Array = mc.teams[side]
			var new_active: Fighter = updated_team[int(mc.active_idx[side])]
			if was_domain and is_instance_valid(new_active):
				new_active.active = false
			if not other_alive and is_instance_valid(other_f):
				mc._on_ko(other_f)
			return
	var winner: Fighter = f.opp
	mc._end_round(winner, f)
