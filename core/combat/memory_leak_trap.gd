class_name MemoryLeakTrap
extends FloorTrapBase
## Trampa de piso de El Bug ("Memory Leak"):
## Runa digital en el suelo (assets/vfx/el_bug/memory_leak_00..07.png) que daña,
## ralentiza brevemente al rival y drena 18% de su barra de Dominio al detonar.

const VfxCacheClass = preload("res://core/combat/vfx_cache.gd")
const METER_DRAIN := 18.0

var _frames: Array[Texture2D] = []


func setup(f: Fighter) -> void:
	_init_trap(f, 5)
	life = 6.5
	width = 200.0
	_burst_duration = 0.24
	_frames = VfxCacheClass.get_seq("res://assets/vfx/el_bug/memory_leak_%02d.png")


func _on_triggered(target: Fighter) -> void:
	var hit_connected: bool = _apply_trap_hit(target, "memory_leak_trap", 58.0, 24, 14, 210.0, 440.0, 1.8)
	if hit_connected and is_instance_valid(target):
		target.meter = maxf(0.0, float(target.meter) - METER_DRAIN)
		target.glitch_time = maxf(float(target.glitch_time), 0.45)
	Sfx.play("trap_boom")
	BinaryBurst.spawn(get_parent(), position + Vector2(0, -45), 14, Color("22c55e"))
	BinaryBurst.spawn_glitch(get_parent(), position + Vector2(0, -55), 16, Color("0ea5e9"))
	if is_instance_valid(owner_f):
		var msg := "¡MEMORY LEAK! -18%" if hit_connected else "¡MEMORY LEAK!"
		owner_f.spark.emit(position + Vector2(0, -85), msg, Color("22c55e"))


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
	var sz := 228.0 if triggered else 190.0
	var gx := sin(_t * 34.0) * 5.0
	draw_texture_rect(tex, Rect2(-sz * 0.5 + gx, -sz + 14.0, sz, sz), false, Color(0.92, 0.35, 1.0, a * 0.28))
	draw_texture_rect(tex, Rect2(-sz * 0.5, -sz + 14.0, sz, sz), false, Color(1, 1, 1, a))
	var scan_y := -sz * 0.45 + sin(_t * 28.0) * 26.0
	draw_line(Vector2(-76.0, scan_y), Vector2(76.0, scan_y), Color("22c55e", a * 0.55), 2.0)
	draw_line(Vector2(-58.0, scan_y - 12.0), Vector2(58.0, scan_y - 12.0), Color("e879f9", a * 0.40), 1.5)
