class_name CardGamblerAura
extends Node2D
## Aura de cartas, fichas de casino y vórtice arcano para la Expansión de Dominio de Juls ("Mesa Final").
## Vórtice de naipes brillantes (10♠, 6♥, A♠), runas flotantes doradas del número '16' y palos de póker (♠ ♥ ♦ ♣).

var active: bool = false:
	set(v):
		active = v
		if not active and _particles.is_empty() and _chips.is_empty():
			visible = false
		else:
			visible = true

var col_ruby: Color = Color("e63946")
var col_gold: Color = Color("ffd166")
var col_amber: Color = Color("f59e0b")
var col_dark_purple: Color = Color("2b1055")
var col_cyan_glow: Color = Color("38bdf8")

var _orbit_time: float = 0.0
var _flame_phase: float = 0.0
var _particles: Array = []
var _chips: Array = []
var _spawn_timer: float = 0.0

var _tex_cards: Array[Texture2D] = []
var _tex_back: Texture2D
var _tex_chip: Texture2D
var _tex_vortex: Texture2D
const AuraSpriteHelperClass = preload("res://core/combat/aura_sprite_helper.gd")
var _aura_frames: Array[Texture2D] = []

const CARD_PATHS := [
	"res://assets/vfx/cards/card_10s.png",
	"res://assets/vfx/cards/card_6h.png",
	"res://assets/vfx/cards/card_9d.png",
	"res://assets/vfx/cards/card_7c.png",
	"res://assets/vfx/cards/card_as.png",
]


func _ready() -> void:
	visible = false
	_aura_frames = AuraSpriteHelperClass.load_frames("cards")
	for p in CARD_PATHS:
		if ResourceLoader.exists(p):
			_tex_cards.append(load(p) as Texture2D)
	if ResourceLoader.exists("res://assets/vfx/cards/card_back.png"):
		_tex_back = load("res://assets/vfx/cards/card_back.png") as Texture2D
	if ResourceLoader.exists("res://assets/vfx/cards/casino_chip.png"):
		_tex_chip = load("res://assets/vfx/cards/casino_chip.png") as Texture2D
	if ResourceLoader.exists("res://assets/vfx/cards/casino_vortex.png"):
		_tex_vortex = load("res://assets/vfx/cards/casino_vortex.png") as Texture2D


func _process(delta: float) -> void:
	if not active and _particles.is_empty() and _chips.is_empty():
		visible = false
		return

	visible = true
	_orbit_time += delta * 2.8
	_flame_phase += delta * 14.0

	if active:
		_spawn_timer += delta
		if _spawn_timer >= 0.07:
			_spawn_timer = 0.0
			# Palos de baraja y runas doradas del número 16
			var symbols := [
				"16", "★ 16 ★", "10+6=16", "9+7=16", "¡16!", "BLACKJACK 16",
				"♠", "♥", "♦", "♣", "♠", "♥"
			]
			var sym: String = symbols[randi() % symbols.size()]
			var is_num_16 := ("16" in sym)
			var is_red_suit := (sym == "♥" or sym == "♦")
			var p_col := col_gold if is_num_16 else (col_ruby if is_red_suit else Color.WHITE)

			_particles.append({
				"p": Vector2(randf_range(-68.0, 68.0), randf_range(5.0, -145.0)),
				"v": Vector2(randf_range(-22.0, 22.0), randf_range(-210.0, -380.0)),
				"text": sym,
				"life": randf_range(0.45, 0.75),
				"max_life": 0.75,
				"col": p_col,
				"is_16": is_num_16,
				"size": 18 if is_num_16 else randi_range(16, 24),
			})

			# Fichas de casino flotantes y rotativas
			if randf() < 0.5:
				_chips.append({
					"p": Vector2(randf_range(-60.0, 60.0), randf_range(0.0, -125.0)),
					"v": Vector2(randf_range(-30.0, 30.0), randf_range(-220.0, -420.0)),
					"life": randf_range(0.40, 0.70),
					"max_life": 0.70,
					"rot": randf() * TAU,
					"rot_v": randf_range(-12.0, 12.0),
					"scale": randf_range(0.065, 0.105),
				})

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

	queue_redraw()


func _draw() -> void:
	if not visible:
		return

	var font := ThemeDB.fallback_font

	if active:
		if not AuraSpriteHelperClass.draw_aura(self, _aura_frames, float(Time.get_ticks_msec()) * 0.001):
			_draw_vortex_base()
			_draw_casino_flames()
		_draw_card_fan()
		_draw_orbiting_cards()

	# Fichas de casino giratorias con halo dorado
	for c in _chips:
		var alpha: float = clampf(c.life / (c.max_life * 0.4), 0.0, 1.0)
		if _tex_chip != null:
			draw_set_transform(c.p, c.rot, Vector2(c.scale, c.scale))
			var sz := _tex_chip.get_size()
			draw_circle(Vector2.ZERO, sz.x * 0.45, Color(col_gold, alpha * 0.35))
			draw_texture(_tex_chip, -sz * 0.5, Color(1, 1, 1, alpha))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_circle(c.p, 10.0, Color(col_gold, alpha * 0.85))
			draw_arc(c.p, 10.0, 0.0, TAU, 16, Color(col_ruby, alpha), 2.0)

	# Partículas de runas doradas '16' y palos de póker (♠ ♥ ♦ ♣)
	for p in _particles:
		var alpha: float = clampf(p.life / (p.max_life * 0.5), 0.0, 1.0)
		var col: Color = p.col
		col.a = alpha
		if p.get("is_16", false):
			# Halo místico dorado alrededor del número de la suerte 16
			draw_circle(p.p + Vector2(0, -6), 14.0, Color(col_gold, alpha * 0.22))
			draw_arc(p.p + Vector2(0, -6), 15.0, 0.0, TAU, 16, Color(col_amber, alpha * 0.45), 1.5)
		draw_string(font, p.p, p.text, HORIZONTAL_ALIGNMENT_CENTER, -1, p.size, col)


