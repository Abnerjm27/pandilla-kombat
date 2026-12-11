class_name AmorStriker
extends Node2D
## Asistente en dúo ("Amor"): entra en escena con dash usando sus sprites PNG reales para golpear en conjunto con Miguel.

var _facing: int = 1
var _mode: String = "combo" # "combo" | "uppercut" | "finisher"
var _transformed: bool = false
var _partner: String = "astrid" # "astrid" | "miguel"
var _t: float = 0.0
var _dur: float = 0.72
var _start_x: float = 0.0
var _target_x: float = 0.0
var _texs: Array[Texture2D] = []

static var _cache: Dictionary = {}


static func clear_cache() -> void:
	_cache.clear()


static func spawn(parent: Node, pos: Vector2, face: int, mode: String = "combo", transformed: bool = false, partner: String = "astrid") -> AmorStriker:
	var s := AmorStriker.new()
	s._facing = face
	s._mode = mode
	s._transformed = transformed
	s._partner = partner
	s._dur = 0.68 if mode == "combo" else (0.58 if mode == "uppercut" else 0.78)
	s._start_x = pos.x - float(face) * 165.0
	s._target_x = pos.x
	s.position = Vector2(s._start_x, pos.y)
	s.z_index = 14
	s._load_frames()
	parent.add_child(s)
	return s


func _load_frames() -> void:
	var anim := "uppercut" if _mode == "uppercut" else "combo"
	var cache_key := "%s_%s_%s" % [_partner, "dom" if _transformed else "base", anim]
	if _cache.has(cache_key):
		_texs = _cache[cache_key]
		return
	var arr: Array[Texture2D] = []
	var char_dir := ("miguel_domain" if _transformed else "miguel") if _partner == "miguel" else ("astrid_domain" if _transformed else "astrid")
	var sub_anim := "heavy" if _mode in ["uppercut", "finisher"] else "l2"
	for i in 8:
		var path := "res://assets/characters/%s/%s/%s_%02d.png" % [char_dir, sub_anim, sub_anim, i]
		if not ResourceLoader.exists(path) and _partner == "astrid":
			path = ("res://assets/vfx/miguel/goddess/%s/%s_%02d.png" % [sub_anim, sub_anim, i]) if _transformed else ("res://assets/characters/amor/%s/%s_%02d.png" % [anim, anim, i])
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex != null:
				arr.append(tex)
	_cache[cache_key] = arr
	_texs = arr


func _process(delta: float) -> void:
	_t += delta
	if _t >= _dur:
		queue_free()
		return
	var p := clampf(_t / 0.18, 0.0, 1.0)
	position.x = lerpf(_start_x, _target_x, 1.0 - pow(1.0 - p, 3.0))
	queue_redraw()


func _draw() -> void:
	var fade := 1.0 if _t < _dur - 0.16 else clampf((_dur - _t) / 0.16, 0.0, 1.0)
	if not _texs.is_empty():
		var idx := clampi(int((_t / _dur) * float(_texs.size())), 0, _texs.size() - 1)
		var tex := _texs[idx]
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.5 * float(_facing), 0.5))
		draw_texture(tex, Vector2(-256.0, -488.0), Color(1, 1, 1, fade))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var font := ThemeDB.fallback_font
		var label := "MIGUEL" if _partner == "miguel" else "ASTRID"
		var col := Color(0.38, 0.72, 1.0, fade) if _partner == "miguel" else Color(1.0, 0.82, 0.4, fade)
		draw_string(font, Vector2(-40, -238), label, HORIZONTAL_ALIGNMENT_CENTER, 80, 16, col)
		return

	# Fallback vectorial
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(_facing, 1.0))
	draw_rect(Rect2(-22, -138, 44, 64), Color(0.93, 0.88, 0.84, fade))
	draw_circle(Vector2(2, -165), 24.0, Color(0.72, 0.48, 0.34, fade))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
