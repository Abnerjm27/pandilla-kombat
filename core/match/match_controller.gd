extends Node2D
## Controla el combate: rondas, timer, cámara, Expansión de Dominio y Fatality.

enum M { INTRO, FIGHT, DOMAIN, ROUND_END, FINISH, OVER }

const GROUND_Y := 600.0
const STAGE_HALF := 1100.0
const FINISH_WINDOW := 6.0
const MotoGirlStrikerClass = preload("res://core/combat/moto_girl_striker.gd")
const MatchIntroClass = preload("res://core/match/match_intro.gd")
const TouchControlsScene := preload("res://scenes/touch_controls.tscn")
const StageInteractableScene := preload("res://scenes/stage_interactable.tscn")

@onready var f1: Fighter = $P1
@onready var f2: Fighter = $P2
@onready var stage: Stage = $Stage
@onready var domain_stage: Stage = $DomainStage
@onready var cam: Camera2D = $Camera2D
@onready var hud: Hud = $Hud
@onready var overlay: ColorRect = $FxLayer/FadeOverlay
@onready var fx: CanvasLayer = $FxLayer
@onready var pause_menu: PauseMenu = $PauseMenu
var mode: int = M.INTRO
var round_time: float = 99.0
var wins: Array = [0, 0]
var round_no: int = 1
var shake_amt: float = 0.0
var finish_left: float = 0.0
var finish_winner: Fighter
var finish_loser: Fighter
var ready_done: bool = false
var cam_override_active: bool = false
var cam_override_pos: Vector2 = Vector2(0.0, 325.0)
var cam_override_zoom: Vector2 = Vector2.ONE
var skip_intro: bool = false
var tag_mode: bool = false
var teams: Array = [[], []]
var active_idx: Array[int] = [0, 0]
var tag_cd: Array[float] = [0.0, 0.0]
var reserve_heal_cap: Array[float] = [0.0, 0.0]
var _tag_busy: Array[bool] = [false, false]
var _ko_swap_pending: bool = false
var _winner_was_transformed: bool = false
var _domain_busy: bool = false
var _domain_fade_tween: Tween = null
var gauntlet: BossGauntletController = null
var touch_controls: TouchControls = null
const COOP_ASSIST_CD := 8.0
const COOP_ASSIST_MAX := 2

var _stage_props: Array[StageInteractable] = []
var _arcade_perfect_round: bool = false
var coop_mode: bool = false
var _assist_cd: float = 0.0
var _assist_left: int = COOP_ASSIST_MAX
var _assist_busy: bool = false
var _assist_node: Node2D = null
var _video_capture_accum: float = 0.0
var _video_task_id: int = -1
var _video_out_jpg: PackedByteArray = PackedByteArray()
var _video_out_meta: Dictionary = {}
var _video_fps_scale: float = 1.0
var _video_seq: int = 0
var _lan_aborted: bool = false


func _ready() -> void:
	var init_layers := GameState.story_stage_layers if (GameState.story_mode and not GameState.story_stage_layers.is_empty()) else GameState.resolve_versus_stage_layers()
	stage.setup({"layers": init_layers})
	tag_mode = GameState.tag_mode
	coop_mode = tag_mode and GameState.coop_mode and GameState.story_gauntlet_ids.is_empty()
	if coop_mode:
		GameState.vs_cpu = true
	hud.set_coop_mode(coop_mode)

	_init_fighter(f1, GameState.p1_id, 1, "p1_")
	_init_fighter(f2, GameState.p2_id, 2, "p2_")
	f2.set_cpu(GameState.vs_cpu, GameState.cpu_level)
	f2.alt_palette = (GameState.p1_id == GameState.p2_id)
	f2._sync_rig()
	f1.opp = f2
	f2.opp = f1

	if tag_mode:
		var p1b := Fighter.new()
		p1b.name = "P1B"
		p1b.z_index = 10
		add_child(p1b)
		_init_fighter(p1b, GameState.p1_partner_id, 1, "p2_" if coop_mode else "p1_")
		p1b.alt_palette = (GameState.p1_partner_id == GameState.p1_id)
		p1b._sync_rig()
		p1b.visible = false
		p1b.active = false
		p1b.process_mode = Node.PROCESS_MODE_DISABLED

		var p2b := Fighter.new()
		p2b.name = "P2B"
		p2b.z_index = 10
		add_child(p2b)
		_init_fighter(p2b, GameState.p2_partner_id, 2)
		p2b.set_cpu(GameState.vs_cpu, GameState.cpu_level)
		p2b.alt_palette = (GameState.p2_partner_id in [GameState.p1_id, GameState.p1_partner_id, GameState.p2_id])
		p2b._sync_rig()
		p2b.visible = false
		p2b.active = false
		p2b.process_mode = Node.PROCESS_MODE_DISABLED

		teams = [[f1, p1b], [f2, p2b]]
		hud.setup_tag(p1b, p2b)
	else:
		teams = [[f1], [f2]]

	cam.make_current()

	hud.setup(f1, f2)
	hud.set_wins(wins)
	pause_menu.setup(f1, f2, func() -> bool: return mode == M.FIGHT)
	touch_controls = TouchControlsScene.instantiate() as TouchControls
	add_child(touch_controls)
	touch_controls.setup(f1, tag_mode, f2)
	touch_controls.set_combat_visible(false)
	touch_controls.pause_requested.connect(func() -> void:
		if mode == M.FIGHT and not get_tree().paused:
			pause_menu._open_pause())
	touch_controls.fatality_requested.connect(_on_touch_fatality_requested)
	touch_controls.interact_requested.connect(func() -> void: _on_interact_requested(f1))
	if not GameState.story_mode:
		_spawn_stage_props(init_layers)
	if GameState.arcade_mode:
		_apply_arcade_setup()
	if GameState.tournament_mode:
		hud.set_arcade_badge(GameState.tournament_round_title)
		var lan := get_node_or_null("/root/TournamentLan")
		if lan != null:
			if not lan.is_connected("match_force_released", _on_lan_match_force_released):
				lan.connect("match_force_released", _on_lan_match_force_released)
			if not lan.is_connected("disconnected_from_host", _on_lan_disconnected_during_match):
				lan.connect("disconnected_from_host", _on_lan_disconnected_during_match)
			var invalid_claim := bool(lan.call("is_client")) and (
				int(lan.get("active_claimed_round")) != GameState.tournament_active_round
				or int(lan.get("active_claimed_match")) != GameState.tournament_active_match
			)
			var pending_disc := not str(lan.get("pending_disconnect_reason")).is_empty() and not bool(lan.call("is_lan_active"))
			if invalid_claim or pending_disc:
				ready_done = true
				call_deferred("_abort_lan_match_to_bracket")
				return
	if GameState.story_mode and not GameState.story_gauntlet_ids.is_empty():
		gauntlet = BossGauntletController.new()
		add_child(gauntlet)
		gauntlet.setup(self, GameState.story_gauntlet_ids)
	ready_done = true
	Sfx.play_bgm("bgm_fight")
	_start_round()


func _init_fighter(f: Fighter, id: String, player: int, input_prefix: String = "") -> void:
	f.setup(Roster.by_id(id), player, GROUND_Y, STAGE_HALF, input_prefix)
	f.spark.connect(_on_spark)
	f.shake.connect(func(a: float) -> void: shake_amt = maxf(shake_amt, a))
	f.domain_requested.connect(_on_domain_requested)
	f.domain_changed.connect(_on_domain_changed)
	f.knocked_out.connect(_on_ko)
	f.tag_requested.connect(_on_tag_requested)
	f.interact_requested.connect(_on_interact_requested)


func _clear_domain_overlay() -> void:
	if _domain_fade_tween != null and _domain_fade_tween.is_valid():
		_domain_fade_tween.kill()
	_domain_fade_tween = null
	if overlay != null:
		overlay.color = Color(0, 0, 0, 0.0)


# ---------------------------------------------------------------- rondas

func _start_round() -> void:
	if _lan_aborted or not is_inside_tree():
		return
	mode = M.INTRO
	_ko_swap_pending = false
	_domain_busy = false
	_assist_cd = 0.0
	_assist_left = COOP_ASSIST_MAX
	_assist_busy = false
	if is_instance_valid(_assist_node):
		_assist_node.queue_free()
		_assist_node = null
	_clear_domain_overlay()
	domain_stage.visible = false
	stage.visible = true
	if gauntlet != null:
		gauntlet.set_council_visible(true)
	get_tree().call_group("projectiles", "queue_free")
	for prop in _stage_props:
		if is_instance_valid(prop):
			prop.reset_for_round()
	if tag_mode:
		active_idx = [0, 0]
		tag_cd = [0.0, 0.0]
		reserve_heal_cap = [0.0, 0.0]
		_tag_busy = [false, false]
		if gauntlet != null and round_no > 1 and not gauntlet.boss_fighters.is_empty():
			for idx in teams[0].size():
				var tf0: Fighter = teams[0][idx]
				tf0.reset_round(-260.0, 1)
				tf0.active = false
				tf0.visible = (idx == 0)
				tf0.process_mode = Node.PROCESS_MODE_INHERIT if idx == 0 else Node.PROCESS_MODE_DISABLED
			f1 = teams[0][0]
			var b_idx := clampi(gauntlet.current_idx, 0, gauntlet.boss_fighters.size() - 1)
			for i in gauntlet.boss_fighters.size():
				var bf: Fighter = gauntlet.boss_fighters[i]
				if i == b_idx:
					var keep_hp := maxf(1.0, bf.hp)
					bf.process_mode = Node.PROCESS_MODE_INHERIT
					bf.visible = true
					bf.reset_round(260.0, -1)
					bf.hp = keep_hp
					bf.active = false
					f2 = bf
					teams[1][0] = bf
				else:
					bf.active = false
					bf.visible = false
					bf.process_mode = Node.PROCESS_MODE_DISABLED
			if teams[1].size() > 1 and is_instance_valid(teams[1][1]):
				teams[1][1].active = false
				teams[1][1].visible = false
				teams[1][1].process_mode = Node.PROCESS_MODE_DISABLED
			f1.opp = f2
			teams[0][1].opp = f2
			f2.opp = f1
			hud.setup(f1, f2)
			hud.update_tag_state(0, f1, teams[0][1], 0.0)
			hud.set_gauntlet_progress(b_idx + 1, gauntlet.queue.size())
			pause_menu.setup(f1, f2, func() -> bool: return mode == M.FIGHT)
			if touch_controls != null:
				touch_controls.setup(f1, tag_mode)
		else:
			for side in 2:
				for idx in teams[side].size():
					var tf: Fighter = teams[side][idx]
					tf.reset_round(-260.0 if side == 0 else 260.0, 1 if side == 0 else -1)
					tf.active = false
					tf.visible = (idx == 0)
					tf.process_mode = Node.PROCESS_MODE_INHERIT if idx == 0 else Node.PROCESS_MODE_DISABLED
			f1 = teams[0][0]
			f2 = teams[1][0]
			f1.opp = f2
			f2.opp = f1
			hud.update_tag_state(0, f1, teams[0][1], 0.0)
			hud.update_tag_state(1, f2, teams[1][1], 0.0)
			if gauntlet != null:
				hud.set_gauntlet_progress(gauntlet.current_idx + 1, gauntlet.queue.size())
			pause_menu.setup(f1, f2, func() -> bool: return mode == M.FIGHT)
			if touch_controls != null:
				touch_controls.setup(f1, tag_mode)
	else:
		f1.reset_round(-260.0, 1)
		f2.reset_round(260.0, -1)
		f1.active = false
		f2.active = false
	if round_no == 1 and not skip_intro and not GameState.story_mode and DisplayServer.get_name() != "headless":
		if touch_controls != null:
			touch_controls.set_combat_visible(false)
		await play_match_intro()
	round_time = 240.0 if gauntlet != null else 99.0
	hud.set_time(round_time)
	Sfx.play("round_start")
	if gauntlet != null and round_no > 1:
		hud.banner("¡ÚLTIMA OPORTUNIDAD!", Color("ffd166"), "Jefe %d/%d · %s" % [gauntlet.current_idx + 1, gauntlet.queue.size(), f2.data.display_name.to_upper()], 1.2)
	else:
		hud.banner("2v2 TAG · COMBATE" if tag_mode else ("RONDA %d" % round_no), Color.WHITE, "", 1.0)
	await get_tree().create_timer(1.4).timeout
	hud.banner("¡PELEA!", Color("ff4d4d"), "", 0.6)
	f1.active = true
	f2.active = true
	if GameState.arcade_mode and GameState.arcade_active_mod == "domain_surge":
		f1.meter = maxf(f1.meter, 65.0)
		f2.meter = maxf(f2.meter, 65.0)
	mode = M.FIGHT
	if touch_controls != null:
		touch_controls.setup(f1, tag_mode)
		touch_controls.set_combat_visible(true)


