class_name Projectile
extends Node2D
## Proyectil genérico: código para Abner, naipes para Juls, fichas para David y burbuja de labia para Miguel.

const VfxCacheClass = preload("res://core/combat/vfx_cache.gd")

var shooter: Fighter
var atk: AttackData
var dir: int = 1
var life: float = 3.0
var vel: Vector2 = Vector2.ZERO
var spin_speed: float = 0.0
var visual_only: bool = false
var _rot: float = 0.0
var _anim_t: float = 0.0
var _card_tex: Texture2D = null
var _ball_frames: Array[Texture2D] = []
var _moto_frames: Array[Texture2D] = []
var _monster_frames: Array[Texture2D] = []
var _bottle_frames: Array[Texture2D] = []
var _bottle_domain_frames: Array[Texture2D] = []
var _profe_frames: Array[Texture2D] = []
var _carito_frames: Array[Texture2D] = []
var _abner_frames: Array[Texture2D] = []
var _speech_frames: Array[Texture2D] = []
var _speech_domain_frames: Array[Texture2D] = []
var _getsuga_frames: Array[Texture2D] = []
var _ronald_frames: Array[Texture2D] = []
var _fabian_frames: Array[Texture2D] = []
var _santiago_frames: Array[Texture2D] = []
var _borrego_frames: Array[Texture2D] = []
var _wilson_frames: Array[Texture2D] = []
var _sergio_frames: Array[Texture2D] = []
var _miss_english_frames: Array[Texture2D] = []
var _rrota_frames: Array[Texture2D] = []
var _parcial_frames: Array[Texture2D] = []
var _bug_frames: Array[Texture2D] = []
var _entrega_frames: Array[Texture2D] = []
var _astrid_frames: Array[Texture2D] = []
var _is_card: bool = false
var _is_chip: bool = false
var _is_speech: bool = false
var _is_speech_domain: bool = false
var _is_ball: bool = false
var _is_demon_ball: bool = false
var _is_abner_404: bool = false
var _is_moto: bool = false
var _is_bottle: bool = false
var _is_bottle_domain: bool = false
var _is_cmd_monster: bool = false
var _is_profe_error: bool = false
var _is_profe_domain: bool = false
var _is_carito: bool = false
var _is_carito_heavy: bool = false
var _is_getsuga_16: bool = false
var _is_ronald: bool = false
var _is_ronald_disco: bool = false
var _is_fabian: bool = false
var _is_fabian_mugetsu: bool = false
var _is_santiago: bool = false
var _is_santiago_titan: bool = false
var _is_borrego: bool = false
var _is_borrego_angel: bool = false
var _is_wilson: bool = false
var _is_wilson_summit: bool = false
var _is_sergio: bool = false
var _is_sergio_crescendo: bool = false
var _is_miss_english: bool = false
var _is_miss_english_exam: bool = false
var _is_rrota: bool = false
var _is_rrota_blizzard: bool = false
var _is_parcial: bool = false
var _is_parcial_verdict: bool = false
var _is_bug: bool = false
var _is_bug_fatal: bool = false
var _is_entrega: bool = false
var _is_entrega_zero: bool = false
var _is_astrid: bool = false
var _is_astrid_heavy: bool = false
var _glow_col: Color = Color("e63946")


func setup(f: Fighter, a: AttackData, d: int, angle_deg: float = 0.0, card_tex_path: String = "") -> void:
	shooter = f
	atk = a
	dir = d
	z_index = 12
	add_to_group("projectiles")
	if not visual_only:
		add_to_group("active_projectiles")
	var rad := deg_to_rad(angle_deg)
	vel = Vector2(cos(rad) * float(dir), sin(rad)) * a.proj_speed
	_is_moto = (f != null and f.data.id == "c3" and (a.key == "sb" or card_tex_path == "moto_wheelie"))
	_is_chip = (f != null and f.data.id == "c3" and not _is_moto)
	_is_speech = (f != null and f.data.id == "c4")
	_is_ball = (f != null and f.data.id == "c5")
	_is_bottle = (f != null and f.data.id == "c6")
	_is_profe_error = (f != null and f.data.id == "c7")
	_is_carito = (f != null and f.data.id == "c8")
	_is_getsuga_16 = (f != null and f.data.id == "c2" and (a.key == "getsuga_16" or ((f.domain_on or f.transform_time > 0.0) and a.key == "sb")))
	_is_ronald = (f != null and f.data.id == "c9")
	_is_fabian = (f != null and f.data.id == "c10")
	_is_santiago = (f != null and f.data.id == "c11")
	_is_borrego = (f != null and f.data.id == "c12")
	_is_wilson = (f != null and f.data.id == "c13")
	_is_sergio = (f != null and f.data.id == "c14")
	_is_miss_english = (f != null and f.data.id == "c15")
	_is_rrota = (f != null and f.data.id == "c16")
	_is_parcial = (f != null and f.data.id == "c17")
	_is_bug = (f != null and f.data.id == "c18")
	_is_entrega = (f != null and f.data.id == "c19")
	_is_astrid = (f != null and f.data.id == "c20")
	_is_cmd_monster = (f != null and f.data.id == "c1" and a.key == "sb")
	_is_card = not _is_moto and not _is_chip and not _is_speech and not _is_ball and not _is_bottle and not _is_cmd_monster and not _is_profe_error and not _is_carito and not _is_getsuga_16 and not _is_ronald and not _is_fabian and not _is_santiago and not _is_borrego and not _is_wilson and not _is_sergio and not _is_miss_english and not _is_rrota and not _is_parcial and not _is_bug and not _is_entrega and not _is_astrid and (a.proj_text.find("♠") != -1 or a.proj_text.find("♥") != -1 or (f != null and f.data.id == "c2"))
	if _is_getsuga_16:
		_glow_col = Color("e63946")
		spin_speed = 0.0
		_getsuga_frames = VfxCacheClass.get_seq("res://assets/vfx/cards/getsuga16_%02d.png")
	elif _is_ronald:
		_is_ronald_disco = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("f472b6") if _is_ronald_disco else Color("22d3ee")
		spin_speed = 0.0
		var rpref := "disco_proj" if _is_ronald_disco else "sound_proj"
		_ronald_frames = VfxCacheClass.get_seq("res://assets/vfx/ronald/%s_%%02d.png" % rpref)
	elif _is_fabian:
		_is_fabian_mugetsu = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("e63946") if _is_fabian_mugetsu else Color("2dd4bf")
		spin_speed = 0.0
		var fpref := "mugetsu_proj" if _is_fabian_mugetsu else "matrix_proj"
		_fabian_frames = VfxCacheClass.get_seq("res://assets/vfx/fabian/%s_%%02d.png" % fpref)
	elif _is_santiago:
		_is_santiago_titan = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("fb923c") if _is_santiago_titan else Color("f59e0b")
		spin_speed = 0.0
		var spref := "titan_proj" if _is_santiago_titan else "plate_proj"
		_santiago_frames = VfxCacheClass.get_seq("res://assets/vfx/santiago/%s_%%02d.png" % spref)
	elif _is_borrego:
		_is_borrego_angel = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("fde047") if _is_borrego_angel else Color("38bdf8")
		spin_speed = 0.0
		var bpref := "seraph_proj" if _is_borrego_angel else "feather_proj"
		_borrego_frames = VfxCacheClass.get_seq("res://assets/vfx/borrego/%s_%%02d.png" % bpref)
	elif _is_wilson:
		_is_wilson_summit = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("fbbf24") if _is_wilson_summit else Color("10b981")
		spin_speed = 0.0
		var wpref := "summit_proj" if _is_wilson_summit else "wind_proj"
		_wilson_frames = VfxCacheClass.get_seq("res://assets/vfx/wilson/%s_%%02d.png" % wpref)
	elif _is_sergio:
		_is_sergio_crescendo = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("e2e8f0") if _is_sergio_crescendo else Color("00f0d4")
		spin_speed = 0.0
		var srpref := "crescendo_proj" if _is_sergio_crescendo else "freq_proj"
		_sergio_frames = VfxCacheClass.get_seq("res://assets/vfx/sergio/%s_%%02d.png" % srpref)
	elif _is_miss_english:
		_is_miss_english_exam = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("ef4444") if _is_miss_english_exam else Color("facc15")
		spin_speed = 0.0
		var mepref := "exam_proj" if _is_miss_english_exam else "verb_proj"
		_miss_english_frames = VfxCacheClass.get_seq("res://assets/vfx/miss_english/%s_%%02d.png" % mepref)
	elif _is_rrota:
		_is_rrota_blizzard = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("bae6fd") if _is_rrota_blizzard else Color("38bdf8")
		spin_speed = 0.0
		var rrpref := "blizzard_orb" if _is_rrota_blizzard else "ice_lance"
		_rrota_frames = VfxCacheClass.get_seq("res://assets/vfx/rrota/%s_%%02d.png" % rrpref)
	elif _is_parcial:
		_is_parcial_verdict = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("facc15") if _is_parcial_verdict else Color("ef4444")
		spin_speed = 0.0
		var pcpref := "verdict_seal" if _is_parcial_verdict else "crimson_sheet"
		_parcial_frames = VfxCacheClass.get_seq("res://assets/vfx/el_parcial/%s_%%02d.png" % pcpref)
	elif _is_bug:
		_is_bug_fatal = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("0ea5e9") if _is_bug_fatal else Color("22c55e")
		spin_speed = 0.0
		var bugpref := "fatal_window" if _is_bug_fatal else "null_cube"
		_bug_frames = VfxCacheClass.get_seq("res://assets/vfx/el_bug/%s_%%02d.png" % bugpref)
	elif _is_entrega:
		_is_entrega_zero = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("ef4444") if _is_entrega_zero else Color("f59e0b")
		spin_speed = 0.0
		_entrega_frames = VfxCacheClass.get_seq("res://assets/vfx/entrega_final/proj_archivo_%02d.png")
	elif _is_astrid:
		_is_astrid_heavy = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("38bdf8") if _is_astrid_heavy else Color("f59e0b")
		spin_speed = 0.0
		var apref := "heavy_proj" if _is_astrid_heavy else "domain_proj"
		_astrid_frames = VfxCacheClass.get_seq("res://assets/vfx/astrid/%s_%%02d.png" % apref)
	elif _is_carito:
		_is_carito_heavy = (a.key == "sb" or (f != null and (f.domain_on or f.transform_time > 0.0)))
		_glow_col = Color("ff8fab") if _is_carito_heavy else Color("f3c68f")
		spin_speed = 0.0
		var cpref := "domain_proj" if _is_carito_heavy else "latte_proj"
		_carito_frames = VfxCacheClass.get_seq("res://assets/vfx/carito/%s_%%02d.png" % cpref)
	elif _is_profe_error:
		_is_profe_domain = (f != null and (f.domain_on or f.transform_time > 0.0))
		_glow_col = Color("fbbf24") if _is_profe_domain else Color("ef4444")
		spin_speed = (0.0 if _is_profe_domain else 16.0) * float(d)
		var pref := "domain_proj" if _is_profe_domain else "error_proj"
		_profe_frames = VfxCacheClass.get_seq("res://assets/vfx/profe/%s_%%02d.png" % pref)
		if _profe_frames.is_empty() and pref == "domain_proj":
			_profe_frames = VfxCacheClass.get_seq("res://assets/vfx/profe/error_proj_%02d.png")
	elif _is_cmd_monster:
		_glow_col = Color("33ff73")
		_monster_frames = VfxCacheClass.get_seq("res://assets/vfx/cmd_monster/monster_%02d.png")
	elif _is_bottle:
		_is_bottle_domain = (f != null and (f.domain_on or f.transform_time > 0.0))
		_glow_col = Color("f59e0b") if _is_bottle_domain else Color("22c55e")
		if _is_bottle_domain:
			_bottle_domain_frames = VfxCacheClass.get_seq("res://assets/vfx/cetina/domain_proj_%02d.png")
		_bottle_frames = VfxCacheClass.get_seq("res://assets/vfx/cetina/bottle_%02d.png")
		if _bottle_frames.is_empty():
			spin_speed = float(dir) * 18.0
	elif _is_moto:
		_glow_col = Color("ff5500")
		_moto_frames = VfxCacheClass.get_seq("res://assets/vfx/moto/moto_%02d.png")
	elif _is_chip:
		spin_speed = float(dir) * 22.0
		_glow_col = Color("ff4500") if a.key == "sb" else Color("ffaa00")
		var cp := card_tex_path if not card_tex_path.is_empty() else "res://assets/vfx/cards/casino_chip.png"
		_card_tex = VfxCacheClass.get_tex(cp)
	elif _is_card:
		spin_speed = float(dir) * 16.0
		_glow_col = Color("e63946") if (a.key == "sb" or card_tex_path.find("6h") != -1 or card_tex_path.find("9d") != -1) else Color("4cc9f0")
		_card_tex = VfxCacheClass.get_tex(card_tex_path)
	elif _is_speech:
		_is_speech_domain = (f != null and (f.domain_on or f.transform_time > 0.0))
		_glow_col = Color("ffd166")
		if _is_speech_domain:
			_speech_domain_frames = VfxCacheClass.get_seq("res://assets/vfx/miguel/domain_proj_%02d.png")
		_speech_frames = VfxCacheClass.get_seq("res://assets/vfx/eloquence/speech_proj_%02d.png")
		if _speech_frames.is_empty():
			_card_tex = VfxCacheClass.get_tex("res://assets/vfx/eloquence/speech_wave_proj.png")
	elif _is_ball:
		_glow_col = Color("a855f7")
		_is_demon_ball = (f != null and (f.domain_on or f.transform_time > 0.0))
		if _is_demon_ball:
			_ball_frames = VfxCacheClass.get_seq("res://assets/vfx/stress/demon_ball_%02d.png")
		if _ball_frames.is_empty():
			_ball_frames = VfxCacheClass.get_seq("res://assets/vfx/stress/ball_%02d.png")
		if _ball_frames.is_empty():
			_card_tex = VfxCacheClass.get_tex("res://assets/vfx/stress/negro_ball_proj.png")
	elif f != null and f.data.id == "c1":
		_is_abner_404 = (f.domain_on or f.transform_time > 0.0) and VfxCacheClass.get_tex("res://assets/vfx/abner/proj404_00.png") != null
		_glow_col = Color("00f0ff") if _is_abner_404 else Color("33ff73")
		var pat := "res://assets/vfx/abner/proj404_%02d.png" if _is_abner_404 else "res://assets/vfx/abner/code_proj_%02d.png"
		_abner_frames = VfxCacheClass.get_seq(pat)


