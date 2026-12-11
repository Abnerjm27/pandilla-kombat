class_name Fighter
extends Node2D
## Luchador: máquina de estados por frames (60 fps físicos), golpes por datos, combos por cancel,
## Expansión de Dominio (buff temporal) y estados "scripted" para cinemáticas.

signal spark(pos: Vector2, text: String, color: Color)
signal shake(amount: float)
signal domain_requested(f: Fighter)
signal domain_changed(f: Fighter, on: bool)
signal knocked_out(f: Fighter)
signal tag_requested(f: Fighter)
signal interact_requested(f: Fighter)

enum S { IDLE, WALK, JUMP, CROUCH, ATTACK, HITSTUN, BLOCKSTUN, KO, SCRIPTED, FINISH_STUN, WIN }

const GRAVITY := 2800.0
const HURT_W := 80.0
const MAX_GUARD := 100.0
const GUARD_REGEN_DELAY := 0.60
const GUARD_REGEN_RATE := 28.0
const FighterSpecials := preload("res://core/fighter/fighter_specials.gd")
const FighterDomain := preload("res://core/fighter/fighter_domain.gd")
const FighterVisuals := preload("res://core/fighter/fighter_visuals.gd")
const STEP_IN_SPEEDS := {
	"l1": 190.0,
	"l2": 230.0,
	"l3": 250.0,
	"heavy": 280.0,
	"sweep": 260.0,
	"guard_break": 220.0,
}

var data: CharacterData
var pid: int = 1
var pre: String = "p1_"
var opp: Fighter
var ib := InputBuffer.new()
var state: int = S.IDLE
var sf: float = 0.0
var vel := Vector2.ZERO
var facing: int = 1
var hp: float = 1000.0
var meter: float = 0.0
var guard: float = MAX_GUARD
var _guard_regen_delay: float = 0.0
var guard_breaks_caused: int = 0
var ground_y: float = 600.0
var stage_half: float = 1100.0
var active: bool = false
var tutorial_freeze: bool = false
var atk: AttackData = null
var hit_done: bool = false
var lunged: bool = false
var stun_frames: int = 0
var combo_taken: int = 0
var hit_stop: int = 0
var flash: float = 0.0
var domain_on: bool = false
var domain_time: float = 0.0
var pose_text: String = ""
var pose_timer: float = 0.0
var scripted_anim: String = ""
var tp_cd: float = 0.0
var tp_evade_win: float = 0.0
var coffee_time: float = 0.0
var curse_16_time: float = 0.0
var fusion_16_active: bool = false
var fusion_16_timer: float = 0.0
var rage_time: float = 0.0
var slow_time: float = 0.0
var glitch_time: float = 0.0
var tag_invuln: float = 0.0
var ghost: bool = false
const TEX_CARD_10S: Texture2D = preload("res://assets/vfx/cards/card_10s.png")
const TEX_CARD_6H: Texture2D = preload("res://assets/vfx/cards/card_6h.png")
const ALT_PALETTE_MOD := Color(0.68, 0.85, 1.42, 1.0)

var alt_palette: bool = false
var is_cpu: bool = false
var _cpu_ai: CpuAI = null
var _ai_h: float = 0.0
var _ai_up: bool = false
var _ai_down: bool = false
var _ai_block: bool = false
var rig: SpriteRig
var goddess_rig: AnimatedSprite2D = null
var active_aura: Node2D = null
var _aura_mode_prop: String = ""
var _aura_buff_timer: String = ""
var _base_frames: SpriteFrames = null
var _domain_frames: SpriteFrames = null
var transform_time: float = 0.0
var domain_invuln: bool = false
const GUARD_BREAK_COOLDOWN := 2.3
var ranged_cd: float = 0.0
var guard_break_cd: float = 0.0
var _parry_window: float = 0.0
var _prev_block_in: bool = false
var _gs_cache: Node = null
var _had_canvas_draw: bool = false


func _get_gs() -> Node:
	if _gs_cache == null and is_inside_tree():
		_gs_cache = get_node_or_null("/root/GameState")
	return _gs_cache


func set_aura_state(is_active: bool, domain_mode_val: Variant = null) -> void:
	## Activa/desactiva `active_aura` y actualiza su propiedad de modo dominio si existe.
	if active_aura == null or not is_instance_valid(active_aura):
		return
	if domain_mode_val != null and not _aura_mode_prop.is_empty():
		active_aura.set(_aura_mode_prop, bool(domain_mode_val))
	active_aura.set("active", is_active)


