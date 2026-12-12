class_name Hud
extends CanvasLayer
## HUD estilizado estilo cartoon/arcade: sus nodos y texturas viven en res://scenes/hud.tscn
## para poder editarlos directamente en el editor de Godot.

const GF := preload("res://ui/gamepad_focus.gd")

const BAR_W := 440.0
const MT_W := 434.0
const P2_RIGHT_EDGE := 1168.0

var f1: Fighter
var f2: Fighter
var _tag_enabled: bool = false
var _coop_enabled: bool = false
var _partners: Array[Fighter] = [null, null]
var _tag_cds: Array[float] = [0.0, 0.0]
var _tag_boxes: Array[Control] = []
var _tag_bars: Array[Panel] = []
var _tag_labels: Array[Label] = []
var _tag_thumbs: Array[TextureRect] = []
var _tag_badges: Array[Label] = []
var _lag_val: Array[float] = [1.0, 1.0]
var _bars_canvas: Control
var _gauntlet_lbl: Label
var _arcade_badge: Label
var _coop_assist_lbl: Label = null
var _tween: Tween
var _gem_on: Texture2D
var _gem_off: Texture2D

@onready var _timer_lbl: Label = $TimerLabel
@onready var _p1_portrait: TextureRect = $P1Portrait
@onready var _p2_portrait: TextureRect = $P2Portrait
@onready var _p1_name: Label = $P1NameLabel
@onready var _p2_name: Label = $P2NameLabel
@onready var _hp: Array = [$P1HpBar, $P2HpBar]
@onready var _hp_lag: Array = [$P1HpLag, $P2HpLag]
@onready var _meter: Array = [$P1MeterBar, $P2MeterBar]
@onready var _ready_lbl: Array = [$P1ReadyLabel, $P2ReadyLabel]
@onready var _combo: Array = [$P1ComboLabel, $P2ComboLabel]
@onready var _pips: Array = [$P1Pip0, $P1Pip1, $P2Pip0, $P2Pip1]
@onready var _banner: Label = $BannerLabel
@onready var _sub: Label = $SubBannerLabel
@onready var _menu: VBoxContainer = $PostMatchMenu
@onready var _btn_story_next: TextureButton = $PostMatchMenu/BtnStoryNext
@onready var _btn_revancha: TextureButton = $PostMatchMenu/BtnRevancha
@onready var _btn_menu: TextureButton = $PostMatchMenu/BtnMenu
@onready var _clash_hud: Control = $DomainClashHud
@onready var _clash_title: Label = $DomainClashHud/ClashTitleLabel
@onready var _clash_p1_fill: ColorRect = $DomainClashHud/ClashBarBg/ClashP1Fill
@onready var _clash_p2_fill: ColorRect = $DomainClashHud/ClashBarBg/ClashP2Fill
@onready var _clash_spark: ColorRect = $DomainClashHud/ClashBarBg/ClashSparkLine
@onready var _clash_p1_name: Label = $DomainClashHud/ClashP1Name
@onready var _clash_p2_name: Label = $DomainClashHud/ClashP2Name

var _revancha_cb: Callable
var _menu_cb: Callable
var _story_next_cb: Callable
var _tex_siguiente: Texture2D
var _tex_ver_final: Texture2D
var _last_time_sec: int = -1
var _last_combo: Array[int] = [-1, -1]
var _combat_hud_visible: bool = true
var _clash_active: bool = false
var _last_tag_label: Array[String] = ["", ""]
var _last_tag_badge_txt: Array[String] = ["", ""]
var _last_tag_badge_state: Array[int] = [-1, -1]
var _last_bar_hp: Array[float] = [-1.0, -1.0]
var _last_bar_lag: Array[float] = [-1.0, -1.0]
var _last_bar_mt: Array[float] = [-1.0, -1.0]
var _last_bar_guard: Array[float] = [-1.0, -1.0]
var _last_bar_tag_hp: Array[float] = [-1.0, -1.0]
var _last_bar_full: Array[bool] = [false, false]


func _ready() -> void:
	if ResourceLoader.exists("res://assets/ui/hud_gem_on.png"):
		_gem_on = load("res://assets/ui/hud_gem_on.png") as Texture2D
	if ResourceLoader.exists("res://assets/ui/hud_gem_off.png"):
		_gem_off = load("res://assets/ui/hud_gem_off.png") as Texture2D
	if ResourceLoader.exists("res://assets/ui/btn_siguiente.png"):
		_tex_siguiente = load("res://assets/ui/btn_siguiente.png") as Texture2D
	if ResourceLoader.exists("res://assets/ui/btn_ver_final.png"):
		_tex_ver_final = load("res://assets/ui/btn_ver_final.png") as Texture2D
	GF.attach_glow(self)
	_wire_btn(_btn_story_next, func() -> void:
		if _story_next_cb.is_valid():
			_story_next_cb.call())
	_wire_btn(_btn_revancha, func() -> void:
		if _revancha_cb.is_valid():
			_revancha_cb.call())
	_wire_btn(_btn_menu, func() -> void:
		if _menu_cb.is_valid():
			_menu_cb.call())
	_setup_arcade_bars()


func _setup_arcade_bars() -> void:
	for n in ["P1HpBg", "P1HpLag", "P1HpBar", "P1MeterBg", "P1MeterBar",
			"P2HpBg", "P2HpLag", "P2HpBar", "P2MeterBg", "P2MeterBar"]:
		var node := get_node_or_null(n) as CanvasItem
		if node != null:
			node.visible = false
	for fn in ["P1HpFrame", "P2HpFrame"]:
		var fnode := get_node_or_null(fn) as CanvasItem
		if fnode != null:
			fnode.visible = true
			fnode.z_index = 1
	_bars_canvas = ArcadeBars.new()
	_bars_canvas.size = Vector2(1280.0, 720.0)
	_bars_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bars_canvas.z_index = 0
	add_child(_bars_canvas)
	move_child(_bars_canvas, 0)


func set_coop_mode(on: bool) -> void:
	_coop_enabled = on


