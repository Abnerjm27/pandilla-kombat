extends RefCounted
## Submódulo de captura de video LAN y asistencias Co-op para MatchController.


static func tick_lan_video_stream(mc: Node2D, delta: float) -> void:
	if int(mc._video_task_id) != -1 and WorkerThreadPool.is_task_completed(int(mc._video_task_id)):
		WorkerThreadPool.wait_for_task_completion(int(mc._video_task_id))
		mc._video_task_id = -1
		if int(mc.mode) != mc.M.OVER and GameState.tournament_active_round >= 0 and not (mc._video_out_jpg as PackedByteArray).is_empty():
			var lan_done: Node = mc.get_node_or_null("/root/TournamentLan")
			if lan_done != null and bool(lan_done.call("is_lan_active")):
				lan_done.call("send_video_frame", mc._video_out_meta, mc._video_out_jpg)
		mc._video_out_jpg = PackedByteArray()

	if int(mc.mode) == mc.M.OVER or not GameState.tournament_mode or GameState.tournament_active_round < 0:
		return
	if DisplayServer.get_name() == "headless":
		return
	var lan: Node = mc.get_node_or_null("/root/TournamentLan")
	if lan == null or not bool(lan.call("is_lan_active")):
		return
	var key := "%d_%d" % [GameState.tournament_active_round, GameState.tournament_active_match]
	var prof: Dictionary = lan.call("get_capture_profile_for_match", key)
	if not bool(prof.get("enabled", false)):
		mc._video_capture_accum = 0.0
		return

	var base_fps := maxf(1.0, float(prof.get("fps", 18.0)))
	var eff_fps := maxf(6.0, base_fps * float(mc._video_fps_scale))
	var interval := 1.0 / eff_fps
	mc._video_capture_accum = minf(float(mc._video_capture_accum) + delta, interval)
	if int(mc._video_task_id) != -1 or float(mc._video_capture_accum) < interval:
		return
	mc._video_capture_accum = 0.0

	var tex: ViewportTexture = mc.get_viewport().get_texture()
	if tex == null:
		return
	var t0 := Time.get_ticks_usec()
	var img: Image = tex.get_image()
	var cap_us := Time.get_ticks_usec() - t0
	var cur_fps := float(Engine.get_frames_per_second())
	if (cur_fps > 0.0 and cur_fps < 56.0) or cap_us > 5500:
		mc._video_fps_scale = maxf(0.45, float(mc._video_fps_scale) - 0.12)
	elif cap_us <= 4000 and (cur_fps <= 0.0 or cur_fps >= 58.0):
		mc._video_fps_scale = minf(1.0, float(mc._video_fps_scale) + 0.05)

	if img == null or img.is_empty():
		return
	var tw := int(prof.get("width", 480))
	var th := int(prof.get("height", 270))
	var qual := float(prof.get("quality", 0.58))
	mc._video_seq = int(mc._video_seq) + 1
	mc._video_out_meta = {
		"key": key,
		"round_idx": GameState.tournament_active_round,
		"match_idx": GameState.tournament_active_match,
		"station": str(lan.get("station_name")),
		"title": GameState.tournament_round_title,
		"round": int(mc.round_no),
		"seq": int(mc._video_seq),
		"w": tw,
		"h": th,
	}
	mc._video_out_jpg = PackedByteArray()
	mc._video_task_id = WorkerThreadPool.add_task(func() -> void:
		if img.get_width() != tw or img.get_height() != th:
			img.resize(tw, th, Image.INTERPOLATE_BILINEAR)
		mc._video_out_jpg = img.save_jpg_to_buffer(qual)
	)


