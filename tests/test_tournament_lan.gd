extends SceneTree
## Pruebas automatizadas del Modo Torneo LAN (llaves en paralelo, reserva atómica, TCP loopback y modo Solo Pantalla TV).

var _fail := 0
const TEST_PORT := 47878


func _check(cond: bool, msg: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + msg)
	if not cond:
		_fail += 1


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _wait_for_msgs(sp: StreamPeerTCP, buf_ref: Array, min_count: int = 1, max_frames: int = 30) -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	for _i in max_frames:
		var got := _pump_tcp_msgs(sp, buf_ref)
		all.append_array(got)
		if all.size() >= min_count:
			break
		await process_frame
	return all


func _initialize() -> void:
	create_timer(45.0).timeout.connect(func() -> void:
		push_error("test_tournament_lan timeout")
		quit(1))
	_run()


func _make_humans(cnt: int) -> Array:
	var out: Array = []
	var chars := Roster.get_all()
	for i in cnt:
		var c: CharacterData = chars[i % chars.size()]
		out.append({"name": "Player%d" % (i + 1), "char_id": c.id})
	return out


func _send_tcp_json(sp: StreamPeerTCP, msg: Dictionary) -> void:
	sp.put_data((JSON.stringify(msg) + "\n").to_utf8_buffer())


func _pump_tcp_msgs(sp: StreamPeerTCP, buf_ref: Array) -> Array[Dictionary]:
	sp.poll()
	var out: Array[Dictionary] = []
	var avail := sp.get_available_bytes()
	if avail > 0:
		var res := sp.get_partial_data(avail)
		if int(res[0]) == OK:
			buf_ref[0] = str(buf_ref[0]) + (res[1] as PackedByteArray).get_string_from_utf8()
	var b := str(buf_ref[0])
	while b.contains("\n"):
		var nl := b.find("\n")
		var line := b.substr(0, nl).strip_edges()
		b = b.substr(nl + 1)
		if not line.is_empty():
			var p: Variant = JSON.parse_string(line)
			if p is Dictionary:
				out.append(p as Dictionary)
	buf_ref[0] = b
	return out


