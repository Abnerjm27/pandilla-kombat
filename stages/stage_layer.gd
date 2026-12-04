class_name StageLayer
extends Node2D
## Una capa dibujada por código (siluetas por forma). Sustituible por sprites generados con IA.

var kind: String = "band"
var shape: String = "mountains"
var col: Color = Color.WHITE
var col2: Color = Color.BLACK
var accent: Color = Color.WHITE
var base_y: float = 620.0
var amp: float = 220.0
var seed_v: int = 1
var _matrix_cols: Array[Dictionary] = []
var _matrix_seed: int = -1

const X0 := -3200.0
const X1 := 3200.0


func _process(_delta: float) -> void:
	if kind == "sky" and shape == "matrix":
		queue_redraw()


func _draw_matrix() -> void:
	var font := ThemeDB.fallback_font
	var t := Time.get_ticks_msec() * 0.001
	if _matrix_cols.is_empty() or _matrix_seed != seed_v:
		_matrix_cols.clear()
		_matrix_seed = seed_v
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_v
		var x := -1300.0
		while x < 1300.0:
			var speed := rng.randf_range(60.0, 220.0)
			var off := rng.randf_range(0.0, 900.0)
			var lines := rng.randi_range(8, 22)
			var txt := ""
			for i in lines:
				txt += ("0" if rng.randf() < 0.5 else "1") + "\n"
			_matrix_cols.append({
				"x": x,
				"speed": speed,
				"off": off,
				"txt": txt,
				"alpha": rng.randf_range(0.25, 0.7),
			})
			x += 34.0
	for col_data in _matrix_cols:
		var y := fposmod(t * float(col_data.speed) + float(col_data.off), 1100.0) - 350.0
		draw_multiline_string(font, Vector2(float(col_data.x), y), str(col_data.txt), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, -1,
			Color(accent, float(col_data.alpha)))


func _draw() -> void:
	match kind:
		"sky": _draw_sky()
		"floor": _draw_floor()
		"fg": _draw_fg()
		_: _draw_band()


func _draw_sky() -> void:
	draw_rect(Rect2(X0, -1200, X1 - X0, 1200), col)
	draw_polygon(
		PackedVector2Array([Vector2(X0, 0), Vector2(X1, 0), Vector2(X1, 760), Vector2(X0, 760)]),
		PackedColorArray([col, col, col2, col2]))
	draw_rect(Rect2(X0, 760, X1 - X0, 1200), col2)
	if shape == "matrix":
		_draw_matrix()
	elif shape == "stars":
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_v
		for i in 140:
			draw_circle(Vector2(rng.randf_range(-1200, 1200), rng.randf_range(0, 520)),
				rng.randf_range(1.0, 3.0), Color(1, 1, 1, rng.randf_range(0.4, 1.0)))
		draw_circle(Vector2(300, 150), 70.0, accent.lightened(0.4))
	elif shape == "circles":
		draw_circle(Vector2(0, 330), 190.0, accent)
		draw_circle(Vector2(0, 330), 240.0, Color(accent, 0.25))
	elif shape == "waves":
		draw_circle(Vector2(-250, 140), 60.0, Color(accent, 0.5))


func _draw_floor() -> void:
	draw_rect(Rect2(X0, 600, X1 - X0, 700), col)
	draw_rect(Rect2(X0, 596, X1 - X0, 8), accent)
	var x := X0
	while x < X1:
		draw_rect(Rect2(x, 640, 90, 4), Color(accent, 0.18))
		x += 220.0


func _draw_fg() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var x := X0
	while x < X1:
		var w := rng.randf_range(40.0, 70.0)
		var h := rng.randf_range(160.0, 320.0)
		if shape == "waves":
			draw_circle(Vector2(x, 740), h * 0.35, col)
		else:
			draw_rect(Rect2(x, 740 - h, w, h + 20), col)
		x += rng.randf_range(700.0, 1200.0)


func _draw_band() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var x := X0
	if shape == "waves":
		var pts := PackedVector2Array()
		var px := X0
		while px <= X1:
			pts.append(Vector2(px, base_y - amp * 0.5 - sin(px * 0.01 + seed_v) * amp * 0.25))
			px += 30.0
		pts.append(Vector2(X1, base_y + 40))
		pts.append(Vector2(X0, base_y + 40))
		draw_colored_polygon(pts, col)
		return
	while x < X1:
		var w := rng.randf_range(120.0, 260.0)
		var h := rng.randf_range(amp * 0.4, amp)
		match shape:
			"spikes":
				w = rng.randf_range(60.0, 130.0)
				draw_colored_polygon(PackedVector2Array([
					Vector2(x, base_y), Vector2(x + w * 0.5, base_y - h * 1.2), Vector2(x + w, base_y)]), col)
			"city", "matrix":
				draw_rect(Rect2(x, base_y - h, w, h + 20), col)
				var wy := base_y - h + 18.0
				while wy < base_y - 12.0:
					draw_rect(Rect2(x + 14, wy, 10, 10), Color(accent, 0.6))
					wy += 34.0
			"pillars":
				w = rng.randf_range(40.0, 90.0)
				h = rng.randf_range(amp * 0.7, amp * 1.6)
				draw_rect(Rect2(x, base_y - h, w, h + 20), col)
				draw_circle(Vector2(x + w * 0.5, base_y - h), w * 0.9, col)
			"circles":
				draw_circle(Vector2(x + w * 0.5, base_y), h * 0.8, col)
			"stars":
				draw_colored_polygon(PackedVector2Array([
					Vector2(x, base_y), Vector2(x + w * 0.3, base_y - h * 0.8),
					Vector2(x + w * 0.6, base_y - h * 0.4), Vector2(x + w, base_y)]), col)
			_:
				draw_colored_polygon(PackedVector2Array([
					Vector2(x, base_y), Vector2(x + w * 0.5, base_y - h), Vector2(x + w, base_y)]), col)
		x += w * rng.randf_range(0.5, 0.9)
