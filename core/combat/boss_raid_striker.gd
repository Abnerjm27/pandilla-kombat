class_name BossRaidStriker
extends Node2D
## Ataque telegrafiado desde los tronos en El Consejo del Parche:
## entrada animada (jump_fwd -> golpe 18fps -> jump_back), estela afterimage y objetos animados.

signal finished(boss_idx: int)

const TELEGRAPH_TIME := 0.65
const STRIKE_TIME := 0.62
const GROUND_Y := 600.0
const SPRITE_DRAW_H := 208.0

static var _tex_cache: Dictionary = {}


static func clear_cache() -> void:
	_tex_cache.clear()

var _boss_id: String = ""
var _boss_idx: int = 0
var _target: Fighter = null
var _time: float = 0.0
var _struck: bool = false
var _parried: bool = false

var _color: Color = Color("ff4d6d")
var _mode: String = "drop"
var _target_x: float = 0.0
var _rush_dir: float = -1.0
var _raid_rect: Rect2 = Rect2()

var _enter_frames: Array[Texture2D] = []
var _strike_frames: Array[Texture2D] = []
var _exit_frames: Array[Texture2D] = []
var _obj_frames: Array[Texture2D] = []
var _alt_obj_frames: Array[Texture2D] = []
var _spark_angles: Array[float] = []
var _trail: Array[Dictionary] = []
var _trail_acc: float = 0.0
var _squash: Vector2 = Vector2.ONE


func setup(boss_id: String, boss_idx: int, target: Fighter) -> void:
	_boss_id = boss_id
	_boss_idx = boss_idx
	_target = target
	z_index = 28
	_load_profile()
	_compute_raid_zone()
	for i in 10:
		_spark_angles.append(-PI + float(i) * (PI / 9.0))


func _load_profile() -> void:
	var c_dir := _char_dir(_boss_id)
	_enter_frames = _load_seq("res://assets/characters/%s/jump_fwd/jump_fwd_%%02d.png" % c_dir, 8)
	_exit_frames = _load_seq("res://assets/characters/%s/jump_back/jump_back_%%02d.png" % c_dir, 8)
	match _boss_id:
		"c2":
			_mode = "drop"
			_color = Color("ff4d6d")
			_strike_frames = _load_seq("res://assets/characters/juls/air/air_%02d.png", 8)
			_obj_frames = _load_list([
				"res://assets/vfx/cards/card_as.png",
				"res://assets/vfx/cards/card_10s.png",
				"res://assets/vfx/cards/card_6h.png",
				"res://assets/vfx/cards/card_7c.png",
				"res://assets/vfx/cards/card_9d.png",
			])
			_alt_obj_frames = _load_seq("res://assets/vfx/cards/getsuga16_%02d.png", 8)
		"c3":
			_mode = "rush"
			_color = Color("ff8800")
			_strike_frames = _load_seq("res://assets/characters/david/heavy/heavy_%02d.png", 8)
			_obj_frames = _load_seq("res://assets/vfx/moto/moto_%02d.png", 8)
		"c5":
			_mode = "drop"
			_color = Color("a855f7")
			_strike_frames = _load_seq("res://assets/characters/negro/cast_code/cast_code_%02d.png", 8)
			_obj_frames = _load_seq("res://assets/vfx/stress/ball_%02d.png", 8)
		"c7":
			_mode = "drop"
			_color = Color("fbbf24")
			_strike_frames = _load_seq("res://assets/characters/profe/air/air_%02d.png", 8)
			_obj_frames = _load_seq("res://assets/vfx/profe/domain_proj_%02d.png", 8)
			_alt_obj_frames = _load_seq("res://assets/vfx/profe/error_proj_%02d.png", 8)
		"c10":
			_mode = "rush"
			_color = Color("f43f5e")
			_strike_frames = _load_seq("res://assets/characters/fabian/heavy/heavy_%02d.png", 8)
			_obj_frames = _load_seq("res://assets/vfx/fabian/mugetsu_proj_%02d.png", 8)
		_:
			_mode = "drop"
			_color = Color("e2e8f0")


static func _char_dir(id: String) -> String:
	match id:
		"c2": return "juls"
		"c3": return "david"
		"c5": return "negro"
		"c7": return "profe"
		"c10": return "fabian"
		_: return "juls"


static func _cached_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex != null:
		_tex_cache[path] = tex
	return tex


func _load_seq(pattern: String, count: int) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for i in count:
		var t := _cached_tex(pattern % i)
		if t != null:
			out.append(t)
	return out


func _load_list(paths: Array[String]) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for p in paths:
		var t := _cached_tex(p)
		if t != null:
			out.append(t)
	return out


