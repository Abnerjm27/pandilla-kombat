class_name CardTrap
extends Node2D
## Trampa de Baraja (Juls) o Mina de Fichas (David):
## Para Juls: Trampa de pentagrama místico de naipes con fichas doradas y cartas giratorias en órbita.

var owner_f: Fighter
var life: float = 6.0
var width: float = 190.0
var triggered: bool = false
var is_chip_mine: bool = false
var _chip_tex: Texture2D = null
var _vortex_tex: Texture2D = null
var _card_texs: Array[Texture2D] = []
var _anim_frames: Array[Texture2D] = []
var _t: float = 0.0
var _burst_t: float = 0.0

var col_ruby: Color = Color("e11d48")
var col_ruby_deep: Color = Color("881337")
var col_gold: Color = Color("fbbf24")
var col_amber: Color = Color("f59e0b")
var col_cyan_glow: Color = Color("38bdf8")


func setup(f: Fighter, chip_mine: bool = false) -> void:
	owner_f = f
	is_chip_mine = chip_mine
	z_index = 5
	add_to_group("projectiles")
	if is_chip_mine:
		for i in 8:
			var mp := "res://assets/vfx/moto/chip_mine_%02d.png" % i
			if ResourceLoader.exists(mp):
				_anim_frames.append(load(mp) as Texture2D)
		if _anim_frames.is_empty() and ResourceLoader.exists("res://assets/vfx/cards/casino_chip.png"):
			_chip_tex = load("res://assets/vfx/cards/casino_chip.png") as Texture2D
	else:
		for i in 8:
			var jp := "res://assets/vfx/cards/card_trap_%02d.png" % i
			if ResourceLoader.exists(jp):
				_anim_frames.append(load(jp) as Texture2D)
		if ResourceLoader.exists("res://assets/vfx/cards/casino_vortex.png"):
			_vortex_tex = load("res://assets/vfx/cards/casino_vortex.png") as Texture2D
		for p in [
			"res://assets/vfx/cards/card_10s.png",
			"res://assets/vfx/cards/card_6h.png",
			"res://assets/vfx/cards/card_9d.png",
			"res://assets/vfx/cards/card_7c.png",
			"res://assets/vfx/cards/card_as.png",
		]:
			if ResourceLoader.exists(p):
				var tex := load(p) as Texture2D
				if tex != null:
					_card_texs.append(tex)


func _physics_process(delta: float) -> void:
	_t += delta
	if triggered:
		_burst_t += delta
		queue_redraw()
		if _burst_t >= 0.18:
			queue_free()
		return
	if owner_f == null or not owner_f.active:
		return
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	if not triggered:
		var target := owner_f.opp
		if target != null and target.grounded() and absf(target.position.x - position.x) < width * 0.5:
			if not (target.state in [Fighter.S.KO, Fighter.S.FINISH_STUN, Fighter.S.SCRIPTED]):
				triggered = true
				var a := AttackData.new()
				a.key = "card_trap"
				a.damage = 80.0 if is_chip_mine else 65.0
				a.hitstun = 24
				a.blockstun = 12
				a.knockback = 280.0 if is_chip_mine else 220.0
				a.launch = 440.0 if is_chip_mine else 320.0
				target.take_hit(owner_f, a)
				Sfx.play("trap_boom")
				if is_chip_mine:
					target.slow_time = maxf(target.slow_time, 1.5)
					CardBurst.spawn(get_parent(), position + Vector2(0, -30), 18, false, true)
					BinaryBurst.spawn(get_parent(), position + Vector2(0, -40), 14, Color("ff6b00"))
					owner_f.spark.emit(position + Vector2(0, -50), "¡BUST!", Color("ffaa00"))
				else:
					CardBurst.spawn(get_parent(), position + Vector2(0, -30), 16, false)
					owner_f.spark.emit(position + Vector2(0, -50), "¡10 + 6 = 16!", Color("e63946"))
				if _anim_frames.size() < 8:
					queue_free()
				return
	queue_redraw()


