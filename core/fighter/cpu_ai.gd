class_name CpuAI
extends RefCounted
## Inteligencia artificial táctica para combates 1P vs CPU (4 niveles: Fácil, Normal, Difícil, Imposible).

var f: Fighter
var level: int = 2

var _decision_cd: float = 0.0
var _attack_cd: float = 0.0
var _special_cd: float = 0.0
var _block_hold: float = 0.0
var _block_cd: float = 0.0
var _jump_hold: float = 0.0
var _crouch_hold: float = 0.0
var _move_dir: float = 0.0
var _guard_checked_atk: AttackData = null
var _full_meter_time: float = 0.0
var _domain_cd: float = 0.0
var _opp_block_time: float = 0.0
var _gb_cd: float = 0.0
var _interact_cd: float = 0.0


func _init(fighter: Fighter, cpu_level: int = 2) -> void:
	f = fighter
	level = clampi(cpu_level, 1, 4)


func tick(delta: float) -> Dictionary:
	if f == null or f.opp == null:
		return {"h": 0.0, "up": false, "down": false, "block": false}

	var prev_block_hold := _block_hold
	_decision_cd = maxf(0.0, _decision_cd - delta)
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_special_cd = maxf(0.0, _special_cd - delta)
	_block_hold = maxf(0.0, _block_hold - delta)
	_block_cd = maxf(0.0, _block_cd - delta)
	_jump_hold = maxf(0.0, _jump_hold - delta)
	_crouch_hold = maxf(0.0, _crouch_hold - delta)
	_domain_cd = maxf(0.0, _domain_cd - delta)
	_gb_cd = maxf(0.0, _gb_cd - delta)
	_interact_cd = maxf(0.0, _interact_cd - delta)
	if prev_block_hold > 0.0 and _block_hold <= 0.0:
		_block_cd = 0.55 if level == 1 else (0.42 if level == 2 else (0.28 if level == 3 else 0.20))

	var opp := f.opp
	if opp.is_blocking() and opp.grounded():
		_opp_block_time += delta
	else:
		_opp_block_time = 0.0
	if f.meter >= 100.0 and not f.domain_on and not opp.domain_on:
		_full_meter_time += delta
	else:
		_full_meter_time = 0.0
	var dx := opp.position.x - f.position.x
	var dist := absf(dx)
	var to_opp := 1.0 if dx >= 0.0 else -1.0

	var reaction_time := 0.30 if level == 1 else (0.14 if level == 2 else (0.07 if level == 3 else 0.03))
	var block_prob := 0.25 if level == 1 else (0.50 if level == 2 else (0.68 if level == 3 else 0.78))
	var aggro := 0.50 if level == 1 else (0.78 if level == 2 else (0.93 if level == 3 else 1.0))

	if opp.state != Fighter.S.ATTACK:
		_guard_checked_atk = null

	# 1. Defensa inmediata por frame en niveles altos (Difícil / Imposible), con cooldown y conciencia de guardia
	if level >= 3 and _block_hold <= 0.0 and _block_cd <= 0.0 and f.grounded() and f.state in [Fighter.S.IDLE, Fighter.S.WALK, Fighter.S.CROUCH]:
		if opp.state == Fighter.S.ATTACK and dist < 195.0 and opp.atk != _guard_checked_atk:
			_guard_checked_atk = opp.atk
			if f.guard < 30.0:
				if randf() < 0.55:
					_jump_hold = 0.22
					_move_dir = -to_opp
			elif level == 4 and f.data.moves.has("tp") and f.tp_cd <= 0.0 and f.grounded() and f.state in [Fighter.S.IDLE, Fighter.S.WALK, Fighter.S.CROUCH] and randf() < 0.28:
				if not f.domain_on:
					f.meter = maxf(0.0, f.meter - 8.0)
				f.teleport()
				_special_cd = 1.4
				return {"h": 0.0, "up": false, "down": false, "block": false}
			elif randf() < block_prob:
				_block_hold = 0.22 if level == 3 else 0.26
				_move_dir = 0.0
		elif _incoming_projectile(210.0):
			if f.guard < 30.0:
				_jump_hold = 0.22
				_move_dir = to_opp
			elif level == 4 and f.data.moves.has("tp") and f.tp_cd <= 0.0 and f.grounded() and f.state in [Fighter.S.IDLE, Fighter.S.WALK, Fighter.S.CROUCH] and randf() < 0.35:
				if not f.domain_on:
					f.meter = maxf(0.0, f.meter - 8.0)
				f.teleport()
				_special_cd = 1.4
				return {"h": 0.0, "up": false, "down": false, "block": false}
			elif randf() < block_prob:
				_block_hold = 0.20

	# 2. Continuar cadena de combo óptima si el golpe anterior conectó
	if f.state == Fighter.S.ATTACK and f.hit_done and _attack_cd <= 0.0 and f.atk != null:
		var k := f.atk.key
		if k in ["l1", "l2"] and randf() < aggro:
			f.ib.inject("light")
			_attack_cd = 0.05 if level >= 3 else 0.09
		elif k == "l3" and randf() < aggro * 0.95:
			f.ib.inject("heavy")
			_attack_cd = 0.08 if level >= 3 else 0.14
		elif level >= 3 and k == "heavy" and _special_cd <= 0.0 and randf() < aggro:
			_move_dir = to_opp
			f.ib.inject("special")
			_special_cd = 0.75 if level == 4 else 1.1
			_attack_cd = 0.20

	# 3. Evaluación táctica periódica
	if _decision_cd <= 0.0:
		_decision_cd = reaction_time * randf_range(0.75, 1.15)
		var gs := f.get_node_or_null("/root/GameState")
		if gs != null and gs.tag_mode and level >= 2 and f.grounded() and f.state in [Fighter.S.IDLE, Fighter.S.WALK, Fighter.S.CROUCH] and f.hp < f.data.max_hp * 0.36 and randf() < 0.35:
			f.tag_requested.emit(f)

		# Evasión de trampas o charcos bajo los pies
		if _hazard_near(105.0) and f.grounded():
			if randf() < 0.65:
				_jump_hold = 0.22
				_move_dir = to_opp
			else:
				_move_dir = -to_opp

		# Defensa ante ataque cercano o proyectil (niveles 1 y 2)
		elif (opp.state == Fighter.S.ATTACK and dist < 185.0) or _incoming_projectile(175.0):
			if f.guard < 30.0 and f.grounded():
				_jump_hold = 0.22
				_move_dir = to_opp if _incoming_projectile(175.0) else -to_opp
			elif _block_cd <= 0.0 and randf() < block_prob:
				_block_hold = randf_range(0.18, 0.28)
				_move_dir = 0.0
			elif level >= 2 and _incoming_projectile(165.0) and f.grounded() and randf() < 0.55:
				_jump_hold = 0.22
				_move_dir = to_opp

		# Usar objeto del escenario si está cerca y el rival está a media/larga distancia
		elif _interact_cd <= 0.0 and dist >= 160.0 and dist <= 760.0 and _nearby_interactable(105.0) and f.grounded() and randf() < 0.45:
			f.ib.inject("interact")
			_interact_cd = 5.0
			_attack_cd = 0.45

		# Rompeguardia moderado si el rival se cubre demasiado seguido
		elif _opp_block_time >= 0.35 and dist <= 145.0 and _gb_cd <= 0.0 and _attack_cd <= 0.0 and f.grounded() and f.data.moves.has("guard_break"):
			_move_dir = to_opp
			_block_hold = 0.0
			_crouch_hold = 0.0
			f.ib.inject("heavy")
			_gb_cd = 5.0 if level == 1 else (4.2 if level == 2 else (3.6 if level == 3 else 3.2))
			_attack_cd = 0.40

		# Dominio solo tras confirmar medidor al 100% visible y sin otro dominio activo
		elif f.meter >= 100.0 and _full_meter_time >= 0.65 and _domain_cd <= 0.0 and f.grounded() and f.state in [Fighter.S.IDLE, Fighter.S.WALK] and not f.domain_on and not opp.domain_on and opp.transform_time <= 0.0 and randf() < aggro:
			f.ib.inject("domain")
			_full_meter_time = 0.0
			_domain_cd = 2.0
			_attack_cd = 0.45

		# Castigar recuperación de ataque fallado o enemigo aturdido
		elif dist <= 165.0 and (opp.state == Fighter.S.HITSTUN or (opp.state == Fighter.S.ATTACK and opp.atk != null and int(opp.sf) >= opp.atk.startup + opp.atk.active)):
			_move_dir = to_opp if dist > 95.0 else 0.0
			if _attack_cd <= 0.0:
				f.ib.inject("light" if dist <= 125.0 else "heavy")
				_attack_cd = 0.10 if level >= 3 else 0.18

		# Combate cuerpo a cuerpo
		elif dist <= 135.0:
			_move_dir = 0.0 if dist < 85.0 else to_opp
			if _attack_cd <= 0.0 and randf() < aggro:
				_pick_close_attack()

		# Media distancia: presión, proyectil, trampa o teletransporte
		elif dist <= 340.0:
			_move_dir = to_opp if randf() < 0.85 else 0.0
			if _special_cd <= 0.0 and randf() < aggro * 0.78:
				_pick_mid_special(to_opp)
			elif dist < 185.0 and _attack_cd <= 0.0 and randf() < aggro * 0.72:
				f.ib.inject("heavy")
				_attack_cd = 0.24 if level >= 3 else 0.35

		# Larga distancia: cerrar espacio rápido, proyectil pesado o teletransporte
		else:
			_move_dir = to_opp
			if _special_cd <= 0.0 and randf() < aggro * 0.82:
				_pick_far_special(to_opp)
			elif f.grounded() and randf() < (0.38 if level >= 3 else 0.22):
				_jump_hold = 0.22

	return {
		"h": 0.0 if _block_hold > 0.0 else _move_dir,
		"up": _jump_hold > 0.0,
		"down": _crouch_hold > 0.0,
		"block": _block_hold > 0.0,
	}


