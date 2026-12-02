extends RefCounted
## Submódulo de utilidades de red IP, descubrimiento UDP y normalización de estado para TournamentLan.


static func ip_priority(addr: String) -> int:
	if addr.begins_with("192.168."):
		if addr.begins_with("192.168.56.") or addr.begins_with("192.168.137."):
			return 3
		return 0
	if addr.begins_with("10."):
		return 1
	if is_rfc1918_172(addr):
		return 2
	return 4


static func get_lan_ipv4_list() -> Array[String]:
	var buckets: Array[Array] = [[], [], [], [], []]
	var seen: Dictionary = {}
	for addr: String in IP.get_local_addresses():
		if addr.contains(":") or addr.begins_with("127.") or addr.begins_with("169.254.") or addr == "0.0.0.0":
			continue
		if seen.has(addr):
			continue
		seen[addr] = true
		buckets[ip_priority(addr)].append(addr)
	var out: Array[String] = []
	for b: Array in buckets:
		for a: Variant in b:
			out.append(str(a))
	return out


static func is_rfc1918_172(addr: String) -> bool:
	if not addr.begins_with("172."):
		return false
	var parts := addr.split(".")
	if parts.size() < 2:
		return false
	var second := int(parts[1])
	return second >= 16 and second <= 31


static func is_local_ip(addr: String) -> bool:
	var a := addr.strip_edges().to_lower()
	if a.is_empty():
		return false
	if a == "127.0.0.1" or a == "localhost" or a == "::1":
		return true
	for local_a: String in IP.get_local_addresses():
		if local_a.to_lower() == a:
			return true
	return false


static func poll_udp_discovery(lan: Node, delta: float) -> void:
	var changed := false
	while lan._udp_listener.get_available_packet_count() > 0:
		var pkt: PackedByteArray = lan._udp_listener.get_packet()
		var sender_ip: String = lan._udp_listener.get_packet_ip()
		var txt := pkt.get_string_from_utf8()
		var parsed: Variant = JSON.parse_string(txt)
		if parsed is Dictionary:
			var d: Dictionary = parsed
			if str(d.get("type", "")) == "room_announce":
				var port := int(d.get("tcp_port", lan.TCP_PORT))
				var ip_str := sender_ip
				if ip_str.is_empty() or ip_str == "0.0.0.0":
					ip_str = str(d.get("host_ip", ""))
				if ip_str.is_empty():
					continue
				var is_loc := is_local_ip(ip_str)
				if is_loc:
					ip_str = "127.0.0.1"
				var hid := str(d.get("host_id", "")).strip_edges()
				var key := ("host:%s" % hid) if not hid.is_empty() else ("%s:%d" % [ip_str, port])
				var prev: Variant = lan.discovered_rooms.get(key)
				if prev is Dictionary and bool((prev as Dictionary).get("is_local", false)) and not is_loc:
					ip_str = "127.0.0.1"
					is_loc = true
				lan.discovered_rooms[key] = {
					"host_id": hid,
					"ip": ip_str,
					"tcp_port": port,
					"room_name": str(d.get("room_name", "Sala Torneo")),
					"host_station": str(d.get("host_station", "Cabina 1")),
					"stations_count": int(d.get("stations_count", 1)),
					"tournament_active": bool(d.get("tournament_active", false)),
					"summary": str(d.get("summary", "Esperando configuración")),
					"is_local": is_loc,
					"last_seen_ms": Time.get_ticks_msec(),
				}
				changed = true
	lan._prune_timer += delta
	if lan._prune_timer >= 0.8:
		lan._prune_timer = 0.0
		var now_ms := Time.get_ticks_msec()
		var stale: Array[String] = []
		for key: String in lan.discovered_rooms:
			var info: Dictionary = lan.discovered_rooms[key]
			if now_ms - int(info.get("last_seen_ms", 0)) > lan.ROOM_TIMEOUT_MS:
				stale.append(key)
		for k: String in stale:
			lan.discovered_rooms.erase(k)
			changed = true
	if changed:
		var list: Array = lan.discovered_rooms.values()
		lan.rooms_updated.emit(list)


static func send_udp_beacon(lan: Node) -> void:
	if lan._udp_beacon == null:
		return
	var summary := GameState.get_active_tournament_summary()
	if summary.is_empty():
		summary = "En inscripción de torneo"
	var payload := {
		"type": "room_announce",
		"host_id": lan._host_id,
		"host_ip": lan.host_ip,
		"tcp_port": lan.tcp_port,
		"room_name": lan.room_name,
		"host_station": lan.station_name,
		"stations_count": 1 + lan.connected_stations.size(),
		"tournament_active": not GameState.tournament_state.is_empty(),
		"summary": summary,
	}
	var bytes := JSON.stringify(payload).to_utf8_buffer()
	lan._udp_beacon.set_dest_address("255.255.255.255", lan.DISCOVERY_PORT)
	lan._udp_beacon.put_packet(bytes)
	var parts: PackedStringArray = lan.host_ip.split(".")
	if parts.size() == 4 and not lan.host_ip.begins_with("127."):
		var bcast := "%s.%s.%s.255" % [parts[0], parts[1], parts[2]]
		lan._udp_beacon.set_dest_address(bcast, lan.DISCOVERY_PORT)
		lan._udp_beacon.put_packet(bytes)
	for p: int in lan.DISCOVERY_FALLBACK_PORTS:
		lan._udp_beacon.set_dest_address("127.0.0.1", p)
		lan._udp_beacon.put_packet(bytes)


static func normalize_state_ints(st: Dictionary) -> Dictionary:
	var out := st.duplicate(true)
	for key: String in ["bracket_size", "human_count", "difficulty", "wins_needed", "current_round", "current_match"]:
		if out.has(key):
			out[key] = int(out[key])
	if out.has("participants") and out["participants"] is Array:
		for p in out["participants"]:
			if p is Dictionary and p.has("id"):
				p["id"] = int(p["id"])
	if out.has("champion") and out["champion"] is Dictionary and (out["champion"] as Dictionary).has("id"):
		out["champion"]["id"] = int(out["champion"]["id"])
	if out.has("runner_up") and out["runner_up"] is Dictionary and (out["runner_up"] as Dictionary).has("id"):
		out["runner_up"]["id"] = int(out["runner_up"]["id"])
	if out.has("rounds") and out["rounds"] is Array:
		for r_arr in out["rounds"]:
			if r_arr is Array:
				for md in r_arr:
					if not (md is Dictionary):
						continue
					for ik: String in ["round_idx", "match_idx", "started_at_ms"]:
						if md.has(ik):
							md[ik] = int(md[ik])
					for slot_k: String in ["p1", "p2", "winner", "loser"]:
						var sv: Variant = md.get(slot_k)
						if sv is Dictionary and (sv as Dictionary).has("id"):
							(sv as Dictionary)["id"] = int((sv as Dictionary)["id"])
	return out