func setup(a: Fighter, b: Fighter) -> void:
	layer = 50
	f1 = a
	f2 = b
	var gs := get_node_or_null("/root/GameState")
	if gs != null and bool(gs.get("tournament_mode")):
		var p1_lbl := str(gs.get("tournament_p1_label")).strip_edges()
		var p2_lbl := str(gs.get("tournament_p2_label")).strip_edges()
		var a_nm := a.data.display_name.to_upper()
		var b_nm := b.data.display_name.to_upper()
		_p1_name.text = p1_lbl.to_upper() if p1_lbl.to_upper().contains(a_nm) else ("%s · %s" % [p1_lbl.to_upper(), a_nm])
		_p2_name.text = p2_lbl.to_upper() if p2_lbl.to_upper().contains(b_nm) else ("%s · %s" % [p2_lbl.to_upper(), b_nm])
	else:
		var p1_pre_tag := ("[J1] " if a.pre == "p1_" else "[J2] ") if (_coop_enabled and _tag_enabled) else ""
		_p1_name.text = p1_pre_tag + a.data.display_name.to_upper()
		_p2_name.text = ("%s (CPU)" % b.data.display_name.to_upper()) if b.is_cpu else b.data.display_name.to_upper()
	_p1_name.add_theme_color_override("font_color", a.data.accent)
	_p2_name.add_theme_color_override("font_color", b.data.accent)
	_load_portrait(_p1_portrait, a.data.sprite_dir)
	_load_portrait(_p2_portrait, b.data.sprite_dir)
	_p2_portrait.modulate = Fighter.ALT_PALETTE_MOD if b.alt_palette else Color.WHITE
	_last_time_sec = -1
	_last_combo = [-1, -1]
	_ready_lbl[0].visible = false
	_ready_lbl[1].visible = false
	_last_bar_hp = [-1.0, -1.0]
	_last_bar_lag = [-1.0, -1.0]
	_last_bar_mt = [-1.0, -1.0]
	_last_bar_guard = [-1.0, -1.0]
	_last_bar_full = [false, false]


func setup_tag(p1_partner: Fighter, p2_partner: Fighter) -> void:
	_tag_enabled = (p1_partner != null and p2_partner != null)
	_partners = [p1_partner, p2_partner]
	_tag_cds = [0.0, 0.0]
	_last_tag_label = ["", ""]
	_last_tag_badge_txt = ["", ""]
	_last_tag_badge_state = [-1, -1]
	_last_bar_tag_hp = [-1.0, -1.0]
	if _tag_enabled:
		_ensure_tag_widgets()
		for i in 2:
			_combo[i].position.y = 184.0 if (i == 0 and _coop_enabled) else 166.0
			_sync_tag_thumb(i, _partners[i])
	if _bars_canvas != null:
		_bars_canvas.tag_on = _tag_enabled
		_bars_canvas.queue_redraw()
	for box in _tag_boxes:
		box.visible = _tag_enabled


func _sync_tag_thumb(side: int, p: Fighter) -> void:
	if side >= _tag_thumbs.size() or p == null:
		return
	_load_portrait(_tag_thumbs[side], p.data.sprite_dir)
	_tag_thumbs[side].modulate = Color(0.4, 0.4, 0.45, 0.7) if p.hp <= 0.0 else (Fighter.ALT_PALETTE_MOD if p.alt_palette else Color.WHITE)


func update_tag_state(side: int, active_f: Fighter, partner_f: Fighter, cd: float) -> void:
	if side == 0:
		f1 = active_f
		var p1_pre_tag := ("[J1] " if active_f.pre == "p1_" else "[J2] ") if (_coop_enabled and _tag_enabled) else ""
		_p1_name.text = p1_pre_tag + active_f.data.display_name.to_upper()
		_p1_name.add_theme_color_override("font_color", active_f.data.accent)
		_load_portrait(_p1_portrait, active_f.data.sprite_dir)
		_p1_portrait.modulate = Fighter.ALT_PALETTE_MOD if active_f.alt_palette else Color.WHITE
	else:
		f2 = active_f
		_p2_name.text = ("%s (CPU)" % active_f.data.display_name.to_upper()) if active_f.is_cpu else active_f.data.display_name.to_upper()
		_p2_name.add_theme_color_override("font_color", active_f.data.accent)
		_load_portrait(_p2_portrait, active_f.data.sprite_dir)
		_p2_portrait.modulate = Fighter.ALT_PALETTE_MOD if active_f.alt_palette else Color.WHITE
	_lag_val[side] = clampf(active_f.hp / active_f.data.max_hp, 0.0, 1.0)
	_partners[side] = partner_f
	_tag_cds[side] = cd
	_last_bar_hp[side] = -1.0
	_last_bar_lag[side] = -1.0
	_last_bar_mt[side] = -1.0
	_last_bar_guard[side] = -1.0
	_last_bar_tag_hp[side] = -1.0
	_last_tag_label[side] = ""
	_last_tag_badge_txt[side] = ""
	_last_tag_badge_state[side] = -1
	_sync_tag_thumb(side, partner_f)


func set_gauntlet_progress(cur: int, total: int) -> void:
	if _tag_boxes.size() > 1 and _tag_boxes[1] != null:
		_tag_boxes[1].visible = false
	if _bars_canvas != null:
		_bars_canvas.hide_p2_tag = true
		_bars_canvas.queue_redraw()
	if _gauntlet_lbl == null:
		_gauntlet_lbl = Label.new()
		_gauntlet_lbl.position = Vector2(1018.0, 118.0)
		_gauntlet_lbl.size = Vector2(240.0, 32.0)
		_gauntlet_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_gauntlet_lbl.add_theme_font_size_override("font_size", 20)
		_gauntlet_lbl.add_theme_color_override("font_color", Color("ffd166"))
		_gauntlet_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		_gauntlet_lbl.add_theme_constant_override("outline_size", 5)
		add_child(_gauntlet_lbl)
	_gauntlet_lbl.text = "JEFE %d / %d" % [cur, total]


