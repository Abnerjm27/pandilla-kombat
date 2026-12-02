extends Control
## Lobby de Red Local (LAN) para crear sala (Host) o conectarse como Cabina / Solo Pantalla TV.
## Todos los nodos estáticos viven en res://scenes/tournament_lan_lobby.tscn.

const GF := preload("res://ui/gamepad_focus.gd")
const GLOW_TEX := preload("res://assets/ui/particula_glow.png")

const GOLD := Color("ffd166")
const CYAN := Color("00e5ff")
const EMERALD := Color("80ed99")
const DANGER := Color("ff5c77")

@onready var _glow_canvas: Control = $GlowCanvas
@onready var _btn_volver: TextureButton = $TopBar/BtnVolver

@onready var _host_ip_lbl: Label = $HostPanel/IpBox/HostIpLbl
@onready var _room_name_input: LineEdit = $HostPanel/RoomNameInput
@onready var _host_station_input: LineEdit = $HostPanel/HostStationInput
@onready var _btn_crear_lan: TextureButton = $HostPanel/BtnCrearLan

@onready var _join_station_input: LineEdit = $JoinPanel/JoinStationInput
@onready var _btn_role_player: Button = $JoinPanel/ModeRow/BtnRolePlayer
@onready var _btn_role_tv: Button = $JoinPanel/ModeRow/BtnRoleTv
@onready var _search_room_input: LineEdit = $JoinPanel/SearchRoomInput
@onready var _rooms_empty_lbl: Label = $JoinPanel/RoomsEmptyLbl
@onready var _rooms_vbox: VBoxContainer = $JoinPanel/RoomsScroll/RoomsVBox
@onready var _ip_input: LineEdit = $JoinPanel/ManualRow/IpInput
@onready var _btn_conectar: BaseButton = $JoinPanel/ManualRow/BtnConectar
@onready var _status_lbl: Label = $JoinPanel/StatusLabel

var _spectator_only: bool = false
var _room_btns: Array[Button] = []
var _particles: Array[Dictionary] = []
var _fx_t: float = 0.0
var _pill_active_sb: StyleBoxFlat
var _pill_idle_sb: StyleBoxFlat


func _ready() -> void:
	Sfx.play_bgm("bgm_menu")
	GF.attach_glow(self)

	_glow_canvas.draw.connect(_on_glow_draw)
	for i in 22:
		_particles.append({
			"pos": Vector2(randf_range(20.0, 1260.0), randf_range(70.0, 710.0)),
			"vy": randf_range(-32.0, -14.0),
			"sc": randf_range(0.10, 0.24),
			"a": randf_range(0.24, 0.65),
		})

	_build_toggle_styles()

	var ips := TournamentLan.get_lan_ipv4_list()
	var local_ip := ips[0] if not ips.is_empty() else "127.0.0.1"
	var ip_disp := ("%s / %s" % [ips[0], ips[1]]) if ips.size() > 1 else local_ip
	_host_ip_lbl.text = "TU IP LOCAL: %s  ·  PUERTO TCP %d" % [ip_disp, TournamentLan.TCP_PORT]
	_host_station_input.text = "Cabina 1"
	_join_station_input.text = "Cabina 2"
	_ip_input.placeholder_text = "127.0.0.1"

	_wire_tex_btn(_btn_volver, _go_back)
	_wire_tex_btn(_btn_crear_lan, _on_create_lan_host)
	_wire_base_btn(_btn_conectar, _on_connect_manual)
	_btn_role_player.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_set_spectator_mode(false))
	_btn_role_tv.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_set_spectator_mode(true))

	_ip_input.text_submitted.connect(func(_txt: String) -> void:
		_on_connect_manual())
	_search_room_input.text_changed.connect(func(_txt: String) -> void:
		_rebuild_room_list(TournamentLan.discovered_rooms.values())
		_wire_focus_chain())

	TournamentLan.rooms_updated.connect(_on_rooms_updated)
	TournamentLan.connection_status_changed.connect(_on_connection_status)
	TournamentLan.state_synced.connect(_on_state_synced)

	if TournamentLan.is_client():
		TournamentLan.stop_all()
	elif not TournamentLan.is_host():
		TournamentLan.start_discovery()

	_set_spectator_mode(false)
	if GameState.has_active_tournament():
		_status_lbl.text = "ℹ Torneo guardado (%s): Crear Sala lo retomará en LAN (puedes reiniciarlo en llaves)." % GameState.get_active_tournament_summary()
		_status_lbl.add_theme_color_override("font_color", GOLD)
	_rebuild_room_list(TournamentLan.discovered_rooms.values())
	_wire_focus_chain()
	_btn_crear_lan.grab_focus()


