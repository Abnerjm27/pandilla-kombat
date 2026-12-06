class_name HourglassTrap
extends FloorTrapBase
## Trampa de reloj de arena de El Parcial ("Tiempo Agotado"):
## Símbolo temporal en el piso usando assets/vfx/el_parcial/hourglass_trap_00..07.png que ralentiza y castiga al rival.

const VfxCacheClass = preload("res://core/combat/vfx_cache.gd")

var _frames: Array[Texture2D] = []


func setup(f: Fighter) -> void:
	_init_trap(f, 5)
	life = 6.5
	width = 200.0
	_burst_duration = 0.24
	_frames = VfxCacheClass.get_seq("res://assets/vfx/el_parcial/hourglass_trap_%02d.png")


func _on_triggered(target: Fighter) -> void:
	_apply_trap_hit(target, "hourglass_trap", 66.0, 26, 14, 240.0, 500.0, 2.0)
	Sfx.play("trap_boom")
	BinaryBurst.spawn(get_parent(), position + Vector2(0, -45), 18, Color("ef4444"))
	owner_f.spark.emit(position + Vector2(0, -85), "¡TIEMPO AGOTADO!", Color("facc15"))


func _draw() -> void:
	if _frames.is_empty():
		return
	var idx := 0
	if triggered:
		idx = 5 + mini(2, int(_burst_t / 0.08))
	elif _t < 0.14:
		idx = mini(1, int(_t / 0.07))
	else:
		idx = 2 + (int((_t - 0.14) * 8.0) % 2)
	var tex: Texture2D = _frames[mini(idx, _frames.size() - 1)]
	var a := 1.0 if triggered else clampf(life / 0.8, 0.0, 1.0)
	var sz := 225.0 if triggered else 188.0
	draw_texture_rect(tex, Rect2(-sz * 0.5, -sz + 14.0, sz, sz), false, Color(1, 1, 1, a))
