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
const MotoGirlStrikerClass = preload("res://core/combat/moto_girl_striker.gd")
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
var tag_invuln: float = 0.0
var ghost: bool = false
const BinarySaiyanAuraClass = preload("res://core/combat/binary_saiyan_aura.gd")
const CardGamblerAuraClass = preload("res://core/combat/card_gambler_aura.gd")
const FuryDealerAuraClass = preload("res://core/combat/fury_dealer_aura.gd")
const EloquenceAuraClass = preload("res://core/combat/eloquence_aura.gd")
const EloquenceBurstClass = preload("res://core/combat/eloquence_burst.gd")
const TEX_CARD_10S: Texture2D = preload("res://assets/vfx/cards/card_10s.png")
const TEX_CARD_6H: Texture2D = preload("res://assets/vfx/cards/card_6h.png")
const StressPurpleAuraClass = preload("res://core/combat/stress_purple_aura.gd")
const BlackoutTeleportClass = preload("res://core/combat/blackout_teleport.gd")
const RedCardTrapClass = preload("res://core/combat/red_card_trap.gd")
const CardTrapClass = preload("res://core/combat/card_trap.gd")
const AmorTrapClass = preload("res://core/combat/amor_trap.gd")
const DrunkHeartbreakAuraClass = preload("res://core/combat/drunk_heartbreak_aura.gd")
const VistoTrapClass = preload("res://core/combat/visto_trap.gd")
const ProfeBossAuraClass = preload("res://core/combat/profe_boss_aura.gd")
const QuizTrapClass = preload("res://core/combat/quiz_trap.gd")
const CaritoAuraClass = preload("res://core/combat/carito_aura.gd")
const MichiTrapClass = preload("res://core/combat/michi_trap.gd")
const RonaldAuraClass = preload("res://core/combat/ronald_aura.gd")
const DanceTrapClass = preload("res://core/combat/dance_trap.gd")
const FabianAuraClass = preload("res://core/combat/fabian_aura.gd")
const VarTrapClass = preload("res://core/combat/var_trap.gd")
const SantiagoAuraClass = preload("res://core/combat/santiago_aura.gd")
const GymTrapClass = preload("res://core/combat/gym_trap.gd")
const BorregoAuraClass = preload("res://core/combat/borrego_aura.gd")
const HaloTrapClass = preload("res://core/combat/halo_trap.gd")
const WilsonAuraClass = preload("res://core/combat/wilson_aura.gd")
const TrailTrapClass = preload("res://core/combat/trail_trap.gd")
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
var saiyan_aura: Node2D = null
var card_aura: Node2D = null
var fury_aura: Node2D = null
var eloquence_aura: Node2D = null
var stress_aura: Node2D = null
var drunk_aura: Node2D = null
var profe_aura: Node2D = null
var carito_aura: Node2D = null
var ronald_aura: Node2D = null
var fabian_aura: Node2D = null
var santiago_aura: Node2D = null
var borrego_aura: Node2D = null
var wilson_aura: Node2D = null
var _base_frames: SpriteFrames = null
var _domain_frames: SpriteFrames = null
var transform_time: float = 0.0
var domain_invuln: bool = false
var ranged_cd: float = 0.0
var _parry_window: float = 0.0
var _prev_block_in: bool = false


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
	if saiyan_aura != null:
		saiyan_aura.queue_free()
		saiyan_aura = null
	if card_aura != null:
		card_aura.queue_free()
		card_aura = null
	if fury_aura != null:
		fury_aura.queue_free()
		fury_aura = null
	if eloquence_aura != null:
		eloquence_aura.queue_free()
		eloquence_aura = null
	if saiyan_aura != null:
		saiyan_aura.domain_mode = (domain_on or transform_time > 0.0)
		if saiyan_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
			saiyan_aura.active = false
	if stress_aura != null:
		stress_aura.queue_free()
		stress_aura = null
	if drunk_aura != null:
		drunk_aura.queue_free()
		drunk_aura = null
	if profe_aura != null:
		profe_aura.queue_free()
		profe_aura = null
	if carito_aura != null:
		carito_aura.queue_free()
		carito_aura = null
	if ronald_aura != null:
		ronald_aura.queue_free()
		ronald_aura = null
	if fabian_aura != null:
		fabian_aura.queue_free()
		fabian_aura = null
	if santiago_aura != null:
		santiago_aura.queue_free()
		santiago_aura = null
	if borrego_aura != null:
		borrego_aura.queue_free()
		borrego_aura = null
	if wilson_aura != null:
		wilson_aura.queue_free()
		wilson_aura = null
	_base_frames = rig.sprite_frames if rig != null else null
	_domain_frames = null
	if d.id == "c1":
		saiyan_aura = BinarySaiyanAuraClass.new()
		saiyan_aura.z_index = -1
		add_child(saiyan_aura)
		var adom_rig := SpriteRig.try_create("abner_domain")
		if adom_rig != null:
			_domain_frames = adom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			adom_rig.queue_free()
	elif d.id == "c2":
		card_aura = CardGamblerAuraClass.new()
		card_aura.z_index = -1
		add_child(card_aura)
		var jdom_rig := SpriteRig.try_create("juls_domain")
		if jdom_rig != null:
			_domain_frames = jdom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			jdom_rig.queue_free()
	elif d.id == "c3":
		fury_aura = FuryDealerAuraClass.new()
		fury_aura.z_index = -1
		add_child(fury_aura)
		var ddom_rig := SpriteRig.try_create("david_domain")
		if ddom_rig != null:
			_domain_frames = ddom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			ddom_rig.queue_free()
	elif d.id == "c4":
		eloquence_aura = EloquenceAuraClass.new()
		eloquence_aura.z_index = -1
		add_child(eloquence_aura)
		var mdom_rig := SpriteRig.try_create("miguel_domain")
		if mdom_rig != null:
			_domain_frames = mdom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			mdom_rig.queue_free()
		_setup_goddess_rig()
	elif d.id == "c5":
		stress_aura = StressPurpleAuraClass.new()
		stress_aura.z_index = -1
		add_child(stress_aura)
		var ndom_rig := SpriteRig.try_create("negro_domain")
		if ndom_rig != null:
			_domain_frames = ndom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			ndom_rig.queue_free()
	elif d.id == "c6":
		drunk_aura = DrunkHeartbreakAuraClass.new()
		drunk_aura.z_index = -1
		add_child(drunk_aura)
		var c6dom_rig := SpriteRig.try_create("cetina_domain")
		if c6dom_rig != null:
			_domain_frames = c6dom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			c6dom_rig.queue_free()
	elif d.id == "c7":
		profe_aura = ProfeBossAuraClass.new()
		profe_aura.z_index = -1
		add_child(profe_aura)
		var dom_rig := SpriteRig.try_create("profe_domain")
		if dom_rig != null:
			_domain_frames = dom_rig.sprite_frames
			dom_rig.queue_free()
	elif d.id == "c8":
		carito_aura = CaritoAuraClass.new()
		carito_aura.z_index = -1
		add_child(carito_aura)
		var cdom_rig := SpriteRig.try_create("carito_domain")
		if cdom_rig != null:
			_domain_frames = cdom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			cdom_rig.queue_free()
	elif d.id == "c9":
		ronald_aura = RonaldAuraClass.new()
		ronald_aura.z_index = -1
		add_child(ronald_aura)
		var rdom_rig := SpriteRig.try_create("ronald_domain")
		if rdom_rig != null:
			_domain_frames = rdom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			rdom_rig.queue_free()
	elif d.id == "c10":
		fabian_aura = FabianAuraClass.new()
		fabian_aura.z_index = -1
		add_child(fabian_aura)
		var fdom_rig := SpriteRig.try_create("fabian_domain")
		if fdom_rig != null:
			_domain_frames = fdom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			fdom_rig.queue_free()
	elif d.id == "c11":
		santiago_aura = SantiagoAuraClass.new()
		santiago_aura.z_index = -1
		add_child(santiago_aura)
		var sdom_rig := SpriteRig.try_create("santiago_domain")
		if sdom_rig != null:
			_domain_frames = sdom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			sdom_rig.queue_free()
	elif d.id == "c12":
		borrego_aura = BorregoAuraClass.new()
		borrego_aura.z_index = -1
		add_child(borrego_aura)
		var bdom_rig := SpriteRig.try_create("borrego_domain")
		if bdom_rig != null:
			_domain_frames = bdom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			bdom_rig.queue_free()
	elif d.id == "c13":
		wilson_aura = WilsonAuraClass.new()
		wilson_aura.z_index = -1
		add_child(wilson_aura)
		var wdom_rig := SpriteRig.try_create("wilson_domain")
		if wdom_rig != null:
			_domain_frames = wdom_rig.sprite_frames
			if _base_frames != null:
				for anim_name in _base_frames.get_animation_names():
					if not _domain_frames.has_animation(anim_name):
						_domain_frames.add_animation(anim_name)
						_domain_frames.set_animation_speed(anim_name, _base_frames.get_animation_speed(anim_name))
						_domain_frames.set_animation_loop(anim_name, _base_frames.get_animation_loop(anim_name))
						for fi in _base_frames.get_frame_count(anim_name):
							_domain_frames.add_frame(anim_name, _base_frames.get_frame_texture(anim_name, fi))
			wdom_rig.queue_free()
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
	state = S.IDLE
	sf = 0.0
	vel = Vector2.ZERO
	atk = null
	combo_taken = 0
	hit_stop = 0
	flash = 0.0
	domain_on = false
	transform_time = 0.0
	domain_invuln = false
	ranged_cd = 0.0
	tp_evade_win = 0.0
	_parry_window = 0.0
	_prev_block_in = false
	if saiyan_aura != null:
		saiyan_aura.active = false
	if card_aura != null:
		card_aura.active = false
	if fury_aura != null:
		fury_aura.active = false
	if eloquence_aura != null:
		eloquence_aura.active = false
	if saiyan_aura != null:
		saiyan_aura.domain_mode = (domain_on or transform_time > 0.0)
		if saiyan_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
			saiyan_aura.active = false
	if stress_aura != null:
		stress_aura.active = false
	if drunk_aura != null:
		drunk_aura.active = false
	if profe_aura != null:
		profe_aura.active = false
	if rig != null and _base_frames != null:
		rig.sprite_frames = _base_frames
	visible = true
	rotation = 0.0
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
		sz = Vector2(420, 240)
		off = Vector2(210, -140)
	var c := position + Vector2(facing * off.x, off.y)
	return Rect2(c - sz * 0.5, sz)


