class_name FuryDealerAura
extends Node2D
## Aura personalizada de David ("Fury of the Dealer"):
## Llamaradas ardientes carmesí y naranja de dealer (con draw_polyline),
## fichas y cartas de póker en órbita, y arcos eléctricos estilo SSJ2.

var active: bool = false:
	set(v):
		active = v
		if not active and _particles.is_empty() and _chips.is_empty() and _zaps.is_empty():
			visible = false
		else:
			visible = true

var col_crimson_deep: Color = Color("991b1b")
var col_crimson: Color = Color("dc2626")
var col_ember: Color = Color("ea580c")
var col_gold: Color = Color("ffbe0b")
var col_core: Color = Color("fef08a")

var _orbit_time: float = 0.0
var _flame_phase: float = 0.0
var _spawn_timer: float = 0.0
var _zap_timer: float = 0.0
var _particles: Array = []
var _chips: Array = []
var _zaps: Array = []

var _tex_chip: Texture2D
var _tex_vortex: Texture2D
var _tex_cards: Array[Texture2D] = []
const AuraSpriteHelperClass = preload("res://core/combat/aura_sprite_helper.gd")
var _aura_frames: Array[Texture2D] = []
var _infernal_aura_frames: Array[Texture2D] = []
var domain_mode: bool = false


func _ready() -> void:
	visible = false
	_aura_frames = AuraSpriteHelperClass.load_frames("moto")
	for i in 8:
		var ip := "res://assets/vfx/moto/aura_infernal_%02d.png" % i
		if ResourceLoader.exists(ip):
			_infernal_aura_frames.append(load(ip) as Texture2D)
	if ResourceLoader.exists("res://assets/vfx/cards/casino_chip.png"):
		_tex_chip = load("res://assets/vfx/cards/casino_chip.png") as Texture2D
	if ResourceLoader.exists("res://assets/vfx/cards/casino_vortex.png"):
		_tex_vortex = load("res://assets/vfx/cards/casino_vortex.png") as Texture2D
	for p in [
		"res://assets/vfx/cards/card_as.png",
		"res://assets/vfx/cards/card_10s.png",
		"res://assets/vfx/cards/card_6h.png",
	]:
		if ResourceLoader.exists(p):
			_tex_cards.append(load(p) as Texture2D)


func _process(delta: float) -> void:
	if not active and _particles.is_empty() and _chips.is_empty() and _zaps.is_empty():
		visible = false
		return

	visible = true
	_orbit_time += delta * 3.6
	_flame_phase += delta * 16.0

	if active:
		_spawn_timer += delta
		if _spawn_timer >= 0.06:
			_spawn_timer = 0.0
			var callouts: Array[String] = [
				"ALL IN!", "FURIA", "¿TIENES MOTO?", "¡A PURO PIQUE!",
				"ROYAL", "21!", "♠", "♦", "ALL IN!"
			]
			var txt: String = callouts[randi() % callouts.size()]
			_particles.append({
				"p": Vector2(randf_range(-64.0, 64.0), randf_range(5.0, -145.0)),
				"v": Vector2(randf_range(-24.0, 24.0), randf_range(-250.0, -450.0)),
				"text": txt,
				"life": randf_range(0.35, 0.65),
				"max_life": 0.65,
				"col": col_gold if randf() < 0.55 else col_crimson,
				"size": randi_range(15, 22),
			})

			_chips.append({
				"p": Vector2(randf_range(-58.0, 58.0), randf_range(4.0, -115.0)),
				"v": Vector2(randf_range(-34.0, 34.0), randf_range(-260.0, -480.0)),
				"life": randf_range(0.38, 0.72),
				"max_life": 0.72,
				"rot": randf() * TAU,
				"rot_v": randf_range(-14.0, 14.0),
				"scale": randf_range(0.06, 0.10),
			})

		_zap_timer -= delta
		if _zap_timer <= 0.0:
			_zap_timer = randf_range(0.06, 0.12)
			var pts: PackedVector2Array = PackedVector2Array()
			var zx: float = randf_range(-95.0, 95.0)
			var zy: float = randf_range(-230.0, -10.0)
			pts.append(Vector2(zx, zy))
			for s in randi_range(3, 5):
				zx += randf_range(-24.0, 24.0)
				zy += randf_range(-35.0, -15.0)
				pts.append(Vector2(zx, zy))
			_zaps.append({"pts": pts, "life": 0.13})

	var alive_p: Array = []
	for p in _particles:
		p.p += p.v * delta
		p.life -= delta
		if p.life > 0.0:
			alive_p.append(p)
	_particles = alive_p

	var alive_c: Array = []
	for c in _chips:
		c.p += c.v * delta
		c.rot += c.rot_v * delta
		c.life -= delta
		if c.life > 0.0:
			alive_c.append(c)
	_chips = alive_c

	var alive_z: Array = []
	for z in _zaps:
		z.life -= delta
		if z.life > 0.0:
			alive_z.append(z)
	_zaps = alive_z

	queue_redraw()


