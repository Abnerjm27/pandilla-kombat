class_name TournamentData
extends RefCounted
## Lógica pura de generación, siembra equilibrada y avance de llaves para el Modo Torneo.

const VALID_SIZES := [4, 8, 16, 32, 64, 128]


static func min_bracket_size(human_count: int, no_ai: bool = false) -> int:
	var n := maxi(1, human_count)
	if no_ai and n <= 2:
		return 2
	var sz := 4
	while sz < n:
		sz *= 2
	return sz


static func normalize_bracket_size(requested: int, human_count: int, no_ai: bool = false) -> int:
	if no_ai:
		return min_bracket_size(human_count, true)
	var min_sz := min_bracket_size(human_count, false)
	if requested >= min_sz and requested > 0 and (requested & (requested - 1)) == 0:
		return requested
	for sz: int in VALID_SIZES:
		if sz >= requested and sz >= min_sz:
			return sz
	return min_sz


static func round_count(bracket_size: int) -> int:
	var sz := maxi(2, bracket_size)
	var cnt := 0
	while sz > 1:
		sz >>= 1
		cnt += 1
	return cnt


static func round_name(bracket_size: int, round_idx: int) -> String:
	var rem := bracket_size >> round_idx
	match rem:
		128:
			return "RONDA DE 128"
		64:
			return "TREINTAIDOSAVOS DE FINAL"
		32:
			return "DIECISEISAVOS DE FINAL"
		16:
			return "OCTAVOS DE FINAL"
		8:
			return "CUARTOS DE FINAL"
		4:
			return "SEMIFINALES"
		2:
			return "GRAN FINAL"
	return "RONDA %d" % (round_idx + 1)


static func round_short_name(bracket_size: int, round_idx: int) -> String:
	var rem := bracket_size >> round_idx
	match rem:
		128:
			return "R128"
		64:
			return "32AVOS"
		32:
			return "16AVOS"
		16:
			return "OCTAVOS"
		8:
			return "CUARTOS"
		4:
			return "SEMIFINAL"
		2:
			return "GRAN FINAL"
	return "R%d" % (round_idx + 1)


static func _spread_order(match_count: int) -> Array[int]:
	var order: Array[int] = []
	if match_count <= 1:
		order.append(0)
		return order
	var bits := 0
	var tmp := match_count
	while tmp > 1:
		tmp >>= 1
		bits += 1
	for i in match_count:
		var rev := 0
		for b in bits:
			if (i & (1 << b)) != 0:
				rev |= (1 << (bits - 1 - b))
		order.append(rev)
	return order


static func _build_ai_pool(count: int, used_char_ids: Array[String], start_id: int) -> Array[Dictionary]:
	var all_chars: Array = Roster.get_all()
	var unused: Array = []
	for c: CharacterData in all_chars:
		if not (c.id in used_char_ids):
			unused.append(c)
	unused.shuffle()
	var fallback: Array = all_chars.duplicate()
	fallback.shuffle()
	var pool_chars: Array = []
	for c in unused:
		pool_chars.append(c)
	while pool_chars.size() < count and not fallback.is_empty():
		for c in fallback:
			if pool_chars.size() >= count:
				break
			pool_chars.append(c)
	var out: Array[Dictionary] = []
	for i in count:
		var c: CharacterData = pool_chars[i] if i < pool_chars.size() else Roster.by_id("c2")
		out.append({
			"id": start_id + i,
			"name": "%s (IA)" % c.display_name,
			"char_id": c.id,
			"is_cpu": true,
		})
	return out


