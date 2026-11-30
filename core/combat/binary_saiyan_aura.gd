class_name BinarySaiyanAura
extends Node2D
## Aura continua estilo Super Saiyan de código binario (0 y 1) para la Expansión de Dominio de Abner.
## Combina pilares de llamas doradas SSJ, matriz binaria verde/cian '0101', rayos eléctricos y sello de suelo.

var active: bool = false:
	set(v):
		active = v
		if not active and _particles.is_empty() and _sparks.is_empty() and _zap_lines.is_empty():
			visible = false
		else:
			visible = true

# Colores dorados Super Saiyan
var col_flame_deep: Color = Color("b45309")
var col_flame_main: Color = Color("f59e0b")
var col_flame_core: Color = Color("fef08a")

# Colores Matriz de código binario (verde y cian)
var col_bin_green: Color = Color("22c55e")
var col_bin_cyan: Color = Color("06b6d4")
var col_bin_core: Color = Color("a7f3d0")

# Colores rayos SSJ2
var col_zap_cyan: Color = Color("38bdf8")
var col_zap_white: Color = Color("ffffff")

# Compatibilidad con accesos previos a col_main / col_core
var col_main: Color = Color("f59e0b")
var col_core: Color = Color("fef08a")
var col_deep: Color = Color("b45309")

var _particles: Array = []
var _sparks: Array = []
var _zap_lines: Array = []
var _flame_phase: float = 0.0
var _zap_timer: float = 0.0
var _seal_rot: float = 0.0
const AuraSpriteHelperClass = preload("res://core/combat/aura_sprite_helper.gd")
var _aura_frames: Array[Texture2D] = []
var _aura_404_frames: Array[Texture2D] = []
var domain_mode: bool = false


func _ready() -> void:
	visible = false
	_aura_frames = AuraSpriteHelperClass.load_frames("abner")
	for i in 8:
		var p404 := "res://assets/vfx/abner/aura404_%02d.png" % i
		if ResourceLoader.exists(p404):
			_aura_404_frames.append(load(p404) as Texture2D)


func _process(delta: float) -> void:
	if not active and _particles.is_empty() and _sparks.is_empty() and _zap_lines.is_empty():
		visible = false
		return

	visible = true
	_flame_phase += delta * 18.0
	_seal_rot += delta * 2.2

	# 1. Emisión continua de dígitos binarios en cascada (0101, verde/cian)
	if active:
		var spawn_count := 3
		for i in spawn_count:
			var px := randf_range(-58.0, 58.0)
			if randf() < 0.4:
				px *= 0.5
			var py := randf_range(10.0, -140.0)
			var vy := randf_range(-280.0, -520.0)
			var vx := randf_range(-25.0, 25.0)
			
			var glyphs := ["0", "1", "0101", "1010", "01", "10", ">_"]
			var ch: String = glyphs[randi() % glyphs.size()]
			var is_cyan: bool = randf() < 0.45
			var c_tint: Color = col_bin_cyan if is_cyan else col_bin_green
			if randf() < 0.2:
				c_tint = col_bin_core

			_particles.append({
				"p": Vector2(px, py),
				"v": Vector2(vx, vy),
				"t": ch,
				"life": randf_range(0.35, 0.75),
				"max_life": 0.65,
				"size": randi_range(14, 24) if ch.length() > 2 else randi_range(16, 28),
				"col": c_tint,
			})

		# Chispas de ki rápidas
		if randf() < 0.6:
			_sparks.append({
				"p": Vector2(randf_range(-45.0, 45.0), randf_range(5.0, -185.0)),
				"v": Vector2(randf_range(-30.0, 30.0), randf_range(-460.0, -780.0)),
				"life": randf_range(0.15, 0.35),
				"len": randf_range(12.0, 32.0),
				"gold": randf() < 0.5,
			})

	# 2. Actualizar partículas binarias
	var alive_p: Array = []
	for p in _particles:
		p.p += p.v * delta
		p.life -= delta
		if p.life > 0.0:
			alive_p.append(p)
	_particles = alive_p

	# 3. Actualizar chispas
	var alive_s: Array = []
	for s in _sparks:
		s.p += s.v * delta
		s.life -= delta
		if s.life > 0.0:
			alive_s.append(s)
	_sparks = alive_s

	# 4. Rayos / descargas eléctricas estilo SSJ2 (cian / blanco de alto voltaje)
	_zap_timer -= delta
	if active and _zap_timer <= 0.0:
		_zap_timer = randf_range(0.04, 0.09)
		_zap_lines.clear()
		for z in randi_range(2, 4):
			var pts: PackedVector2Array = []
			var start_p := Vector2(randf_range(-52.0, 52.0), randf_range(0.0, -190.0))
			pts.append(start_p)
			var curr := start_p
			for seg in randi_range(3, 5):
				curr += Vector2(randf_range(-28.0, 28.0), randf_range(-24.0, -48.0))
				pts.append(curr)
			_zap_lines.append({"pts": pts, "life": 0.08, "cyan": randf() < 0.6})
	else:
		var alive_z: Array = []
		for z in _zap_lines:
			z.life -= delta
			if z.life > 0.0:
				alive_z.append(z)
		_zap_lines = alive_z

	queue_redraw()


