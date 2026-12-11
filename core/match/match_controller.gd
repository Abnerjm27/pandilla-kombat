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
const MatchFatalities := preload("res://core/match/match_fatalities.gd")
const MatchDomainFx := preload("res://core/match/match_domain_fx.gd")
const MatchDomainClash := preload("res://core/match/match_domain_clash.gd")
const MatchExtras := preload("res://core/match/match_extras.gd")
const MatchTag := preload("res://core/match/match_tag.gd")
const MatchPostgame := preload("res://core/match/match_postgame.gd")
const TutorialOverlayScene := preload("res://scenes/tutorial_overlay.tscn")

@onready var f1: Fighter = $P1
@onready var f2: Fighter = $P2
@onready var stage: Stage = $Stage
@onready var domain_stage: Stage = $DomainStage
@onready var clash_viewport: SubViewport = $DomainClashViewport
@onready var clash_cam: Camera2D = $DomainClashViewport/ClashCamera
@onready var domain_stage_p2: Stage = $DomainClashViewport/DomainStageP2
@onready var clash_sprite: Sprite2D = $DomainClashSprite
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
var domain_clash: MatchDomainClash = MatchDomainClash.new()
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
var _match_over_shown: bool = false
var _arcade_revancha_consumed: bool = false
var tutorial_mode: bool = false
var tutorial_paused: bool = false
var tutorial_overlay: Node = null


func _ready() -> void:
	tutorial_mode = GameState.tutorial_mode
	var init_layers := GameState.story_stage_layers if (GameState.story_mode and not GameState.story_stage_layers.is_empty()) else GameState.resolve_versus_stage_layers()
	stage.setup({"layers": init_layers})
	domain_clash.setup(self)
	tag_mode = true if tutorial_mode else GameState.tag_mode
	coop_mode = false if tutorial_mode else (tag_mode and GameState.coop_mode and GameState.story_gauntlet_ids.is_empty())
	if tutorial_mode:
		skip_intro = true
	if coop_mode:
		GameState.vs_cpu = true
	hud.set_coop_mode(coop_mode)

	_init_fighter(f1, GameState.p1_id, 1, "p1_")
	_init_fighter(f2, GameState.p2_id, 2, "p2_")
	f2.set_cpu(false if tutorial_mode else GameState.vs_cpu, GameState.cpu_level)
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
		p2b.set_cpu(false if tutorial_mode else GameState.vs_cpu, GameState.cpu_level)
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
	_match_over_shown = false
	_ko_swap_pending = false
	_domain_busy = false
	_assist_cd = 0.0
	_assist_left = COOP_ASSIST_MAX
	_assist_busy = false
	if is_instance_valid(_assist_node):
		_assist_node.queue_free()
		_assist_node = null
	_clear_domain_overlay()
	domain_clash.reset(self)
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
				touch_controls.setup(f1, tag_mode, f2)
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
				touch_controls.setup(f1, tag_mode, f2)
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
		touch_controls.setup(f1, tag_mode, f2)
		touch_controls.set_combat_visible(true)
	if tutorial_mode:
		if tutorial_overlay == null or not is_instance_valid(tutorial_overlay):
			tutorial_overlay = TutorialOverlayScene.instantiate()
			add_child(tutorial_overlay)
			tutorial_overlay.call("setup", self)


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
	domain_clash.tick(self, delta)
	match mode:
		M.FIGHT:
			if tutorial_mode:
				if is_instance_valid(f1):
					f1.tutorial_freeze = tutorial_paused
					f1.hp = maxf(f1.hp, f1.data.max_hp * 0.45)
				if is_instance_valid(f2):
					f2.tutorial_freeze = tutorial_paused
					f2.hp = maxf(f2.hp, f2.data.max_hp * 0.45)
				if tutorial_paused:
					round_time = 99.0
					hud.set_time(round_time)
					return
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
				if tutorial_mode:
					round_time = 99.0
				else:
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
	MatchExtras.tick_lan_video_stream(self, delta)


func _on_tag_requested(f: Fighter) -> void:
	MatchTag.on_tag_requested(self, f)


func execute_tag(side: int, is_ko_forced: bool = false) -> bool:
	return MatchTag.execute_tag(self, side, is_ko_forced)


func trigger_coop_assist() -> bool:
	return MatchExtras.trigger_coop_assist(self)


func _deliver_coop_assist_hit(bench_f: Fighter, origin: Vector2, face: int) -> void:
	MatchExtras.deliver_coop_assist_hit(self, bench_f, origin, face)