func dmg_mult() -> float:
	var m := data.dmg_mult
	if domain_on:
		m *= float(data.domain.get("dmg_mult", 1.0))
	if curse_16_time > 0.0:
		m *= 1.40
	if rage_time > 0.0:
		m *= 1.35 if (data != null and data.id in ["c3", "c5", "c6"]) else 1.30
	var gs := get_node_or_null("/root/GameState")
	var crit_fury := (gs != null and bool(gs.get("arcade_mode")) and str(gs.get("arcade_active_mod")) == "critical_fury" and hp < data.max_hp * 0.35)
	if crit_fury:
		m *= 1.30
	return minf(m, 1.85 if crit_fury else 1.60)


func spd_mult() -> float:
	var m := float(data.domain.get("speed_mult", 1.0)) if domain_on else 1.0
	if coffee_time > 0.0 or rage_time > 0.0:
		m *= 1.25
	if slow_time > 0.0:
		m *= 0.6
	var gs := get_node_or_null("/root/GameState")
	if gs != null and bool(gs.get("arcade_mode")) and str(gs.get("arcade_active_mod")) == "turbo":
		m *= 1.20
	return m


func grounded() -> bool:
	return position.y >= ground_y - 0.5


# ---------------------------------------------------------------- bucle principal

func _physics_process(delta: float) -> void:
	flash = maxf(0.0, flash - delta * 4.0)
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
	queue_redraw()


func _tick(delta: float) -> void:
	sf += spd_mult()
	tp_cd = maxf(0.0, tp_cd - delta)
	ranged_cd = maxf(0.0, ranged_cd - delta)
	var blk_now := _in_block() or (_in_axis_h() * float(facing) < -0.5)
	if blk_now and not _prev_block_in and grounded():
		var gs_node := get_node_or_null("/root/GameState")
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
	if saiyan_aura != null:
		saiyan_aura.domain_mode = (domain_on or transform_time > 0.0)
		if saiyan_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
			saiyan_aura.active = false
	if stress_aura != null:
		stress_aura.demon_mode = (domain_on or transform_time > 0.0)
		if stress_aura.active and not domain_on and rage_time <= 0.0 and transform_time <= 0.0:
			stress_aura.active = false
	if fury_aura != null:
		fury_aura.domain_mode = (domain_on or transform_time > 0.0)
		if fury_aura.active and not domain_on and rage_time <= 0.0 and transform_time <= 0.0:
			fury_aura.active = false
	if eloquence_aura != null:
		eloquence_aura.domain_mode = (domain_on or transform_time > 0.0)
		if eloquence_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
			eloquence_aura.active = false
	if drunk_aura != null:
		drunk_aura.domain_mode = (domain_on or transform_time > 0.0)
		if drunk_aura.active and not domain_on and rage_time <= 0.0 and transform_time <= 0.0:
			drunk_aura.active = false
	if profe_aura != null and profe_aura.active and not domain_on and rage_time <= 0.0 and transform_time <= 0.0:
		profe_aura.active = false
	if carito_aura != null:
		carito_aura.neko_mode = (domain_on or transform_time > 0.0)
		if carito_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
			carito_aura.active = false
	if ronald_aura != null and ronald_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
		ronald_aura.active = false
	if fabian_aura != null:
		fabian_aura.mugetsu_mode = (domain_on or transform_time > 0.0)
		if fabian_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
			fabian_aura.active = false
	if santiago_aura != null:
		santiago_aura.titan_mode = (domain_on or transform_time > 0.0)
		if santiago_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
			santiago_aura.active = false
	if borrego_aura != null:
		borrego_aura.angel_mode = (domain_on or transform_time > 0.0)
		if borrego_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
			borrego_aura.active = false
	if wilson_aura != null:
		wilson_aura.summit_mode = (domain_on or transform_time > 0.0)
		if wilson_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
			wilson_aura.active = false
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
		if ib.pressed_within("interact", 8):
			ib.consume("interact")
			interact_requested.emit(self)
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
		if not down and h_dir > 0 and data.moves.has("guard_break"):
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
		elif atk.effect == "coffee":
			lunged = true
			_drink()
		elif atk.effect == "coldbrew":
			lunged = true
			_pour()
		elif atk.effect == "curse_16":
			lunged = true
			_curse_16()
		elif atk.effect == "card_trap":
			lunged = true
			_card_trap()
		elif atk.effect == "rage_buff":
			lunged = true
			_rage_buff()
		elif atk.effect == "chip_mine":
			lunged = true
			_chip_mine()
		elif atk.effect == "amor_combo":
			_amor_combo()
		elif atk.effect == "eloquence_buff":
			lunged = true
			_eloquence_buff()
		elif atk.effect == "amor_trap":
			lunged = true
			_amor_trap()
		elif atk.effect == "stress_buff":
			lunged = true
			_stress_buff()
		elif atk.effect == "redcard_trap":
			lunged = true
			_redcard_trap()
		elif atk.effect == "phone_recharge":
			lunged = true
			_phone_recharge()
		elif atk.effect == "visto_trap":
			lunged = true
			_visto_trap()
		elif atk.effect == "profe_coffee":
			lunged = true
			_profe_coffee()
		elif atk.effect == "quiz_trap":
			lunged = true
			_quiz_trap()
		elif atk.effect == "coffee_cat":
			lunged = true
			_coffee_cat()
		elif atk.effect == "michi_trap":
			lunged = true
			_michi_trap()
		elif atk.effect == "disco_beat":
			lunged = true
			_disco_beat()
		elif atk.effect == "dance_trap":
			lunged = true
			_dance_trap()
		elif atk.effect == "fabian_zen":
			lunged = true
			_fabian_zen()
		elif atk.effect == "var_trap":
			lunged = true
			_var_trap()
		elif atk.effect == "santiago_preworkout":
			lunged = true
			_santiago_preworkout()
		elif atk.effect == "gym_trap":
			lunged = true
			_gym_trap()
		elif atk.effect == "borrego_siesta":
			lunged = true
			_borrego_siesta()
		elif atk.effect == "halo_trap":
			lunged = true
			_halo_trap()
		elif atk.effect == "wilson_segundo_aire":
			lunged = true
			_wilson_segundo_aire()
		elif atk.effect == "trail_trap":
			lunged = true
			_trail_trap()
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
		ib.consume("special")
		var h_dir := int(roundf(_in_axis_h())) * facing
		var strong := ib.motion([2, 3, 6], 36) or ib.motion([2, 6], 36) or h_dir > 0
		start_attack("sb" if strong else "sa")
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
	_integrate(delta)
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