func set_tag_cooldowns(cd0: float, cd1: float) -> void:
	_tag_cds[0] = cd0
	_tag_cds[1] = cd1


func set_coop_assist(enabled: bool, cd: float, charges: int, bench_pre: String) -> void:
	if _coop_assist_lbl == null:
		return
	if not enabled:
		_coop_assist_lbl.visible = false
		return
	_coop_assist_lbl.visible = true
	var who := "J1" if bench_pre == "p1_" else "J2"
	if charges <= 0:
		_coop_assist_lbl.text = "%s ASIST: AGOTADA" % who
		_coop_assist_lbl.add_theme_color_override("font_color", Color("94a3b8"))
	elif cd > 0.0:
		_coop_assist_lbl.text = "%s ASIST: %ds (%d)" % [who, ceili(cd), charges]
		_coop_assist_lbl.add_theme_color_override("font_color", Color("ffb703"))
	else:
		var assist_pid := 1 if bench_pre == "p1_" else 2
		var gs := get_node_or_null("/root/GameState")
		var assist_key := str(gs.call("get_action_prompt", assist_pid, "assist")) if gs != null else "X"
		_coop_assist_lbl.text = "%s ASIST [%s]: %d LISTO" % [who, assist_key, charges]
		_coop_assist_lbl.add_theme_color_override("font_color", Color("80ed99"))


