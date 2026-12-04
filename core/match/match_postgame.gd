extends RefCounted
## Lógica de ventana Finish/Fatality y cierre de partida extraída de MatchController.


static func begin_finish(mc: Node2D, winner: Fighter, loser: Fighter) -> void:
	mc.mode = mc.M.FINISH
	mc._clear_domain_overlay()
	mc._set_stage_props_visible(false)
	if mc.touch_controls != null:
		mc.touch_controls.set_interact_available(false)
	mc.finish_winner = winner
	mc.finish_loser = loser
	mc.finish_left = mc.FINISH_WINDOW
	if mc._winner_was_transformed and winner != null and winner._domain_frames != null:
		winner.transform_time = maxf(winner.transform_time, 10.0)
		if winner.rig != null and winner.rig.sprite_frames != winner._domain_frames:
			winner.rig.sprite_frames = winner._domain_frames
			if winner.rig.sprite_frames.has_animation("idle"):
				winner.rig.play("idle")
	loser.state = Fighter.S.FINISH_STUN
	loser.position.y = mc.GROUND_Y
	loser.vel = Vector2.ZERO
	loser.rotation = 0.0
	loser.hp = 1.0
	winner.ib.clear()
	if mc.touch_controls != null and not winner.is_cpu:
		mc.touch_controls.set_finish_mode(true)
		mc.touch_controls.set_combat_visible(true)
	var fin_hint: String = "Toca ¡FATALITY! o ↓ ↓ + Patada" if GameState.should_show_touch_controls() else "↓ ↓ + Golpe fuerte"
	mc.hud.banner("¡REMÁTALO!", Color("ff2222"), fin_hint, 0.0)


static func finish_tick(mc: Node2D, delta: float) -> void:
	mc.finish_left = float(mc.finish_left) - delta
	var w: Fighter = mc.finish_winner
	var l: Fighter = mc.finish_loser
	if w.is_cpu:
		var dx: float = l.position.x - w.position.x
		var dir: float = 1.0 if dx >= 0.0 else -1.0
		var elapsed: float = float(mc.FINISH_WINDOW) - float(mc.finish_left)
		var walk_h: float = dir if (absf(dx) > 195.0 and elapsed < 2.2) else 0.0
		w.vel.x = walk_h * w.data.walk_speed * 0.85
		w.state = Fighter.S.WALK if walk_h != 0.0 else Fighter.S.IDLE
		w.ib.update_ai(w.facing, walk_h, false, false)
		w._free_physics(delta)
		w._face_opp()
		w._sync_rig()
		if elapsed >= 0.75 and (absf(dx) <= 210.0 or elapsed >= 2.2):
			mc._do_fatality(w, l)
			return
		elif float(mc.finish_left) <= 0.0:
			mc.hud.clear_banner()
			mc._match_over(w)
		return
	w.ib.update(w.facing)
	var h_in: float = w._in_axis_h()
	var d_in: bool = w._in_down()
	w.vel.x = 0.0 if d_in else h_in * w.data.walk_speed * 0.9
	w.state = Fighter.S.CROUCH if d_in else (Fighter.S.WALK if absf(h_in) > 0.1 else Fighter.S.IDLE)
	w._free_physics(delta)
	w._face_opp()
	w._sync_rig()
	var done: bool = w.ib.pressed_within("heavy", 14) and (
		w.ib.motion([2, 2, 6], 45)
		or w.ib.motion([2, 2], 45)
		or w.ib.motion([2, 6], 45))
	if done:
		mc._do_fatality(w, l)
	elif float(mc.finish_left) <= 0.0:
		mc.hud.clear_banner()
		mc._match_over(w)