func _run_coop_assist_sequence(anode: Node2D, bench_f: Fighter, face: int) -> void:
	await MatchExtras.run_coop_assist_sequence(self, anode, bench_f, face)


func _on_ko(f: Fighter) -> void:
	await MatchTag.handle_ko(self, f)


func _time_over() -> void:
	if tag_mode:
		var hp1: float = maxf(0.0, teams[0][0].hp) + maxf(0.0, teams[0][1].hp)
		var max1: float = maxf(1.0, teams[0][0].data.max_hp) + maxf(1.0, teams[0][1].data.max_hp)
		var hp2: float = maxf(0.0, f2.hp) if gauntlet != null else (maxf(0.0, teams[1][0].hp) + maxf(0.0, teams[1][1].hp))
		var max2: float = maxf(1.0, f2.data.max_hp) if gauntlet != null else (maxf(1.0, teams[1][0].data.max_hp) + maxf(1.0, teams[1][1].data.max_hp))
		var r1_tag := clampf(hp1 / max1, 0.0, 1.0)
		var r2_tag := clampf(hp2 / max2, 0.0, 1.0)
		if absf(r1_tag - r2_tag) < 0.002:
			mode = M.ROUND_END
			_freeze_all_fighters()
			hud.banner("EMPATE", Color.WHITE, "", 1.5)
			await get_tree().create_timer(2.0).timeout
			if _lan_aborted or not is_inside_tree():
				return
			_start_round()
			return
		var w_tag := f1 if r1_tag > r2_tag else f2
		_end_round(w_tag, w_tag.opp, true)
		return
	var r1 := clampf(f1.hp / maxf(1.0, f1.data.max_hp), 0.0, 1.0)
	var r2 := clampf(f2.hp / maxf(1.0, f2.data.max_hp), 0.0, 1.0)
	if absf(r1 - r2) < 0.002:
		mode = M.ROUND_END
		_freeze_all_fighters()
		hud.banner("EMPATE", Color.WHITE, "", 1.5)
		await get_tree().create_timer(2.0).timeout
		if _lan_aborted or not is_inside_tree():
			return
		_start_round()
		return
	var w := f1 if r1 > r2 else f2
	_end_round(w, w.opp, true)


func _freeze_all_fighters() -> void:
	domain_clash.reset(self)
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
	if _lan_aborted or not is_inside_tree() or mode in [M.ROUND_END, M.FINISH, M.OVER]:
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
	MatchPostgame.begin_finish(self, winner, loser)


func _on_touch_fatality_requested() -> void:
	if mode == M.FINISH and finish_winner != null and not finish_winner.is_cpu and finish_loser != null:
		_do_fatality(finish_winner, finish_loser)


func _finish_tick(delta: float) -> void:
	MatchPostgame.finish_tick(self, delta)


func _do_fatality(w: Fighter, l: Fighter) -> void:
	await MatchFatalities.play(self, w, l)


func _explode(l: Fighter) -> void:
	MatchFatalities.explode(self, l)


func _match_over(winner: Fighter, fatality: bool = false) -> void:
	MatchPostgame.match_over(self, winner, fatality)


# ---------------------------------------------------------------- Expansión de Dominio

func _on_domain_requested(f: Fighter) -> void:
	if mode != M.FIGHT or _domain_busy:
		return
	if f == null or (f != f1 and f != f2) or f.opp == null:
		return
	if f.hp <= 0.0 or f.opp.hp <= 0.0:
		return
	if f.meter < 100.0 or f.domain_on:
		return
	if not f.grounded() or f.state in [Fighter.S.HITSTUN, Fighter.S.BLOCKSTUN, Fighter.S.KO, Fighter.S.ATTACK, Fighter.S.JUMP]:
		return
	if f.opp.domain_on:
		if not domain_clash.active:
			domain_clash.run_clash(self, f)
		return
	if domain_stage.visible:
		return
	_run_domain(f)


func _is_domain_aborted(f: Fighter) -> bool:
	return mode != M.DOMAIN or f == null or not is_instance_valid(f) or f.hp <= 0.0 or f.state == Fighter.S.KO


func _run_domain(f: Fighter) -> void:
	await MatchDomainFx.run(self, f)


func _on_domain_changed(f: Fighter, on: bool) -> void:
	if on:
		return
	if domain_clash.on_domain_ended(self, f):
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
