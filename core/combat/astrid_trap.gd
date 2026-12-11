class_name AstridTrap
extends FloorTrapBase
## Trampa de piso de Astrid ("Sello del Santuario"):
## Sello celestial en el suelo (assets/vfx/astrid/trap_00..07.png)
## que estalla en pilares de luz dorada y azul al pisarlo.

const VfxCacheClass = preload("res://core/combat/vfx_cache.gd")

var _frames: Array[Texture2D] = []


func setup(f: Fighter) -> void:
	_init_trap(f, 5)
	life = 6.5
	width = 200.0
	_burst_duration = 0.24
	_frames = VfxCacheClass.get_seq("res://assets/vfx/astrid/trap_%02d.png")


func _on_triggered(target: Fighter) -> void:
	var hit_connected: bool = _apply_trap_hit(target, "astrid_trap", 62.0, 26, 14, 210.0, 480.0, 0.8)
	if hit_connected and is_instance_valid(owner_f):
		owner_f.meter = minf(100.0, float(owner_f.meter) + 10.0)
	Sfx.play("trap_boom")
	BinaryBurst.spawn(get_parent(), position + Vector2(0, -45), 18, Color("f59e0b"))
	if is_instance_valid(owner_f):
		owner_f.spark.emit(position + Vector2(0, -85), "¡SELLO DEL SANTUARIO!", Color("f59e0b"))


func _draw() -> void:
	if _frames.is_empty():
		return
	var idx := 0
	if triggered:
		idx = 4 + mini(3, int(_burst_t / 0.06))
	elif _t < 0.14:
		idx = mini(1, int(_t / 0.07))
	else:
		idx = 2 + (int((_t - 0.14) * 8.0) % 2)
	var tex: Texture2D = _frames[mini(idx, _frames.size() - 1)]
	var a := 1.0 if triggered else clampf(life / 0.8, 0.0, 1.0)
	var sz := 230.0 if triggered else 190.0
	draw_texture_rect(tex, Rect2(-sz * 0.5, -sz + 14.0, sz, sz), false, Color(1, 1, 1, a))
