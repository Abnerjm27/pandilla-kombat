class_name MatchIntro
extends CanvasLayer
## Sistema híbrido de presentaciones previas al combate:
## - Si existe res://assets/intros/<personaje>/intro.ogv, reproduce el video cinematográfico + voz.
## - Si no hay video aún, ejecuta una entrada coreografiada en tiempo real con zoom de cámara,
##   VFX, strikers, frases personalizadas y opción de saltar en cualquier momento.

const MotoGirlStrikerClass = preload("res://core/combat/moto_girl_striker.gd")
const BlackoutTeleportClass = preload("res://core/combat/blackout_teleport.gd")
const EloquenceBurstClass = preload("res://core/combat/eloquence_burst.gd")
const BinaryBurstClass = preload("res://core/combat/binary_burst.gd")
const CardBurstClass = preload("res://core/combat/card_burst.gd")
const AmorStrikerClass = preload("res://core/combat/amor_striker.gd")

const BAR_H := 68.0
const VOICE_EXTS := ["ogg", "wav", "mp3"]

var _video_bg: ColorRect
var _video_player: VideoStreamPlayer
var _bar_top: ColorRect
var _bar_bot: ColorRect
var _flash: ColorRect
var _card: PanelContainer
var _card_style: StyleBoxFlat
var _accent_bar: ColorRect
var _mode_badge: Label
var _name_lbl: Label
var _line_lbl: Label
var _skip_lbl: Label
var _voice_player: AudioStreamPlayer

var _running: bool = false
var _skipped: bool = false
var _temp_nodes: Array = []
var _choreo_tweens: Array[Tween] = []


func _init() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func _build_ui() -> void:
	_video_bg = ColorRect.new()
	_video_bg.size = Vector2(1280, 720)
	_video_bg.color = Color.BLACK
	_video_bg.visible = false
	_video_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_video_bg)

	_video_player = VideoStreamPlayer.new()
	_video_player.size = Vector2(1280, 720)
	_video_player.expand = true
	_video_player.visible = false
	_video_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_video_player)

	_bar_top = ColorRect.new()
	_bar_top.position = Vector2(0, -BAR_H)
	_bar_top.size = Vector2(1280, BAR_H)
	_bar_top.color = Color(0.03, 0.02, 0.06, 0.96)
	_bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar_top)

	_bar_bot = ColorRect.new()
	_bar_bot.position = Vector2(0, 720)
	_bar_bot.size = Vector2(1280, BAR_H)
	_bar_bot.color = Color(0.03, 0.02, 0.06, 0.96)
	_bar_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar_bot)

	_card = PanelContainer.new()
	_card.position = Vector2(160, 540)
	_card.custom_minimum_size = Vector2(960, 84)
	_card.size = Vector2(960, 84)
	_card.visible = false
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_style = StyleBoxFlat.new()
	_card_style.bg_color = Color(0.035, 0.048, 0.105, 0.90)
	_card_style.border_color = Color("ffd166")
	_card_style.border_width_left = 7
	_card_style.border_width_top = 2
	_card_style.border_width_right = 2
	_card_style.border_width_bottom = 2
	_card_style.corner_radius_top_left = 4
	_card_style.corner_radius_top_right = 16
	_card_style.corner_radius_bottom_right = 16
	_card_style.corner_radius_bottom_left = 4
	_card_style.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
	_card_style.shadow_size = 16
	_card_style.shadow_offset = Vector2(0, 6)
	_card.add_theme_stylebox_override("panel", _card_style)
	add_child(_card)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 14)
	_card.add_child(margin)

	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 6)
	margin.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)

	_name_lbl = Label.new()
	_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_lbl.add_theme_font_size_override("font_size", 18)
	_name_lbl.add_theme_color_override("font_color", Color("ffd166"))
	_name_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
	_name_lbl.add_theme_constant_override("outline_size", 4)
	_name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(_name_lbl)

	_mode_badge = Label.new()
	_mode_badge.text = "PRESENTACIÓN"
	_mode_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mode_badge.add_theme_font_size_override("font_size", 11)
	_mode_badge.add_theme_color_override("font_color", Color(0.76, 0.84, 0.96, 0.85))
	_mode_badge.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
	_mode_badge.add_theme_constant_override("outline_size", 3)
	_mode_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(_mode_badge)

	_accent_bar = ColorRect.new()
	_accent_bar.custom_minimum_size = Vector2(0, 2)
	_accent_bar.color = Color(1.0, 0.82, 0.4, 0.45)
	_accent_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_accent_bar)

	_line_lbl = Label.new()
	_line_lbl.custom_minimum_size = Vector2(905, 0)
	_line_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_line_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line_lbl.add_theme_font_size_override("font_size", 22)
	_line_lbl.add_theme_color_override("font_color", Color(0.97, 0.98, 1.0, 1.0))
	_line_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 1.0))
	_line_lbl.add_theme_constant_override("outline_size", 5)
	_line_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_line_lbl)

	_skip_lbl = Label.new()
	_skip_lbl.position = Vector2(820, 678)
	_skip_lbl.size = Vector2(440, 26)
	_skip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_skip_lbl.text = "ENTER / ESPACIO / CLIC PARA SALTAR"
	_skip_lbl.add_theme_font_size_override("font_size", 14)
	_skip_lbl.add_theme_color_override("font_color", Color(0.85, 0.85, 0.92, 0.80))
	_skip_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_skip_lbl)

	_flash = ColorRect.new()
	_flash.size = Vector2(1280, 720)
	_flash.color = Color.WHITE
	_flash.modulate.a = 0.0
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)

	_voice_player = AudioStreamPlayer.new()
	_voice_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_voice_player)


