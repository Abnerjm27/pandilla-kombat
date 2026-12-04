class_name CoffeePuddle
extends Node2D
## Charco de Cold Brew / Café de Abner:
## Remolino oscuro de café con crema, volutas de vapor burbujeante, anillos dorados de aroma y ondas de ralentización.

const VfxCacheClass = preload("res://core/combat/vfx_cache.gd")

var owner_f: Fighter
var life: float = 5.5
var width: float = 250.0
var _tex: Texture2D = null
var _frames: Array[Texture2D] = []
var _t: float = 0.0
var _is_miguel_spill: bool = false
var _entered: bool = false
var _tick_cd: float = 0.0

var col_coffee_deep: Color = Color("1c0b05")
var col_coffee_mid: Color = Color("2e140a")
var col_crema: Color = Color("b45309")
var col_gold_aroma: Color = Color("f59e0b")
var col_frost_ice: Color = Color("38bdf8")
var col_steam: Color = Color(0.92, 0.96, 1.0)


func setup(f: Fighter) -> void:
	owner_f = f
	z_index = 5
	add_to_group("projectiles")
	add_to_group("floor_hazards")
	_is_miguel_spill = (f != null and f.data.id == "c4")
	if _is_miguel_spill:
		_tex = VfxCacheClass.get_tex("res://assets/vfx/eloquence/coldbrew_spill.png")
	else:
		_frames = VfxCacheClass.get_seq("res://assets/vfx/abner/coldbrew_%02d.png")
		if _frames.is_empty():
			_tex = VfxCacheClass.get_tex("res://assets/vfx/coldbrew_puddle.png")


func _ready() -> void:
	add_to_group("floor_hazards")


func _physics_process(delta: float) -> void:
	_t += delta
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	if not is_instance_valid(owner_f) or not owner_f.active:
		queue_redraw()
		return
	_tick_cd = maxf(0.0, _tick_cd - delta)
	var target := owner_f.opp
	if is_instance_valid(target) and target.active and not target.ghost and not target.domain_invuln and target.tag_invuln <= 0.0 and not (target.state in [Fighter.S.KO, Fighter.S.FINISH_STUN, Fighter.S.SCRIPTED]):
		if target.grounded() and absf(target.position.x - position.x) < width * 0.5:
			if not target.is_blocking():
				target.slow_time = maxf(target.slow_time, 0.55)
			if not _entered:
				_entered = true
				_tick_cd = 0.6
				target.hp = maxf(1.0, target.hp - 38.0 * owner_f.dmg_mult())
				target.flash = 0.7
				owner_f.spark.emit(target.position + Vector2(0, -130), "¡COLD BREW! -VEL", Color("4cc9f0"))
				Sfx.play("puddle_splash")
			elif _tick_cd <= 0.0:
				_tick_cd = 0.65
				target.hp = maxf(1.0, target.hp - 18.0 * owner_f.dmg_mult())
				target.flash = 0.45
				owner_f.spark.emit(target.position + Vector2(0, -120), "¡HELADO!", Color("4cc9f0"))
		else:
			_entered = false
	queue_redraw()


func _draw() -> void:
	var a := clampf(life / 1.0, 0.0, 1.0)
	var t := float(Time.get_ticks_msec()) * 0.004

	if not _frames.is_empty():
		var idx := mini(1, int(_t / 0.08)) if _t < 0.16 else (2 + (int((_t - 0.16) * 8.0) % mini(4, _frames.size() - 2)))
		var ftex: Texture2D = _frames[idx]
		draw_texture_rect(ftex, Rect2(-130, -145, 260, 165), false, Color(1, 1, 1, 0.94 * a))
		return

	# 1. Remolino oscuro de café en perspectiva sobre el suelo
	_draw_coffee_swirl(t, a)

	# 2. Textura base de charco si existe
	if _tex != null:
		if _is_miguel_spill:
			draw_texture_rect(_tex, Rect2(-width * 0.44, -68.0, width * 0.88, 86.0), false, Color(1, 1, 1, a * 0.85))
		else:
			draw_texture_rect(_tex, Rect2(-width * 0.5, -34.0, width, 52.0), false, Color(1, 1, 1, a * 0.85))

	# 3. Ondas de ralentización y anillos de aroma dorados
	_draw_aroma_and_ripples(t, a)

	# 4. Volutas de vapor burbujeante y burbujas de café
	_draw_steam_and_bubbles(t, a)