func is_aura_domain_mode() -> bool:
	## Devuelve true si `active_aura` tiene activada su bandera de transformación/dominio.
	if active_aura == null or not is_instance_valid(active_aura) or _aura_mode_prop.is_empty():
		return false
	return bool(active_aura.get(_aura_mode_prop))


func tick_aura(delta: float = 0.016) -> void:
	## Sincroniza el modo de `active_aura`, la apaga al expirar/KO y la adapta a la pose actual.
	if active_aura == null or not is_instance_valid(active_aura):
		return
	var in_domain := domain_on or transform_time > 0.0
	if not _aura_mode_prop.is_empty():
		active_aura.set(_aura_mode_prop, in_domain)
	if not _aura_buff_timer.is_empty() and bool(active_aura.get("active")):
		if not domain_on and float(get(_aura_buff_timer)) <= 0.0 and transform_time <= 0.0:
			active_aura.set("active", false)
	FighterVisuals.sync_aura_pose(self, delta)


func setup(d: CharacterData, player: int, gy: float, half: float, input_prefix: String = "") -> void:
	data = d
	pid = player
	pre = ("p%d_" % player) if input_prefix.is_empty() else input_prefix
	ib.prefix = pre
	ground_y = gy
	stage_half = half
	if rig != null:
		rig.queue_free()
		rig = null
	rig = SpriteRig.try_create(d.sprite_dir)
	if rig != null:
		add_child(rig)
	FighterVisuals.setup_auras_and_domain(self, d)
	reset_round(0.0, 1)
	meter = 0.0


func set_cpu(enabled: bool, level: int = 2) -> void:
	is_cpu = enabled
	_cpu_ai = CpuAI.new(self, level) if enabled else null
	_ai_h = 0.0
	_ai_up = false
	_ai_down = false
	_ai_block = false


func _in_axis_h() -> float:
	return _ai_h if is_cpu else Input.get_axis(pre + "left", pre + "right")


func _in_up() -> bool:
	return _ai_up if is_cpu else Input.is_action_pressed(pre + "up")


func _in_down() -> bool:
	return _ai_down if is_cpu else Input.is_action_pressed(pre + "down")


func _in_block() -> bool:
	return _ai_block if is_cpu else (Input.is_action_pressed(pre + "block") or _ai_block)


func reset_round(x: float, face: int) -> void:
	position = Vector2(x, ground_y)
	facing = face
	hp = data.max_hp
	guard = MAX_GUARD
	_guard_regen_delay = 0.0
	guard_breaks_caused = 0
	state = S.IDLE
	sf = 0.0
	vel = Vector2.ZERO
	atk = null
	stun_frames = 0
	combo_taken = 0
	hit_stop = 0
	flash = 0.0
	domain_on = false
	domain_time = 0.0
	transform_time = 0.0
	domain_invuln = false
	pose_text = ""
	pose_timer = 0.0
	scripted_anim = ""
	tp_cd = 0.0
	tp_evade_win = 0.0
	ranged_cd = 0.0
	guard_break_cd = 0.0
	coffee_time = 0.0
	curse_16_time = 0.0
	fusion_16_active = false
	fusion_16_timer = 0.0
	rage_time = 0.0
	slow_time = 0.0
	tag_invuln = 0.0
	ghost = false
	_parry_window = 0.0
	_prev_block_in = false
	set_aura_state(false, false)
	if rig != null and _base_frames != null:
		rig.sprite_frames = _base_frames
	visible = true
	rotation = 0.0
	_had_canvas_draw = true
	ib.clear()


func hurtbox() -> Rect2:
	var h := 190.0
	if state == S.CROUCH:
		h = 120.0
	elif state == S.KO:
		h = 60.0
	return Rect2(position.x - HURT_W * 0.5, position.y - h, HURT_W, h)


func hitbox() -> Rect2:
	if atk == null:
		return Rect2()
	var sz := atk.size
	var off := atk.offset
	if data != null and data.id == "c7" and (domain_on or transform_time > 0.0) and atk.key in ["heavy", "sb"]:
		sz = Vector2(240, 150)
		off = Vector2(130, -120)
	var c := position + Vector2(facing * off.x, off.y)
	return Rect2(c - sz * 0.5, sz)