func _show_card(speaker: String, line_text: String, accent: Color, badge_text: String) -> void:
	_name_lbl.text = speaker
	_name_lbl.add_theme_color_override("font_color", accent.lerp(Color.WHITE, 0.18))
	_mode_badge.text = badge_text
	_mode_badge.add_theme_color_override("font_color", Color(accent.r, accent.g, accent.b, 0.88).lerp(Color.WHITE, 0.35))
	_card_style.border_color = accent
	_accent_bar.color = Color(accent.r, accent.g, accent.b, 0.55)

	var char_count := line_text.length()
	var font_sz := 22 if char_count <= 66 else (20 if char_count <= 96 else 18)
	_line_lbl.add_theme_font_size_override("font_size", font_sz)
	_line_lbl.text = line_text
	_card.visible = true
	_card.reset_size()
	var target_w := maxf(960.0, _card.size.x)
	var target_h := maxf(84.0, _card.get_combined_minimum_size().y)
	_card.size = Vector2(target_w, target_h)
	var target_pos := Vector2((1280.0 - target_w) * 0.5, 638.0 - target_h)
	_card.position = target_pos
	if DisplayServer.get_name() != "headless" and is_inside_tree():
		_card.modulate.a = 0.0
		_card.position.y = target_pos.y + 10.0
		var tw := create_tween().set_parallel(true)
		tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(_card, "modulate:a", 1.0, 0.22)
		tw.tween_property(_card, "position:y", target_pos.y, 0.22)
	else:
		_card.modulate.a = 1.0


func _input(event: InputEvent) -> void:
	if not _running or _skipped:
		return
	var want_skip := false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
			want_skip = true
	elif event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_START]:
		want_skip = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		want_skip = true
	elif event is InputEventScreenTouch and event.pressed:
		want_skip = true
	if want_skip:
		skip()
		var vp := get_viewport()
		if vp != null:
			vp.set_input_as_handled()


func _new_tween() -> Tween:
	var tw := create_tween()
	_choreo_tweens.append(tw)
	return tw


func _kill_choreo_tweens() -> void:
	for tw in _choreo_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_choreo_tweens.clear()


func skip() -> void:
	_skipped = true
	_kill_choreo_tweens()
	if _video_player != null and _video_player.is_playing():
		_video_player.stop()
	if _voice_player != null and _voice_player.playing:
		_voice_player.stop()


static func find_intro_video(sprite_dir: String) -> String:
	if sprite_dir.is_empty():
		return ""
	var p := "res://assets/intros/%s/intro.ogv" % sprite_dir
	return p if ResourceLoader.exists(p) else ""