func take_hit(by: Fighter, a: AttackData) -> void:
	if state in [S.KO, S.FINISH_STUN] or tag_invuln > 0.0 or domain_invuln:
		return
	var dmg := a.damage * by.dmg_mult()
	if domain_on and data != null and data.id == "c6":
		dmg *= 0.65
	var at := Vector2(position.x, position.y - 110.0)
	var is_giant_fist := (by != null and by.data != null and by.data.id == "c7" and (by.domain_on or by.transform_time > 0.0) and a != null and a.key in ["heavy", "sb"])
	var is_unblockable := (a != null and a.unblockable)
	var blocked_now := is_blocking()
	if blocked_now and not is_unblockable and _parry_window > 0.0 and (by == null or not by.domain_on):
		_parry_window = 0.0
		state = S.BLOCKSTUN
		stun_frames = 4
		sf = 0.0
		vel = Vector2.ZERO
		meter = minf(100.0, meter + 15.0)
		hit_stop = 8
		if by != null and by.state != S.KO:
			by.hit_stop = 8
			if by.grounded():
				by.state = S.HITSTUN
				by.stun_frames = 16
				by.sf = 0.0
				by.vel.x = -by.facing * 180.0
		spark.emit(at, "¡PARRY!", Color("ffd166"))
		Sfx.play("block")
		shake.emit(6.0)
		return
	var gs_arc := get_node_or_null("/root/GameState")
	var arc_mod := str(gs_arc.get("arcade_active_mod")) if (gs_arc != null and bool(gs_arc.get("arcade_mode"))) else ""
	var meter_mult := 1.5 if arc_mod == "domain_surge" else 1.0
	if blocked_now and not is_unblockable:
		var g_dmg := a.guard_damage if a.guard_damage > 0.0 else _default_guard_damage(a.key)
		if arc_mod == "glass_guard":
			g_dmg *= 1.50
		guard = maxf(0.0, guard - g_dmg)
		_guard_regen_delay = GUARD_REGEN_DELAY
		if guard <= 0.0:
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
			if by != null:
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
				by.shake.emit(14.0)
			if _in_block() and (absf(position.x) > stage_half - 220.0 or absf(by.position.x - position.x) < 130.0):
				by.vel.x = -by.facing * maxf(280.0, a.knockback * 1.2)
				spark.emit(at, "¡EMPUJÓN!", Color("9ad1ff"))
			else:
				spark.emit(at, "BLOQ", Color("9ad1ff"))
			Sfx.play("block")
			by.hit_stop = 3
			hit_stop = 3
			by.meter = minf(100.0, by.meter + a.meter * 0.3 * meter_mult)
	else:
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
		by.hit_stop = stop
		hit_stop = stop
		if not by.domain_on:
			by.meter = minf(100.0, by.meter + a.meter * meter_mult)
		if not domain_on:
			meter = minf(100.0, meter + dmg * 0.12 * meter_mult)
		if blocked_now and is_unblockable:
			guard = maxf(0.0, guard - 35.0)
			_guard_regen_delay = GUARD_REGEN_DELAY
			if by != null:
				by.guard_breaks_caused += 1
			spark.emit(at, "¡GUARDIA ROTA!", Color("ff7b00"))
			shake.emit(10.0)
		else:
			spark.emit(at, "¡IMPACTO!" if is_giant_fist and combo_taken <= 1 else ("%d" % combo_taken if combo_taken > 1 else "POW"), by.data.accent)
			if is_giant_fist:
				shake.emit(14.0)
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


func die() -> void:
	state = S.KO
	sf = 0.0
	vel = Vector2(-facing * 350.0, -550.0)
	end_domain()
	Sfx.play("ko")
	knocked_out.emit(self)


# ---------------------------------------------------------------- Expansión de Dominio

func _fire() -> void:
	Sfx.play("proj_card" if (data != null and data.id in ["c2", "c3"]) else "proj_code")
	if data != null and data.id == "c2":
		var is_heavy := (atk.key == "sb")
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
			p.setup(self, atk, facing, angles[i], textures[i % textures.size()])
			var y_off := (float(i) - float(angles.size() - 1) * 0.5) * 9.0
			p.position = position + Vector2(facing * (58.0 + float(i % 2) * 14.0), atk.offset.y + y_off)
			get_parent().add_child(p)
		if is_heavy:
			spark.emit(position + Vector2(0, -195), "¡10 + 6 = 16!", Color("e63946"))
		return

	if data != null and data.id == "c3":
		if atk.key == "sb":
			MotoGirlStrikerClass.spawn(get_parent(), Vector2(position.x + facing * 42.0, ground_y), facing)
			var p_moto := Projectile.new()
			p_moto.setup(self, atk, facing, 0.0, "moto_wheelie")
			p_moto.position = Vector2(position.x + facing * 74.0, ground_y - 76.0)
			get_parent().add_child(p_moto)
			if domain_on:
				var p_moto2 := Projectile.new()
				p_moto2.setup(self, atk, facing, -4.0, "moto_wheelie")
				p_moto2.position = Vector2(position.x + facing * 12.0, ground_y - 94.0)
				get_parent().add_child(p_moto2)
				spark.emit(position + Vector2(0, -195), "¡PIQUE TURBO!", Color("ff4500"))
			elif rage_time > 0.0:
				var sa_chip: AttackData = data.moves.get("sa", atk)
				for ang: float in [-6.0, 6.0]:
					var p_flank := Projectile.new()
					p_flank.setup(self, sa_chip, facing, ang, "res://assets/vfx/cards/casino_chip.png")
					p_flank.position = position + Vector2(facing * 56.0, -108.0)
					get_parent().add_child(p_flank)
				spark.emit(position + Vector2(0, -195), "¡PIQUE FURIOSO!", Color("ff6b00"))
			else:
				spark.emit(position + Vector2(0, -195), "¿TIENES MOTO?", Color("ffaa00"))
			return
		var chip_angles: Array[float] = [-3.5, 0.0, 3.5]
		for i in chip_angles.size():
			var p_chip := Projectile.new()
			p_chip.setup(self, atk, facing, chip_angles[i], "res://assets/vfx/cards/casino_chip.png")
			var y_off: float = (float(i) - 1.0) * 14.0
			var x_off: float = 76.0 if i == 1 else 54.0
			p_chip.position = position + Vector2(facing * x_off, atk.offset.y + y_off)
			get_parent().add_child(p_chip)
		return

	if data != null and data.id == "c5":
		if atk.key == "sb":
			for i in 3:
				var pb := Projectile.new()
				pb.setup(self, atk, facing, (float(i) - 1.0) * 9.5)
				pb.position = position + Vector2(facing * 64.0, atk.offset.y + (float(i) - 1.0) * 14.0)
				get_parent().add_child(pb)
			spark.emit(position + Vector2(0, -198), "¡HAT-TRICK DE RABIA!", Color("e879f9"))
			return
		var p_ball := Projectile.new()
		p_ball.setup(self, atk, facing)
		p_ball.position = position + Vector2(facing * 62.0, atk.offset.y)
		get_parent().add_child(p_ball)
		return

	if data != null and data.id == "c6":
		var jitter_max: float = 16.0 if domain_on else 0.0
		if atk.key == "sb":
			var base_angs: Array[float] = [-12.0, 0.0, 12.0]
			for i in base_angs.size():
				var p_bot := Projectile.new()
				var ang: float = base_angs[i] + (randf_range(-jitter_max, jitter_max) if jitter_max > 0.0 else 0.0)
				p_bot.setup(self, atk, facing, ang)
				p_bot.position = position + Vector2(facing * 64.0, atk.offset.y + (float(i) - 1.0) * 14.0)
				get_parent().add_child(p_bot)
			spark.emit(position + Vector2(0, -198), "¡RONDA DE TRAGOS!", Color("f59e0b"))
			return
		var p_b := Projectile.new()
		var ang_single: float = randf_range(-jitter_max, jitter_max) if jitter_max > 0.0 else 0.0
		p_b.setup(self, atk, facing, ang_single)
		p_b.position = position + Vector2(facing * 62.0, atk.offset.y)
		get_parent().add_child(p_b)
		return

	if data != null and data.id == "c7":
		if atk.key == "sb":
			var p_angs: Array[float] = [-10.0, 0.0, 10.0]
			for i in p_angs.size():
				var pp := Projectile.new()
				pp.setup(self, atk, facing, p_angs[i])
				pp.position = position + Vector2(facing * 64.0, atk.offset.y + (float(i) - 1.0) * 14.0)
				get_parent().add_child(pp)
			spark.emit(position + Vector2(0, -198), "¡NOTA 0.0!", Color("fbbf24"))
			return
		var p_err := Projectile.new()
		p_err.setup(self, atk, facing)
		p_err.position = position + Vector2(facing * 62.0, atk.offset.y)
		get_parent().add_child(p_err)
		return

	if data != null and data.id == "c1" and atk.key == "sb":
		# Monstruo 1: embiste desde Abner
		var pm1 := Projectile.new()
		pm1.setup(self, atk, facing, 0.0)
		pm1.position = Vector2(position.x + facing * 66.0, ground_y - 74.0)
		get_parent().add_child(pm1)
		# Monstruo 2: embosca desde el lado opuesto (detrás del rival)
		var opp_x: float = opp.position.x if opp != null else (position.x + facing * 220.0)
		var pm2 := Projectile.new()
		pm2.setup(self, atk, -facing, 0.0)
		pm2.position = Vector2(clampf(opp_x + facing * 250.0, -stage_half, stage_half), ground_y - 82.0)
		get_parent().add_child(pm2)
		# Monstruo 3 (Dominio): salta en picada desde arriba en diagonal
		if domain_on:
			var pm3 := Projectile.new()
			pm3.setup(self, atk, facing, 32.0)
			pm3.position = Vector2(clampf(opp_x - facing * 190.0, -stage_half, stage_half), ground_y - 245.0)
			get_parent().add_child(pm3)
		spark.emit(position + Vector2(0, -195), "¡SUDO FORK BOMB!", Color("33ff73"))
		return

	var p := Projectile.new()
	p.setup(self, atk, facing)
	p.position = position + Vector2(facing * 60.0, atk.offset.y)
	get_parent().add_child(p)