func _ensure_tag_widgets() -> void:
	if not _tag_boxes.is_empty():
		return
	for side in 2:
		var is_p1 := (side == 0)
		var box := Control.new()
		box.position = Vector2(22.0 if is_p1 else 1018.0, 112.0)
		box.size = Vector2(240.0, 50.0)
		box.z_index = 2
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var frame := TextureRect.new()
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		frame.custom_minimum_size = Vector2(46.0, 46.0)
		frame.position = Vector2(0.0 if is_p1 else 194.0, 2.0)
		frame.size = Vector2(46.0, 46.0)
		var fpath := "res://assets/ui/hud_portrait_%s.png" % ("p1" if is_p1 else "p2")
		if ResourceLoader.exists(fpath):
			frame.texture = load(fpath) as Texture2D
		box.add_child(frame)

		var tr := TextureRect.new()
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(36.0, 36.0)
		tr.position = Vector2(5.0 if is_p1 else 199.0, 7.0)
		tr.size = Vector2(36.0, 36.0)
		tr.flip_h = not is_p1
		box.add_child(tr)

		var lbl := Label.new()
		lbl.position = Vector2(52.0 if is_p1 else 46.0, 2.0)
		lbl.size = Vector2(138.0, 18.0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if is_p1 else HORIZONTAL_ALIGNMENT_RIGHT
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.add_theme_color_override("font_outline_color", Color("0b0614"))
		lbl.add_theme_constant_override("outline_size", 4)
		box.add_child(lbl)

		var hp_frame := TextureRect.new()
		hp_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hp_frame.stretch_mode = TextureRect.STRETCH_SCALE
		hp_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hp_frame.size = Vector2(200.0, 23.5)
		hp_frame.position = Vector2(46.0, 20.4) if is_p1 else Vector2(-6.0, 20.4)
		var hp_path := "res://assets/ui/hud_hp_frame_%s.png" % ("p1" if is_p1 else "p2")
		if ResourceLoader.exists(hp_path):
			hp_frame.texture = load(hp_path) as Texture2D
		box.add_child(hp_frame)

		var dummy_bar := Panel.new()
		dummy_bar.visible = false
		box.add_child(dummy_bar)

		var badge := Label.new()
		badge.position = Vector2(250.0 if is_p1 else -46.0, 20.0)
		badge.size = Vector2(36.0, 24.0)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_theme_font_size_override("font_size", 12)
		badge.add_theme_color_override("font_color", Color("33ff73"))
		badge.add_theme_color_override("font_outline_color", Color("0b0614"))
		badge.add_theme_constant_override("outline_size", 4)
		var bdg_st := StyleBoxFlat.new()
		bdg_st.bg_color = Color(0.08, 0.06, 0.16, 0.94)
		bdg_st.border_color = Color("33ff73")
		bdg_st.set_border_width_all(2)
		bdg_st.border_width_bottom = 3
		bdg_st.set_corner_radius_all(6)
		badge.add_theme_stylebox_override("normal", bdg_st)
		box.add_child(badge)

		add_child(box)
		if is_p1 and _coop_assist_lbl == null:
			_coop_assist_lbl = Label.new()
			_coop_assist_lbl.position = Vector2(52.0, 44.0)
			_coop_assist_lbl.size = Vector2(168.0, 18.0)
			_coop_assist_lbl.add_theme_font_size_override("font_size", 11)
			_coop_assist_lbl.add_theme_color_override("font_color", Color("80ed99"))
			_coop_assist_lbl.add_theme_color_override("font_outline_color", Color("0b0614"))
			_coop_assist_lbl.add_theme_constant_override("outline_size", 4)
			_coop_assist_lbl.visible = false
			box.add_child(_coop_assist_lbl)
		_tag_boxes.append(box)
		_tag_thumbs.append(tr)
		_tag_labels.append(lbl)
		_tag_bars.append(dummy_bar)
		_tag_badges.append(badge)


func _load_portrait(tr: TextureRect, sprite_dir: String) -> void:
	var path := "res://assets/characters/%s/idle/idle_00.png" % sprite_dir
	if sprite_dir.is_empty() or not ResourceLoader.exists(path):
		return
	var tex := load(path) as Texture2D
	if tex == null:
		return
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	if tw >= 400.0 and th >= 400.0:
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(tw * 0.285, th * 0.055, tw * 0.43, th * 0.43)
		tr.texture = atlas
	else:
		tr.texture = tex


func _set_panel_color(p: Panel, bg: Color) -> void:
	var sb := p.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.bg_color = bg


var _full_pulse_accum: float = 0.0


func _process(delta: float) -> void:
	if f1 == null or f2 == null:
		return
	_full_pulse_accum += delta
	var pulse_tick := _full_pulse_accum >= 0.05
	if pulse_tick:
		_full_pulse_accum = 0.0
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.01)
	var bars_dirty := false
	for i in 2:
		var f: Fighter = f1 if i == 0 else f2
		var other: Fighter = f2 if i == 0 else f1
		var ratio := clampf(f.hp / f.data.max_hp, 0.0, 1.0)
		_lag_val[i] = move_toward(_lag_val[i], ratio, delta * 0.45) if _lag_val[i] > ratio else ratio
		var lag_v: float = float(_lag_val[i])
		var mt_ratio := clampf(f.meter / 100.0, 0.0, 1.0)
		var guard_ratio := clampf(f.guard / Fighter.MAX_GUARD, 0.0, 1.0)
		var full := f.meter >= 100.0
		if _bars_canvas == null:
			var w := BAR_W * ratio
			var lw := BAR_W * lag_v
			var mw := MT_W * mt_ratio
			_hp[i].size.x = w
			_hp_lag[i].size.x = lw
			_meter[i].size.x = mw
			if i == 1:
				_hp[i].position.x = P2_RIGHT_EDGE - w
				_hp_lag[i].position.x = P2_RIGHT_EDGE - lw
				_meter[i].position.x = (P2_RIGHT_EDGE - 3.0) - mw
			var hp_col := Color("ff4d4d") if ratio < 0.25 else Color("ffb703")
			_set_panel_color(_hp[i], hp_col)
			_set_panel_color(_meter[i], Color("33ff73").lerp(Color.WHITE, pulse * 0.35) if full else Color("00e5ff"))
		else:
			if absf(ratio - _last_bar_hp[i]) > 0.0005 or absf(lag_v - _last_bar_lag[i]) > 0.0005 or absf(mt_ratio - _last_bar_mt[i]) > 0.0005 or absf(guard_ratio - _last_bar_guard[i]) > 0.0005 or full != _last_bar_full[i] or (full and pulse_tick):
				_last_bar_hp[i] = ratio
				_last_bar_lag[i] = lag_v
				_last_bar_mt[i] = mt_ratio
				_last_bar_guard[i] = guard_ratio
				_last_bar_full[i] = full
				bars_dirty = true
			_bars_canvas.hp[i] = ratio
			_bars_canvas.lag[i] = lag_v
			_bars_canvas.mt[i] = mt_ratio
			_bars_canvas.guard[i] = guard_ratio
			_bars_canvas.full[i] = full
			_bars_canvas.pulse = pulse
		var want_ready := _combat_hud_visible and full and not f.domain_on
		if _ready_lbl[i].visible != want_ready:
			_ready_lbl[i].visible = want_ready
		if other.combo_taken != _last_combo[i]:
			_last_combo[i] = other.combo_taken
			_combo[i].text = ("%d HIT!" % other.combo_taken) if other.combo_taken >= 2 else ""
		if _tag_enabled and i < _tag_boxes.size() and _partners[i] != null:
			var p: Fighter = _partners[i]
			var pratio := clampf(p.hp / p.data.max_hp, 0.0, 1.0)
			if _bars_canvas != null:
				if absf(pratio - _last_bar_tag_hp[i]) > 0.0005:
					_last_bar_tag_hp[i] = pratio
					bars_dirty = true
				_bars_canvas.tag_hp[i] = pratio
			var bench_pre_tag := ("[J1] " if p.pre == "p1_" else "[J2] ") if (i == 0 and _coop_enabled and _tag_enabled) else ""
			var next_tag_lbl := bench_pre_tag + p.data.display_name.to_upper()
			if next_tag_lbl != _last_tag_label[i]:
				_last_tag_label[i] = next_tag_lbl
				_tag_labels[i].text = next_tag_lbl
			var bdg := _tag_badges[i]
			var key_hint := "IA"
			if not (i == 1 and f.is_cpu):
				var tag_pid := (1 if p.pre == "p1_" else 2) if (i == 0 and _coop_enabled) else (1 if i == 0 else 2)
				var gs_tag := get_node_or_null("/root/GameState")
				if gs_tag != null:
					key_hint = str(gs_tag.call("get_action_prompt", tag_pid, "tag"))
				else:
					key_hint = "RB" if (i == 0 and _coop_enabled) else ("Q" if i == 0 else "U")
			var next_state := 0
			var next_txt := key_hint
			if p.hp <= 0.0:
				next_state = 2
				next_txt = "K.O."
			elif _tag_cds[i] > 0.0:
				next_state = 1
				next_txt = "%.1fs" % _tag_cds[i]
			if next_txt != _last_tag_badge_txt[i]:
				_last_tag_badge_txt[i] = next_txt
				bdg.text = next_txt
			if next_state != _last_tag_badge_state[i]:
				_last_tag_badge_state[i] = next_state
				var bdg_st := bdg.get_theme_stylebox("normal") as StyleBoxFlat
				if next_state == 2:
					bdg.add_theme_color_override("font_color", Color("ff4d4d"))
					if bdg_st != null:
						bdg_st.border_color = Color("ff4d4d")
					_tag_thumbs[i].modulate = Color(0.4, 0.4, 0.45, 0.7)
				elif next_state == 1:
					bdg.add_theme_color_override("font_color", Color("ffb703"))
					if bdg_st != null:
						bdg_st.border_color = Color("ffb703")
				else:
					bdg.add_theme_color_override("font_color", Color("33ff73"))
					if bdg_st != null:
						bdg_st.border_color = Color("33ff73")
					_tag_thumbs[i].modulate = Fighter.ALT_PALETTE_MOD if p.alt_palette else Color.WHITE
	if bars_dirty and _bars_canvas != null:
		_bars_canvas.queue_redraw()


func set_time(t: float) -> void:
	var sec := maxi(0, ceili(t))
	if sec != _last_time_sec:
		_last_time_sec = sec
		_timer_lbl.text = str(sec)