func _ready() -> void:
	if not visual_only:
		add_to_group("active_projectiles")


func _get_hit_size() -> Vector2:
	if _is_profe_error and _is_profe_domain:
		return Vector2(130, 130)
	if _is_carito and _is_carito_heavy:
		return Vector2(130, 110)
	if _is_carito:
		return Vector2(76, 64)
	if _is_moto:
		return Vector2(118, 86)
	if _is_cmd_monster:
		return Vector2(104, 88)
	if _is_bottle:
		return Vector2(64, 60)
	if _is_chip:
		return Vector2(62, 62)
	if _is_card:
		return Vector2(56, 72)
	if _is_ball:
		return Vector2(68, 64)
	if _is_profe_error:
		return Vector2(70, 70)
	return atk.size if atk != null else Vector2(48, 48)


func _physics_process(delta: float) -> void:
	_anim_t += delta
	if not is_instance_valid(shooter) or (not shooter.active and shooter.state != Fighter.S.ATTACK and shooter.state != Fighter.S.SCRIPTED):
		life -= delta
		if life <= 0.0:
			queue_free()
			return
		queue_redraw()
		return
	if _is_profe_error and not _is_profe_domain:
		if shooter.domain_on or shooter.transform_time > 0.0:
			_is_profe_domain = true
			_glow_col = Color("fbbf24")
	position += vel * delta
	_rot += spin_speed * delta
	life -= delta
	if life <= 0.0 or absf(position.x) > 1500.0 or position.y < -200.0 or position.y > 900.0:
		queue_free()
		return
	var target := shooter.opp
	if not is_instance_valid(target) or not target.active or target.ghost or target.domain_invuln or target.tag_invuln > 0.0 or target.state in [Fighter.S.KO, Fighter.S.FINISH_STUN, Fighter.S.SCRIPTED]:
		queue_redraw()
		return
	var hit_sz := _get_hit_size()
	var hit_rect := Rect2(position - hit_sz * 0.5, hit_sz)
	if not visual_only:
		for n in get_tree().get_nodes_in_group("active_projectiles"):
			if n == self or not is_instance_valid(n) or n.is_queued_for_deletion():
				continue
			var other := n as Projectile
			if other == null or other.shooter == shooter or other.visual_only:
				continue
			if hit_rect.intersects(Rect2(other.position - Vector2(36, 36), Vector2(72, 72))):
				var mid := (position + other.position) * 0.5
				BinaryBurst.spawn(get_parent(), mid, 16, Color("ffd166"))
				if is_instance_valid(shooter):
					shooter.spark.emit(mid, "¡CHOQUE!", Color("ffd166"))
				Sfx.play("block")
				other.queue_free()
				queue_free()
				return
	if hit_rect.intersects(target.hurtbox()):
		if not visual_only:
			var hit_connected: bool = target.take_hit(shooter, atk, true)
			if hit_connected and _is_rrota:
				var chill_dur: float = 2.4 if _is_rrota_blizzard else 1.4
				target.slow_time = maxf(target.slow_time, chill_dur)
				if is_instance_valid(shooter):
					shooter.spark.emit(target.position + Vector2(0, -165), "¡CONGELADO!" if _is_rrota_blizzard else "¡ESCALOFRÍO!", Color("bae6fd"))
			elif hit_connected and _is_parcial and _is_parcial_verdict:
				target.slow_time = maxf(target.slow_time, 1.4)
				if is_instance_valid(shooter):
					shooter.spark.emit(target.position + Vector2(0, -165), "¡0.0 SENTENCIADO!", Color("facc15"))
			elif hit_connected and _is_bug:
				target.glitch_time = maxf(float(target.glitch_time), 0.38 if _is_bug_fatal else 0.24)
				if _is_bug_fatal:
					target.meter = maxf(0.0, float(target.meter) - 8.0)
					if is_instance_valid(shooter):
						shooter.spark.emit(target.position + Vector2(0, -165), "¡FATAL EXCEPTION!", Color("0ea5e9"))
			elif hit_connected and _is_entrega and _is_entrega_zero:
				target.meter = maxf(0.0, float(target.meter) - 8.0)
				target.slow_time = maxf(target.slow_time, 1.0)
				if is_instance_valid(shooter):
					shooter.spark.emit(target.position + Vector2(0, -165), "¡CIERRE 00:00!", Color("ef4444"))
		if _is_moto:
			BinaryBurst.spawn(get_parent(), position, 16, Color("ff5500"))
			CardBurst.spawn(get_parent(), position, 8, false, true)
			if _moto_frames.size() >= 8:
				var m_end: Texture2D = _moto_frames[7]
				var mburst := Sprite2D.new()
				mburst.texture = _moto_frames[6]
				mburst.position = position
				mburst.z_index = 14
				mburst.scale = Vector2(0.75, 0.75)
				get_parent().add_child(mburst)
				var tw_m := mburst.create_tween()
				tw_m.tween_interval(0.06)
				tw_m.tween_callback(func() -> void:
					if is_instance_valid(mburst):
						mburst.texture = m_end)
				tw_m.tween_property(mburst, "modulate:a", 0.0, 0.14)
				tw_m.tween_callback(mburst.queue_free)
		elif _is_cmd_monster:
			BinaryBurst.spawn(get_parent(), position, 24, Color("33ff73"))
		elif _is_carito:
			BinaryBurst.spawn(get_parent(), position, 22 if _is_carito_heavy else 14, Color("ff8fab"))
			BinaryBurst.spawn(get_parent(), position, 12, Color("f3c68f"))
			if _carito_frames.size() >= 8:
				var c_end: Texture2D = _carito_frames[7]
				var cburst := Sprite2D.new()
				cburst.texture = _carito_frames[6]
				cburst.position = position
				cburst.z_index = 14
				cburst.scale = Vector2(0.75, 0.75) if _is_carito_heavy else Vector2(0.42, 0.42)
				get_parent().add_child(cburst)
				var tw_c := cburst.create_tween()
				tw_c.tween_interval(0.06)
				tw_c.tween_callback(func() -> void:
					if is_instance_valid(cburst):
						cburst.texture = c_end)
				tw_c.tween_property(cburst, "modulate:a", 0.0, 0.16)
				tw_c.tween_callback(cburst.queue_free)
		elif _is_profe_error:
			if _is_profe_domain:
				BinaryBurst.spawn(get_parent(), position, 32, Color("fbbf24"))
				BinaryBurst.spawn(get_parent(), position, 18, Color("38bdf8"))
			else:
				BinaryBurst.spawn(get_parent(), position, 16, Color("ef4444"))
			if _profe_frames.size() >= 8:
				var tex_end: Texture2D = _profe_frames[7]
				var burst := Sprite2D.new()
				burst.texture = _profe_frames[6]
				burst.position = position
				burst.z_index = 14
				burst.scale = Vector2(1.5, 1.5) if _is_profe_domain else Vector2(0.45, 0.45)
				get_parent().add_child(burst)
				var tw_b := burst.create_tween()
				tw_b.tween_interval(0.06)
				tw_b.tween_callback(func() -> void:
					if is_instance_valid(burst):
						burst.texture = tex_end)
				tw_b.tween_property(burst, "modulate:a", 0.0, 0.18 if _is_profe_domain else 0.12)
				tw_b.tween_callback(burst.queue_free)
		elif _is_bottle:
			BinaryBurst.spawn(get_parent(), position, 18, Color("f59e0b") if _is_bottle_domain else Color("4ade80"))
			if _is_bottle_domain and _bottle_domain_frames.size() >= 8:
				var bd_end: Texture2D = _bottle_domain_frames[7]
				var bdburst := Sprite2D.new()
				bdburst.texture = _bottle_domain_frames[6]
				bdburst.position = position
				bdburst.z_index = 14
				bdburst.scale = Vector2(0.55, 0.55)
				get_parent().add_child(bdburst)
				var tw_bd := bdburst.create_tween()
				tw_bd.tween_interval(0.06)
				tw_bd.tween_callback(func() -> void:
					if is_instance_valid(bdburst):
						bdburst.texture = bd_end)
				tw_bd.tween_property(bdburst, "modulate:a", 0.0, 0.14)
				tw_bd.tween_callback(bdburst.queue_free)
		elif _is_chip:
			CardBurst.spawn(get_parent(), position, 14, false, true)
			BinaryBurst.spawn(get_parent(), position, 8, Color("f97316"))
		elif _is_card:
			CardBurst.spawn(get_parent(), position, 12)
		elif _is_speech:
			BinaryBurst.spawn(get_parent(), position, 18 if _is_speech_domain else 12, Color("ffd166"))
			if _is_speech_domain and _speech_domain_frames.size() >= 8:
				var sd_end: Texture2D = _speech_domain_frames[7]
				var sdburst := Sprite2D.new()
				sdburst.texture = _speech_domain_frames[6]
				sdburst.position = position
				sdburst.z_index = 14
				sdburst.scale = Vector2(0.74, 0.74)
				get_parent().add_child(sdburst)
				var tw_sd := sdburst.create_tween()
				tw_sd.tween_interval(0.06)
				tw_sd.tween_callback(func() -> void:
					if is_instance_valid(sdburst):
						sdburst.texture = sd_end)
				tw_sd.tween_property(sdburst, "modulate:a", 0.0, 0.14)
				tw_sd.tween_callback(sdburst.queue_free)
		elif _is_fabian:
			BinaryBurst.spawn(get_parent(), position, 18, _glow_col)
			if _fabian_frames.size() >= 8:
				var f_end: Texture2D = _fabian_frames[7]
				var fburst := Sprite2D.new()
				fburst.texture = _fabian_frames[6]
				fburst.position = position
				fburst.z_index = 14
				fburst.scale = Vector2(0.72, 0.72) if _is_fabian_mugetsu else Vector2(0.66, 0.66)
				get_parent().add_child(fburst)
				var tw_f := fburst.create_tween()
				tw_f.tween_interval(0.06)
				tw_f.tween_callback(func() -> void:
					if is_instance_valid(fburst):
						fburst.texture = f_end)
				tw_f.tween_property(fburst, "modulate:a", 0.0, 0.14)
				tw_f.tween_callback(fburst.queue_free)
		elif _is_santiago:
			BinaryBurst.spawn(get_parent(), position, 18, _glow_col)
			if _santiago_frames.size() >= 8:
				var s_end: Texture2D = _santiago_frames[7]
				var sburst := Sprite2D.new()
				sburst.texture = _santiago_frames[6]
				sburst.position = position
				sburst.z_index = 14
				sburst.scale = Vector2(0.72, 0.72) if _is_santiago_titan else Vector2(0.66, 0.66)
				get_parent().add_child(sburst)
				var tw_sg := sburst.create_tween()
				tw_sg.tween_interval(0.06)
				tw_sg.tween_callback(func() -> void:
					if is_instance_valid(sburst):
						sburst.texture = s_end)
				tw_sg.tween_property(sburst, "modulate:a", 0.0, 0.14)
				tw_sg.tween_callback(sburst.queue_free)
		elif _is_borrego:
			BinaryBurst.spawn(get_parent(), position, 18, _glow_col)
			if _borrego_frames.size() >= 8:
				var b_end: Texture2D = _borrego_frames[7]
				var bburst := Sprite2D.new()
				bburst.texture = _borrego_frames[6]
				bburst.position = position
				bburst.z_index = 14
				bburst.scale = Vector2(0.74, 0.74) if _is_borrego_angel else Vector2(0.68, 0.68)
				get_parent().add_child(bburst)
				var tw_bg := bburst.create_tween()
				tw_bg.tween_interval(0.06)
				tw_bg.tween_callback(func() -> void:
					if is_instance_valid(bburst):
						bburst.texture = b_end)
				tw_bg.tween_property(bburst, "modulate:a", 0.0, 0.14)
				tw_bg.tween_callback(bburst.queue_free)
		elif _is_wilson:
			BinaryBurst.spawn(get_parent(), position, 18, _glow_col)
			if _wilson_frames.size() >= 8:
				var w_end: Texture2D = _wilson_frames[7]
				var wburst := Sprite2D.new()
				wburst.texture = _wilson_frames[6]
				wburst.position = position
				wburst.z_index = 14
				wburst.scale = Vector2(0.74, 0.74) if _is_wilson_summit else Vector2(0.68, 0.68)
				get_parent().add_child(wburst)
				var tw_wl := wburst.create_tween()
				tw_wl.tween_interval(0.06)
				tw_wl.tween_callback(func() -> void:
					if is_instance_valid(wburst):
						wburst.texture = w_end)
				tw_wl.tween_property(wburst, "modulate:a", 0.0, 0.14)
				tw_wl.tween_callback(wburst.queue_free)
		elif _is_sergio:
			BinaryBurst.spawn(get_parent(), position, 18, _glow_col)
			if _sergio_frames.size() >= 8:
				var sr_end: Texture2D = _sergio_frames[7]
				var srburst := Sprite2D.new()
				srburst.texture = _sergio_frames[6]
				srburst.position = position
				srburst.z_index = 14
				srburst.scale = Vector2(0.74, 0.74) if _is_sergio_crescendo else Vector2(0.68, 0.68)
				get_parent().add_child(srburst)
				var tw_sr := srburst.create_tween()
				tw_sr.tween_interval(0.06)
				tw_sr.tween_callback(func() -> void:
					if is_instance_valid(srburst):
						srburst.texture = sr_end)
				tw_sr.tween_property(srburst, "modulate:a", 0.0, 0.14)
				tw_sr.tween_callback(srburst.queue_free)
		elif _is_miss_english:
			BinaryBurst.spawn(get_parent(), position, 18, _glow_col)
			if _miss_english_frames.size() >= 8:
				var me_end: Texture2D = _miss_english_frames[7]
				var meburst := Sprite2D.new()
				meburst.texture = _miss_english_frames[6]
				meburst.position = position
				meburst.z_index = 14
				meburst.scale = Vector2(1.0, 1.0) if _is_miss_english_exam else Vector2(0.90, 0.90)
				get_parent().add_child(meburst)
				var tw_me := meburst.create_tween()
				tw_me.tween_interval(0.06)
				tw_me.tween_callback(func() -> void:
					if is_instance_valid(meburst):
						meburst.texture = me_end)
				tw_me.tween_property(meburst, "modulate:a", 0.0, 0.14)
				tw_me.tween_callback(meburst.queue_free)
		elif _is_rrota:
			BinaryBurst.spawn(get_parent(), position, 20, _glow_col)
			if _rrota_frames.size() >= 8:
				var rr_end: Texture2D = _rrota_frames[7]
				var rrburst := Sprite2D.new()
				rrburst.texture = _rrota_frames[6]
				rrburst.position = position
				rrburst.z_index = 14
				rrburst.scale = Vector2(0.86, 0.86) if _is_rrota_blizzard else Vector2(0.78, 0.78)
				get_parent().add_child(rrburst)
				var tw_rr := rrburst.create_tween()
				tw_rr.tween_interval(0.06)
				tw_rr.tween_callback(func() -> void:
					if is_instance_valid(rrburst):
						rrburst.texture = rr_end)
				tw_rr.tween_property(rrburst, "modulate:a", 0.0, 0.14)
				tw_rr.tween_callback(rrburst.queue_free)
		elif _is_parcial:
			BinaryBurst.spawn(get_parent(), position, 20, _glow_col)
			if _parcial_frames.size() >= 8:
				var pc_end: Texture2D = _parcial_frames[7]
				var pcburst := Sprite2D.new()
				pcburst.texture = _parcial_frames[6]
				pcburst.position = position
				pcburst.z_index = 14
				pcburst.scale = Vector2(0.95, 0.95) if _is_parcial_verdict else Vector2(0.85, 0.85)
				get_parent().add_child(pcburst)
				var tw_pc := pcburst.create_tween()
				tw_pc.tween_interval(0.06)
				tw_pc.tween_callback(func() -> void:
					if is_instance_valid(pcburst):
						pcburst.texture = pc_end)
				tw_pc.tween_property(pcburst, "modulate:a", 0.0, 0.14)
				tw_pc.tween_callback(pcburst.queue_free)
		elif _is_bug:
			BinaryBurst.spawn(get_parent(), position, 20, _glow_col)
			BinaryBurst.spawn_glitch(get_parent(), position, 16, Color("0ea5e9") if _is_bug_fatal else Color("e879f9"))
			if _bug_frames.size() >= 8:
				var bg_end: Texture2D = _bug_frames[7]
				var bgburst := Sprite2D.new()
				bgburst.texture = _bug_frames[6]
				bgburst.position = position
				bgburst.z_index = 14
				bgburst.scale = Vector2(0.85, 0.85) if _is_bug_fatal else Vector2(0.75, 0.75)
				get_parent().add_child(bgburst)
				var tw_bg := bgburst.create_tween()
				tw_bg.tween_interval(0.06)
				tw_bg.tween_callback(func() -> void:
					if is_instance_valid(bgburst):
						bgburst.texture = bg_end)
				tw_bg.tween_property(bgburst, "modulate:a", 0.0, 0.14)
				tw_bg.tween_callback(bgburst.queue_free)
		elif _is_entrega:
			BinaryBurst.spawn(get_parent(), position, 22, _glow_col)
			if _entrega_frames.size() >= 8:
				var ef_end: Texture2D = _entrega_frames[7]
				var efburst := Sprite2D.new()
				efburst.texture = _entrega_frames[6]
				efburst.position = position
				efburst.z_index = 14
				efburst.scale = Vector2(0.85, 0.85) if _is_entrega_zero else Vector2(0.75, 0.75)
				get_parent().add_child(efburst)
				var tw_ef := efburst.create_tween()
				tw_ef.tween_interval(0.06)
				tw_ef.tween_callback(func() -> void:
					if is_instance_valid(efburst):
						efburst.texture = ef_end)
				tw_ef.tween_property(efburst, "modulate:a", 0.0, 0.14)
				tw_ef.tween_callback(efburst.queue_free)
		elif _is_astrid:
			BinaryBurst.spawn(get_parent(), position, 20, _glow_col)
			if _astrid_frames.size() >= 8:
				var ast_end: Texture2D = _astrid_frames[7]
				var astburst := Sprite2D.new()
				astburst.texture = _astrid_frames[6]
				astburst.position = position
				astburst.z_index = 14
				astburst.scale = Vector2(0.85, 0.85) if _is_astrid_heavy else Vector2(0.75, 0.75)
				get_parent().add_child(astburst)
				var tw_ast := astburst.create_tween()
				tw_ast.tween_interval(0.06)
				tw_ast.tween_callback(func() -> void:
					if is_instance_valid(astburst):
						astburst.texture = ast_end)
				tw_ast.tween_property(astburst, "modulate:a", 0.0, 0.14)
				tw_ast.tween_callback(astburst.queue_free)
		elif _is_ball:
			BinaryBurst.spawn(get_parent(), position, 18, Color("a855f7"))
			if _is_demon_ball and _ball_frames.size() >= 8:
				var d_end: Texture2D = _ball_frames[7]
				var dburst := Sprite2D.new()
				dburst.texture = _ball_frames[6]
				dburst.position = position
				dburst.z_index = 14
				dburst.scale = Vector2(0.74, 0.74)
				get_parent().add_child(dburst)
				var tw_d := dburst.create_tween()
				tw_d.tween_interval(0.06)
				tw_d.tween_callback(func() -> void:
					if is_instance_valid(dburst):
						dburst.texture = d_end)
				tw_d.tween_property(dburst, "modulate:a", 0.0, 0.14)
				tw_d.tween_callback(dburst.queue_free)
		else:
			BinaryBurst.spawn(get_parent(), position, 16 if _is_abner_404 else 12, Color("00f0ff") if _is_abner_404 else Color("33ff73"))
			if _is_abner_404 and _abner_frames.size() >= 8:
				var a_end: Texture2D = _abner_frames[7]
				var aburst := Sprite2D.new()
				aburst.texture = _abner_frames[6]
				aburst.position = position
				aburst.z_index = 14
				aburst.scale = Vector2(0.72, 0.72)
				get_parent().add_child(aburst)
				var tw_a := aburst.create_tween()
				tw_a.tween_interval(0.06)
				tw_a.tween_callback(func() -> void:
					if is_instance_valid(aburst):
						aburst.texture = a_end)
				tw_a.tween_property(aburst, "modulate:a", 0.0, 0.14)
				tw_a.tween_callback(aburst.queue_free)
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if atk == null:
		return
	var v_norm: Vector2 = vel.normalized() if vel.length_squared() > 1.0 else Vector2(float(dir), 0.0)

	if _is_getsuga_16:
		if not _getsuga_frames.is_empty():
			var idx_g := mini(1, int(_anim_t / 0.05)) if _anim_t < 0.10 else (2 + (int((_anim_t - 0.10) * 16.0) % mini(4, _getsuga_frames.size() - 2)))
			var gtex: Texture2D = _getsuga_frames[idx_g]
			draw_circle(Vector2.ZERO, 100.0, Color("e63946", 0.25))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(gtex, Rect2(-115, -115, 230, 230), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		# Fallback vectorial si faltan frames
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
		draw_circle(Vector2.ZERO, 95.0, Color("e63946", 0.28))
		var crescent := PackedVector2Array([
			Vector2(-25, -110), Vector2(45, -75), Vector2(85, 0),
			Vector2(45, 75), Vector2(-25, 110), Vector2(18, 0)
		])
		draw_colored_polygon(crescent, Color(0.05, 0.01, 0.03, 0.96))
		draw_polyline(crescent + PackedVector2Array([crescent[0]]), Color("e63946"), 6.0, true)
		var inner := PackedVector2Array([
			Vector2(-10, -86), Vector2(36, -54), Vector2(64, 0),
			Vector2(36, 54), Vector2(-10, 86), Vector2(24, 0)
		])
		draw_polyline(inner + PackedVector2Array([inner[0]]), Color("ffd166", 0.9), 2.5, true)
		var font_g := ThemeDB.fallback_font
		draw_string(font_g, Vector2(-34, 10), "16", HORIZONTAL_ALIGNMENT_CENTER, 68, 34, Color("ffd166"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_fabian:
		var pulse_f := sin(_anim_t * 14.0)
		var fr := 78.0 if _is_fabian_mugetsu else 56.0
		draw_circle(Vector2.ZERO, fr + pulse_f * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _fabian_frames.is_empty():
			var idx_fb := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _fabian_frames.size() - 2)))
			var ftex: Texture2D = _fabian_frames[idx_fb]
			var fsz := 196.0 if _is_fabian_mugetsu else 156.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(ftex, Rect2(-fsz * 0.5, -fsz * 0.5, fsz, fsz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_santiago:
		var pulse_sg := sin(_anim_t * 14.0)
		var sr := 78.0 if _is_santiago_titan else 58.0
		draw_circle(Vector2.ZERO, sr + pulse_sg * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _santiago_frames.is_empty():
			var idx_sg := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _santiago_frames.size() - 2)))
			var stex: Texture2D = _santiago_frames[idx_sg]
			var ssz := 196.0 if _is_santiago_titan else 152.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(stex, Rect2(-ssz * 0.5, -ssz * 0.5, ssz, ssz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_borrego:
		var pulse_bg := sin(_anim_t * 14.0)
		var br := 80.0 if _is_borrego_angel else 58.0
		draw_circle(Vector2.ZERO, br + pulse_bg * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _borrego_frames.is_empty():
			var idx_bg := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _borrego_frames.size() - 2)))
			var btex: Texture2D = _borrego_frames[idx_bg]
			var bsz := 208.0 if _is_borrego_angel else 164.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(btex, Rect2(-bsz * 0.5, -bsz * 0.5, bsz, bsz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_wilson:
		var pulse_wl := sin(_anim_t * 14.0)
		var wr := 80.0 if _is_wilson_summit else 58.0
		draw_circle(Vector2.ZERO, wr + pulse_wl * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _wilson_frames.is_empty():
			var idx_wl := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _wilson_frames.size() - 2)))
			var wtex: Texture2D = _wilson_frames[idx_wl]
			var wsz := 210.0 if _is_wilson_summit else 172.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(wtex, Rect2(-wsz * 0.5, -wsz * 0.5, wsz, wsz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_sergio:
		var pulse_sr := sin(_anim_t * 14.0)
		var srr := 80.0 if _is_sergio_crescendo else 58.0
		draw_circle(Vector2.ZERO, srr + pulse_sr * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _sergio_frames.is_empty():
			var idx_sr := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _sergio_frames.size() - 2)))
			var srtex: Texture2D = _sergio_frames[idx_sr]
			var srsz := 212.0 if _is_sergio_crescendo else 172.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(srtex, Rect2(-srsz * 0.5, -srsz * 0.5, srsz, srsz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_miss_english:
		var pulse_me := sin(_anim_t * 14.0)
		var mer := 108.0 if _is_miss_english_exam else 84.0
		draw_circle(Vector2.ZERO, mer + pulse_me * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _miss_english_frames.is_empty():
			var idx_me := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _miss_english_frames.size() - 2)))
			var metex: Texture2D = _miss_english_frames[idx_me]
			var mesz := 290.0 if _is_miss_english_exam else 248.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(metex, Rect2(-mesz * 0.5, -mesz * 0.5, mesz, mesz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_rrota:
		var pulse_rr := sin(_anim_t * 14.0)
		var rrr := 92.0 if _is_rrota_blizzard else 68.0
		draw_circle(Vector2.ZERO, rrr + pulse_rr * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _rrota_frames.is_empty():
			var idx_rr := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _rrota_frames.size() - 2)))
			var rrtex: Texture2D = _rrota_frames[idx_rr]
			var rrw := 250.0 if _is_rrota_blizzard else 240.0
			var rrh := 224.0 if _is_rrota_blizzard else 152.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(rrtex, Rect2(-rrw * 0.5, -rrh * 0.5, rrw, rrh), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_parcial:
		var pulse_pc := sin(_anim_t * 14.0)
		var pcr := 94.0 if _is_parcial_verdict else 70.0
		draw_circle(Vector2.ZERO, pcr + pulse_pc * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _parcial_frames.is_empty():
			var idx_pc := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _parcial_frames.size() - 2)))
			var pctex: Texture2D = _parcial_frames[idx_pc]
			var pcw := 248.0 if _is_parcial_verdict else 216.0
			var pch := 248.0 if _is_parcial_verdict else 168.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(pctex, Rect2(-pcw * 0.5, -pch * 0.5, pcw, pch), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_bug:
		var pulse_bg := sin(_anim_t * 16.0)
		var bgr := 92.0 if _is_bug_fatal else 66.0
		var err_tags := ["0x00", "ERR", "PANIC" if _is_bug_fatal else "NULL"]
		var font_bg := ThemeDB.fallback_font
		for g_i in range(1, 4):
			var jit_y: float = sin(_anim_t * 36.0 + float(g_i) * 2.1) * 10.0
			var g_pos: Vector2 = -v_norm * (float(g_i) * 26.0) + Vector2(0.0, jit_y)
			var g_col := Color("e879f9" if g_i % 2 == 1 else ("0ea5e9" if _is_bug_fatal else "22c55e"), 0.34 / float(g_i))
			var g_half: float = (34.0 if _is_bug_fatal else 24.0) - float(g_i) * 4.0
			draw_rect(Rect2(g_pos - Vector2(g_half * 1.4, g_half * 0.55), Vector2(g_half * 2.8, g_half * 1.1)), g_col, false, 2.0)
			draw_string(font_bg, g_pos + Vector2(-24, 5), err_tags[g_i - 1], HORIZONTAL_ALIGNMENT_CENTER, 48, 14, Color(g_col.r, g_col.g, g_col.b, 0.72 / float(g_i)))
		var scan_bg: float = sin(_anim_t * 40.0) * 34.0
		draw_line(Vector2(-58, scan_bg), Vector2(58, scan_bg), Color("e879f9" if _is_bug_fatal else "22c55e", 0.65), 2.5)
		draw_circle(Vector2.ZERO, bgr + pulse_bg * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _bug_frames.is_empty():
			var idx_bg := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _bug_frames.size() - 2)))
			var bgtex: Texture2D = _bug_frames[idx_bg]
			var bgsz := 256.0 if _is_bug_fatal else 204.0
			var rgb_jit: float = sin(_anim_t * 52.0) * 5.0
			draw_set_transform(Vector2(rgb_jit, 0.0), 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(bgtex, Rect2(-bgsz * 0.5, -bgsz * 0.5, bgsz, bgsz), false, Color(0.95, 0.35, 1.0, 0.30))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(bgtex, Rect2(-bgsz * 0.5, -bgsz * 0.5, bgsz, bgsz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_entrega:
		var pulse_ef := sin(_anim_t * 16.0)
		var efr := 88.0 if _is_entrega_zero else 64.0
		draw_circle(Vector2.ZERO, efr + pulse_ef * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _entrega_frames.is_empty():
			var idx_ef := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _entrega_frames.size() - 2)))
			var eftex: Texture2D = _entrega_frames[idx_ef]
			var efsz := 240.0 if _is_entrega_zero else 196.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(eftex, Rect2(-efsz * 0.5, -efsz * 0.5, efsz, efsz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_astrid:
		var pulse_ast := sin(_anim_t * 16.0)
		var astr := 84.0 if _is_astrid_heavy else 62.0
		draw_circle(Vector2.ZERO, astr + pulse_ast * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.24))
		if not _astrid_frames.is_empty():
			var idx_ast := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _astrid_frames.size() - 2)))
			var asttex: Texture2D = _astrid_frames[idx_ast]
			var astsz := 232.0 if _is_astrid_heavy else 188.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(asttex, Rect2(-astsz * 0.5, -astsz * 0.5, astsz, astsz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_ronald:
		var pulse_r := sin(_anim_t * 14.0)
		var rr := 80.0 if _is_ronald_disco else 58.0
		draw_circle(Vector2.ZERO, rr + pulse_r * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.25))
		if not _ronald_frames.is_empty():
			var idx_rn := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _ronald_frames.size() - 2)))
			var rtex: Texture2D = _ronald_frames[idx_rn]
			var rsz := 200.0 if _is_ronald_disco else 176.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(rtex, Rect2(-rsz * 0.5, -rsz * 0.5, rsz, rsz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_moto:
		var bounce := sin(_anim_t * 24.0) * 3.0
		# Exhaust / fire sparks trail
		for f_i in 4:
			var f_seed: float = float(f_i) * 1.4
			var f_t: float = fmod(_anim_t * 6.0 + f_seed, 1.0)
			var f_pos: Vector2 = Vector2(-float(dir) * (42.0 + f_t * 58.0), 22.0 + bounce + sin(_anim_t * 18.0 + f_seed) * 8.0)
			draw_circle(f_pos, 7.0 * (1.0 - f_t * 0.6), Color("ff4500", (1.0 - f_t) * 0.70))
			draw_circle(f_pos, 3.5 * (1.0 - f_t * 0.6), Color("ffbe0b", (1.0 - f_t) * 0.90))
		draw_circle(Vector2(-float(dir) * 30.0, 14.0 + bounce), 44.0, Color("ff5500", 0.26))
		draw_line(Vector2(-float(dir) * 96.0, 32.0), Vector2(-float(dir) * 20.0, 32.0), Color("ffaa00", 0.72), 4.0)
		draw_line(Vector2(-float(dir) * 78.0, 4.0 + bounce), Vector2(-float(dir) * 34.0, 4.0 + bounce), Color("ffd166", 0.55), 2.5)
		if not _moto_frames.is_empty():
			var m_idx := (mini(1, int(_anim_t / 0.04)) if _anim_t < 0.08 else (2 + (int((_anim_t - 0.08) * 16.0) % mini(4, _moto_frames.size() - 2)))) if _moto_frames.size() >= 6 else (int(_anim_t * 18.0) % _moto_frames.size())
			var mtex: Texture2D = _moto_frames[m_idx]
			draw_set_transform(Vector2(0.0, bounce), 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(mtex, Rect2(-108, -96, 216, 192), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_rect(Rect2(-56, -34, 112, 68), Color("e63946"))
	elif _is_cmd_monster:
		var hop: float = -absf(sin(_anim_t * 16.0)) * 8.0
		# Cyber digital trail - trailing matrix ghost blocks
		for t_i in range(1, 4):
			var t_pos: Vector2 = Vector2(0.0, hop) - v_norm * (float(t_i) * 26.0)
			draw_circle(t_pos, 44.0 - float(t_i) * 8.0, Color("22c55e", 0.28 / float(t_i)))
			var box_half: float = 28.0 - float(t_i) * 5.0
			draw_rect(Rect2(t_pos - Vector2(box_half, box_half), Vector2(box_half * 2.0, box_half * 2.0)), Color("4ade80", 0.22 / float(t_i)), false, 2.0)

		# Streaming 0s and 1s cyber digital trail
		var font := ThemeDB.fallback_font
		for bin_i in 6:
			var bin_seed: float = float(bin_i) * 1.15
			var bin_t: float = fmod(_anim_t * 4.2 + bin_seed, 1.0)
			var bin_pos: Vector2 = Vector2(0.0, hop) - v_norm * (20.0 + bin_t * 60.0) + Vector2(0.0, (float(bin_i % 3) - 1.0) * 16.0)
			var bit_char: String = "1" if ((bin_i + int(_anim_t * 12.0)) % 2 == 0) else "0"
			draw_string(font, bin_pos, bit_char, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("4ade80", (1.0 - bin_t) * 0.85))

		# Green terminal glow (pulsing aura)
		draw_circle(Vector2(0.0, hop), 56.0, Color("22c55e", 0.22 + sin(_anim_t * 16.0) * 0.08))
		draw_circle(Vector2(0.0, hop), 40.0, Color("4ade80", 0.26))

		if not _monster_frames.is_empty():
			var m_tex: Texture2D = _monster_frames[int(_anim_t * 22.0) % _monster_frames.size()]
			draw_set_transform(Vector2(0.0, hop), 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(m_tex, Rect2(-88, -88, 176, 176), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			var g := Color("33ff73")
			draw_set_transform(Vector2(0.0, hop), 0.0, Vector2(float(dir), 1.0))
			draw_rect(Rect2(-36, -38, 72, 60), Color(0.0, 0.15, 0.06, 0.90))
			draw_rect(Rect2(-36, -38, 72, 60), g, false, 3.5)
			draw_string(font, Vector2(-26, -3), ">_", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, g)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Cyber horizontal scanline flicker across monster
		var scan_y: float = hop + sin(_anim_t * 24.0) * 38.0
		draw_line(Vector2(-48, scan_y), Vector2(48, scan_y), Color("86efac", 0.75), 2.0)
	elif _is_carito:
		var pulse := sin(_anim_t * 14.0)
		var r := 78.0 if _is_carito_heavy else 54.0
		draw_circle(Vector2.ZERO, r + pulse * 4.0, Color(_glow_col.r, _glow_col.g, _glow_col.b, 0.25))
		if not _carito_frames.is_empty():
			var idx_c: int
			if _carito_frames.size() >= 8:
				idx_c = mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % 4))
			else:
				idx_c = int(_anim_t * 14.0) % _carito_frames.size()
			var ctex: Texture2D = _carito_frames[idx_c]
			var sz := 188.0 if _is_carito_heavy else 148.0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(ctex, Rect2(-sz * 0.5, -sz * 0.5, sz, sz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_profe_error:
		if _is_profe_domain:
			# Cristian Transformed Giant Energy Ball
			# Afterimage / motion trail: 3 trailing faint spheres behind position using vel direction
			for t_i in range(1, 4):
				var trail_pos: Vector2 = -v_norm * (float(t_i) * 36.0)
				var trail_r: float = 110.0 - float(t_i) * 25.0
				draw_circle(trail_pos, trail_r, Color("fbbf24", 0.22 / float(t_i)))
				draw_arc(trail_pos, trail_r * 0.88, 0.0, TAU, 32, Color("38bdf8", 0.22 / float(t_i)), 3.0)

			var pulse: float = sin(_anim_t * 20.0)
			var pulse_cos: float = cos(_anim_t * 16.0)
			var base_r: float = 118.0 + pulse * 7.0

			# Multi-layered outer solar flare / corona rings pulsing with sin(_anim_t * 20.0) in gold/cyan/white
			draw_circle(Vector2.ZERO, base_r + 18.0, Color("fbbf24", 0.18 + pulse * 0.05))
			draw_circle(Vector2.ZERO, base_r, Color("fbbf24", 0.35))
			draw_circle(Vector2.ZERO, base_r - 20.0 + pulse_cos * 6.0, Color("38bdf8", 0.40))
			draw_circle(Vector2.ZERO, 72.0 + pulse * 4.0, Color("67e8f9", 0.65))

			# Corona rays / solar flares shooting outward
			for ray_i in 16:
				var ray_ang: float = float(ray_i) * (TAU / 16.0) + _anim_t * 4.0
				var ray_len: float = base_r + 14.0 + sin(_anim_t * 24.0 + float(ray_i) * 1.8) * 18.0
				var ray_v := Vector2(cos(ray_ang), sin(ray_ang))
				draw_line(ray_v * (base_r * 0.72), ray_v * ray_len, Color("fef08a", 0.65 + pulse * 0.20), 3.5)

			# Concentric glowing circles
			draw_arc(Vector2.ZERO, base_r * 1.05, 0.0, TAU, 48, Color("fbbf24", 0.85), 3.5)
			draw_arc(Vector2.ZERO, base_r * 0.88, 0.0, TAU, 40, Color("38bdf8", 0.80), 3.0)
			draw_arc(Vector2.ZERO, base_r * 0.64, 0.0, TAU, 32, Color("ffffff", 0.90), 2.5)

			# Orbiting electrical arcs / lightning bolts
			for arc_i in 3:
				var arc_spin: float = 1.0 if arc_i % 2 == 0 else -1.0
				var arc_base_ang: float = float(arc_i) * (TAU / 3.0) + _anim_t * 7.5 * arc_spin
				var arc_pts := PackedVector2Array()
				var segments: int = 7
				var arc_span: float = 1.3
				for seg in range(segments + 1):
					var frac: float = float(seg) / float(segments)
					var ang: float = arc_base_ang + (frac - 0.5) * arc_span
					var jitter: float = sin(_anim_t * 45.0 + float(seg) * 2.5 + float(arc_i) * 3.1) * 15.0
					var r_dist: float = (base_r * 0.92) + jitter
					arc_pts.append(Vector2(cos(ang), sin(ang)) * r_dist)
				draw_polyline(arc_pts, Color("38bdf8", 0.50), 6.0)
				draw_polyline(arc_pts, Color("ffffff", 0.95), 2.5)

			# White core
			draw_circle(Vector2.ZERO, 46.0 + pulse * 3.0, Color("ffffff", 0.95))

			# Massive animated domain sprite frame texture
			if not _profe_frames.is_empty():
				var idx_p: int
				if _profe_frames.size() >= 8:
					if _anim_t < 0.12:
						idx_p = mini(1, int(_anim_t / 0.06))
					else:
						idx_p = 2 + (int((_anim_t - 0.12) * 16.0) % 4)
				else:
					idx_p = int(_anim_t * 16.0) % _profe_frames.size()
				var ptex: Texture2D = _profe_frames[idx_p]
				draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
				draw_texture_rect(ptex, Rect2(-115, -115, 230, 230), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			# Rotating code brackets '</>'
			var font := ThemeDB.fallback_font
			# Central rotating code bracket
			draw_set_transform(Vector2.ZERO, _anim_t * 3.5, Vector2.ONE)
			draw_string(font, Vector2(-54, 15), "</>", HORIZONTAL_ALIGNMENT_CENTER, 108, 44, Color("0f172a"))
			draw_string(font, Vector2(-54, 15), "</>", HORIZONTAL_ALIGNMENT_CENTER, 108, 44, Color("ffffff", 0.95))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			# Orbiting code glyphs around perimeter
			var glyphs: Array[String] = ["<DOMINIO>", "{ 0.0 }", "</PROFE>", "<FATAL>"]
			for g_i in 4:
				var g_ang: float = float(g_i) * (TAU / 4.0) - _anim_t * 2.8
				var g_pos: Vector2 = Vector2(cos(g_ang), sin(g_ang)) * (base_r * 0.74)
				draw_set_transform(g_pos, g_ang + PI * 0.5, Vector2.ONE)
				draw_string(font, Vector2(-36, 6), glyphs[g_i], HORIZONTAL_ALIGNMENT_CENTER, 72, 17, Color("fbbf24", 0.95))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			# Base Code Shuriken
			# Crimson metallic spin trail (3 trailing ghost blades)
			for t_i in range(1, 4):
				var t_pos: Vector2 = -v_norm * (float(t_i) * 18.0)
				var t_rot: float = _rot - float(t_i) * 0.45 * float(dir)
				draw_set_transform(t_pos, t_rot, Vector2.ONE)
				draw_circle(Vector2.ZERO, 26.0 - float(t_i) * 4.0, Color("dc2626", 0.30 / float(t_i)))
				draw_arc(Vector2.ZERO, 28.0 - float(t_i) * 4.0, 0.0, TAU, 16, Color("f87171", 0.45 / float(t_i)), 2.5)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			# Crimson blade trail ribbon
			draw_line(-v_norm * 10.0, -v_norm * 44.0, Color("ef4444", 0.70), 4.0)
			draw_line(-v_norm * 6.0, -v_norm * 32.0, Color("fca5a5", 0.55), 2.0)

			# Gold code glyphs drifting in the wake
			var font := ThemeDB.fallback_font
			var glyphs_err: Array[String] = ["0.0", "NULL", "ERR", "!=", "X"]
			for g_i in 3:
				var g_seed: float = float(g_i) * 1.8
				var g_t: float = fmod(_anim_t * 3.5 + g_seed, 1.0)
				var g_pos: Vector2 = -v_norm * (18.0 + g_t * 42.0) + Vector2(sin(_anim_t * 14.0 + g_seed) * 14.0, cos(_anim_t * 11.0 + g_seed) * 10.0)
				var g_lbl: String = glyphs_err[(int(_anim_t * 8.0) + g_i) % glyphs_err.size()]
				var g_alpha: float = (1.0 - g_t) * 0.90
				draw_string(font, g_pos - Vector2(14, -5), g_lbl, HORIZONTAL_ALIGNMENT_CENTER, 28, 14, Color("fbbf24", g_alpha))

			# Central shuriken glow
			draw_circle(Vector2.ZERO, 40.0, Color("ef4444", 0.35))
			if not _profe_frames.is_empty():
				var shuriken_idx: Array[int] = [2, 3, 4]
				var idx_p: int = shuriken_idx[int(_anim_t * 18.0) % 3] if _profe_frames.size() >= 8 else int(_anim_t * 16.0) % _profe_frames.size()
				var ptex: Texture2D = _profe_frames[idx_p]
				draw_set_transform(Vector2.ZERO, _rot, Vector2.ONE)
				draw_texture_rect(ptex, Rect2(-56, -56, 112, 112), false)
				# Specular metallic sheen across the blades
				var sheen_p := Vector2(sin(_anim_t * 12.0) * 20.0, cos(_anim_t * 12.0) * 20.0)
				draw_circle(sheen_p, 5.0, Color(1.0, 1.0, 1.0, 0.75))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				draw_set_transform(Vector2.ZERO, _rot, Vector2.ONE)
				var shuriken := PackedVector2Array([
					Vector2(0, -32), Vector2(9, -9), Vector2(32, 0), Vector2(9, 9),
					Vector2(0, 32), Vector2(-9, 9), Vector2(-32, 0), Vector2(-9, -9),
				])
				draw_colored_polygon(shuriken, Color("ef4444"))
				var inner := shuriken.duplicate()
				inner.append(shuriken[0])
				draw_polyline(inner, Color("fbbf24"), 3.0)
				draw_string(font, Vector2(-16, 7), "</>", HORIZONTAL_ALIGNMENT_CENTER, 32, 16, Color.WHITE)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_bottle:
		# Bottles (Cetina): Green glass reflections + froth/foam particles
		# Froth / foam bubble trail
		for b_i in 6:
			var b_seed: float = float(b_i) * 1.3
			var b_t: float = fmod(_anim_t * 4.5 + b_seed, 1.0)
			var b_pos: Vector2 = -v_norm * (b_t * 52.0) + Vector2(sin(_anim_t * 14.0 + b_seed) * 11.0, cos(_anim_t * 11.0 + b_seed) * 8.0)
			var b_col := Color(0.95, 1.0, 0.92, (1.0 - b_t) * 0.82)
			var b_rad: float = 4.8 - b_t * 2.2
			draw_circle(b_pos, b_rad, b_col)
			draw_circle(b_pos, b_rad * 0.55, Color(1.0, 1.0, 1.0, (1.0 - b_t) * 0.95))

		# Liquid spray droplets
		for s_i in 4:
			var s_seed: float = float(s_i) * 1.9
			var s_t: float = fmod(_anim_t * 5.2 + s_seed, 1.0)
			var s_pos: Vector2 = -v_norm * (s_t * 38.0) + Vector2(cos(_anim_t * 9.0 + s_seed) * 13.0, sin(_anim_t * 9.0 + s_seed) * 7.0)
			draw_circle(s_pos, 2.2, Color("4ade80", (1.0 - s_t) * 0.85))

		# Green glass aura
		draw_circle(Vector2.ZERO, 46.0, Color("22c55e", 0.32))

		# Bottle sprite or shape
		if _is_bottle_domain and not _bottle_domain_frames.is_empty():
			var idx_bd := mini(1, int(_anim_t / 0.04)) if _anim_t < 0.08 else (2 + (int((_anim_t - 0.08) * 14.0) % mini(4, maxi(1, _bottle_domain_frames.size() - 2))))
			var bdtex: Texture2D = _bottle_domain_frames[idx_bd]
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(bdtex, Rect2(-72, -72, 144, 144), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif not _bottle_frames.is_empty():
			var btex_c: Texture2D = _bottle_frames[int(_anim_t * 14.0) % _bottle_frames.size()]
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(btex_c, Rect2(-68, -68, 136, 136), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_set_transform(Vector2.ZERO, _rot, Vector2.ONE)
			draw_rect(Rect2(-10, -20, 20, 32), Color("16a34a"))
			draw_rect(Rect2(-6, -30, 12, 12), Color("22c55e"))
			draw_rect(Rect2(-10, -8, 20, 10), Color("fbbf24"))
			draw_circle(Vector2(0, -30), 4.5, Color("fef3c7"))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Green glass reflections / gleam across bottle
		var glint_alpha: float = 0.55 + sin(_anim_t * 11.0) * 0.35
		draw_line(Vector2(-14, -22), Vector2(16, 20), Color("86efac", glint_alpha * 0.70), 2.5)
		draw_line(Vector2(-9, -24), Vector2(21, 16), Color(1.0, 1.0, 1.0, glint_alpha * 0.90), 1.5)
	elif _is_chip:
		# Casino Chips (David): Golden spin blur + orange ember sparks
		# Golden spin blur afterimages
		for t_i in range(1, 4):
			var t_pos: Vector2 = -v_norm * (float(t_i) * 14.0)
			var blur_col := Color("fbbf24", 0.35 / float(t_i))
			draw_circle(t_pos, 22.0 - float(t_i) * 4.0, blur_col)
			draw_arc(t_pos, 20.0 - float(t_i) * 3.0, _rot - float(t_i) * 0.6, _rot - float(t_i) * 0.6 + PI, 16, Color("f97316", 0.45 / float(t_i)), 2.5)

		# Orange ember sparks
		for sp_i in 5:
			var sp_seed: float = float(sp_i) * 1.5
			var sp_t: float = fmod(_anim_t * 5.5 + sp_seed, 1.0)
			var sp_pos: Vector2 = -v_norm * (sp_t * 52.0) + Vector2(sin(_anim_t * 16.0 + sp_seed) * 9.0, cos(_anim_t * 14.0 + sp_seed) * 7.0)
			var sp_col := Color("ff7700", (1.0 - sp_t) * 0.85)
			draw_circle(sp_pos, 3.2 * (1.0 - sp_t * 0.5), sp_col)
			draw_circle(sp_pos, 1.6, Color("fef08a", 1.0 - sp_t))

		# Core glow and high-speed spin arc halo
		draw_circle(Vector2.ZERO, 38.0, Color(_glow_col, 0.38))
		draw_arc(Vector2.ZERO, 34.0, _rot, _rot + TAU * 0.75, 24, Color("f59e0b", 0.80), 2.5)

		draw_set_transform(Vector2.ZERO, _rot, Vector2.ONE)
		if _card_tex != null:
			draw_texture_rect(_card_tex, Rect2(-34, -34, 68, 68), false)
		else:
			draw_circle(Vector2.ZERO, 20.0, Color("ffbe0b"))
			draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 24, _glow_col, 3.5)
			draw_circle(Vector2.ZERO, 9.0, Color("ffffff", 0.85))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_card:
		# Cards (Juls): Glowing trail + cyan/crimson trail wisps
		# Glowing trail: trailing faint cards
		for t_i in range(1, 5):
			var t_pos: Vector2 = -v_norm * (float(t_i) * 16.0)
			var t_alpha: float = 0.42 / float(t_i)
			var w_wave: float = sin(_anim_t * 18.0 + float(t_i) * 1.3) * (7.0 * float(t_i) * 0.5)
			var wisp_offset := Vector2(-v_norm.y, v_norm.x) * w_wave
			draw_circle(t_pos + wisp_offset, 18.0 - float(t_i) * 3.0, Color(_glow_col, t_alpha * 0.45))
			var wisp_col := Color("4cc9f0", t_alpha * 0.85) if (t_i % 2 == 0) else Color("e63946", t_alpha * 0.85)
			draw_line(t_pos + wisp_offset, t_pos - v_norm * 14.0 - wisp_offset, wisp_col, 3.2 - float(t_i) * 0.5)

		# Outer card glow aura
		draw_circle(Vector2.ZERO, 42.0, Color(_glow_col, 0.35))
		draw_set_transform(Vector2.ZERO, _rot, Vector2.ONE)
		if _card_tex != null:
			var sz := Vector2(56.0, 76.0)
			draw_texture_rect(_card_tex, Rect2(-sz * 0.5, sz), false)
		else:
			draw_rect(Rect2(-28, -38, 56, 76), Color(0.98, 0.98, 1.0))
			draw_rect(Rect2(-28, -38, 56, 76), _glow_col, false, 2.5)
		# Corner sparkle glint
		var spark_a: float = 0.5 + sin(_anim_t * 16.0) * 0.40
		draw_circle(Vector2(14, -20), 3.5, Color(1.0, 1.0, 1.0, spark_a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif _is_ball:
		# Soccer Balls (Negro): Purple kinetic speed lines + shadow trail
		var perp := Vector2(-v_norm.y, v_norm.x)

		# Shadow trail (dark purple / shadow afterimages)
		for t_i in range(1, 4):
			var shadow_pos: Vector2 = -v_norm * (float(t_i) * 22.0)
			draw_circle(shadow_pos, 28.0 - float(t_i) * 5.0, Color(0.15, 0.03, 0.30, 0.35 / float(t_i)))
			draw_circle(shadow_pos, 20.0 - float(t_i) * 4.0, Color("7e22ce", 0.30 / float(t_i)))

		# Purple kinetic speed lines
		for line_i in range(-2, 3):
			var l_offset: Vector2 = perp * (float(line_i) * 10.0)
			var line_len: float = 48.0 + sin(_anim_t * 28.0 + float(line_i) * 1.5) * 18.0
			var line_start: Vector2 = l_offset - v_norm * 16.0
			var line_end: Vector2 = l_offset - v_norm * (16.0 + line_len)
			var line_col := Color("c084fc", 0.80 - absf(float(line_i)) * 0.15)
			draw_line(line_start, line_end, line_col, 2.5)

		# Kinetic compression shockwave in front
		draw_arc(v_norm * 10.0, 34.0, -PI * 0.40 + v_norm.angle(), PI * 0.40 + v_norm.angle(), 18, Color("e879f9", 0.75), 3.0)

		# Main ball glow
		draw_circle(Vector2.ZERO, 46.0, Color("9333ea", 0.35))
		var btex: Texture2D = null
		if _is_demon_ball and _ball_frames.size() >= 6:
			var b_idx := mini(1, int(_anim_t / 0.04)) if _anim_t < 0.08 else (2 + (int((_anim_t - 0.08) * 16.0) % 4))
			btex = _ball_frames[b_idx]
		elif not _ball_frames.is_empty():
			btex = _ball_frames[int(_anim_t * 16.0) % _ball_frames.size()]
		else:
			btex = _card_tex
		if btex != null:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(btex, Rect2(-116, -74, 154, 148), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_circle(Vector2.ZERO, 22.0, Color.WHITE)
			draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 24, Color("9333ea"), 4.0)
	elif _is_speech:
		# Sonic ripple rings trailing behind
		for r_i in range(1, 4):
			var r_pos: Vector2 = -v_norm * (float(r_i) * 20.0)
			draw_arc(r_pos, 22.0 + float(r_i) * 6.0, -PI * 0.45 + v_norm.angle(), PI * 0.45 + v_norm.angle(), 16, Color("ffd166", 0.45 / float(r_i)), 2.5)

		if _is_speech_domain and not _speech_domain_frames.is_empty():
			var idx_sd := mini(1, int(_anim_t / 0.04)) if _anim_t < 0.08 else (2 + (int((_anim_t - 0.08) * 14.0) % mini(4, maxi(1, _speech_domain_frames.size() - 2))))
			var sdtex: Texture2D = _speech_domain_frames[idx_sd]
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(sdtex, Rect2(-74, -74, 148, 148), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif not _speech_frames.is_empty():
			var idx_s := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _speech_frames.size() - 2)))
			var stex: Texture2D = _speech_frames[idx_s]
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(stex, Rect2(-88, -82, 176, 164), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif _card_tex != null:
			draw_circle(Vector2.ZERO, 38.0, Color("2563eb", 0.28))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(-dir), 1.0))
			draw_texture_rect(_card_tex, Rect2(-72, -62, 144, 124), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			var font := ThemeDB.fallback_font
			var box := Rect2(-atk.size * 0.5, atk.size)
			draw_rect(box, Color(0.98, 0.98, 1.0, 0.95))
			draw_rect(box, Color("ffd166"), false, 3.5)
			draw_string(font, Vector2(-atk.size.x * 0.5, 7.0), atk.proj_text, HORIZONTAL_ALIGNMENT_CENTER,
				atk.size.x, 20, Color("1d4ed8"))
	else:
		if not _abner_frames.is_empty():
			var idx_a := mini(1, int(_anim_t / 0.06)) if _anim_t < 0.12 else (2 + (int((_anim_t - 0.12) * 14.0) % mini(4, _abner_frames.size() - 2)))
			var atex: Texture2D = _abner_frames[idx_a]
			draw_circle(Vector2.ZERO, 48.0, Color("33ff73", 0.22))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(dir), 1.0))
			draw_texture_rect(atex, Rect2(-88, -66, 176, 132), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		var font := ThemeDB.fallback_font
		var green := Color(0.2, 1.0, 0.45)
		# Trailing digital code bits
		for b_i in 4:
			var b_t: float = fmod(_anim_t * 4.0 + float(b_i) * 0.25, 1.0)
			var b_pos: Vector2 = -v_norm * (b_t * 40.0) + Vector2(0, (float(b_i) - 1.5) * 8.0)
			var b_char: String = "1" if (b_i % 2 == 0) else "0"
			draw_string(font, b_pos, b_char, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(green, (1.0 - b_t) * 0.70))

		var box := Rect2(-atk.size * 0.5, atk.size)
		draw_rect(box, Color(green, 0.16))
		draw_rect(box, green, false, 2.0)
		var fs := int(clampf(atk.size.y * 0.55, 22.0, 44.0))
		draw_string(font, Vector2(-atk.size.x * 0.5, fs * 0.35), atk.proj_text, HORIZONTAL_ALIGNMENT_CENTER,
			atk.size.x, fs, green)