## Cold Brew: derrama un charco frente al rival que lo congela y ralentiza.
func _pour() -> void:
	var p := CoffeePuddle.new()
	p.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 110.0, 260.0) if opp != null else 200.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	p.position = Vector2(x, ground_y)
	get_parent().add_child(p)
	Sfx.play("puddle_splash")
	spark.emit(position + Vector2(0, -200), "COLD BREW", Color("4cc9f0"))


func _drink() -> void:
	coffee_time = 6.0
	hp = minf(data.max_hp, hp + 40.0)
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -200), "ESPRESSO", Color("c8873a"))


## El 16 Maldito (Juls): saca [10♠] y [6♥], se van juntando sobre él y al unirse lanzan el ataque tocho GETSUGA 16.
func _curse_16() -> void:
	curse_16_time = 7.5
	fusion_16_active = true
	fusion_16_timer = 1.6
	meter = minf(100.0, meter + 16.0)
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -200), "¡10♠ y 6♥ CONVERGEN...!", Color("e63946"))
	shake.emit(6.0)


func _fire_getsuga_16() -> void:
	if get_parent() == null or state == S.KO:
		return
	var ga := AttackData.new()
	ga.key = "getsuga_16"
	ga.damage = 165.0
	ga.hitstun = 34
	ga.blockstun = 18
	ga.knockback = 540.0
	ga.launch = 620.0
	ga.proj_speed = 1050.0
	ga.size = Vector2(180, 180)
	ga.offset = Vector2(0, -110)
	ga.proj_text = "16"
	var p := Projectile.new()
	p.setup(self, ga, facing, 0.0)
	p.position = position + Vector2(facing * 80.0, -110.0)
	get_parent().add_child(p)
	CardBurst.spawn(get_parent(), position + Vector2(0, -145), 22, false)
	BinaryBurst.spawn(get_parent(), position + Vector2(0, -145), 16, Color("e63946"))
	Sfx.play("hit_heavy")
	shake.emit(16.0)
	spark.emit(position + Vector2(0, -210), "¡10 + 6 = 16! ¡GETSUGA 16!", Color("ffd166"))


## Trampa de Baraja (Juls): coloca naipes cortantes en el suelo frente al rival.
func _card_trap() -> void:
	var t: Node2D = CardTrapClass.new()
	t.setup(self)
	var x := clampf(position.x + facing * 240.0, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "TRAMPA [10+6=16]", Color("e63946"))


## Furia del Crupier (David): cura, da medidor, activa aura y +35% daño / +25% velocidad por 6.5 s.
func _rage_buff() -> void:
	rage_time = 6.5
	hp = minf(data.max_hp, hp + 40.0)
	meter = minf(100.0, meter + 18.0)
	if fury_aura != null:
		fury_aura.domain_mode = true
		fury_aura.active = true
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -200), "¡HOUSE RULES! (+35% DMG)", Color("ff6b00"))
	shake.emit(6.0)


## Mina de Ficha (David): planta fichas explosivas ardientes frente al rival.
func _chip_mine() -> void:
	var t: Node2D = CardTrapClass.new()
	t.setup(self, true)
	var dist := clampf(absf(opp.position.x - position.x), 110.0, 250.0) if opp != null else 200.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡SPLIT THE POT!", Color("ffaa00"))


## ¡Amor, Míralo! (Miguel): llama a su novia para atacar en conjunto.
func _amor_combo() -> void:
	if domain_on or transform_time > 0.0:
		EloquenceBurst.spawn(get_parent(), position + Vector2(facing * 75.0, -90.0), 22, true)
		spark.emit(position + Vector2(0, -205), "¡JUICIO DIVINO!", Color("ffd166"))
	else:
		var target_x := clampf(position.x + facing * 95.0, -stage_half, stage_half)
		AmorStriker.spawn(get_parent(), Vector2(target_x, ground_y), facing, "combo", false)
		spark.emit(position + Vector2(0, -205), "¡AMOR, MÍRALO!", Color("ffd166"))
	Sfx.play("powerup")


## Poder de Convencimiento (Miguel): cura un poco, da velocidad/daño y carga Dominio.
func _eloquence_buff() -> void:
	rage_time = 6.0
	hp = minf(data.max_hp, hp + 35.0)
	meter = minf(100.0, meter + 18.0)
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -200), "¡CONVENCIDO! (+30% DMG)", Color("ffd166"))


## Emboscada de Pareja (Miguel): deja un punto de charla donde Amor sale por sorpresa.
func _amor_trap() -> void:
	var t: Node2D = AmorTrapClass.new()
	t.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 110.0, 240.0) if opp != null else 200.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡EMBOSCADA DE PAREJA!", Color("ffd166"))


## ¡YA ME ESTRESÉ! (Negro): se pone morado, cura un poco, sube daño/velocidad y carga Dominio.
func _stress_buff() -> void:
	rage_time = 6.5
	hp = minf(data.max_hp, hp + 45.0)
	meter = minf(100.0, meter + 20.0)
	if saiyan_aura != null:
		saiyan_aura.domain_mode = (domain_on or transform_time > 0.0)
		if saiyan_aura.active and not domain_on and coffee_time <= 0.0 and transform_time <= 0.0:
			saiyan_aura.active = false
	if stress_aura != null:
		stress_aura.active = true
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -205), "¡YA ME ESTRESÉ! (+35% DMG)", Color("e879f9"))
	shake.emit(6.0)