func _draw() -> void:
	if not visible:
		return

	var font := ThemeDB.fallback_font

	if active:
		if domain_mode and not _infernal_aura_frames.is_empty():
			AuraSpriteHelperClass.draw_aura(self, _infernal_aura_frames, float(Time.get_ticks_msec()) * 0.001, 315.0, 275.0, 0.92, 34.0)
			return
		if not AuraSpriteHelperClass.draw_aura(self, _aura_frames, float(Time.get_ticks_msec()) * 0.001):
			# 1. Vórtice dorado/carmesí ardiente en el suelo en perspectiva
			_draw_floor_vortex()

			# 2. Pilares de llamas de dealer carmesí y naranja (usando draw_polyline sin triangulación)
			_draw_dealer_flame_pillars()

		# 3. Fichas y cartas reales en órbita amplia alrededor de David
		_draw_orbiting_chips_and_cards()

	# 4. Rayos eléctricos dorado-naranja estilo SSJ2
	for z in _zaps:
		var za: float = clampf(float(z.life) / 0.13, 0.0, 1.0)
		draw_polyline(z.pts, Color(col_crimson, za * 0.5), 7.0)
		draw_polyline(z.pts, Color(col_ember, za * 0.85), 4.0)
		draw_polyline(z.pts, Color(col_core, za), 1.8)

	# 5. Fichas ascendentes
	for c in _chips:
		var alpha := clampf(c.life / (c.max_life * 0.4), 0.0, 1.0)
		draw_set_transform(c.p, c.rot, Vector2.ONE)
		if _tex_chip != null:
			var sz := 340.0 * float(c.scale)
			draw_circle(Vector2.ZERO, sz * 0.45, Color(col_gold, alpha * 0.3))
			draw_texture_rect(_tex_chip, Rect2(-sz * 0.5, -sz * 0.5, sz, sz), false, Color(1, 1, 1, alpha))
		else:
			draw_circle(Vector2.ZERO, 12.0, Color(col_gold, alpha))
			draw_arc(Vector2.ZERO, 12.0, 0.0, TAU, 16, Color(col_crimson, alpha), 2.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 6. Textos y símbolos flotantes de furia
	for p in _particles:
		var alpha := clampf(p.life / (p.max_life * 0.45), 0.0, 1.0)
		draw_string(font, p.p, p.text, HORIZONTAL_ALIGNMENT_CENTER, -1, p.size, Color(p.col, alpha))


func _draw_floor_vortex() -> void:
	draw_set_transform(Vector2(0, 6), 0.0, Vector2(1.0, 0.28))
	if _tex_vortex != null:
		var vsz: float = 360.0 + sin(_flame_phase * 0.45) * 16.0
		draw_set_transform(Vector2(0, 6), _orbit_time * 0.55, Vector2(1.0, 0.28))
		draw_texture_rect(_tex_vortex, Rect2(-vsz * 0.5, -vsz * 0.5, vsz, vsz), false, Color(1.0, 0.65, 0.15, 0.82))
	draw_set_transform(Vector2(0, 6), 0.0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, 90.0, Color(col_crimson_deep, 0.35))
	draw_arc(Vector2.ZERO, 136.0, 0.0, TAU, 44, Color(col_gold, 0.85), 4.5)
	draw_arc(Vector2.ZERO, 160.0, 0.0, TAU, 44, Color(col_crimson, 0.70), 3.5)
	draw_arc(Vector2.ZERO, 100.0, -_orbit_time, TAU - _orbit_time, 32, Color(col_ember, 0.65), 2.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_dealer_flame_pillars() -> void:
	# 7 Columnas de fuego fluctuantes usando estrictamente draw_polyline
	var pulse := (sin(_flame_phase * 0.8) + 1.0) * 0.5
	var base_alpha := lerpf(0.55, 0.90, pulse)
	var cols_x: Array[float] = [-52.0, -34.0, -16.0, 0.0, 16.0, 34.0, 52.0]

	for idx in range(cols_x.size()):
		var base_x := cols_x[idx]
		var wave_off := float(idx) * 1.2
		var flame_h := lerpf(155.0, 255.0, 0.5 + 0.5 * sin(_flame_phase * 1.25 + wave_off))
		var max_h := flame_h * (1.1 - absf(base_x) / 75.0)

		var segs := 9
		var pts: PackedVector2Array = []
		for s in range(segs + 1):
			var t := float(s) / float(segs)
			var py := lerpf(6.0, -max_h, t)
			var px := base_x + sin(_flame_phase * 1.9 + t * 3.8 + wave_off) * (8.0 * (1.0 - t * 0.5))
			pts.append(Vector2(px, py))

		# Triple polyline resplandor: Carmesí oscuro + Naranja fuego + Núcleo oro/crema
		draw_polyline(pts, Color(col_crimson_deep, base_alpha * 0.45), 18.0)
		draw_polyline(pts, Color(col_crimson, base_alpha * 0.65), 11.0)
		draw_polyline(pts, Color(col_ember, base_alpha * 0.85), 5.5)
		draw_polyline(pts, Color(col_core, base_alpha * 0.95), 2.2)


func _draw_orbiting_chips_and_cards() -> void:
	for i in 4:
		var ang: float = _orbit_time + float(i) * (TAU / 4.0)
		var pos := Vector2(cos(ang) * 110.0, -105.0 + sin(ang) * 32.0)
		var sc: float = 0.88 + 0.26 * sin(ang)

		# Resplandor ígneo detrás de cada naipe/ficha
		draw_circle(pos, 24.0 * sc, Color(col_crimson if i % 2 == 1 else col_gold, 0.35))

		if i % 2 == 0 and _tex_chip != null:
			draw_set_transform(pos, _orbit_time * 2.5 + float(i), Vector2(sc, sc))
			draw_texture_rect(_tex_chip, Rect2(-21, -21, 42, 42), false)
		elif not _tex_cards.is_empty():
			var ctex: Texture2D = _tex_cards[i % _tex_cards.size()]
			draw_set_transform(pos, sin(ang) * 0.35, Vector2(sc, sc))
			draw_texture_rect(ctex, Rect2(-18, -26, 36, 52), false)
		else:
			# Fallback vectorial estilizado
			draw_circle(pos, 16.0 * sc, Color(col_gold, 0.9))
			draw_arc(pos, 16.0 * sc, 0.0, TAU, 16, Color(col_crimson, 0.9), 2.5)

		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