func _pick_close_attack() -> void:
	var roll := randf()
	if roll < 0.52:
		f.ib.inject("light")
		_attack_cd = 0.08 if level >= 3 else 0.16
	elif roll < 0.74:
		f.ib.inject("heavy")
		_attack_cd = 0.22 if level >= 3 else 0.34
	elif roll < 0.88:
		_crouch_hold = 0.16
		f.ib.inject("heavy")
		_attack_cd = 0.24 if level >= 3 else 0.36
	elif _special_cd <= 0.0 and f.data.moves.has("sd"):
		_crouch_hold = 0.16
		f.ib.inject("special")
		_special_cd = 1.4 if level >= 3 else 1.8
		_attack_cd = 0.22
	else:
		f.ib.inject("light")
		_attack_cd = 0.12


func _pick_mid_special(to_opp: float) -> void:
	var roll := randf()
	if f.data.moves.has("tp") and f.tp_cd <= 0.0 and f.grounded() and f.state in [Fighter.S.IDLE, Fighter.S.WALK, Fighter.S.CROUCH] and roll < (0.36 if level >= 3 else 0.24) and level >= 2:
		if not f.domain_on:
			f.meter = maxf(0.0, f.meter - 8.0)
		f.teleport()
		_special_cd = 1.7 if level == 4 else 2.0
	elif f.data.moves.has("sc") and roll < 0.48 and f.coffee_time <= 0.0 and f.curse_16_time <= 0.0 and f.rage_time <= 0.0:
		_move_dir = -to_opp
		f.ib.inject("special")
		_special_cd = 2.0
	elif f.data.moves.has("sd") and roll < 0.66:
		_crouch_hold = 0.16
		f.ib.inject("special")
		_special_cd = 1.8
	else:
		_move_dir = to_opp
		f.ib.inject("special")
		_special_cd = 0.85 if level == 4 else (1.1 if level == 3 else 1.6)