## ¡TARJETA ROJA! (Negro): planta cono + tarjeta roja en el suelo; expulsa y frena al rival.
func _redcard_trap() -> void:
	var t: Node2D = RedCardTrapClass.new()
	t.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 110.0, 240.0) if opp != null else 200.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡TARJETA ROJA!", Color("ef4444"))


## Celular y Tusa (Cetina): mira mujeres en el teléfono, recarga bastante energía, cura un poco y sube daño.
func _phone_recharge() -> void:
	rage_time = 6.5
	hp = minf(data.max_hp, hp + 30.0)
	meter = minf(100.0, meter + 16.0)
	if drunk_aura != null:
		drunk_aura.domain_mode = true
		drunk_aura.active = true
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -205), "¡QUÉ LINDAS... POR QUÉ NO ME AMAN! 💔", Color("fb7185"))
	shake.emit(5.0)


## ¡Visto ✓✓ y Charco! (Cetina): trampa de licor + vidrios y notificación de Visto en el suelo.
func _visto_trap() -> void:
	var t: Node2D = VistoTrapClass.new()
	t.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 110.0, 240.0) if opp != null else 200.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡VISTO ✓✓!", Color("38bdf8"))


## Un Sorbo y Sigan (Cristian): toma de su termo negro 🤙, cura HP, da medidor y activa Modo Exigente.
func _profe_coffee() -> void:
	rage_time = 6.0
	hp = minf(data.max_hp, hp + 85.0)
	meter = minf(100.0, meter + 12.0)
	if profe_aura != null:
		profe_aura.active = true
	if carito_aura != null:
		carito_aura.neko_mode = true
		carito_aura.active = true
	if ronald_aura != null:
		ronald_aura.active = true
	if fabian_aura != null:
		fabian_aura.mugetsu_mode = true
		fabian_aura.active = true
	if santiago_aura != null:
		santiago_aura.titan_mode = true
		santiago_aura.active = true
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -205), "¡UN SORBO Y SIGAN! 🤙", Color("fbbf24"))
	shake.emit(5.0)


## ¡Parcial Sorpresa! (Cristian): coloca sello QUIZ en el suelo que detona y ralentiza al rival.
func _quiz_trap() -> void:
	var t: Node2D = QuizTrapClass.new()
	t.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 110.0, 240.0) if opp != null else 200.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡PARCIAL SORPRESA!", Color("fbbf24"))


## Arte Latte Perfecto (Carito): toma su café con arte latte, cura +70 HP y +25% velocidad 6s.
func _coffee_cat() -> void:
	coffee_time = 6.0
	hp = minf(data.max_hp, hp + 70.0)
	if carito_aura != null:
		carito_aura.active = true
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -205), "¡ARTE LATTE PERFECTO!", Color("f3c68f"))


## ¡Michi al Ataque! (Carito): invoca un gatito negro en el suelo que salta y araña al rival.
func _michi_trap() -> void:
	var t: Node2D = MichiTrapClass.new()
	t.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 100.0, 230.0) if opp != null else 190.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡MICHI AL ATAQUE!", Color("ff8fab"))


## Subir el Beat (Ronald): cura +65 HP, +28% velocidad 6s y activa RonaldAura.
func _disco_beat() -> void:
	coffee_time = 6.0
	hp = minf(data.max_hp, hp + 65.0)
	if ronald_aura != null:
		ronald_aura.active = true
	if fabian_aura != null:
		fabian_aura.mugetsu_mode = true
		fabian_aura.active = true
	if santiago_aura != null:
		santiago_aura.titan_mode = true
		santiago_aura.active = true
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -205), "¡SUBIR EL BEAT!", Color("22d3ee"))


## Pista Electrizante (Ronald): coloca baldosa iluminada 80s en el suelo que lanza al rival.
func _dance_trap() -> void:
	var t: Node2D = DanceTrapClass.new()
	t.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 100.0, 230.0) if opp != null else 190.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡PISTA ELECTRIZANTE!", Color("f472b6"))


## Arquitectura Zen (Fabian): cura +65 HP, +28% velocidad 6s y activa FabianAura encima del sprite.
func _fabian_zen() -> void:
	coffee_time = 7.0
	hp = minf(data.max_hp, hp + 80.0)
	if fabian_aura != null:
		fabian_aura.mugetsu_mode = (domain_on or transform_time > 0.0)
		fabian_aura.active = true
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -205), "¡ARQUITECTURA ZEN!", Color("2dd4bf"))


## Arquitectura de Variables (Fabian): coloca sigilo holográfico en el suelo que detona al pisarlo.
func _var_trap() -> void:
	var t: Node2D = VarTrapClass.new()
	t.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 100.0, 230.0) if opp != null else 190.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡ARQUITECTURA DE VARIABLES!", Color("2dd4bf"))


## Pre-Entreno (Santiago): cura +65 HP, +28% velocidad 6s y activa SantiagoAura detrás del sprite.
func _santiago_preworkout() -> void:
	coffee_time = 6.0
	hp = minf(data.max_hp, hp + 65.0)
	if santiago_aura != null:
		santiago_aura.titan_mode = (domain_on or transform_time > 0.0)
		santiago_aura.active = true
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -205), "¡PRE-ENTRENO ACTIVO!", Color("fb923c"))


## Récord Personal (Santiago): coloca grieta sísmica volcánica en el suelo que detona al pisarla.
func _gym_trap() -> void:
	var t: Node2D = GymTrapClass.new()
	t.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 100.0, 230.0) if opp != null else 190.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡RÉCORD PERSONAL!", Color("fb923c"))


## Siesta Estratégica (Borrego): cura +65 HP, +28% velocidad 6s y activa BorregoAura detrás del sprite.
func _borrego_siesta() -> void:
	coffee_time = 6.0
	hp = minf(data.max_hp, hp + 65.0)
	if borrego_aura != null:
		borrego_aura.angel_mode = (domain_on or transform_time > 0.0)
		borrego_aura.active = true
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -205), "¡SIESTA ESTRATÉGICA!", Color("38bdf8"))


## Sello Celestial (Borrego): coloca sigilo dorado en el suelo que detona al pisarlo.
func _halo_trap() -> void:
	var t: Node2D = HaloTrapClass.new()
	t.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 100.0, 230.0) if opp != null else 190.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡SELLO CELESTIAL!", Color("facc15"))


## Segundo Aire (Wilson): hidratación rápida en ruta, cura +65 HP, +28% velocidad 6s y activa WilsonAura.
func _wilson_segundo_aire() -> void:
	coffee_time = 6.0
	hp = minf(data.max_hp, hp + 65.0)
	if wilson_aura != null:
		wilson_aura.summit_mode = (domain_on or transform_time > 0.0)
		wilson_aura.active = true
	Sfx.play("powerup")
	spark.emit(position + Vector2(0, -205), "¡SEGUNDO AIRE!", Color("10b981"))


## ¡Fuera Caretas! (Wilson): coloca baliza esmeralda de senderismo en el piso que detona al pisarla.
func _trail_trap() -> void:
	var t: Node2D = TrailTrapClass.new()
	t.setup(self)
	var dist := clampf(absf(opp.position.x - position.x), 100.0, 230.0) if opp != null else 190.0
	var x := clampf(position.x + facing * dist, -stage_half, stage_half)
	t.position = Vector2(x, ground_y)
	get_parent().add_child(t)
	Sfx.play("trap_set")
	spark.emit(position + Vector2(0, -200), "¡FUERA CARETAS!", Color("10b981"))