func _draw_coffee_swirl(t: float, a: float) -> void:
	# Perspectiva de suelo elíptica
	draw_set_transform(Vector2(0, -6.0), 0.0, Vector2(1.0, 0.28))

	var rad_base := width * 0.52
	# Charco base de café negro profundo
	draw_circle(Vector2.ZERO, rad_base, Color(col_coffee_deep, 0.88 * a))
	draw_circle(Vector2.ZERO, rad_base * 0.82, Color(col_coffee_mid, 0.85 * a))

	# Remolino espiral de crema dorada de espresso
	var swirl_segs := 36
	for arm in 3:
		var pts: PackedVector2Array = []
		var arm_rot := float(arm) * (TAU / 3.0) + t * 1.5
		for s in range(swirl_segs):
			var frac := float(s) / float(swirl_segs)
			var cur_rad := frac * rad_base * 0.78
			var ang := arm_rot + frac * 4.2
			pts.append(Vector2(cos(ang) * cur_rad, sin(ang) * cur_rad))
		if pts.size() >= 2:
			draw_polyline(pts, Color(col_crema, 0.45 * a), 4.5)
			draw_polyline(pts, Color(col_gold_aroma, 0.65 * a), 2.0)

	# Borde helado de cold brew
	draw_arc(Vector2.ZERO, rad_base, 0.0, TAU, 44, Color(col_frost_ice, 0.45 * a), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_aroma_and_ripples(t: float, a: float) -> void:
	draw_set_transform(Vector2(0, -6.0), 0.0, Vector2(1.0, 0.28))
	var rad_base := width * 0.5

	# Ondas de propagación concéntricas que se expanden y frenan
	for r in 3:
		var prog := fmod(t * 0.65 + float(r) * 0.33, 1.0)
		var rip_rad := prog * rad_base
		var rip_alpha := (1.0 - prog) * 0.75 * a
		draw_arc(Vector2.ZERO, rip_rad, 0.0, TAU, 36, Color(col_frost_ice, rip_alpha * 0.6), 2.2)
		draw_arc(Vector2.ZERO, rip_rad * 0.85, 0.0, TAU, 32, Color(col_crema, rip_alpha * 0.7), 2.0)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Anillos dorados de aroma elevándose en el aire
	for ar in 3:
		var prog_ar := fmod(t * 0.4 + float(ar) * 0.33, 1.0)
		var ar_y := -10.0 - prog_ar * 42.0
		var ar_r := 28.0 + prog_ar * 24.0
		var ar_alpha := sin(prog_ar * PI) * 0.65 * a
		draw_set_transform(Vector2(0, ar_y), 0.0, Vector2(1.0, 0.32))
		draw_arc(Vector2.ZERO, ar_r, 0.0, TAU, 28, Color(col_gold_aroma, ar_alpha), 2.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_steam_and_bubbles(t: float, a: float) -> void:
	# 7 volutas de vapor ascendentes con balanceo sinusoidal
	for i in 7:
		var bx := -width * 0.38 + float(i) * (width * 0.12)
		var prog := fmod(t * 0.5 + float(i) * 0.19, 1.0)
		var sway := sin(t * 2.5 + float(i) * 1.4) * 8.0
		var by := -8.0 - prog * 55.0
		var ba := sin(prog * PI) * 0.80 * a
		var r := 4.5 + prog * 6.5

		# Voluta de vapor suave
		draw_circle(Vector2(bx + sway, by), r, Color(col_steam, ba * 0.35))
		draw_circle(Vector2(bx + sway * 0.8, by), r * 0.6, Color(col_frost_ice, ba * 0.25))

	# Burbujas de café hirviendo / efervesciendo en la superficie
	for b in 6:
		var b_angle := float(b) * 1.05 + t * 0.8
		var dist := 25.0 + float(b % 3) * 35.0
		var b_pos := Vector2(cos(b_angle) * dist, -6.0 + sin(b_angle) * dist * 0.28)
		var b_life := sin(t * 4.0 + float(b) * 2.0)
		if b_life > 0.0:
			var br := 3.0 + b_life * 3.0
			draw_circle(b_pos, br, Color(col_crema, 0.65 * a))
			draw_arc(b_pos, br, 0.0, TAU, 12, Color(col_gold_aroma, 0.85 * a), 1.5)
			draw_circle(b_pos + Vector2(-1, -1), 1.0, Color(1, 1, 1, 0.85 * a))
