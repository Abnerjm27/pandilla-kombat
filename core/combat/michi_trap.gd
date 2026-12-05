class_name MichiTrap
extends FloorTrapBase
## Trampa de Carito ("¡Michi al Ataque!"):
## Invoca un gatito negro en el suelo; cuando el rival se acerca, salta y lo araña en ráfaga.

const VfxCacheClass = preload("res://core/combat/vfx_cache.gd")

var _frames: Array[Texture2D] = []


func setup(f: Fighter) -> void:
	_init_trap(f, 6)
	life = 6.0
	width = 200.0
	_burst_duration = 0.44
	_trigger_half_ratio = 0.52
	_frames = VfxCacheClass.get_seq("res://assets/vfx/carito/michi_trap_%02d.png")


func _on_triggered(target: Fighter) -> void:
	_facing = 1 if target.position.x >= position.x else -1
	_apply_trap_hit(target, "michi_trap", 70.0, 26, 14, 240.0, 320.0)
	Sfx.play("hit_heavy")
	BinaryBurst.spawn(get_parent(), position + Vector2(0, -60), 18, Color("ff8fab"))
	owner_f.spark.emit(position + Vector2(0, -85), "¡MICHI ARAÑAZO!", Color("ff8fab"))
	if _frames.size() < 8:
		queue_free()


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