func _draw() -> void:
	var a := clampf(life / 1.0, 0.0, 1.0)
	var t := float(Time.get_ticks_msec()) * 0.004

	if triggered and _anim_frames.size() >= 8:
		var b_idx := 6 if _burst_t < 0.09 else 7
		draw_texture_rect(_anim_frames[b_idx], Rect2(-120, -175, 240, 195), false, Color(1, 1, 1, a))
		return

	if not _anim_frames.is_empty():
		var idx := mini(1, int(_t / 0.08)) if _t < 0.16 else (2 + (int((_t - 0.16) * 8.0) % mini(4, _anim_frames.size() - 2)))
		var ftex: Texture2D = _anim_frames[idx]
		draw_texture_rect(ftex, Rect2(-105, -155, 210, 175), false, Color(1, 1, 1, 0.95 * a))
		return

	if is_chip_mine:
		_draw_chip_mine(t, a)
		return

	# Juls: Trampa de pentagrama místico de naipes con fichas doradas y cartas giratorias
	_draw_card_pentagram(t, a)
	_draw_pentagram_chips(t, a)
	_draw_revolving_cards(t, a)


func _draw_chip_mine(t: float, a: float) -> void:
	var pulse := 0.7 + 0.3 * sin(t * 3.5)
	draw_set_transform(Vector2(0, -4.0), 0.0, Vector2(1.0, 0.30))
	draw_arc(Vector2.ZERO, 90.0 * pulse, 0.0, TAU, 40, Color(1.0, 0.42, 0.0, 0.78 * a), 5.0)
	draw_arc(Vector2.ZERO, 70.0, 0.0, TAU, 40, Color(1.0, 0.82, 0.2, 0.6 * a), 2.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for i in range(-1, 2):
		var off := Vector2(float(i) * 44.0, -14.0)
		draw_circle(off, 24.0 * pulse, Color(1.0, 0.45, 0.0, 0.25 * a))
		draw_set_transform(off, t * 2.4 + float(i), Vector2.ONE)
		if _chip_tex != null:
			draw_texture_rect(_chip_tex, Rect2(Vector2(-18, -18), Vector2(36, 36)), false, Color(1, 1, 1, a))
		else:
			draw_circle(Vector2.ZERO, 16.0, Color(1.0, 0.72, 0.1, a))
			draw_arc(Vector2.ZERO, 16.0, 0.0, TAU, 24, Color(0.9, 0.15, 0.1, a), 3.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_card_pentagram(t: float, a: float) -> void:
	var pulse := 0.90 + 0.10 * sin(t * 3.0)
	draw_set_transform(Vector2(0, -4.0), 0.0, Vector2(1.0, 0.32))

	var rad := 92.0 * pulse
	# Fondo místico carmesí
	draw_circle(Vector2.ZERO, rad, Color(col_ruby_deep, 0.32 * a))
	draw_arc(Vector2.ZERO, rad, 0.0, TAU, 48, Color(col_ruby, 0.85 * a), 4.5)
	draw_arc(Vector2.ZERO, rad * 0.78, 0.0, TAU, 40, Color(col_gold, 0.75 * a), 2.5)

	if _vortex_tex != null:
		draw_set_transform(Vector2(0, -4.0), t * 0.8, Vector2(1.0, 0.32))
		draw_texture_rect(_vortex_tex, Rect2(-88, -88, 176, 176), false, Color(1, 0.45, 0.5, 0.45 * a))
		draw_set_transform(Vector2(0, -4.0), 0.0, Vector2(1.0, 0.32))

	# Cálculo de los 5 vértices del pentagrama
	var verts: Array[Vector2] = []
	var rot_offset := t * 0.5
	for v in 5:
		var ang := rot_offset + float(v) * (TAU / 5.0) - PI * 0.5
		verts.append(Vector2(cos(ang) * rad * 0.82, sin(ang) * rad * 0.82))

	# Dibujar las 5 líneas cruzadas de la estrella pentagrama: 0 -> 2 -> 4 -> 1 -> 3 -> 0
	var star_order := [0, 2, 4, 1, 3, 0]
	var star_pts: PackedVector2Array = []
	for idx in star_order:
		star_pts.append(verts[idx])

	draw_polyline(star_pts, Color(col_ruby, 0.65 * a), 6.5)
	draw_polyline(star_pts, Color(col_gold, 0.95 * a), 2.5)

	# Nodos en los 5 vértices con palos de cartas
	var font := ThemeDB.fallback_font
	var suits := ["♠", "♥", "♦", "♣", "16"]
	for v in 5:
		draw_circle(verts[v], 8.0, Color(col_gold, 0.85 * a))
		draw_arc(verts[v], 9.0, 0.0, TAU, 16, Color(col_ruby, a), 2.0)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Dibujar los símbolos de palo en los 5 nodos
	for v in 5:
		var pos_ground := Vector2(verts[v].x, -4.0 + verts[v].y * 0.32)
		var c_suit := col_ruby if (suits[v] in ["♥", "♦", "16"]) else Color.WHITE
		draw_string(font, pos_ground + Vector2(-6, 4), suits[v], HORIZONTAL_ALIGNMENT_CENTER, 12, 11, Color(c_suit, a))


func _draw_pentagram_chips(t: float, a: float) -> void:
	# Fichas de casino doradas girando en el anillo medio
	for i in 3:
		var ang := -t * 1.8 + float(i) * (TAU / 3.0)
		var c_pos := Vector2(cos(ang) * 48.0, -4.0 + sin(ang) * 16.0)
		draw_set_transform(c_pos, t * 3.0 + float(i), Vector2.ONE)
		if _chip_tex != null:
			draw_circle(Vector2.ZERO, 15.0, Color(col_gold, 0.4 * a))
			draw_texture_rect(_chip_tex, Rect2(-14, -14, 28, 28), false, Color(1, 1, 1, a))
		else:
			draw_circle(Vector2.ZERO, 12.0, Color(col_gold, 0.9 * a))
			draw_arc(Vector2.ZERO, 12.0, 0.0, TAU, 16, Color(col_ruby, a), 2.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_revolving_cards(t: float, a: float) -> void:
	# 5 cartas girando en órbita 3D suspendida alrededor de la trampa
	var count := 5
	var rx := 72.0
	var ry := 24.0
	var base_y := -36.0
	var card_labels := ["10♠", "6♥", "9♦", "7♣", "A♠"]

	for i in count:
		var ang := t * 2.2 + float(i) * (TAU / float(count))
		var px := cos(ang) * rx
		var py := base_y + sin(ang) * ry
		var depth := (sin(ang) + 1.0) * 0.5
		var sc := lerpf(0.72, 1.15, depth)
		var rot := sin(ang) * 0.2

		draw_set_transform(Vector2(px, py), rot, Vector2(sc, sc))

		# Resplandor de la carta
		draw_circle(Vector2.ZERO, 22.0, Color(col_ruby if i % 2 == 1 else col_gold, 0.35 * a * depth))

		if i < _card_texs.size() and _card_texs[i] != null:
			draw_texture_rect(_card_texs[i], Rect2(-16, -24, 32, 48), false, Color(1, 1, 1, a))
		else:
			draw_rect(Rect2(-14, -22, 28, 44), Color(0.96, 0.96, 0.98, 0.95 * a))
			draw_rect(Rect2(-14, -22, 28, 44), Color(col_ruby, a), false, 2.0)
			var font := ThemeDB.fallback_font
			draw_string(font, Vector2(-12, -4), card_labels[i], HORIZONTAL_ALIGNMENT_CENTER, 24, 12, Color(0.1, 0.1, 0.15, a))

		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