func _compute_raid_zone() -> void:
	var tx: float = _target.position.x if is_instance_valid(_target) else 0.0
	_target_x = clampf(tx, -460.0, 460.0)
	_rush_dir = -1.0 if tx >= 0.0 else 1.0
	match _boss_id:
		"c3", "c10":
			_raid_rect = Rect2(-520.0, GROUND_Y - 120.0, 1040.0, 120.0)
		"c2":
			_raid_rect = Rect2(_target_x - 75.0, 120.0, 150.0, GROUND_Y - 120.0)
		_:
			_raid_rect = Rect2(_target_x - 88.0, 260.0, 176.0, GROUND_Y - 260.0)


func _process(delta: float) -> void:
	_time += delta
	_squash = _squash.lerp(Vector2.ONE, minf(1.0, delta * 12.0))
	_trail_acc += delta
	if _trail_acc >= 0.032:
		_trail_acc = 0.0
		var pose := _sample_boss_pose()
		if pose.tex != null and pose.alpha > 0.12:
			_trail.append(pose)
			if _trail.size() > 4:
				_trail.pop_front()
	if not _struck and _time >= TELEGRAPH_TIME:
		_struck = true
		_squash = Vector2(1.18, 0.84)
		_execute_strike()
	if _time >= TELEGRAPH_TIME + STRIKE_TIME:
		finished.emit(_boss_idx)
		queue_free()
		return
	queue_redraw()


func _pick_anim_frame(seq: Array[Texture2D], fallback: Array[Texture2D], fps: float, t_off: float) -> Texture2D:
	var use_seq := seq if not seq.is_empty() else fallback
	if use_seq.is_empty():
		return null
	var idx := clampi(int(maxf(0.0, _time - t_off) * fps), 0, use_seq.size() - 1) if t_off >= 0.0 else (int(_time * fps) % use_seq.size())
	return use_seq[idx]


func _sample_boss_pose() -> Dictionary:
	var enter_end := TELEGRAPH_TIME * 0.42
	var strike_end := TELEGRAPH_TIME + STRIKE_TIME * 0.36
	var post_t := _time - TELEGRAPH_TIME
	var post_p := clampf(post_t / STRIKE_TIME, 0.0, 1.0)
	var flip_h := (_target_x < 0.0) if _mode == "drop" else (_rush_dir < 0.0)

	var pos := Vector2(_target_x, GROUND_Y - 10.0)
	var alpha := 1.0
	var tex: Texture2D = null

	if _mode == "drop":
		var drop_p := clampf((_time - enter_end * 0.7) / (TELEGRAPH_TIME - enter_end * 0.7), 0.0, 1.0)
		var boss_x := _target_x + (_rush_dir * 46.0 if _boss_id == "c2" else 0.0)
		if _time < enter_end:
			var ep := _time / enter_end
			pos = Vector2(boss_x, lerpf(210.0, 145.0, sin(ep * PI * 0.5)))
			alpha = clampf(ep * 2.4, 0.0, 1.0)
			tex = _pick_anim_frame(_enter_frames, _strike_frames, 16.0, 0.0)
		elif _time < strike_end:
			pos = Vector2(boss_x, lerpf(145.0, GROUND_Y - 10.0, drop_p * drop_p))
			alpha = 1.0
			tex = _pick_anim_frame(_strike_frames, _enter_frames, 20.0, -1.0)
		else:
			var ex_p := clampf((_time - strike_end) / ((TELEGRAPH_TIME + STRIKE_TIME) - strike_end), 0.0, 1.0)
			pos = Vector2(boss_x - _rush_dir * ex_p * 55.0, lerpf(GROUND_Y - 10.0, 210.0, ex_p * ex_p))
			alpha = clampf(1.0 - pow(ex_p, 1.4), 0.0, 1.0)
			tex = _pick_anim_frame(_exit_frames, _strike_frames, 16.0, strike_end)
	else:
		var start_x := -640.0 if _rush_dir > 0.0 else 640.0
		var end_x := 660.0 if _rush_dir > 0.0 else -660.0
		var stage_x := start_x + _rush_dir * 120.0
		if _time < enter_end:
			var ep := _time / enter_end
			pos = Vector2(lerpf(start_x * 0.85, stage_x, ep), lerpf(255.0, GROUND_Y - 6.0, ep * ep))
			alpha = clampf(ep * 2.2, 0.0, 1.0)
			tex = _pick_anim_frame(_enter_frames, _strike_frames, 16.0, 0.0)
		elif post_p < 0.72:
			var rush_p := clampf((_time - enter_end) / (TELEGRAPH_TIME + STRIKE_TIME * 0.72 - enter_end), 0.0, 1.0)
			pos = Vector2(lerpf(stage_x, end_x, rush_p), GROUND_Y - 6.0)
			alpha = 1.0
			tex = _pick_anim_frame(_strike_frames, _enter_frames, 20.0, -1.0)
		else:
			var ex_p := clampf((post_p - 0.72) / 0.28, 0.0, 1.0)
			pos = Vector2(end_x, GROUND_Y - 6.0 - ex_p * 95.0)
			alpha = clampf(1.0 - ex_p, 0.0, 1.0)
			tex = _pick_anim_frame(_exit_frames, _strike_frames, 16.0, -1.0)

	return {"tex": tex, "pos": pos, "flip": flip_h, "alpha": alpha}


