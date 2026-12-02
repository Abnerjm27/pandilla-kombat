extends Node
## Coordinador de Torneo en Red Local (LAN):
## Host autoritativo (TCPServer + anuncio UDP) y Cabinas / Solo Pantalla TV (StreamPeerTCP + escucha UDP).

enum Role { NONE, HOST, CLIENT }

const DISCOVERY_PORT := 47777
const DISCOVERY_FALLBACK_PORTS: Array[int] = [47777, 47779, 47780, 47781]
const TCP_PORT := 47778
const VIDEO_PORT_OFFSET := 4
const MAX_VIDEO_FRAME_BYTES := 524288
const DISCOVERY_INTERVAL := 1.0
const ROOM_TIMEOUT_MS := 4500
const CONNECT_TIMEOUT_SEC := 6.0

signal state_synced(state: Dictionary)
signal rooms_updated(rooms: Array)
signal stations_changed(stations: Array)
signal match_claim_result(ok: bool, round_idx: int, match_idx: int, reason: String)
signal connection_status_changed(connected: bool, message: String)
signal disconnected_from_host(reason: String)
signal live_matches_changed()
signal live_video_frame_received(key: String, meta: Dictionary, jpg: PackedByteArray)
signal video_ctrl_changed()

var role: int = Role.NONE
var station_name: String = "Cabina 1"
var room_name: String = "Copa del Parche"
var spectator_only: bool = false
var host_ip: String = ""
var tcp_port: int = TCP_PORT
var discovery_port: int = DISCOVERY_PORT
var connected_stations: Array[String] = []
var discovered_rooms: Dictionary = {}
var live_video_frames: Dictionary = {}
var video_stream_active: bool = false
var video_zoom_key: String = ""
var video_viewer_count: int = 0
var active_claimed_round: int = -1
var active_claimed_match: int = -1
var server_clock_offset_ms: int = 0

var _server: TCPServer = null
var _peers: Array[Dictionary] = []
var _client_peer: StreamPeerTCP = null
var _client_buf: String = ""
var _client_connecting: bool = false
var _client_was_connected: bool = false
var _connect_elapsed: float = 0.0

var _video_server: TCPServer = null
var _video_peers: Array[Dictionary] = []
var _video_client_peer: StreamPeerTCP = null
var _video_client_buf: PackedByteArray = PackedByteArray()
var _host_watch_mode: String = ""
var _local_watch_mode: String = ""

var _last_host_ip: String = ""
var _last_tcp_port: int = TCP_PORT
var _last_station_name: String = "Cabina 2"
var _last_spectator_only: bool = false
var _host_id: String = ""

var _udp_beacon: PacketPeerUDP = null
var _udp_listener: PacketPeerUDP = null
var _udp_enabled: bool = false
var _beacon_timer: float = 0.0
var _prune_timer: float = 0.0


func _ready() -> void:
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		stop_all()


func _exit_tree() -> void:
	stop_all()


func is_lan_active() -> bool:
	return role != Role.NONE


func is_host() -> bool:
	return role == Role.HOST


func is_client() -> bool:
	return role == Role.CLIENT


func get_local_ipv4() -> String:
	var candidates := IP.get_local_addresses()
	for addr: String in candidates:
		if addr.contains(":") or addr.begins_with("127.") or addr.begins_with("169.254."):
			continue
		if addr.begins_with("192.168.") or addr.begins_with("10.") or _is_rfc1918_172(addr):
			return addr
	for addr: String in candidates:
		if not addr.contains(":") and not addr.begins_with("127."):
			return addr
	return "127.0.0.1"


func _is_rfc1918_172(addr: String) -> bool:
	if not addr.begins_with("172."):
		return false
	var parts := addr.split(".")
	if parts.size() < 2:
		return false
	var second := int(parts[1])
	return second >= 16 and second <= 31


func get_server_now_ms() -> int:
	if role == Role.CLIENT:
		return maxi(1, Time.get_ticks_msec() + server_clock_offset_ms)
	return maxi(1, Time.get_ticks_msec())


func get_all_station_names() -> Array[String]:
	var out: Array[String] = []
	if role == Role.HOST:
		out.append(station_name)
		for st_nm: String in connected_stations:
			if not (st_nm in out):
				out.append(st_nm)
	elif role == Role.CLIENT:
		for st_nm: String in connected_stations:
			out.append(st_nm)
		if not station_name.is_empty() and not (station_name in out):
			out.append(station_name)
	return out


func _is_local_ip(addr: String) -> bool:
	var a := addr.strip_edges().to_lower()
	if a.is_empty():
		return false
	if a == "127.0.0.1" or a == "localhost" or a == "::1":
		return true
	for local_a: String in IP.get_local_addresses():
		if local_a.to_lower() == a:
			return true
	return false


