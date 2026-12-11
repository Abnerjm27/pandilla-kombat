extends RefCounted
## Submódulo de Choque de Dominios: activación con combo defendible + escenario dividido adaptativo por lado + guerra de territorio.

const MatchDomainFx := preload("res://core/match/match_domain_fx.gd")
const SIDE_HYSTERESIS_PX := 90.0
const BREAK_HI := 0.92
const BREAK_LO := 0.08

var active: bool = false
var p1_share: float = 0.5
var target_p1_share: float = 0.5
var left_is_p1: bool = true
var prev_hp: Array[float] = [0.0, 0.0]


func setup(mc: Node2D) -> void:
	"""Enlaza la textura del SubViewport al Sprite2D divisor."""
	if mc.clash_sprite != null and mc.clash_viewport != null:
		mc.clash_sprite.texture = mc.clash_viewport.get_texture()
	reset(mc)


func reset(mc: Node2D) -> void:
	"""Restaura el estado del choque y oculta el segundo escenario y la barra del HUD."""
	active = false
	p1_share = 0.5
	target_p1_share = 0.5
	left_is_p1 = true
	prev_hp = [0.0, 0.0]
	if mc.clash_sprite != null:
		mc.clash_sprite.visible = false
	if mc.clash_viewport != null:
		mc.clash_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if mc.hud != null:
		mc.hud.set_domain_clash(false)


func _rebuild_stage(stage_node: Node2D, palette: Dictionary) -> void:
	if stage_node == null:
		return
	for c in stage_node.get_children():
		c.queue_free()
	stage_node.setup(palette)


func _update_side_orientation(mc: Node2D) -> void:
	if not is_instance_valid(mc.f1) or not is_instance_valid(mc.f2):
		return
	var dx: float = float(mc.f2.position.x) - float(mc.f1.position.x)
	if absf(dx) > SIDE_HYSTERESIS_PX:
		left_is_p1 = (dx > 0.0)


func _visual_split_x() -> float:
	return p1_share if left_is_p1 else (1.0 - p1_share)


func _sync_split_visuals(mc: Node2D, title: String = "GUERRA DE TERRITORIO") -> void:
	var vis_split: float = _visual_split_x()
	var inv_val: float = 0.0 if left_is_p1 else 1.0
	if mc.clash_cam != null and mc.cam != null:
		mc.clash_cam.position = mc.cam.position
		mc.clash_cam.zoom = mc.cam.zoom
		mc.clash_cam.offset = mc.cam.offset
	if mc.clash_sprite != null and mc.cam != null:
		mc.clash_sprite.position = mc.cam.position + mc.cam.offset
		var zx := maxf(0.01, mc.cam.zoom.x)
		var zy := maxf(0.01, mc.cam.zoom.y)
		mc.clash_sprite.scale = Vector2(1.0 / zx, 1.0 / zy)
		var mat := mc.clash_sprite.material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("split_x", vis_split)
			mat.set_shader_parameter("invert_sides", inv_val)
	if mc.hud != null and is_instance_valid(mc.f1) and is_instance_valid(mc.f2):
		var p1_dom: String = str(mc.f1.data.domain.get("name", mc.f1.data.display_name)).to_upper()
		var p2_dom: String = str(mc.f2.data.domain.get("name", mc.f2.data.display_name)).to_upper()
		var left_name: String = p1_dom if left_is_p1 else p2_dom
		var right_name: String = p2_dom if left_is_p1 else p1_dom
		var left_col: Color = mc.f1.data.accent if left_is_p1 else mc.f2.data.accent
		var right_col: Color = mc.f2.data.accent if left_is_p1 else mc.f1.data.accent
		mc.hud.set_domain_clash(true, vis_split, left_name, right_name, left_col, right_col, title)


func _set_shader_colors(mc: Node2D) -> void:
	if mc.clash_sprite == null:
		return
	var mat := mc.clash_sprite.material as ShaderMaterial
	if mat != null and is_instance_valid(mc.f1) and is_instance_valid(mc.f2):
		mat.set_shader_parameter("col_p1", mc.f1.data.accent)
		mat.set_shader_parameter("col_p2", mc.f2.data.accent)
		mat.set_shader_parameter("split_x", _visual_split_x())
		mat.set_shader_parameter("invert_sides", 0.0 if left_is_p1 else 1.0)