func _execute_strike() -> void:
	if not is_instance_valid(_target) or not _target.visible or not _target.active or _target.ghost or _target.domain_invuln or _target.hp <= 0.0:
		return
	var p_rect := Rect2(_target.position.x - 32.0, _target.position.y - 125.0, 64.0, 125.0)
	if not p_rect.intersects(_raid_rect):
		return
	if _target.tag_invuln > 0.0 or _target.state in [Fighter.S.KO, Fighter.S.FINISH_STUN, Fighter.S.SCRIPTED]:
		return
	var at := _target.position + Vector2(0, -110)
	if _target.is_blocking() and _target._parry_window > 0.0:
		_parried = true
		_target._parry_window = 0.0
		_target.state = Fighter.S.BLOCKSTUN
		_target.stun_frames = 4
		_target.meter = minf(100.0, _target.meter + 18.0)
		_target.tag_invuln = 0.45
		_target.spark.emit(_target.position + Vector2(0, -180), "¡PARRY AL CONSEJO!", Color("70f3ff"))
		Sfx.play("block")
		return
	var blocked: bool = _target.is_blocking()
	var dmg: float = 18.0 if blocked else 62.0
	_target.hp = maxf(0.0, _target.hp - dmg)
	_target.vel.x = (-1.0 if _target.position.x >= _raid_rect.get_center().x else 1.0) * (160.0 if blocked else 360.0)
	_target.sf = 0.0
	if blocked:
		_target.state = Fighter.S.BLOCKSTUN
		_target.stun_frames = 12
		_target.spark.emit(at, "BLOQ", Color("9ad1ff"))
		Sfx.play("block")
	else:
		_target.vel.y = -210.0
		_target.state = Fighter.S.HITSTUN
		_target.stun_frames = 18
		_target.flash = 1.0
		_target.spark.emit(at, "¡INCURSIÓN!", _color)
		_target.shake.emit(7.0)
		Sfx.play("hit_heavy")
	if _target.hp <= 0.0:
		_target.die()


func _draw() -> void:
	if _mode == "rush":
		_draw_rush_raid()
	else:
		_draw_drop_raid()


func _draw_trail_ghosts() -> void:
	var n := _trail.size()
	for i in n:
		var tr: Dictionary = _trail[i]
		var t_tex: Texture2D = tr.get("tex", null)
		if t_tex == null:
			continue
		var frac := float(i + 1) / float(maxi(1, n + 1))
		var col := Color(lerpf(1.0, _color.r, 0.55), lerpf(1.0, _color.g, 0.55), lerpf(1.0, _color.b, 0.55), frac * 0.34)
		_draw_sprite_bottom(t_tex, tr["pos"], SPRITE_DRAW_H, bool(tr["flip"]), col, Vector2.ONE)


func _draw_drop_raid() -> void:
	var half_w := _raid_rect.size.x * 0.5
	var tele_p := clampf(_time / TELEGRAPH_TIME, 0.0, 1.0)
	var post_t := _time - TELEGRAPH_TIME
	var post_p := clampf(post_t / STRIKE_TIME, 0.0, 1.0)

	var reticle_a := (0.45 + 0.45 * tele_p) if post_t < 0.0 else (1.0 - post_p) * 0.85
	_draw_ground_reticle(_target_x, GROUND_Y - 4.0, half_w, reticle_a, tele_p)

	if post_t < 0.22:
		var beam_a := (0.26 * tele_p) if post_t < 0.0 else 0.26 * (1.0 - post_t / 0.22)
		var beam_w := 16.0 + 12.0 * sin(tele_p * PI)
		draw_line(Vector2(_target_x, 55.0), Vector2(_target_x, GROUND_Y - 6.0),
			Color(_color.r, _color.g, _color.b, beam_a), beam_w, true)
		draw_line(Vector2(_target_x, 55.0), Vector2(_target_x, GROUND_Y - 6.0),
			Color(1.0, 1.0, 1.0, beam_a * 0.65), 3.5, true)

	var drop_p := clampf((_time - TELEGRAPH_TIME * 0.32) / (TELEGRAPH_TIME * 0.68), 0.0, 1.0)
	_draw_drop_objects(drop_p, post_t, post_p)

	_draw_trail_ghosts()
	var pose := _sample_boss_pose()
	if pose.tex != null and pose.alpha > 0.02:
		_draw_sprite_bottom(pose.tex, pose.pos, SPRITE_DRAW_H, pose.flip,
			Color(1.0, 1.0, 1.0, pose.alpha), _squash)

	if post_t >= 0.0:
		_draw_impact_burst(Vector2(_target_x, GROUND_Y - 8.0), half_w * 1.35, post_p)


