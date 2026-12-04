class_name FloorTrapBase
extends Node2D
## Clase base compartida para trampas de piso: ciclo de vida, grupo "floor_hazards",
## detección de rival en suelo y aplicación segura de impacto.

var owner_f: Fighter
var life: float = 6.0
var width: float = 195.0
var triggered: bool = false
var _t: float = 0.0
var _burst_t: float = 0.0
var _facing: int = 1
var _burst_duration: float = 0.0
var _trigger_half_ratio: float = 0.5


func _ready() -> void:
	add_to_group("floor_hazards")


func _init_trap(f: Fighter, z_idx: int = 5) -> void:
	## Inicializa dueño, dirección, z_index y grupos estándar de trampa.
	owner_f = f
	_facing = f.facing if f != null else 1
	z_index = z_idx
	add_to_group("projectiles")
	add_to_group("floor_hazards")


func _physics_process(delta: float) -> void:
	_t += delta
	if triggered:
		if _burst_duration <= 0.0:
			queue_free()
			return
		_burst_t += delta
		queue_redraw()
		if _burst_t >= _burst_duration:
			queue_free()
		return
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	if not is_instance_valid(owner_f) or not owner_f.active:
		queue_redraw()
		return
	var target := owner_f.opp
	if is_instance_valid(target) and target.grounded() and absf(target.position.x - position.x) < width * _trigger_half_ratio:
		if not (target.state in [Fighter.S.KO, Fighter.S.FINISH_STUN, Fighter.S.SCRIPTED]):
			triggered = true
			_burst_t = 0.0
			_on_triggered(target)
			return
	queue_redraw()


func _apply_trap_hit(target: Fighter, key: String, damage: float, hitstun: int, blockstun: int, knockback: float, launch: float, slow_sec: float = 0.0) -> bool:
	## Aplica impacto marcado como `is_ranged = true` y ralentización condicional si conectó.
	var a := AttackData.new()
	a.key = key
	a.damage = damage
	a.hitstun = hitstun
	a.blockstun = blockstun
	a.knockback = knockback
	a.launch = launch
	var hit_connected: bool = target.take_hit(owner_f, a, true)
	if hit_connected and slow_sec > 0.0:
		target.slow_time = maxf(target.slow_time, slow_sec)
	return hit_connected


func _on_triggered(_target: Fighter) -> void:
	pass
