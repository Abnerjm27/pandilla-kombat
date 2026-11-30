extends Control
## Mapa vertical animado de la Torre Arcade (8 pisos, cámara deslizante, SpriteRig de luchadores y premios).

const GF := preload("res://ui/gamepad_focus.gd")
const GLOW_TEX := preload("res://assets/ui/particula_glow.png")
const FLOOR_STEP := 124.0
const TOP_FLOOR_Y := 112.0

@onready var _tower_bg: TextureRect = $TowerBg
@onready var _glow_canvas: Control = $GlowCanvas
@onready var _btn_abandonar: TextureButton = $TopBar/BtnAbandonar
@onready var _score_lbl: Label = $TopBar/ScoreLabel
@onready var _credits_lbl: Label = $TopBar/CreditsLabel
@onready var _mode_diff_lbl: Label = $TopBar/ModeDiffLabel

@onready var _viewport: Control = $TowerViewport
@onready var _track: Control = $TowerViewport/TowerTrack
@onready var _floors_box: Control = $TowerViewport/TowerTrack/FloorsContainer
@onready var _player_plat: Polygon2D = $TowerViewport/TowerTrack/PlayerPlatform
@onready var _player_anchor: Node2D = $TowerViewport/TowerTrack/PlayerPlatform/PlayerAnchor
@onready var _ally_anchor: Node2D = $TowerViewport/TowerTrack/PlayerPlatform/AllyAnchor
@onready var _rival_plat: Polygon2D = $TowerViewport/TowerTrack/RivalPlatform
@onready var _rival_anchor: Node2D = $TowerViewport/TowerTrack/RivalPlatform/RivalAnchor
@onready var _rival_ally_anchor: Node2D = $TowerViewport/TowerTrack/RivalPlatform/RivalAllyAnchor

@onready var _floor_badge: Label = $FloorCard/FloorBadge
@onready var _rival_name: Label = $FloorCard/RivalName
@onready var _stage_name: Label = $FloorCard/StageName
@onready var _mod_panel: PanelContainer = $FloorCard/ModPanel
@onready var _mod_title: Label = $FloorCard/ModPanel/ModVBox/ModTitle
@onready var _mod_desc: Label = $FloorCard/ModPanel/ModVBox/ModDesc
@onready var _btn_fight: TextureButton = $FloorCard/BtnFightFloor

@onready var _victory_overlay: ColorRect = $VictoryOverlay
@onready var _champ_slot: Node2D = $VictoryOverlay/ChampPanel/ChampStage/ChampSpriteSlot
@onready var _champ_stats: Label = $VictoryOverlay/ChampPanel/ChampStats
@onready var _btn_new_tower: TextureButton = $VictoryOverlay/ChampPanel/BtnNewTower
@onready var _btn_main_menu: TextureButton = $VictoryOverlay/ChampPanel/BtnMainMenu

var _particles: Array[Dictionary] = []
var _floor_panels: Array[PanelContainer] = []
var _p1_rig: SpriteRig = null
var _ally_rig: SpriteRig = null
var _rival_rig: SpriteRig = null
var _rival_ally_rig: SpriteRig = null
var _champ_rig: SpriteRig = null
var _pending_dirs: Dictionary = {}
var _fx_t: float = 0.0


func _ready() -> void:
	Sfx.play_bgm("bgm_menu")
	GF.attach_glow(self)

	if GameState.arcade_floors.is_empty():
		GameState.start_arcade_run(GameState.p1_id, GameState.p1_partner_id, GameState.arcade_tag_mode, GameState.arcade_difficulty)

	_wire_tex_btn(_btn_abandonar, func() -> void:
		GameState.arcade_mode = false
		SceneTransition.change_scene("res://scenes/arcade_select.tscn"))
	_wire_tex_btn(_btn_fight, _launch_floor_match)
	_wire_tex_btn(_btn_new_tower, func() -> void:
		GameState.arcade_mode = false
		SceneTransition.change_scene("res://scenes/arcade_select.tscn"))
	_wire_tex_btn(_btn_main_menu, func() -> void:
		GameState.arcade_mode = false
		SceneTransition.change_scene("res://scenes/main_menu.tscn"))
	GF.wire_horizontal([_btn_new_tower, _btn_main_menu])

	_glow_canvas.draw.connect(_on_glow_draw)
	for i in 22:
		_particles.append({
			"pos": Vector2(randf_range(20.0, 1260.0), randf_range(70.0, 710.0)),
			"vy": randf_range(-34.0, -14.0),
			"sc": randf_range(0.10, 0.24),
			"a": randf_range(0.25, 0.72),
		})

	_score_lbl.text = "PUNTAJE: %d" % GameState.arcade_score
	var hearts := "♥".repeat(maxi(0, GameState.arcade_credits))
	_credits_lbl.text = "CRÉDITOS: %s" % (hearts if not hearts.is_empty() else "0")
	var mtxt := ("2v2 CO-OP" if GameState.coop_mode else "2v2") if GameState.arcade_tag_mode else "1v1"
	_mode_diff_lbl.text = "%s · %s" % [mtxt, GameState.get_difficulty_name(GameState.arcade_difficulty)]

	_build_floor_plaques()
	_mount_fighters()

	if GameState.arcade_completed:
		_show_champion_overlay()
	else:
		_refresh_floor_card()
		_animate_camera_and_ascent()
		_btn_fight.grab_focus()