func _draw_drop_objects(drop_p: float, post_t: float, post_p: float) -> void:
	if _obj_frames.is_empty():
		return
	var fade := 1.0 if post_t < 0.0 else maxf(0.0, 1.0 - post_p * 1.35)
	if fade <= 0.02:
		return
	var tint := Color(1.0, 1.0, 1.0, fade)

	if _boss_id == "c2":
		for k in _obj_frames.size():
			var local_p := clampf((_time - float(k) * 0.055) / (TELEGRAPH_TIME * 0.72), 0.0, 1.0)
			if local_p <= 0.0:
				continue
			var cx := _target_x + (float(k) - 2.0) * 32.0
			var cy := lerpf(-40.0, GROUND_Y - 26.0, local_p * local_p)
			if post_t >= 0.0:
				cy += post_p * 28.0
			_draw_sprite_centered(_obj_frames[k], Vector2(cx, cy), 68.0, float(k) * 0.7 + _time * (9.0 if k % 2 == 0 else -9.0), false, tint)
		if post_t >= 0.0 and not _alt_obj_frames.is_empty():
			var slash_tex := _alt_obj_frames[clampi(int(post_p * 8.0), 0, _alt_obj_frames.size() - 1)]
			_draw_sprite_centered(slash_tex, Vector2(_target_x, GROUND_Y - 78.0), 175.0, 0.0, _target_x < 0.0, tint)
	elif _boss_id == "c7":
		var oy := lerpf(-60.0, GROUND_Y - 65.0, drop_p * drop_p)
		if post_t >= 0.0:
			oy = GROUND_Y - 65.0 + sin(post_p * PI) * -14.0
		var main_tex := _obj_frames[int(_time * 18.0) % _obj_frames.size()]
		_draw_sprite_centered(main_tex, Vector2(_target_x, oy), 125.0, _time * 3.2, false, tint)
		if not _alt_obj_frames.is_empty():
			var alt_tex := _alt_obj_frames[int(_time * 20.0) % _alt_obj_frames.size()]
			for side in [-1.0, 1.0]:
				var sy := oy - 48.0 * (1.0 - drop_p)
				_draw_sprite_centered(alt_tex, Vector2(_target_x + side * 66.0, sy), 88.0, -side * _time * 4.0, false, tint)
	else:
		var oy := lerpf(-70.0, GROUND_Y - 68.0, drop_p * drop_p)
		var sc := lerpf(96.0, 168.0, drop_p)
		if post_t >= 0.0:
			sc += post_p * 42.0
		var tex := _obj_frames[int(_time * 18.0) % _obj_frames.size()]
		_draw_sprite_centered(tex, Vector2(_target_x, oy), sc, _time * 4.5, false, tint)


