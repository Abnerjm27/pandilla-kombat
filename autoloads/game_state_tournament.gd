extends RefCounted
## Submódulo de Torneo, Salón de la Fama y guardado activo para `GameState`.


static func load_tournament_hall_of_fame(gs: Node) -> void:
	var hof: Array[Dictionary] = gs.tournament_hall_of_fame
	hof.clear()
	var cfg := ConfigFile.new()
	if cfg.load(str(gs.TOURNAMENT_SAVE_PATH)) != OK:
		return
	var entries: Variant = cfg.get_value("hall", "champions", [])
	if entries is Array:
		for item: Variant in entries:
			if item is Dictionary:
				hof.append(item)


static func save_tournament_hall_of_fame(gs: Node) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("hall", "champions", gs.tournament_hall_of_fame)
	cfg.save(str(gs.TOURNAMENT_SAVE_PATH))


static func clear_tournament_hall_of_fame(gs: Node) -> void:
	var hof: Array[Dictionary] = gs.tournament_hall_of_fame
	hof.clear()
	var path: String = str(gs.TOURNAMENT_SAVE_PATH)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


static func start_tournament(
	gs: Node,
	human_entries: Array,
	bracket_size: int,
	difficulty: int,
	wins_needed: int,
	stage_layers: String,
	shuffle_order: bool = true,
	no_ai: bool = false
) -> void:
	gs.story_mode = false
	gs.arcade_mode = false
	var gauntlet: Array[String] = gs.story_gauntlet_ids
	gauntlet.clear()
	gs.tag_mode = false
	gs.coop_mode = false
	gs.tournament_mode = true
	var cl_wins: int = clampi(wins_needed, 1, 2)
	gs.tournament_wins_needed = cl_wins
	gs.tournament_state = TournamentData.build_tournament(
		human_entries,
		bracket_size,
		difficulty,
		cl_wins,
		stage_layers,
		shuffle_order,
		no_ai
	)
	gs.tournament_p1_label = ""
	gs.tournament_p2_label = ""
	gs.tournament_round_title = ""
	gs.tournament_active_round = -1
	gs.tournament_active_match = -1
	save_active_tournament(gs)


static func prepare_tournament_match(gs: Node, round_idx: int, match_idx: int) -> Dictionary:
	var t_state: Dictionary = gs.tournament_state
	var rounds: Array = t_state.get("rounds", [])
	if round_idx < 0 or round_idx >= rounds.size():
		return {}
	var r_matches: Array = rounds[round_idx]
	if match_idx < 0 or match_idx >= r_matches.size():
		return {}
	var md: Dictionary = r_matches[match_idx]
	if bool(md.get("played", false)):
		return {}
	var p1_v: Variant = md.get("p1")
	var p2_v: Variant = md.get("p2")
	if not (p1_v is Dictionary and p2_v is Dictionary):
		return {}
	var p1: Dictionary = p1_v
	var p2: Dictionary = p2_v
	if bool(p1.get("is_bye", false)) or bool(p2.get("is_bye", false)):
		return {}
	var nxt := {"round_idx": round_idx, "match_idx": match_idx, "match": md}
	if TournamentData.is_ai_vs_ai(md):
		return nxt
	var bsize: int = int(t_state.get("bracket_size", 4))
	var r_title: String = TournamentData.round_name(bsize, round_idx)
	var total_r: int = TournamentData.round_count(bsize)

	gs.story_mode = false
	gs.arcade_mode = false
	gs.tag_mode = false
	gs.coop_mode = false
	gs.tournament_mode = true
	gs.tournament_active_round = round_idx
	gs.tournament_active_match = match_idx
	gs.p1_id = str(p1.get("char_id", "c1"))
	gs.p2_id = str(p2.get("char_id", "c2"))
	gs.vs_cpu = bool(p2.get("is_cpu", false))
	gs.cpu_level = clampi(int(t_state.get("difficulty", 2)), 1, 4)
	gs.selected_stage_layers = str(t_state.get("stage_layers", ""))
	gs.tournament_wins_needed = clampi(int(t_state.get("wins_needed", 2)), 1, 2)
	gs.tournament_p1_label = str(p1.get("name", "Jugador 1"))
	gs.tournament_p2_label = str(p2.get("name", "Jugador 2"))
	gs.tournament_round_title = r_title if round_idx == total_r - 1 else ("%s · COMBATE %d" % [r_title, match_idx + 1])
	return nxt


static func prepare_next_tournament_match(gs: Node) -> Dictionary:
	var nxt: Dictionary = TournamentData.get_next_pending_match(gs.tournament_state)
	if nxt.is_empty():
		return {}
	return prepare_tournament_match(gs, int(nxt["round_idx"]), int(nxt["match_idx"]))


static func record_tournament_match_result_at(gs: Node, round_idx: int, match_idx: int, winner_side: int) -> void:
	var t_state: Dictionary = gs.tournament_state
	if t_state.is_empty():
		return
	var rounds: Array = t_state.get("rounds", [])
	if round_idx < 0 or round_idx >= rounds.size():
		return
	var r_matches: Array = rounds[round_idx]
	if match_idx < 0 or match_idx >= r_matches.size():
		return
	var md: Dictionary = r_matches[match_idx]
	if bool(md.get("played", false)):
		return
	var simulated: bool = TournamentData.is_ai_vs_ai(md)
	TournamentData.record_match_result(t_state, round_idx, match_idx, winner_side, simulated)
	if bool(t_state.get("completed", false)):
		var champ: Variant = t_state.get("champion")
		if champ is Dictionary:
			var cid: String = str(champ.get("char_id", "c1"))
			var cdata: CharacterData = Roster.by_id(cid)
			var dt: Dictionary = Time.get_datetime_dict_from_system()
			var stamp: String = "%02d/%02d %02d:%02d" % [int(dt.get("day", 1)), int(dt.get("month", 1)), int(dt.get("hour", 0)), int(dt.get("minute", 0))]
			var entry := {
				"name": str(champ.get("name", "Campeón")),
				"char_id": cid,
				"char_name": cdata.display_name if cdata != null else cid,
				"bracket_size": int(t_state.get("bracket_size", 4)),
				"humans": int(t_state.get("human_count", 1)),
				"is_cpu": bool(champ.get("is_cpu", false)),
				"date": stamp,
			}
			var hof: Array[Dictionary] = gs.tournament_hall_of_fame
			hof.insert(0, entry)
			if hof.size() > 20:
				hof.resize(20)
			save_tournament_hall_of_fame(gs)
	var lan: Node = get_tournament_lan(gs)
	if lan == null or not bool(lan.call("is_client")):
		save_active_tournament(gs)