static func trigger_coop_assist(mc: Node2D) -> bool:
	if not bool(mc.coop_mode) or int(mc.mode) != mc.M.FIGHT or bool(mc._assist_busy) or bool(mc._ko_swap_pending) or bool(mc._domain_busy) or mc.domain_stage.visible:
		return false
	if float(mc._assist_cd) > 0.0 or int(mc._assist_left) <= 0 or mc.teams.is_empty() or (mc.teams[0] as Array).size() < 2:
		return false
	var bench_f: Fighter = mc.teams[0][1 - int(mc.active_idx[0])]
	if not is_instance_valid(bench_f) or bench_f.hp <= 0.0 or not is_instance_valid(mc.f1) or not is_instance_valid(mc.f2):
		return false

	mc._assist_busy = true
	mc._assist_cd = mc.COOP_ASSIST_CD
	mc._assist_left = int(mc._assist_left) - 1
	mc.hud.set_coop_assist(true, mc._assist_cd, mc._assist_left, bench_f.pre)

	var assist_face: int = mc.f1.facing
	var start_x := clampf(mc.f1.position.x - assist_face * 95.0, -mc.STAGE_HALF + 35.0, mc.STAGE_HALF - 35.0)
	var assist_pos := Vector2(start_x, mc.GROUND_Y)
	var who_lbl := "J1" if bench_f.pre == "p1_" else "J2"
	mc._on_spark(assist_pos + Vector2(0, -195), "¡ASISTENCIA %s!" % who_lbl, bench_f.data.accent)
	Sfx.play("whoosh_heavy")

	if is_instance_valid(mc._assist_node):
		mc._assist_node.queue_free()
	var anode := Node2D.new()
	anode.position = assist_pos
	anode.z_index = 9
	var arig := SpriteRig.try_create(bench_f.data.sprite_dir)
	if arig != null:
		arig.flip_h = (assist_face < 0)
		arig.modulate = Fighter.ALT_PALETTE_MOD if bench_f.alt_palette else Color.WHITE
		var anim := "heavy" if arig.sprite_frames.has_animation("heavy") else ("cast_code" if arig.sprite_frames.has_animation("cast_code") else "idle")
		arig.play(anim)
		anode.add_child(arig)
	mc.add_child(anode)
	mc._assist_node = anode

	if DisplayServer.get_name() == "headless":
		deliver_coop_assist_hit(mc, bench_f, assist_pos, assist_face)
		if is_instance_valid(mc._assist_node):
			mc._assist_node.queue_free()
			mc._assist_node = null
		mc._assist_busy = false
		return true

	run_coop_assist_sequence(mc, anode, bench_f, assist_face)
	return true


static func deliver_coop_assist_hit(mc: Node2D, bench_f: Fighter, origin: Vector2, face: int) -> void:
	if not is_instance_valid(mc.f2) or mc.f2.state == Fighter.S.KO:
		return
	var dx: float = (mc.f2.position.x - origin.x) * float(face)
	if dx >= -60.0 and dx <= 340.0 and absf(mc.f2.position.y - mc.GROUND_Y) <= 170.0:
		bench_f.position = origin
		bench_f.facing = face
		var atk := AttackData.new()
		atk.key = "heavy"
		atk.display_name = "Asistencia Co-op"
		atk.damage = 48.0
		atk.hitstun = 18
		atk.blockstun = 10
		atk.knockback = 220.0
		atk.guard_damage = 18.0
		atk.meter = 0.0
		mc.f2.take_hit(bench_f, atk)
		if mc.f2.hp <= 0.0 and mc.f2.state != Fighter.S.KO:
			mc.f2.state = Fighter.S.KO
			mc.f2.knocked_out.emit(mc.f2)


static func run_coop_assist_sequence(mc: Node2D, anode: Node2D, bench_f: Fighter, face: int) -> void:
	var dash_x := clampf(anode.position.x + float(face) * 90.0, -mc.STAGE_HALF + 35.0, mc.STAGE_HALF - 35.0)
	var tw: Tween = mc.create_tween()
	tw.tween_property(anode, "position:x", dash_x, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished
	if not is_instance_valid(mc) or not mc.is_inside_tree():
		if is_instance_valid(anode):
			anode.queue_free()
		return
	if is_instance_valid(anode) and int(mc.mode) == mc.M.FIGHT:
		deliver_coop_assist_hit(mc, bench_f, anode.position, face)
	await mc.get_tree().create_timer(0.18).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree():
		if is_instance_valid(anode):
			anode.queue_free()
		return
	if is_instance_valid(anode):
		var out_tw: Tween = mc.create_tween().set_parallel(true)
		out_tw.tween_property(anode, "position:x", anode.position.x - float(face) * 70.0, 0.22)
		out_tw.tween_property(anode, "modulate:a", 0.0, 0.22)
		await out_tw.finished
	if is_instance_valid(anode):
		anode.queue_free()
	if not is_instance_valid(mc):
		return
	if mc._assist_node == anode:
		mc._assist_node = null
	mc._assist_busy = false