func _draw_vortex_base() -> void:
	var pulse := (sin(_flame_phase * 0.7) + 1.0) * 0.5
	draw_set_transform(Vector2(0, 5), 0.0, Vector2(1.0, 0.28))
	if _tex_vortex != null:
		draw_set_transform(Vector2(0, 5), _orbit_time * 0.6, Vector2(1.0, 0.28))
		var sz := _tex_vortex.get_size() * (0.58 + pulse * 0.04)
		draw_texture_rect(_tex_vortex, Rect2(-sz * 0.5, sz), false, Color(1.0, 0.85, 0.85, 0.88))
	draw_set_transform(Vector2(0, 5), 0.0, Vector2(1.0, 0.28))
	draw_arc(Vector2.ZERO, 105.0 + pulse * 10.0, 0.0, TAU, 44, Color(col_ruby, 0.75), 4.5)
	draw_arc(Vector2.ZERO, 86.0, 0.0, TAU, 36, Color(col_gold, 0.80), 3.0)
	draw_arc(Vector2.ZERO, 60.0, -_orbit_time, TAU - _orbit_time, 28, Color(col_cyan_glow, 0.60), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_casino_flames() -> void:
	var pulse := (sin(_flame_phase * 0.8) + 1.0) * 0.5
	var base_alpha := lerpf(0.35, 0.65, pulse)
	var cols_x: Array[float] = [-48.0, -28.0, -10.0, 10.0, 28.0, 48.0]
	for idx in range(cols_x.size()):
		var base_x := cols_x[idx]
		var wave_off := float(idx) * 1.25
		var flame_h := lerpf(135.0, 235.0, 0.5 + 0.5 * sin(_flame_phase * 1.2 + wave_off))
		var max_h := flame_h * (1.1 - absf(base_x) / 70.0)
		var pts: PackedVector2Array = []
		for s in range(9):
			var t := float(s) / 8.0
			var py := lerpf(4.0, -max_h, t)
			var px := base_x + sin(_flame_phase * 1.7 + t * 3.5 + wave_off) * (7.0 * (1.0 - t * 0.5))
			pts.append(Vector2(px, py))
		draw_polyline(pts, Color(col_dark_purple, base_alpha * 0.45), 14.0)
		draw_polyline(pts, Color(col_ruby, base_alpha * 0.70), 7.0)
		draw_polyline(pts, Color(col_gold, base_alpha * 0.90), 2.5)


func _draw_card_fan() -> void:
	if _tex_cards.is_empty():
		return
	var count := 7
	var center_y := -118.0
	var fan_radius := 112.0
	var breath := sin(_orbit_time * 0.8) * 0.05
	var card_sz := Vector2(36.0, 50.0)

	for i in range(count):
		var angle := deg_to_rad(lerpf(-64.0, 64.0, float(i) / float(count - 1))) + breath
		var card_pos := Vector2(sin(angle) * fan_radius, center_y - cos(angle) * 32.0)
		draw_set_transform(card_pos, angle, Vector2.ONE)
		# Halo dorado suave detrás de cada carta del abanico
		draw_circle(Vector2.ZERO, 25.0, Color(col_gold, 0.25))
		var tex: Texture2D = _tex_cards[i % _tex_cards.size()]
		draw_texture_rect(tex, Rect2(-card_sz * 0.5, card_sz), false, Color(1.0, 0.98, 0.95, 0.90))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_orbiting_cards() -> void:
	if _tex_cards.is_empty():
		return
	var rx := 105.0
	var ry := 34.0
	var center_y := -100.0
	# 8 cartas en órbita continua con naipes 10s, 6h, As, 9d, 7c
	var offsets := [0.0, 0.38, PI * 0.5, PI * 0.5 + 0.38, PI, PI + 0.38, PI * 1.5, PI * 1.5 + 0.38]
	for i in offsets.size():
		var ang: float = _orbit_time + offsets[i]
		var px := cos(ang) * rx
		var py := center_y + sin(ang) * ry
		var depth := (sin(ang) + 1.0) * 0.5
		var card_scale := lerpf(0.75, 1.22, depth)
		var flip_x := cos(ang * 2.0)
		var sx := maxf(0.18, absf(flip_x)) * card_scale
		var rot := sin(ang) * 0.24

		draw_set_transform(Vector2(px, py), rot, Vector2(sx, card_scale))

		# Resplandor brillante de la carta en vórtice
		draw_circle(Vector2.ZERO, 26.0, Color(col_ruby if i % 2 == 0 else col_gold, 0.32 * depth))

		var tex: Texture2D = _tex_cards[i % _tex_cards.size()] if (flip_x >= 0.0 or _tex_back == null) else _tex_back
		var card_sz := Vector2(36.0, 48.0)
		draw_texture_rect(tex, Rect2(-card_sz * 0.5, card_sz), false, Color(1.0, 1.0, 1.0, 0.98))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
