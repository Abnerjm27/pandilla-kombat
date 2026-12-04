extends RefCounted
## Submódulo de persistencia y flujo de la Torre Arcade para `GameState`.


static func arcade_record_key(char_id: String, is_tag: bool) -> String:
	return "%s_%s" % [char_id, "tag" if is_tag else "solo"]


static func load_arcade_progress(gs: Node) -> void:
	var recs: Dictionary = gs.arcade_records
	var trops: Array[String] = gs.arcade_trophies
	var floors: Array[Dictionary] = gs.arcade_floors
	recs.clear()
	trops.clear()
	floors.clear()
	gs.arcade_floor_idx = 0
	gs.arcade_score = 0
	gs.arcade_credits = 3
	gs.arcade_used_continue = false
	gs.arcade_just_advanced = false
	gs.arcade_completed = false
	gs.arcade_active_mod = "none"
	gs.arcade_boss_hp_mult = 1.0
	gs.arcade_coop_mode = false
	gs.arcade_p1_id = "c1"
	gs.arcade_p1_partner_id = "c8"
	var cfg := ConfigFile.new()
	if cfg.load(str(gs.ARCADE_SAVE_PATH)) != OK:
		return
	if cfg.has_section("records"):
		for k: String in cfg.get_section_keys("records"):
			var val: Variant = cfg.get_value("records", k, {})
			if val is Dictionary:
				recs[k] = val
	if cfg.has_section("trophies"):
		var list: Variant = cfg.get_value("trophies", "unlocked", [])
		if list is Array:
			for tid in list:
				var s: String = str(tid)
				if not s.is_empty() and not (s in trops):
					trops.append(s)
	if cfg.has_section("active_run") and bool(cfg.get_value("active_run", "active", false)):
		var saved_floors: Variant = cfg.get_value("active_run", "floors", [])
		if saved_floors is Array and not saved_floors.is_empty():
			for fl in saved_floors:
				if fl is Dictionary:
					floors.append(fl)
			if not floors.is_empty():
				gs.arcade_p1_id = str(cfg.get_value("active_run", "p1_id", "c1"))
				gs.arcade_p1_partner_id = str(cfg.get_value("active_run", "p1_partner_id", "c8"))
				gs.arcade_tag_mode = bool(cfg.get_value("active_run", "tag_mode", false))
				gs.arcade_coop_mode = bool(cfg.get_value("active_run", "coop_mode", false))
				gs.arcade_difficulty = clampi(int(cfg.get_value("active_run", "difficulty", 2)), 1, 4)
				gs.arcade_floor_idx = clampi(int(cfg.get_value("active_run", "floor_idx", 0)), 0, floors.size() - 1)
				gs.arcade_score = maxi(0, int(cfg.get_value("active_run", "score", 0)))
				gs.arcade_credits = clampi(int(cfg.get_value("active_run", "credits", 3)), 0, 3)
				gs.arcade_used_continue = bool(cfg.get_value("active_run", "used_continue", false))
				gs.arcade_completed = false


static func save_arcade_progress(gs: Node) -> void:
	var cfg := ConfigFile.new()
	var recs: Dictionary = gs.arcade_records
	for k: String in recs.keys():
		cfg.set_value("records", k, recs[k])
	cfg.set_value("trophies", "unlocked", gs.arcade_trophies)
	var active: bool = has_active_arcade_run(gs)
	cfg.set_value("active_run", "active", active)
	if active:
		cfg.set_value("active_run", "p1_id", gs.arcade_p1_id)
		cfg.set_value("active_run", "p1_partner_id", gs.arcade_p1_partner_id)
		cfg.set_value("active_run", "tag_mode", gs.arcade_tag_mode)
		cfg.set_value("active_run", "coop_mode", gs.arcade_coop_mode)
		cfg.set_value("active_run", "difficulty", gs.arcade_difficulty)
		cfg.set_value("active_run", "floor_idx", gs.arcade_floor_idx)
		cfg.set_value("active_run", "score", gs.arcade_score)
		cfg.set_value("active_run", "credits", gs.arcade_credits)
		cfg.set_value("active_run", "used_continue", gs.arcade_used_continue)
		cfg.set_value("active_run", "floors", gs.arcade_floors)
	cfg.save(str(gs.ARCADE_SAVE_PATH))