func play_match_intro() -> Node:
	var intro: Node = MatchIntroClass.new()
	add_child(intro)
	await intro.play_match_intro(self, f1, f2, hud)
	return intro


func _physics_process(delta: float) -> void:
	if not ready_done:
		return
	_push_apart()
	_update_camera(delta)
	match mode:
		M.FIGHT:
			if not _domain_busy and (_domain_fade_tween == null or not _domain_fade_tween.is_valid()) and overlay != null and overlay.color.a > 0.01:
				overlay.color = Color(0, 0, 0, 0.0)
			var props_active := not _domain_busy and (domain_stage == null or not domain_stage.visible)
			var p1_prop_near := false
			for prop in _stage_props:
				if is_instance_valid(prop):
					if props_active and prop.visible:
						prop.update_prompt(f1, f2)
						if prop.is_in_range(f1) and not f1.is_cpu:
							p1_prop_near = true
					else:
						prop.update_prompt(null, null)
			if touch_controls != null:
				touch_controls.set_interact_available(p1_prop_near)
			if gauntlet != null:
				gauntlet.tick(delta, self)
			if not _ko_swap_pending and (gauntlet == null or not gauntlet._swapping):
				round_time = maxf(0.0, round_time - delta)
				hud.set_time(round_time)
				if tag_mode:
					for side in 2:
						tag_cd[side] = maxf(0.0, tag_cd[side] - delta)
						var partner: Fighter = teams[side][1 - active_idx[side]]
						if partner != null and partner.hp > 0.0 and partner.hp < reserve_heal_cap[side]:
							partner.hp = minf(reserve_heal_cap[side], partner.hp + 16.0 * delta)
					hud.set_tag_cooldowns(tag_cd[0], tag_cd[1])
				if coop_mode and not _domain_busy and not domain_stage.visible and teams.size() > 0 and teams[0].size() > 1:
					_assist_cd = maxf(0.0, _assist_cd - delta)
					var bench_f: Fighter = teams[0][1 - active_idx[0]]
					if is_instance_valid(bench_f):
						hud.set_coop_assist(true, _assist_cd, _assist_left, bench_f.pre)
						if bench_f.hp > 0.0:
							if Input.is_action_just_pressed(bench_f.pre + "tag") and tag_cd[0] <= 0.0 and not _tag_busy[0] and not _assist_busy:
								execute_tag(0, false)
							elif Input.is_action_just_pressed(bench_f.pre + "special") and _assist_cd <= 0.0 and _assist_left > 0 and not _assist_busy and not _tag_busy[0]:
								trigger_coop_assist()
				elif hud != null:
					hud.set_coop_assist(false, 0.0, 0, "")
				if round_time <= 0.0:
					_time_over()
		M.FINISH:
			if touch_controls != null:
				touch_controls.set_interact_available(false)
			_finish_tick(delta)
		_:
			if touch_controls != null:
				touch_controls.set_interact_available(false)


func _exit_tree() -> void:
	var lan := get_node_or_null("/root/TournamentLan")
	if lan != null:
		if lan.is_connected("match_force_released", _on_lan_match_force_released):
			lan.disconnect("match_force_released", _on_lan_match_force_released)
		if lan.is_connected("disconnected_from_host", _on_lan_disconnected_during_match):
			lan.disconnect("disconnected_from_host", _on_lan_disconnected_during_match)
	if _video_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_video_task_id)
		_video_task_id = -1


func _on_lan_match_force_released(r_idx: int, m_idx: int, _reason: String) -> void:
	if not is_inside_tree() or not GameState.tournament_mode:
		return
	if r_idx >= 0 and (GameState.tournament_active_round != r_idx or GameState.tournament_active_match != m_idx):
		return
	_abort_lan_match_to_bracket()


func _on_lan_disconnected_during_match(_reason: String) -> void:
	if not is_inside_tree() or not GameState.tournament_mode:
		return
	_abort_lan_match_to_bracket()


func _abort_lan_match_to_bracket() -> void:
	if _lan_aborted:
		return
	_lan_aborted = true
	GameState.tournament_active_round = -1
	GameState.tournament_active_match = -1
	mode = M.OVER
	_video_capture_accum = 0.0
	_video_out_jpg = PackedByteArray()
	get_tree().paused = false
	if SceneTransition._busy:
		_go_bracket_when_transition_free()
	else:
		SceneTransition.change_scene("res://scenes/tournament_bracket.tscn")


func _go_bracket_when_transition_free() -> void:
	while is_inside_tree() and SceneTransition._busy:
		await get_tree().process_frame
	if is_inside_tree():
		SceneTransition.change_scene("res://scenes/tournament_bracket.tscn")


func _process(delta: float) -> void:
	_tick_lan_video_stream(delta)


func _tick_lan_video_stream(delta: float) -> void:
	if _video_task_id != -1 and WorkerThreadPool.is_task_completed(_video_task_id):
		WorkerThreadPool.wait_for_task_completion(_video_task_id)
		_video_task_id = -1
		if mode != M.OVER and GameState.tournament_active_round >= 0 and not _video_out_jpg.is_empty():
			var lan_done := get_node_or_null("/root/TournamentLan")
			if lan_done != null and bool(lan_done.call("is_lan_active")):
				lan_done.call("send_video_frame", _video_out_meta, _video_out_jpg)
		_video_out_jpg = PackedByteArray()

	if mode == M.OVER or not GameState.tournament_mode or GameState.tournament_active_round < 0:
		return
	if DisplayServer.get_name() == "headless":
		return
	var lan := get_node_or_null("/root/TournamentLan")
	if lan == null or not bool(lan.call("is_lan_active")):
		return
	var key := "%d_%d" % [GameState.tournament_active_round, GameState.tournament_active_match]
	var prof: Dictionary = lan.call("get_capture_profile_for_match", key)
	if not bool(prof.get("enabled", false)):
		_video_capture_accum = 0.0
		return

	var base_fps := maxf(1.0, float(prof.get("fps", 18.0)))
	var eff_fps := maxf(6.0, base_fps * _video_fps_scale)
	var interval := 1.0 / eff_fps
	_video_capture_accum = minf(_video_capture_accum + delta, interval)
	if _video_task_id != -1 or _video_capture_accum < interval:
		return
	_video_capture_accum = 0.0

	var tex := get_viewport().get_texture()
	if tex == null:
		return
	var t0 := Time.get_ticks_usec()
	var img := tex.get_image()
	var cap_us := Time.get_ticks_usec() - t0
	var cur_fps := float(Engine.get_frames_per_second())
	if (cur_fps > 0.0 and cur_fps < 56.0) or cap_us > 5500:
		_video_fps_scale = maxf(0.45, _video_fps_scale - 0.12)
	elif cap_us <= 4000 and (cur_fps <= 0.0 or cur_fps >= 58.0):
		_video_fps_scale = minf(1.0, _video_fps_scale + 0.05)

	if img == null or img.is_empty():
		return
	var tw := int(prof.get("width", 480))
	var th := int(prof.get("height", 270))
	var qual := float(prof.get("quality", 0.58))
	_video_seq += 1
	_video_out_meta = {
		"key": key,
		"round_idx": GameState.tournament_active_round,
		"match_idx": GameState.tournament_active_match,
		"station": str(lan.get("station_name")),
		"title": GameState.tournament_round_title,
		"round": round_no,
		"seq": _video_seq,
		"w": tw,
		"h": th,
	}
	_video_out_jpg = PackedByteArray()
	_video_task_id = WorkerThreadPool.add_task(func() -> void:
		if img.get_width() != tw or img.get_height() != th:
			img.resize(tw, th, Image.INTERPOLATE_BILINEAR)
		_video_out_jpg = img.save_jpg_to_buffer(qual)
	)


func _on_tag_requested(f: Fighter) -> void:
	if not tag_mode or mode != M.FIGHT or _ko_swap_pending:
		return
	if gauntlet != null and f.pid == 2:
		return
	var side := 0 if f.pid == 1 else 1
	if f != teams[side][active_idx[side]]:
		return
	execute_tag(side, false)