## Teletransporte: Abner (0 y 1), Juls (cartas), David (fichas/furia), Miguel (elocuencia), Negro (apagón + reflector).
func teleport() -> void:
	tp_cd = 1.6
	tp_evade_win = 0.42
	ib.clear()
	state = S.SCRIPTED
	ghost = true
	vel = Vector2.ZERO
	Sfx.play("teleport")
	var is_cards := (data != null and data.id == "c2")
	var is_chips := (data != null and data.id == "c3")
	var is_eloquence := (data != null and data.id == "c4")
	var is_blackout := (data != null and data.id == "c5")
	var is_drunk := (data != null and data.id == "c6")
	var green := Color(0.2, 1.0, 0.45)
	var bo: BlackoutTeleport = null
	if is_chips:
		CardBurst.spawn(get_parent(), position + Vector2(0, -90), 22, false, true)
		shake.emit(5.0)
	elif is_cards:
		CardBurst.spawn(get_parent(), position + Vector2(0, -90), 26, false)
	elif is_eloquence:
		EloquenceBurstClass.spawn(get_parent(), position + Vector2(0, -90), 20, false)
		shake.emit(4.0)
	elif is_blackout:
		bo = BlackoutTeleportClass.start(get_parent(), position)
		shake.emit(4.0)
	elif is_drunk:
		BinaryBurst.spawn(get_parent(), position + Vector2(0, -90), 22, Color("f59e0b"))
		spark.emit(position + Vector2(0, -190), "¿DÓNDE ESTOY?", Color("f59e0b"))
	else:
		BinaryBurst.spawn(get_parent(), position + Vector2(0, -90), 30, green)
	await get_tree().create_timer(0.18).timeout
	var dest := opp.position.x - opp.facing * 110.0
	if absf(dest) > stage_half:
		dest = opp.position.x + opp.facing * 110.0
	position.x = clampf(dest, -stage_half, stage_half)
	if is_chips:
		CardBurst.spawn(get_parent(), position + Vector2(0, -90), 26, true, true)
		shake.emit(7.0)
	elif is_cards:
		CardBurst.spawn(get_parent(), position + Vector2(0, -90), 26, true)
	elif is_eloquence:
		EloquenceBurstClass.spawn(get_parent(), position + Vector2(0, -90), 22, true)
		shake.emit(5.0)
	elif is_blackout:
		if bo != null and is_instance_valid(bo):
			bo.switch_to_spotlight(position)
		BinaryBurst.spawn(get_parent(), position + Vector2(0, -90), 18, Color("c084fc"))
		shake.emit(6.0)
	elif is_drunk:
		BinaryBurst.spawn(get_parent(), position + Vector2(0, -90), 24, Color("7c3aed"))
		spark.emit(position + Vector2(0, -190), "¡AQUÍ ERA! *HIP*", Color("fb7185"))
	elif data != null and data.id == "c7":
		BinaryBurst.spawn(get_parent(), position + Vector2(0, -90), 28, Color("fbbf24"))
		spark.emit(position + Vector2(0, -195), "¡REVISIÓN DE CÓDIGO!", Color("fbbf24"))
		shake.emit(6.0)
	else:
		BinaryBurst.spawn(get_parent(), position + Vector2(0, -90), 30, green)
	await get_tree().create_timer(0.14).timeout
	ghost = false
	if state == S.SCRIPTED:
		state = S.IDLE
		_face_opp()
		sf = 0.0


func start_domain() -> void:
	domain_on = true
	domain_time = float(data.domain.get("duration", 10.0))
	meter = 100.0
	if saiyan_aura != null:
		saiyan_aura.domain_mode = true
		saiyan_aura.active = true
	if card_aura != null:
		card_aura.active = true
	if fury_aura != null:
		fury_aura.domain_mode = true
		fury_aura.active = true
	if eloquence_aura != null:
		eloquence_aura.domain_mode = true
		eloquence_aura.active = true
	if stress_aura != null:
		stress_aura.demon_mode = true
		stress_aura.active = true
	if drunk_aura != null:
		drunk_aura.domain_mode = true
		drunk_aura.active = true
	if profe_aura != null:
		profe_aura.active = true
	if carito_aura != null:
		carito_aura.neko_mode = true
		carito_aura.active = true
	if ronald_aura != null:
		ronald_aura.active = true
	if fabian_aura != null:
		fabian_aura.mugetsu_mode = true
		fabian_aura.active = true
	if santiago_aura != null:
		santiago_aura.titan_mode = true
		santiago_aura.active = true
	if borrego_aura != null:
		borrego_aura.angel_mode = true
		borrego_aura.active = true
	if wilson_aura != null:
		wilson_aura.summit_mode = true
		wilson_aura.active = true
	if rig != null and _domain_frames != null:
		rig.sprite_frames = _domain_frames
		if rig.sprite_frames.has_animation("idle"):
			rig.play("idle")
	domain_changed.emit(self, true)


func end_domain() -> void:
	if domain_on:
		domain_on = false
		meter = 0.0
		if saiyan_aura != null:
			saiyan_aura.active = false
		if card_aura != null:
			card_aura.active = false
		if fury_aura != null:
			fury_aura.active = false
		if eloquence_aura != null:
			eloquence_aura.active = false
		if stress_aura != null:
			stress_aura.active = false
		if drunk_aura != null:
			drunk_aura.active = false
		if _domain_frames != null:
			transform_time = 5.0
			if profe_aura != null:
				profe_aura.active = true
			if carito_aura != null:
				carito_aura.neko_mode = true
				carito_aura.active = true
			if ronald_aura != null:
				ronald_aura.active = true
			if fabian_aura != null:
				fabian_aura.mugetsu_mode = true
				fabian_aura.active = true
			if santiago_aura != null:
				santiago_aura.titan_mode = true
				santiago_aura.active = true
			if borrego_aura != null:
				borrego_aura.angel_mode = true
				borrego_aura.active = true
			if wilson_aura != null:
				wilson_aura.summit_mode = true
				wilson_aura.active = true
			if fury_aura != null:
				fury_aura.domain_mode = true
				fury_aura.active = true
			if saiyan_aura != null:
				saiyan_aura.domain_mode = true
				saiyan_aura.active = true
			if stress_aura != null:
				stress_aura.demon_mode = true
				stress_aura.active = true
			if drunk_aura != null:
				drunk_aura.domain_mode = true
				drunk_aura.active = true
			if eloquence_aura != null:
				eloquence_aura.domain_mode = true
				eloquence_aura.active = true
		else:
			if eloquence_aura != null:
				eloquence_aura.domain_mode = false
			if drunk_aura != null:
				drunk_aura.domain_mode = false
			if profe_aura != null:
				profe_aura.active = false
			if carito_aura != null:
				carito_aura.neko_mode = false
				carito_aura.active = false
			if ronald_aura != null:
				ronald_aura.active = false
			if fabian_aura != null:
				fabian_aura.mugetsu_mode = false
				fabian_aura.active = false
			if santiago_aura != null:
				santiago_aura.titan_mode = false
				santiago_aura.active = false
			if borrego_aura != null:
				borrego_aura.angel_mode = false
				borrego_aura.active = false
			if wilson_aura != null:
				wilson_aura.summit_mode = false
				wilson_aura.active = false
			if rig != null and _base_frames != null:
				rig.sprite_frames = _base_frames
				if rig.sprite_frames.has_animation("idle"):
					rig.play("idle")
		domain_changed.emit(self, false)