static func reset_arcade_progress(gs: Node) -> void:
	var recs: Dictionary = gs.arcade_records
	var trops: Array[String] = gs.arcade_trophies
	var floors: Array[Dictionary] = gs.arcade_floors
	recs.clear()
	trops.clear()
	floors.clear()
	gs.arcade_floor_idx = 0
	gs.arcade_score = 0
	gs.arcade_credits = 3
	gs.arcade_used_continue = false
	gs.arcade_just_advanced = false
	gs.arcade_completed = false
	gs.arcade_mode = false
	gs.arcade_coop_mode = false
	var path: String = str(gs.ARCADE_SAVE_PATH)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


static func has_active_arcade_run(gs: Node) -> bool:
	var floors: Array[Dictionary] = gs.arcade_floors
	return not floors.is_empty() and not bool(gs.arcade_completed) and int(gs.arcade_credits) >= 0


static func get_active_arcade_summary(gs: Node) -> String:
	if not has_active_arcade_run(gs):
		return ""
	var c1: CharacterData = Roster.by_id(str(gs.arcade_p1_id))
	var fighters_txt: String = c1.display_name.to_upper()
	var is_tag: bool = bool(gs.arcade_tag_mode)
	if is_tag:
		var c2: CharacterData = Roster.by_id(str(gs.arcade_p1_partner_id))
		fighters_txt = "%s + %s" % [c1.display_name.to_upper(), c2.display_name.to_upper()]
	var mtxt: String = ("2v2 Co-op" if bool(gs.arcade_coop_mode) else "2v2") if is_tag else "1v1"
	var diff_name: String = str(gs.get_difficulty_name(int(gs.arcade_difficulty)))
	return "Piso %d/%d · %s · %s · %s · %d pts · %d♥" % [
		int(gs.arcade_floor_idx) + 1, ArcadeTowerData.TOTAL_FLOORS,
		fighters_txt, mtxt, diff_name, int(gs.arcade_score), int(gs.arcade_credits)
	]


static func clear_active_arcade_run(gs: Node) -> void:
	var floors: Array[Dictionary] = gs.arcade_floors
	floors.clear()
	gs.arcade_floor_idx = 0
	gs.arcade_score = 0
	gs.arcade_credits = 3
	gs.arcade_used_continue = false
	gs.arcade_just_advanced = false
	gs.arcade_completed = false
	gs.arcade_mode = false
	gs.arcade_coop_mode = false
	save_arcade_progress(gs)


static func resume_arcade_run(gs: Node) -> bool:
	if not has_active_arcade_run(gs):
		return false
	gs.p1_id = str(gs.arcade_p1_id)
	gs.p1_partner_id = str(gs.arcade_p1_partner_id)
	gs.tag_mode = bool(gs.arcade_tag_mode)
	gs.coop_mode = bool(gs.arcade_coop_mode) and bool(gs.arcade_tag_mode) and bool(gs.can_play_local_2p())
	gs.vs_cpu = true
	gs.story_mode = false
	gs.arcade_just_advanced = false
	return prepare_arcade_floor(gs, int(gs.arcade_floor_idx))


static func has_arcade_trophy(gs: Node, trophy_id: String) -> bool:
	var trops: Array[String] = gs.arcade_trophies
	return trophy_id in trops


static func get_arcade_best(gs: Node, char_id: String, is_tag: bool) -> Dictionary:
	var key: String = arcade_record_key(char_id, is_tag)
	var recs: Dictionary = gs.arcade_records
	return recs.get(key, {"score": 0, "medal": "", "clears": 0, "best_diff": 0})