func dmg_mult() -> float:
	var m := data.dmg_mult
	if domain_on:
		m *= float(data.domain.get("dmg_mult", 1.0))
	if coffee_time > 0.0 or rage_time > 0.0 or curse_16_time > 0.0:
		m *= 1.12
	var gs := _get_gs()
	var crit_fury := (gs != null and bool(gs.get("arcade_mode")) and str(gs.get("arcade_active_mod")) == "critical_fury" and hp < data.max_hp * 0.35)
	if crit_fury:
		m *= 1.30
	return minf(m, 1.95 if crit_fury else 1.72)


func spd_mult() -> float:
	var m := float(data.domain.get("speed_mult", 1.0)) if domain_on else 1.0
	if coffee_time > 0.0 or rage_time > 0.0 or curse_16_time > 0.0:
		m *= 1.18
	if slow_time > 0.0:
		m *= 0.6
	var gs := _get_gs()
	if gs != null and bool(gs.get("arcade_mode")) and str(gs.get("arcade_active_mod")) == "turbo":
		m *= 1.20
	return m


func grounded() -> bool:
	return position.y >= ground_y - 0.5


# ---------------------------------------------------------------- bucle principal

func _physics_process(delta: float) -> void:
	if tutorial_freeze:
		_sync_rig()
		return
	flash = maxf(0.0, flash - delta * 4.0)
	glitch_time = maxf(0.0, glitch_time - delta)
	pose_timer = maxf(0.0, pose_timer - delta)
	if active:
		if is_cpu and _cpu_ai != null:
			var ai_out := _cpu_ai.tick(delta)
			_ai_h = float(ai_out.h)
			_ai_up = bool(ai_out.up)
			_ai_down = bool(ai_out.down)
			_ai_block = bool(ai_out.block)
			ib.update_ai(facing, _ai_h, _ai_up, _ai_down)
		else:
			ib.update(facing)
		if hit_stop > 0:
			hit_stop -= 1
		else:
			_tick(delta)
	else:
		if state == S.HITSTUN:
			sf += 60.0 * delta
		_free_physics(delta)
	_sync_rig()
	var needs_draw := FighterVisuals.needs_canvas_draw(self)
	if needs_draw or _had_canvas_draw:
		queue_redraw()
		_had_canvas_draw = needs_draw


func _tick(delta: float) -> void:
	sf += spd_mult()
	tp_cd = maxf(0.0, tp_cd - delta)
	ranged_cd = maxf(0.0, ranged_cd - delta)
	guard_break_cd = maxf(0.0, guard_break_cd - delta)
	var blk_now := _in_block() or (_in_axis_h() * float(facing) < -0.5)
	if blk_now and not _prev_block_in and grounded():
		var gs_node := _get_gs()
		_parry_window = 0.22 if (gs_node != null and bool(gs_node.call("should_show_touch_controls"))) else 0.13
	else:
		_parry_window = maxf(0.0, _parry_window - delta)
	_prev_block_in = blk_now
	_guard_regen_delay = maxf(0.0, _guard_regen_delay - delta)
	if _guard_regen_delay <= 0.0 and state != S.BLOCKSTUN and not _in_block() and guard < MAX_GUARD:
		guard = minf(MAX_GUARD, guard + GUARD_REGEN_RATE * delta)
	tp_evade_win = maxf(0.0, tp_evade_win - delta)
	tag_invuln = maxf(0.0, tag_invuln - delta)
	coffee_time = maxf(0.0, coffee_time - delta)
	curse_16_time = maxf(0.0, curse_16_time - delta)
	if fusion_16_active:
		fusion_16_timer = maxf(0.0, fusion_16_timer - delta)
		if fusion_16_timer <= 0.0:
			fusion_16_active = false
			_fire_getsuga_16()
	rage_time = maxf(0.0, rage_time - delta)
	transform_time = maxf(0.0, transform_time - delta)
	tick_aura(delta)
	if active and not domain_on and transform_time <= 0.0 and state != S.SCRIPTED and rig != null and _base_frames != null and rig.sprite_frames == _domain_frames:
		var prev_anim := rig.animation
		rig.sprite_frames = _base_frames
		if rig.sprite_frames.has_animation(prev_anim):
			rig.play(prev_anim)
		elif rig.sprite_frames.has_animation("idle"):
			rig.play("idle")
	slow_time = maxf(0.0, slow_time - delta)
	if domain_on:
		meter = 100.0
		domain_time -= delta
		if domain_time <= 0.0:
			end_domain()
	if state in [S.KO, S.SCRIPTED, S.FINISH_STUN, S.WIN]:
		_free_physics(delta)
		return
	if active and grounded() and (state in [S.IDLE, S.WALK, S.CROUCH] or (state == S.ATTACK and hit_done)):
		if ib.pressed_within("tag", 6):
			ib.clear()
			tag_requested.emit(self)
			return
	match state:
		S.ATTACK: _st_attack(delta)
		S.HITSTUN: _st_hitstun(delta)
		S.BLOCKSTUN: _st_blockstun(delta)
		_: _st_neutral(delta)
	_integrate(delta)