func start_host(p_station_name: String = "Cabina 1", p_tcp_port: int = TCP_PORT, p_enable_udp: bool = true, p_room_name: String = "Copa del Parche") -> Error:
	stop_all()
	_host_id = "%d_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec(), randi()]
	station_name = p_station_name.strip_edges()
	if station_name.is_empty():
		station_name = "Cabina 1"
	room_name = p_room_name.strip_edges()
	if room_name.is_empty():
		room_name = "Torneo de %s" % station_name
	spectator_only = false
	tcp_port = p_tcp_port
	host_ip = get_local_ipv4()

	_server = TCPServer.new()
	var err := _server.listen(tcp_port, "0.0.0.0")
	if err != OK:
		_server = null
		connection_status_changed.emit(false, "No se pudo abrir el puerto TCP %d (error %d)." % [tcp_port, err])
		return err

	_video_server = TCPServer.new()
	var verr := _video_server.listen(tcp_port + VIDEO_PORT_OFFSET, "0.0.0.0")
	if verr != OK:
		_video_server = null

	role = Role.HOST
	connected_stations.clear()
	_host_watch_mode = ""
	_local_watch_mode = ""
	_recompute_video_ctrl(false)
	_udp_enabled = p_enable_udp
	if _udp_enabled:
		_udp_beacon = PacketPeerUDP.new()
		_udp_beacon.set_broadcast_enabled(true)
		_udp_beacon.set_dest_address("255.255.255.255", discovery_port)
		_beacon_timer = 0.0
		_send_udp_beacon()

	connection_status_changed.emit(true, "Host LAN activo en %s:%d" % [host_ip, tcp_port])
	stations_changed.emit(connected_stations.duplicate())
	return OK


func start_discovery(p_discovery_port: int = DISCOVERY_PORT) -> Error:
	stop_discovery()
	discovered_rooms.clear()
	var ports_to_try: Array[int] = [p_discovery_port]
	for p: int in DISCOVERY_FALLBACK_PORTS:
		if not (p in ports_to_try):
			ports_to_try.append(p)
	var last_err := ERR_CANT_OPEN
	for p: int in ports_to_try:
		var udp := PacketPeerUDP.new()
		var err := udp.bind(p)
		if err == OK:
			_udp_listener = udp
			discovery_port = p
			rooms_updated.emit([])
			return OK
		udp.close()
		last_err = err
	return last_err


func stop_discovery() -> void:
	if _udp_listener != null:
		_udp_listener.close()
		_udp_listener = null
	discovered_rooms.clear()


func connect_to_host(ip: String, p_station_name: String = "Cabina 2", p_spectator: bool = false, p_tcp_port: int = TCP_PORT) -> Error:
	var target_ip := ip.strip_edges()
	if target_ip.is_empty():
		connection_status_changed.emit(false, "Ingresa la IP del Host.")
		return ERR_INVALID_PARAMETER
	if _is_local_ip(target_ip):
		target_ip = "127.0.0.1"
	stop_all()
	station_name = p_station_name.strip_edges()
	if station_name.is_empty():
		station_name = "TV Espectador" if p_spectator else "Cabina 2"
	spectator_only = p_spectator
	host_ip = target_ip
	tcp_port = p_tcp_port
	_last_host_ip = host_ip
	_last_tcp_port = tcp_port
	_last_station_name = station_name
	_last_spectator_only = spectator_only

	_client_peer = StreamPeerTCP.new()
	var err := _client_peer.connect_to_host(host_ip, tcp_port)
	if err != OK:
		_client_peer = null
		connection_status_changed.emit(false, "No se pudo conectar a %s:%d" % [host_ip, tcp_port])
		return err

	_video_client_peer = StreamPeerTCP.new()
	var verr := _video_client_peer.connect_to_host(host_ip, tcp_port + VIDEO_PORT_OFFSET)
	if verr != OK:
		_video_client_peer = null
	_video_client_buf.clear()

	role = Role.CLIENT
	_client_buf = ""
	_client_connecting = true
	_client_was_connected = false
	_connect_elapsed = 0.0
	connection_status_changed.emit(false, "Conectando a %s:%d..." % [host_ip, tcp_port])
	return OK


func reconnect_last_host() -> Error:
	if _last_host_ip.is_empty():
		return ERR_UNCONFIGURED
	return connect_to_host(_last_host_ip, _last_station_name, _last_spectator_only, _last_tcp_port)


