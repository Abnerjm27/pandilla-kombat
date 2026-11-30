class_name ProfeBossAura
extends Node2D
## Aura de Jefe Final de Cristian ("El Profe"):
## Fusión Gear 5 (anillo celestial de nubes), 11 columnas de llamas SSJ con triple resplandor,
## rayos negros y carmesí de Haki del Conquistador y glifos de código binario / final boss.

var active: bool = false:
	set(v):
		active = v
		if not active and _particles.is_empty() and _sparks.is_empty() and _haki_bolts.is_empty() and _rings.is_empty():
			visible = false
		else:
			visible = true

var col_gold: Color = Color("fbbf24")
var col_blue: Color = Color("38bdf8")

const COL_CRIMSON := Color("dc2626")
const COL_EMBER := Color("ff6b00")
const COL_CREAM := Color("fef08a")
const COL_HAKI := Color(0.04, 0.01, 0.03)
const COL_CLOUD := Color(0.97, 0.99, 1.0)
const COL_CLOUD_SHADE := Color("7dd3fc")

const FLAME_COLS: Array[float] = [-88.0, -70.0, -52.0, -35.0, -18.0, 0.0, 18.0, 35.0, 52.0, 70.0, 88.0]
const CALLOUTS: Array[String] = ["</>", "{ }", "5.0", "0.0", "0101", "1010", "GIT", "ROOT", "PASS", "sudo", "PARCIAL"]

var _orbit_time: float = 0.0
var _phase: float = 0.0
var _spawn_timer: float = 0.0
var _haki_timer: float = 0.0
var _ring_timer: float = 0.0
var _particles: Array = []
var _sparks: Array = []
var _haki_bolts: Array = []
var _rings: Array = []
const AuraSpriteHelperClass = preload("res://core/combat/aura_sprite_helper.gd")
var _aura_frames: Array[Texture2D] = []


func _ready() -> void:
	visible = false
	_aura_frames = AuraSpriteHelperClass.load_frames("profe")


func _process(delta: float) -> void:
	if not active and _particles.is_empty() and _sparks.is_empty() and _haki_bolts.is_empty() and _rings.is_empty():
		visible = false
		return

	visible = true
	_orbit_time += delta * 3.0
	_phase += delta * 16.0

	if active:
		_spawn_timer += delta
		if _spawn_timer >= 0.06:
			_spawn_timer = 0.0
			var txt: String = CALLOUTS[randi() % CALLOUTS.size()]
			var is_binary := (txt in ["0101", "1010", "</>", "{ }"])
			_particles.append({
				"p": Vector2(randf_range(-92.0, 92.0), randf_range(-5.0, -190.0)),
				"v": Vector2(randf_range(-32.0, 32.0), randf_range(-230.0, -420.0)),
				"text": txt,
				"life": randf_range(0.45, 0.75),
				"max_life": 0.75,
				"col": col_blue if is_binary else (col_gold if randf() < 0.6 else COL_CREAM),
				"size": randi_range(16, 24),
			})

		if randf() < 0.65:
			_sparks.append({
				"p": Vector2(randf_range(-88.0, 88.0), randf_range(4.0, -215.0)),
				"v": Vector2(randf_range(-38.0, 38.0), randf_range(-420.0, -740.0)),
				"life": randf_range(0.16, 0.34),
				"len": randf_range(14.0, 34.0),
				"gold": randf() < 0.7,
			})

		_haki_timer -= delta
		if _haki_timer <= 0.0:
			_haki_timer = randf_range(0.04, 0.09)
			_spawn_haki_bolts()

		_ring_timer -= delta
		if _ring_timer <= 0.0:
			_ring_timer = 0.40
			_rings.append({"r": 55.0, "life": 0.55, "max_life": 0.55})

	for i in range(_particles.size() - 1, -1, -1):
		var pt: Dictionary = _particles[i]
		pt.p += pt.v * delta
		pt.life -= delta
		if pt.life <= 0.0:
			_particles.remove_at(i)

	for i in range(_sparks.size() - 1, -1, -1):
		var sp: Dictionary = _sparks[i]
		sp.p += sp.v * delta
		sp.life -= delta
		if sp.life <= 0.0:
			_sparks.remove_at(i)

	for i in range(_haki_bolts.size() - 1, -1, -1):
		var hb: Dictionary = _haki_bolts[i]
		hb.life -= delta
		if hb.life <= 0.0:
			_haki_bolts.remove_at(i)

	for i in range(_rings.size() - 1, -1, -1):
		var rg: Dictionary = _rings[i]
		rg.life -= delta
		rg.r = lerpf(185.0, 55.0, maxf(0.0, float(rg.life) / float(rg.max_life)))
		if rg.life <= 0.0:
			_rings.remove_at(i)

	queue_redraw()


