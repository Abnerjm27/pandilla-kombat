extends RefCounted
## Utilidades compartidas entre pantallas de selección de luchadores (Versus, Arcade, Historia y Torneo).


static func build_stat_bars(
	vbox: VBoxContainer,
	key_size: Vector2 = Vector2(54.0, 18.0),
	val_size: Vector2 = Vector2(40.0, 18.0),
	bar_height: float = 14.0,
	default_fill: Color = Color("00e5ff")
) -> Dictionary:
	## Limpia `vbox` y construye las 3 filas VIDA / VEL / PODER, devolviendo `{stat: {bar, fill, label}}`.
	for ch in vbox.get_children():
		ch.queue_free()
	var stat_bars := {}
	for stat_name: String in ["VIDA", "VEL", "PODER"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)

		var k_lbl := Label.new()
		k_lbl.custom_minimum_size = key_size
		k_lbl.text = stat_name
		k_lbl.add_theme_font_size_override("font_size", 11)
		k_lbl.add_theme_color_override("font_color", Color(0.68, 0.86, 1.0, 1.0))
		row.add_child(k_lbl)

		var bar := ProgressBar.new()
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(0.0, bar_height)
		bar.show_percentage = false
		bar.max_value = 100.0
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.06, 0.08, 0.16, 0.92)
		bg.set_corner_radius_all(5)
		var fill := StyleBoxFlat.new()
		fill.bg_color = default_fill
		fill.set_corner_radius_all(5)
		bar.add_theme_stylebox_override("background", bg)
		bar.add_theme_stylebox_override("fill", fill)
		row.add_child(bar)

		var v_lbl := Label.new()
		v_lbl.custom_minimum_size = val_size
		v_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v_lbl.add_theme_font_size_override("font_size", 11)
		v_lbl.add_theme_color_override("font_color", Color.WHITE)
		row.add_child(v_lbl)

		vbox.add_child(row)
		stat_bars[stat_name] = {"bar": bar, "fill": fill, "label": v_lbl}
	return stat_bars


static func update_stat_bars(
	stat_bars: Dictionary,
	c: CharacterData,
	animate: bool,
	unlocked: bool = true,
	tween_dur: float = 0.22
) -> void:
	## Actualiza o anima las barras VIDA / VEL / PODER para `c`.
	if c == null or stat_bars.is_empty():
		return
	var hp_pct := clampf((c.max_hp - 1100.0) / 600.0 * 100.0, 35.0, 100.0)
	var vel_pct := clampf((c.walk_speed - 290.0) / 130.0 * 100.0, 35.0, 100.0)
	var heavy: AttackData = c.moves.get("heavy", null)
	var dmg_base := (heavy.damage if heavy != null else 75.0) * float(c.domain.get("dmg_mult", 1.4))
	var pow_pct := clampf((dmg_base - 80.0) / 55.0 * 100.0, 40.0, 100.0)

	var vals := {
		"VIDA": [hp_pct, "%d" % int(roundf(c.max_hp))],
		"VEL": [vel_pct, "%d" % int(roundf(vel_pct))],
		"PODER": [pow_pct, "%d" % int(roundf(pow_pct))],
	}
	var bar_col: Color = c.accent if unlocked else Color(0.42, 0.45, 0.54, 1.0)
	for k: String in vals:
		if not stat_bars.has(k):
			continue
		var item: Dictionary = stat_bars[k]
		var bar: ProgressBar = item["bar"]
		var lbl: Label = item["label"]
		var fill: StyleBoxFlat = item["fill"]
		fill.bg_color = bar_col
		lbl.text = vals[k][1]
		var target_v: float = vals[k][0]
		if animate and DisplayServer.get_name() != "headless":
			var tw := bar.create_tween()
			tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(bar, "value", target_v, tween_dur)
		else:
			bar.value = target_v


static func get_preview_sprite_dir(c: CharacterData, prefer_domain: bool = true) -> String:
	## Devuelve la carpeta de sprites de dominio (si existe `idle_00.png`) o base para preview.
	if c == null or c.sprite_dir.is_empty():
		return ""
	if prefer_domain:
		var dom_dir := "%s_domain" % c.sprite_dir
		var probe := "res://assets/characters/%s/idle/idle_00.png" % dom_dir
		if ResourceLoader.exists(probe):
			return dom_dir
	return c.sprite_dir


static func hex_center_for(
	idx: int,
	cols: int,
	base_even_x: float,
	base_odd_x: float,
	base_y: float,
	step_x: float,
	step_y: float
) -> Vector2:
	## Calcula el centro (x, y) del hexágono `idx` en un panal escalonado por filas pares/impares.
	var row := idx / cols
	var col := idx % cols
	var base_x := base_even_x if (row % 2) == 0 else base_odd_x
	return Vector2(base_x + float(col) * step_x, base_y + float(row) * step_y)


static func attach_hero_rig(
	anchor: Node,
	existing_rig: AnimatedSprite2D,
	fallback_portrait: CanvasItem,
	frames: SpriteFrames,
	scale_val: float = 0.66,
	y_offset: float = -232.0,
	modulate_col: Color = Color.WHITE
) -> AnimatedSprite2D:
	## Reutiliza o instancia el `SpriteRig` de preview en `anchor` y oculta el retrato estático.
	var rig := existing_rig
	if rig == null:
		rig = SpriteRig.new()
		rig.offset = Vector2(0.0, y_offset)
		rig.scale = Vector2(scale_val, scale_val)
		anchor.add_child(rig)
	if fallback_portrait != null:
		fallback_portrait.visible = false
	rig.sprite_frames = frames
	rig.visible = true
	rig.frame = 0
	rig.modulate = modulate_col
	rig.play("idle")
	return rig


static func spawn_card_sparkle(
	sparkles: Array[Dictionary],
	fx_canvas: CanvasItem,
	card: Control,
	palette: Array,
	max_count: int = 28,
	y_ratio: float = 0.72
) -> void:
	## Añade una chispa decorativa alrededor de `card` en el sistema de `fx_canvas`.
	if card == null or fx_canvas == null or palette.is_empty():
		return
	var r := Rect2(card.global_position - fx_canvas.global_position, card.size)
	if r.size.x <= 2.0:
		return
	var pos := r.position + Vector2(randf_range(-4.0, r.size.x + 4.0), randf_range(-4.0, r.size.y * y_ratio))
	sparkles.append({
		"pos": pos,
		"vel": Vector2(randf_range(-16.0, 16.0), randf_range(-46.0, -20.0)),
		"age": 0.0,
		"life": randf_range(0.35, 0.62),
		"size": randf_range(4.5, 8.5),
		"rot": randf_range(0.0, PI),
		"color": palette[randi() % palette.size()],
	})
	if sparkles.size() > max_count:
		sparkles.pop_front()