func _draw_rush_raid() -> void:
	var tele_p := clampf(_time / TELEGRAPH_TIME, 0.0, 1.0)
	var post_t := _time - TELEGRAPH_TIME
	var post_p := clampf(post_t / STRIKE_TIME, 0.0, 1.0)

	var lane_a := (0.35 + 0.5 * tele_p) if post_t < 0.0 else (1.0 - post_p) * 0.7
	var top_y := GROUND_Y - 118.0
	var bot_y := GROUND_Y - 6.0
	var x0 := _raid_rect.position.x
	var x1 := _raid_rect.end.x
	var rail_col := Color(_color.r, _color.g, _color.b, lane_a)
	draw_line(Vector2(x0, top_y), Vector2(x1, top_y), rail_col, 2.5, true)
	draw_line(Vector2(x0, bot_y), Vector2(x1, bot_y), rail_col, 3.0, true)

	var mid_y := (top_y + bot_y) * 0.5
	var shift := fmod(_time * 380.0, 110.0) * _rush_dir
	for i in range(-4, 5):
		var cx := float(i) * 110.0 + shift
		if cx < x0 + 20.0 or cx > x1 - 20.0:
			continue
		var chev := PackedVector2Array([
			Vector2(cx, mid_y - 22.0),
			Vector2(cx + _rush_dir * 18.0, mid_y),
			Vector2(cx, mid_y + 22.0),
		])
		draw_polyline(chev, Color(_color.r, _color.g, _color.b, lane_a * 0.85), 3.0, true)

	_draw_trail_ghosts()
	var pose := _sample_boss_pose()
	var tint := Color(1.0, 1.0, 1.0, pose.alpha)
	if pose.tex != null and pose.alpha > 0.02:
		_draw_sprite_bottom(pose.tex, pose.pos - Vector2(_rush_dir * 32.0, 0.0), SPRITE_DRAW_H, pose.flip, tint, _squash)

	if not _obj_frames.is_empty() and pose.alpha > 0.02:
		var o_tex := _obj_frames[int(_time * 18.0) % _obj_frames.size()]
		var obj_size := 182.0 if _boss_id == "c3" else 164.0
		var obj_y: float = pose.pos.y - (74.0 if _boss_id == "c3" else 92.0)
		_draw_sprite_centered(o_tex, Vector2(pose.pos.x + _rush_dir * 34.0, obj_y), obj_size, 0.0, pose.flip, tint)

	if post_t >= 0.0:
		_draw_impact_burst(Vector2(_target_x, GROUND_Y - 12.0), 120.0, post_p)


func _draw_ground_reticle(cx: float, cy: float, radius: float, alpha: float, pulse_p: float) -> void:
	if alpha <= 0.01:
		return
	draw_set_transform(Vector2(cx, cy), 0.0, Vector2(1.0, 0.32))
	var r_outer := radius * (1.08 - 0.14 * sin(pulse_p * PI * 3.0))
	draw_arc(Vector2.ZERO, r_outer, 0.0, TAU, 36, Color(_color.r, _color.g, _color.b, alpha * 0.9), 4.0, true)
	draw_arc(Vector2.ZERO, radius * 0.62, 0.0, TAU, 28, Color(1.0, 1.0, 1.0, alpha * 0.75), 2.5, true)
	draw_circle(Vector2.ZERO, radius * 0.92, Color(_color.r, _color.g, _color.b, alpha * 0.14))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_impact_burst(center: Vector2, max_r: float, post_p: float) -> void:
	var a := maxf(0.0, 1.0 - post_p)
	if a <= 0.02:
		return
	var ring_r := max_r * (0.25 + 0.85 * post_p)
	draw_set_transform(center, 0.0, Vector2(1.0, 0.36))
	draw_arc(Vector2.ZERO, ring_r, 0.0, TAU, 32, Color(_color.r, _color.g, _color.b, a * 0.95), 5.0, true)
	draw_arc(Vector2.ZERO, ring_r * 0.65, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, a * 0.85), 3.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for ang in _spark_angles:
		var d0 := max_r * 0.18 + post_p * max_r * 0.55
		var d1 := d0 + (26.0 * a)
		var dir := Vector2(cos(ang), sin(ang) * 0.75)
		draw_line(center + dir * d0, center + dir * d1,
			Color(1.0, 0.92, 0.7, a) if not _parried else Color("70f3ff", a), 3.0, true)


func _draw_sprite_bottom(tex: Texture2D, bottom_pos: Vector2, target_h: float, flip_h: bool, tint: Color, squash: Vector2) -> void:
	var sz := tex.get_size()
	if sz.y <= 0.0:
		return
	var sc := target_h / sz.y
	var w := sz.x * sc
	var h := sz.y * sc
	draw_set_transform(bottom_pos, 0.0, Vector2((-1.0 if flip_h else 1.0) * squash.x, squash.y))
	draw_texture_rect(tex, Rect2(-w * 0.5, -h, w, h), false, tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_sprite_centered(tex: Texture2D, center_pos: Vector2, target_size: float, rot: float, flip_h: bool, tint: Color) -> void:
	var sz := tex.get_size()
	var m := maxf(sz.x, sz.y)
	if m <= 0.0:
		return
	var sc := target_size / m
	var w := sz.x * sc
	var h := sz.y * sc
	draw_set_transform(center_pos, rot, Vector2(-1.0 if flip_h else 1.0, 1.0))
	draw_texture_rect(tex, Rect2(-w * 0.5, -h * 0.5, w, h), false, tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