func _process(delta: float) -> void:
	_fx_t += delta
	for p: Dictionary in _particles:
		p["pos"] = (p["pos"] as Vector2) + Vector2(sin(_fx_t + float(p["sc"]) * 12.0) * 8.0 * delta, float(p["vy"]) * delta)
		if (p["pos"] as Vector2).y < 60.0:
			p["pos"] = Vector2(randf_range(20.0, 1260.0), 715.0)
	_glow_canvas.queue_redraw()

	for slot_key in _pending_dirs.keys().duplicate():
		var sdir := str(_pending_dirs[slot_key])
		var frames := SpriteRig.poll_preview_frames(sdir)
		if frames != null:
			_attach_rig_to(slot_key, frames)
			_pending_dirs.erase(slot_key)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Sfx.play("ui_click")
		GameState.arcade_mode = false
		SceneTransition.change_scene("res://scenes/arcade_select.tscn")
		get_viewport().set_input_as_handled()


func _on_glow_draw() -> void:
	for p: Dictionary in _particles:
		var pos: Vector2 = p["pos"]
		var sc: float = float(p["sc"])
		var sz := Vector2(64, 64) * sc
		_glow_canvas.draw_texture_rect(GLOW_TEX, Rect2(pos - sz * 0.5, sz), false, Color(0.55, 0.85, 1.0, float(p["a"])))


func _get_preview_sprite_dir(c: CharacterData) -> String:
	if c == null or c.sprite_dir.is_empty():
		return ""
	var dom_dir := "%s_domain" % c.sprite_dir
	var probe := "res://assets/characters/%s/idle/idle_00.png" % dom_dir
	if ResourceLoader.exists(probe):
		return dom_dir
	return c.sprite_dir


func _floor_y(idx: int) -> float:
	var inv := (ArcadeTowerData.TOTAL_FLOORS - 1) - idx
	return TOP_FLOOR_Y + float(inv) * FLOOR_STEP


func _build_floor_plaques() -> void:
	for c in _floors_box.get_children():
		c.queue_free()
	_floor_panels.clear()

	for idx in GameState.arcade_floors.size():
		var fl: Dictionary = GameState.arcade_floors[idx]
		var fnum := int(fl.get("floor_num", idx + 1))
		var rival := Roster.by_id(str(fl.get("rival_id", "c2")))
		var mod := ArcadeTowerData.get_modifier_info(str(fl.get("mod_id", "none")))
		var role := str(fl.get("role", ""))
		var done := (idx < GameState.arcade_floor_idx) or GameState.arcade_completed
		var active := (idx == GameState.arcade_floor_idx) and not GameState.arcade_completed

		var panel := PanelContainer.new()
		panel.position = Vector2(215.0, _floor_y(idx) - 44.0)
		panel.size = Vector2(404.0, 88.0)
		var st := StyleBoxFlat.new()
		if active:
			st.bg_color = Color(0.14, 0.11, 0.34, 0.96)
			st.border_color = Color("ffd166")
			st.set_border_width_all(3)
		elif done:
			st.bg_color = Color(0.05, 0.16, 0.14, 0.88)
			st.border_color = Color("33ff73")
			st.set_border_width_all(2)
		else:
			st.bg_color = Color(0.05, 0.06, 0.14, 0.84)
			st.border_color = Color(0.32, 0.36, 0.52, 0.75)
			st.set_border_width_all(2)
		st.set_corner_radius_all(14)
		st.content_margin_left = 12
		st.content_margin_right = 12
		st.content_margin_top = 8
		st.content_margin_bottom = 8
		panel.add_theme_stylebox_override("panel", st)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		panel.add_child(hb)

		var num_lbl := Label.new()
		num_lbl.custom_minimum_size = Vector2(54, 0)
		num_lbl.text = "#%d" % fnum
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		num_lbl.add_theme_font_size_override("font_size", 24)
		num_lbl.add_theme_color_override("font_color", Color("ffd166") if active else (Color("33ff73") if done else Color("94a3b8")))
		hb.add_child(num_lbl)

		var thumb := TextureRect.new()
		thumb.custom_minimum_size = Vector2(54, 54) if GameState.arcade_tag_mode else Vector2(62, 62)
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb.texture = SpriteRig.get_portrait_texture(_get_preview_sprite_dir(rival))
		hb.add_child(thumb)

		var r2: CharacterData = null
		if GameState.arcade_tag_mode:
			r2 = Roster.by_id(str(fl.get("rival_partner_id", "c3")))
			var r2_thumb := TextureRect.new()
			r2_thumb.custom_minimum_size = Vector2(46, 46)
			r2_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			r2_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r2_thumb.texture = SpriteRig.get_portrait_texture(_get_preview_sprite_dir(r2))
			hb.add_child(r2_thumb)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_child(info)

		var r_lbl := Label.new()
		var suffix := (" · " + role) if not role.is_empty() else ""
		if GameState.arcade_tag_mode and r2 != null:
			r_lbl.text = "%s + %s%s" % [rival.display_name.to_upper(), r2.display_name.to_upper(), suffix]
			r_lbl.add_theme_font_size_override("font_size", 15)
		else:
			r_lbl.text = rival.display_name.to_upper() + suffix
			r_lbl.add_theme_font_size_override("font_size", 18)
		r_lbl.clip_text = true
		r_lbl.add_theme_color_override("font_color", rival.accent)
		info.add_child(r_lbl)

		var m_lbl := Label.new()
		m_lbl.text = "✓ SUPERADO" if done else ("%s %s" % [str(mod["icon"]), str(mod["name"])])
		m_lbl.add_theme_font_size_override("font_size", 13)
		m_lbl.add_theme_color_override("font_color", Color("80ed99") if done else Color("cbd5e1"))
		info.add_child(m_lbl)

		_floors_box.add_child(panel)
		_floor_panels.append(panel)