func _spawn_haki_bolts() -> void:
	for _b in randi_range(3, 5):
		var pts := PackedVector2Array()
		var p := Vector2(randf_range(-118.0, 118.0), randf_range(-15.0, -230.0))
		pts.append(p)
		var dir_x := -1.0 if p.x < 0.0 else 1.0
		if randf() < 0.35:
			dir_x = randf_range(-1.0, 1.0)
		var curr := p
		var segs := randi_range(4, 6)
		for s in segs:
			curr += Vector2(dir_x * randf_range(14.0, 36.0) + randf_range(-16.0, 16.0), randf_range(-34.0, 18.0))
			curr.x = clampf(curr.x, -140.0, 140.0)
			curr.y = clampf(curr.y, -280.0, -8.0)
			pts.append(curr)
			if s == 2 and randf() < 0.5:
				var branch := PackedVector2Array([curr, curr + Vector2(randf_range(-28.0, 28.0), randf_range(-36.0, 10.0))])
				_haki_bolts.append({"pts": branch, "life": 0.10, "max_life": 0.10})
		_haki_bolts.append({"pts": pts, "life": 0.13, "max_life": 0.13})


func _draw() -> void:
	if not visible:
		return

	var font := ThemeDB.fallback_font
	if active:
		if not AuraSpriteHelperClass.draw_aura(self, _aura_frames, float(Time.get_ticks_msec()) * 0.001, 310.0, 330.0, 0.94):
			_draw_ground_seal()
			_draw_ssj_flames()
			_draw_gear5_clouds()

	_draw_shockwave_rings()
	_draw_haki_bolts()

	for sp in _sparks:
		var sa: float = clampf(float(sp.life) / 0.22, 0.0, 1.0)
		var c_sp: Color = COL_CREAM if sp.gold else Color.WHITE
		var p1: Vector2 = sp.p
		var p2: Vector2 = p1 + Vector2(0.0, float(sp.len))
		draw_line(p1, p2, Color(c_sp, sa * 0.9), 2.6)

	for pt in _particles:
		var alpha := clampf(float(pt.life) / (float(pt.max_life) * 0.65), 0.0, 1.0)
		var c: Color = pt.col
		c.a = alpha
		draw_string(font, pt.p, pt.text, HORIZONTAL_ALIGNMENT_CENTER, -1, int(pt.size), c)


