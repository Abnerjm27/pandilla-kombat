class_name RedCardTrap
extends Node2D
## Trampa de Tarjeta Roja & Cono (Negro):
## Tarjeta roja de árbitro flotante con anillo de advertencia amarillo en el suelo y pulsos de sirena.

var owner_f: Fighter
var life: float = 6.5
var width: float = 195.0
var triggered: bool = false
var _tex: Texture2D = null
var _frames: Array[Texture2D] = []
var _t: float = 0.0

var col_ref_red: Color = Color("ef4444")
var col_ref_deep: Color = Color("991b1b")
var col_hazard_yellow: Color = Color("facc15")
var col_hazard_amber: Color = Color("d97706")
var col_siren_blue: Color = Color("38bdf8")
var col_hazard_dark: Color = Color("18181b")


func setup(f: Fighter) -> void:
	owner_f = f
	z_index = 5
	add_to_group("projectiles")
	for i in 8:
		var rp := "res://assets/vfx/stress/redcard_trap_%02d.png" % i
		if ResourceLoader.exists(rp):
			_frames.append(load(rp) as Texture2D)
	if _frames.is_empty() and ResourceLoader.exists("res://assets/vfx/stress/negro_redcard_trap.png"):
		_tex = load("res://assets/vfx/stress/negro_redcard_trap.png") as Texture2D


func _physics_process(delta: float) -> void:
	_t += delta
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
				a.key = "redcard_trap"
				a.damage = 62.0
				a.hitstun = 26
				a.blockstun = 14
				a.knockback = 210.0
				a.launch = 540.0
				target.slow_time = 2.2
				target.take_hit(owner_f, a)
				Sfx.play("trap_boom")
				owner_f.spark.emit(position + Vector2(0, -85), "¡TARJETA ROJA! ¡EXPULSADO!", Color("ef4444"))
				queue_free()
				return
	queue_redraw()


func _draw() -> void:
	var a := clampf(life / 1.0, 0.0, 1.0)
	var t := float(Time.get_ticks_msec()) * 0.005

	if not _frames.is_empty():
		var idx := mini(1, int(_t / 0.08)) if _t < 0.16 else (2 + (int((_t - 0.16) * 8.0) % mini(4, _frames.size() - 2)))
		var ftex: Texture2D = _frames[idx]
		draw_texture_rect(ftex, Rect2(-105, -165, 210, 185), false, Color(1, 1, 1, 0.95 * a))
		return

	# 1. Anillo de peligro amarillo en el suelo en perspectiva
	_draw_hazard_ground_ring(t, a)

	# 2. Textura opcional de cono/tarjeta si está presente
	if _tex != null:
		var pulse_tex := 0.92 + 0.08 * sin(t * 3.0)
		var sz := Vector2(104.0, 88.0) * pulse_tex
		draw_texture_rect(_tex, Rect2(-sz.x * 0.5, -sz.y + 4.0, sz.x, sz.y), false, Color(1, 1, 1, 0.40 * a))

	# 3. Pulsos de sirena de emergencia (estroboscópicos rojo y azul)
	_draw_siren_pulses(t, a)

	# 4. Tarjeta roja de árbitro flotante y brillante
	_draw_floating_referee_card(t, a)


func _draw_hazard_ground_ring(t: float, a: float) -> void:
	var pulse := 0.90 + 0.10 * sin(t * 2.8)
	draw_set_transform(Vector2(0, -4.0), 0.0, Vector2(1.0, 0.30))
	var rad := 84.0 * pulse

	# Círculo base de zona de infracción
	draw_circle(Vector2.ZERO, rad, Color(col_ref_deep, 0.30 * a))
	draw_arc(Vector2.ZERO, rad, 0.0, TAU, 44, Color(col_hazard_yellow, 0.90 * a), 4.5)
	draw_arc(Vector2.ZERO, rad * 0.75, 0.0, TAU, 36, Color(col_ref_red, 0.75 * a), 3.0)

	# 12 Franjas de advertencia estilo peligro amarillo y negro
	var stripes := 12
	for i in stripes:
		var ang := t * 1.2 + float(i) * (TAU / float(stripes))
		var d := Vector2(cos(ang), sin(ang))
		var col_s := col_hazard_yellow if (i % 2 == 0) else col_hazard_dark
		draw_line(d * (rad * 0.75), d * rad, Color(col_s, 0.95 * a), 3.5)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_siren_pulses(t: float, a: float) -> void:
	var card_center := Vector2(0.0, -78.0)
	var strobe := sin(t * 8.0)
	var siren_col := col_ref_red if strobe > 0.0 else col_siren_blue

	# Ondas de pulso concéntricas que irradian de la tarjeta
	for s in 2:
		var prog := fmod(t * 1.5 + float(s) * 0.5, 1.0)
		var s_r := 25.0 + prog * 60.0
		var s_a := (1.0 - prog) * 0.75 * a
		draw_arc(card_center, s_r, 0.0, TAU, 28, Color(siren_col, s_a), 2.5)

	# Haces de luz de sirena girando
	var beam_ang := t * 5.0
	for b in 2:
		var ang := beam_ang + float(b) * PI
		var p_end := card_center + Vector2(cos(ang), sin(ang)) * 65.0
		draw_line(card_center, p_end, Color(siren_col, 0.45 * a), 4.0)


func _draw_floating_referee_card(t: float, a: float) -> void:
	var font := ThemeDB.fallback_font
	var bob := sin(t * 3.2) * 6.0
	var tilt := -0.12 + sin(t * 2.2) * 0.08
	var center := Vector2(0.0, -78.0 + bob)

	draw_set_transform(center, tilt, Vector2.ONE)

	var card_sz := Vector2(52.0, 76.0)

	# Resplandor rojo intenso detrás de la tarjeta
	draw_circle(Vector2.ZERO, 38.0, Color(col_ref_red, 0.35 * a))

	# Sombra proyectada
	draw_rect(Rect2(-card_sz * 0.5 + Vector2(3, 4), card_sz), Color(0.05, 0.02, 0.02, 0.6 * a))

	# Cuerpo de la tarjeta roja de árbitro
	var c_box := Rect2(-card_sz * 0.5, card_sz)
	draw_rect(c_box, Color(col_ref_red, a))
	draw_rect(c_box, Color(col_hazard_yellow, 0.9 * a), false, 2.5)

	# Brillo glossy diagonal
	var gloss_pts := PackedVector2Array([
		Vector2(-card_sz.x * 0.5 + 4.0, -card_sz.y * 0.5 + 4.0),
		Vector2(card_sz.x * 0.5 - 4.0, -card_sz.y * 0.5 + 4.0),
		Vector2(-card_sz.x * 0.5 + 4.0, card_sz.y * 0.5 - 12.0)
	])
	draw_colored_polygon(gloss_pts, Color(1.0, 1.0, 1.0, 0.22 * a))

	# Texto "ROJA" y "EXPULSIÓN" en la tarjeta
	draw_string(font, Vector2(-card_sz.x * 0.5, -4.0), "ROJA", HORIZONTAL_ALIGNMENT_CENTER, int(card_sz.x), 15, Color.WHITE)
	draw_string(font, Vector2(-card_sz.x * 0.5, 14.0), "OUT!", HORIZONTAL_ALIGNMENT_CENTER, int(card_sz.x), 11, Color(col_hazard_yellow, a))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Cartel inferior: "¡FALTA!"
	draw_string(font, Vector2(-60.0, -20.0 + bob * 0.5), "¡FALTA!", HORIZONTAL_ALIGNMENT_CENTER, 120, 16, Color(col_hazard_yellow, a))
