class_name GymTrap
extends Node2D
## Trampa de Santiago ("Récord Personal"):
## Grieta sísmica volcánica en el piso usando assets/vfx/santiago/gym_trap_00..07.png.

var owner_f: Fighter
var life: float = 6.5
var width: float = 200.0
var triggered: bool = false
var _t: float = 0.0
var _det_t: float = 0.0
var _frames: Array[Texture2D] = []


func setup(f: Fighter) -> void:
	owner_f = f
	z_index = 5
	add_to_group("projectiles")
	for i in 8:
		var p := "res://assets/vfx/santiago/gym_trap_%02d.png" % i
		if ResourceLoader.exists(p):
			_frames.append(load(p) as Texture2D)


func _physics_process(delta: float) -> void:
	_t += delta
	if owner_f == null or not owner_f.active:
		return
	if triggered:
		_det_t += delta
		if _det_t >= 0.22:
			queue_free()
		else:
			queue_redraw()
		return
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	var target := owner_f.opp
	if target != null and target.grounded() and absf(target.position.x - position.x) < width * 0.5:
		if not (target.state in [Fighter.S.KO, Fighter.S.FINISH_STUN, Fighter.S.SCRIPTED]):
			triggered = true
			_det_t = 0.0
			var a := AttackData.new()
			a.key = "gym_trap"
			a.damage = 72.0
			a.hitstun = 26
			a.blockstun = 14
			a.knockback = 250.0
			a.launch = 500.0
			target.take_hit(owner_f, a)
			Sfx.play("trap_boom")
			BinaryBurst.spawn(get_parent(), position + Vector2(0, -45), 18, Color("f97316"))
			owner_f.spark.emit(position + Vector2(0, -85), "¡RÉCORD DETONADO!", Color("f97316"))
	queue_redraw()


func _draw() -> void:
	if _frames.is_empty():
		return
	var idx := 0
	if triggered:
		idx = 6 if _det_t < 0.11 else mini(7, _frames.size() - 1)
	elif _t < 0.14:
		idx = mini(1, int(_t / 0.07))
	else:
		idx = 2 + (int((_t - 0.14) * 10.0) % mini(4, _frames.size() - 2))
	var tex: Texture2D = _frames[idx]
	var a := 1.0 if triggered else clampf(life / 0.8, 0.0, 1.0)
	var sz := 204.0 if triggered else 174.0
	draw_texture_rect(tex, Rect2(-sz * 0.5, -sz + 14.0, sz, sz), false, Color(1, 1, 1, a))