func _free_physics(delta: float) -> void:
	if not grounded() or vel.y < 0.0:
		vel.y += GRAVITY * delta
	position += vel * delta
	if position.y >= ground_y:
		position.y = ground_y
		vel.y = 0.0
	if grounded():
		vel.x = move_toward(vel.x, 0.0, 1500.0 * delta)
	position.x = clampf(position.x, -stage_half, stage_half)


func _integrate(delta: float) -> void:
	if not grounded() or vel.y < 0.0:
		vel.y += GRAVITY * delta
	position += vel * delta
	position.x = clampf(position.x, -stage_half, stage_half)
	if position.y >= ground_y and vel.y >= 0.0:
		position.y = ground_y
		vel.y = 0.0
		if state == S.JUMP:
			state = S.IDLE
			vel.x = 0.0
		elif state == S.ATTACK and atk != null and atk.key == "air":
			state = S.IDLE
			vel.x = 0.0


# ---------------------------------------------------------------- estados

func _face_opp() -> void:
	if opp != null and absf(opp.position.x - position.x) > 4.0:
		facing = 1 if opp.position.x > position.x else -1


func _st_neutral(delta: float) -> void:
	if grounded():
		_face_opp()
		if ib.pressed_within("domain", 6):
			ib.consume("domain")
			domain_requested.emit(self)
			if state == S.SCRIPTED:
				return
		if ib.pressed_within("interact", 8):
			ib.consume("interact")
			interact_requested.emit(self)
			if state == S.SCRIPTED:
				return
		var down := _in_down()
		if _try_attacks(down):
			return
		if _in_block():
			state = S.CROUCH if down else S.IDLE
			vel.x = move_toward(vel.x, 0.0, 4200.0 * delta)
			return
		if _in_up():
			state = S.JUMP
			sf = 0.0
			vel.y = data.jump_v
			vel.x = _in_axis_h() * data.walk_speed * spd_mult()
			Sfx.play("jump")
			return
		var h := _in_axis_h()
		if down:
			state = S.CROUCH
			vel.x = move_toward(vel.x, 0.0, 3800.0 * delta)
		elif h != 0.0:
			state = S.WALK
			vel.x = move_toward(vel.x, h * data.walk_speed * spd_mult(), 3600.0 * delta)
		else:
			state = S.IDLE
			vel.x = move_toward(vel.x, 0.0, 3400.0 * delta)
	else:
		state = S.JUMP
		var h_air := _in_axis_h()
		if h_air != 0.0:
			vel.x = move_toward(vel.x, h_air * data.walk_speed * spd_mult(), 1400.0 * delta)
		if ib.pressed_within("light", 6):
			ib.consume("light")
			start_attack("air")


