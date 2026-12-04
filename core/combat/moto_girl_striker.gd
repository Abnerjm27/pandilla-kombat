class_name MotoGirlStriker
extends Node2D
## Striker de David: aparece la chica diciendo "¿Tienes moto?" antes de que salga la moto en pique.

var _facing: int = 1
var _t: float = 0.0
var _dur: float = 0.88
var _start_x: float = 0.0
var _target_x: float = 0.0
var _texs: Array[Texture2D] = []

static var _cache: Array[Texture2D] = []


static func clear_cache() -> void:
	_cache.clear()


static func spawn(parent: Node, pos: Vector2, face: int) -> Node2D:
	var s := new()
	s._facing = face
	s._start_x = pos.x - float(face) * 145.0
	s._target_x = pos.x
	s.position = Vector2(s._start_x, pos.y)
	s.z_index = 14
	s._load_frames()
	parent.add_child(s)
	return s


func _load_frames() -> void:
	if not _cache.is_empty():
		_texs = _cache
		return
	for i in 8:
		var path := "res://assets/characters/moto_girl/taunt/taunt_%02d.png" % i
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex != null:
				_cache.append(tex)
	_texs = _cache


func _process(delta: float) -> void:
	_t += delta
	if _t >= _dur:
		queue_free()
		return
	var p := clampf(_t / 0.16, 0.0, 1.0)
	position.x = lerpf(_start_x, _target_x, 1.0 - pow(1.0 - p, 3.0))
	queue_redraw()


func _draw() -> void:
	var fade := 1.0 if _t < _dur - 0.16 else clampf((_dur - _t) / 0.16, 0.0, 1.0)
	if not _texs.is_empty():
		var idx := clampi(int((_t / _dur) * float(_texs.size())), 0, _texs.size() - 1)
		var tex := _texs[idx]
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.46 * float(_facing), 0.46))
		draw_texture(tex, Vector2(-256.0, -488.0), Color(1, 1, 1, fade))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Globo de diálogo cómico: "¿Tienes moto?"
	var pop := clampf((_t - 0.06) / 0.12, 0.0, 1.0)
	if pop > 0.01:
		var b_alpha := fade * pop
		var bw := 152.0
		var bh := 38.0
		var bx := -bw * 0.5
		var by := -258.0 - (1.0 - pop) * 10.0
		var rect := Rect2(bx, by, bw, bh)
		draw_rect(rect, Color(1.0, 0.98, 0.94, 0.96 * b_alpha))
		draw_rect(rect, Color("ffaa00", b_alpha), false, 3.0)
		var tail := PackedVector2Array([
			Vector2(-8.0, by + bh),
			Vector2(10.0, by + bh),
			Vector2(0.0, by + bh + 12.0),
		])
		draw_colored_polygon(tail, Color(1.0, 0.98, 0.94, 0.96 * b_alpha))
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(bx, by + 25.0), "¿Tienes moto?", HORIZONTAL_ALIGNMENT_CENTER,
			bw, 17, Color("1d3557", b_alpha))
