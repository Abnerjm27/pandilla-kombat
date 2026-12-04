extends RefCounted
## Utilidades compartidas de botones con textura y partículas de fondo para pantallas de Torre/Torneo.


static func wire_tex_btn(tb: TextureButton, cb: Callable) -> void:
	## Conecta señales estándar de hover/foco/escala/clic para un `TextureButton`.
	tb.mouse_entered.connect(func() -> void:
		if not tb.disabled:
			Sfx.play("ui_hover", -4.0)
			if tb.focus_mode != Control.FOCUS_NONE and not tb.has_focus():
				tb.grab_focus())
	tb.button_down.connect(func() -> void:
		if not tb.disabled:
			tb.scale = Vector2(0.95, 0.95))
	tb.button_up.connect(func() -> void:
		if not tb.disabled:
			tb.scale = Vector2(1.06, 1.06) if tb.has_focus() else Vector2.ONE)
	tb.focus_exited.connect(func() -> void:
		tb.scale = Vector2.ONE)
	tb.pressed.connect(func() -> void:
		if not tb.disabled:
			Sfx.play("ui_click")
			cb.call())


static func init_glow_particles(
	count: int = 22,
	vy_range: Vector2 = Vector2(-34.0, -14.0),
	alpha_range: Vector2 = Vector2(0.25, 0.72),
	sc_range: Vector2 = Vector2(0.10, 0.24)
) -> Array[Dictionary]:
	## Crea un arreglo inicial de partículas flotantes para el canvas glow de fondo.
	var particles: Array[Dictionary] = []
	for i in count:
		particles.append({
			"pos": Vector2(randf_range(20.0, 1260.0), randf_range(70.0, 710.0)),
			"vy": randf_range(vy_range.x, vy_range.y),
			"sc": randf_range(sc_range.x, sc_range.y),
			"a": randf_range(alpha_range.x, alpha_range.y),
		})
	return particles


static func step_glow_particles(particles: Array[Dictionary], fx_t: float, delta: float, min_y: float = 64.0) -> void:
	## Avanza posiciones de partículas flotantes y las recicla al salir por arriba.
	for p: Dictionary in particles:
		p["pos"] = (p["pos"] as Vector2) + Vector2(sin(fx_t + float(p["sc"]) * 12.0) * 8.0 * delta, float(p["vy"]) * delta)
		if (p["pos"] as Vector2).y < min_y:
			p["pos"] = Vector2(randf_range(20.0, 1260.0), 715.0)


static func draw_glow_particles(canvas: CanvasItem, particles: Array[Dictionary], glow_tex: Texture2D, tint: Color, base_size: float = 64.0) -> void:
	## Dibuja las partículas glow sobre `canvas` usando `tint` y su alfa individual.
	for p: Dictionary in particles:
		var pos: Vector2 = p["pos"]
		var sc: float = float(p["sc"])
		var sz := Vector2(base_size, base_size) * sc
		var col := Color(tint.r, tint.g, tint.b, float(p["a"]))
		canvas.draw_texture_rect(glow_tex, Rect2(pos - sz * 0.5, sz), false, col)
