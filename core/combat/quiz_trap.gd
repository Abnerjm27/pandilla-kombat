class_name QuizTrap
extends Node2D
## Trampa de Cristian ("¡Parcial Sorpresa!"):
## Hoja de examen flotante con nota roja '0.0 / 5.0', 'PARCIAL SORPRESA', sello de alerta roja y signos de interrogación.

var owner_f: Fighter
var life: float = 6.5
var width: float = 190.0
var triggered: bool = false
var _t: float = 0.0
var _burst_t: float = 0.0
var _frames: Array[Texture2D] = []

var col_alert_red: Color = Color("dc2626")
var col_alert_deep: Color = Color("991b1b")
var col_academic_gold: Color = Color("f59e0b")
var col_academic_blue: Color = Color("0284c7")
var col_paper: Color = Color("f8fafc")
var col_paper_line: Color = Color("cbd5e1")
var col_paper_shadow: Color = Color(0.05, 0.08, 0.12, 0.5)


func setup(f: Fighter) -> void:
	owner_f = f
	z_index = 5
	add_to_group("projectiles")
	for i in 8:
		var p := "res://assets/vfx/profe/quiz_trap_%02d.png" % i
		if ResourceLoader.exists(p):
			_frames.append(load(p) as Texture2D)


func _physics_process(delta: float) -> void:
	_t += delta
	if triggered:
		_burst_t += delta
		queue_redraw()
		if _burst_t >= 0.16:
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
				a.key = "quiz_trap"
				a.damage = 68.0
				a.hitstun = 24
				a.blockstun = 12
				a.knockback = 250.0
				a.launch = 340.0
				target.take_hit(owner_f, a)
				target.slow_time = maxf(target.slow_time, 3.0)
				Sfx.play("trap_boom")
				BinaryBurst.spawn(get_parent(), position + Vector2(0, -35), 18, Color("fbbf24"))
				owner_f.spark.emit(position + Vector2(0, -65), "¡PARCIAL SORPRESA!", Color("fbbf24"))
				if _frames.size() < 8:
					queue_free()
				return
	queue_redraw()


func _draw() -> void:
	var a := clampf(life / 1.0, 0.0, 1.0)
	var t := float(Time.get_ticks_msec()) * 0.004

	# Si está detonando y hay frames de explosión
	if triggered and not _frames.is_empty() and _frames.size() >= 8:
		var idx := 6 if _burst_t < 0.08 else 7
		var ftex: Texture2D = _frames[idx]
		draw_texture_rect(ftex, Rect2(-115, -185, 230, 200), false, Color(1, 1, 1, a))
		return

	if not _frames.is_empty() and _frames.size() >= 8:
		var idx_a := mini(1, int(_t / 0.08)) if _t < 0.16 else (2 + (int((_t - 0.16) * 8.0) % 4))
		var ftex_a: Texture2D = _frames[idx_a]
		draw_texture_rect(ftex_a, Rect2(-105, -168, 210, 185), false, Color(1, 1, 1, 0.95 * a))
		return

	# 1. Sello de alerta roja en el suelo en perspectiva
	_draw_red_alert_seal(t, a)

	# 2. Textura base opcional como aura de fondo si existe
	if not _frames.is_empty() and not triggered:
		var f_idx := 2 + (int(_t * 10.0) % 4) if _frames.size() >= 8 else (int(t * 2.5) % _frames.size())
		var ftex: Texture2D = _frames[f_idx]
		draw_texture_rect(ftex, Rect2(-72, -90, 144, 105), false, Color(1, 1, 1, 0.35 * a))

	# 3. Hoja de examen flotante con nota '0.0 / 5.0' y 'PARCIAL SORPRESA'
	_draw_floating_exam_paper(t, a)

	# 4. Signos de interrogación flotantes '?' y '¿?'
	_draw_floating_question_marks(t, a)