func execute_tag(side: int, is_ko_forced: bool = false) -> bool:
	if not tag_mode or _tag_busy[side]:
		return false
	if not is_ko_forced and (mode != M.FIGHT or tag_cd[side] > 0.0):
		return false
	var cur_idx := active_idx[side]
	var next_idx := 1 - cur_idx
	var outgoing: Fighter = teams[side][cur_idx]
	var partner: Fighter = teams[side][next_idx]
	if partner == null or partner.hp <= 0.0:
		return false
	_tag_busy[side] = true
	if outgoing.domain_on:
		outgoing.end_domain()
	reserve_heal_cap[side] = minf(outgoing.data.max_hp, outgoing.hp + outgoing.data.max_hp * 0.25) if outgoing.hp > 0.0 else 0.0
	var out_x := outgoing.position.x
	var out_face := outgoing.facing
	outgoing.active = false
	outgoing.visible = false
	outgoing.process_mode = Node.PROCESS_MODE_DISABLED

	active_idx[side] = next_idx
	var opp_f: Fighter = f2 if side == 0 else f1
	partner.process_mode = Node.PROCESS_MODE_INHERIT
	partner.visible = true
	partner.active = true
	partner.opp = opp_f
	opp_f.opp = partner
	partner.position = Vector2(clampf(out_x - out_face * 110.0, -STAGE_HALF + 40.0, STAGE_HALF - 40.0), GROUND_Y)
	partner.facing = out_face
	partner.vel = Vector2.ZERO
	partner.state = Fighter.S.IDLE
	partner.ib.clear()
	partner._sync_rig()

	if side == 0:
		f1 = partner
	else:
		f2 = partner
	if not outgoing.domain_on:
		partner.meter = maxf(partner.meter, outgoing.meter)
		outgoing.meter = 0.0
	pause_menu.setup(f1, f2, func() -> bool: return mode == M.FIGHT)
	if touch_controls != null:
		touch_controls.set_fighters(f1, f2)
	tag_cd[side] = 3.0
	hud.update_tag_state(side, partner, outgoing, tag_cd[side])
	if not is_ko_forced:
		partner.start_tag_attack()
		var enter_txt := "¡RELEVO!"
		if side == 0 and coop_mode:
			enter_txt = "¡ENTRA J1!" if partner.pre == "p1_" else "¡ENTRA J2!"
		_on_spark(partner.position + Vector2(0, -195), enter_txt, partner.data.accent)
		Sfx.play("whoosh_heavy")
	else:
		partner.tag_invuln = 0.85
		partner.vel.x = partner.facing * 360.0
		var ko_enter_txt := "¡ENTRA EL RELEVO!"
		if side == 0 and coop_mode:
			ko_enter_txt = "¡ENTRA J1!" if partner.pre == "p1_" else "¡ENTRA J2!"
		_on_spark(partner.position + Vector2(0, -195), ko_enter_txt, Color("ffd166"))
		Sfx.play("round_start")
	_tag_busy[side] = false
	if side == 0 and coop_mode and is_instance_valid(outgoing):
		hud.set_coop_assist(true, _assist_cd, _assist_left, outgoing.pre)
	return true


func trigger_coop_assist() -> bool:
	if not coop_mode or mode != M.FIGHT or _assist_busy or _ko_swap_pending or _domain_busy or domain_stage.visible:
		return false
	if _assist_cd > 0.0 or _assist_left <= 0 or teams.is_empty() or teams[0].size() < 2:
		return false
	var bench_f: Fighter = teams[0][1 - active_idx[0]]
	if not is_instance_valid(bench_f) or bench_f.hp <= 0.0 or not is_instance_valid(f1) or not is_instance_valid(f2):
		return false

	_assist_busy = true
	_assist_cd = COOP_ASSIST_CD
	_assist_left -= 1
	hud.set_coop_assist(true, _assist_cd, _assist_left, bench_f.pre)

	var assist_face: int = f1.facing
	var start_x := clampf(f1.position.x - assist_face * 95.0, -STAGE_HALF + 35.0, STAGE_HALF - 35.0)
	var assist_pos := Vector2(start_x, GROUND_Y)
	var who_lbl := "J1" if bench_f.pre == "p1_" else "J2"
	_on_spark(assist_pos + Vector2(0, -195), "¡ASISTENCIA %s!" % who_lbl, bench_f.data.accent)
	Sfx.play("whoosh_heavy")

	if is_instance_valid(_assist_node):
		_assist_node.queue_free()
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
	add_child(anode)
	_assist_node = anode

	if DisplayServer.get_name() == "headless":
		_deliver_coop_assist_hit(bench_f, assist_pos, assist_face)
		if is_instance_valid(_assist_node):
			_assist_node.queue_free()
			_assist_node = null
		_assist_busy = false
		return true

	_run_coop_assist_sequence(anode, bench_f, assist_face)
	return true


func _deliver_coop_assist_hit(bench_f: Fighter, origin: Vector2, face: int) -> void:
	if not is_instance_valid(f2) or f2.state == Fighter.S.KO:
		return
	var dx: float = (f2.position.x - origin.x) * float(face)
	if dx >= -60.0 and dx <= 340.0 and absf(f2.position.y - GROUND_Y) <= 170.0:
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
		f2.take_hit(bench_f, atk)
		if f2.hp <= 0.0 and f2.state != Fighter.S.KO:
			f2.state = Fighter.S.KO
			f2.knocked_out.emit(f2)


