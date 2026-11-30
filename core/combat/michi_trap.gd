class_name MichiTrap
extends Node2D
## Trampa de Carito ("¡Michi al Ataque!"):
## Invoca un gatito negro en el suelo; cuando el rival se acerca, salta y lo araña en ráfaga.

var owner_f: Fighter
var life: float = 6.0
var width: float = 195.0
var triggered: bool = false
var _t: float = 0.0
var _burst_t: float = 0.0
var _facing: int = 1
var _frames: Array[Texture2D] = []


func setup(f: Fighter) -> void:
	owner_f = f
	_facing = f.facing if f != null else 1
	z_index = 6
	add_to_group("projectiles")
	for i in 8:
		var p := "res://assets/vfx/carito/michi_trap_%02d.png" % i
		if ResourceLoader.exists(p):
			_frames.append(load(p) as Texture2D)


func _physics_process(delta: float) -> void:
	_t += delta
	if triggered:
		_burst_t += delta
		queue_redraw()
		if _burst_t >= 0.44:
			queue_free()
		return
	if owner_f == null or not owner_f.active:
		return
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	var target := owner_f.opp
	if target != null and target.position.y >= -95.0 and absf(target.position.x - position.x) < width * 0.52:
		if not (target.state in [Fighter.S.KO, Fighter.S.FINISH_STUN, Fighter.S.SCRIPTED]):
			triggered = true
			_facing = 1 if target.position.x >= position.x else -1
			var a := AttackData.new()
			a.key = "michi_trap"
			a.damage = 65.0
			a.hitstun = 26
			a.blockstun = 14
			a.knockback = 240.0
			a.launch = 320.0
			target.take_hit(owner_f, a)
			Sfx.play("hit_heavy")
			BinaryBurst.spawn(get_parent(), position + Vector2(0, -60), 18, Color("ff8fab"))
			owner_f.spark.emit(position + Vector2(0, -85), "¡MICHI ARAÑAZO!", Color("ff8fab"))
			if _frames.size() < 8:
				queue_free()
			return
	queue_redraw()


func _draw() -> void:
	var a := clampf(life / 0.8, 0.0, 1.0)
	if not _frames.is_empty():
		var idx := 0
		if triggered:
			# Frames 2..7: salto y ráfaga de arañazos del gatito
			idx = clampi(2 + int((_burst_t / 0.44) * 6.0), 2, _frames.size() - 1)
		else:
			# Frames 0..1: gatito alerta esperando en el sello dorado
			idx = int(_t * 4.0) % mini(2, _frames.size())
		var ftex: Texture2D = _frames[idx]
		var w := 195.0
		var h := 195.0
		var flip := -1.0 if _facing < 0 else 1.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(flip, 1.0))
		draw_texture_rect(ftex, Rect2(-w * 0.5, -h + 18.0, w, h), false, Color(1, 1, 1, a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return

	# Fallback vectorial mínimo si faltan texturas
	var col := Color("ff8fab") if triggered else Color("f3c68f")
	col.a = a
	draw_circle(Vector2(0, -28), 24.0, col)