func stop_all() -> void:
	stop_discovery()
	if _udp_beacon != null:
		_udp_beacon.close()
		_udp_beacon = null
	_udp_enabled = false
	for p_dict: Dictionary in _peers:
		var sp: StreamPeerTCP = p_dict.get("peer")
		if sp != null:
			sp.disconnect_from_host()
	_peers.clear()
	if _server != null:
		_server.stop()
		_server = null
	for vp_dict: Dictionary in _video_peers:
		var vsp: StreamPeerTCP = vp_dict.get("peer")
		if vsp != null:
			vsp.disconnect_from_host()
	_video_peers.clear()
	if _video_server != null:
		_video_server.stop()
		_video_server = null
	if _client_peer != null:
		_client_peer.disconnect_from_host()
		_client_peer = null
	if _video_client_peer != null:
		_video_client_peer.disconnect_from_host()
		_video_client_peer = null
	_client_buf = ""
	_video_client_buf.clear()
	_client_connecting = false
	_client_was_connected = false
	_host_watch_mode = ""
	_local_watch_mode = ""
	video_stream_active = false
	video_zoom_key = ""
	video_viewer_count = 0
	connected_stations.clear()
	live_video_frames.clear()
	active_claimed_round = -1
	active_claimed_match = -1
	server_clock_offset_ms = 0
	spectator_only = false
	_host_id = ""
	role = Role.NONE
	live_matches_changed.emit()
	video_ctrl_changed.emit()


func broadcast_state() -> void:
	if role != Role.HOST:
		return
	var msg := {
		"type": "state",
		"room_name": room_name,
		"state": GameState.tournament_state,
		"stations": get_all_station_names(),
		"server_now_ms": Time.get_ticks_msec(),
		"video_ctrl": _build_video_ctrl_dict(),
	}
	for p_dict: Dictionary in _peers:
		if not str(p_dict.get("station", "")).is_empty():
			_send_json(p_dict.get("peer") as StreamPeerTCP, msg)


func host_claim_match(round_idx: int, match_idx: int) -> bool:
	if role != Role.HOST:
		return false
	var ok := TournamentData.claim_match(GameState.tournament_state, round_idx, match_idx, station_name, Time.get_ticks_msec())
	if ok:
		active_claimed_round = round_idx
		active_claimed_match = match_idx
		broadcast_state()
		state_synced.emit(GameState.tournament_state)
	return ok


func host_release_match(round_idx: int, match_idx: int) -> bool:
	if role != Role.HOST:
		return false
	var ok := TournamentData.release_match(GameState.tournament_state, round_idx, match_idx)
	if ok:
		_erase_live_match(round_idx, match_idx)
		if active_claimed_round == round_idx and active_claimed_match == match_idx:
			active_claimed_round = -1
			active_claimed_match = -1
		broadcast_state()
		state_synced.emit(GameState.tournament_state)
	return ok


func host_record_result(round_idx: int, match_idx: int, winner_side: int) -> void:
	if role != Role.HOST:
		return
	GameState.record_tournament_match_result_at(round_idx, match_idx, winner_side)
	_erase_live_match(round_idx, match_idx)
	if active_claimed_round == round_idx and active_claimed_match == match_idx:
		active_claimed_round = -1
		active_claimed_match = -1
	broadcast_state()
	state_synced.emit(GameState.tournament_state)


func set_watch_mode(mode: String) -> void:
	_local_watch_mode = mode
	if role == Role.HOST:
		_host_watch_mode = mode
		_recompute_video_ctrl(true)
	elif role == Role.CLIENT and _client_peer != null:
		_send_json(_client_peer, {"type": "watch", "mode": mode})


func get_capture_profile_for_match(key: String) -> Dictionary:
	if role == Role.NONE or not video_stream_active:
		return {"enabled": false}
	if video_zoom_key == key:
		return {"enabled": true, "width": 640, "height": 360, "fps": 24.0, "quality": 0.66}
	if video_zoom_key.is_empty() or video_viewer_count > 1:
		return {"enabled": true, "width": 480, "height": 270, "fps": 18.0, "quality": 0.58}
	return {"enabled": false}


func send_video_frame(meta: Dictionary, jpg: PackedByteArray) -> void:
	if role == Role.NONE or jpg.is_empty():
		return
	var key := str(meta.get("key", ""))
	if key.is_empty():
		return
	var pkt := pack_video_packet(meta, jpg)
	if role == Role.HOST:
		live_video_frames[key] = {"meta": meta, "jpg": jpg}
		live_video_frame_received.emit(key, meta, jpg)
		_relay_video_packet(pkt, {})
	elif role == Role.CLIENT and _video_client_peer != null:
		_video_client_peer.poll()
		if _video_client_peer.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			_video_client_peer.put_data(pkt)