func _mount_fighters() -> void:
	var p1 := Roster.by_id(GameState.p1_id)
	_request_rig("p1", _get_preview_sprite_dir(p1))
	_ally_anchor.visible = GameState.arcade_tag_mode
	_rival_ally_anchor.visible = GameState.arcade_tag_mode
	if GameState.arcade_tag_mode:
		var ally := Roster.by_id(GameState.p1_partner_id)
		_request_rig("ally", _get_preview_sprite_dir(ally))
	var cur_fl: Dictionary = GameState.arcade_floors[clampi(GameState.arcade_floor_idx, 0, GameState.arcade_floors.size() - 1)]
	var rival := Roster.by_id(str(cur_fl.get("rival_id", "c2")))
	_request_rig("rival", _get_preview_sprite_dir(rival))
	if GameState.arcade_tag_mode:
		var r2 := Roster.by_id(str(cur_fl.get("rival_partner_id", "c3")))
		_request_rig("rival_ally", _get_preview_sprite_dir(r2))
	if GameState.arcade_completed:
		_request_rig("champ", _get_preview_sprite_dir(p1))


func _request_rig(slot_key: String, sprite_dir: String) -> void:
	if sprite_dir.is_empty():
		return
	if SpriteRig.has_preview_cache(sprite_dir):
		_attach_rig_to(slot_key, SpriteRig.get_preview_frames(sprite_dir))
	elif DisplayServer.get_name() != "headless":
		_pending_dirs[slot_key] = sprite_dir
		SpriteRig.request_preview_threaded(sprite_dir)


func _attach_rig_to(slot_key: String, frames: SpriteFrames) -> void:
	if frames == null:
		return
	var rig := SpriteRig.new()
	rig.sprite_frames = frames
	rig.offset = Vector2(0, -232)
	var sc := 0.56 if slot_key == "champ" else (0.32 if (slot_key == "ally" or slot_key == "rival_ally") else 0.40)
	rig.scale = Vector2(sc, sc)
	if slot_key == "rival" or slot_key == "rival_ally":
		rig.flip_h = true
	if slot_key == "ally" or slot_key == "rival_ally":
		rig.z_index = -1
	var anim_name := "win" if (slot_key == "champ" and frames.has_animation("win")) else "idle"
	rig.play(anim_name)
	match slot_key:
		"p1":
			if _p1_rig != null: _p1_rig.queue_free()
			_p1_rig = rig
			_player_anchor.add_child(rig)
		"ally":
			if _ally_rig != null: _ally_rig.queue_free()
			_ally_rig = rig
			_ally_anchor.add_child(rig)
		"rival":
			if _rival_rig != null: _rival_rig.queue_free()
			_rival_rig = rig
			_rival_anchor.add_child(rig)
		"rival_ally":
			if _rival_ally_rig != null: _rival_ally_rig.queue_free()
			_rival_ally_rig = rig
			_rival_ally_anchor.add_child(rig)
		"champ":
			if _champ_rig != null: _champ_rig.queue_free()
			_champ_rig = rig
			_champ_slot.add_child(rig)