func run_clash(mc: Node2D, challenger: Fighter) -> void:
	"""Ejecuta transformación del retador, divide el escenario según el lado y corre el combo defendible."""
	if mc._domain_busy or active or challenger == null or not is_instance_valid(challenger.opp):
		return
	var defender: Fighter = challenger.opp
	mc._domain_busy = true
	mc._clear_domain_overlay()
	mc.mode = mc.M.DOMAIN
	mc._set_stage_props_visible(false)
	if mc.touch_controls != null:
		mc.touch_controls.set_interact_available(false)
		mc.touch_controls.set_combat_visible(false)
	mc.get_tree().call_group("projectiles", "queue_free")

	challenger.domain_invuln = true
	defender.domain_invuln = true
	for pf: Fighter in [mc.f1, mc.f2]:
		pf.state = Fighter.S.SCRIPTED
		pf.vel = Vector2.ZERO
		pf.active = false
		pf._ai_block = false
		pf._ai_h = 0.0
		pf.ib.clear()
	defender.scripted_anim = "block"
	defender._face_opp()
	defender._sync_rig()
	challenger.meter = 0.0

	var aborted := await MatchDomainFx.run_transform_intro(mc, challenger)
	if aborted or not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(defender) or defender.hp <= 0.0:
		MatchDomainFx._restore_caster(challenger)
		MatchDomainFx._restore_caster(defender)
		if is_instance_valid(mc):
			mc._domain_busy = false
			if mc.mode == mc.M.DOMAIN:
				mc.mode = mc.M.FIGHT
		return

	# Construir ambos escenarios una sola vez: P1 en DomainStage, P2 en DomainStageP2
	_rebuild_stage(mc.domain_stage, mc.f1.data.domain.palette)
	_rebuild_stage(mc.domain_stage_p2, mc.f2.data.domain.palette)
	mc.stage.visible = false
	mc.domain_stage.visible = true
	if mc.gauntlet != null:
		mc.gauntlet.set_council_visible(false)

	left_is_p1 = (float(mc.f1.position.x) <= float(mc.f2.position.x))
	p1_share = 0.5
	target_p1_share = 0.5
	_set_shader_colors(mc)
	if mc.clash_viewport != null:
		mc.clash_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if mc.clash_sprite != null:
		mc.clash_sprite.visible = true

	Sfx.play("domain_activate")
	mc.shake_amt = 18.0
	if mc.overlay != null:
		mc.overlay.color = Color(1, 1, 1, 0.85)
		var ft := mc.create_tween()
		ft.tween_property(mc.overlay, "color", Color(0, 0, 0, 0.0), 0.35)
	_sync_split_visuals(mc, "¡CHOQUE DE DOMINIOS!")
	mc.hud.banner("¡CHOQUE DE DOMINIOS!", Color("ffd166"), "¡Bloquea con tu energía para defender territorio!", 1.2)

	await mc.get_tree().create_timer(0.85).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or mc._is_domain_aborted(challenger) or not is_instance_valid(defender):
		reset(mc)
		MatchDomainFx._restore_caster(challenger)
		MatchDomainFx._restore_caster(defender)
		if is_instance_valid(mc):
			mc._domain_busy = false
		return

	# El retador ejecuta su combo de dominio real; el defensor tiene energía llena para bloquearlo
	var pre_combo_hp: float = defender.hp
	defender.domain_invuln = false
	if mc.touch_controls != null and not defender.is_cpu:
		mc.touch_controls.set_domain_guard_mode(true)
	await challenger.run_domain_combo()
	if mc.touch_controls != null:
		mc.touch_controls.set_domain_guard_mode(false)

	if not is_instance_valid(mc) or not mc.is_inside_tree() or not is_instance_valid(challenger) or not is_instance_valid(defender):
		reset(mc)
		MatchDomainFx._restore_caster(challenger)
		if is_instance_valid(mc):
			mc._domain_busy = false
		return

	if defender.hp <= 0.0 and defender.state != Fighter.S.KO:
		defender.state = Fighter.S.KO
		defender.knocked_out.emit(defender)
	while is_instance_valid(mc) and mc.is_inside_tree() and (mc._ko_swap_pending or (mc.gauntlet != null and mc.gauntlet._swapping)):
		await mc.get_tree().process_frame
	if not is_instance_valid(mc) or not mc.is_inside_tree() or mc.mode != mc.M.DOMAIN or not is_instance_valid(defender) or defender.state == Fighter.S.KO or mc._is_domain_aborted(challenger):
		reset(mc)
		MatchDomainFx._restore_caster(challenger)
		if is_instance_valid(mc):
			mc._domain_busy = false
			mc._on_domain_changed(challenger, false)
		return

	var combo_dmg := maxf(0.0, pre_combo_hp - defender.hp)
	var combo_shift := clampf(combo_dmg * 0.0008, 0.0, 0.14)
	if challenger == mc.f1:
		target_p1_share = clampf(0.5 + combo_shift, 0.35, 0.65)
	else:
		target_p1_share = clampf(0.5 - combo_shift, 0.35, 0.65)

	MatchDomainFx._restore_caster(challenger)
	MatchDomainFx._restore_caster(defender)
	challenger.start_domain()
	defender.domain_time = maxf(defender.domain_time, 9.0)

	prev_hp = [mc.f1.hp, mc.f2.hp]
	active = true
	mc.f1.active = true
	mc.f2.active = true
	mc.f1.ib.clear()
	mc.f2.ib.clear()
	if defender.state != Fighter.S.KO:
		defender.ghost = false
		defender.state = Fighter.S.IDLE
	mc._domain_busy = false
	mc.mode = mc.M.FIGHT
	if mc.touch_controls != null:
		mc.touch_controls.setup(mc.f1, mc.tag_mode, mc.f2)
		mc.touch_controls.set_combat_visible(true)


