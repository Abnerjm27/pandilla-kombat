class_name DanceTrap
extends FloorTrapBase
## Trampa de Ronald ("Pista Electrizante"):
## Baldosa iluminada retro de los 80s en el suelo; al pisarla el rival, detona en haces disco cian/magenta.


func setup(f: Fighter) -> void:
	_init_trap(f, 5)
	life = 6.0
	width = 195.0


func _on_triggered(target: Fighter) -> void:
	_apply_trap_hit(target, "dance_trap", 68.0, 26, 14, 240.0, 480.0)
	Sfx.play("trap_boom")
	BinaryBurst.spawn(get_parent(), position + Vector2(0, -45), 18, Color("22d3ee"))
	BinaryBurst.spawn(get_parent(), position + Vector2(0, -45), 14, Color("f472b6"))
	owner_f.spark.emit(position + Vector2(0, -80), "¡A BAILAR!", Color("22d3ee"))
	queue_free()


func _draw() -> void:
	var a := clampf(life / 0.8, 0.0, 1.0)
	var pulse := 0.85 + 0.15 * sin(_t * 8.0)
	draw_set_transform(Vector2(0, -4.0), 0.0, Vector2(1.0, 0.30))
	draw_rect(Rect2(-92.0 * pulse, -92.0 * pulse, 184.0 * pulse, 184.0 * pulse), Color(0.08, 0.04, 0.20, 0.85 * a))
	var cols := [Color("22d3ee"), Color("f472b6"), Color("fbbf24"), Color("a855f7")]
	var step := 44.0
	var idx := 0
	for gx in range(-2, 2):
		for gy in range(-2, 2):
			var c: Color = cols[(idx + int(_t * 6.0)) % cols.size()]
			c.a = 0.78 * a
			draw_rect(Rect2(float(gx) * step + 2.0, float(gy) * step + 2.0, step - 4.0, step - 4.0), c)
			idx += 1
	draw_rect(Rect2(-92.0 * pulse, -92.0 * pulse, 184.0 * pulse, 184.0 * pulse), Color(1.0, 1.0, 1.0, 0.9 * a), false, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
