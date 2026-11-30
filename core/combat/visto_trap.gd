class_name VistoTrap
extends Node2D
## Trampa de Cetina ("¡Visto ✓✓ y Charco!"):
## Doble visto azul de WhatsApp '✓✓' flotante con pulso cardíaco (latido),
## círculo de advertencia y campo de detonación de desamor (heartbreak).

var owner_f: Fighter
var life: float = 6.5
var width: float = 195.0
var triggered: bool = false
var _frames: Array[Texture2D] = []

var col_wa_blue: Color = Color("38bdf8")
var col_wa_blue_glow: Color = Color("0284c7")
var col_wa_core: Color = Color("e0f2fe")
var col_heartbreak: Color = Color("ec4899")
var col_tusa_deep: Color = Color("4c1d95")
var col_hazard_red: Color = Color("ef4444")
var col_amber: Color = Color("f59e0b")


func setup(f: Fighter) -> void:
	owner_f = f
	z_index = 5
	add_to_group("projectiles")
	for i in 8:
		var p := "res://assets/vfx/cetina/visto_%02d.png" % i
		if ResourceLoader.exists(p):
			_frames.append(load(p) as Texture2D)


func _physics_process(delta: float) -> void:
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
				a.key = "visto_trap"
				a.damage = 72.0
				a.hitstun = 24
				a.blockstun = 12
				a.knockback = 240.0
				a.launch = 360.0
				target.take_hit(owner_f, a)
				target.slow_time = maxf(target.slow_time, 2.2)
				Sfx.play("puddle_splash")
				BinaryBurst.spawn(get_parent(), position + Vector2(0, -35), 16, Color("38bdf8"))
				owner_f.spark.emit(position + Vector2(0, -60), "¡IGNORADO ✓✓!", Color("fb7185"))
				queue_free()
				return
	queue_redraw()


func _draw() -> void:
	var a: float = clampf(life / 1.0, 0.0, 1.0)
	var t: float = float(Time.get_ticks_msec()) * 0.004

	# Pulso de latido cardíaco estilo 'lub-dub' (ritmo de corazón herido)
	var beat_phase := t * 4.2
	var beat := pow(maxf(0.0, sin(beat_phase)), 6.0) + 0.45 * pow(maxf(0.0, sin(beat_phase - 0.4)), 6.0)
	var pulse := 1.0 + beat * 0.22

	# 1. Campo de detonación de desamor (Heartbreak Detonation Field en el suelo)
	_draw_heartbreak_field(t, a, pulse)

	# 2. Textura animada de 8 frames si está disponible
	if not _frames.is_empty():
		var idx_v := int(t * 2.5) % mini(6, _frames.size())
		var ftex: Texture2D = _frames[idx_v]
		draw_texture_rect(ftex, Rect2(-95, -140, 190, 155), false, Color(1, 1, 1, 0.92 * a))
		return

	# 3. Círculo de advertencia en perspectiva
	_draw_warning_circle(t, a, pulse)

	# 4. Doble visto azul de WhatsApp flotante '✓✓' con pulso de latido y globo de mensaje
	_draw_floating_visto_badge(t, a, pulse)