func _run() -> void:
	var gs := root.get_node("GameState")
	var lan := root.get_node("TournamentLan")
	gs.reset_tournament()
	lan.stop_all()

	# 1. Lógica pura de llaves en paralelo
	var st8 := TournamentData.build_tournament(_make_humans(8), 8, 2, 1, "", false, false)
	var avail8 := TournamentData.get_available_matches(st8)
	_check(avail8.size() == 4, "Torneo 8J inicia con 4 duelos disponibles en paralelo (got %d)" % avail8.size())

	_check(TournamentData.claim_match(st8, 0, 0, "Cabina 1", 1000), "Cabina 1 reclama (0,0)")
	_check(not TournamentData.claim_match(st8, 0, 0, "Cabina 2", 1005), "Cabina 2 rechazada al intentar doble reclamo en (0,0)")
	_check(TournamentData.claim_match(st8, 0, 1, "Cabina 2", 1010), "Cabina 2 reclama (0,1) en paralelo")
	_check(TournamentData.get_available_matches(st8).size() == 2, "Quedan 2 duelos libres mientras (0,0) y (0,1) están en juego")
	_check(TournamentData.get_in_progress_matches(st8).size() == 2, "get_in_progress_matches reporta 2 duelos activos")

	# Avance asíncrono por llave: terminan QF1 y QF2 -> SF1 debe desbloquearse aunque QF3/QF4 sigan pendientes
	TournamentData.record_match_result(st8, 0, 0, 1, false)
	TournamentData.record_match_result(st8, 0, 1, 2, false)
	var avail_async := TournamentData.get_available_matches(st8)
	var has_sf1 := false
	for item: Dictionary in avail_async:
		if int(item["round_idx"]) == 1 and int(item["match_idx"]) == 0:
			has_sf1 = true
			break
	_check(has_sf1, "Semifinal 1 (1,0) se desbloquea apenas terminan (0,0) y (0,1) sin esperar QF3/QF4")

	# Liberación manual y por desconexión de cabina
	_check(TournamentData.claim_match(st8, 0, 2, "Cabina 3", 2000), "Cabina 3 reclama (0,2)")
	_check(TournamentData.claim_match(st8, 0, 3, "Cabina 3", 2010), "Cabina 3 reclama (0,3)")
	_check(TournamentData.release_station_matches(st8, "Cabina 3") == 2, "release_station_matches libera ambos duelos de Cabina 3")
	_check(TournamentData.get_match_status(st8["rounds"][0][2]) == "pending", "(0,2) volvió a pending")
	_check(TournamentData.get_match_status(st8["rounds"][0][3]) == "pending", "(0,3) volvió a pending")

	# 2. Prueba TCP loopback real (Host + Cabina 2 + TV Espectador + room_name + telemetría EN VIVO)
	gs.start_tournament(_make_humans(4), 4, 2, 1, "", false, true)
	var herr: int = lan.start_host("Cabina 1", TEST_PORT, false, "Copa Torneo LAN")
	_check(herr == OK, "Host TCP inicia en 127.0.0.1:%d" % TEST_PORT)
	_check(lan.is_host() and lan.room_name == "Copa Torneo LAN", "TournamentLan reporta rol HOST y room_name personalizado")

	var peer_a := StreamPeerTCP.new()
	peer_a.connect_to_host("127.0.0.1", TEST_PORT)
	var buf_a := [""]

	var peer_tv := StreamPeerTCP.new()
	peer_tv.connect_to_host("127.0.0.1", TEST_PORT)
	var buf_tv := [""]

	for _i in 20:
		peer_a.poll()
		peer_tv.poll()
		await _frames(1)
		if peer_a.get_status() == StreamPeerTCP.STATUS_CONNECTED and peer_tv.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			break

	_check(peer_a.get_status() == StreamPeerTCP.STATUS_CONNECTED, "Cabina 2 TCP conectada al Host")
	_check(peer_tv.get_status() == StreamPeerTCP.STATUS_CONNECTED, "TV TCP conectada al Host")

	_send_tcp_json(peer_a, {"type": "hello", "station": "Cabina 2", "spectator": false})
	_send_tcp_json(peer_tv, {"type": "hello", "station": "TV Sala", "spectator": true})

	var msgs_a := await _wait_for_msgs(peer_a, buf_a, 1)
	var msgs_tv := await _wait_for_msgs(peer_tv, buf_tv, 1)
	_check(not msgs_a.is_empty() and str(msgs_a[0].get("type", "")) == "welcome", "Cabina 2 recibió welcome con estado del torneo")
	_check(str(msgs_a[0].get("room_name", "")) == "Copa Torneo LAN", "Welcome incluye room_name del Host")
	_check(not msgs_tv.is_empty() and str(msgs_tv[0].get("type", "")) == "welcome", "TV recibió welcome con estado del torneo")
	await _frames(2)
	_check(lan.get_all_station_names().size() == 3, "Host registra 3 pantallas (Cabina 1 + Cabina 2 + TV Sala)")

	# Espectador intenta reclamar duelo -> rechazado
	_send_tcp_json(peer_tv, {"type": "claim", "round_idx": 0, "match_idx": 0, "station": "TV Sala"})
	msgs_tv = await _wait_for_msgs(peer_tv, buf_tv, 1)
	var tv_rejected := false
	for m: Dictionary in msgs_tv:
		if str(m.get("type", "")) == "claim_result" and not bool(m.get("ok", true)):
			tv_rejected = true
	_check(tv_rejected, "Host rechaza reclamo de duelo desde modo Solo Pantalla TV")

	# Host reclama (0,0) y Cabina 2 intenta (0,0) -> rechazado; luego (0,1) -> aceptado
	_check(lan.host_claim_match(0, 0), "Host reclama (0,0)")
	_send_tcp_json(peer_a, {"type": "claim", "round_idx": 0, "match_idx": 0, "station": "Cabina 2"})
	_send_tcp_json(peer_a, {"type": "claim", "round_idx": 0, "match_idx": 1, "station": "Cabina 2"})
	msgs_a = await _wait_for_msgs(peer_a, buf_a, 2)
	var saw_reject_00 := false
	var saw_accept_01 := false
	for m: Dictionary in msgs_a:
		if str(m.get("type", "")) == "claim_result":
			if int(m.get("match_idx", -1)) == 0 and not bool(m.get("ok", true)):
				saw_reject_00 = true
			if int(m.get("match_idx", -1)) == 1 and bool(m.get("ok", false)):
				saw_accept_01 = true
	_check(saw_reject_00, "Cabina 2 rechazada en (0,0) ya ocupado por Host")
	_check(saw_accept_01, "Cabina 2 aceptada en (0,1) en paralelo")

	# Control de demanda y transmisión binaria de video EN VIVO (puerto video = TEST_PORT + 4)
	_check(not lan.video_stream_active, "video_stream_active inicia en false sin espectadores")
	_send_tcp_json(peer_tv, {"type": "watch", "mode": "grid"})
	var got_ctrl := await _wait_for_msgs(peer_a, buf_a, 1)
	var saw_ctrl_grid := false
	for m: Dictionary in got_ctrl:
		if str(m.get("type", "")) == "video_ctrl" and bool(m.get("active", false)) and str(m.get("zoom", "")) == "":
			saw_ctrl_grid = true
	_check(lan.video_stream_active and saw_ctrl_grid, "TV watch('grid') activa video_stream_active y envía video_ctrl a cabinas")
	var prof_grid: Dictionary = lan.get_capture_profile_for_match("0_1")
	_check(bool(prof_grid.get("enabled", false)) and int(prof_grid.get("width", 0)) == 480 and int(prof_grid.get("height", 0)) == 270 and int(prof_grid.get("fps", 0)) == 18, "Perfil grid entrega 480x270 @ 18fps")

	_send_tcp_json(peer_tv, {"type": "watch", "mode": "zoom:0_1"})
	await _frames(3)
	var prof_zoom_01: Dictionary = lan.get_capture_profile_for_match("0_1")
	var prof_zoom_00: Dictionary = lan.get_capture_profile_for_match("0_0")
	_check(bool(prof_zoom_01.get("enabled", false)) and int(prof_zoom_01.get("width", 0)) == 640 and int(prof_zoom_01.get("height", 0)) == 360 and int(prof_zoom_01.get("fps", 0)) == 24, "Perfil zoom:0_1 sube calidad a 640x360 @ 24fps")
	_check(not bool(prof_zoom_00.get("enabled", true)), "Perfil zoom:0_1 pausa envío de cabina (0,0) fuera de pantalla")

	_send_tcp_json(peer_tv, {"type": "watch", "mode": "grid"})
	await _frames(3)

	var vport: int = TEST_PORT + int(lan.VIDEO_PORT_OFFSET)
	var vid_a := StreamPeerTCP.new()
	vid_a.connect_to_host("127.0.0.1", vport)
	var vid_tv := StreamPeerTCP.new()
	vid_tv.connect_to_host("127.0.0.1", vport)
	for _i in 20:
		vid_a.poll()
		vid_tv.poll()
		await _frames(1)
		if vid_a.get_status() == StreamPeerTCP.STATUS_CONNECTED and vid_tv.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			break
	_check(vid_a.get_status() == StreamPeerTCP.STATUS_CONNECTED and vid_tv.get_status() == StreamPeerTCP.STATUS_CONNECTED, "Peers binarios de video conectan en puerto %d" % vport)

	var sample_img := Image.create(16, 9, false, Image.FORMAT_RGB8)
	sample_img.fill(Color(0.2, 0.75, 0.95, 1.0))
	var sample_jpg := sample_img.save_jpg_to_buffer(0.75)
	var pkt: PackedByteArray = lan.pack_video_packet({"key": "0_1", "station": "Cabina 2", "title": "Player3 vs Player4", "round": 1, "seq": 1001}, sample_jpg)
	vid_a.put_data(pkt)

	var tv_vid_buf := PackedByteArray()
	var tv_got_video := false
	for _i in 30:
		await _frames(1)
		vid_tv.poll()
		var av := vid_tv.get_available_bytes()
		if av > 0:
			var vr := vid_tv.get_partial_data(av)
			if int(vr[0]) == OK:
				tv_vid_buf.append_array(vr[1] as PackedByteArray)
				var drained: Dictionary = lan._drain_video_packets(tv_vid_buf)
				tv_vid_buf = drained["buf"]
				for vp_pkt: Dictionary in drained["packets"]:
					if str((vp_pkt["meta"] as Dictionary).get("key", "")) == "0_1" and (vp_pkt["jpg"] as PackedByteArray).size() == sample_jpg.size():
						tv_got_video = true
		if tv_got_video and lan.live_video_frames.has("0_1"):
			break
	_check(lan.live_video_frames.has("0_1"), "Host recibe paquete binario JPEG y actualiza live_video_frames['0_1']")
	_check(tv_got_video, "TV recibe JPEG exacto retransmitido por canal binario de video")

	vid_a.disconnect_from_host()
	vid_tv.disconnect_from_host()

	# Desconexión de Cabina 2 libera (0,1) automáticamente y limpia live_video_frames['0_1']
	peer_a.disconnect_from_host()
	peer_tv.disconnect_from_host()
	await _frames(6)
	_check(TournamentData.get_match_status(gs.tournament_state["rounds"][0][1]) == "pending", "Desconexión de Cabina 2 libera automáticamente (0,1)")
	_check(not lan.live_video_frames.has("0_1"), "Desconexión de Cabina 2 limpia live_video_frames['0_1']")

	# Nueva Cabina 3 reclama (0,1) y reporta ganador -> avanza a Gran Final
	var peer_c := StreamPeerTCP.new()
	peer_c.connect_to_host("127.0.0.1", TEST_PORT)
	var buf_c := [""]
	for _i in 20:
		peer_c.poll()
		await _frames(1)
		if peer_c.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			break
	_send_tcp_json(peer_c, {"type": "hello", "station": "Cabina 3", "spectator": false})
	_send_tcp_json(peer_c, {"type": "claim", "round_idx": 0, "match_idx": 1, "station": "Cabina 3"})
	await _frames(4)
	_send_tcp_json(peer_c, {"type": "result", "round_idx": 0, "match_idx": 1, "winner_side": 1, "station": "Cabina 3"})
	await _frames(4)
	_check(bool(gs.tournament_state["rounds"][0][1].get("played", false)), "Resultado enviado por Cabina 3 marca (0,1) como jugado")
	_check(gs.tournament_state["rounds"][1][1 if false else 0].get("p2") != null, "Ganador de Cabina 3 avanza automáticamente a la Gran Final")
	peer_c.disconnect_from_host()
	lan.stop_all()

	# 2B. Cierre con X y descubrimiento UDP multi-instancia (fallback 47779 + normalización IP local)
	_check(bool(ProjectSettings.get_setting("application/config/auto_accept_quit", false)), "auto_accept_quit activado para cerrar ventana con la X")

	var blocker_udp := PacketPeerUDP.new()
	var blk_err := blocker_udp.bind(lan.DISCOVERY_PORT)
	var disc_err: int = lan.start_discovery()
	_check(disc_err == OK, "start_discovery usa puerto alterno si 47777 está ocupado")
	if blk_err == OK:
		_check(lan.discovery_port != lan.DISCOVERY_PORT, "discovery_port usó fallback %d al estar 47777 ocupado" % lan.discovery_port)

	var host_udp := PacketPeerUDP.new()
	var announce := JSON.stringify({
		"type": "room_announce",
		"host_id": "host_dup_test",
		"host_ip": lan.get_local_ipv4(),
		"tcp_port": TEST_PORT,
		"host_station": "Cabina 1",
		"stations_count": 1,
		"tournament_active": false,
		"summary": "Prueba multi-instancia",
	}).to_utf8_buffer()
	var announce_dup := JSON.stringify({
		"type": "room_announce",
		"host_id": "host_dup_test",
		"host_ip": "127.0.0.1",
		"tcp_port": TEST_PORT,
		"host_station": "Cabina 1",
		"stations_count": 1,
		"tournament_active": false,
		"summary": "Prueba multi-instancia",
	}).to_utf8_buffer()
	var announce_other := JSON.stringify({
		"type": "room_announce",
		"host_id": "host_other",
		"host_ip": "192.168.99.5",
		"tcp_port": TEST_PORT,
		"host_station": "Cabina 2",
		"stations_count": 1,
		"tournament_active": false,
		"summary": "Otra sala",
	}).to_utf8_buffer()
	host_udp.set_dest_address("127.0.0.1", lan.discovery_port)
	host_udp.put_packet(announce)
	host_udp.put_packet(announce_dup)
	host_udp.put_packet(announce_other)
	await _frames(3)
	var found_local_room := false
	for room_v: Variant in lan.discovered_rooms.values():
		if room_v is Dictionary and str((room_v as Dictionary).get("ip", "")) == "127.0.0.1" and bool((room_v as Dictionary).get("is_local", false)):
			found_local_room = true
	_check(found_local_room, "Descubrimiento UDP multi-instancia detecta sala local con ip 127.0.0.1")
	_check(lan.discovered_rooms.size() == 2, "Deduplicación por host_id unifica broadcasts repetidos de la misma sala (got %d)" % lan.discovered_rooms.size())
	host_udp.close()
	blocker_udp.close()
	lan.stop_all()

	var local_ip_norm: String = lan.get_local_ipv4()
	lan.connect_to_host(local_ip_norm, "Cabina 2", false, TEST_PORT)
	_check(lan.host_ip == "127.0.0.1", "connect_to_host normaliza IP local (%s) a 127.0.0.1" % local_ip_norm)
	lan.stop_all()

	# 3. Assets y escenas UI
	_check(ResourceLoader.load("res://assets/ui/btn_lan.png") != null, "sprite btn_lan.png carga correctamente")
	_check(ResourceLoader.load("res://assets/ui/btn_unirse.png") != null, "sprite btn_unirse.png carga correctamente")
	_check(ResourceLoader.load("res://assets/ui/btn_local.png") != null, "sprite btn_local.png carga correctamente")

	var menu_sc := load("res://scenes/main_menu.tscn") as PackedScene
	_check(menu_sc != null, "main_menu.tscn carga para verificar mini-modal Local/LAN")
	var menu := menu_sc.instantiate()
	root.add_child(menu)
	await _frames(3)
	menu._open_tournament_modal()
	var b_loc := menu._btn_tourney_local as TextureButton
	var b_tlan := menu._btn_tourney_lan as TextureButton
	_check(menu._tourney_mode_box.visible and b_loc != null and b_tlan != null, "Mini-modal Torneo muestra opciones Local y Red LAN")
	_check(b_loc.texture_normal != null and b_loc.texture_normal.resource_path == "res://assets/ui/btn_local.png", "Botón Local usa sprite exclusivo btn_local.png")
	_check(b_loc.focus_neighbor_left == b_loc.get_path_to(b_loc) and b_loc.focus_neighbor_right == b_loc.get_path_to(b_loc), "Mini-modal Local/LAN encierra foco lateral por mando")
	menu.queue_free()
	await _frames(2)

	var lobby_sc := load("res://scenes/tournament_lan_lobby.tscn") as PackedScene
	_check(lobby_sc != null, "tournament_lan_lobby.tscn carga")
	var lobby := lobby_sc.instantiate()
	root.add_child(lobby)
	await _frames(3)
	_check(lobby.get_node_or_null("HostPanel/RoomNameInput") != null, "Lobby tiene HostPanel/RoomNameInput")
	_check(lobby.get_node_or_null("HostPanel/BtnCrearLan") != null, "Lobby tiene BtnCrearLan")
	_check(lobby.get_node_or_null("JoinPanel/SearchRoomInput") != null, "Lobby tiene JoinPanel/SearchRoomInput")
	_check(lobby.get_node_or_null("JoinPanel/ManualRow/BtnConectar") != null, "Lobby tiene BtnConectar")
	_check(lobby.get_node_or_null("JoinPanel/ModeRow/BtnRoleTv") != null, "Lobby tiene BtnRoleTv")
	lobby._rebuild_room_list([
		{"ip": "127.0.0.1", "tcp_port": 47778, "room_name": "Copa VIP", "host_station": "Cabina 1", "stations_count": 2, "summary": "Activa", "is_local": true},
		{"ip": "192.168.1.40", "tcp_port": 47778, "room_name": "Sala Dos", "host_station": "Cabina 3", "stations_count": 1, "summary": "Activa", "is_local": false},
	])
	lobby._search_room_input.text = "vip"
	lobby._rebuild_room_list([
		{"ip": "127.0.0.1", "tcp_port": 47778, "room_name": "Copa VIP", "host_station": "Cabina 1", "stations_count": 2, "summary": "Activa", "is_local": true},
		{"ip": "192.168.1.40", "tcp_port": 47778, "room_name": "Sala Dos", "host_station": "Cabina 3", "stations_count": 1, "summary": "Activa", "is_local": false},
	])
	_check(lobby._room_btns.size() == 1 and lobby._room_btns[0].text.contains("COPA VIP"), "Buscador de salas filtra por nombre de sala")
	lobby.queue_free()
	await _frames(2)
	lan.stop_all()

	var setup_sc := load("res://scenes/tournament_setup.tscn") as PackedScene
	_check(setup_sc != null, "tournament_setup.tscn carga limpia sin remanente BtnLan")
	var setup := setup_sc.instantiate()
	root.add_child(setup)
	await _frames(3)
	_check(setup.get_node_or_null("TopBar/BtnLan") == null, "tournament_setup.tscn ya no tiene botón remanente TopBar/BtnLan")
	setup.queue_free()
	await _frames(2)

	# Verificar bracket con 2 duelos paralelos y luego modo Solo Pantalla TV + video mosaico + ReconnectOverlay
	gs.start_tournament(_make_humans(4), 4, 2, 1, "", false, true)
	lan.spectator_only = false
	var br_sc := load("res://scenes/tournament_bracket.tscn") as PackedScene
	_check(br_sc != null, "tournament_bracket.tscn carga para verificar paralelo/TV")
	var br := br_sc.instantiate()
	root.add_child(br)
	await _frames(3)
	var prev_b := br.get_node_or_null("NextMatchCard/PrevMatchBtn") as Button
	var next_b := br.get_node_or_null("NextMatchCard/NextMatchBtn") as Button
	_check(prev_b != null and prev_b.visible and next_b != null and next_b.visible, "Bracket muestra botones ◀ / ▶ cuando hay múltiples duelos disponibles")
	br._cycle_selected_match(1)
	_check(br._selected_match_idx == 1, "_cycle_selected_match cambia al duelo 2 disponible")

	lan.role = lan.Role.CLIENT
	lan.spectator_only = true
	br._refresh_view()
	await _frames(2)
	var next_card := br.get_node_or_null("NextMatchCard") as Control
	var br_panel := br.get_node_or_null("BracketPanel") as Control
	var btn_rst := br.get_node_or_null("TopBar/BtnReiniciar") as Control
	_check(next_card != null and not next_card.visible, "Modo Solo Pantalla TV oculta NextMatchCard")
	_check(br_panel != null and is_equal_approx(br_panel.offset_bottom, 704.0), "Modo Solo Pantalla TV expande BracketPanel a toda altura")
	_check(btn_rst != null and not btn_rst.visible, "Modo Solo Pantalla TV/Cliente oculta BtnReiniciar")

	# Verificar apartado Mosaico EN VIVO con video JPEG real en paralelo + Zoom por mando en TV
	TournamentData.claim_match(gs.tournament_state, 0, 0, "Cabina 1", 1000)
	TournamentData.claim_match(gs.tournament_state, 0, 1, "Cabina 2", 1010)
	var f_img := Image.create(16, 9, false, Image.FORMAT_RGB8)
	f_img.fill(Color(0.95, 0.35, 0.2, 1.0))
	var f_jpg := f_img.save_jpg_to_buffer(0.75)
	lan.live_video_frames = {
		"0_0": {"meta": {"key": "0_0", "station": "Cabina 1", "title": "Player1 vs Player2", "round": 1, "seq": 100}, "jpg": f_jpg},
		"0_1": {"meta": {"key": "0_1", "station": "Cabina 2", "title": "Player3 vs Player4", "round": 1, "seq": 101}, "jpg": f_jpg},
	}
	br._set_live_view(true)
	for _i in 15:
		await _frames(1)
		if br._live_tiles.has("0_0") and br._live_tiles["0_0"]._screen_rect.texture != null:
			break
	var live_panel := br.get_node_or_null("LiveArenaPanel") as Control
	var live_grid := br.get_node_or_null("LiveArenaPanel/LiveGrid") as GridContainer
	_check(live_panel != null and live_panel.visible, "LiveArenaPanel se muestra en modo EN VIVO")
	_check(live_grid != null and live_grid.columns == 2 and br._live_tiles.size() == 2, "Mosaico EN VIVO muestra 2 pantallas de video en paralelo")
	_check(br._live_tiles["0_0"]._screen_rect.texture != null, "Monitor de video decodifica JPEG en TextureRect real")
	var tile0: Control = br._live_tiles["0_0"].call("get_focus_control")
	_check(tile0.focus_mode == Control.FOCUS_ALL and tile0.focus_neighbor_right != NodePath(""), "Mosaico EN VIVO tiene navegación por mando entre peleas")
	br._on_live_feed_activated("0_1")
	await _frames(2)
	var zoom_btn := br.get_node_or_null("LiveArenaPanel/ZoomBackBtn") as Control
	_check(live_grid.columns == 1 and br._live_tiles.size() == 1 and zoom_btn != null and zoom_btn.visible, "Al activar pantalla en mosaico entra a modo Zoom (1 columna + ZoomBackBtn)")
	br._on_live_feed_activated("0_1")
	await _frames(2)
	_check(live_grid.columns == 2 and br._live_tiles.size() == 2 and not zoom_btn.visible, "Al salir de Zoom vuelve al mosaico de 2 peleas")

	# ReconnectOverlay si el Host cierra la app
	br._on_lan_disconnected("El Host cerró la sala")
	await _frames(2)
	var recon_ov := br.get_node_or_null("ReconnectOverlay") as Control
	var btn_recon := br.get_node_or_null("ReconnectOverlay/ReconnectPanel/BtnReconnect") as Control
	_check(recon_ov != null and recon_ov.visible, "ReconnectOverlay aparece cuando el Host cierra la sala")
	_check(btn_recon != null and btn_recon.focus_neighbor_top == btn_recon.get_path_to(btn_recon) and btn_recon.focus_neighbor_right != NodePath(""), "ReconnectOverlay tiene foco encerrado por mando")
	br._on_lan_state_synced(gs.tournament_state)
	await _frames(2)
	_check(not recon_ov.visible, "ReconnectOverlay se oculta automáticamente al resincronizar con el Host")

	br.queue_free()
	await _frames(2)

	lan.stop_all()
	gs.reset_tournament()
	print("TOTAL_FAILS=%d" % _fail)
	quit(0 if _fail == 0 else 1)
