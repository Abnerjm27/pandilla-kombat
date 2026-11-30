class_name EloquenceBurst
extends Node2D
## Explosión de elocuencia (Miguel): micrófonos dorados, ondas azul Francia y comillas doradas al teletransportarse.

var _items: Array = []
var _age: float = 0.0
var _life: float = 0.42
var _ring_max: float = 115.0
var _tex_mic: Texture2D = null


static func spawn(parent: Node, pos: Vector2, count: int = 18, inward: bool = false) -> EloquenceBurst:
	var b := EloquenceBurst.new()
	b.position = pos
	b.z_index = 20
	if ResourceLoader.exists("res://assets/vfx/eloquence/gold_mic_emblem.png"):
		b._tex_mic = load("res://assets/vfx/eloquence/gold_mic_emblem.png") as Texture2D
	var tokens := ["“", "”", "¡LABIA!", "★", "♪"]
	for i in count:
		var ang := randf() * TAU
		var spd := randf_range(190.0, 440.0)
		var is_mic := (i % 3 == 0) and b._tex_mic != null
		b._items.append({
			"p": Vector2.from_angle(ang) * (randf_range(58.0, 96.0) if inward else randf_range(6.0, 22.0)),
			"v": Vector2.from_angle(ang) * (-spd * 0.65 if inward else spd),
			"rot": randf_range(-0.5, 0.5),
			"rot_v": randf_range(-10.0, 10.0),
			"is_mic": is_mic,
			"scale": randf_range(0.11, 0.17),
			"txt": tokens[i % tokens.size()],
			"col": Color("ffd166") if (i % 2 == 0) else Color("60a5fa"),
			"size": randi_range(16, 24),
		})
	parent.add_child(b)
	return b


func _process(delta: float) -> void:
	_age += delta
	if _age >= _life:
		queue_free()
		return
	for it in _items:
		it.p += it.v * delta
		it.v *= 0.94
		it.rot += it.rot_v * delta
	queue_redraw()


func _draw() -> void:
	var t := clampf(_age / _life, 0.0, 1.0)
	var a := 1.0 - t * t
	# Doble onda sonora expansiva azul Francia y dorada
	draw_arc(Vector2.ZERO, lerpf(24.0, _ring_max, t), 0.0, TAU, 36, Color(0.15, 0.39, 0.92, 0.80 * a), 4.0 * a + 1.0)
	draw_arc(Vector2.ZERO, lerpf(12.0, _ring_max * 0.72, t), 0.0, TAU, 32, Color(1.0, 0.82, 0.40, 0.85 * a), 3.0 * a + 1.0)
	var font := ThemeDB.fallback_font
	for it in _items:
		if it.is_mic and _tex_mic != null:
			var sz: Vector2 = _tex_mic.get_size() * float(it.scale)
			draw_set_transform(it.p, it.rot, Vector2.ONE)
			draw_texture_rect(_tex_mic, Rect2(-sz * 0.5, sz), false, Color(1.0, 1.0, 1.0, a))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_string(font, it.p, it.txt, HORIZONTAL_ALIGNMENT_CENTER, -1, it.size, Color(it.col, a))