func _exit_tree() -> void:
	if TournamentLan.rooms_updated.is_connected(_on_rooms_updated):
		TournamentLan.rooms_updated.disconnect(_on_rooms_updated)
	if TournamentLan.connection_status_changed.is_connected(_on_connection_status):
		TournamentLan.connection_status_changed.disconnect(_on_connection_status)
	if TournamentLan.state_synced.is_connected(_on_state_synced):
		TournamentLan.state_synced.disconnect(_on_state_synced)
	TournamentLan.stop_discovery()


func _process(delta: float) -> void:
	_fx_t += delta
	for p: Dictionary in _particles:
		p["pos"] = (p["pos"] as Vector2) + Vector2(sin(_fx_t + float(p["sc"]) * 12.0) * 8.0 * delta, float(p["vy"]) * delta)
		if (p["pos"] as Vector2).y < 64.0:
			p["pos"] = Vector2(randf_range(20.0, 1260.0), 715.0)
	_glow_canvas.queue_redraw()


func _on_glow_draw() -> void:
	for p: Dictionary in _particles:
		var pos: Vector2 = p["pos"]
		var sc: float = float(p["sc"])
		var sz := Vector2(64, 64) * sc
		_glow_canvas.draw_texture_rect(GLOW_TEX, Rect2(pos - sz * 0.5, sz), false, Color(0.55, 0.85, 1.0, float(p["a"])))


func _build_toggle_styles() -> void:
	_pill_active_sb = StyleBoxFlat.new()
	_pill_active_sb.bg_color = Color(0.08, 0.28, 0.42, 0.98)
	_pill_active_sb.border_color = GOLD
	_pill_active_sb.border_width_left = 3
	_pill_active_sb.border_width_top = 3
	_pill_active_sb.border_width_right = 3
	_pill_active_sb.border_width_bottom = 5
	_pill_active_sb.set_corner_radius_all(12)

	_pill_idle_sb = StyleBoxFlat.new()
	_pill_idle_sb.bg_color = Color(0.10, 0.08, 0.22, 0.88)
	_pill_idle_sb.border_color = Color(0.4, 0.55, 0.82, 0.72)
	_pill_idle_sb.border_width_left = 2
	_pill_idle_sb.border_width_top = 2
	_pill_idle_sb.border_width_right = 2
	_pill_idle_sb.border_width_bottom = 4
	_pill_idle_sb.set_corner_radius_all(12)


func _set_spectator_mode(is_tv: bool) -> void:
	_spectator_only = is_tv
	var cur := _join_station_input.text.strip_edges()
	if is_tv and (cur.is_empty() or cur.begins_with("Cabina")):
		_join_station_input.text = "TV Espectador"
	elif not is_tv and (cur.is_empty() or cur == "TV Espectador"):
		_join_station_input.text = "Cabina 2"

	_btn_role_player.add_theme_stylebox_override("normal", _pill_idle_sb if is_tv else _pill_active_sb)
	_btn_role_player.add_theme_stylebox_override("hover", _pill_idle_sb if is_tv else _pill_active_sb)
	_btn_role_tv.add_theme_stylebox_override("normal", _pill_active_sb if is_tv else _pill_idle_sb)
	_btn_role_tv.add_theme_stylebox_override("hover", _pill_active_sb if is_tv else _pill_idle_sb)

	if not GameState.can_play_local_2p() and not TournamentLan.is_lan_active() and _status_lbl != null:
		if is_tv:
			_status_lbl.text = "📺 Modo Solo Pantalla: ideal en móvil para ver llaves y peleas EN VIVO."
			_status_lbl.add_theme_color_override("font_color", CYAN)
		else:
			_status_lbl.text = "📱 Sin 2 mandos en móvil: Cabina Jugadora solo admite duelos Humano vs IA."
			_status_lbl.add_theme_color_override("font_color", GOLD)