func _draw_red_alert_seal(t: float, a: float) -> void:
	var pulse := 0.88 + 0.12 * sin(t * 3.5)
	draw_set_transform(Vector2(0, -4.0), 0.0, Vector2(1.0, 0.28))
	var rad := 92.0 * pulse

	# Sello de advertencia académica roja
	draw_circle(Vector2.ZERO, rad, Color(col_alert_deep, 0.35 * a))
	draw_arc(Vector2.ZERO, rad, 0.0, TAU, 48, Color(col_alert_red, 0.85 * a), 4.0)
	draw_arc(Vector2.ZERO, rad * 0.72, -t * 1.5, TAU - t * 1.5, 36, Color(col_academic_gold, 0.75 * a), 2.5)
	draw_arc(Vector2.ZERO, rad * 0.48, t * 2.0, TAU + t * 2.0, 28, Color(col_academic_blue, 0.65 * a), 2.0)

	# Dientes de advertencia radiales
	for i in 12:
		var ang := float(i) * (TAU / 12.0) + t * 0.8
		var d := Vector2(cos(ang), sin(ang))
		draw_line(d * (rad * 0.85), d * rad, Color(col_alert_red, 0.9 * a), 2.5)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_floating_exam_paper(t: float, a: float) -> void:
	var font := ThemeDB.fallback_font
	var bob := sin(t * 2.6) * 6.0
	var tilt := sin(t * 1.8) * 0.07
	var center := Vector2(0.0, -82.0 + bob)

	draw_set_transform(center, tilt, Vector2.ONE)

	# Sombra proyectada detrás del examen
	var p_sz := Vector2(110.0, 136.0)
	draw_rect(Rect2(-p_sz * 0.5 + Vector2(4.0, 6.0), p_sz), col_paper_shadow)

	# Hoja de papel blanca de examen
	var p_box := Rect2(-p_sz * 0.5, p_sz)
	draw_rect(p_box, Color(col_paper, a))
	draw_rect(p_box, Color(col_alert_red, 0.9 * a), false, 2.5)

	# Línea de margen roja izquierda
	var margin_x := -p_sz.x * 0.5 + 16.0
	draw_line(Vector2(margin_x, -p_sz.y * 0.5 + 4.0), Vector2(margin_x, p_sz.y * 0.5 - 4.0), Color(col_alert_red, 0.7 * a), 1.5)

	# Renglones azules tenues del examen
	for row in 6:
		var row_y := -p_sz.y * 0.5 + 38.0 + float(row) * 16.0
		draw_line(Vector2(margin_x + 6.0, row_y), Vector2(p_sz.x * 0.5 - 10.0, row_y), Color(col_paper_line, 0.8 * a), 1.0)

	# Encabezado: "PARCIAL SORPRESA"
	draw_string(font, Vector2(-p_sz.x * 0.5 + 4.0, -p_sz.y * 0.5 + 18.0), "PARCIAL SORPRESA", HORIZONTAL_ALIGNMENT_CENTER, int(p_sz.x - 8.0), 12, Color(col_alert_red, a))

	# Sello de calificación roja circular en diagonal: "0.0 / 5.0"
	draw_set_transform(center + Vector2(16.0, 14.0), -0.22, Vector2.ONE)
	# Círculo del sello de calificación
	draw_circle(Vector2.ZERO, 30.0, Color(col_alert_red, 0.15 * a))
	draw_arc(Vector2.ZERO, 30.0, 0.0, TAU, 28, Color(col_alert_red, 0.9 * a), 3.0)
	draw_string(font, Vector2(-28.0, -4.0), "NOTA:", HORIZONTAL_ALIGNMENT_CENTER, 56, 11, Color(col_alert_red, a))
	draw_string(font, Vector2(-28.0, 14.0), "0.0 / 5.0", HORIZONTAL_ALIGNMENT_CENTER, 56, 15, Color(col_alert_red, a))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_floating_question_marks(t: float, a: float) -> void:
	var font := ThemeDB.fallback_font
	var q_offsets: Array[Vector2] = [
		Vector2(-68.0, -95.0),
		Vector2(65.0, -108.0),
		Vector2(-52.0, -50.0),
		Vector2(58.0, -55.0)
	]
	var q_symbols: Array[String] = ["?", "¿?", "?", "!"]

	for i in q_offsets.size():
		var prog := fmod(t * 0.8 + float(i) * 0.25, 1.0)
		var q_pos: Vector2 = q_offsets[i] + Vector2(sin(t * 3.0 + float(i)) * 6.0, -prog * 28.0)
		var q_alpha := sin(prog * PI) * 0.85 * a
		var q_col: Color = col_academic_gold if i % 2 == 0 else col_academic_blue
		draw_string(font, q_pos, q_symbols[i], HORIZONTAL_ALIGNMENT_CENTER, -1, 20, Color(q_col, q_alpha))