static func get_tournament_lan(gs: Node) -> Node:
	return gs.get_node_or_null("/root/TournamentLan") if gs.is_inside_tree() else null


static func record_tournament_match_winner(gs: Node, winner_side: int) -> void:
	var t_state: Dictionary = gs.tournament_state
	if t_state.is_empty():
		return
	var lan: Node = get_tournament_lan(gs)
	var r_idx: int = int(gs.tournament_active_round)
	var m_idx: int = int(gs.tournament_active_match)
	if lan != null and bool(lan.call("is_client")):
		if r_idx >= 0 and m_idx >= 0:
			lan.call("report_match_result", r_idx, m_idx, winner_side)
		gs.tournament_active_round = -1
		gs.tournament_active_match = -1
		return
	if lan != null and bool(lan.call("is_host")) and r_idx >= 0 and m_idx >= 0:
		lan.call("host_record_result", r_idx, m_idx, winner_side)
		gs.tournament_active_round = -1
		gs.tournament_active_match = -1
		return
	if r_idx < 0 or m_idx < 0:
		var nxt: Dictionary = TournamentData.get_next_pending_match(t_state)
		if nxt.is_empty():
			return
		r_idx = int(nxt["round_idx"])
		m_idx = int(nxt["match_idx"])
	record_tournament_match_result_at(gs, r_idx, m_idx, winner_side)
	gs.tournament_active_round = -1
	gs.tournament_active_match = -1


static func has_active_tournament(gs: Node) -> bool:
	var t_state: Dictionary = gs.tournament_state
	return not t_state.is_empty() and not bool(t_state.get("completed", false))


static func get_active_tournament_summary(gs: Node) -> String:
	if not has_active_tournament(gs):
		return ""
	var t_state: Dictionary = gs.tournament_state
	var bsize: int = int(t_state.get("bracket_size", 4))
	var humans: int = int(t_state.get("human_count", 1))
	var no_ai: bool = bool(t_state.get("no_ai", false))
	var r_idx: int = int(t_state.get("current_round", 0))
	var r_name: String = TournamentData.round_name(bsize, r_idx).capitalize()
	if no_ai:
		return "%s · %d jugadores (Sin IA)" % [r_name, humans]
	return "%s · %d cupos (%d humanos)" % [r_name, bsize, humans]


static func save_active_tournament(gs: Node) -> void:
	if not has_active_tournament(gs):
		clear_active_tournament_save(gs)
		return
	var cfg := ConfigFile.new()
	cfg.set_value("active", "state", gs.tournament_state)
	cfg.save(str(gs.TOURNAMENT_ACTIVE_PATH))


static func load_active_tournament(gs: Node) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(str(gs.TOURNAMENT_ACTIVE_PATH)) != OK:
		return
	var st: Variant = cfg.get_value("active", "state", {})
	if st is Dictionary and not st.is_empty() and not bool(st.get("completed", false)):
		gs.tournament_state = st
		release_in_progress_tournament_matches(gs)
		gs.tournament_wins_needed = clampi(int(st.get("wins_needed", 2)), 1, 2)


static func release_in_progress_tournament_matches(gs: Node) -> void:
	var t_state: Dictionary = gs.tournament_state
	if t_state.is_empty():
		return
	var rounds: Variant = t_state.get("rounds", [])
	if not (rounds is Array):
		return
	for r_arr: Variant in rounds:
		if r_arr is Array:
			for md: Variant in r_arr:
				if md is Dictionary and str(md.get("status", "pending")) == "in_progress" and not bool(md.get("played", false)):
					md["status"] = "pending"
					md["station"] = ""
					md["started_at_ms"] = 0


static func clear_active_tournament_save(gs: Node) -> void:
	var path: String = str(gs.TOURNAMENT_ACTIVE_PATH)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


static func leave_tournament_keep_progress(gs: Node) -> void:
	gs.tournament_mode = false
	release_in_progress_tournament_matches(gs)
	save_active_tournament(gs)


static func leave_lan_client_tournament(gs: Node) -> void:
	gs.tournament_mode = false
	var t_state: Dictionary = gs.tournament_state
	t_state.clear()
	gs.tournament_p1_label = ""
	gs.tournament_p2_label = ""
	gs.tournament_round_title = ""
	gs.tournament_active_round = -1
	gs.tournament_active_match = -1
	load_active_tournament(gs)


static func reset_tournament(gs: Node) -> void:
	gs.tournament_mode = false
	var t_state: Dictionary = gs.tournament_state
	t_state.clear()
	gs.tournament_p1_label = ""
	gs.tournament_p2_label = ""
	gs.tournament_round_title = ""
	gs.tournament_wins_needed = 2
	gs.tournament_active_round = -1
	gs.tournament_active_match = -1
	clear_active_tournament_save(gs)
