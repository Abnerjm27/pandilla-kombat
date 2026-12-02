extends PanelContainer
## Monitor de video en vivo 16:9 exacto de la pantalla de una cabina del torneo LAN.

signal feed_activated(match_key: String)

const GOLD := Color("ffd166")
const CYAN := Color("00e5ff")
const EMERALD := Color("33ff73")

var _match_key: String = ""
var _station_name: String = ""
var _match_title: String = ""
var _is_zoomed: bool = false
var _last_frame_ms: int = 0
var _last_rx_msec: int = 0
var _decode_task_id: int = -1
var _decode_img: Image = null
var _pending_jpg: PackedByteArray = PackedByteArray()

var _header_lbl: Label
var _status_lbl: Label
var _screen_rect: TextureRect
var _waiting_lbl: Label
var _focus_btn: Button
var _img: Image
var _tex: ImageTexture
var _panel_sb: StyleBoxFlat


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	clip_contents = true

	_panel_sb = StyleBoxFlat.new()
	_panel_sb.bg_color = Color(0.05, 0.04, 0.13, 0.96)
	_panel_sb.border_color = CYAN
	_panel_sb.border_width_left = 3
	_panel_sb.border_width_top = 3
	_panel_sb.border_width_right = 3
	_panel_sb.border_width_bottom = 5
	_panel_sb.set_corner_radius_all(14)
	_panel_sb.content_margin_left = 8
	_panel_sb.content_margin_right = 8
	_panel_sb.content_margin_top = 6
	_panel_sb.content_margin_bottom = 8
	add_theme_stylebox_override("panel", _panel_sb)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vbox)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	top_bar.custom_minimum_size = Vector2(0, 24)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(top_bar)

	_header_lbl = Label.new()
	_header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_lbl.add_theme_font_size_override("font_size", 14)
	_header_lbl.add_theme_color_override("font_color", GOLD)
	_header_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_header_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(_header_lbl)

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", EMERALD)
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(_status_lbl)

	var aspect := AspectRatioContainer.new()
	aspect.ratio = 16.0 / 9.0
	aspect.stretch_mode = AspectRatioContainer.STRETCH_FIT
	aspect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	aspect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	aspect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(aspect)

	var frame_box := Panel.new()
	var frame_sb := StyleBoxFlat.new()
	frame_sb.bg_color = Color(0.02, 0.02, 0.06, 1.0)
	frame_sb.border_color = Color(0.24, 0.36, 0.65, 0.75)
	frame_sb.border_width_left = 2
	frame_sb.border_width_top = 2
	frame_sb.border_width_right = 2
	frame_sb.border_width_bottom = 2
	frame_sb.set_corner_radius_all(8)
	frame_box.add_theme_stylebox_override("panel", frame_sb)
	frame_box.clip_contents = true
	frame_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aspect.add_child(frame_box)

	_screen_rect = TextureRect.new()
	_screen_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_screen_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_screen_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame_box.add_child(_screen_rect)

	_waiting_lbl = Label.new()
	_waiting_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_waiting_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_waiting_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_waiting_lbl.add_theme_font_size_override("font_size", 16)
	_waiting_lbl.add_theme_color_override("font_color", Color(0.75, 0.84, 0.98, 0.92))
	_waiting_lbl.text = "⏳ CONECTANDO SEÑAL DE VIDEO EN VIVO..."
	_waiting_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame_box.add_child(_waiting_lbl)

	_focus_btn = Button.new()
	_focus_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	_focus_btn.focus_mode = Control.FOCUS_ALL
	_focus_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0, 0, 0, 0)
	sb_norm.border_color = Color(0, 0, 0, 0)
	sb_norm.set_border_width_all(0)
	var sb_focus := StyleBoxFlat.new()
	sb_focus.bg_color = Color(0.0, 0.9, 1.0, 0.08)
	sb_focus.border_color = GOLD
	sb_focus.set_border_width_all(4)
	sb_focus.set_corner_radius_all(14)
	_focus_btn.add_theme_stylebox_override("normal", sb_norm)
	_focus_btn.add_theme_stylebox_override("hover", sb_focus)
	_focus_btn.add_theme_stylebox_override("pressed", sb_focus)
	_focus_btn.add_theme_stylebox_override("focus", sb_focus)
	_focus_btn.focus_entered.connect(func() -> void:
		_panel_sb.border_color = GOLD
		_status_lbl.text = "● ZOOM [A]" if not _is_zoomed else "● VOLVER [A]/[B]")
	_focus_btn.focus_exited.connect(func() -> void:
		_panel_sb.border_color = CYAN
		_refresh_status_badge())
	_focus_btn.pressed.connect(func() -> void:
		if not _match_key.is_empty():
			feed_activated.emit(_match_key))
	add_child(_focus_btn)


