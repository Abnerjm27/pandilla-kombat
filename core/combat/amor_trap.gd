class_name AmorTrap
extends FloorTrapBase
## Emboscada de Pareja (Miguel): deja un punto de charla en el suelo; al pisarlo, Amor aparece de sorpresa y lanza al rival.

const VfxCacheClass = preload("res://core/combat/vfx_cache.gd")

var _seal_tex: Texture2D = null
var _frames: Array[Texture2D] = []


func setup(f: Fighter) -> void:
	_init_trap(f, 5)
	life = 6.0
	width = 190.0
	_frames = VfxCacheClass.get_seq("res://assets/vfx/eloquence/amor_trap_%02d.png")
	if _frames.is_empty():
		_seal_tex = VfxCacheClass.get_tex("res://assets/vfx/eloquence/amor_trap_seal.png")


func _on_triggered(target: Fighter) -> void:
	var face := 1 if target.position.x >= owner_f.position.x else -1
	if not (owner_f.domain_on or owner_f.transform_time > 0.0):
		AmorStriker.spawn(get_parent(), Vector2(target.position.x - float(face) * 42.0, owner_f.ground_y), face, "uppercut", false)
	else:
		BinaryBurst.spawn(get_parent(), Vector2(target.position.x, owner_f.ground_y - 90.0), 22, Color("ffd166"))
	_apply_trap_hit(target, "amor_trap", 68.0, 28, 14, 180.0, 560.0)
	Sfx.play("trap_boom")
	owner_f.spark.emit(position + Vector2(0, -60), "¡AMOR AL RESCATE!", Color("ffd166"))
	queue_free()


func _draw() -> void:
	var a := clampf(life / 1.0, 0.0, 1.0)
	if not _frames.is_empty():
		var idx := mini(1, int(_t / 0.08)) if _t < 0.16 else (2 + (int((_t - 0.16) * 8.0) % mini(4, _frames.size() - 2)))
		var ftex: Texture2D = _frames[idx]
		draw_texture_rect(ftex, Rect2(-105, -165, 210, 185), false, Color(1, 1, 1, 0.95 * a))
		return
	var t := Time.get_ticks_msec() * 0.005
	var pulse := 0.85 + 0.15 * sin(t * 2.4)
	if _seal_tex != null:
		draw_set_transform_matrix(Transform2D(0.0, Vector2(1.0, 0.30), 0.0, Vector2(0, -4.0)) * Transform2D(t * 0.6, Vector2.ZERO))
		var s := 180.0 * pulse
		draw_texture_rect(_seal_tex, Rect2(-s * 0.5, -s * 0.5, s, s), false, Color(1, 1, 1, 0.92 * a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_set_transform(Vector2(0, -4.0), 0.0, Vector2(1.0, 0.30))
		draw_circle(Vector2.ZERO, 86.0 * pulse, Color(0.11, 0.31, 0.85, 0.25 * a))
		draw_arc(Vector2.ZERO, 86.0 * pulse, 0.0, TAU, 40, Color(1.0, 0.82, 0.4, 0.85 * a), 4.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var font := ThemeDB.fallback_font
	var bob := sin(t * 2.8) * 4.0
	draw_rect(Rect2(-56, -42 + bob, 112, 26), Color(1, 1, 1, 0.92 * a))
	draw_rect(Rect2(-56, -42 + bob, 112, 26), Color(0.11, 0.31, 0.85, a), false, 2.5)
	draw_string(font, Vector2(-54, -24 + bob), "HABLEMOS...", HORIZONTAL_ALIGNMENT_CENTER, 108, 13, Color(0.08, 0.12, 0.25, a))