func _draw() -> void:
	if not visible:
		return

	var font := ThemeDB.fallback_font

	# A. Sello cibernético en el suelo en perspectiva
	if active:
		if domain_mode and not _aura_404_frames.is_empty():
			AuraSpriteHelperClass.draw_aura(self, _aura_404_frames, float(Time.get_ticks_msec()) * 0.001)
			return
		if not AuraSpriteHelperClass.draw_aura(self, _aura_frames, float(Time.get_ticks_msec()) * 0.001):
			_draw_ground_seal()
			_draw_ki_flames()

	# B. Chispas de velocidad ascendente
	for s in _sparks:
		var alpha: float = clampf(s.life / 0.25, 0.0, 1.0)
		var c_sp: Color = col_flame_core if s.gold else col_bin_core
		var p1: Vector2 = s.p
		var p2: Vector2 = s.p + Vector2(0.0, s.len)
		draw_line(p1, p2, Color(c_sp, alpha * 0.9), 2.5)

	# C. Dígitos binarios ascendentes (verde / cian estilo Matrix)
	for p in _particles:
		var alpha: float = clampf(p.life / (p.max_life * 0.5), 0.0, 1.0)
		var c: Color = p.col
		c.a = alpha
		draw_string(font, p.p, p.t, HORIZONTAL_ALIGNMENT_CENTER, -1, p.size, c)

	# D. Rayos eléctricos estilo SSJ2 con doble trazo (halo cian/dorado + núcleo blanco)
	for z in _zap_lines:
		var pts: PackedVector2Array = z.pts
		if pts.size() >= 2:
			var halo_col: Color = col_zap_cyan if z.get("cyan", true) else col_flame_main
			draw_polyline(pts, Color(halo_col, 0.65), 5.5)
			draw_polyline(pts, Color.WHITE, 2.2)


func _draw_ground_seal() -> void:
	# Sello digital en el suelo girando con marcas radiales cibernéticas y anillos dorados/cian
	var pulse := (sin(_flame_phase * 0.9) + 1.0) * 0.5
	draw_set_transform(Vector2(0, 6.0), 0.0, Vector2(1.0, 0.28))
	
	# Resplandor base elíptico
	draw_circle(Vector2.ZERO, 68.0 + pulse * 12.0, Color(col_flame_deep, 0.32))
	draw_circle(Vector2.ZERO, 45.0 + pulse * 8.0, Color(col_flame_main, 0.35))
	draw_circle(Vector2.ZERO, 22.0, Color(col_flame_core, 0.55))

	# Anillos concéntricos dorados y cian
	draw_arc(Vector2.ZERO, 88.0 + pulse * 6.0, 0.0, TAU, 48, Color(col_flame_main, 0.75), 3.5)
	draw_arc(Vector2.ZERO, 72.0, 0.0, TAU, 40, Color(col_bin_cyan, 0.65), 2.2)
	draw_arc(Vector2.ZERO, 52.0, 0.0, TAU, 32, Color(col_flame_core, 0.50), 1.8)

	# 12 marcas de muescas radiales rotativas estilo matriz digital
	for i in 12:
		var ang := _seal_rot + float(i) * (TAU / 12.0)
		var d := Vector2(cos(ang), sin(ang))
		var c_tick := col_flame_core if i % 2 == 0 else col_bin_cyan
		draw_line(d * 72.0, d * 88.0, Color(c_tick, 0.8), 2.5)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_ki_flames() -> void:
	# Pilares de llamaradas de energía dorada ascendentes Super Saiyan
	var pulse := (sin(_flame_phase * 0.9) + 1.0) * 0.5
	var base_alpha := lerpf(0.55, 0.88, pulse)

	# 7 Columnas de fuego Saiyajin fluctuante
	var flame_cols: Array[float] = [-52.0, -36.0, -18.0, 0.0, 18.0, 36.0, 52.0]
	for idx in range(flame_cols.size()):
		var base_x := flame_cols[idx]
		var wave_off := float(idx) * 1.3
		var flame_h := lerpf(150.0, 260.0, 0.5 + 0.5 * sin(_flame_phase * 1.4 + wave_off))
		var max_h := flame_h * (1.1 - absf(base_x) / 75.0)

		var segs := 9
		var pts: PackedVector2Array = []
		for s in range(segs + 1):
			var t := float(s) / float(segs)
			var py := lerpf(5.0, -max_h, t)
			var px := base_x + sin(_flame_phase * 2.0 + t * 4.2 + wave_off) * (8.5 * (1.0 - t * 0.5))
			pts.append(Vector2(px, py))

		# Triple resplandor Super Saiyan: profundo ámbar + oro radiante + núcleo blanco-crema
		draw_polyline(pts, Color(col_flame_deep, base_alpha * 0.40), 16.0)
		draw_polyline(pts, Color(col_flame_main, base_alpha * 0.75), 8.0)
		draw_polyline(pts, Color(col_flame_core, base_alpha * 0.95), 2.8)