func _try_attacks(down: bool) -> bool:
	if ib.pressed_within("special", 10):
		ib.consume("special")
		var h_dir := int(roundf(_in_axis_h())) * facing
		if data.moves.has("tp") and tp_cd <= 0.0 and ib.motion([2, 2], 30):
			if not domain_on:
				meter = maxf(0.0, meter - 8.0)
			teleport()
			return true
		if data.moves.has("sd") and (ib.motion([4, 1, 2], 36) or ib.motion([4, 2], 36) or down):
			if ranged_cd > 0.0:
				return false
			ranged_cd = 1.8
			if not domain_on:
				meter = maxf(0.0, meter - 6.0)
			start_attack("sd")
			return true
		if data.moves.has("sc") and (ib.motion([2, 1, 4], 36) or ib.motion([2, 4], 36) or h_dir < 0):
			if ranged_cd > 0.0:
				return false
			ranged_cd = 1.6
			start_attack("sc")
			return true
		var strong := ib.motion([2, 3, 6], 36) or ib.motion([2, 6], 36) or h_dir > 0
		if ranged_cd > 0.0:
			return false
		if strong:
			ranged_cd = 2.0
			if not domain_on:
				meter = maxf(0.0, meter - 14.0)
			start_attack("sb")
		else:
			ranged_cd = 1.4
			if not domain_on:
				meter = maxf(0.0, meter - 4.0)
			start_attack("sa")
		return true
	if ib.pressed_within("heavy", 10):
		ib.consume("heavy")
		var h_dir := int(roundf(_in_axis_h())) * facing
		if not down and h_dir > 0 and guard_break_cd <= 0.0 and data.moves.has("guard_break"):
			guard_break_cd = GUARD_BREAK_COOLDOWN
			start_attack("guard_break")
			spark.emit(position + Vector2(facing * 35.0, -135.0), "¡ROMPEGUARDIA!", Color("ff7b00"))
			return true
		start_attack("sweep" if down else "heavy")
		return true
	if ib.pressed_within("light", 10):
		ib.consume("light")
		start_attack("l1")
		return true
	return false


func start_attack(key: String) -> void:
	atk = data.moves[key]
	state = S.ATTACK
	sf = 0.0
	hit_done = false
	lunged = false
	if grounded() and STEP_IN_SPEEDS.has(key):
		vel.x = STEP_IN_SPEEDS[key] * facing * spd_mult()
	elif key != "air":
		vel.x = 0.0
	if rig != null:
		var anim_name: String = SpriteRig.MOVE_TO_ANIM.get(key, key)
		if rig.sprite_frames.has_animation(anim_name):
			rig.stop()
			rig.play(anim_name)
			rig.frame = 0
			rig.frame_progress = 0.0
	Sfx.play("whoosh_heavy" if key in ["heavy", "sweep", "sb"] else "whoosh_light")


func _st_attack(delta: float) -> void:
	var f := int(sf)
	if not lunged and f >= atk.startup:
		if atk.proj_speed > 0.0:
			lunged = true
			_fire()
		elif not atk.effect.is_empty():
			FighterSpecials.dispatch_effect(self, atk.effect)
	if not lunged and f >= atk.startup and atk.lunge > 0.0 and grounded():
		vel.x = atk.lunge * facing * spd_mult()
		lunged = true
	if f >= atk.startup + atk.active and grounded():
		vel.x = move_toward(vel.x, 0.0, 3600.0 * delta)
	if not hit_done and atk.proj_speed <= 0.0 and f >= atk.startup and f < atk.startup + atk.active:
		_check_hit()
	if hit_done:
		_try_cancel(f)
	if state == S.ATTACK and f >= atk.total():
		state = S.IDLE if grounded() else S.JUMP
		if grounded():
			vel.x = 0.0


func _try_cancel(f: int) -> void:
	if f <= atk.startup:
		return
	var k := atk.key
	if k == "air" or k == "sb" or k == "sa":
		return
	if ib.pressed_within("special", 14):
		if ranged_cd > 0.0:
			return
		ib.consume("special")
		var h_dir := int(roundf(_in_axis_h())) * facing
		var strong := ib.motion([2, 3, 6], 36) or ib.motion([2, 6], 36) or h_dir > 0
		if strong:
			ranged_cd = 2.0
			if not domain_on:
				meter = maxf(0.0, meter - 14.0)
			start_attack("sb")
		else:
			ranged_cd = 1.4
			if not domain_on:
				meter = maxf(0.0, meter - 4.0)
			start_attack("sa")
	elif k != "heavy" and k != "sweep" and ib.pressed_within("heavy", 14):
		ib.consume("heavy")
		start_attack("heavy")
	elif (k == "l1" or k == "l2") and ib.pressed_within("light", 14):
		ib.consume("light")
		start_attack("l2" if k == "l1" else "l3")