func set_arcade_badge(txt: String) -> void:
	var gs := get_node_or_null("/root/GameState")
	var mob_touch := (gs != null and bool(gs.call("should_show_touch_controls")))
	if _arcade_badge == null:
		_arcade_badge = Label.new()
		_arcade_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_arcade_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_arcade_badge.add_theme_color_override("font_color", Color("ffd166"))
		_arcade_badge.add_theme_color_override("font_outline_color", Color("0b0614"))
		_arcade_badge.add_theme_constant_override("outline_size", 5)
		add_child(_arcade_badge)
	_arcade_badge.position = Vector2(390.0, 140.0 if mob_touch else 114.0)
	_arcade_badge.size = Vector2(500.0, 20.0 if mob_touch else 22.0)
	_arcade_badge.add_theme_font_size_override("font_size", 12 if mob_touch else 13)
	_arcade_badge.text = txt
	_arcade_badge.visible = not txt.is_empty()


func set_wins(w: Array) -> void:
	var gs := get_node_or_null("/root/GameState")
	var single_round := (gs != null and bool(gs.get("tournament_mode")) and int(gs.get("tournament_wins_needed")) == 1)
	for i in 4:
		var side := 0 if i < 2 else 1
		var idx := i % 2
		_pips[i].visible = not (single_round and idx == 1)
		var won: bool = w[side] > idx
		var tex := _gem_on if won else _gem_off
		if tex != null:
			_pips[i].texture = tex


static func _is_major_banner(text: String) -> bool:
	var up := text.to_upper()
	for kw: String in ["RONDA", "¡PELEA!", "¡K.O.!", "¡TIEMPO!", "EMPATE", "¡REMÁTALO!", "REMATE FINAL", "GANA", "GAME OVER", "CAMPEÓN"]:
		if up.contains(kw):
			return true
	return false


func banner(text: String, color: Color = Color.WHITE, sub: String = "", dur: float = 1.2, compact: bool = false) -> void:
	var gs := get_node_or_null("/root/GameState")
	var mob_touch := (gs != null and bool(gs.call("should_show_touch_controls")))
	var use_compact := compact or (mob_touch and dur > 0.0 and not _is_major_banner(text))
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var font := _banner.get_theme_font("font")
	var fs := ((28 if text.length() <= 16 else 24) if mob_touch else (32 if text.length() <= 16 else 26)) if use_compact else ((52 if mob_touch else 64) if text.length() <= 12 else (42 if mob_touch else 50))
	var max_w := 1020.0 if use_compact else 1060.0
	if font != null:
		while fs > (20 if use_compact else 28) and font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x > max_w:
			fs -= 2
	_banner.add_theme_font_size_override("font_size", fs)
	_banner.offset_left = 40.0
	_banner.offset_right = 1240.0
	if use_compact:
		_banner.offset_top = 166.0 if mob_touch else 140.0
		_banner.offset_bottom = 200.0 if mob_touch else 176.0
	else:
		_banner.offset_top = 172.0
		_banner.offset_bottom = 246.0
	_banner.text = text
	_banner.add_theme_color_override("font_color", color)

	var sub_font := _sub.get_theme_font("font")
	var fs_sub := (16 if mob_touch else 18) if use_compact else (22 if mob_touch else 26)
	if sub_font != null and not sub.is_empty():
		while fs_sub > (14 if use_compact else 17) and sub_font.get_string_size(sub, HORIZONTAL_ALIGNMENT_CENTER, -1, fs_sub).x > max_w:
			fs_sub -= 2
	_sub.add_theme_font_size_override("font_size", fs_sub)
	_sub.offset_left = 60.0
	_sub.offset_right = 1220.0
	if use_compact:
		_sub.offset_top = 198.0 if mob_touch else 174.0
		_sub.offset_bottom = 224.0 if mob_touch else 198.0
	else:
		_sub.offset_top = 244.0
		_sub.offset_bottom = 278.0
	_sub.text = sub

	_banner.modulate.a = 1.0
	_sub.modulate.a = 1.0
	_banner.scale = Vector2(1.08, 1.08) if use_compact else Vector2(1.18, 1.18)
	_banner.pivot_offset = Vector2(600, 18 if use_compact else 37)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_banner, "scale", Vector2.ONE, 0.14 if use_compact else 0.16)
	var hold_dur := minf(dur, 0.75 if mob_touch else 0.80) if use_compact else dur
	if hold_dur > 0.0:
		_tween.tween_interval(hold_dur)
		_tween.tween_property(_banner, "modulate:a", 0.0, 0.22 if use_compact else 0.25)
		_tween.parallel().tween_property(_sub, "modulate:a", 0.0, 0.22 if use_compact else 0.25)


func clear_banner() -> void:
	_banner.text = ""
	_sub.text = ""


func set_domain_clash(active: bool, split_x: float = 0.5, p1_name: String = "", p2_name: String = "", c1: Color = Color.CYAN, c2: Color = Color.RED, title: String = "CHOQUE DE DOMINIOS") -> void:
	_clash_active = active
	if _clash_hud == null:
		return
	_clash_hud.visible = active and _combat_hud_visible
	if not active:
		return
	var s := clampf(split_x, 0.05, 0.95)
	var inner_w := 594.0
	var div_x := 3.0 + inner_w * s
	_clash_title.text = title
	_clash_p1_fill.offset_left = 3.0
	_clash_p1_fill.offset_right = div_x
	_clash_p1_fill.color = c1
	_clash_p2_fill.offset_left = div_x
	_clash_p2_fill.offset_right = 597.0
	_clash_p2_fill.color = c2
	_clash_spark.offset_left = div_x - 3.0
	_clash_spark.offset_right = div_x + 3.0
	_clash_p1_name.text = p1_name
	_clash_p1_name.add_theme_color_override("font_color", c1)
	_clash_p2_name.text = p2_name
	_clash_p2_name.add_theme_color_override("font_color", c2)