func _run_coop_assist_sequence(anode: Node2D, bench_f: Fighter, face: int) -> void:
	var dash_x := clampf(anode.position.x + float(face) * 90.0, -STAGE_HALF + 35.0, STAGE_HALF - 35.0)
	var tw := create_tween()
	tw.tween_property(anode, "position:x", dash_x, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished
	if is_instance_valid(self) and is_instance_valid(anode) and mode == M.FIGHT:
		_deliver_coop_assist_hit(bench_f, anode.position, face)
	await get_tree().create_timer(0.18).timeout
	if is_instance_valid(anode):
		var out_tw := create_tween().set_parallel(true)
		out_tw.tween_property(anode, "position:x", anode.position.x - float(face) * 70.0, 0.22)
		out_tw.tween_property(anode, "modulate:a", 0.0, 0.22)
		await out_tw.finished
	if is_instance_valid(anode):
		anode.queue_free()
	if _assist_node == anode:
		_assist_node = null
	_assist_busy = false


func _on_ko(f: Fighter) -> void:
	if mode == M.ROUND_END or mode == M.FINISH or mode == M.OVER or _ko_swap_pending:
		return
	if gauntlet != null and f.pid == 2:
		if await gauntlet.handle_boss_ko(self, f):
			return
		_freeze_all_fighters()
		wins[0] = 2
		hud.set_wins(wins)
		_match_over(f1)
		return
	if tag_mode and (gauntlet == null or f.pid == 1):
		var side := 0 if f.pid == 1 else 1
		var partner: Fighter = teams[side][1 - active_idx[side]]
		if partner != null and partner.hp > 0.0:
			_ko_swap_pending = true
			Sfx.play("ko")
			shake_amt = 18.0
			f.active = false
			var other_f: Fighter = f.opp
			other_f.active = false
			hud.banner("¡1ER K.O.!", Color("ffb703"), "Entra el relevo", 0.9, true)
			await get_tree().create_timer(0.75).timeout
			if mode != M.FIGHT and mode != M.DOMAIN:
				_ko_swap_pending = false
				return
			var was_domain := (mode == M.DOMAIN)
			if is_instance_valid(other_f) and not was_domain:
				other_f.active = true
			_ko_swap_pending = false
			execute_tag(side, true)
			if was_domain and is_instance_valid(teams[side][active_idx[side]]):
				teams[side][active_idx[side]].active = false
			return
	var winner := f.opp
	_end_round(winner, f)


func _time_over() -> void:
	if tag_mode:
		var hp1: float = maxf(0.0, teams[0][0].hp) + maxf(0.0, teams[0][1].hp)
		var hp2: float = maxf(0.0, f2.hp) if gauntlet != null else (maxf(0.0, teams[1][0].hp) + maxf(0.0, teams[1][1].hp))
		if absf(hp1 - hp2) < 0.5:
			mode = M.ROUND_END
			hud.banner("EMPATE", Color.WHITE, "", 1.5)
			await get_tree().create_timer(2.0).timeout
			if _lan_aborted or not is_inside_tree():
				return
			_start_round()
			return
		var w_tag := f1 if hp1 > hp2 else f2
		_end_round(w_tag, w_tag.opp, true)
		return
	if absf(f1.hp - f2.hp) < 0.5:
		mode = M.ROUND_END
		hud.banner("EMPATE", Color.WHITE, "", 1.5)
		await get_tree().create_timer(2.0).timeout
		if _lan_aborted or not is_inside_tree():
			return
		_start_round()
		return
	var w := f1 if f1.hp > f2.hp else f2
	_end_round(w, w.opp, true)


func _freeze_all_fighters() -> void:
	_assist_busy = false
	if is_instance_valid(_assist_node):
		_assist_node.queue_free()
		_assist_node = null
	if hud != null:
		hud.set_coop_assist(false, 0.0, 0, "")
	if touch_controls != null:
		touch_controls.set_finish_mode(false)
		touch_controls.set_domain_guard_mode(false)
		touch_controls.set_combat_visible(false)
	get_tree().call_group("projectiles", "queue_free")
	for prop in _stage_props:
		if is_instance_valid(prop):
			prop.reset_for_round()
	for c in get_children():
		if c is BossRaidStriker:
			c.queue_free()
	var pool: Array[Fighter] = []
	if is_instance_valid(f1):
		pool.append(f1)
	if is_instance_valid(f2):
		pool.append(f2)
	for side in teams:
		for tf in side:
			if is_instance_valid(tf) and not (tf in pool):
				pool.append(tf)
	for pf in pool:
		pf.active = false
		pf.vel = Vector2.ZERO
		pf.ib.clear()
		if pf.domain_on:
			pf.end_domain()


func _end_round(winner: Fighter, loser: Fighter, timeout: bool = false) -> void:
	if _lan_aborted or not is_inside_tree():
		return
	mode = M.ROUND_END
	_winner_was_transformed = (winner != null and (winner.domain_on or winner.transform_time > 0.0))
	if loser != null and is_instance_valid(loser):
		loser.domain_invuln = false
		loser.scripted_anim = ""
		if not timeout and loser.hp <= 0.0:
			loser.state = Fighter.S.KO
			loser._sync_rig()
	_freeze_all_fighters()
	wins[winner.pid - 1] += 1
	hud.set_wins(wins)
	if GameState.arcade_mode and winner.pid == 1:
		var all_full := true
		for pf: Fighter in teams[0]:
			if is_instance_valid(pf) and pf.hp < pf.data.max_hp - 0.5:
				all_full = false
		if all_full:
			_arcade_perfect_round = true
	var wins_needed: int = GameState.tournament_wins_needed if GameState.tournament_mode else 2
	var match_over: bool = (wins[winner.pid - 1] >= wins_needed) or (timeout and gauntlet != null)
	hud.banner("¡TIEMPO!" if timeout else "¡K.O.!", Color("ff4d4d"), "", 1.4)
	await get_tree().create_timer(1.6).timeout
	if _lan_aborted or not is_inside_tree():
		return
	if match_over:
		if loser.state == Fighter.S.KO and not timeout:
			_begin_finish(winner, loser)
		else:
			_match_over(winner)
	else:
		round_no += 1
		_start_round()


# ---------------------------------------------------------------- Fatality

func _begin_finish(winner: Fighter, loser: Fighter) -> void:
	mode = M.FINISH
	_clear_domain_overlay()
	_set_stage_props_visible(false)
	if touch_controls != null:
		touch_controls.set_interact_available(false)
	finish_winner = winner
	finish_loser = loser
	finish_left = FINISH_WINDOW
	if _winner_was_transformed and winner != null and winner._domain_frames != null:
		winner.transform_time = maxf(winner.transform_time, 10.0)
		if winner.rig != null and winner.rig.sprite_frames != winner._domain_frames:
			winner.rig.sprite_frames = winner._domain_frames
			if winner.rig.sprite_frames.has_animation("idle"):
				winner.rig.play("idle")
	loser.state = Fighter.S.FINISH_STUN
	loser.position.y = GROUND_Y
	loser.vel = Vector2.ZERO
	loser.rotation = 0.0
	loser.hp = 1.0
	winner.ib.clear()
	if touch_controls != null and not winner.is_cpu:
		touch_controls.set_finish_mode(true)
		touch_controls.set_combat_visible(true)
	var fin_hint := "Toca ¡FATALITY! o ↓ ↓ + Patada" if GameState.should_show_touch_controls() else "↓ ↓ + Golpe fuerte"
	hud.banner("¡REMÁTALO!", Color("ff2222"), fin_hint, 0.0)


func _on_touch_fatality_requested() -> void:
	if mode == M.FINISH and finish_winner != null and not finish_winner.is_cpu and finish_loser != null:
		_do_fatality(finish_winner, finish_loser)


func _finish_tick(delta: float) -> void:
	finish_left -= delta
	if finish_winner.is_cpu:
		var dx := finish_loser.position.x - finish_winner.position.x
		var dir := 1.0 if dx >= 0.0 else -1.0
		var elapsed := FINISH_WINDOW - finish_left
		var walk_h := dir if (absf(dx) > 195.0 and elapsed < 2.2) else 0.0
		finish_winner.vel.x = walk_h * finish_winner.data.walk_speed * 0.85
		finish_winner.state = Fighter.S.WALK if walk_h != 0.0 else Fighter.S.IDLE
		finish_winner.ib.update_ai(finish_winner.facing, walk_h, false, false)
		finish_winner._free_physics(delta)
		finish_winner._face_opp()
		finish_winner._sync_rig()
		if elapsed >= 0.75 and (absf(dx) <= 210.0 or elapsed >= 2.2):
			_do_fatality(finish_winner, finish_loser)
			return
		elif finish_left <= 0.0:
			hud.clear_banner()
			_match_over(finish_winner)
		return
	finish_winner.ib.update(finish_winner.facing)
	var h_in := finish_winner._in_axis_h()
	var d_in := finish_winner._in_down()
	finish_winner.vel.x = 0.0 if d_in else h_in * finish_winner.data.walk_speed * 0.9
	finish_winner.state = Fighter.S.CROUCH if d_in else (Fighter.S.WALK if absf(h_in) > 0.1 else Fighter.S.IDLE)
	finish_winner._free_physics(delta)
	finish_winner._face_opp()
	finish_winner._sync_rig()
	var done := finish_winner.ib.pressed_within("heavy", 14) and (
		finish_winner.ib.motion([2, 2, 6], 45)
		or finish_winner.ib.motion([2, 2], 45)
		or finish_winner.ib.motion([2, 6], 45))
	if done:
		_do_fatality(finish_winner, finish_loser)
	elif finish_left <= 0.0:
		hud.clear_banner()
		_match_over(finish_winner)


func _do_fatality(w: Fighter, l: Fighter) -> void:
	mode = M.OVER
	if touch_controls != null:
		touch_controls.set_finish_mode(false)
		touch_controls.set_domain_guard_mode(false)
	hud.clear_banner()
	var t := create_tween()
	t.tween_property(overlay, "color", Color(0, 0, 0, 0.7), 0.3)
	w.position.x = clampf(l.position.x - w.facing * 110.0, -STAGE_HALF, STAGE_HALF)
	w.state = Fighter.S.SCRIPTED
	w.scripted_anim = "espresso" if w.rig != null and w.rig.sprite_frames.has_animation("espresso") else "cast_code"
	await get_tree().create_timer(0.5).timeout
	var used_video := false
	if DisplayServer.get_name() != "headless" and not MatchIntroClass.find_fatality_video(w.data.sprite_dir, w.domain_on or w.transform_time > 0.0 or _winner_was_transformed).is_empty():
		used_video = true
		if w.data.id == "c6":
			w.pose_text = "¡ME TIEMBLAN LAS PIERNAS!"
			w.pose_timer = 0.75
			_on_spark(w.position + Vector2(0, -205), "¡ME TIEMBLAN LAS PIERNAS! 💔", Color("fb7185"))
			var base_wx := w.position.x
			for k in 8:
				w.position.x = base_wx + (-7.0 if k % 2 == 0 else 7.0)
				await get_tree().create_timer(0.04).timeout
			w.position.x = base_wx
		w.scripted_anim = "heavy"
		l.flash = 1.0
		l.vel.y = -280.0
		Sfx.play("hit_heavy")
		shake_amt = 14.0
		await get_tree().create_timer(0.25).timeout
		var fat_fx: Node = MatchIntroClass.new()
		add_child(fat_fx)
		await fat_fx.play_fatality_video(self, w, l, hud)
		l.visible = true
		if w.data.id == "c6":
			_on_spark(l.position + Vector2(0, -195), "*TIEMBLA*", Color("f59e0b"))
			var base_lx := l.position.x
			for k in 8:
				l.position.x = base_lx + (-6.0 if k % 2 == 0 else 6.0)
				await get_tree().create_timer(0.035).timeout
			l.position.x = base_lx
		l.state = Fighter.S.KO
		l.scripted_anim = "ko"
		l.vel = Vector2(-l.facing * 320.0, -560.0)
		if l.rig != null and l.rig.sprite_frames != null and l.rig.sprite_frames.has_animation("ko"):
			l.rig.play("ko")
		Sfx.play("ko")
		BinaryBurst.spawn(self, l.position + Vector2(0, -100), 90, w.data.accent)
		_explode(l)
		shake_amt = 26.0
		await get_tree().create_timer(0.75).timeout
	elif w.data.fatality_style == "fork_bomb":
		await _fork_bomb(w, l)
	elif w.data.fatality_style == "card_storm":
		await _card_storm(w, l)
	elif w.data.fatality_style == "duo_speech":
		await _duo_speech(w, l)
	elif w.data.fatality_style == "soccer_frenzy":
		await _soccer_frenzy(w, l)
	elif w.data.fatality_style == "moto_frenzy":
		await _moto_frenzy(w, l)
	elif w.data.fatality_style == "drunk_frenzy":
		await _drunk_frenzy(w, l)
	elif w.data.fatality_style == "profe_fail":
		await _profe_fail(w, l)
	elif w.data.fatality_style == "cat_barista":
		await _cat_barista(w, l)
	elif w.data.fatality_style == "disco_fever":
		await _disco_fever(w, l)
	elif w.data.fatality_style == "mugetsu_final":
		await _mugetsu_final(w, l)
	elif w.data.fatality_style == "titan_smash":
		await _titan_smash(w, l)
	elif w.data.fatality_style == "angel_judgment":
		await _angel_judgment(w, l)
	elif w.data.fatality_style == "summit_rush":
		await _summit_rush(w, l)
	else:
		var n := 7
		for i in n:
			w.scripted_anim = ["l1", "l2", "l3", "heavy"][i % 4]
			w.pose_text = w.data.fatality_name
			w.pose_timer = 0.4
			l.flash = 1.0
			l.vel.y = -250.0
			_on_spark(l.position + Vector2(0, -120), "¡%d!" % (i + 1), w.data.accent)
			shake_amt = 10.0 + i * 2.0
			await get_tree().create_timer(0.2).timeout
		l.state = Fighter.S.KO
		await get_tree().create_timer(0.35).timeout
		_explode(l)
	w.scripted_anim = ""
	if not used_video:
		l.visible = false
	shake_amt = 30.0
	hud.banner("FATALITY", Color("ff1111"), w.data.fatality_name, 0.0)
	t = create_tween()
	t.tween_property(overlay, "color", Color(0, 0, 0, 0.0), 0.8)
	await get_tree().create_timer(2.2).timeout
	_match_over(w, true)


## Fatality de Cristian ("¡Nos Vemos en Habilitación!"): cierra la plataforma a las 00:00 y llueven 0.0 sobre el rival.
func _profe_fail(w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "23:59 -> 00:00"
	w.pose_timer = 1.6
	if w.profe_aura != null:
		w.profe_aura.active = true
	hud.banner("ENTREGA CERRADA · 00:00", Color("fbbf24"), "Sin excusas... ¡nos vemos en habilitación!", 1.1)
	await get_tree().create_timer(0.8).timeout
	var grades := ["0.0", "REPROBADO", "BUILD FAILED", "SIN TESTS", "0.0"]
	for i in 6:
		w.scripted_anim = ["cast_sudo", "heavy"][i % 2]
		l.flash = 1.0
		l.vel.y = -240.0
		_on_spark(l.position + Vector2(randf_range(-40, 40), -130), grades[i % grades.size()], Color("ef4444") if i % 2 == 0 else Color("fbbf24"))
		BinaryBurst.spawn(self, l.position + Vector2(0, -100), 12, Color("fbbf24"))
		Sfx.play("hit_heavy")
		shake_amt = 14.0 + float(i) * 2.0
		await get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	_explode(l)
	if w.profe_aura != null:
		w.profe_aura.active = false
	await get_tree().create_timer(0.45).timeout



## Fatality de Carito ("Nueve Vidas en Taza"): 9 michis arañan en ráfaga y remata con arte latte gigante.
func _cat_barista(w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡NUEVE VIDAS!"
	w.pose_timer = 1.4
	if w.carito_aura != null:
		w.carito_aura.neko_mode = true
		w.carito_aura.active = true
	hud.banner("NUEVE VIDAS EN TAZA", Color("ff8fab"), "¡Hoy la cuenta se paga con arañazos!", 1.0)
	await get_tree().create_timer(0.6).timeout
	var claws := ["¡MIAU!", "¡ZAS!", "¡GARRA!", "¡LATTE!", "¡9 VIDAS!"]
	for i in 6:
		w.scripted_anim = ["l1", "l2", "l3", "cast_sudo"][i % 4]
		l.flash = 1.0
		l.vel.y = -240.0
		_on_spark(l.position + Vector2(randf_range(-40, 40), -130), claws[i % claws.size()], Color("ff8fab") if i % 2 == 0 else Color("f3c68f"))
		BinaryBurst.spawn(self, l.position + Vector2(0, -100), 14, Color("ff8fab"))
		Sfx.play("hit_heavy")
		shake_amt = 14.0 + float(i) * 2.0
		await get_tree().create_timer(0.2).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	_explode(l)
	if w.carito_aura != null:
		w.carito_aura.active = false
	await get_tree().create_timer(0.45).timeout


## Fatality de Ronald ("Último Baile Mortal"): luces 80s, pasos disco y explosión de bola de espejos.
func _disco_fever(w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡FIEBRE 80s!"
	w.pose_timer = 1.4
	if w.ronald_aura != null:
		w.ronald_aura.active = true
	hud.banner("ÚLTIMO BAILE MORTAL", Color("22d3ee"), "¡Nadie sobrevive al ritmo de los 80!", 1.0)
	await get_tree().create_timer(0.6).timeout
	var steps := ["¡MOONWALK!", "¡SPIN!", "¡GROOVE!", "¡LÁSER!", "¡DISCO!"]
	for i in 6:
		w.scripted_anim = ["l1", "l2", "l3", "cast_sudo"][i % 4]
		l.flash = 1.0
		l.vel.y = -240.0
		_on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("22d3ee") if i % 2 == 0 else Color("f472b6"))
		BinaryBurst.spawn(self, l.position + Vector2(0, -100), 14, Color("22d3ee"))
		Sfx.play("hit_heavy")
		shake_amt = 14.0 + float(i) * 2.0
		await get_tree().create_timer(0.2).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	_explode(l)
	if w.ronald_aura != null:
		w.ronald_aura.active = false
	await get_tree().create_timer(0.45).timeout


func _mugetsu_final(w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "MUGETSU..."
	w.pose_timer = 1.4
	if w.fabian_aura != null:
		w.fabian_aura.mugetsu_mode = true
		w.fabian_aura.active = true
	create_tween().tween_property(overlay, "color", Color(0.02, 0.02, 0.04, 0.85), 0.35)
	hud.banner("CERO ABSOLUTO: MUGETSU", Color("2dd4bf"), "¡Variables en cero... tajo final del vacío!", 1.0)
	await get_tree().create_timer(0.6).timeout
	var steps := ["¡VARIABLE CERO!", "¡GRAFO!", "¡DOMINIO!", "¡GETSUGA!", "¡MUGETSU!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "heavy", "cast_sudo"][i % 4]
		l.flash = 1.0
		l.vel.y = -240.0
		_on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("e63946") if i >= 3 else Color("2dd4bf"))
		BinaryBurst.spawn(self, l.position + Vector2(0, -100), 16, Color("e63946") if i >= 3 else Color("2dd4bf"))
		Sfx.play("hit_heavy")
		shake_amt = 15.0 + float(i) * 2.5
		await get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	_explode(l)
	if w.fabian_aura != null:
		w.fabian_aura.active = false
	await get_tree().create_timer(0.45).timeout


func _titan_smash(w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡PR MÁXIMO!"
	w.pose_timer = 1.4
	if w.santiago_aura != null:
		w.santiago_aura.titan_mode = true
		w.santiago_aura.active = true
	create_tween().tween_property(overlay, "color", Color(0.08, 0.02, 0.01, 0.85), 0.35)
	hud.banner("IMPACTO SÍSMICO: PR MÁXIMO", Color("fb923c"), "¡Camisa rasgada y golpe titánico al fallo!", 1.0)
	await get_tree().create_timer(0.6).timeout
	var steps := ["¡CALENTAMIENTO!", "¡DROP SET!", "¡SIN CAMISA!", "¡FURIA TOJI!", "¡PR MÁXIMO!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "heavy", "l3"][i % 4]
		l.flash = 1.0
		l.vel.y = -250.0
		_on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("ea580c") if i >= 3 else Color("fb923c"))
		BinaryBurst.spawn(self, l.position + Vector2(0, -100), 16, Color("fb923c"))
		Sfx.play("hit_heavy")
		shake_amt = 16.0 + float(i) * 2.5
		await get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	_explode(l)
	if w.santiago_aura != null:
		w.santiago_aura.active = false
	await get_tree().create_timer(0.45).timeout


func _angel_judgment(w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡AMÉN!"
	w.pose_timer = 1.4
	if w.borrego_aura != null:
		w.borrego_aura.angel_mode = true
		w.borrego_aura.active = true
	create_tween().tween_property(overlay, "color", Color(0.08, 0.06, 0.02, 0.80), 0.35)
	hud.banner("JUICIO DEL DESCANSO", Color("facc15"), "¡Plumas de luz y descanso eterno sin esfuerzo!", 1.0)
	await get_tree().create_timer(0.6).timeout
	var steps := ["¡BOSTEZO!", "¡PLUMA BLANCA!", "¡HALO JUSTO!", "¡SERAFÍN!", "¡AMÉN!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "cast_sudo", "heavy"][i % 4]
		l.flash = 1.0
		l.vel.y = -245.0
		_on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("facc15") if i >= 3 else Color("38bdf8"))
		BinaryBurst.spawn(self, l.position + Vector2(0, -100), 16, Color("facc15") if i >= 3 else Color("38bdf8"))
		Sfx.play("hit_heavy")
		shake_amt = 14.0 + float(i) * 2.4
		await get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	_explode(l)
	if w.borrego_aura != null:
		w.borrego_aura.active = false
	await get_tree().create_timer(0.45).timeout


func _summit_rush(w: Fighter, l: Fighter) -> void:
	w.scripted_anim = "espresso"
	w.pose_text = "¡SIN CARETAS!"
	w.pose_timer = 1.4
	if w.wilson_aura != null:
		w.wilson_aura.summit_mode = true
		w.wilson_aura.active = true
	create_tween().tween_property(overlay, "color", Color(0.01, 0.08, 0.05, 0.80), 0.35)
	hud.banner("AVALANCHA SIN FILTROS", Color("10b981"), "¡Ritmo de cumbre a toda velocidad y sin excusas!", 1.0)
	await get_tree().create_timer(0.6).timeout
	var steps := ["¡SIN EXCUSAS!", "¡PASO FIRME!", "¡FUERA CARETAS!", "¡VIENTO ANDINO!", "¡CIMA!"]
	for i in 5:
		w.scripted_anim = ["l1", "l2", "l3", "heavy"][i % 4]
		l.flash = 1.0
		l.vel.y = -245.0
		_on_spark(l.position + Vector2(randf_range(-40, 40), -130), steps[i % steps.size()], Color("fbbf24") if i >= 3 else Color("10b981"))
		BinaryBurst.spawn(self, l.position + Vector2(0, -100), 16, Color("fbbf24") if i >= 3 else Color("10b981"))
		Sfx.play("hit_heavy")
		shake_amt = 14.0 + float(i) * 2.4
		await get_tree().create_timer(0.22).timeout
	l.state = Fighter.S.KO
	Sfx.play("ko")
	_explode(l)
	if w.wilson_aura != null:
		w.wilson_aura.active = false
	await get_tree().create_timer(0.45).timeout

## Fatality de Abner: una horda de monstruos-comando verdes devora al rival y lo deshace en 0 y 1.
func _fork_bomb(w: Fighter, l: Fighter) -> void:
	var green := Color(0.2, 1.0, 0.45)
	w.scripted_anim = "cast_sudo"
	w.pose_text = "$ :(){ :|:& };:"
	w.pose_timer = 2.5
	create_tween().tween_property(overlay, "color", Color(0, 0.12, 0.03, 0.75), 0.4)
	shake_amt = 12.0
	await get_tree().create_timer(0.8).timeout
	var target := l.position + Vector2(0, -20)
	var count := 48
	for i in count:
		var m := CmdMonster.new()
		var side := -1.0 if i % 2 == 0 else 1.0
		m.position = Vector2(cam.position.x + side * randf_range(700.0, 900.0), GROUND_Y + randf_range(-10.0, 25.0))
		add_child(m)
		var tw := create_tween()
		tw.tween_interval(i * 0.035)
		tw.tween_property(m, "position", target + Vector2(randf_range(-30, 30), randf_range(-60, 40)),
			randf_range(0.6, 1.1)).set_trans(Tween.TRANS_QUAD)
		tw.tween_callback(func() -> void:
			BinaryBurst.spawn(self, m.position + Vector2(0, -40), 5, green)
			l.flash = 1.0
			shake_amt = maxf(shake_amt, 10.0)
			m.queue_free())
	await get_tree().create_timer(count * 0.035 + 1.1).timeout
	l.state = Fighter.S.KO
	await get_tree().create_timer(0.45).timeout

	BinaryBurst.spawn(self, l.position + Vector2(0, -100), 140, green)
	shake_amt = 25.0
	await get_tree().create_timer(0.3).timeout


## Fatality de Juls ("52 Pick-Up"): ráfaga de naipes giratorios y remate final de 10♠ + 6♥ = 16.
func _card_storm(w: Fighter, l: Fighter) -> void:
	var crimson := Color("e63946")
	var gold := Color("ffbe0b")
	create_tween().tween_property(overlay, "color", Color(0.14, 0.01, 0.04, 0.78), 0.35)
	var anims := ["cast_code", "l1", "l3", "heavy", "cast_code", "cast_sudo"]
	var callouts := ["¡BARAJAR!", "¡EL FLOP!", "¡EL TURN!", "¡EL RIVER!", "¡ALL-IN!", "¡10♠ + 6♥ = 16!"]
	for i in anims.size():
		w.scripted_anim = anims[i]
		w.pose_text = callouts[i]
		w.pose_timer = 0.45
		l.flash = 1.0
		l.vel.y = -240.0 if i < anims.size() - 1 else -420.0
		CardBurst.spawn(self, l.position + Vector2(0, -110), 10, false)
		_on_spark(l.position + Vector2(0, -130), callouts[i], gold if i == anims.size() - 1 else crimson)
		shake_amt = 12.0 + float(i) * 2.5
		await get_tree().create_timer(0.28).timeout
	l.state = Fighter.S.KO
	await get_tree().create_timer(0.45).timeout

	CardBurst.spawn(self, l.position + Vector2(0, -100), 52, false)
	_explode(l)
	shake_amt = 28.0
	await get_tree().create_timer(0.25).timeout


## Fatality de Miguel ("Discurso Final"): elocuencia imparable + remate en dúo con Amor.
func _duo_speech(w: Fighter, l: Fighter) -> void:
	var gold := Color("ffd166")
	var blue := Color("2563eb")
	create_tween().tween_property(overlay, "color", Color(0.03, 0.07, 0.22, 0.78), 0.35)
	var phrases := ["¡ESCÚCHAME!", "PUNTO 1...", "SIN EXCUSAS", "¡AMOR, MÍRALO!", "¡CASO CERRADO!"]
	for i in phrases.size():
		w.pose_text = phrases[i]
		w.pose_timer = 0.45
		l.flash = 1.0
		l.vel.y = -240.0 if i < phrases.size() - 1 else -440.0
		if i == 3 or i == 4:
			AmorStriker.spawn(self, Vector2(l.position.x + w.facing * 70.0, GROUND_Y), -w.facing, "finisher", w.domain_on or w.transform_time > 0.0)
		_on_spark(l.position + Vector2(0, -135), phrases[i], gold if i >= 3 else blue)
		Sfx.play("hit_heavy")
		shake_amt = 12.0 + float(i) * 2.5
		await get_tree().create_timer(0.32).timeout
	l.state = Fighter.S.KO
	await get_tree().create_timer(0.45).timeout

	_explode(l)
	shake_amt = 28.0
	await get_tree().create_timer(0.25).timeout


## Fatality de Negro ("¡Tiro Libre al Arco!"): pausa incómoda -> se pone morado -> lluvia de balonazos y golazo final.
func _soccer_frenzy(w: Fighter, l: Fighter) -> void:
	var purple := Color("9333ea")
	var neon := Color("e879f9")
	create_tween().tween_property(overlay, "color", Color(0.14, 0.02, 0.25, 0.80), 0.35)
	# Pausa dramática silenciosa antes de estallar de estrés
	w.scripted_anim = "espresso"
	w.pose_text = "..."
	w.pose_timer = 0.60
	await get_tree().create_timer(0.55).timeout
	w.rage_time = 3.0
	if w.stress_aura != null:
		w.stress_aura.active = true
	w.pose_text = "¡YA ME ESTRESÉ!"
	w.pose_timer = 0.8
	_on_spark(w.position + Vector2(0, -210), "¡YA ME ESTRESÉ!", neon)
	shake_amt = 16.0
	await get_tree().create_timer(0.35).timeout
	var anims := ["cast_code", "l3", "cast_code", "heavy"]
	var shouts := ["¡FALTA!", "¡BALONAZO!", "¡AL ÁNGULO!", "¡GOOOOLAZO!"]
	var ball_atk: AttackData = w.data.moves.get("sa")
	for i in anims.size():
		w.scripted_anim = anims[i]
		w.pose_text = shouts[i]
		w.pose_timer = 0.45
		if ball_atk != null:
			var pb := Projectile.new()
			pb.setup(w, ball_atk, w.facing, 0.0)
			pb.position = w.position + Vector2(w.facing * 55.0, -108.0)
			add_child(pb)
		l.flash = 1.0
		l.vel.y = -220.0 if i < anims.size() - 1 else -480.0
		_on_spark(l.position + Vector2(0, -135), shouts[i], neon if i == anims.size() - 1 else purple)
		Sfx.play("hit_heavy")
		shake_amt = 14.0 + float(i) * 3.5
		await get_tree().create_timer(0.30).timeout
	l.state = Fighter.S.KO
	await get_tree().create_timer(0.45).timeout

	BinaryBurst.spawn(self, l.position + Vector2(0, -100), 110, neon)
	_explode(l)
	shake_amt = 32.0
	await get_tree().create_timer(0.25).timeout


## Fatality de David ("¡A Todo Pique!"): aparece la chica ("¿Tienes moto?"), David estalla en furia y arrolla al rival con motos en pique.
func _moto_frenzy(w: Fighter, l: Fighter) -> void:
	var gold := Color("ffd166")
	var fire := Color("ff5500")
	create_tween().tween_property(overlay, "color", Color(0.20, 0.03, 0.01, 0.80), 0.35)
	if w.fury_aura != null:
		w.fury_aura.active = true
	MotoGirlStrikerClass.spawn(self, Vector2(w.position.x + w.facing * 45.0, GROUND_Y), w.facing)
	w.pose_text = "¡SÍ TENGO MOTO!"
	w.pose_timer = 0.7
	_on_spark(w.position + Vector2(0, -210), "¿TIENES MOTO?", gold)
	Sfx.play("powerup")
	shake_amt = 14.0
	await get_tree().create_timer(0.55).timeout
	var anims := ["cast_code", "l3", "cast_code", "heavy"]
	var shouts := ["¡ALL IN!", "¡DOBLE PIQUE!", "¡SIN FRENOS!", "¡A TODO PIQUE!"]
	var moto_atk: AttackData = w.data.moves.get("sb")
	for i in anims.size():
		w.scripted_anim = anims[i]
		w.pose_text = shouts[i]
		w.pose_timer = 0.45
		if moto_atk != null:
			var pm := Projectile.new()
			pm.setup(w, moto_atk, w.facing, 0.0, "moto_wheelie")
			pm.position = Vector2(w.position.x + w.facing * 60.0, GROUND_Y - 76.0)
			add_child(pm)
			var tw_m := create_tween()
			tw_m.tween_property(pm, "position:x", l.position.x + w.facing * 240.0, 0.28)
			tw_m.tween_callback(pm.queue_free)
		l.flash = 1.0
		l.vel.y = -240.0 if i < anims.size() - 1 else -500.0
		CardBurst.spawn(self, l.position + Vector2(0, -110), 14, false, true)
		BinaryBurst.spawn(self, l.position + Vector2(0, -100), 18, fire)
		_on_spark(l.position + Vector2(0, -135), shouts[i], gold if i == anims.size() - 1 else fire)
		Sfx.play("hit_heavy")
		shake_amt = 14.0 + float(i) * 4.0
		await get_tree().create_timer(0.30).timeout
	l.state = Fighter.S.KO
	await get_tree().create_timer(0.45).timeout

	CardBurst.spawn(self, l.position + Vector2(0, -100), 40, false, true)
	BinaryBurst.spawn(self, l.position + Vector2(0, -100), 90, fire)
	_explode(l)
	shake_amt = 32.0
	await get_tree().create_timer(0.25).timeout


## Fatality de Cetina ("¡Me Tiemblan Las Piernas!"): tiembla nervioso, estalla en rabia y remata a botellazos.
func _drunk_frenzy(w: Fighter, l: Fighter) -> void:
	var amber := Color("f59e0b")
	var pink := Color("fb7185")
	create_tween().tween_property(overlay, "color", Color(0.14, 0.03, 0.22, 0.80), 0.35)
	w.scripted_anim = "espresso"
	w.pose_text = "¡ME TIEMBLAN LAS PIERNAS!"
	w.pose_timer = 0.75
	_on_spark(w.position + Vector2(0, -210), "¡ME TIEMBLAN LAS PIERNAS! 💔", pink)
	var base_wx := w.position.x
	for k in 10:
		w.position.x = base_wx + (-7.0 if k % 2 == 0 else 7.0)
		await get_tree().create_timer(0.045).timeout
	w.position.x = base_wx
	if w.drunk_aura != null:
		w.drunk_aura.active = true
	var anims := ["cast_code", "l1", "l3", "heavy"]
	var shouts := ["¡SALUD!", "¡BOTELLAZO!", "¡NO ME AMAN!", "¡PA' LA CASA!"]
	var bot_atk: AttackData = w.data.moves.get("sa")
	for i in anims.size():
		w.scripted_anim = anims[i]
		w.pose_text = shouts[i]
		w.pose_timer = 0.45
		if bot_atk != null:
			var pb := Projectile.new()
			pb.setup(w, bot_atk, w.facing, 0.0)
			pb.position = w.position + Vector2(w.facing * 55.0, -110.0)
			add_child(pb)
			var tw_b := create_tween()
			tw_b.tween_property(pb, "position:x", l.position.x + w.facing * 60.0, 0.24)
			tw_b.tween_callback(pb.queue_free)
		l.flash = 1.0
		l.vel.y = -220.0 if i < anims.size() - 1 else -480.0
		_on_spark(l.position + Vector2(0, -135), shouts[i], amber if i == anims.size() - 1 else pink)
		Sfx.play("hit_heavy")
		shake_amt = 13.0 + float(i) * 3.5
		await get_tree().create_timer(0.28).timeout
	l.state = Fighter.S.KO
	await get_tree().create_timer(0.42).timeout
	BinaryBurst.spawn(self, l.position + Vector2(0, -100), 100, amber)
	_explode(l)
	shake_amt = 30.0
	await get_tree().create_timer(0.25).timeout


func _explode(l: Fighter) -> void:
	var p := CPUParticles2D.new()
	p.position = l.position + Vector2(0, -100)
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 80
	p.lifetime = 1.4
	p.spread = 180.0
	p.initial_velocity_min = 250.0
	p.initial_velocity_max = 750.0
	p.gravity = Vector2(0, 1400)
	p.scale_amount_min = 6.0
	p.scale_amount_max = 16.0
	p.color = l.data.color
	p.z_index = 20
	add_child(p)


func _match_over(winner: Fighter, fatality: bool = false) -> void:
	if _lan_aborted:
		return
	mode = M.OVER
	_freeze_all_fighters()
	if is_instance_valid(winner):
		winner.state = Fighter.S.WIN
		winner._sync_rig()
	for pf in [f1, f2]:
		if is_instance_valid(pf) and pf != winner and pf.hp <= 0.0:
			pf.state = Fighter.S.KO
			pf._sync_rig()
	if not fatality:
		hud.banner("¡%s GANA!" % winner.data.display_name.to_upper(), winner.data.accent, "", 0.0)
	if GameState.story_mode:
		if winner.pid == 1:
			GameState.complete_story_chapter(GameState.story_route_id, GameState.story_chapter_idx)
			var route: StoryRouteData = StoryRoutes.get_route(GameState.story_route_id)
			var is_last_ch: bool = (route != null and GameState.story_chapter_idx + 1 >= route.get_chapter_count())
			var go_ending := func() -> void:
				GameState.story_cutscene_phase = "ending"
				SceneTransition.change_scene("res://scenes/story_cutscene.tscn")
			if is_last_ch:
				hud.show_menu({
					"Ver final": go_ending,
					"Selector de historia": func() -> void:
						GameState.story_mode = false
						SceneTransition.change_scene("res://scenes/story_hub.tscn"),
				})
				if DisplayServer.get_name() != "headless":
					get_tree().create_timer(2.2).timeout.connect(func() -> void:
						if is_inside_tree() and mode == M.OVER and GameState.story_mode and GameState.story_cutscene_phase != "ending":
							go_ending.call())
			else:
				hud.show_menu({
					"Siguiente nivel": func() -> void:
						if GameState.start_story_chapter(GameState.story_route_id, GameState.story_chapter_idx + 1):
							SceneTransition.change_scene("res://scenes/story_cutscene.tscn")
						else:
							GameState.story_cutscene_phase = "ending"
							SceneTransition.change_scene("res://scenes/story_cutscene.tscn"),
					"Selector de historia": func() -> void:
						GameState.story_mode = false
						SceneTransition.change_scene("res://scenes/story_hub.tscn"),
				})
		else:
			hud.show_menu({
				"Reintentar capítulo": func() -> void: SceneTransition.reload_current_scene(),
				"Selector de historia": func() -> void:
					GameState.story_mode = false
					SceneTransition.change_scene("res://scenes/story_hub.tscn"),
			})
		return
	if GameState.arcade_mode:
		if winner.pid == 1:
			var hp_pct := clampf(f1.hp / maxf(1.0, f1.data.max_hp), 0.0, 1.0)
			var guard_broken_any := false
			for pf: Fighter in teams[0]:
				if is_instance_valid(pf) and pf.guard_breaks_caused > 0:
					guard_broken_any = true
			var pts := 2000 + (GameState.arcade_floor_idx + 1) * 350 + roundi(hp_pct * 800.0) + roundi(round_time * 12.0)
			if _arcade_perfect_round:
				pts += 1200
			if fatality:
				pts += 1500
			var is_final_floor := (GameState.arcade_floor_idx + 1 >= GameState.arcade_floors.size())
			GameState.record_arcade_floor_win(pts, _arcade_perfect_round, guard_broken_any)
			var next_lbl := "Ver final" if is_final_floor else "Siguiente nivel"
			hud.show_menu({
				next_lbl: func() -> void: SceneTransition.change_scene("res://scenes/arcade_tower.tscn"),
				"Menú principal": func() -> void:
					GameState.arcade_mode = false
					SceneTransition.change_scene("res://scenes/main_menu.tscn"),
			})
		else:
			if GameState.arcade_credits > 0:
				hud.show_menu({
					"Revancha": func() -> void:
						GameState.arcade_credits = maxi(0, GameState.arcade_credits - 1)
						GameState.arcade_used_continue = true
						SceneTransition.reload_current_scene(),
					"Menú principal": func() -> void:
						GameState.arcade_mode = false
						SceneTransition.change_scene("res://scenes/main_menu.tscn"),
				})
			else:
				hud.banner("SIN CRÉDITOS · GAME OVER", Color("ff4d4d"), "Puntaje final: %d" % GameState.arcade_score, 0.0)
				hud.show_menu({
					"Menú principal": func() -> void:
						GameState.arcade_mode = false
						SceneTransition.change_scene("res://scenes/main_menu.tscn"),
				})
		return
	if GameState.tournament_mode:
		var win_lbl := GameState.tournament_p1_label if winner.pid == 1 else GameState.tournament_p2_label
		if win_lbl.is_empty():
			win_lbl = winner.data.display_name
		if not fatality:
			hud.banner("¡%s GANA!" % win_lbl.to_upper(), winner.data.accent, winner.data.display_name.to_upper(), 0.0)
		GameState.record_tournament_match_winner(winner.pid)
		var is_t_done := bool(GameState.tournament_state.get("completed", false))
		var next_key := "Ver final" if is_t_done else "Siguiente nivel"
		var lan := get_node_or_null("/root/TournamentLan")
		var is_lan := lan != null and bool(lan.call("is_lan_active"))
		if is_lan:
			hud.show_menu({
				next_key: func() -> void: SceneTransition.change_scene("res://scenes/tournament_bracket.tscn"),
			})
		else:
			hud.show_menu({
				next_key: func() -> void: SceneTransition.change_scene("res://scenes/tournament_bracket.tscn"),
				"Menú principal": func() -> void:
					if is_t_done:
						GameState.reset_tournament()
					else:
						GameState.leave_tournament_keep_progress()
					SceneTransition.change_scene("res://scenes/main_menu.tscn"),
			})
		return
	hud.show_menu({
		"Revancha": func() -> void: SceneTransition.reload_current_scene(),
		"Menú principal": func() -> void: SceneTransition.change_scene("res://scenes/main_menu.tscn"),
	})


# ---------------------------------------------------------------- Expansión de Dominio

func _on_domain_requested(f: Fighter) -> void:
	if mode != M.FIGHT or _domain_busy or domain_stage.visible:
		return
	if f == null or (f != f1 and f != f2) or f.opp == null:
		return
	if f.hp <= 0.0 or f.opp.hp <= 0.0:
		return
	if f.meter < 100.0 or f.domain_on or f.opp.domain_on:
		return
	if not f.grounded() or f.state in [Fighter.S.HITSTUN, Fighter.S.BLOCKSTUN, Fighter.S.KO, Fighter.S.ATTACK, Fighter.S.JUMP]:
		return
	_run_domain(f)


func _is_domain_aborted(f: Fighter) -> bool:
	return mode != M.DOMAIN or f == null or not is_instance_valid(f) or f.hp <= 0.0 or f.state == Fighter.S.KO


func _run_domain(f: Fighter) -> void:
	_domain_busy = true
	_clear_domain_overlay()
	var skip_combo_reason := ""
	if is_instance_valid(f.opp):
		var dx := f.opp.position.x - f.position.x
		var facing_away := absf(dx) > 12.0 and (f.facing != (1 if dx >= 0.0 else -1))
		var tp_evaded := f.opp.ghost or ((not f.opp.is_cpu) and f.opp.tp_evade_win > 0.0)
		var pre_blocked := (not f.opp.is_cpu) and f.opp.is_blocking() and f.opp._parry_window > 0.0
		if facing_away:
			skip_combo_reason = "¡DOMINIO SIN AGARRE!"
		elif tp_evaded:
			skip_combo_reason = "¡ESQUIVE TELETRANSPORTE!"
		elif pre_blocked:
			skip_combo_reason = "¡BLOQUEO JUSTO A TIEMPO!"
	mode = M.DOMAIN
	_set_stage_props_visible(false)
	if touch_controls != null:
		touch_controls.set_interact_available(false)
		touch_controls.set_combat_visible(false)
	get_tree().call_group("projectiles", "queue_free")
	f.domain_invuln = true
	f.state = Fighter.S.SCRIPTED
	f.vel = Vector2.ZERO
	if is_instance_valid(f.opp):
		f.opp.vel = Vector2.ZERO
	f1.active = false
	f2.active = false
	f1._ai_block = false
	f2._ai_block = false
	f1._ai_h = 0.0
	f2._ai_h = 0.0
	f1.ib.clear()
	f2.ib.clear()
	f.meter = 0.0
	var d: Dictionary = f.data.domain
	if f.data.id == "c5":
		f.scripted_anim = "espresso"
		f.pose_text = "..."
		f.pose_timer = 0.6
		hud.banner("...", Color("e879f9"), "Espere un momento...", 0.5)
		await get_tree().create_timer(0.58).timeout
		f.rage_time = float(d.get("duration", 11.5))
		if f.stress_aura != null:
			f.stress_aura.demon_mode = true
			f.stress_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.eloquence_aura != null and f.data.id == "c4":
			f.eloquence_aura.domain_mode = true
			f.eloquence_aura.active = true
		if f.drunk_aura != null and f.data.id == "c6":
			f.drunk_aura.domain_mode = true
			f.drunk_aura.active = true
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	elif f.data.id == "c2":
		f.pose_text = "¡BANKAI!"
		f.pose_timer = 0.75
		hud.banner("¡BANKAI: TENSA ZANGETSU DEL 16!", Color("e63946"), "10 + 6 = 16... ¡sin escapatoria!", 0.7)
		if f.card_aura != null:
			f.card_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.eloquence_aura != null and f.data.id == "c4":
			f.eloquence_aura.domain_mode = true
			f.eloquence_aura.active = true
		if f.drunk_aura != null and f.data.id == "c6":
			f.drunk_aura.domain_mode = true
			f.drunk_aura.active = true
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	elif f.data.id == "c3":
		f.rage_time = float(d.get("duration", 11.5))
		if f.fury_aura != null:
			f.fury_aura.domain_mode = true
			f.fury_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.eloquence_aura != null and f.data.id == "c4":
			f.eloquence_aura.domain_mode = true
			f.eloquence_aura.active = true
		if f.drunk_aura != null and f.data.id == "c6":
			f.drunk_aura.domain_mode = true
			f.drunk_aura.active = true
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	elif f.data.id == "c1":
		f.scripted_anim = "espresso"
		f.pose_text = "¡ERROR 404!"
		f.pose_timer = 0.75
		hud.banner("¡ERROR 404: MODO INCÓGNITO!", Color("00f0ff"), "Acceso root concedido...", 0.7)
		await get_tree().create_timer(0.55).timeout
		if f.saiyan_aura != null:
			f.saiyan_aura.domain_mode = true
			f.saiyan_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.eloquence_aura != null and f.data.id == "c4":
			f.eloquence_aura.domain_mode = true
			f.eloquence_aura.active = true
		if f.drunk_aura != null and f.data.id == "c6":
			f.drunk_aura.domain_mode = true
			f.drunk_aura.active = true
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	elif f.data.id == "c6":
		f.scripted_anim = "espresso"
		f.pose_text = "¿Por qué no me quieren?!"
		f.pose_timer = 0.75
		hud.banner("¿POR QUÉ NO ME QUIEREN?!", Color("f59e0b"), "*Mira el celular y se toma el trago*", 0.7)
		await get_tree().create_timer(0.65).timeout
		if f.drunk_aura != null:
			f.drunk_aura.active = true
	elif f.data.id == "c7":
		f.scripted_anim = "espresso"
		f.pose_text = "¡MODO EXIGENTE!"
		f.pose_timer = 0.75
		hud.banner("¡MODO EXIGENTE!", Color("fbbf24"), "Abran el editor... hoy sustentan", 0.7)
		await get_tree().create_timer(0.65).timeout
		if f.profe_aura != null:
			f.profe_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.eloquence_aura != null and f.data.id == "c4":
			f.eloquence_aura.domain_mode = true
			f.eloquence_aura.active = true
		if f.drunk_aura != null and f.data.id == "c6":
			f.drunk_aura.domain_mode = true
			f.drunk_aura.active = true
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	elif f.data.id == "c8":
		f.scripted_anim = "espresso"
		f.pose_text = "¡REINA NEKO-BARISTA!"
		f.pose_timer = 0.75
		hud.banner("¡SANTUARIO NEKO-BARISTA!", Color("ff8fab"), "Espresso doble y nueve vidas...", 0.7)
		await get_tree().create_timer(0.65).timeout
		if f.carito_aura != null:
			f.carito_aura.neko_mode = true
			f.carito_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.eloquence_aura != null and f.data.id == "c4":
			f.eloquence_aura.domain_mode = true
			f.eloquence_aura.active = true
		if f.drunk_aura != null and f.data.id == "c6":
			f.drunk_aura.domain_mode = true
			f.drunk_aura.active = true
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	elif f.data.id == "c9":
		f.scripted_anim = "espresso"
		f.pose_text = "¡FIEBRE DISCO 80s!"
		f.pose_timer = 0.75
		hud.banner("¡FIEBRE DISCO 80s!", Color("22d3ee"), "¡Sube el volumen y baila hasta el KO!", 0.7)
		await get_tree().create_timer(0.65).timeout
		if f.ronald_aura != null:
			f.ronald_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.eloquence_aura != null and f.data.id == "c4":
			f.eloquence_aura.domain_mode = true
			f.eloquence_aura.active = true
		if f.drunk_aura != null and f.data.id == "c6":
			f.drunk_aura.domain_mode = true
			f.drunk_aura.active = true
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	elif f.data.id == "c10":
		f.scripted_anim = "espresso"
		f.pose_text = "¡ARQUITECTURA MUGETSU!"
		f.pose_timer = 0.75
		hud.banner("ARQUITECTURA FINAL: MUGETSU", Color("2dd4bf"), "¡Variables en orden y tajo del vacío!", 0.7)
		await get_tree().create_timer(0.65).timeout
		if f.fabian_aura != null:
			f.fabian_aura.mugetsu_mode = true
			f.fabian_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	elif f.data.id == "c11":
		f.scripted_anim = "espresso"
		f.pose_text = "¡TEMPLO DEL HIERRO!"
		f.pose_timer = 0.75
		hud.banner("TEMPLO DEL HIERRO", Color("fb923c"), "¡Camisa rasgada · Titán Desatado!", 0.7)
		await get_tree().create_timer(0.65).timeout
		if f.santiago_aura != null:
			f.santiago_aura.titan_mode = true
			f.santiago_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	elif f.data.id == "c12":
		f.scripted_anim = "espresso"
		f.pose_text = "¡DESPERTAR SERAFÍN!"
		f.pose_timer = 0.75
		hud.banner("SANTUARIO DEL SÉPTIMO DESCANSO", Color("facc15"), "¡Alas serafín y luz sin esfuerzo!", 0.7)
		await get_tree().create_timer(0.65).timeout
		if f.borrego_aura != null:
			f.borrego_aura.angel_mode = true
			f.borrego_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	elif f.data.id == "c13":
		f.scripted_anim = "espresso"
		f.pose_text = "¡CUMBRE SIN CARETAS!"
		f.pose_timer = 0.75
		hud.banner("CUMBRE SIN CARETAS", Color("10b981"), "¡Cima andina, cero hipocresía y viento dorado!", 0.7)
		await get_tree().create_timer(0.65).timeout
		if f.wilson_aura != null:
			f.wilson_aura.summit_mode = true
			f.wilson_aura.active = true
		f.transform_time = maxf(f.transform_time, 12.0)
		if f.rig != null and f._domain_frames != null:
			f.rig.sprite_frames = f._domain_frames
			if f.rig.sprite_frames.has_animation("idle"):
				f.rig.play("idle")
		f._sync_rig()
	if _is_domain_aborted(f):
		if is_instance_valid(f):
			f.domain_invuln = false
			f.scripted_anim = ""
		_domain_busy = false
		return
	f.transform_time = maxf(f.transform_time, 12.0)
	if f.eloquence_aura != null and f.data.id == "c4":
		f.eloquence_aura.domain_mode = true
		f.eloquence_aura.active = true
	if f.drunk_aura != null and f.data.id == "c6":
		f.drunk_aura.domain_mode = true
		f.drunk_aura.active = true
	if f.rig != null and f._domain_frames != null:
		f.rig.sprite_frames = f._domain_frames
		if f.rig.sprite_frames.has_animation("idle"):
			f.rig.play("idle")
	f._sync_rig()
	if DisplayServer.get_name() != "headless" and not MatchIntroClass.find_domain_video(f.data.sprite_dir).is_empty():
		var dom_fx: Node = MatchIntroClass.new()
		add_child(dom_fx)
		await dom_fx.play_domain_video(self, f, hud)
	if _is_domain_aborted(f):
		if is_instance_valid(f):
			f.domain_invuln = false
			f.scripted_anim = ""
		_domain_busy = false
		return
	# Reconstruir el escenario de dominio con la paleta del personaje
	for c in domain_stage.get_children():
		c.queue_free()
	domain_stage.setup(d.palette)
	Sfx.play("domain_activate")
	hud.banner("EXPANSIÓN DE DOMINIO", f.data.accent, "", 0.0)
	if _domain_fade_tween != null and _domain_fade_tween.is_valid():
		_domain_fade_tween.kill()
	var t := create_tween()
	_domain_fade_tween = t
	t.tween_property(overlay, "color", Color(1, 1, 1, 0.92), 0.15)
	t.tween_callback(func() -> void:
		stage.visible = false
		domain_stage.visible = true
		if gauntlet != null:
			gauntlet.set_council_visible(false))
	t.tween_property(overlay, "color", Color(0, 0, 0, 0.0), 0.4)
	t.tween_callback(func() -> void:
		if _domain_fade_tween == t:
			_domain_fade_tween = null)
	shake_amt = 18.0
	await get_tree().create_timer(1.2).timeout
	hud.banner(d.name.to_upper(), f.data.accent, d.tagline, 1.2)
	await get_tree().create_timer(1.4).timeout
	if _is_domain_aborted(f):
		if is_instance_valid(f):
			f.domain_invuln = false
			f.scripted_anim = ""
		_domain_busy = false
		return
	f.scripted_anim = ""
	var orig_opp: Fighter = f.opp
	if skip_combo_reason.is_empty():
		if touch_controls != null and is_instance_valid(f.opp) and not f.opp.is_cpu:
			touch_controls.set_domain_guard_mode(true)
		await f.run_domain_combo()
		if touch_controls != null:
			touch_controls.set_domain_guard_mode(false)
	else:
		if is_instance_valid(f.opp):
			_on_spark(f.opp.position + Vector2(0, -185), skip_combo_reason, Color("70f3ff"))
		Sfx.play("block")
		await get_tree().create_timer(0.45).timeout
	if f.opp.hp <= 0.0 and f.opp.state != Fighter.S.KO:
		f.opp.state = Fighter.S.KO
		f.opp.knocked_out.emit(f.opp)
	while _ko_swap_pending or (gauntlet != null and gauntlet._swapping):
		await get_tree().process_frame
	if mode != M.DOMAIN or f.opp.state == Fighter.S.KO or _is_domain_aborted(f):
		if is_instance_valid(f):
			f.domain_invuln = false
			f.scripted_anim = ""
		_domain_busy = false
		_on_domain_changed(f, false)
		return
	if is_instance_valid(f):
		f.domain_invuln = false
	f.start_domain()
	f1.active = true
	f2.active = true
	f1.ib.clear()
	f2.ib.clear()
	f.opp.state = Fighter.S.IDLE if (not skip_combo_reason.is_empty() or f.opp != orig_opp) else Fighter.S.HITSTUN
	_domain_busy = false
	mode = M.FIGHT
	if touch_controls != null:
		touch_controls.setup(f1, tag_mode, f2)
		touch_controls.set_combat_visible(true)


func _on_domain_changed(_f: Fighter, on: bool) -> void:
	if on:
		return
	if not domain_stage.visible and (overlay == null or overlay.color.a <= 0.01):
		return
	if _domain_fade_tween != null and _domain_fade_tween.is_valid():
		_domain_fade_tween.kill()
	var t := create_tween()
	_domain_fade_tween = t
	t.tween_property(overlay, "color", Color(1, 1, 1, 0.65), 0.12)
	t.tween_callback(func() -> void:
		domain_stage.visible = false
		stage.visible = true
		_set_stage_props_visible(true)
		if gauntlet != null:
			gauntlet.set_council_visible(true))
	t.tween_property(overlay, "color", Color(0, 0, 0, 0.0), 0.3)
	t.tween_callback(func() -> void:
		if _domain_fade_tween == t:
			_domain_fade_tween = null)


# ---------------------------------------------------------------- utilidades

func _apply_arcade_setup() -> void:
	if GameState.arcade_boss_hp_mult > 1.0:
		for pf: Fighter in teams[1]:
			if is_instance_valid(pf) and pf.data != null:
				var scaled := roundf(pf.data.max_hp * GameState.arcade_boss_hp_mult)
				var c := CharacterData.new()
				c.id = pf.data.id
				c.display_name = pf.data.display_name
				c.color = pf.data.color
				c.accent = pf.data.accent
				c.max_hp = scaled
				c.walk_speed = pf.data.walk_speed
				c.jump_v = pf.data.jump_v
				c.dmg_mult = pf.data.dmg_mult
				c.moves = pf.data.moves
				c.domain = pf.data.domain
				c.fatality_name = pf.data.fatality_name
				c.fatality_style = pf.data.fatality_style
				c.sprite_dir = pf.data.sprite_dir
				c.intro_line = pf.data.intro_line
				c.intro_vs = pf.data.intro_vs
				pf.data = c
				pf.hp = scaled
	var mod := ArcadeTowerData.get_modifier_info(GameState.arcade_active_mod)
	var fnum := GameState.arcade_floor_idx + 1
	hud.set_arcade_badge("TORRE PISO %d/%d · %s %s" % [fnum, ArcadeTowerData.TOTAL_FLOORS, str(mod["icon"]), str(mod["name"]).to_upper()])


func _spawn_stage_props(layers_path: String) -> void:
	for spec: Dictionary in StageProps.for_stage(layers_path):
		var prop := StageInteractableScene.instantiate() as StageInteractable
		if prop == null:
			continue
		add_child(prop)
		prop.broken_shake.connect(func(a: float) -> void: shake_amt = maxf(shake_amt, a))
		prop.setup(str(spec.get("id", "cafe_chair")), float(spec.get("x", 0.0)), GROUND_Y)
		_stage_props.append(prop)


func _set_stage_props_visible(vis: bool) -> void:
	for prop in _stage_props:
		if is_instance_valid(prop):
			prop.visible = vis and (prop.state != StageInteractable.State.USED)


func _on_interact_requested(f: Fighter) -> void:
	if mode != M.FIGHT or f == null or not f.active:
		return
	if _domain_busy or (domain_stage != null and domain_stage.visible):
		return
	if f != f1 and f != f2:
		return
	if not (f.state in [Fighter.S.IDLE, Fighter.S.WALK, Fighter.S.CROUCH]):
		return
	var best: StageInteractable = null
	var best_d := 99999.0
	for prop in _stage_props:
		if is_instance_valid(prop) and prop.visible and prop.is_in_range(f):
			var d := absf(prop.position.x - f.position.x)
			if d < best_d:
				best_d = d
				best = prop
	if best != null:
		best.activate(f)


func _on_spark(pos: Vector2, text: String, color: Color) -> void:
	var mob_compact := GameState.should_show_touch_controls()
	var l := Label.new()
	l.text = text
	l.position = pos - Vector2(36 if mob_compact else 40, 16 if mob_compact else 20)
	l.z_index = 50
	l.add_theme_font_size_override("font_size", 24 if mob_compact else 34)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5 if mob_compact else 8)
	add_child(l)
	var t := create_tween()
	t.tween_property(l, "position:y", l.position.y - (48.0 if mob_compact else 60.0), 0.38 if mob_compact else 0.5)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.38 if mob_compact else 0.5)
	t.tween_callback(l.queue_free)


func _push_apart() -> void:
	var dx := f2.position.x - f1.position.x
	if absf(dx) < 70.0 and f1.grounded() and f2.grounded():
		var over := 70.0 - absf(dx)
		var s := 1.0 if dx >= 0.0 else -1.0
		f1.position.x -= s * over * 0.5
		f2.position.x += s * over * 0.5
	elif absf(dx) > 1000.0:
		var s2 := 1.0 if dx >= 0.0 else -1.0
		var over2 := (absf(dx) - 1000.0) * 0.5
		f1.position.x += s2 * over2
		f2.position.x -= s2 * over2
	for f in [f1, f2]:
		f.position.x = clampf(f.position.x, -STAGE_HALF, STAGE_HALF)


func _update_camera(delta: float) -> void:
	if cam_override_active:
		var t_ov := clampf(delta * 8.0, 0.0, 1.0)
		cam.position = cam.position.lerp(cam_override_pos, t_ov)
		cam.zoom = cam.zoom.lerp(cam_override_zoom, t_ov)
		shake_amt = maxf(0.0, shake_amt - delta * 40.0)
		cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_amt
		return
	var mobile_touch := (touch_controls != null and touch_controls.visible) or GameState.should_show_touch_controls()
	var edge_pad := 390.0 if mobile_touch else 540.0
	var cam_y := 368.0 if mobile_touch else 325.0
	var target_zoom := Vector2(0.92, 0.92) if mobile_touch else Vector2.ONE
	var mid := (f1.position.x + f2.position.x) * 0.5
	var target := Vector2(clampf(mid, -STAGE_HALF + edge_pad, STAGE_HALF - edge_pad), cam_y)
	var t := clampf(delta * 8.0, 0.0, 1.0)
	cam.position = cam.position.lerp(target, t)
	cam.zoom = cam.zoom.lerp(target_zoom, t)
	shake_amt = maxf(0.0, shake_amt - delta * 40.0)
	cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_amt
