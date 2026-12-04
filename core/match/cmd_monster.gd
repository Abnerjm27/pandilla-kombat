class_name CmdMonster
extends Node2D
## Monstruo-comando verde para la Fatality "Fork Bomb" de Abner (usa sprites de 8 frames si existen, o fallback vectorial).

static var _cache: Array[Texture2D] = []
static var _checked: bool = false


static func clear_cache() -> void:
	_cache.clear()
	_checked = false

var s: float = 1.0
var phase: float = 0.0
var max_life: float = 0.0
var _t: float = 0.0


func _ready() -> void:
	add_to_group("projectiles")
	s = randf_range(0.6, 1.5)
	phase = randf() * TAU
	z_index = 15
	if not _checked:
		_checked = true
		for i in 8:
			var p := "res://assets/vfx/cmd_monster/monster_%02d.png" % i
			if ResourceLoader.exists(p):
				var tex := load(p) as Texture2D
				if tex != null:
					_cache.append(tex)


func _process(d: float) -> void:
	_t += d
	if max_life > 0.0 and _t >= max_life:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if not _cache.is_empty():
		var idx: int = int((_t + phase) * 16.0) % _cache.size()
		var tex: Texture2D = _cache[idx]
		var bob_s: float = sin(_t * 14.0 + phase) * 3.0
		draw_set_transform(Vector2(0, bob_s), 0.0, Vector2(s, s))
		draw_texture_rect(tex, Rect2(-52, -96, 104, 96), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var g := Color(0.2, 1.0, 0.45)
	var bob := sin(Time.get_ticks_msec() * 0.02 + phase) * 4.0
	draw_set_transform(Vector2(0, bob), 0.0, Vector2(s, s))
	draw_rect(Rect2(-18, -44, 36, 30), Color(0, 0.12, 0.04))
	draw_rect(Rect2(-18, -44, 36, 30), g, false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(-13, -22), ">_", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, g)
	for i in 3:
		draw_rect(Rect2(-14 + i * 12, -14, 5, 14), g)
	draw_polygon(PackedVector2Array([Vector2(-18, -44), Vector2(-12, -58), Vector2(-6, -44)]), PackedColorArray([g, g, g]))
	draw_polygon(PackedVector2Array([Vector2(6, -44), Vector2(12, -58), Vector2(18, -44)]), PackedColorArray([g, g, g]))