static func start_arcade_run(gs: Node, p1: String, p1_partner: String, is_tag: bool, diff: int) -> void:
	gs.story_mode = false
	var gauntlet: Array[String] = gs.story_gauntlet_ids
	gauntlet.clear()
	gs.arcade_mode = true
	gs.arcade_tag_mode = is_tag
	gs.arcade_coop_mode = is_tag and bool(gs.coop_mode)
	var cl_diff: int = clampi(diff, 1, 4)
	gs.arcade_difficulty = cl_diff
	gs.arcade_floors = ArcadeTowerData.build_tower(p1, p1_partner, is_tag, cl_diff)
	gs.arcade_floor_idx = 0
	gs.arcade_score = 0
	gs.arcade_credits = 3
	gs.arcade_used_continue = false
	gs.arcade_just_advanced = false
	gs.arcade_completed = false
	gs.p1_id = p1
	gs.p1_partner_id = p1_partner if (is_tag and not p1_partner.is_empty() and p1_partner != p1) else ("c8" if p1 != "c8" else "c2")
	gs.arcade_p1_id = str(gs.p1_id)
	gs.arcade_p1_partner_id = str(gs.p1_partner_id)
	gs.tag_mode = is_tag
	if not is_tag:
		gs.coop_mode = false
	gs.vs_cpu = true
	prepare_arcade_floor(gs, 0)
	save_arcade_progress(gs)


static func prepare_arcade_floor(gs: Node, idx: int) -> bool:
	var floors: Array[Dictionary] = gs.arcade_floors
	if idx < 0 or idx >= floors.size():
		return false
	gs.arcade_mode = true
	gs.arcade_floor_idx = idx
	var fl: Dictionary = floors[idx]
	gs.p2_id = str(fl.get("rival_id", "c2"))
	gs.p2_partner_id = str(fl.get("rival_partner_id", "c3"))
	gs.selected_stage_layers = str(fl.get("stage_layers", "res://assets/stages/campus_cafe"))
	gs.cpu_level = clampi(int(fl.get("cpu_level", int(gs.arcade_difficulty))), 1, 4)
	gs.arcade_active_mod = str(fl.get("mod_id", "none"))
	gs.arcade_boss_hp_mult = float(fl.get("boss_hp_mult", 1.0))
	gs.tag_mode = bool(gs.arcade_tag_mode)
	if not bool(gs.arcade_tag_mode):
		gs.coop_mode = false
	gs.vs_cpu = true
	gs.story_mode = false
	return true


static func record_arcade_floor_win(gs: Node, points: int, had_perfect: bool, had_guard_break: bool) -> Array[String]:
	gs.arcade_score = int(gs.arcade_score) + maxi(0, points)
	var unlocked: Array[String] = []
	var trops: Array[String] = gs.arcade_trophies
	if had_perfect and not ("perfect_round" in trops):
		trops.append("perfect_round")
		unlocked.append("perfect_round")
	if had_guard_break and not ("guard_crusher" in trops):
		trops.append("guard_crusher")
		unlocked.append("guard_crusher")

	var floors: Array[Dictionary] = gs.arcade_floors
	var f_idx: int = int(gs.arcade_floor_idx)
	if f_idx + 1 >= floors.size():
		gs.arcade_completed = true
		var p1: String = str(gs.p1_id)
		var is_tag: bool = bool(gs.arcade_tag_mode)
		var key: String = arcade_record_key(p1, is_tag)
		var prev: Dictionary = get_arcade_best(gs, p1, is_tag).duplicate()
		var prev_score: int = int(prev.get("score", 0))
		var cur_score: int = int(gs.arcade_score)
		if cur_score > prev_score:
			prev["score"] = cur_score
			prev["medal"] = ArcadeTowerData.medal_for_score(cur_score)
		prev["clears"] = int(prev.get("clears", 0)) + 1
		prev["best_diff"] = maxi(int(prev.get("best_diff", 0)), int(gs.arcade_difficulty))
		var recs: Dictionary = gs.arcade_records
		recs[key] = prev

		var end_trophies: Array[String] = ["tower_champ"]
		if is_tag:
			end_trophies.append("tag_master")
		if not bool(gs.arcade_used_continue):
			end_trophies.append("no_continue")
		if int(gs.arcade_difficulty) >= 4:
			end_trophies.append("impossible_legend")
		for tid: String in end_trophies:
			if not (tid in trops):
				trops.append(tid)
				unlocked.append(tid)
		save_arcade_progress(gs)
	else:
		f_idx += 1
		gs.arcade_floor_idx = f_idx
		gs.arcade_just_advanced = true
		prepare_arcade_floor(gs, f_idx)
		save_arcade_progress(gs)
	return unlocked