static func find_fatality_video(sprite_dir: String, is_transformed: bool = false) -> String:
	if sprite_dir.is_empty():
		return ""
	if is_transformed:
		var pd := "res://assets/fatalities/%s/fatality_domain.ogv" % sprite_dir
		if ResourceLoader.exists(pd):
			return pd
	var p := "res://assets/fatalities/%s/fatality.ogv" % sprite_dir
	return p if ResourceLoader.exists(p) else ""


static func find_domain_video(sprite_dir: String) -> String:
	if sprite_dir.is_empty():
		return ""
	var p := "res://assets/domains/%s/domain.ogv" % sprite_dir
	return p if ResourceLoader.exists(p) else ""


static func find_intro_voice(sprite_dir: String, opp_dir: String) -> String:
	if sprite_dir.is_empty():
		return ""
	if not opp_dir.is_empty():
		for ext: String in VOICE_EXTS:
			var pv := "res://assets/intros/%s/voice_vs_%s.%s" % [sprite_dir, opp_dir, ext]
			if ResourceLoader.exists(pv):
				return pv
	for ext: String in VOICE_EXTS:
		var p := "res://assets/intros/%s/voice.%s" % [sprite_dir, ext]
		if ResourceLoader.exists(p):
			return p
	return ""


func play_match_intro(mc: Node2D, f1: Fighter, f2: Fighter, hud: Hud) -> void:
	_running = true
	_skipped = false
	if hud != null:
		hud.set_combat_hud_visible(false)

	var tw_in := create_tween()
	tw_in.tween_property(_bar_top, "position:y", 0.0, 0.22)
	tw_in.parallel().tween_property(_bar_bot, "position:y", 720.0 - BAR_H, 0.22)
	await _wait_skippable(0.24)

	if not _skipped:
		await _play_fighter_intro(mc, f1, f2, true)
	if not _skipped:
		await _play_fighter_intro(mc, f2, f1, false)

	await _cleanup(mc, f1, f2, hud)


func play_domain_video(_mc: Node2D, f: Fighter, hud: Hud) -> bool:
	var vpath := find_domain_video(f.data.sprite_dir if (f != null and f.data != null) else "")
	if vpath.is_empty():
		queue_free()
		return false
	var stream := load(vpath) as VideoStream
	if stream == null:
		queue_free()
		return false

	_running = true
	_skipped = false
	if hud != null:
		hud.set_combat_hud_visible(false)
	_bar_top.position.y = 0.0
	_bar_bot.position.y = 720.0 - BAR_H
	_show_card(
		"EXPANSIÓN DE DOMINIO · %s" % f.data.display_name.to_upper(),
		str(f.data.domain.get("name", "DOMINIO")).to_upper(),
		f.data.accent,
		"DOMINIO"
	)

	Sfx.set_bgm_duck(true)
	_video_bg.visible = true
	_video_player.visible = true
	_video_player.volume_db = 0.0
	_video_player.stream = stream
	_video_player.play()
	var elapsed: float = 0.0
	while not _skipped and _video_player.is_playing() and elapsed < 12.0:
		if not is_inside_tree():
			break
		var dt: float = float(get_process_delta_time())
		await get_tree().process_frame
		elapsed += dt if dt > 0.0 else (1.0 / 60.0)
	if _video_player.is_playing():
		_video_player.stop()
	_video_player.visible = false
	_video_bg.visible = false
	_card.visible = false
	Sfx.set_bgm_duck(false)
	if hud != null:
		hud.set_combat_hud_visible(true)
	_running = false
	queue_free()
	return true


