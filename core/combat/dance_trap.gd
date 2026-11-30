class_name DanceTrap
extends Node2D
## Trampa de Ronald ("Pista Electrizante"):
## Baldosa iluminada retro de los 80s en el suelo; al pisarla el rival, detona en haces disco cian/magenta.

var owner_f: Fighter
var life: float = 6.0
var width: float = 195.0
var triggered: bool = false
var _t: float = 0.0


func setup(f: Fighter) -> void:
	owner_f = f
	z_index = 5
	add_to_group("projectiles")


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
				a.key = "dance_trap"
				a.damage = 68.0
				a.hitstun = 26
				a.blockstun = 14
				a.knockback = 240.0
				a.launch = 480.0
				target.take_hit(owner_f, a)
				Sfx.play("trap_boom")
				BinaryBurst.spawn(get_parent(), position + Vector2(0, -45), 18, Color("22d3ee"))
				BinaryBurst.spawn(get_parent(), position + Vector2(0, -45), 14, Color("f472b6"))
				owner_f.spark.emit(position + Vector2(0, -80), "¡A BAILAR!", Color("22d3ee"))
				queue_free()
				return
	queue_redraw()


func _draw() -> void:
	var a := clampf(life / 0.8, 0.0, 1.0)
	var pulse := 0.85 + 0.15 * sin(_t * 8.0)
	draw_set_transform(Vector2(0, -4.0), 0.0, Vector2(1.0, 0.30))
	draw_rect(Rect2(-92.0 * pulse, -92.0 * pulse, 184.0 * pulse, 184.0 * pulse), Color(0.08, 0.04, 0.20, 0.85 * a))
	var cols := [Color("22d3ee"), Color("f472b6"), Color("fbbf24"), Color("a855f7")]
	var step := 44.0
	var idx := 0
	for gx in range(-2, 2):
		for gy in range(-2, 2):
			var c: Color = cols[(idx + int(_t * 6.0)) % cols.size()]
			c.a = 0.78 * a
			draw_rect(Rect2(float(gx) * step + 2.0, float(gy) * step + 2.0, step - 4.0, step - 4.0), c)
			idx += 1
	draw_rect(Rect2(-92.0 * pulse, -92.0 * pulse, 184.0 * pulse, 184.0 * pulse), Color(1.0, 1.0, 1.0, 0.9 * a), false, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