func _ready() -> void:
	set_process(true)


func _exit_tree() -> void:
	if _decode_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_decode_task_id)
		_decode_task_id = -1
	_decode_img = null
	_pending_jpg = PackedByteArray()


func _process(_delta: float) -> void:
	if _decode_task_id != -1 and WorkerThreadPool.is_task_completed(_decode_task_id):
		WorkerThreadPool.wait_for_task_completion(_decode_task_id)
		_decode_task_id = -1
		if _decode_img != null and not _decode_img.is_empty():
			if _tex == null or _tex.get_size() != Vector2(_decode_img.get_width(), _decode_img.get_height()):
				_tex = ImageTexture.create_from_image(_decode_img)
				_screen_rect.texture = _tex
			else:
				_tex.update(_decode_img)
			_waiting_lbl.visible = false
			_refresh_status_badge()
		_decode_img = null
		_kick_decode()

	if _last_rx_msec <= 0:
		return
	var stale := (Time.get_ticks_msec() - _last_rx_msec) > 3500
	if stale and not _focus_btn.has_focus():
		_status_lbl.text = "⚠ SEÑAL PAUSADA"
		_status_lbl.add_theme_color_override("font_color", GOLD)


func get_focus_control() -> Control:
	return _focus_btn


func set_zoom_mode(is_zoomed: bool) -> void:
	_is_zoomed = is_zoomed
	if _header_lbl != null:
		_header_lbl.add_theme_font_size_override("font_size", 18 if is_zoomed else 14)
	_refresh_status_badge()


func setup_match(key: String, station: String, title: String) -> void:
	_match_key = key
	_station_name = station
	_match_title = title
	_header_lbl.text = "📺 %s  ·  %s" % [station.to_upper(), title]
	_refresh_status_badge()


func apply_video_frame(jpg: PackedByteArray, meta: Dictionary) -> void:
	if jpg.is_empty():
		return
	var seq := int(meta.get("seq", 0))
	if seq > 0 and seq < _last_frame_ms:
		return
	_last_frame_ms = seq
	_last_rx_msec = Time.get_ticks_msec()

	var st := str(meta.get("station", _station_name))
	if not st.is_empty():
		_station_name = st
	var title := str(meta.get("title", _match_title))
	if not title.is_empty():
		_match_title = title
	var rnd := int(meta.get("round", 0))
	var hdr := "📺 %s  ·  %s" % [_station_name.to_upper(), _match_title]
	if rnd > 0:
		hdr += "  (R%d)" % rnd
	_header_lbl.text = hdr

	_pending_jpg = jpg
	_kick_decode()


func _kick_decode() -> void:
	if _decode_task_id != -1 or _pending_jpg.is_empty():
		return
	var buf := _pending_jpg
	_pending_jpg = PackedByteArray()
	var dst := Image.new()
	_decode_img = dst
	_decode_task_id = WorkerThreadPool.add_task(func() -> void:
		dst.load_jpg_from_buffer(buf)
	)


func _refresh_status_badge() -> void:
	if _status_lbl == null:
		return
	if _waiting_lbl != null and _waiting_lbl.visible:
		_status_lbl.text = "⏳ ESPERANDO VIDEO"
		_status_lbl.add_theme_color_override("font_color", GOLD)
	elif _focus_btn != null and _focus_btn.has_focus():
		_status_lbl.text = "● ZOOM [A]" if not _is_zoomed else "● VOLVER [A]/[B]"
		_status_lbl.add_theme_color_override("font_color", GOLD)
	else:
		_status_lbl.text = "● EN VIVO"
		_status_lbl.add_theme_color_override("font_color", EMERALD)