func play_fatality_video(_mc: Node2D, w: Fighter, _l: Fighter, hud: Hud) -> bool:
	var is_trans := (w != null and (w.domain_on or w.transform_time > 0.0))
	var vpath := find_fatality_video(w.data.sprite_dir if (w != null and w.data != null) else "", is_trans)
	if vpath.is_empty():
		queue_free()
		return false
	var stream := load(vpath) as VideoStream
	if stream == null:
		queue_free()
		return false

	_running = true
	_skipped = false
	if hud != null:
		hud.set_combat_hud_visible(false)
	_bar_top.position.y = 0.0
	_bar_bot.position.y = 720.0 - BAR_H
	_show_card(
		"FATALITY · %s" % w.data.display_name.to_upper(),
		w.data.fatality_name.to_upper(),
		Color("ff3b3b"),
		"REMATE FINAL"
	)

	Sfx.set_bgm_duck(true)
	_video_bg.visible = true
	_video_player.visible = true
	_video_player.volume_db = 0.0
	_video_player.stream = stream
	_video_player.play()
	var elapsed: float = 0.0
	while not _skipped and _video_player.is_playing() and elapsed < 12.0:
		if not is_inside_tree():
			break
		var dt: float = float(get_process_delta_time())
		await get_tree().process_frame
		elapsed += dt if dt > 0.0 else (1.0 / 60.0)
	if _video_player.is_playing():
		_video_player.stop()
	_video_player.visible = false
	_video_bg.visible = false
	_card.visible = false
	_skip_lbl.visible = false
	Sfx.set_bgm_duck(false)

	if not _skipped:
		_flash.modulate.a = 0.75
		var tw_f := create_tween()
		tw_f.tween_property(_flash, "modulate:a", 0.0, 0.25)
		await _wait_skippable(0.25)

	if hud != null:
		hud.set_combat_hud_visible(true)
	_running = false
	queue_free()
	return true


func _play_fighter_intro(mc: Node2D, f: Fighter, opp: Fighter, _is_p1: bool) -> void:
	if f == null or f.data == null or _skipped:
		return
	var gs := get_node_or_null("/root/GameState")
	var is_story := (gs != null and bool(gs.get("story_mode")))
	if not is_story:
		var opp_id: String = opp.data.id if (opp != null and opp.data != null) else ""
		var quote: String = str(f.data.intro_vs.get(opp_id, f.data.intro_line)).strip_edges()
		if not quote.is_empty():
			_show_card(
				f.data.display_name.to_upper(),
				'"%s"' % quote,
				f.data.accent,
				"VERSUS · CARA A CARA"
			)
		else:
			_card.visible = false
	else:
		_card.visible = false
		_name_lbl.text = ""
		_line_lbl.text = ""

	var opp_dir: String = opp.data.sprite_dir if (opp != null and opp.data != null) else ""
	var voice_path := find_intro_voice(f.data.sprite_dir, opp_dir)
	var has_voice := false
	if not voice_path.is_empty():
		var vstream := load(voice_path) as AudioStream
		if vstream != null:
			has_voice = true
			Sfx.set_bgm_duck(true)
			_voice_player.stream = vstream
			_voice_player.play()

	var video_path := "" if is_story else find_intro_video(f.data.sprite_dir)
	if not video_path.is_empty():
		var stream := load(video_path) as VideoStream
		if stream != null:
			Sfx.set_bgm_duck(true)
			_video_bg.visible = true
			_video_player.visible = true
			_video_player.volume_db = -6.0 if has_voice else 0.0
			_video_player.stream = stream
			_video_player.play()
			var elapsed: float = 0.0
			while not _skipped and _video_player.is_playing() and elapsed < 12.0:
				if not is_inside_tree():
					break
				var dt: float = float(get_process_delta_time())
				await get_tree().process_frame
				elapsed += dt if dt > 0.0 else (1.0 / 60.0)
			if _video_player.is_playing():
				_video_player.stop()
			_video_player.visible = false
			_video_bg.visible = false
			_card.visible = false
			Sfx.set_bgm_duck(false)
			if not _skipped:
				_flash.modulate.a = 0.55
				var tw_f := create_tween()
				tw_f.tween_property(_flash, "modulate:a", 0.0, 0.22)
				await _wait_skippable(0.22)
			return

	# Coreografía en tiempo real con zoom de cámara cuando aún no hay video .ogv
	mc.set("cam_override_active", true)
	mc.set("cam_override_pos", Vector2(f.position.x, 355.0))
	mc.set("cam_override_zoom", Vector2(1.22, 1.22))
	await _run_choreography(mc, f)
	_card.visible = false
	if has_voice:
		Sfx.set_bgm_duck(false)