func _wire_btn(tb: TextureButton, cb: Callable) -> void:
	tb.focus_mode = Control.FOCUS_ALL
	if tb.size != Vector2.ZERO:
		tb.pivot_offset = tb.size * 0.5
	elif tb.custom_minimum_size != Vector2.ZERO:
		tb.pivot_offset = tb.custom_minimum_size * 0.5
	tb.mouse_entered.connect(func() -> void:
		Sfx.play("ui_hover", -4.0)
		tb.scale = Vector2(1.07, 1.07)
		tb.modulate = Color(1.12, 1.12, 1.12, 1.0))
	tb.mouse_exited.connect(func() -> void:
		if not tb.has_focus():
			tb.scale = Vector2.ONE
			tb.modulate = Color.WHITE)
	tb.focus_entered.connect(func() -> void:
		tb.scale = Vector2(1.07, 1.07)
		tb.modulate = Color(1.12, 1.12, 1.12, 1.0))
	tb.focus_exited.connect(func() -> void:
		tb.scale = Vector2.ONE
		tb.modulate = Color.WHITE)
	tb.button_down.connect(func() -> void: tb.scale = Vector2(0.95, 0.95))
	tb.button_up.connect(func() -> void:
		tb.scale = Vector2(1.07, 1.07) if (tb.is_hovered() or tb.has_focus()) else Vector2.ONE)
	tb.pressed.connect(func() -> void:
		var st := get_node_or_null("/root/SceneTransition")
		if st != null and bool(st.get("_busy")):
			return
		Sfx.play("ui_click")
		cb.call())


func show_menu(items: Dictionary) -> void:
	var vals := items.values()
	var is_story_next := items.has("Siguiente nivel") or items.has("Ver final") or items.has("Continuar historia")
	_menu_cb = items.get("Menú principal", vals[1] if vals.size() > 1 else Callable())
	if is_story_next:
		var key_next := "Ver final" if items.has("Ver final") else ("Siguiente nivel" if items.has("Siguiente nivel") else "Continuar historia")
		_story_next_cb = items.get(key_next, Callable())
		if key_next == "Ver final":
			if _tex_ver_final != null:
				_btn_story_next.texture_normal = _tex_ver_final
			_btn_story_next.tooltip_text = "VER FINAL"
		else:
			if _tex_siguiente != null:
				_btn_story_next.texture_normal = _tex_siguiente
			_btn_story_next.tooltip_text = "SIGUIENTE NIVEL"
		_btn_story_next.visible = _story_next_cb.is_valid()
		_revancha_cb = Callable()
		_btn_revancha.visible = false
	else:
		_btn_story_next.visible = false
		_story_next_cb = Callable()
		var retry_key := "Revancha" if items.has("Revancha") else ("Reintentar capítulo" if items.has("Reintentar capítulo") else "")
		_revancha_cb = items.get(retry_key, Callable()) if not retry_key.is_empty() else (vals[0] if (not items.has("Menú principal") and vals.size() > 0) else Callable())
		_btn_revancha.visible = _revancha_cb.is_valid()
	_btn_menu.visible = _menu_cb.is_valid()
	_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	_menu.visible = true
	var vis_btns: Array = []
	if _btn_story_next != null and _btn_story_next.visible:
		vis_btns.append(_btn_story_next)
	if _btn_revancha.visible:
		vis_btns.append(_btn_revancha)
	if _btn_menu.visible:
		vis_btns.append(_btn_menu)
	if not vis_btns.is_empty():
		GF.wire_vertical(vis_btns)
		var first_btn := vis_btns[0] as Control
		first_btn.grab_focus()
		first_btn.call_deferred("grab_focus")


func set_combat_hud_visible(show_hud: bool) -> void:
	_combat_hud_visible = show_hud
	var legacy := ["P1HpBg", "P1HpLag", "P1HpBar", "P1MeterBg", "P1MeterBar",
		"P2HpBg", "P2HpLag", "P2HpBar", "P2MeterBg", "P2MeterBar"]
	for child in get_children():
		if child is CanvasItem and child != _banner and child != _sub and child != _menu:
			if child.name in legacy:
				child.visible = false
			elif child == _ready_lbl[0] or child == _ready_lbl[1] or child == _clash_hud:
				continue
			else:
				child.visible = show_hud
	_ready_lbl[0].visible = show_hud and f1 != null and f1.meter >= 100.0 and not f1.domain_on
	_ready_lbl[1].visible = show_hud and f2 != null and f2.meter >= 100.0 and not f2.domain_on
	if _clash_hud != null:
		_clash_hud.visible = show_hud and _clash_active
	if show_hud and _arcade_badge != null and _arcade_badge.text.is_empty():
		_arcade_badge.visible = false
	if show_hud and not _tag_enabled:
		for box in _tag_boxes:
			box.visible = false
	elif show_hud and _bars_canvas != null and _bars_canvas.hide_p2_tag and _tag_boxes.size() > 1 and _tag_boxes[1] != null:
		_tag_boxes[1].visible = false
	if show_hud:
		var gs := get_node_or_null("/root/GameState")
		if gs != null and bool(gs.get("tournament_mode")) and int(gs.get("tournament_wins_needed")) == 1:
			_pips[1].visible = false
			_pips[3].visible = false