func _check_hit() -> void:
	if opp == null or opp.state in [S.KO, S.FINISH_STUN, S.SCRIPTED]:
		return
	if hitbox().intersects(opp.hurtbox()):
		hit_done = true
		opp.take_hit(self, atk)
		if data != null and data.id == "c1" and atk.key in ["heavy", "sweep"]:
			var cm := CmdMonster.new()
			cm.phase = 0.0
			cm.max_life = 0.55
			cm.position = Vector2(opp.position.x - facing * 85.0, opp.position.y)
			cm.scale.x = float(facing)
			var par := get_parent()
			par.add_child(cm)
			var tw_cm := cm.create_tween()
			tw_cm.tween_property(cm, "position:x", opp.position.x + facing * 18.0, 0.42)
			tw_cm.tween_callback(func() -> void:
				if is_instance_valid(par):
					BinaryBurst.spawn(par, cm.position + Vector2(0, -55), 10, Color("33ff73"))
				if is_instance_valid(cm):
					cm.queue_free())
		elif data != null and data.id == "c7" and (domain_on or transform_time > 0.0) and atk != null and atk.key in ["heavy", "sb"]:
			shake.emit(14.0)
			var par := get_parent()
			if is_instance_valid(par):
				BinaryBurst.spawn(par, opp.position + Vector2(0, -110), 28, Color("fbbf24"))


func _st_hitstun(delta: float) -> void:
	if grounded():
		vel.x = move_toward(vel.x, 0.0, 1800.0 * delta)
	var in_corner := absf(position.x) > stage_half - 200.0
	var want_break := (_in_block() and combo_taken >= 4 and (meter >= 20.0 or in_corner)) or combo_taken >= 8
	if want_break and hp > 0.0:
		_trigger_combo_breaker()
		return
	if int(sf) >= stun_frames and grounded():
		state = S.IDLE
		combo_taken = 0
		vel.x = 0.0


func _trigger_combo_breaker() -> void:
	meter = maxf(0.0, meter - 20.0)
	state = S.IDLE
	combo_taken = 0
	stun_frames = 0
	tag_invuln = 0.45
	vel = Vector2.ZERO
	if opp != null and opp.state != S.KO:
		opp.vel = Vector2(-opp.facing * 640.0, -240.0)
		opp.state = S.HITSTUN
		opp.stun_frames = 14
		opp.sf = 0.0
	spark.emit(Vector2(position.x, position.y - 120.0), "¡BREAKER!", Color("00e5ff"))
	shake.emit(10.0)
	Sfx.play("block")


func _st_blockstun(delta: float) -> void:
	vel.x = move_toward(vel.x, 0.0, 1800.0 * delta)
	if int(sf) >= stun_frames:
		state = S.IDLE
		vel.x = 0.0


func is_blocking() -> bool:
	if not active:
		return false
	if state == S.HITSTUN and combo_taken >= 5 and _in_block():
		return true
	if not grounded() or not (state in [S.IDLE, S.WALK, S.CROUCH, S.BLOCKSTUN]):
		return false
	var back := _in_axis_h() * float(facing) < -0.5
	return back or _in_block()


func _default_guard_damage(key: String) -> float:
	match key:
		"l1", "l2", "l3", "air":
			return 4.0
		"heavy", "sweep":
			return 9.0
		"sa", "sd":
			return 11.0
		"sb":
			return 14.0
		_:
			return 6.0