## Combo inicial de la expansión (el jugador puede bloquear gastando 6 de energía por golpe para reducir daño).
func run_domain_combo() -> void:
	state = S.SCRIPTED
	opp.state = S.HITSTUN
	opp.vel = Vector2.ZERO
	if not opp.is_cpu:
		opp.spark.emit(opp.position + Vector2(0, -185), "¡BLOQ (-EN)!", Color("70f3ff"))
	var hits: Array = data.domain.get("combo", [])
	var anim_seq := ["l1", "l2", "l3", "heavy"]
	var last_blocked := false
	for i in hits.size():
		var h: Dictionary = hits[i]
		_face_opp()
		position.x = clampf(opp.position.x - facing * 85.0, -stage_half, stage_half)
		position.y = ground_y
		atk = data.moves.get(anim_seq[i % anim_seq.size()], null)
		state = S.ATTACK
		if rig != null:
			rig.frame = 0
		pose_text = h.name
		pose_timer = 0.3
		var wants_guard := (not opp.is_cpu) and (opp._in_block() or (opp._in_axis_h() * float(opp.facing) < -0.5) or opp._ai_block)
		var guarding := wants_guard and opp.meter >= 6.0
		var guard_broken := wants_guard and not guarding
		var raw_dmg := float(h.dmg) * dmg_mult() * (0.82 if is_cpu else 1.0)
		opp.facing = -facing
		opp.sf = 0.0
		if guarding:
			last_blocked = true
			opp.meter = maxf(0.0, opp.meter - 6.0)
			opp.hp = maxf(0.0, opp.hp - raw_dmg * 0.25)
			opp.state = S.BLOCKSTUN
			opp.scripted_anim = "block"
			opp.flash = 0.25
			opp.vel = Vector2(facing * 38.0, 0.0)
			if opp.rig != null and opp.rig.sprite_frames != null and opp.rig.sprite_frames.has_animation("block"):
				opp.rig.play("block")
				opp.rig.frame = 0
			Sfx.play("block")
		else:
			last_blocked = false
			opp.hp = maxf(0.0, opp.hp - raw_dmg)
			opp.state = S.HITSTUN
			opp.scripted_anim = "hitstun"
			opp.flash = 1.0
			opp.vel = Vector2(facing * 95.0, -240.0)
			if opp.rig != null and opp.rig.sprite_frames != null:
				var hit_anim := "hitstun" if opp.rig.sprite_frames.has_animation("hitstun") else "block"
				if opp.rig.sprite_frames.has_animation(hit_anim):
					opp.rig.play(hit_anim)
					opp.rig.frame = 0
			opp.combo_taken += 1
			Sfx.play("hit_heavy")
		if data != null and data.id == "c1" and i >= 2:
			var pm_dom := Projectile.new()
			var raw_sb: AttackData = data.moves.get("sb", atk)
			var sb_atk: AttackData = raw_sb.clone_with_guard(4.0) if raw_sb != null else null
			var mode_m: int = i % 3
			if mode_m == 0:
				pm_dom.setup(self, sb_atk, -facing, 0.0)
				pm_dom.position = Vector2(clampf(opp.position.x + facing * 230.0, -stage_half, stage_half), ground_y - 78.0)
			elif mode_m == 1:
				pm_dom.setup(self, sb_atk, facing, 28.0)
				pm_dom.position = Vector2(clampf(opp.position.x - facing * 180.0, -stage_half, stage_half), ground_y - 225.0)
			else:
				pm_dom.setup(self, sb_atk, facing, 0.0)
				pm_dom.position = Vector2(position.x + facing * 60.0, ground_y - 74.0)
			get_parent().add_child(pm_dom)
		elif data != null and data.id == "c3":
			if i == hits.size() - 2:
				MotoGirlStrikerClass.spawn(get_parent(), Vector2(opp.position.x - facing * 95.0, ground_y), facing)
			elif i == hits.size() - 1:
				var pm := Projectile.new()
				var ma: AttackData = data.moves.get("sb", atk)
				pm.setup(self, ma, facing, 0.0, "moto_wheelie")
				pm.position = Vector2(position.x + facing * 65.0, ground_y - 76.0)
				get_parent().add_child(pm)
				CardBurst.spawn(get_parent(), opp.position + Vector2(0, -110), 22, false, true)
				shake.emit(16.0)
		elif data != null and data.id == "c4" and (i == 2 or i == hits.size() - 1):
			EloquenceBurst.spawn(get_parent(), opp.position + Vector2(0, -100), 22, true)
			BinaryBurst.spawn(get_parent(), opp.position + Vector2(0, -100), 14, Color("ffd166"))
		elif data != null and data.id == "c5" and i >= 2:
			var pb := Projectile.new()
			var raw_ba: AttackData = data.moves.get("sa", atk)
			var ba: AttackData = raw_ba.clone_with_guard(4.0) if raw_ba != null else null
			pb.setup(self, ba, facing, (float(i % 3) - 1.0) * 8.0)
			pb.position = position + Vector2(facing * 60.0, -110.0)
			get_parent().add_child(pb)
		elif data != null and data.id == "c6" and i >= 2:
			var pbot := Projectile.new()
			var raw_batk: AttackData = data.moves.get("sa", atk)
			var b_atk: AttackData = raw_batk.clone_with_guard(4.0) if raw_batk != null else null
			pbot.setup(self, b_atk, facing, randf_range(-10.0, 10.0))
			pbot.position = position + Vector2(facing * 60.0, -110.0)
			get_parent().add_child(pbot)
		elif data != null and data.id == "c7":
			var is_giant := (atk != null and atk.key in ["heavy", "sb"]) or i == hits.size() - 1
			if is_giant:
				BinaryBurst.spawn(get_parent(), opp.position + Vector2(0, -110), 28, Color("fbbf24"))
		if guarding:
			spark.emit(opp.position + Vector2(0, -135), "BLOQ (-6 EN)", Color("70f3ff"))
			shake.emit(3.5)
		elif guard_broken:
			spark.emit(opp.position + Vector2(0, -135), "¡GUARDIA ROTA!", Color("ff6b6b"))
			shake.emit(10.0)
		else:
			spark.emit(opp.position + Vector2(0, -120), h.name, data.accent)
			if data != null and data.id == "c7" and ((atk != null and atk.key in ["heavy", "sb"]) or i == hits.size() - 1):
				shake.emit(14.0)
			else:
				shake.emit(8.0)
		await get_tree().create_timer(0.22).timeout
	atk = null
	opp.scripted_anim = ""
	if last_blocked:
		opp.vel = Vector2(facing * 140.0, 0.0)
		opp.state = S.BLOCKSTUN
		opp.stun_frames = 10
	else:
		opp.vel = Vector2(facing * 500.0, -700.0)
		opp.state = S.HITSTUN
		opp.stun_frames = 45
	opp.sf = 0.0
	state = S.IDLE
	sf = 0.0
	if opp.hp <= 0.0:
		opp.die()


# ---------------------------------------------------------------- dibujo (placeholder hasta tener sprites)

func _sync_rig() -> void:
	if rig == null:
		return
	var base_col := ALT_PALETTE_MOD if alt_palette else Color.WHITE
	var col_mod := base_col.lerp(Color(2.2, 2.2, 2.2, 1.0), flash)
	if ghost:
		col_mod = Color(1.0, 0.3, 0.45, 0.55) if (data != null and data.id == "c2") else Color(0.2, 1.0, 0.45, 0.55)
	elif coffee_time > 0.0:
		col_mod = col_mod.lerp(Color("ffd6a0"), 0.35)
	elif curse_16_time > 0.0:
		col_mod = col_mod.lerp(Color("ff4d5e"), 0.4)
	elif (rage_time > 0.0 and not (_domain_frames != null and rig.sprite_frames == _domain_frames)) or (data != null and data.id == "c5" and domain_on and _domain_frames == null):
		if data != null and data.id == "c5":
			col_mod = col_mod.lerp(Color("9333ea"), 0.56)
		else:
			col_mod = col_mod.lerp(Color("ff7700"), 0.42)
	elif slow_time > 0.0:
		col_mod = col_mod.lerp(Color("4cc9f0"), 0.45)
	if state == S.ATTACK and atk != null and atk.unblockable and int(sf) < atk.startup:
		var pulse_gb := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03)
		col_mod = col_mod.lerp(Color(1.65, 0.72, 0.32, 1.0), 0.5 + 0.35 * pulse_gb)
	var has_crouch := rig != null and rig.sprite_frames.has_animation("crouch")
	var has_ko := rig != null and rig.sprite_frames.has_animation("ko")
	var sy := 0.7 if (state == S.CROUCH and not has_crouch) else 1.0
	var rot := -PI * 0.5 * facing if (state == S.KO and not has_ko) else 0.0
	if state == S.HITSTUN:
		rot = -0.10 * facing * clampf(1.0 - sf / 12.0, 0.0, 1.0)
	var blocking_now := _in_block() or (is_blocking() and opp != null and opp.state == S.ATTACK)
	var walk_back := state == S.WALK and signf(vel.x) != float(facing)
	rig.sync(state, atk, facing, col_mod, sy, rot, blocking_now, walk_back, vel, maxf(0.0, ground_y - position.y), scripted_anim)
	_sync_goddess_rig(blocking_now)


