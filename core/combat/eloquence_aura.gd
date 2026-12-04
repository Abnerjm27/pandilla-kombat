class_name EloquenceAura
extends Node2D
## Aura personalizada de Miguel ("La Última Palabra"): vórtice azul Francia y dorado en el suelo,
## emblemas de micrófono dorado en órbita, llamaradas y frases/comillas ascendentes.

var active: bool = false:
	set(v):
		active = v
		if not active and _particles.is_empty() and _emblems.is_empty():
			visible = false
		else:
			visible = true

var col_blue: Color = Color("2563eb")
var col_gold: Color = Color("ffd166")
var col_red: Color = Color("ef4444")

var _orbit_time: float = 0.0
var _phase: float = 0.0
var _spawn_timer: float = 0.0
var _particles: Array = []
var _emblems: Array = []

var _tex_vortex: Texture2D
var _tex_mic: Texture2D
const AuraSpriteHelperClass = preload("res://core/combat/aura_sprite_helper.gd")
var _aura_frames: Array[Texture2D] = []
var _domain_aura_frames: Array[Texture2D] = []
var domain_mode: bool = false


func _ready() -> void:
	visible = false
	_aura_frames = AuraSpriteHelperClass.load_frames("eloquence")
	for i in 8:
		var dp := "res://assets/vfx/miguel/domain_aura_%02d.png" % i
		if ResourceLoader.exists(dp):
			_domain_aura_frames.append(load(dp) as Texture2D)
	if ResourceLoader.exists("res://assets/vfx/eloquence/eloquence_vortex.png"):
		_tex_vortex = load("res://assets/vfx/eloquence/eloquence_vortex.png") as Texture2D
	if ResourceLoader.exists("res://assets/vfx/eloquence/gold_mic_emblem.png"):
		_tex_mic = load("res://assets/vfx/eloquence/gold_mic_emblem.png") as Texture2D


func _process(delta: float) -> void:
	if not active and _particles.is_empty() and _emblems.is_empty():
		visible = false
		return

	visible = true
	_orbit_time += delta * 3.1
	_phase += delta * 14.0

	if active:
		_spawn_timer += delta
		if _spawn_timer >= 0.075:
			_spawn_timer = 0.0
			var words := ["“...”", "¡LABIA!", "AMOR", "¡CRÉEME!", "PUNTO 1", "★"]
			var txt: String = words[randi() % words.size()]
			_particles.append({
				"p": Vector2(randf_range(-60.0, 60.0), randf_range(5.0, -140.0)),
				"v": Vector2(randf_range(-20.0, 20.0), randf_range(-220.0, -400.0)),
				"text": txt,
				"life": randf_range(0.38, 0.70),
				"max_life": 0.70,
				"col": col_gold if randf() < 0.6 else Color("93c5fd"),
				"size": randi_range(14, 20),
			})
			if _tex_mic != null:
				_emblems.append({
					"p": Vector2(randf_range(-56.0, 56.0), randf_range(4.0, -105.0)),
					"v": Vector2(randf_range(-28.0, 28.0), randf_range(-230.0, -420.0)),
					"life": randf_range(0.38, 0.72),
					"max_life": 0.72,
					"rot": randf_range(-0.35, 0.35),
					"rot_v": randf_range(-3.0, 3.0),
					"scale": randf_range(0.11, 0.16),
				})

	var alive_p: Array = []
	for p in _particles:
		p.p += p.v * delta
		p.life -= delta
		if p.life > 0.0:
			alive_p.append(p)
	_particles = alive_p

	var alive_e: Array = []
	for e in _emblems:
		e.p += e.v * delta
		e.rot += e.rot_v * delta
		e.life -= delta
		if e.life > 0.0:
			alive_e.append(e)
	_emblems = alive_e
	queue_redraw()


func _draw() -> void:
	if not visible:
		return

	var font := ThemeDB.fallback_font

	if active:
		if domain_mode and not _domain_aura_frames.is_empty():
			AuraSpriteHelperClass.draw_aura(self, _domain_aura_frames, float(Time.get_ticks_msec()) * 0.001)
			return
		if AuraSpriteHelperClass.draw_aura(self, _aura_frames, float(Time.get_ticks_msec()) * 0.001):
			return
		# Vórtice de elocuencia girando bajo los pies
		elif _tex_vortex != null:
			draw_set_transform_matrix(Transform2D(0.0, Vector2(1.0, 0.28), 0.0, Vector2(0, 6)) * Transform2D(_orbit_time * 0.65, Vector2.ZERO))
			var vsz := Vector2(260.0, 260.0)
			draw_texture_rect(_tex_vortex, Rect2(-vsz * 0.5, vsz), false, Color(1.0, 1.0, 1.0, 0.85))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_set_transform(Vector2(0, 6), 0.0, Vector2(1.0, 0.28))
			var r_p := 88.0 + sin(_phase * 0.5) * 10.0
			draw_arc(Vector2.ZERO, r_p, 0.0, TAU, 40, Color(col_gold, 0.75), 4.0)
			draw_arc(Vector2.ZERO, r_p + 20.0, 0.0, TAU, 40, Color(col_blue, 0.60), 3.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Llamaradas azul Francia y doradas
		for layer in 2:
			var pts: PackedVector2Array = []
			var w_base := 74.0 if layer == 0 else 52.0
			var h_base := 220.0 if layer == 0 else 184.0
			var segs := 14
			for i in range(segs + 1):
				var t := float(i) / float(segs)
				var ang := t * PI
				var wave := sin(_phase * (1.1 if layer == 0 else 1.6) + float(i) * 1.3) * 13.0
				pts.append(Vector2(cos(ang) * w_base + wave * 0.45, -sin(ang) * h_base - absf(wave) * 0.7 + 10.0))
			var col := Color(col_blue, 0.30) if layer == 0 else Color(col_gold, 0.28)
			if pts.size() >= 3:
				draw_colored_polygon(pts, col)

		# 4 emblemas de micrófono en órbita
		if _tex_mic != null:
			for k in 4:
				var ang := _orbit_time + float(k) * (TAU / 4.0)
				var ox := cos(ang) * 76.0
				var oy := -86.0 + sin(ang) * 26.0
				var depth := 0.72 + 0.28 * sin(ang)
				var msz := Vector2(36.0, 36.0) * depth
				draw_texture_rect(_tex_mic, Rect2(Vector2(ox, oy) - msz * 0.5, msz), false, Color(1.0, 1.0, 1.0, 0.75 + 0.25 * depth))

	# Emblemas ascendentes
	if _tex_mic != null:
		for e in _emblems:
			var alpha := clampf(e.life / (e.max_life * 0.45), 0.0, 1.0)
			var sz: Vector2 = _tex_mic.get_size() * float(e.scale)
			draw_set_transform(e.p, e.rot, Vector2.ONE)
			draw_texture_rect(_tex_mic, Rect2(-sz * 0.5, sz), false, Color(1.0, 1.0, 1.0, alpha * 0.85))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Frases doradas/azules ascendentes
	for p in _particles:
		var alpha := clampf(p.life / (p.max_life * 0.45), 0.0, 1.0)
		draw_string(font, p.p, p.text, HORIZONTAL_ALIGNMENT_CENTER, -1, p.size, Color(p.col, alpha))