static func _build_bye_pool(count: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in count:
		out.append({
			"id": -1 - i,
			"name": "PASE DIRECTO",
			"char_id": "",
			"is_cpu": false,
			"is_bye": true,
		})
	return out


static func build_tournament(human_entries: Array, bracket_size: int, difficulty: int,
		wins_needed: int, stage_layers: String, shuffle_order: bool = true, no_ai: bool = false) -> Dictionary:
	var safe_humans: Array[Dictionary] = []
	var used_chars: Array[String] = []
	var fallback_chars: Array = Roster.get_all()
	for i in human_entries.size():
		var raw: Variant = human_entries[i]
		var d: Dictionary = raw if raw is Dictionary else {}
		var nm := str(d.get("name", "")).strip_edges()
		if nm.is_empty():
			nm = "Jugador %d" % (i + 1)
		var cid := str(d.get("char_id", "")).strip_edges()
		if cid.is_empty():
			var fc: CharacterData = fallback_chars[i % fallback_chars.size()]
			cid = fc.id
		safe_humans.append({
			"id": i,
			"name": nm,
			"char_id": cid,
			"is_cpu": false,
			"is_bye": false,
		})
		if not (cid in used_chars):
			used_chars.append(cid)

	if safe_humans.is_empty():
		safe_humans.append({
			"id": 0,
			"name": "Jugador 1",
			"char_id": "c1",
			"is_cpu": false,
			"is_bye": false,
		})
		used_chars.append("c1")

	var use_no_ai := no_ai and safe_humans.size() >= 2
	var bsize := normalize_bracket_size(bracket_size, safe_humans.size(), use_no_ai)
	var seeded_humans: Array[Dictionary] = safe_humans.duplicate(true)
	if shuffle_order:
		seeded_humans.shuffle()

	var fill_needed := maxi(0, bsize - seeded_humans.size())
	var fill_pool := _build_bye_pool(fill_needed) if use_no_ai else _build_ai_pool(fill_needed, used_chars, seeded_humans.size())

	var r1_count := bsize >> 1
	var slots: Array = []
	for m in r1_count:
		slots.append([null, null])

	var spread := _spread_order(r1_count)
	var h_idx := 0
	for m_idx: int in spread:
		if h_idx >= seeded_humans.size():
			break
		slots[m_idx][0] = seeded_humans[h_idx]
		h_idx += 1
	for m_idx: int in spread:
		if h_idx >= seeded_humans.size():
			break
		slots[m_idx][1] = seeded_humans[h_idx]
		h_idx += 1

	var fill_idx := 0
	for m in r1_count:
		for s in 2:
			if slots[m][s] == null and fill_idx < fill_pool.size():
				slots[m][s] = fill_pool[fill_idx]
				fill_idx += 1
		var p1: Variant = slots[m][0]
		var p2: Variant = slots[m][1]
		if p1 is Dictionary and p2 is Dictionary:
			if (bool(p1.get("is_cpu", false)) or bool(p1.get("is_bye", false))) and not bool(p2.get("is_cpu", false)) and not bool(p2.get("is_bye", false)):
				slots[m][0] = p2
				slots[m][1] = p1

	var rounds: Array = []
	var r1_matches: Array = []
	for m in r1_count:
		r1_matches.append({
			"round_idx": 0,
			"match_idx": m,
			"p1": slots[m][0],
			"p2": slots[m][1],
			"winner": null,
			"loser": null,
			"played": false,
			"simulated": false,
			"is_bye": false,
			"status": "pending",
			"station": "",
			"started_at_ms": 0,
		})
	rounds.append(r1_matches)

	var total_rounds := round_count(bsize)
	for r in range(1, total_rounds):
		var m_cnt := bsize >> (r + 1)
		var r_matches: Array = []
		for m in m_cnt:
			r_matches.append({
				"round_idx": r,
				"match_idx": m,
				"p1": null,
				"p2": null,
				"winner": null,
				"loser": null,
				"played": false,
				"simulated": false,
				"is_bye": false,
				"status": "pending",
				"station": "",
				"started_at_ms": 0,
			})
		rounds.append(r_matches)

	var all_participants: Array[Dictionary] = []
	all_participants.append_array(seeded_humans)
	if not use_no_ai:
		all_participants.append_array(fill_pool)

	var state := {
		"bracket_size": bsize,
		"human_count": seeded_humans.size(),
		"no_ai": use_no_ai,
		"difficulty": clampi(difficulty, 1, 4),
		"wins_needed": clampi(wins_needed, 1, 2),
		"stage_layers": stage_layers,
		"participants": all_participants,
		"rounds": rounds,
		"current_round": 0,
		"current_match": 0,
		"completed": false,
		"champion": null,
		"runner_up": null,
	}

	if use_no_ai:
		for m in r1_count:
			var md: Dictionary = r1_matches[m]
			var p1: Variant = md.get("p1")
			var p2: Variant = md.get("p2")
			var p1_bye := (p1 is Dictionary and bool(p1.get("is_bye", false)))
			var p2_bye := (p2 is Dictionary and bool(p2.get("is_bye", false)))
			if p1_bye or p2_bye:
				md["is_bye"] = true
				record_match_result(state, 0, m, 2 if p1_bye else 1, true)

	var nxt := get_next_pending_match(state)
	if not nxt.is_empty():
		state["current_round"] = int(nxt["round_idx"])
		state["current_match"] = int(nxt["match_idx"])
	return state


static func get_match_status(md: Dictionary) -> String:
	if bool(md.get("played", false)):
		return "done"
	return str(md.get("status", "pending"))


static func get_available_matches(state: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if state.is_empty() or bool(state.get("completed", false)):
		return out
	var rounds: Array = state.get("rounds", [])
	for r in rounds.size():
		var r_matches: Array = rounds[r]
		for m in r_matches.size():
			var md: Dictionary = r_matches[m]
			var p1: Variant = md.get("p1")
			var p2: Variant = md.get("p2")
			if get_match_status(md) == "pending" and p1 is Dictionary and p2 is Dictionary:
				if not bool(p1.get("is_bye", false)) and not bool(p2.get("is_bye", false)):
					out.append({
						"round_idx": r,
						"match_idx": m,
						"match": md,
					})
	return out


static func get_next_pending_match(state: Dictionary) -> Dictionary:
	var avail := get_available_matches(state)
	return avail[0] if not avail.is_empty() else {}


static func get_in_progress_matches(state: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if state.is_empty() or bool(state.get("completed", false)):
		return out
	var rounds: Array = state.get("rounds", [])
	for r in rounds.size():
		var r_matches: Array = rounds[r]
		for m in r_matches.size():
			var md: Dictionary = r_matches[m]
			if get_match_status(md) == "in_progress":
				out.append({
					"round_idx": r,
					"match_idx": m,
					"match": md,
					"station": str(md.get("station", "")),
					"started_at_ms": int(md.get("started_at_ms", 0)),
				})
	return out


static func claim_match(state: Dictionary, round_idx: int, match_idx: int, station: String, now_ms: int = 0) -> bool:
	var rounds: Array = state.get("rounds", [])
	if round_idx < 0 or round_idx >= rounds.size():
		return false
	var r_matches: Array = rounds[round_idx]
	if match_idx < 0 or match_idx >= r_matches.size():
		return false
	var md: Dictionary = r_matches[match_idx]
	if get_match_status(md) != "pending":
		return false
	var p1: Variant = md.get("p1")
	var p2: Variant = md.get("p2")
	if not (p1 is Dictionary and p2 is Dictionary):
		return false
	if bool(p1.get("is_bye", false)) or bool(p2.get("is_bye", false)):
		return false
	md["status"] = "in_progress"
	md["station"] = station
	md["started_at_ms"] = now_ms if now_ms > 0 else Time.get_ticks_msec()
	return true


static func release_match(state: Dictionary, round_idx: int, match_idx: int) -> bool:
	var rounds: Array = state.get("rounds", [])
	if round_idx < 0 or round_idx >= rounds.size():
		return false
	var r_matches: Array = rounds[round_idx]
	if match_idx < 0 or match_idx >= r_matches.size():
		return false
	var md: Dictionary = r_matches[match_idx]
	if get_match_status(md) != "in_progress":
		return false
	md["status"] = "pending"
	md["station"] = ""
	md["started_at_ms"] = 0
	return true


static func release_station_matches(state: Dictionary, station: String) -> int:
	if station.is_empty():
		return 0
	var count := 0
	var rounds: Array = state.get("rounds", [])
	for r in rounds.size():
		var r_matches: Array = rounds[r]
		for m in r_matches.size():
			var md: Dictionary = r_matches[m]
			if get_match_status(md) == "in_progress" and str(md.get("station", "")) == station:
				md["status"] = "pending"
				md["station"] = ""
				md["started_at_ms"] = 0
				count += 1
	return count


static func is_ai_vs_ai(m: Dictionary) -> bool:
	var p1: Variant = m.get("p1")
	var p2: Variant = m.get("p2")
	if not (p1 is Dictionary and p2 is Dictionary):
		return false
	if bool(p1.get("is_bye", false)) or bool(p2.get("is_bye", false)):
		return false
	return bool(p1.get("is_cpu", false)) and bool(p2.get("is_cpu", false))


static func simulate_ai_match(_m: Dictionary) -> int:
	return 1 if (randi() % 2 == 0) else 2


static func record_match_result(state: Dictionary, round_idx: int, match_idx: int,
		winner_side: int, simulated: bool = false) -> void:
	var rounds: Array = state.get("rounds", [])
	if round_idx < 0 or round_idx >= rounds.size():
		return
	var r_matches: Array = rounds[round_idx]
	if match_idx < 0 or match_idx >= r_matches.size():
		return
	var md: Dictionary = r_matches[match_idx]
	if bool(md.get("played", false)):
		return
	var p1: Variant = md.get("p1")
	var p2: Variant = md.get("p2")
	if not (p1 is Dictionary and p2 is Dictionary):
		return

	var win_p: Dictionary = p1 if winner_side == 1 else p2
	var lose_p: Dictionary = p2 if winner_side == 1 else p1
	md["winner"] = win_p
	md["loser"] = lose_p
	md["played"] = true
	md["simulated"] = simulated
	md["status"] = "done"
	md["station"] = ""
	md["started_at_ms"] = 0

	if round_idx + 1 < rounds.size():
		var next_matches: Array = rounds[round_idx + 1]
		var next_idx := match_idx >> 1
		if next_idx >= 0 and next_idx < next_matches.size():
			var nxt: Dictionary = next_matches[next_idx]
			if (match_idx % 2) == 0:
				nxt["p1"] = win_p
			else:
				nxt["p2"] = win_p
			var np1: Variant = nxt.get("p1")
			var np2: Variant = nxt.get("p2")
			if np1 is Dictionary and np2 is Dictionary:
				if bool(np1.get("is_cpu", false)) and not bool(np2.get("is_cpu", false)):
					nxt["p1"] = np2
					nxt["p2"] = np1
	else:
		state["completed"] = true
		state["champion"] = win_p
		state["runner_up"] = lose_p

	var pending := get_next_pending_match(state)
	if not pending.is_empty():
		state["current_round"] = int(pending["round_idx"])
		state["current_match"] = int(pending["match_idx"])