class ArcadeBars extends Control:
	var hp: Array[float] = [1.0, 1.0]
	var lag: Array[float] = [1.0, 1.0]
	var mt: Array[float] = [0.0, 0.0]
	var guard: Array[float] = [1.0, 1.0]
	var full: Array[bool] = [false, false]
	var tag_on: bool = false
	var hide_p2_tag: bool = false
	var tag_hp: Array[float] = [1.0, 1.0]
	var pulse: float = 0.0

	func _draw() -> void:
		# P1 HP + Meter dentro del marco hud_hp_frame_p1.png (102..562, 12..66)
		_draw_trap_hp(PackedVector2Array([Vector2(150.0, 28.0), Vector2(532.0, 28.0), Vector2(510.0, 50.0), Vector2(167.0, 50.0)]), hp[0], lag[0], false)
		_draw_meter_bar(110.0, 66.0, 410.0, 11.0, 8.0, mt[0], full[0], false)
		# P2 HP + Meter espejo exacto dentro de hud_hp_frame_p2.png (718..1178, 12..66)
		_draw_trap_hp(PackedVector2Array([Vector2(748.0, 28.0), Vector2(1129.0, 28.0), Vector2(1111.0, 50.0), Vector2(770.0, 50.0)]), hp[1], lag[1], true)
		_draw_meter_bar(760.0, 66.0, 410.0, 11.0, -8.0, mt[1], full[1], true)
		if tag_on:
			_draw_fighting_bar(96.0, 138.0, 153.0, 12.0, 6.0, tag_hp[0], tag_hp[0], false, Color("3a86ff"), false)
			if not hide_p2_tag:
				_draw_fighting_bar(1031.0, 138.0, 153.0, 12.0, -6.0, tag_hp[1], tag_hp[1], true, Color("e63946"), false)
		# Escudos segmentados de Guardia en las esquinas inferiores
		_draw_guard_bar(54.0, 678.0, 244.0, 18.0, 7.0, guard[0], false, Color("3a86ff"))
		_draw_guard_bar(978.0, 678.0, 244.0, 18.0, -7.0, guard[1], true, Color("e63946"))

	func _draw_guard_bar(x: float, y: float, w: float, h: float, skew: float, val: float, align_right: bool, team_col: Color) -> void:
		var v := clampf(val, 0.0, 1.0)
		var c_top: Color
		var c_bot: Color
		if v < 0.35:
			c_top = Color("ff4d4d").lerp(Color("ff9e00"), pulse)
			c_bot = Color("c9184a")
		elif v < 0.60:
			c_top = Color("ffd166")
			c_bot = Color("f77f00")
		else:
			c_top = Color("70f3ff")
			c_bot = Color("0284c7")

		# Carcasa oscura biselada con borde del color de equipo
		var bg_pts := _skew_poly(x, y, w, h, skew)
		draw_colored_polygon(bg_pts, Color(0.05, 0.04, 0.12, 0.88))

		# 5 segmentos brillantes (20% cada uno) con relleno parcial en el segmento activo
		var segs := 5
		var gap := 4.0
		var pad_x := 4.0
		var seg_w := (w - pad_x * 2.0 - gap * float(segs - 1)) / float(segs)
		var inner_h := h - 6.0
		var inner_skew := skew * (inner_h / h)
		for s in segs:
			var idx := (segs - 1 - s) if align_right else s
			var sx := x + pad_x + float(idx) * (seg_w + gap)
			var seg_bg := _skew_poly(sx, y + 3.0, seg_w, inner_h, inner_skew)
			draw_colored_polygon(seg_bg, Color(0.11, 0.13, 0.24, 0.85))
			var seg_frac := clampf((v - float(s) * 0.20) / 0.20, 0.0, 1.0)
			if seg_frac > 0.01:
				var fw := seg_w * seg_frac
				var fx := (sx + seg_w - fw) if align_right else sx
				var f_pts := _skew_poly(fx, y + 3.0, fw, inner_h, inner_skew)
				draw_polygon(f_pts, PackedColorArray([c_top, c_top, c_bot, c_bot]))
				var hi_pts := _skew_sub_top(fx, y + 3.0, fw, inner_h * 0.38, inner_h, inner_skew)
				draw_colored_polygon(hi_pts, Color(1, 1, 1, 0.30))

		var loop := bg_pts
		loop.append(bg_pts[0])
		draw_polyline(loop, Color("0b0614"), 4.0)
		draw_polyline(loop, Color("ff4d4d") if v < 0.35 else team_col, 2.0)

		# Insignia octogonal con escudo vectorial al extremo exterior
		var badge_c := Vector2((x + w + 22.0) if align_right else (x - 16.0), y + h * 0.5)
		var oct := PackedVector2Array([
			badge_c + Vector2(-13, -6), badge_c + Vector2(-6, -13),
			badge_c + Vector2(6, -13), badge_c + Vector2(13, -6),
			badge_c + Vector2(13, 6), badge_c + Vector2(6, 13),
			badge_c + Vector2(-6, 13), badge_c + Vector2(-13, 6),
		])
		draw_colored_polygon(oct, Color(0.05, 0.04, 0.12, 0.94))
		var oct_loop := oct
		oct_loop.append(oct[0])
		draw_polyline(oct_loop, Color("0b0614"), 3.5)
		draw_polyline(oct_loop, team_col, 2.0)
		var shield := PackedVector2Array([
			badge_c + Vector2(0, -8),
			badge_c + Vector2(7, -5),
			badge_c + Vector2(6, 2),
			badge_c + Vector2(0, 8),
			badge_c + Vector2(-6, 2),
			badge_c + Vector2(-7, -5),
		])
		draw_colored_polygon(shield, c_top)
		var shield_loop := shield
		shield_loop.append(shield[0])
		draw_polyline(shield_loop, Color("0b0614"), 1.8)

		# Etiqueta GUARDIA discreta sobre el extremo interior
		var font := ThemeDB.fallback_font
		if font != null:
			var txt_x := (x + 8.0) if align_right else (x + w - 58.0)
			draw_string_outline(font, Vector2(txt_x, y - 5.0), "GUARDIA", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 4, Color("0b0614"))
			draw_string(font, Vector2(txt_x, y - 5.0), "GUARDIA", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, c_top)

	func _skew_poly(x: float, y: float, w: float, h: float, skew: float) -> PackedVector2Array:
		var s_top := maxf(0.0, skew)
		var s_bot := maxf(0.0, -skew)
		return PackedVector2Array([
			Vector2(x + s_top, y),
			Vector2(x + w + s_top, y),
			Vector2(x + w + s_bot, y + h),
			Vector2(x + s_bot, y + h),
		])

	func _skew_sub_top(x: float, y: float, w: float, h_sub: float, h_full: float, skew: float) -> PackedVector2Array:
		var t := h_sub / maxf(1.0, h_full)
		var s_top := maxf(0.0, skew)
		var s_bot := maxf(0.0, -skew)
		var b_off_l := lerpf(s_top, s_bot, t)
		return PackedVector2Array([
			Vector2(x + s_top, y),
			Vector2(x + w + s_top, y),
			Vector2(x + w + b_off_l, y + h_sub),
			Vector2(x + b_off_l, y + h_sub),
		])

	func _draw_fighting_bar(x: float, y: float, w: float, h: float, skew: float, val: float, lag_v: float, align_right: bool, team_col: Color, with_frame: bool = true) -> void:
		var bg_pts := _skew_poly(x, y, w, h, skew)
		draw_colored_polygon(bg_pts, Color(0.05, 0.04, 0.12, 0.94))
		# Barra de daño retrasado (lag)
		if lag_v > val + 0.002:
			var lw := w * clampf(lag_v, 0.0, 1.0)
			var lx := (x + w - lw) if align_right else x
			draw_colored_polygon(_skew_poly(lx, y + 2.0, lw, h - 4.0, skew * ((h - 4.0) / h)), Color("ff2a55"))
		# Relleno principal con gradiente vertical
		if val > 0.002:
			var fw := w * clampf(val, 0.0, 1.0)
			var fx := (x + w - fw) if align_right else x
			var inner_skew := skew * ((h - 4.0) / h)
			var top_c: Color
			var bot_c: Color
			if val < 0.25:
				top_c = Color("ff6b6b")
				bot_c = Color("c9184a")
			elif val < 0.55:
				top_c = Color("ffd166")
				bot_c = Color("f77f00")
			else:
				top_c = Color("80ed99")
				bot_c = Color("2ec4b6")
			var f_pts := _skew_poly(fx, y + 2.0, fw, h - 4.0, inner_skew)
			draw_polygon(f_pts, PackedColorArray([top_c, top_c, bot_c, bot_c]))
			# Brillo glass superior siguiendo exactamente la pendiente del paralelogramo
			var hi_pts := _skew_sub_top(fx, y + 2.0, fw, (h - 4.0) * 0.36, h - 4.0, inner_skew)
			draw_colored_polygon(hi_pts, Color(1, 1, 1, 0.28))
		# Divisiones cada 20%
		for s in range(1, 5):
			var frac := float(s) * 0.2
			var lx := x + w * frac
			var s_top := maxf(0.0, skew)
			var s_bot := maxf(0.0, -skew)
			draw_line(Vector2(lx + s_top, y + 2.0), Vector2(lx + s_bot, y + h - 2.0), Color(0.04, 0.03, 0.09, 0.55), 2.0)
		# Marco exterior oscuro + borde team + filete dorado (solo si no usa textura externa)
		if with_frame:
			var frame_loop := bg_pts
			frame_loop.append(bg_pts[0])
			draw_polyline(frame_loop, Color("0b0614"), 5.0)
			draw_polyline(frame_loop, team_col, 2.5)
			draw_line(bg_pts[0], bg_pts[1], Color("ffd166"), 1.5)

	func _draw_trap_hp(q: PackedVector2Array, val: float, lag_v: float, align_right: bool) -> void:
		# q = [arriba-izq, arriba-der, abajo-der, abajo-izq]: sigue exactamente la ventana trapezoidal del marco.
		var tl := q[0]
		var tr := q[1]
		var br := q[2]
		var bl := q[3]
		draw_colored_polygon(q, Color(0.05, 0.04, 0.12, 0.94))
		if lag_v > val + 0.002:
			var l0 := (1.0 - clampf(lag_v, 0.0, 1.0)) if align_right else 0.0
			var l1 := 1.0 if align_right else clampf(lag_v, 0.0, 1.0)
			draw_colored_polygon(PackedVector2Array([tl.lerp(tr, l0), tl.lerp(tr, l1), bl.lerp(br, l1), bl.lerp(br, l0)]), Color("ff2a55"))
		if val > 0.002:
			var v := clampf(val, 0.0, 1.0)
			var t0 := (1.0 - v) if align_right else 0.0
			var t1 := 1.0 if align_right else v
			var top_c: Color
			var bot_c: Color
			if val < 0.25:
				top_c = Color("ff6b6b")
				bot_c = Color("c9184a")
			elif val < 0.55:
				top_c = Color("ffd166")
				bot_c = Color("f77f00")
			else:
				top_c = Color("80ed99")
				bot_c = Color("2ec4b6")
			var a := tl.lerp(tr, t0)
			var b := tl.lerp(tr, t1)
			var c := bl.lerp(br, t1)
			var d := bl.lerp(br, t0)
			draw_polygon(PackedVector2Array([a, b, c, d]), PackedColorArray([top_c, top_c, bot_c, bot_c]))
			draw_colored_polygon(PackedVector2Array([a, b, b.lerp(c, 0.36), a.lerp(d, 0.36)]), Color(1, 1, 1, 0.28))
		for s in range(1, 5):
			var fr := float(s) * 0.2
			draw_line(tl.lerp(tr, fr), bl.lerp(br, fr), Color(0.04, 0.03, 0.09, 0.55), 2.0)
	func _draw_meter_bar(x: float, y: float, w: float, h: float, skew: float, val: float, is_full: bool, align_right: bool) -> void:
		var bg_pts := _skew_poly(x, y, w, h, skew)
		draw_colored_polygon(bg_pts, Color(0.04, 0.07, 0.14, 0.92))
		if val > 0.002:
			var fw := w * clampf(val, 0.0, 1.0)
			var fx := (x + w - fw) if align_right else x
			var c_top := Color("33ff73").lerp(Color.WHITE, pulse * 0.4) if is_full else Color("48cae4")
			var c_bot := Color("00b4d8") if not is_full else Color("2dc653")
			draw_polygon(_skew_poly(fx, y + 2.0, fw, h - 4.0, skew), PackedColorArray([c_top, c_top, c_bot, c_bot]))
		var loop := bg_pts
		loop.append(bg_pts[0])
		draw_polyline(loop, Color("0b0614"), 3.5)
		draw_polyline(loop, Color("33ff73") if is_full else Color("00b4d8"), 1.5)
		for seg in [0.25, 0.50, 0.75]:
			var sx: float = x + w * float(seg)
			draw_line(Vector2(sx + skew, y), Vector2(sx, y + h), Color("0b0614"), 2.5)