static func pack_video_packet(meta: Dictionary, jpg: PackedByteArray) -> PackedByteArray:
	var meta_bytes := JSON.stringify(meta).to_utf8_buffer()
	var meta_len := meta_bytes.size()
	var payload_len := 2 + meta_len + jpg.size()
	var hdr := PackedByteArray()
	hdr.resize(6)
	hdr.encode_u32(0, payload_len)
	hdr.encode_u16(4, meta_len)
	hdr.append_array(meta_bytes)
	hdr.append_array(jpg)
	return hdr


func request_claim_match(round_idx: int, match_idx: int) -> void:
	if role != Role.CLIENT or _client_peer == null or spectator_only:
		match_claim_result.emit(false, round_idx, match_idx, "Solo disponible para cabinas jugadoras conectadas.")
		return
	_send_json(_client_peer, {
		"type": "claim",
		"round_idx": round_idx,
		"match_idx": match_idx,
		"station": station_name,
	})


func request_release_match(round_idx: int, match_idx: int) -> void:
	if role != Role.CLIENT or _client_peer == null:
		return
	if active_claimed_round == round_idx and active_claimed_match == match_idx:
		active_claimed_round = -1
		active_claimed_match = -1
	_send_json(_client_peer, {
		"type": "release",
		"round_idx": round_idx,
		"match_idx": match_idx,
		"station": station_name,
	})


func report_match_result(round_idx: int, match_idx: int, winner_side: int) -> void:
	if role != Role.CLIENT or _client_peer == null:
		return
	if active_claimed_round == round_idx and active_claimed_match == match_idx:
		active_claimed_round = -1
		active_claimed_match = -1
	_send_json(_client_peer, {
		"type": "result",
		"round_idx": round_idx,
		"match_idx": match_idx,
		"winner_side": winner_side,
		"station": station_name,
	})


func _process(delta: float) -> void:
	if _udp_listener != null:
		_poll_udp_discovery(delta)
	if role == Role.HOST:
		_poll_host(delta)
		_poll_video_host()
	elif role == Role.CLIENT:
		_poll_client(delta)
		_poll_video_client()