func _animate_camera_and_ascent() -> void:
	var cur_idx := clampi(GameState.arcade_floor_idx, 0, GameState.arcade_floors.size() - 1)
	var target_y := _floor_y(cur_idx) + 34.0
	_rival_plat.position.y = target_y
	var start_idx := maxi(0, cur_idx - 1) if GameState.arcade_just_advanced else cur_idx
	_player_plat.position.y = _floor_y(start_idx) + 34.0

	var view_h := _viewport.size.y
	var track_h := _track.size.y
	var desired_scroll := clampf(-(target_y - view_h * 0.52), -(track_h - view_h), 0.0)
	var start_scroll := clampf(-(_floor_y(start_idx) + 34.0 - view_h * 0.52), -(track_h - view_h), 0.0)
	_track.position.y = start_scroll

	var bg_shift := -float(cur_idx) * 14.0
	if GameState.arcade_just_advanced:
		GameState.arcade_just_advanced = false
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(_player_plat, "position:y", target_y, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(_track, "position:y", desired_scroll, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(_tower_bg, "position:y", bg_shift, 0.85)
		Sfx.play("jump")
	else:
		_player_plat.position.y = target_y
		_track.position.y = desired_scroll
		_tower_bg.position.y = bg_shift


func _refresh_floor_card() -> void:
	var idx := clampi(GameState.arcade_floor_idx, 0, GameState.arcade_floors.size() - 1)
	var fl: Dictionary = GameState.arcade_floors[idx]
	var fnum := int(fl.get("floor_num", idx + 1))
	var role := str(fl.get("role", ""))
	_floor_badge.text = ("PISO %d · %s" % [fnum, role]) if not role.is_empty() else ("PISO %d / %d" % [fnum, ArcadeTowerData.TOTAL_FLOORS])
	var rival := Roster.by_id(str(fl.get("rival_id", "c2")))
	if GameState.arcade_tag_mode:
		var r2 := Roster.by_id(str(fl.get("rival_partner_id", "c3")))
		_rival_name.text = "VS %s + %s" % [rival.display_name.to_upper(), r2.display_name.to_upper()]
	else:
		_rival_name.text = "VS %s" % rival.display_name.to_upper()
	_rival_name.add_theme_color_override("font_color", rival.accent)
	_stage_name.text = "Escenario: %s" % _stage_display_name(str(fl.get("stage_layers", "")))

	var mod := ArcadeTowerData.get_modifier_info(str(fl.get("mod_id", "none")))
	_mod_title.text = "%s %s" % [str(mod["icon"]), str(mod["name"])]
	_mod_title.add_theme_color_override("font_color", Color(str(mod.get("color", "#38bdf8"))))
	_mod_desc.text = str(mod["desc"])


func _stage_display_name(layers: String) -> String:
	for st: Dictionary in GameState.VERSUS_STAGES:
		if str(st.get("layers", "")) == layers:
			return str(st.get("name", "Arena"))
	return layers.get_file().capitalize()


func _launch_floor_match() -> void:
	Sfx.play("ui_click")
	GameState.prepare_arcade_floor(GameState.arcade_floor_idx)
	SceneTransition.change_scene("res://scenes/match.tscn")


func _show_champion_overlay() -> void:
	var medal := ArcadeTowerData.medal_for_score(GameState.arcade_score)
	var lines := [
		"PUNTAJE TOTAL: %d PTS" % GameState.arcade_score,
		"MEDALLA OBTENIDA: ★ %s ★" % medal,
		"CRÉDITOS RESTANTES: %d / 3" % GameState.arcade_credits,
		"MODO: %s · %s" % ["2v2 RELEVO" if GameState.arcade_tag_mode else "1v1 SOLO", GameState.get_difficulty_name(GameState.arcade_difficulty)],
		"",
		"PREMIOS DESBLOQUEADOS (%d / %d):" % [GameState.arcade_trophies.size(), ArcadeTowerData.TROPHIES.size()],
	]
	for t: Dictionary in ArcadeTowerData.TROPHIES:
		if GameState.has_arcade_trophy(str(t["id"])):
			lines.append("%s %s" % [str(t["icon"]), str(t["name"])])
	_champ_stats.text = "\n".join(lines)
	_victory_overlay.visible = true
	_btn_new_tower.grab_focus()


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
		Sfx.play("ui_click")
		cb.call())