func _setup_goddess_rig() -> void:
	if not ResourceLoader.exists("res://assets/vfx/miguel/goddess/idle/idle_00.png"):
		return
	var sf_g := SpriteFrames.new()
	for anim in ["idle", "l1", "l2", "l3", "heavy", "sweep", "block", "cast"]:
		sf_g.add_animation(anim)
		sf_g.set_animation_speed(anim, 11.0 if anim == "idle" else 16.0)
		sf_g.set_animation_loop(anim, anim in ["idle", "block"])
		for i in 8:
			var p := "res://assets/vfx/miguel/goddess/%s/%s_%02d.png" % [anim, anim, i]
			if ResourceLoader.exists(p):
				var tex := load(p) as Texture2D
				if tex != null:
					sf_g.add_frame(anim, tex)
	goddess_rig = AnimatedSprite2D.new()
	goddess_rig.sprite_frames = sf_g
	goddess_rig.centered = true
	goddess_rig.offset = Vector2(0.0, -220.0)
	goddess_rig.z_index = 2
	goddess_rig.visible = false
	add_child(goddess_rig)


func _sync_goddess_rig(blocking_now: bool) -> void:
	if goddess_rig == null:
		return
	var transformed := (rig != null and _domain_frames != null and rig.sprite_frames == _domain_frames)
	var show_g := transformed and not (state in [S.HITSTUN, S.KO, S.FINISH_STUN])
	goddess_rig.visible = show_g
	if not show_g:
		return
	var sc_base := absf(rig.scale.y)
	goddess_rig.scale = Vector2(float(facing) * sc_base, sc_base)
	var bob := sin(float(Time.get_ticks_msec()) * 0.005) * 6.0
	goddess_rig.position = Vector2(float(facing) * 44.0, -68.0 + bob)
	var target_anim := "idle"
	if state == S.ATTACK and atk != null:
		if atk.key in ["l1", "l2", "l3", "heavy", "sweep"]:
			target_anim = atk.key
		elif atk.key == "air":
			target_anim = "l3"
		else:
			target_anim = "cast"
	elif blocking_now or state == S.BLOCKSTUN:
		target_anim = "block"
	if goddess_rig.animation != target_anim and goddess_rig.sprite_frames.has_animation(target_anim):
		goddess_rig.play(target_anim)
	elif not goddess_rig.is_playing() and target_anim == "idle":
		goddess_rig.play("idle")


func _draw() -> void:
	if data == null:
		return
	var base_draw_col := data.color.lerp(Color("4cc9f0"), 0.45) if alt_palette else data.color
	var col := base_draw_col.lerp(Color.WHITE, flash)
	if ghost:
		col = Color(1.0, 0.3, 0.45, 0.45) if data.id == "c2" else Color(0.15, 1.0, 0.4, 0.45)
	elif coffee_time > 0.0:
		col = col.lerp(Color("c8873a"), 0.2)
	elif curse_16_time > 0.0:
		col = col.lerp(Color("e63946"), 0.3)
	elif slow_time > 0.0:
		col = col.lerp(Color("4cc9f0"), 0.45)
	var has_crouch := rig != null and rig.sprite_frames.has_animation("crouch")
	var sy := 0.7 if (state == S.CROUCH and not has_crouch) else 1.0
	var rot := 0.0
	if state == S.KO:
		rot = -PI * 0.5 * facing
	if domain_on and saiyan_aura == null and card_aura == null and fury_aura == null and eloquence_aura == null and fabian_aura == null and santiago_aura == null and borrego_aura == null and wilson_aura == null:
		var pulse := sin(Time.get_ticks_msec() * 0.012) * 8.0
		draw_arc(Vector2(0, -95), 105.0 + pulse, 0.0, TAU, 48, data.accent, 4.0)
	if fusion_16_active and fusion_16_timer > 0.0:
		var prog := 1.0 - clampf(fusion_16_timer / 1.6, 0.0, 1.0)
		var sep := lerpf(125.0, 8.0, prog)
		var cy := -195.0 - prog * 15.0
		draw_line(Vector2(-sep, cy), Vector2(sep, cy), Color("ffd166", 0.55 + prog * 0.45), 3.0 + prog * 4.0)
		draw_circle(Vector2(0, cy), 12.0 + prog * 18.0, Color("e63946", 0.25 + prog * 0.45))
		var cw := 44.0 + prog * 8.0
		var ch := 62.0 + prog * 10.0
		draw_set_transform(Vector2(-sep, cy), -0.18 * (1.0 - prog), Vector2.ONE)
		draw_circle(Vector2.ZERO, cw * 0.65, Color("e63946", 0.22 + prog * 0.25))
		draw_texture_rect(TEX_CARD_10S, Rect2(-cw * 0.5, -ch * 0.5, cw, ch), false)
		draw_set_transform(Vector2(sep, cy), 0.18 * (1.0 - prog), Vector2.ONE)
		draw_circle(Vector2.ZERO, cw * 0.65, Color("ffd166", 0.22 + prog * 0.25))
		draw_texture_rect(TEX_CARD_6H, Rect2(-cw * 0.5, -ch * 0.5, cw, ch), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if curse_16_time > 0.0:
		var t := Time.get_ticks_msec() * 0.0035
		for i in 2:
			var ang := t + float(i) * PI
			var base_pt := Vector2(cos(ang) * 85.0, -110.0 + sin(ang) * 22.0)
			draw_set_transform(base_pt + Vector2(-14, 0), -0.15, Vector2.ONE)
			draw_texture_rect(TEX_CARD_10S, Rect2(-14, -20, 28, 40), false)
			draw_set_transform(base_pt + Vector2(14, 0), 0.15, Vector2.ONE)
			draw_texture_rect(TEX_CARD_6H, Rect2(-14, -20, 28, 40), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if rig == null:
		draw_set_transform(Vector2.ZERO, rot, Vector2(facing, sy))
		draw_rect(Rect2(-25, -80, 20, 80), col.darkened(0.25))
		draw_rect(Rect2(5, -80, 20, 80), col.darkened(0.25))
		draw_rect(Rect2(-32, -150, 64, 75), col)
		draw_rect(Rect2(-32, -85, 64, 10), data.accent)
		draw_circle(Vector2(0, -178), 27.0, Color(0.84, 0.65, 0.50) if data.id == "c4" else col.lightened(0.15))
		if data.id == "c4":
			# Detalles de Miguel: pelo rizado oscuro, gafas de aviador y franja Francia '98
			draw_circle(Vector2(-8, -200), 14.0, Color("141218"))
			draw_circle(Vector2(6, -202), 14.0, Color("141218"))
			draw_circle(Vector2(-16, -190), 11.0, Color("141218"))
			draw_rect(Rect2(-32, -122, 64, 12), Color("ef4444"))
			draw_rect(Rect2(-32, -126, 64, 4), Color.WHITE)
			draw_rect(Rect2(-32, -110, 64, 4), Color.WHITE)
			draw_rect(Rect2(2, -188, 22, 11), Color(0.95, 0.85, 0.45, 0.65))
			draw_rect(Rect2(2, -188, 22, 11), Color("ffd166"), false, 2.0)
		else:
			draw_circle(Vector2(12, -182), 6.0, Color.WHITE)
			draw_circle(Vector2(14, -182), 3.0, Color.BLACK)
		if state == S.ATTACK and atk != null and int(sf) >= atk.startup and int(sf) < atk.startup + atk.active:
			var reach := atk.offset.x + atk.size.x * 0.5
			draw_rect(Rect2(25, atk.offset.y - 14.0, reach - 25.0, 28), data.accent)
		else:
			draw_rect(Rect2(28, -135, 24, 16), col.darkened(0.1))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var font := ThemeDB.fallback_font
	if pose_timer > 0.0:
		draw_string(font, Vector2(-100, -255), pose_text, HORIZONTAL_ALIGNMENT_CENTER, 200, 30, data.accent)
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.debug_boxes:
		draw_rect(Rect2(hurtbox().position - position, hurtbox().size), Color(0, 1, 0, 0.35))
		if state == S.ATTACK and atk != null:
			draw_rect(Rect2(hitbox().position - position, hitbox().size), Color(1, 0, 0, 0.45))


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
		rig.play(scripted_anim)
	var t := get_tree().create_timer(0.36)
	t.timeout.connect(func() -> void:
		if is_instance_valid(self) and state == S.SCRIPTED and hp > 0.0:
			scripted_anim = ""
			state = S.IDLE)
