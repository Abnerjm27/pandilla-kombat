class_name BinaryBurst
extends Node2D
## Ráfaga de 0 y 1 (estilo Matrix) para teletransportes, impactos y fatality de Abner.

var col: Color = Color(0.2, 1.0, 0.45)
var _p: Array = []


static func spawn(parent: Node, pos: Vector2, count: int = 24, c: Color = Color(0.2, 1.0, 0.45)) -> void:
	var b := BinaryBurst.new()
	b.position = pos
	b.col = c
	b.z_index = 25
	for i in count:
		b._p.append({
			"p": Vector2(randf_range(-45.0, 45.0), randf_range(-95.0, 95.0)),
			"v": Vector2(randf_range(-70.0, 70.0), randf_range(-170.0, -20.0)),
			"t": "0" if randf() < 0.5 else "1",
			"life": randf_range(0.5, 1.1),
			"size": randi_range(18, 36),
		})
	parent.add_child(b)


static func spawn_glitch(parent: Node, pos: Vector2, count: int = 16, alt_col: Color = Color("0ea5e9")) -> void:
	## Ráfaga temática de El Bug con tokens de error y colores RGB/glitch (verde neón, cian BSOD y magenta).
	if parent == null or not is_instance_valid(parent):
		return
	const TOKENS := ["ERR", "NULL", "0x00", "NaN", "0", "1"]
	var palette := [Color("22c55e"), alt_col, Color("e879f9")]
	for c_idx in palette.size():
		var b := BinaryBurst.new()
		b.position = pos + Vector2(float(c_idx - 1) * 10.0, 0.0)
		b.col = palette[c_idx]
		b.z_index = 26
		var per := maxi(2, ceili(float(count) / float(palette.size())))
		for i in per:
			b._p.append({
				"p": Vector2(randf_range(-52.0, 52.0), randf_range(-100.0, 88.0)),
				"v": Vector2(randf_range(-110.0, 110.0), randf_range(-180.0, -15.0)),
				"t": TOKENS[randi() % TOKENS.size()],
				"life": randf_range(0.32, 0.72),
				"size": randi_range(15, 28),
			})
		parent.add_child(b)


func _process(delta: float) -> void:
	for idx in range(_p.size() - 1, -1, -1):
		var q: Dictionary = _p[idx]
		var life := float(q["life"]) - delta
		if life <= 0.0:
			_p.remove_at(idx)
		else:
			q["p"] = (q["p"] as Vector2) + (q["v"] as Vector2) * delta
			q["life"] = life
	if _p.is_empty():
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	for q in _p:
		var a := clampf(q.life / 0.5, 0.0, 1.0)
		draw_string(font, q.p, q.t, HORIZONTAL_ALIGNMENT_LEFT, -1, q.size, Color(col, a))
