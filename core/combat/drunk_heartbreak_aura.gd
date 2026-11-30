class_name DrunkHeartbreakAura
extends Node2D
## Aura personalizada de Cetina ("El Virgen Borracho"):
## Bruma borracha neón magenta/violeta (con draw_polyline), siluetas brillantes de botellas de cerveza,
## iconos flotantes de corazón roto ('💔') y efervescencia de burbujas.

var active: bool = false:
	set(v):
		active = v
		if not active and _particles.is_empty() and _bubbles.is_empty():
			visible = false
		else:
			visible = true

var col_purple_deep: Color = Color("4c1d95")
var col_purple: Color = Color("7c3aed")
var col_magenta: Color = Color("ec4899")
var col_pink: Color = Color("fb7185")
var col_amber: Color = Color("f59e0b")
var col_foam: Color = Color("fef3c7")

var _orbit_time: float = 0.0
var _phase: float = 0.0
var _spawn_timer: float = 0.0
var _particles: Array = []
var _bubbles: Array = []
var _vortex_frames: Array[Texture2D] = []
var _bottle_tex: Texture2D = null
const AuraSpriteHelperClass = preload("res://core/combat/aura_sprite_helper.gd")
var _aura_frames: Array[Texture2D] = []
var _domain_aura_frames: Array[Texture2D] = []
var domain_mode: bool = false


func _ready() -> void:
	visible = false
	_aura_frames = AuraSpriteHelperClass.load_frames("cetina")
	for i in 8:
		var dp := "res://assets/vfx/cetina/domain_aura_%02d.png" % i
		if ResourceLoader.exists(dp):
			_domain_aura_frames.append(load(dp) as Texture2D)
	for i in 4:
		var vp := "res://assets/vfx/cetina/vortex_%02d.png" % i
		if ResourceLoader.exists(vp):
			_vortex_frames.append(load(vp) as Texture2D)
	if ResourceLoader.exists("res://assets/vfx/cetina/bottle_00.png"):
		_bottle_tex = load("res://assets/vfx/cetina/bottle_00.png") as Texture2D


func _process(delta: float) -> void:
	if not active and _particles.is_empty() and _bubbles.is_empty():
		visible = false
		return

	visible = true
	_orbit_time += delta * 2.8
	_phase += delta * 13.0

	if active:
		_spawn_timer += delta
		if _spawn_timer >= 0.075:
			_spawn_timer = 0.0
			var callouts: Array[String] = [
				"💔", "¡HIP!", "¿POR QUÉ?", "VISTO ✓✓", "¡SALUD!", "🍺", "💔", "TUSA", "💔"
			]
			var txt: String = callouts[randi() % callouts.size()]
			var is_heart := (txt == "💔")

			_particles.append({
				"p": Vector2(randf_range(-76.0, 76.0), randf_range(0.0, -145.0)),
				"v": Vector2(randf_range(-36.0, 36.0), randf_range(-190.0, -350.0)),
				"text": txt,
				"life": randf_range(0.45, 0.75),
				"max_life": 0.75,
				"col": col_magenta if is_heart else (col_pink if randf() < 0.5 else col_amber),
				"size": 24 if is_heart else randi_range(16, 22),
				"is_heart": is_heart,
			})

			# Efervescencia de burbujas flotantes
			for b in randi_range(1, 2):
				_bubbles.append({
					"p": Vector2(randf_range(-70.0, 70.0), randf_range(5.0, -95.0)),
					"v": Vector2(randf_range(-30.0, 30.0), randf_range(-150.0, -290.0)),
					"r": randf_range(4.0, 11.0),
					"life": randf_range(0.45, 0.85),
					"max_life": 0.85,
					"phase": randf() * TAU,
				})

	var alive_p: Array = []
	for p in _particles:
		p.p += p.v * delta
		p.p.x += sin(_phase + float(p.life) * 8.0) * 18.0 * delta
		p.life -= delta
		if p.life > 0.0:
			alive_p.append(p)
	_particles = alive_p

	var alive_b: Array = []
	for b in _bubbles:
		b.p += b.v * delta
		b.p.x += sin(_phase * 0.8 + float(b.phase)) * 22.0 * delta
		b.life -= delta
		if b.life > 0.0:
			alive_b.append(b)
	_bubbles = alive_b

	queue_redraw()


