class_name VarTrap
extends FloorTrapBase
## Trampa de Fabian ("Arquitectura de Variables"):
## Sigilo holográfico matemático de 3 fases en assets/vfx/fabian/var_trap_00..07.png.

const VfxCacheClass = preload("res://core/combat/vfx_cache.gd")

var _frames: Array[Texture2D] = []


func setup(f: Fighter) -> void:
	_init_trap(f, 5)
	life = 7.5
	width = 200.0
	_burst_duration = 0.22
	_frames = VfxCacheClass.get_seq("res://assets/vfx/fabian/var_trap_%02d.png")


func _on_triggered(target: Fighter) -> void:
	_apply_trap_hit(target, "var_trap", 70.0, 26, 14, 240.0, 490.0)
	Sfx.play("trap_boom")
	BinaryBurst.spawn(get_parent(), position + Vector2(0, -45), 18, Color("2dd4bf"))
	owner_f.spark.emit(position + Vector2(0, -85), "¡VARIABLE DETONADA!", Color("2dd4bf"))


func _draw() -> void:
	if _frames.is_empty():
		return
	var idx := 0
	if triggered:
		idx = 6 if _burst_t < 0.11 else mini(7, _frames.size() - 1)
	elif _t < 0.14:
		idx = mini(1, int(_t / 0.07))
	else:
		idx = 2 + (int((_t - 0.14) * 10.0) % mini(4, _frames.size() - 2))
	var tex: Texture2D = _frames[idx]
	var a := 1.0 if triggered else clampf(life / 0.8, 0.0, 1.0)
	var sz := 196.0 if triggered else 168.0
	draw_texture_rect(tex, Rect2(-sz * 0.5, -sz + 14.0, sz, sz), false, Color(1, 1, 1, a))