func _run_choreography(mc: Node2D, f: Fighter) -> void:
	var orig_x: float = f.position.x
	var orig_face: int = f.facing
	var gy: float = float(mc.get("GROUND_Y")) if mc.get("GROUND_Y") != null else 600.0
	f.state = Fighter.S.SCRIPTED
	f.vel = Vector2.ZERO

	if f.rig != null and f.rig.sprite_frames != null and f.rig.sprite_frames.has_animation("intro"):
		f.scripted_anim = "intro"
		await _wait_skippable(1.9)
		f.scripted_anim = ""
		return

	match f.data.id:
		"c1":
			f.visible = false
			BinaryBurstClass.spawn(mc, f.position + Vector2(0, -100), 28, Color(0.2, 1.0, 0.45))
			Sfx.play("teleport")
			await _wait_skippable(0.20)
			if _skipped:
				return
			f.visible = true
			f.position = Vector2(orig_x, gy - 130.0)
			var tw1 := _new_tween()
			tw1.tween_property(f, "position:y", gy, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			await _wait_skippable(0.26)
			if _skipped:
				return
			f.scripted_anim = "espresso"
			if f.saiyan_aura != null:
				f.saiyan_aura.active = true
			await _wait_skippable(0.85)
			if f.saiyan_aura != null:
				f.saiyan_aura.active = false
			f.scripted_anim = "idle"
			await _wait_skippable(0.45)

		"c2":
			CardBurstClass.spawn(mc, f.position + Vector2(0, -100), 24, false)
			Sfx.play("teleport")
			f.position.x = orig_x - float(orig_face) * 90.0
			f.scripted_anim = "walk"
			var tw2 := _new_tween()
			tw2.tween_property(f, "position:x", orig_x, 0.42)
			await _wait_skippable(0.45)
			if _skipped:
				return
			f.scripted_anim = "cast_code"
			if f.card_aura != null:
				f.card_aura.active = true
			CardBurstClass.spawn(mc, f.position + Vector2(orig_face * 45.0, -120.0), 14, false)
			await _wait_skippable(0.85)
			if f.card_aura != null:
				f.card_aura.active = false
			f.scripted_anim = "idle"
			await _wait_skippable(0.45)

		"c3":
			f.position.x = orig_x - float(orig_face) * 140.0
			f.scripted_anim = "walk"
			if ResourceLoader.exists("res://assets/vfx/moto/moto_03.png"):
				var moto := Sprite2D.new()
				moto.texture = load("res://assets/vfx/moto/moto_03.png") as Texture2D
				moto.flip_h = (orig_face < 0)
				moto.scale = Vector2(0.68, 0.68)
				moto.position = Vector2(orig_x - float(orig_face) * 240.0, gy - 84.0)
				moto.z_index = 13
				mc.add_child(moto)
				_temp_nodes.append(moto)
				var tw_bike := _new_tween()
				tw_bike.tween_property(moto, "position:x", orig_x + float(orig_face) * 140.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw_bike.tween_property(moto, "modulate:a", 0.0, 0.25)
				tw_bike.tween_callback(moto.queue_free)
			var tw3 := _new_tween()
			tw3.tween_property(f, "position:x", orig_x, 0.45)
			await _wait_skippable(0.46)
			if _skipped:
				return
			var girl: Node2D = MotoGirlStrikerClass.spawn(mc, Vector2(orig_x - float(orig_face) * 58.0, gy), orig_face)
			_temp_nodes.append(girl)
			f.scripted_anim = "cast_code"
			if f.fury_aura != null:
				f.fury_aura.active = true
			Sfx.play("powerup")
			await _wait_skippable(0.95)
			if f.fury_aura != null:
				f.fury_aura.active = false
			f.scripted_anim = "idle"
			await _wait_skippable(0.45)

		"c4":
			f.position.x = orig_x - float(orig_face) * 120.0
			f.scripted_anim = "walk"
			EloquenceBurstClass.spawn(mc, f.position + Vector2(0, -90), 18, true)
			var amor: Node2D = AmorStrikerClass.spawn(mc, Vector2(orig_x - float(orig_face) * 65.0, gy), orig_face, "combo")
			_temp_nodes.append(amor)
			var tw4 := _new_tween()
			tw4.tween_property(f, "position:x", orig_x, 0.48)
			await _wait_skippable(0.50)
			if _skipped:
				return
			f.scripted_anim = "espresso"
			if f.eloquence_aura != null:
				f.eloquence_aura.active = true
			await _wait_skippable(0.85)
			if f.eloquence_aura != null:
				f.eloquence_aura.active = false
			f.scripted_anim = "idle"
			await _wait_skippable(0.45)

		"c5":
			var bo: CanvasLayer = BlackoutTeleportClass.start(mc, f.position)
			_temp_nodes.append(bo)
			await _wait_skippable(0.36)
			if _skipped:
				return
			if is_instance_valid(bo):
				bo.switch_to_spotlight(f.position)
			Sfx.play("powerup")
			f.scripted_anim = "cast_code"
			if f.stress_aura != null:
				f.stress_aura.active = true
			await _wait_skippable(0.95)
			if f.stress_aura != null:
				f.stress_aura.active = false
			f.scripted_anim = "idle"
			await _wait_skippable(0.45)

		"c6":
			f.position.x = orig_x - float(orig_face) * 140.0
			f.scripted_anim = "walk"
			var dream := Label.new()
			dream.text = "💭 😍 💔"
			dream.position = Vector2(orig_x - 36.0, gy - 255.0)
			dream.z_index = 20
			dream.add_theme_font_size_override("font_size", 28)
			mc.add_child(dream)
			_temp_nodes.append(dream)
			var tw6 := _new_tween()
			tw6.tween_property(f, "position:x", orig_x + float(orig_face) * 16.0, 0.55)
			tw6.tween_property(f, "position:x", orig_x, 0.25)
			await _wait_skippable(0.80)
			if _skipped:
				return
			f.scripted_anim = "espresso"
			if f.drunk_aura != null:
				f.drunk_aura.active = true
			Sfx.play("powerup")
			await _wait_skippable(0.85)
			if f.drunk_aura != null:
				f.drunk_aura.active = false
			if is_instance_valid(dream):
				dream.queue_free()
			f.scripted_anim = "idle"
			await _wait_skippable(0.35)

		_:
			f.scripted_anim = "cast_code"
			await _wait_skippable(1.2)
			f.scripted_anim = "idle"
			await _wait_skippable(0.4)


func _wait_skippable(sec: float) -> void:
	var left: float = sec
	while left > 0.0 and not _skipped:
		if not is_inside_tree():
			return
		var dt: float = float(get_process_delta_time())
		await get_tree().process_frame
		left -= dt if dt > 0.0 else (1.0 / 60.0)


func _cleanup(mc: Node2D, f1: Fighter, f2: Fighter, hud: Hud) -> void:
	_kill_choreo_tweens()
	if _video_player != null and _video_player.is_playing():
		_video_player.stop()
	if _voice_player != null and _voice_player.playing:
		_voice_player.stop()
	Sfx.set_bgm_duck(false)

	for n in _temp_nodes:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_temp_nodes.clear()
	get_tree().call_group("projectiles", "queue_free")

	if f1 != null:
		f1.reset_round(-260.0, 1)
		f1.scripted_anim = ""
		f1.ghost = false
		f1.rage_time = 0.0
	if f2 != null:
		f2.reset_round(260.0, -1)
		f2.scripted_anim = ""
		f2.ghost = false
		f2.rage_time = 0.0

	if mc != null:
		mc.set("cam_override_active", false)
		mc.set("cam_override_zoom", Vector2.ONE)

	_card.visible = false
	_skip_lbl.visible = false
	_video_bg.visible = false
	_video_player.visible = false

	var tw_out := create_tween()
	tw_out.tween_property(_bar_top, "position:y", -BAR_H, 0.16)
	tw_out.parallel().tween_property(_bar_bot, "position:y", 720.0, 0.16)
	await tw_out.finished

	if hud != null:
		hud.set_combat_hud_visible(true)
	_running = false
	queue_free()