func _draw_heartbreak_field(t: float, a: float, pulse: float) -> void:
	draw_set_transform(Vector2(0, -4.0), 0.0, Vector2(1.0, 0.28))
	var rad := (width * 0.48) * pulse

	# Charco de tusa profundo
	draw_circle(Vector2.ZERO, rad, Color(col_tusa_deep, 0.40 * a))
	draw_circle(Vector2.ZERO, rad * 0.75, Color(col_heartbreak, 0.35 * a))
	draw_circle(Vector2.ZERO, rad * 0.45, Color(col_amber, 0.30 * a))

	# Ondas de detonación de desamor
	for w in 2:
		var wave_prog := fmod(t * 0.8 + float(w) * 0.5, 1.0)
		var wave_r := wave_prog * rad * 1.15
		var wave_a := (1.0 - wave_prog) * 0.65 * a
		draw_arc(Vector2.ZERO, wave_r, 0.0, TAU, 36, Color(col_heartbreak, wave_a), 2.5)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_warning_circle(t: float, a: float, pulse: float) -> void:
	draw_set_transform(Vector2(0, -4.0), 0.0, Vector2(1.0, 0.28))
	var rad := (width * 0.50) * pulse

	# Anillo de peligro exterior con rotación
	draw_arc(Vector2.ZERO, rad, 0.0, TAU, 44, Color(col_hazard_red, 0.70 * a), 3.5)
	draw_arc(Vector2.ZERO, rad * 0.85, 0.0, TAU, 40, Color(col_wa_blue, 0.80 * a), 2.2)

	# Muescas de advertencia radiales
	for i in 8:
		var ang := t * 1.5 + float(i) * (TAU / 8.0)
		var d := Vector2(cos(ang), sin(ang))
		draw_line(d * (rad * 0.85), d * rad, Color(col_hazard_red, 0.85 * a), 2.5)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_floating_visto_badge(t: float, a: float, pulse: float) -> void:
	var bob := sin(t * 2.8) * 6.0
	var center := Vector2(0.0, -72.0 + bob)

	# Resplandor cian/azul de WhatsApp
	draw_circle(center, 38.0 * pulse, Color(col_wa_blue, 0.25 * a))

	# Globo de chat de WhatsApp estilo sticker
	var b_sz := Vector2(110.0, 36.0) * pulse
	var box := Rect2(center - b_sz * 0.5, b_sz)
	draw_rect(box, Color(0.08, 0.16, 0.24, 0.92 * a))
	draw_rect(box, Color(col_wa_blue, a), false, 2.5)

	# Pequeña cola de burbuja de chat
	var tail_pts := PackedVector2Array([
		center + Vector2(-6.0, b_sz.y * 0.5),
		center + Vector2(2.0, b_sz.y * 0.5 + 8.0 * pulse),
		center + Vector2(6.0, b_sz.y * 0.5)
	])
	draw_colored_polygon(tail_pts, Color(0.08, 0.16, 0.24, 0.92 * a))
	draw_polyline(tail_pts, Color(col_wa_blue, a), 2.0)

	# Doble visto '✓✓' de WhatsApp dibujado con vectores hiper-nítidos y brillantes
	var v_center := center + Vector2(22.0 * pulse, 0.0)
	var sc := 0.9 * pulse

	for ch_idx in 2:
		var ox := (float(ch_idx) * 11.0 - 6.0) * sc
		var p_start := v_center + Vector2(ox - 10.0 * sc, -1.0 * sc)
		var p_mid := v_center + Vector2(ox - 3.0 * sc, 7.0 * sc)
		var p_end := v_center + Vector2(ox + 9.0 * sc, -9.0 * sc)

		var v_pts := PackedVector2Array([p_start, p_mid, p_end])
		# Halo azul oscuro
		draw_polyline(v_pts, Color(col_wa_blue_glow, 0.85 * a), 6.0 * sc)
		# Trazo azul cian brillante
		draw_polyline(v_pts, Color(col_wa_blue, a), 3.4 * sc)
		# Núcleo blanco brillante
		draw_polyline(v_pts, Color(col_wa_core, a), 1.6 * sc)

	# Texto "VISTO" a la izquierda del doble check
	var font := ThemeDB.fallback_font
	var text_pos := center + Vector2(-46.0 * pulse, 6.0 * pulse)
	draw_string(font, text_pos, "VISTO", HORIZONTAL_ALIGNMENT_LEFT, 60, int(15 * pulse), Color(col_wa_blue, a))

	# Mini corazones rotos flotando a los lados
	var h_bob := sin(t * 3.5) * 4.0
	draw_string(font, center + Vector2(-68.0, -10.0 + h_bob), "💔", HORIZONTAL_ALIGNMENT_CENTER, -1, 16, Color(col_heartbreak, 0.85 * a))
	draw_string(font, center + Vector2(60.0, 12.0 - h_bob), "💔", HORIZONTAL_ALIGNMENT_CENTER, -1, 14, Color(col_heartbreak, 0.75 * a))