func _draw() -> void:
	if not visible:
		return

	var font := ThemeDB.fallback_font

	if active:
		if domain_mode and not _domain_aura_frames.is_empty():
			AuraSpriteHelperClass.draw_aura(self, _domain_aura_frames, float(Time.get_ticks_msec()) * 0.001)
			return
		if not AuraSpriteHelperClass.draw_aura(self, _aura_frames, float(Time.get_ticks_msec()) * 0.001):
			# 1. Vórtice de cantina ámbar/morado animado en el suelo
			_draw_cantina_vortex()

			# 2. Bruma borracha neón magenta/violeta ondulante (usando draw_polyline sin triangulación)
			_draw_drunken_haze()

		# 3. 4 botellas de cerveza brillantes en órbita tambaleante
		_draw_orbiting_beer_bottles()

	# 4. Efervescencia de burbujas ascendentes
	for b in _bubbles:
		var ba: float = clampf(float(b.life) / (float(b.max_life) * 0.45), 0.0, 1.0)
		var r: float = float(b.r)
		draw_circle(b.p, r, Color(col_amber, ba * 0.35))
		draw_arc(b.p, r, 0.0, TAU, 16, Color(col_foam, ba * 0.85), 2.0)
		# Destello de brillo especular
		draw_circle(b.p + Vector2(-r * 0.3, -r * 0.3), maxf(1.0, r * 0.25), Color(1.0, 1.0, 1.0, ba * 0.9))

	# 5. Iconos de corazón roto ('💔') y lamentos flotantes
	for p in _particles:
		var pa: float = clampf(float(p.life) / (float(p.max_life) * 0.45), 0.0, 1.0)
		if p.get("is_heart", false):
			# Resplandor magenta alrededor del corazón roto
			draw_circle(p.p + Vector2(0, -6), 15.0, Color(col_magenta, pa * 0.28))
		draw_string(font, p.p, p.text, HORIZONTAL_ALIGNMENT_CENTER, -1, int(p.size), Color(p.col, pa))


func _draw_cantina_vortex() -> void:
	draw_set_transform(Vector2(0, 6), 0.0, Vector2(1.0, 0.28))
	if not _vortex_frames.is_empty():
		var vtex: Texture2D = _vortex_frames[int(_orbit_time * 3.5) % _vortex_frames.size()]
		var vsz: float = 350.0 + sin(_phase * 0.4) * 14.0
		draw_set_transform(Vector2(0, 6), _orbit_time * 0.5, Vector2(1.0, 0.28))
		draw_texture_rect(vtex, Rect2(-vsz * 0.5, -vsz * 0.5, vsz, vsz), false, Color(1, 0.8, 0.95, 0.88))
	else:
		draw_circle(Vector2.ZERO, 130.0, Color(col_purple_deep, 0.32))
	draw_set_transform(Vector2(0, 6), 0.0, Vector2(1.0, 0.28))
	draw_arc(Vector2.ZERO, 132.0, 0.0, TAU, 44, Color(col_magenta, 0.80), 4.5)
	draw_arc(Vector2.ZERO, 110.0, 0.0, TAU, 40, Color(col_amber, 0.75), 3.5)
	draw_arc(Vector2.ZERO, 84.0, 0.0, TAU, 32, Color(col_pink, 0.60), 2.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_drunken_haze() -> void:
	# Bruma borracha fluctuante y tambaleante usando draw_polyline
	var pulse := (sin(_phase * 0.85) + 1.0) * 0.5
	var base_alpha := lerpf(0.50, 0.82, pulse)
	var cols_x: Array[float] = [-54.0, -36.0, -18.0, 0.0, 18.0, 36.0, 54.0]

	for idx in range(cols_x.size()):
		var base_x := cols_x[idx]
		var wave_off := float(idx) * 1.3
		var flame_h := lerpf(150.0, 245.0, 0.5 + 0.5 * sin(_phase * 1.2 + wave_off))
		var max_h := flame_h * (1.1 - absf(base_x) / 78.0)

		var segs := 10
		var pts: PackedVector2Array = []
		for s in range(segs + 1):
			var t := float(s) / float(segs)
			var py := lerpf(6.0, -max_h, t)
			# Tambaleo ebrio sinusoidal irregular
			var sway := sin(_orbit_time * 2.0 + t * 2.5) * 12.0
			var wave := sin(_phase * 1.6 + t * 4.0 + wave_off) * (8.5 * (1.0 - t * 0.4))
			pts.append(Vector2(base_x + sway + wave, py))

		# Triple polyline resplandor neón magenta / violeta
		draw_polyline(pts, Color(col_purple_deep, base_alpha * 0.40), 18.0)
		draw_polyline(pts, Color(col_purple, base_alpha * 0.65), 10.0)
		draw_polyline(pts, Color(col_magenta, base_alpha * 0.85), 5.0)
		draw_polyline(pts, Color(col_pink, base_alpha * 0.95), 2.0)


func _draw_orbiting_beer_bottles() -> void:
	for k in 4:
		var ang: float = _orbit_time + float(k) * (TAU / 4.0)
		var ox: float = cos(ang) * 108.0
		var oy: float = -102.0 + sin(ang) * 32.0
		var pos := Vector2(ox, oy)
		var wobble: float = sin(_orbit_time * 2.5 + float(k)) * 0.25

		# Resplandor aureola de la botella
		draw_circle(pos, 22.0, Color(col_magenta if k % 2 == 0 else col_amber, 0.32))

		draw_set_transform(pos, _orbit_time * 2.2 + float(k) + wobble, Vector2.ONE)
		if _bottle_tex != null:
			draw_texture_rect(_bottle_tex, Rect2(-22, -22, 44, 44), false)
		else:
			# Silueta brillante de botella de cerveza (cuerpo dorado, cuello verde, espuma)
			draw_rect(Rect2(-8, -14, 16, 26), Color("15803d"))
			draw_rect(Rect2(-6, -10, 12, 20), Color(col_amber, 0.9))
			draw_rect(Rect2(-4, -22, 8, 10), Color("22c55e"))
			draw_rect(Rect2(-5, -24, 10, 4), Color(col_foam, 0.95))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