static func match_over(mc: Node2D, winner: Fighter, fatality: bool = false) -> void:
	if mc._lan_aborted or (mc._match_over_shown and (GameState.arcade_mode or GameState.tournament_mode)):
		return
	mc._match_over_shown = true
	mc.mode = mc.M.OVER
	mc._freeze_all_fighters()
	if is_instance_valid(winner):
		winner.state = Fighter.S.WIN
		winner._sync_rig()
	for pf in [mc.f1, mc.f2]:
		if is_instance_valid(pf) and pf != winner and pf.hp <= 0.0:
			pf.state = Fighter.S.KO
			pf._sync_rig()
	if not fatality:
		mc.hud.banner("¡%s GANA!" % winner.data.display_name.to_upper(), winner.data.accent, "", 0.0)
	if GameState.story_mode:
		if winner.pid == 1:
			GameState.complete_story_chapter(GameState.story_route_id, GameState.story_chapter_idx)
			var route: StoryRouteData = StoryRoutes.get_route(GameState.story_route_id)
			var is_last_ch: bool = (route != null and GameState.story_chapter_idx + 1 >= route.get_chapter_count())
			var go_ending := func() -> void:
				GameState.story_cutscene_phase = "ending"
				SceneTransition.change_scene("res://scenes/story_cutscene.tscn")
			if is_last_ch:
				mc.hud.show_menu({
					"Ver final": go_ending,
					"Selector de historia": func() -> void:
						GameState.story_mode = false
						SceneTransition.change_scene("res://scenes/story_hub.tscn"),
				})
				if DisplayServer.get_name() != "headless":
					mc.get_tree().create_timer(2.2).timeout.connect(func() -> void:
						if mc.is_inside_tree() and mc.mode == mc.M.OVER and GameState.story_mode and GameState.story_cutscene_phase != "ending":
							go_ending.call())
			else:
				mc.hud.show_menu({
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
			mc.hud.show_menu({
				"Reintentar capítulo": func() -> void: SceneTransition.reload_current_scene(),
				"Selector de historia": func() -> void:
					GameState.story_mode = false
					SceneTransition.change_scene("res://scenes/story_hub.tscn"),
			})
		return
	if GameState.arcade_mode:
		if winner.pid == 1:
			var f1_cur: Fighter = mc.f1
			var hp_pct: float = clampf(f1_cur.hp / maxf(1.0, f1_cur.data.max_hp), 0.0, 1.0)
			var guard_broken_any: bool = false
			var team0: Array = mc.teams[0]
			for pf: Fighter in team0:
				if is_instance_valid(pf) and pf.guard_breaks_caused > 0:
					guard_broken_any = true
			var pts: int = 2000 + (GameState.arcade_floor_idx + 1) * 350 + roundi(hp_pct * 800.0) + roundi(float(mc.round_time) * 12.0)
			if bool(mc._arcade_perfect_round):
				pts += 1200
			if fatality:
				pts += 1500
			pts = roundi(float(pts) * ArcadeTowerData.score_mult_for_difficulty(GameState.arcade_difficulty))
			var is_final_floor: bool = (GameState.arcade_floor_idx + 1 >= GameState.arcade_floors.size())
			GameState.record_arcade_floor_win(pts, bool(mc._arcade_perfect_round), guard_broken_any)
			var next_lbl: String = "Ver final" if is_final_floor else "Siguiente nivel"
			mc.hud.show_menu({
				next_lbl: func() -> void: SceneTransition.change_scene("res://scenes/arcade_tower.tscn"),
				"Menú principal": func() -> void:
					GameState.arcade_mode = false
					SceneTransition.change_scene("res://scenes/main_menu.tscn"),
			})
		else:
			if GameState.arcade_credits > 0:
				mc._arcade_revancha_consumed = false
				mc.hud.show_menu({
					"Revancha": func() -> void:
						if mc._arcade_revancha_consumed or SceneTransition._busy:
							return
						mc._arcade_revancha_consumed = true
						GameState.arcade_credits = maxi(0, GameState.arcade_credits - 1)
						GameState.arcade_used_continue = true
						GameState.save_arcade_progress()
						SceneTransition.reload_current_scene(),
					"Menú principal": func() -> void:
						GameState.arcade_mode = false
						SceneTransition.change_scene("res://scenes/main_menu.tscn"),
				})
			else:
				mc.hud.banner("SIN CRÉDITOS · GAME OVER", Color("ff4d4d"), "Puntaje final: %d" % GameState.arcade_score, 0.0)
				GameState.clear_active_arcade_run()
				mc.hud.show_menu({
					"Menú principal": func() -> void:
						GameState.arcade_mode = false
						SceneTransition.change_scene("res://scenes/main_menu.tscn"),
				})
		return
	if GameState.tournament_mode:
		var win_lbl: String = GameState.tournament_p1_label if winner.pid == 1 else GameState.tournament_p2_label
		if win_lbl.is_empty():
			win_lbl = winner.data.display_name
		if not fatality:
			mc.hud.banner("¡%s GANA!" % win_lbl.to_upper(), winner.data.accent, winner.data.display_name.to_upper(), 0.0)
		GameState.record_tournament_match_winner(winner.pid)
		var is_t_done: bool = bool(GameState.tournament_state.get("completed", false))
		var next_key: String = "Ver final" if is_t_done else "Siguiente nivel"
		var lan: Node = mc.get_node_or_null("/root/TournamentLan")
		var is_lan: bool = lan != null and bool(lan.call("is_lan_active"))
		if is_lan:
			mc.hud.show_menu({
				next_key: func() -> void: SceneTransition.change_scene("res://scenes/tournament_bracket.tscn"),
			})
		else:
			mc.hud.show_menu({
				next_key: func() -> void: SceneTransition.change_scene("res://scenes/tournament_bracket.tscn"),
				"Menú principal": func() -> void:
					if is_t_done:
						GameState.reset_tournament()
					else:
						GameState.leave_tournament_keep_progress()
					SceneTransition.change_scene("res://scenes/main_menu.tscn"),
			})
		return
	mc.hud.show_menu({
		"Revancha": func() -> void: SceneTransition.reload_current_scene(),
		"Menú principal": func() -> void: SceneTransition.change_scene("res://scenes/main_menu.tscn"),
	})
