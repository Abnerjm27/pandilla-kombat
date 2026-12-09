class_name DeadlineTrap
extends FloorTrapBase
## Trampa de piso de La Entrega Final ("Cierre de Plataforma"):
## Sello digital de candado en el suelo (assets/vfx/entrega_final/trap_cierre_00..07.png)
## que daña, ralentiza al rival y drena 16% de su barra de Dominio al detonar.

const VfxCacheClass = preload("res://core/combat/vfx_cache.gd")
const METER_DRAIN := 16.0

var _frames: Array[Texture2D] = []


func setup(f: Fighter) -> void:
	_init_trap(f, 5)
	life = 6.5
	width = 200.0
	_burst_duration = 0.24
	_frames = VfxCacheClass.get_seq("res://assets/vfx/entrega_final/trap_cierre_%02d.png")


func _on_triggered(target: Fighter) -> void:
	var hit_connected: bool = _apply_trap_hit(target, "deadline_trap", 60.0, 24, 14, 215.0, 445.0, 1.6)
	if hit_connected and is_instance_valid(target):
		target.meter = maxf(0.0, float(target.meter) - METER_DRAIN)
	Sfx.play("trap_boom")
	BinaryBurst.spawn(get_parent(), position + Vector2(0, -45), 18, Color("f59e0b"))
	if is_instance_valid(owner_f):
		var msg := "¡PLATAFORMA CERRADA! -16%" if hit_connected else "¡PLATAFORMA CERRADA!"
		owner_f.spark.emit(position + Vector2(0, -85), msg, Color("f59e0b"))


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
	var sz := 228.0 if triggered else 190.0
	draw_texture_rect(tex, Rect2(-sz * 0.5, -sz + 14.0, sz, sz), false, Color(1, 1, 1, a))