func _go_back() -> void:
	TournamentLan.stop_discovery()
	if TournamentLan.is_client():
		TournamentLan.stop_all()
	SceneTransition.change_scene("res://scenes/main_menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Sfx.play("ui_click")
		_go_back()
		get_viewport().set_input_as_handled()


func _on_create_lan_host() -> void:
	var r_name := _room_name_input.text.strip_edges()
	if r_name.is_empty():
		r_name = "Copa del Parche"
	var st_name := _host_station_input.text.strip_edges()
	if st_name.is_empty():
		st_name = "Cabina 1"
	var err := TournamentLan.start_host(st_name, TournamentLan.TCP_PORT, true, r_name)
	if err != OK:
		_status_lbl.text = "Error al crear sala LAN (puerto %d ocupado)." % TournamentLan.TCP_PORT
		_status_lbl.add_theme_color_override("font_color", DANGER)
		return
	if GameState.has_active_tournament():
		GameState.tournament_mode = true
		TournamentLan.broadcast_state()
		SceneTransition.change_scene("res://scenes/tournament_bracket.tscn")
	else:
		SceneTransition.change_scene("res://scenes/tournament_setup.tscn")


func _on_connect_manual() -> void:
	var ip := _ip_input.text.strip_edges()
	if ip.is_empty():
		ip = _ip_input.placeholder_text.strip_edges()
	_connect_to_ip(ip, TournamentLan.TCP_PORT)


func _connect_to_ip(ip: String, port: int) -> void:
	TournamentLan.stop_discovery()
	var st_name := _join_station_input.text.strip_edges()
	var err := TournamentLan.connect_to_host(ip, st_name, _spectator_only, port)
	if err != OK:
		TournamentLan.start_discovery()


func _on_rooms_updated(rooms: Array) -> void:
	_rebuild_room_list(rooms)
	_wire_focus_chain()


func _rebuild_room_list(rooms: Array) -> void:
	for ch in _rooms_vbox.get_children():
		ch.queue_free()
	_room_btns.clear()
	var query := _search_room_input.text.strip_edges().to_lower()
	var filtered: Array[Dictionary] = []
	for item_v: Variant in rooms:
		if not (item_v is Dictionary):
			continue
		var rm: Dictionary = item_v
		if query.is_empty():
			filtered.append(rm)
		else:
			var r_nm := str(rm.get("room_name", "")).to_lower()
			var h_nm := str(rm.get("host_station", "")).to_lower()
			var r_ip := str(rm.get("ip", "")).to_lower()
			if r_nm.contains(query) or h_nm.contains(query) or r_ip.contains(query):
				filtered.append(rm)
	_rooms_empty_lbl.visible = filtered.is_empty()
	if filtered.is_empty():
		_rooms_empty_lbl.text = (
			"Ninguna sala coincide con '%s'." % _search_room_input.text.strip_edges()
			if not query.is_empty() and not rooms.is_empty() else
			"Buscando salas LAN en la red local...\n(o escribe abajo la IP del Host)"
		)

	for room: Dictionary in filtered:
		var ip := str(room.get("ip", ""))
		var port := int(room.get("tcp_port", TournamentLan.TCP_PORT))
		var r_name := str(room.get("room_name", "Sala Torneo"))
		var host_nm := str(room.get("host_station", "Cabina 1"))
		var cnt := int(room.get("stations_count", 1))
		var summ := str(room.get("summary", "Esperando inicio"))
		var local_tag := " [MISMA PC]" if bool(room.get("is_local", false)) else ""

		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_ALL
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.text = "  🏆 %s · %s (%s)%s · %d PC(s)\n  %s" % [r_name.to_upper(), host_nm, ip, local_tag, cnt, summ]
		b.add_theme_font_size_override("font_size", 13)
		b.add_theme_color_override("font_color", Color.WHITE)
		b.add_theme_stylebox_override("normal", _pill_idle_sb)
		b.add_theme_stylebox_override("hover", _pill_active_sb)
		b.add_theme_stylebox_override("pressed", _pill_active_sb)
		b.pressed.connect(func() -> void:
			Sfx.play("ui_click")
			_ip_input.text = ip
			_connect_to_ip(ip, port))
		_rooms_vbox.add_child(b)
		_room_btns.append(b)


func _on_connection_status(connected: bool, message: String) -> void:
	_status_lbl.text = message
	_status_lbl.add_theme_color_override("font_color", EMERALD if connected else GOLD)
	if not connected and not TournamentLan.is_lan_active():
		TournamentLan.start_discovery()


func _on_state_synced(st: Dictionary) -> void:
	if not TournamentLan.is_client():
		return
	if st.is_empty():
		_status_lbl.text = "Conectado al Host (%s). Esperando que inicie el torneo..." % TournamentLan.host_ip
		_status_lbl.add_theme_color_override("font_color", CYAN)
		return
	GameState.tournament_mode = true
	SceneTransition.change_scene("res://scenes/tournament_bracket.tscn")


func _wire_focus_chain() -> void:
	for ctrl: Control in [
		_btn_volver, _room_name_input, _host_station_input, _btn_crear_lan,
		_join_station_input, _btn_role_player, _btn_role_tv, _search_room_input,
		_ip_input, _btn_conectar,
	]:
		ctrl.focus_mode = Control.FOCUS_ALL

	_btn_volver.focus_neighbor_bottom = _btn_volver.get_path_to(_room_name_input)
	_btn_volver.focus_neighbor_right = _btn_volver.get_path_to(_join_station_input)

	_room_name_input.focus_neighbor_top = _room_name_input.get_path_to(_btn_volver)
	_room_name_input.focus_neighbor_bottom = _room_name_input.get_path_to(_host_station_input)
	_room_name_input.focus_neighbor_right = _room_name_input.get_path_to(_join_station_input)

	_host_station_input.focus_neighbor_top = _host_station_input.get_path_to(_room_name_input)
	_host_station_input.focus_neighbor_bottom = _host_station_input.get_path_to(_btn_crear_lan)
	_host_station_input.focus_neighbor_right = _host_station_input.get_path_to(_search_room_input)

	_btn_crear_lan.focus_neighbor_top = _btn_crear_lan.get_path_to(_host_station_input)
	_btn_crear_lan.focus_neighbor_bottom = _btn_crear_lan.get_path_to(_btn_volver)
	_btn_crear_lan.focus_neighbor_right = _btn_crear_lan.get_path_to(_btn_conectar)

	_join_station_input.focus_neighbor_top = _join_station_input.get_path_to(_btn_volver)
	_join_station_input.focus_neighbor_bottom = _join_station_input.get_path_to(_btn_role_player)
	_join_station_input.focus_neighbor_left = _join_station_input.get_path_to(_room_name_input)

	_btn_role_player.focus_neighbor_top = _btn_role_player.get_path_to(_join_station_input)
	_btn_role_player.focus_neighbor_right = _btn_role_player.get_path_to(_btn_role_tv)
	_btn_role_player.focus_neighbor_left = _btn_role_player.get_path_to(_room_name_input)
	_btn_role_player.focus_neighbor_bottom = _btn_role_player.get_path_to(_search_room_input)
	_btn_role_tv.focus_neighbor_top = _btn_role_tv.get_path_to(_join_station_input)
	_btn_role_tv.focus_neighbor_left = _btn_role_tv.get_path_to(_btn_role_player)
	_btn_role_tv.focus_neighbor_bottom = _btn_role_tv.get_path_to(_search_room_input)

	var first_mid: Control = _room_btns[0] if not _room_btns.is_empty() else _ip_input
	_search_room_input.focus_neighbor_top = _search_room_input.get_path_to(_btn_role_player)
	_search_room_input.focus_neighbor_left = _search_room_input.get_path_to(_host_station_input)
	_search_room_input.focus_neighbor_bottom = _search_room_input.get_path_to(first_mid)

	for i in _room_btns.size():
		var rb := _room_btns[i]
		rb.focus_neighbor_left = rb.get_path_to(_btn_crear_lan)
		rb.focus_neighbor_right = rb.get_path_to(_btn_conectar)
		rb.focus_neighbor_top = rb.get_path_to(_search_room_input if i == 0 else _room_btns[i - 1])
		rb.focus_neighbor_bottom = rb.get_path_to(_ip_input if i == _room_btns.size() - 1 else _room_btns[i + 1])

	var top_of_ip: Control = _room_btns[_room_btns.size() - 1] if not _room_btns.is_empty() else _search_room_input
	_ip_input.focus_neighbor_top = _ip_input.get_path_to(top_of_ip)
	_ip_input.focus_neighbor_left = _ip_input.get_path_to(_btn_crear_lan)
	_ip_input.focus_neighbor_right = _ip_input.get_path_to(_btn_conectar)
	_ip_input.focus_neighbor_bottom = _ip_input.get_path_to(_btn_volver)

	_btn_conectar.focus_neighbor_top = _btn_conectar.get_path_to(top_of_ip)
	_btn_conectar.focus_neighbor_left = _btn_conectar.get_path_to(_ip_input)
	_btn_conectar.focus_neighbor_bottom = _btn_conectar.get_path_to(_btn_volver)


func _wire_tex_btn(tb: TextureButton, cb: Callable) -> void:
	tb.mouse_entered.connect(func() -> void:
		if not tb.disabled:
			Sfx.play("ui_hover", -4.0)
			if tb.focus_mode != Control.FOCUS_NONE and not tb.has_focus():
				tb.grab_focus())
	tb.button_down.connect(func() -> void:
		if not tb.disabled:
			tb.scale = Vector2(0.95, 0.95))
	tb.button_up.connect(func() -> void:
		if not tb.disabled:
			tb.scale = Vector2(1.06, 1.06) if tb.has_focus() else Vector2.ONE)
	tb.focus_exited.connect(func() -> void:
		tb.scale = Vector2.ONE)
	tb.pressed.connect(func() -> void:
		if not tb.disabled:
			Sfx.play("ui_click")
			cb.call())


func _wire_base_btn(btn: BaseButton, cb: Callable) -> void:
	if btn is TextureButton:
		_wire_tex_btn(btn as TextureButton, cb)
		return
	btn.mouse_entered.connect(func() -> void:
		if not btn.disabled:
			Sfx.play("ui_hover", -4.0)
			if btn.focus_mode != Control.FOCUS_NONE and not btn.has_focus():
				btn.grab_focus())
	btn.pressed.connect(func() -> void:
		if not btn.disabled:
			Sfx.play("ui_click")
			cb.call())