func _draw_ground_seal() -> void:
	var pulse := 0.9 + 0.1 * sin(_phase)
	draw_set_transform(Vector2(0.0, 4.0), 0.0, Vector2(1.0, 0.26))
	draw_circle(Vector2.ZERO, 84.0 * pulse, Color(COL_EMBER, 0.24))
	draw_circle(Vector2.ZERO, 56.0 * pulse, Color(col_gold, 0.30))
	draw_circle(Vector2.ZERO, 30.0, Color(COL_CREAM, 0.45))
	draw_arc(Vector2.ZERO, 160.0, 0.0, TAU, 48, Color(COL_CRIMSON, 0.65), 3.5)
	draw_arc(Vector2.ZERO, 138.0 * pulse, 0.0, TAU, 48, Color(col_gold, 0.85), 4.5)
	draw_arc(Vector2.ZERO, 98.0, 0.0, TAU, 36, Color(col_blue, 0.70), 2.8)
	for i in 12:
		var ang := _orbit_time * 0.8 + float(i) * (TAU / 12.0)
		var d := Vector2(cos(ang), sin(ang))
		var col_tick := COL_CREAM if i % 2 == 0 else COL_CRIMSON
		draw_line(d * 138.0, d * 160.0, Color(col_tick, 0.82), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_shockwave_rings() -> void:
	if _rings.is_empty():
		return
	draw_set_transform(Vector2(0.0, 4.0), 0.0, Vector2(1.0, 0.26))
	for rg in _rings:
		var a := clampf(float(rg.life) / float(rg.max_life), 0.0, 1.0)
		draw_arc(Vector2.ZERO, float(rg.r), 0.0, TAU, 40, Color(COL_CREAM, a * 0.80), 3.5)
		draw_arc(Vector2.ZERO, float(rg.r) * 0.86, 0.0, TAU, 36, Color(COL_CRIMSON, a * 0.60), 2.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_ssj_flames() -> void:
	# 11 Columnas de llamaradas SSJ con triple resplandor
	var pulse := (sin(_phase * 0.85) + 1.0) * 0.5
	var base_alpha := lerpf(0.75, 1.0, pulse)
	for idx in range(FLAME_COLS.size()):
		var bx := FLAME_COLS[idx]
		var wave_off := float(idx) * 1.15
		var center_bias := 1.0 - absf(bx) / 135.0
		var max_h := lerpf(185.0, 305.0, 0.5 + 0.5 * sin(_phase * 1.35 + wave_off)) * center_bias
		var segs := 9
		var pts := PackedVector2Array()
		for s in range(segs + 1):
			var t := float(s) / float(segs)
			var py := lerpf(4.0, -max_h, t)
			var sway := sin(_phase * 2.1 + t * 4.5 + wave_off) * (10.0 * (1.0 - t * 0.45))
			pts.append(Vector2(bx * (1.0 - t * 0.18) + sway, py))
		draw_polyline(pts, Color(COL_CRIMSON, 0.26 * base_alpha), 24.0)
		draw_polyline(pts, Color(col_gold, 0.60 * base_alpha), 12.0)
		draw_polyline(pts, Color(COL_CREAM, 0.88 * base_alpha), 4.5)


func _draw_gear5_clouds() -> void:
	# Anillo celestial de nubes flotantes estilo Gear 5 (hagoromo)
	for j in 6:
		var ang := _orbit_time * 0.75 + float(j) * (TAU / 6.0)
		var rx := lerpf(80.0, 118.0, 0.5 + 0.5 * sin(float(j) * 1.9 + _orbit_time * 0.5))
		var cx := cos(ang) * rx
		var cy := -152.0 + sin(ang * 1.4 + float(j)) * 80.0
		var bob := sin(_phase * 0.4 + float(j) * 1.2) * 5.0
		var pos := Vector2(cx, clampf(cy + bob, -238.0, -62.0))
		var r0 := 12.0 + 3.0 * sin(float(j) + _orbit_time)

		# Sombra suave celeste + trío de círculos blancos algodonosos
		draw_circle(pos + Vector2(2.0, 3.0), r0 + 3.0, Color(COL_CLOUD_SHADE, 0.40))
		draw_circle(pos + Vector2(-r0 * 0.65, 2.5), r0 * 0.78, Color(COL_CLOUD, 0.78))
		draw_circle(pos + Vector2(r0 * 0.65, 2.0), r0 * 0.75, Color(COL_CLOUD, 0.78))
		draw_circle(pos, r0, Color(COL_CLOUD, 0.85))


func _draw_haki_bolts() -> void:
	# Rayos negros y carmesí de Haki del Conquistador (gruesos, violentos y con núcleo negro azabache)
	for hb in _haki_bolts:
		var pts: PackedVector2Array = hb.pts
		if pts.size() < 2:
			continue
		var a := clampf(float(hb.life) / float(hb.max_life), 0.0, 1.0)
		draw_polyline(pts, Color(COL_CRIMSON, a * 0.95), 9.0)
		draw_polyline(pts, Color(COL_HAKI, a), 4.5)
		draw_polyline(pts, Color.WHITE, 1.5)