func _pick_far_special(to_opp: float) -> void:
	if f.data.moves.has("tp") and f.tp_cd <= 0.0 and f.grounded() and f.state in [Fighter.S.IDLE, Fighter.S.WALK, Fighter.S.CROUCH] and randf() < (0.42 if level >= 3 else 0.28) and level >= 2:
		if not f.domain_on:
			f.meter = maxf(0.0, f.meter - 8.0)
		f.teleport()
		_special_cd = 1.7 if level == 4 else 2.2
	else:
		_move_dir = to_opp
		f.ib.inject("special")
		_special_cd = 0.90 if level == 4 else (1.15 if level == 3 else 1.8)


func _incoming_projectile(range_x: float) -> bool:
	var tree := f.get_tree()
	if tree == null:
		return false
	for node in tree.get_nodes_in_group("projectiles"):
		if node is Projectile and node.shooter != f:
			if absf(node.position.x - f.position.x) < range_x and absf(node.position.y - (f.position.y - 100.0)) < 90.0:
				return true
	return false


func _hazard_near(range_x: float) -> bool:
	var tree := f.get_tree()
	if tree == null:
		return false
	for node in tree.get_nodes_in_group("floor_hazards"):
		if is_instance_valid(node) and node.get("owner_f") != f:
			if absf(node.position.x - f.position.x) < range_x:
				return true
	return false


func _nearby_interactable(range_x: float) -> bool:
	var tree := f.get_tree()
	if tree == null:
		return false
	for node in tree.get_nodes_in_group("stage_interactables"):
		if is_instance_valid(node) and node.has_method("is_in_range") and node.is_in_range(f):
			if absf(node.position.x - f.position.x) <= range_x:
				return true
	return false