func take_hit(by: Fighter, a: AttackData, is_ranged: bool = false) -> bool:
	if ghost or state in [S.KO, S.FINISH_STUN, S.SCRIPTED] or tag_invuln > 0.0 or domain_invuln or a == null:
		return false
	var valid_by := (by != null and is_instance_valid(by))
	var dmg := a.damage * (by.dmg_mult() if valid_by else 1.0)
	if domain_on and data != null and data.id == "c6":
		dmg *= 0.85
	var at := Vector2(position.x, position.y - 110.0)
	var is_giant_fist := (valid_by and by.data != null and by.data.id == "c7" and (by.domain_on or by.transform_time > 0.0) and a.key in ["heavy", "sb"])
	var is_unblockable := a.unblockable
	var blocked_now := is_blocking()
	if blocked_now and not is_unblockable and _parry_window > 0.0 and (not valid_by or not by.domain_on):
		_parry_window = 0.0
		state = S.BLOCKSTUN
		stun_frames = 4
		sf = 0.0
		vel = Vector2.ZERO
		meter = minf(100.0, meter + 15.0)
		hit_stop = 8
		if valid_by and by.state != S.KO:
			by.hit_stop = 8
			if not is_ranged and by.grounded():
				by.state = S.HITSTUN
				by.stun_frames = 16
				by.sf = 0.0
				by.vel.x = -by.facing * 180.0
		spark.emit(at, "¡PARRY!", Color("ffd166"))
		Sfx.play("block")
		shake.emit(6.0)
		return false
	var gs_arc := _get_gs()
	var arc_mod := str(gs_arc.get("arcade_active_mod")) if (gs_arc != null and bool(gs_arc.get("arcade_mode"))) else ""
	var meter_mult := 1.5 if arc_mod == "domain_surge" else 1.0
	var connected := false
	if blocked_now and not is_unblockable:
		var g_dmg := a.guard_damage if a.guard_damage > 0.0 else _default_guard_damage(a.key)
		if arc_mod == "glass_guard":
			g_dmg *= 1.50
		guard = maxf(0.0, guard - g_dmg)
		_guard_regen_delay = GUARD_REGEN_DELAY
		if guard <= 0.0:
			connected = true
			guard = MAX_GUARD
			dmg *= 0.35
			state = S.HITSTUN
			stun_frames = 36
			vel = Vector2(-facing * 200.0, 0.0)
			flash = 1.0
			if rig != null and rig.sprite_frames.has_animation("hitstun"):
				rig.stop()
				rig.play("hitstun")
				rig.frame = 0
				rig.frame_progress = 0.0
			Sfx.play("hit_heavy")
			if valid_by:
				by.hit_stop = 10
				by.meter = minf(100.0, by.meter + a.meter * meter_mult)
				by.guard_breaks_caused += 1
			hit_stop = 10
			spark.emit(at, "¡GUARDIA ROTA!", Color("ff6b6b"))
			shake.emit(12.0)
		else:
			dmg *= 0.1
			state = S.BLOCKSTUN
			stun_frames = a.blockstun
			vel.x = -facing * a.knockback * 0.7
			if is_giant_fist:
				shake.emit(14.0)
				if valid_by:
					by.shake.emit(14.0)
			if _in_block() and valid_by and (absf(position.x) > stage_half - 220.0 or absf(by.position.x - position.x) < 130.0):
				by.vel.x = -by.facing * maxf(280.0, a.knockback * 1.2)
				spark.emit(at, "¡EMPUJÓN!", Color("9ad1ff"))
			else:
				spark.emit(at, "BLOQ", Color("9ad1ff"))
			Sfx.play("block")
			if valid_by:
				by.hit_stop = 3
				by.meter = minf(100.0, by.meter + a.meter * 0.3 * meter_mult)
				if by.data != null and by.data.id == "c18" and ((by.domain_on or by.transform_time > 0.0) or a.key in ["heavy", "sweep", "guard_break", "sb"]):
					glitch_time = maxf(glitch_time, 0.14)
			hit_stop = 3
	else:
		connected = true
		if valid_by and by.data != null and by.data.id in ["c16", "c17"] and (by.domain_on or by.transform_time > 0.0) and a.key in ["l3", "heavy", "sweep", "guard_break"]:
			slow_time = maxf(slow_time, 1.5 if by.data.id == "c16" else 1.35)
		elif valid_by and by.data != null and by.data.id == "c18":
			var is_bug_dom: bool = bool(by.domain_on) or float(by.transform_time) > 0.0
			var is_bug_heavy: bool = a.key in ["heavy", "sweep", "guard_break", "sb"]
			glitch_time = maxf(glitch_time, 0.42 if (is_bug_dom or is_bug_heavy) else 0.22)
			if is_bug_dom or is_bug_heavy:
				by.glitch_time = maxf(float(by.glitch_time), 0.16)
			if is_bug_dom and a.key in ["heavy", "sweep", "guard_break"]:
				meter = maxf(0.0, meter - 6.0)
				by.spark.emit(at + Vector2(0, -35), "-6% BARRA", Color("22c55e"))
			var par_bug := get_parent()
			if is_instance_valid(par_bug):
				BinaryBurst.spawn_glitch(par_bug, at, 14 if is_bug_dom else 9, Color("0ea5e9") if is_bug_dom else Color("e879f9"))
		elif valid_by and by.data != null and by.data.id == "c19" and (by.domain_on or by.transform_time > 0.0) and a.key in ["heavy", "sweep", "guard_break"]:
			meter = maxf(0.0, meter - 6.0)
			slow_time = maxf(slow_time, 0.85)
			by.spark.emit(at + Vector2(0, -35), "-6% · TIEMPO", Color("f59e0b"))
		dmg *= maxf(0.28, 1.0 - 0.10 * combo_taken)
		combo_taken += 1
		state = S.HITSTUN
		stun_frames = maxi(a.hitstun, 34) if (blocked_now and is_unblockable) else a.hitstun
		vel = Vector2(-facing * a.knockback, -a.launch)
		flash = 1.0
		if rig != null and rig.sprite_frames.has_animation("hitstun"):
			rig.stop()
			rig.play("hitstun")
			rig.frame = 0
			rig.frame_progress = 0.0
		Sfx.play("hit_heavy" if (a.launch > 0.0 or a.damage >= 70.0 or is_giant_fist or is_unblockable) else "hit_light")
		var stop := 12 if is_giant_fist else (10 if (blocked_now and is_unblockable) else (8 if a.launch > 0.0 else 5))
		if valid_by:
			by.hit_stop = stop
			if not by.domain_on:
				by.meter = minf(100.0, by.meter + a.meter * meter_mult)
		hit_stop = stop
		if not domain_on:
			meter = minf(100.0, meter + dmg * 0.12 * meter_mult)
		if blocked_now and is_unblockable:
			guard = maxf(0.0, guard - 35.0)
			_guard_regen_delay = GUARD_REGEN_DELAY
			if valid_by:
				by.guard_breaks_caused += 1
			spark.emit(at, "¡GUARDIA ROTA!", Color("ff7b00"))
			shake.emit(10.0)
		else:
			var by_accent := by.data.accent if (valid_by and by.data != null) else Color("ffd166")
			spark.emit(at, "¡IMPACTO!" if is_giant_fist and combo_taken <= 1 else ("%d" % combo_taken if combo_taken > 1 else "POW"), by_accent)
			if is_giant_fist:
				shake.emit(14.0)
				if valid_by:
					by.shake.emit(14.0)
				var par := get_parent()
				if is_instance_valid(par):
					BinaryBurst.spawn(par, at, 28, Color("fbbf24"))
			else:
				shake.emit(4.0 if a.launch <= 0.0 else 9.0)
	sf = 0.0
	hp = maxf(0.0, hp - dmg)
	if hp <= 0.0:
		die()
	return connected