func _poll_udp_discovery(delta: float) -> void:
	var changed := false
	while _udp_listener.get_available_packet_count() > 0:
		var pkt := _udp_listener.get_packet()
		var sender_ip := _udp_listener.get_packet_ip()
		var txt := pkt.get_string_from_utf8()
		var parsed: Variant = JSON.parse_string(txt)
		if parsed is Dictionary:
			var d: Dictionary = parsed
			if str(d.get("type", "")) == "room_announce":
				var port := int(d.get("tcp_port", TCP_PORT))
				var ip_str := sender_ip
				if ip_str.is_empty() or ip_str == "0.0.0.0":
					ip_str = str(d.get("host_ip", ""))
				if ip_str.is_empty():
					continue
				var is_loc := _is_local_ip(ip_str)
				if is_loc:
					ip_str = "127.0.0.1"
				var hid := str(d.get("host_id", "")).strip_edges()
				var key := ("host:%s" % hid) if not hid.is_empty() else ("%s:%d" % [ip_str, port])
				var prev: Variant = discovered_rooms.get(key)
				if prev is Dictionary and bool((prev as Dictionary).get("is_local", false)) and not is_loc:
					ip_str = "127.0.0.1"
					is_loc = true
				discovered_rooms[key] = {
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
	_prune_timer += delta
	if _prune_timer >= 0.8:
		_prune_timer = 0.0
		var now_ms := Time.get_ticks_msec()
		var stale: Array[String] = []
		for key: String in discovered_rooms:
			var info: Dictionary = discovered_rooms[key]
			if now_ms - int(info.get("last_seen_ms", 0)) > ROOM_TIMEOUT_MS:
				stale.append(key)
		for k: String in stale:
			discovered_rooms.erase(k)
			changed = true
	if changed:
		var list: Array = discovered_rooms.values()
		rooms_updated.emit(list)


func _send_udp_beacon() -> void:
	if _udp_beacon == null:
		return
	var summary := GameState.get_active_tournament_summary()
	if summary.is_empty():
		summary = "En inscripción de torneo"
	var payload := {
		"type": "room_announce",
		"host_id": _host_id,
		"host_ip": host_ip,
		"tcp_port": tcp_port,
		"room_name": room_name,
		"host_station": station_name,
		"stations_count": 1 + connected_stations.size(),
		"tournament_active": not GameState.tournament_state.is_empty(),
		"summary": summary,
	}
	var bytes := JSON.stringify(payload).to_utf8_buffer()
	_udp_beacon.set_dest_address("255.255.255.255", DISCOVERY_PORT)
	_udp_beacon.put_packet(bytes)
	var parts := host_ip.split(".")
	if parts.size() == 4 and not host_ip.begins_with("127."):
		var bcast := "%s.%s.%s.255" % [parts[0], parts[1], parts[2]]
		_udp_beacon.set_dest_address(bcast, DISCOVERY_PORT)
		_udp_beacon.put_packet(bytes)
	for p: int in DISCOVERY_FALLBACK_PORTS:
		_udp_beacon.set_dest_address("127.0.0.1", p)
		_udp_beacon.put_packet(bytes)


func _poll_host(delta: float) -> void:
	if _server == null:
		return
	if _udp_enabled and _udp_beacon != null:
		_beacon_timer += delta
		if _beacon_timer >= DISCOVERY_INTERVAL:
			_beacon_timer = 0.0
			_send_udp_beacon()

	while _server.is_connection_available():
		var peer := _server.take_connection()
		if peer != null:
			peer.set_no_delay(true)
			_peers.append({
				"peer": peer,
				"buf": "",
				"station": "",
				"spectator": false,
				"watch_mode": "",
			})

	var removed_any := false
	var released_any := false
	for i in range(_peers.size() - 1, -1, -1):
		var p_dict: Dictionary = _peers[i]
		var sp: StreamPeerTCP = p_dict["peer"]
		sp.poll()
		var st := sp.get_status()
		if st == StreamPeerTCP.STATUS_ERROR or st == StreamPeerTCP.STATUS_NONE:
			var lost_station := str(p_dict.get("station", ""))
			_peers.remove_at(i)
			removed_any = true
			if not lost_station.is_empty() and not GameState.tournament_state.is_empty():
				if TournamentData.release_station_matches(GameState.tournament_state, lost_station) > 0:
					released_any = true
			continue
		if st == StreamPeerTCP.STATUS_CONNECTED:
			var avail := sp.get_available_bytes()
			if avail > 0:
				var res := sp.get_partial_data(avail)
				if int(res[0]) == OK:
					var chunk: PackedByteArray = res[1]
					p_dict["buf"] = str(p_dict["buf"]) + chunk.get_string_from_utf8()
					_drain_peer_lines(p_dict)

	if removed_any:
		_rebuild_connected_stations()
		_recompute_video_ctrl(true)
		if released_any:
			_prune_live_matches_against_state()
			GameState.save_active_tournament()
			broadcast_state()
			state_synced.emit(GameState.tournament_state)
		else:
			broadcast_state()


func _drain_peer_lines(p_dict: Dictionary) -> void:
	var buf := str(p_dict["buf"])
	while buf.contains("\n"):
		var nl := buf.find("\n")
		var line := buf.substr(0, nl).strip_edges()
		buf = buf.substr(nl + 1)
		if line.is_empty():
			continue
		var parsed: Variant = JSON.parse_string(line)
		if parsed is Dictionary:
			_handle_host_message(p_dict, parsed as Dictionary)
	p_dict["buf"] = buf


func _unique_station_name(desired: String, ignore_peer: Dictionary) -> String:
	var base := desired.strip_edges()
	if base.is_empty():
		base = "Cabina"
	var existing: Array[String] = [station_name]
	for pd: Dictionary in _peers:
		if pd == ignore_peer:
			continue
		var s := str(pd.get("station", ""))
		if not s.is_empty():
			existing.append(s)
	if not (base in existing):
		return base
	var n := 2
	while ("%s (%d)" % [base, n]) in existing:
		n += 1
	return "%s (%d)" % [base, n]


func _rebuild_connected_stations() -> void:
	connected_stations.clear()
	for pd: Dictionary in _peers:
		var s := str(pd.get("station", ""))
		if not s.is_empty():
			connected_stations.append(s)
	stations_changed.emit(connected_stations.duplicate())


func _handle_host_message(p_dict: Dictionary, msg: Dictionary) -> void:
	var sp: StreamPeerTCP = p_dict.get("peer")
	var mtype := str(msg.get("type", ""))
	if mtype == "hello":
		var is_spec := bool(msg.get("spectator", false))
		var req_name := str(msg.get("station", "Cabina 2"))
		var assigned := _unique_station_name(req_name, p_dict)
		p_dict["station"] = assigned
		p_dict["spectator"] = is_spec
		_rebuild_connected_stations()
		_send_json(sp, {
			"type": "welcome",
			"room_name": room_name,
			"station": assigned,
			"spectator": is_spec,
			"state": GameState.tournament_state,
			"stations": get_all_station_names(),
			"server_now_ms": Time.get_ticks_msec(),
			"video_ctrl": _build_video_ctrl_dict(),
		})
		broadcast_state()
		return

	if mtype == "claim":
		if bool(p_dict.get("spectator", false)):
			_send_json(sp, {
				"type": "claim_result",
				"ok": false,
				"round_idx": int(msg.get("round_idx", -1)),
				"match_idx": int(msg.get("match_idx", -1)),
				"reason": "Modo Solo Pantalla no puede iniciar combates.",
			})
			return
		var r_idx := int(msg.get("round_idx", -1))
		var m_idx := int(msg.get("match_idx", -1))
		var st_nm := str(p_dict.get("station", str(msg.get("station", "Cabina"))))
		var ok := TournamentData.claim_match(GameState.tournament_state, r_idx, m_idx, st_nm, Time.get_ticks_msec())
		_send_json(sp, {
			"type": "claim_result",
			"ok": ok,
			"round_idx": r_idx,
			"match_idx": m_idx,
			"reason": "" if ok else "Ese duelo ya fue tomado o terminó.",
		})
		if ok:
			broadcast_state()
			state_synced.emit(GameState.tournament_state)
		return

	if mtype == "release":
		var r_idx := int(msg.get("round_idx", -1))
		var m_idx := int(msg.get("match_idx", -1))
		if TournamentData.release_match(GameState.tournament_state, r_idx, m_idx):
			_erase_live_match(r_idx, m_idx)
			broadcast_state()
			state_synced.emit(GameState.tournament_state)
		return

	if mtype == "result":
		var r_idx := int(msg.get("round_idx", -1))
		var m_idx := int(msg.get("match_idx", -1))
		var winner_side := int(msg.get("winner_side", 1))
		GameState.record_tournament_match_result_at(r_idx, m_idx, winner_side)
		_erase_live_match(r_idx, m_idx)
		broadcast_state()
		state_synced.emit(GameState.tournament_state)
		return

	if mtype == "watch":
		p_dict["watch_mode"] = str(msg.get("mode", ""))
		_recompute_video_ctrl(true)
		return


func _poll_client(delta: float) -> void:
	if _client_peer == null:
		return
	_client_peer.poll()
	var st := _client_peer.get_status()
	if st == StreamPeerTCP.STATUS_CONNECTING:
		_connect_elapsed += delta
		if _connect_elapsed >= CONNECT_TIMEOUT_SEC:
			var target := "%s:%d" % [host_ip, tcp_port]
			stop_all()
			connection_status_changed.emit(false, "Tiempo agotado al conectar a %s (revisa IP o Firewall)." % target)
		return
	if st == StreamPeerTCP.STATUS_CONNECTED:
		if _client_connecting:
			_client_connecting = false
			_client_was_connected = true
			_send_json(_client_peer, {
				"type": "hello",
				"station": station_name,
				"spectator": spectator_only,
			})
			if not _local_watch_mode.is_empty():
				_send_json(_client_peer, {"type": "watch", "mode": _local_watch_mode})
			connection_status_changed.emit(true, "Conectado a Host %s" % host_ip)
		var avail := _client_peer.get_available_bytes()
		if avail > 0:
			var res := _client_peer.get_partial_data(avail)
			if int(res[0]) == OK:
				var chunk: PackedByteArray = res[1]
				_client_buf += chunk.get_string_from_utf8()
				_drain_client_lines()
		return

	# STATUS_NONE or STATUS_ERROR
	var was_conn := _client_was_connected
	stop_all()
	if was_conn:
		connection_status_changed.emit(false, "Se perdió la conexión con el Host.")
		disconnected_from_host.emit("Se perdió la conexión con el Host.")
	else:
		connection_status_changed.emit(false, "No se pudo conectar al Host %s:%d" % [host_ip, tcp_port])


func _drain_client_lines() -> void:
	while _client_buf.contains("\n"):
		var nl := _client_buf.find("\n")
		var line := _client_buf.substr(0, nl).strip_edges()
		_client_buf = _client_buf.substr(nl + 1)
		if line.is_empty():
			continue
		var parsed: Variant = JSON.parse_string(line)
		if parsed is Dictionary:
			_handle_client_message(parsed as Dictionary)


func _handle_client_message(msg: Dictionary) -> void:
	var mtype := str(msg.get("type", ""))
	if mtype == "welcome":
		var assigned := str(msg.get("station", station_name))
		if not assigned.is_empty():
			station_name = assigned
		_apply_synced_state(msg)
		return
	if mtype == "state":
		_apply_synced_state(msg)
		return
	if mtype == "video_ctrl":
		_apply_video_ctrl_dict(msg)
		return
	if mtype == "claim_result":
		var ok := bool(msg.get("ok", false))
		var r_idx := int(msg.get("round_idx", -1))
		var m_idx := int(msg.get("match_idx", -1))
		var reason := str(msg.get("reason", ""))
		if ok:
			active_claimed_round = r_idx
			active_claimed_match = m_idx
		match_claim_result.emit(ok, r_idx, m_idx, reason)


func _apply_synced_state(msg: Dictionary) -> void:
	if msg.has("room_name"):
		var rn := str(msg.get("room_name", "")).strip_edges()
		if not rn.is_empty():
			room_name = rn
	if msg.has("server_now_ms"):
		server_clock_offset_ms = int(msg.get("server_now_ms", 0)) - Time.get_ticks_msec()
	if msg.has("video_ctrl") and msg["video_ctrl"] is Dictionary:
		_apply_video_ctrl_dict(msg["video_ctrl"] as Dictionary)
	var sts: Variant = msg.get("stations", [])
	if sts is Array:
		var new_sts: Array[String] = []
		for item in sts:
			new_sts.append(str(item))
		connected_stations = new_sts
		stations_changed.emit(connected_stations.duplicate())
	var raw_state: Variant = msg.get("state", {})
	if raw_state is Dictionary and not (raw_state as Dictionary).is_empty():
		var norm := _normalize_state_ints(raw_state as Dictionary)
		GameState.tournament_state = norm
		GameState.tournament_wins_needed = clampi(int(norm.get("wins_needed", 2)), 1, 2)
		GameState.tournament_mode = true
		_prune_live_matches_against_state()
		state_synced.emit(norm)
	else:
		live_video_frames.clear()
		live_matches_changed.emit()
		state_synced.emit({})


func _build_video_ctrl_dict() -> Dictionary:
	return {
		"type": "video_ctrl",
		"active": video_stream_active,
		"zoom_key": video_zoom_key,
		"viewers": video_viewer_count,
	}


func _apply_video_ctrl_dict(d: Dictionary) -> void:
	var act := bool(d.get("active", false))
	var zkey := str(d.get("zoom_key", ""))
	var vcnt := int(d.get("viewers", 0))
	if act == video_stream_active and zkey == video_zoom_key and vcnt == video_viewer_count:
		return
	video_stream_active = act
	video_zoom_key = zkey
	video_viewer_count = vcnt
	video_ctrl_changed.emit()


func _recompute_video_ctrl(broadcast: bool) -> void:
	if role != Role.HOST:
		return
	var modes: Array[String] = []
	if not _host_watch_mode.is_empty():
		modes.append(_host_watch_mode)
	for pd: Dictionary in _peers:
		if not str(pd.get("station", "")).is_empty():
			var wm := str(pd.get("watch_mode", ""))
			if not wm.is_empty():
				modes.append(wm)
	var vcnt := modes.size()
	var act := vcnt > 0
	var zkey := ""
	if vcnt == 1 and modes[0].begins_with("zoom:"):
		zkey = modes[0].substr(5)
	var changed := (act != video_stream_active) or (zkey != video_zoom_key) or (vcnt != video_viewer_count)
	video_stream_active = act
	video_zoom_key = zkey
	video_viewer_count = vcnt
	if changed:
		video_ctrl_changed.emit()
		if broadcast:
			var ctrl_msg := _build_video_ctrl_dict()
			for pd: Dictionary in _peers:
				if not str(pd.get("station", "")).is_empty():
					_send_json(pd.get("peer") as StreamPeerTCP, ctrl_msg)


func _poll_video_host() -> void:
	if _video_server == null:
		return
	while _video_server.is_connection_available():
		var vp := _video_server.take_connection()
		if vp != null:
			vp.set_no_delay(true)
			_video_peers.append({"peer": vp, "buf": PackedByteArray()})
	for i in range(_video_peers.size() - 1, -1, -1):
		var vdict: Dictionary = _video_peers[i]
		var vp: StreamPeerTCP = vdict["peer"]
		vp.poll()
		var vst := vp.get_status()
		if vst == StreamPeerTCP.STATUS_ERROR or vst == StreamPeerTCP.STATUS_NONE:
			_video_peers.remove_at(i)
			continue
		if vst == StreamPeerTCP.STATUS_CONNECTED:
			var avail := vp.get_available_bytes()
			if avail > 0:
				var res := vp.get_partial_data(avail)
				if int(res[0]) == OK:
					var buf: PackedByteArray = vdict["buf"]
					buf.append_array(res[1] as PackedByteArray)
					var consumed := _drain_video_packets(buf)
					vdict["buf"] = consumed["buf"]
					var pkts: Array = consumed["packets"]
					var latest_by_key: Dictionary = {}
					for pkt_dict: Dictionary in pkts:
						var key := str(pkt_dict["meta"].get("key", ""))
						if not key.is_empty():
							latest_by_key[key] = pkt_dict
					for key: String in latest_by_key:
						var entry: Dictionary = latest_by_key[key]
						var meta: Dictionary = entry["meta"]
						var jpg: PackedByteArray = entry["jpg"]
						live_video_frames[key] = {"meta": meta, "jpg": jpg}
						live_video_frame_received.emit(key, meta, jpg)
						_relay_video_packet(entry["raw"] as PackedByteArray, vdict)


func _poll_video_client() -> void:
	if _video_client_peer == null:
		return
	_video_client_peer.poll()
	var vst := _video_client_peer.get_status()
	if vst == StreamPeerTCP.STATUS_NONE or vst == StreamPeerTCP.STATUS_ERROR:
		_video_client_peer = null
		_video_client_buf.clear()
		return
	if vst == StreamPeerTCP.STATUS_CONNECTED:
		var avail := _video_client_peer.get_available_bytes()
		if avail > 0:
			var res := _video_client_peer.get_partial_data(avail)
			if int(res[0]) == OK:
				_video_client_buf.append_array(res[1] as PackedByteArray)
				var consumed := _drain_video_packets(_video_client_buf)
				_video_client_buf = consumed["buf"]
				var pkts: Array = consumed["packets"]
				var latest_by_key: Dictionary = {}
				for pkt_dict: Dictionary in pkts:
					var key := str(pkt_dict["meta"].get("key", ""))
					if not key.is_empty():
						latest_by_key[key] = pkt_dict
				for key: String in latest_by_key:
					var entry: Dictionary = latest_by_key[key]
					var meta: Dictionary = entry["meta"]
					var jpg: PackedByteArray = entry["jpg"]
					live_video_frames[key] = {"meta": meta, "jpg": jpg}
					live_video_frame_received.emit(key, meta, jpg)


func _drain_video_packets(buf: PackedByteArray) -> Dictionary:
	var packets: Array[Dictionary] = []
	var cur := buf
	while cur.size() >= 4:
		var total_len := cur.decode_u32(0)
		if total_len < 2 or total_len > MAX_VIDEO_FRAME_BYTES:
			cur = PackedByteArray()
			break
		if cur.size() < 4 + total_len:
			break
		var meta_len := cur.decode_u16(4)
		if 2 + meta_len > total_len:
			cur = cur.slice(4 + total_len)
			continue
		var meta_bytes := cur.slice(6, 6 + meta_len)
		var jpg := cur.slice(6 + meta_len, 4 + total_len)
		var raw := cur.slice(0, 4 + total_len)
		cur = cur.slice(4 + total_len)
		var parsed: Variant = JSON.parse_string(meta_bytes.get_string_from_utf8())
		if parsed is Dictionary:
			packets.append({"meta": parsed as Dictionary, "jpg": jpg, "raw": raw})
	return {"buf": cur, "packets": packets}


func _relay_video_packet(raw_pkt: PackedByteArray, ignore_peer: Dictionary) -> void:
	if role != Role.HOST or raw_pkt.is_empty():
		return
	for vp_dict: Dictionary in _video_peers:
		if vp_dict == ignore_peer:
			continue
		var vp: StreamPeerTCP = vp_dict.get("peer")
		if vp != null:
			vp.poll()
			if vp.get_status() == StreamPeerTCP.STATUS_CONNECTED:
				vp.put_data(raw_pkt)


func _erase_live_match(round_idx: int, match_idx: int) -> void:
	var key := "%d_%d" % [round_idx, match_idx]
	if live_video_frames.has(key):
		live_video_frames.erase(key)
		live_matches_changed.emit()


func _prune_live_matches_against_state() -> void:
	if live_video_frames.is_empty():
		return
	var active_keys := {}
	for item: Dictionary in TournamentData.get_in_progress_matches(GameState.tournament_state):
		active_keys["%d_%d" % [int(item["round_idx"]), int(item["match_idx"])]] = true
	var to_del: Array[String] = []
	for k: String in live_video_frames:
		if not active_keys.has(k):
			to_del.append(k)
	if not to_del.is_empty():
		for k: String in to_del:
			live_video_frames.erase(k)
		live_matches_changed.emit()


func _send_json(sp: StreamPeerTCP, payload: Dictionary) -> void:
	if sp == null:
		return
	sp.poll()
	if sp.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		return
	var line := JSON.stringify(payload) + "\n"
	sp.put_data(line.to_utf8_buffer())


static func _normalize_state_ints(st: Dictionary) -> Dictionary:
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