func tick(mc: Node2D, delta: float) -> void:
	"""Adapta el escenario al lado de cada peleador y actualiza la Guerra de Territorio."""
	if mc.clash_sprite != null and mc.clash_sprite.visible:
		_update_side_orientation(mc)
		p1_share = lerpf(p1_share, target_p1_share, clampf(delta * 10.0, 0.0, 1.0))
		_sync_split_visuals(mc, "GUERRA DE TERRITORIO")

	if not active or mc.mode != mc.M.FIGHT or not is_instance_valid(mc.f1) or not is_instance_valid(mc.f2):
		return

	var dmg_p1 := maxf(0.0, prev_hp[0] - mc.f1.hp)
	var dmg_p2 := maxf(0.0, prev_hp[1] - mc.f2.hp)
	prev_hp = [mc.f1.hp, mc.f2.hp]

	if dmg_p2 > 0.5:
		target_p1_share = clampf(target_p1_share + clampf(dmg_p2 * 0.0011, 0.012, 0.048), 0.0, 1.0)
		mc.f2.domain_time = maxf(0.05, mc.f2.domain_time - 0.15)
	if dmg_p1 > 0.5:
		target_p1_share = clampf(target_p1_share - clampf(dmg_p1 * 0.0011, 0.012, 0.048), 0.0, 1.0)
		mc.f1.domain_time = maxf(0.05, mc.f1.domain_time - 0.15)

	if target_p1_share >= BREAK_HI:
		_domain_break(mc, mc.f1, mc.f2)
	elif target_p1_share <= BREAK_LO:
		_domain_break(mc, mc.f2, mc.f1)


func on_domain_ended(mc: Node2D, ended_fighter: Fighter) -> bool:
	"""Mantiene el escenario del sobreviviente si termina un dominio durante el choque."""
	if not active:
		return false
	var survivor: Fighter = mc.f2 if ended_fighter == mc.f1 else mc.f1
	reset(mc)
	if is_instance_valid(survivor) and survivor.domain_on and survivor.hp > 0.0:
		_rebuild_stage(mc.domain_stage, survivor.data.domain.palette)
		mc.stage.visible = false
		mc.domain_stage.visible = true
		if mc.overlay != null:
			mc.overlay.color = Color(1, 1, 1, 0.45)
			var t := mc.create_tween()
			t.tween_property(mc.overlay, "color", Color(0, 0, 0, 0.0), 0.25)
		return true
	return false


func _domain_break(mc: Node2D, winner: Fighter, loser: Fighter) -> void:
	"""Colapso de Dominio: rompe el dominio rival, aturde brevemente y extiende el del ganador."""
	reset(mc)
	Sfx.play("domain_activate")
	mc.shake_amt = 24.0
	if mc.overlay != null:
		mc.overlay.color = Color(1, 1, 1, 0.85)
		var t := mc.create_tween()
		t.tween_property(mc.overlay, "color", Color(0, 0, 0, 0.0), 0.35)
	if is_instance_valid(winner):
		_rebuild_stage(mc.domain_stage, winner.data.domain.palette)
		mc.stage.visible = false
		mc.domain_stage.visible = true
		winner.domain_time = maxf(winner.domain_time, 6.0)
		mc.hud.banner("¡COLAPSO DE DOMINIO!", winner.data.accent, "%s conquista el escenario" % winner.data.display_name.to_upper(), 1.3)
	if is_instance_valid(loser):
		if loser.domain_on:
			loser.end_domain()
		if loser.hp > 0.0 and loser.state != Fighter.S.KO:
			loser.state = Fighter.S.HITSTUN
			loser.sf = 0.0
			loser.vel = Vector2(-float(loser.facing) * 340.0, -200.0)
			mc._on_spark(loser.position + Vector2(0, -195), "¡DOMINIO ROTO!", Color("ff4d6d"))