func die() -> void:
	state = S.KO
	sf = 0.0
	vel = Vector2(-facing * 350.0, -550.0)
	end_domain()
	Sfx.play("ko")
	knocked_out.emit(self)


# ---------------------------------------------------------------- Expansión de Dominio

func _fire() -> void:
	FighterSpecials.fire(self)


func trigger_special_effect(effect: String) -> bool:
	return FighterSpecials.dispatch_effect(self, effect)


func _fire_getsuga_16() -> void:
	FighterSpecials.fire_getsuga_16(self)


func teleport() -> void:
	await FighterSpecials.teleport(self)


func start_domain() -> void:
	FighterDomain.start_domain(self)


func end_domain() -> void:
	FighterDomain.end_domain(self)


func run_domain_combo() -> void:
	await FighterDomain.run_domain_combo(self)


func _sync_rig() -> void:
	FighterVisuals.sync_rig(self)


func _setup_goddess_rig() -> void:
	FighterVisuals.setup_goddess_rig(self)


func _sync_goddess_rig(blocking_now: bool) -> void:
	FighterVisuals.sync_goddess_rig(self, blocking_now)


func _draw() -> void:
	FighterVisuals.draw_fighter(self)


func start_tag_attack() -> void:
	var key := "l2" if data.moves.has("l2") else "l1"
	if data.moves.has(key):
		start_attack(key)
		vel.x = facing * 520.0
		lunged = true
	tag_invuln = 0.32


func play_prop_throw(dir: int) -> void:
	facing = dir if dir != 0 else facing
	state = S.SCRIPTED
	vel.x = 0.0
	if rig != null and rig.sprite_frames != null:
		if rig.sprite_frames.has_animation("throw"):
			scripted_anim = "throw"
		elif rig.sprite_frames.has_animation("cast_sudo"):
			scripted_anim = "cast_sudo"
		else:
			scripted_anim = "heavy"
		rig.frame = 0
		rig.play(scripted_anim)
	var t := get_tree().create_timer(0.40)
	t.timeout.connect(func() -> void:
		if is_instance_valid(self) and state == S.SCRIPTED and hp > 0.0:
			scripted_anim = ""
			state = S.IDLE)
