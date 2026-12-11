extends RefCounted
## Submódulo visual para Fighter: carga de auras/formas de Dominio, sincronización de SpriteRig y dibujo canvas.

const GLITCH_SHADER: Shader = preload("res://assets/shaders/fighter_glitch.gdshader")


static func setup_auras_and_domain(f: Node2D, d: CharacterData) -> void:
	if f.active_aura != null and is_instance_valid(f.active_aura):
		(f.active_aura as Node).queue_free()
	f.active_aura = null
	f._aura_mode_prop = ""
	f._aura_buff_timer = ""

	f._base_frames = f.rig.sprite_frames if f.rig != null else null
	f._domain_frames = null

	var cfg: Dictionary = FighterAuraRegistry.get_config(d.id)
	if not cfg.is_empty():
		var aura_script: GDScript = cfg.get("script") as GDScript
		if aura_script != null:
			var aura_node: Node2D = aura_script.new()
			aura_node.z_index = -1
			f.add_child(aura_node)
			f.active_aura = aura_node
		f._aura_mode_prop = str(cfg.get("mode_prop", ""))
		f._aura_buff_timer = str(cfg.get("buff_timer", ""))
		_load_domain_frames(f, str(cfg.get("domain_dir", "")), bool(cfg.get("merge_base", true)))
	if d.id == "c4":
		setup_goddess_rig(f)


static func _load_domain_frames(f: Node2D, dir_name: String, merge_base: bool) -> void:
	var dom_rig := SpriteRig.try_create(dir_name)
	if dom_rig == null:
		return
	var df: SpriteFrames = dom_rig.sprite_frames.duplicate() as SpriteFrames if dom_rig.sprite_frames != null else null
	dom_rig.queue_free()
	if df == null:
		return
	f._domain_frames = df
	var base_sf: SpriteFrames = f._base_frames
	if merge_base and base_sf != null:
		for anim_name in base_sf.get_animation_names():
			if not df.has_animation(anim_name):
				df.add_animation(anim_name)
				df.set_animation_speed(anim_name, base_sf.get_animation_speed(anim_name))
				df.set_animation_loop(anim_name, base_sf.get_animation_loop(anim_name))
				for fi in base_sf.get_frame_count(anim_name):
					df.add_frame(anim_name, base_sf.get_frame_texture(anim_name, fi))


static func sync_rig(f: Node2D) -> void:
	if f.rig == null:
		return
	var base_col: Color = f.ALT_PALETTE_MOD if bool(f.alt_palette) else Color.WHITE
	var col_mod: Color = base_col.lerp(Color(2.2, 2.2, 2.2, 1.0), float(f.flash))
	if bool(f.ghost):
		col_mod = Color(1.0, 0.3, 0.45, 0.55) if (f.data != null and f.data.id == "c2") else Color(0.2, 1.0, 0.45, 0.55)
	elif float(f.coffee_time) > 0.0:
		col_mod = col_mod.lerp(Color("ffd6a0"), 0.35)
	elif float(f.curse_16_time) > 0.0:
		col_mod = col_mod.lerp(Color("ff4d5e"), 0.4)
	elif (float(f.rage_time) > 0.0 and not (f._domain_frames != null and f.rig.sprite_frames == f._domain_frames)) or (f.data != null and f.data.id == "c5" and bool(f.domain_on) and f._domain_frames == null):
		if f.data != null and f.data.id == "c5":
			col_mod = col_mod.lerp(Color("9333ea"), 0.56)
		else:
			col_mod = col_mod.lerp(Color("ff7700"), 0.42)
	elif float(f.slow_time) > 0.0:
		col_mod = col_mod.lerp(Color("4cc9f0"), 0.45)
	if int(f.state) == f.S.ATTACK and f.atk != null and bool(f.atk.unblockable) and int(f.sf) < int(f.atk.startup):
		var pulse_gb := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03)
		col_mod = col_mod.lerp(Color(1.65, 0.72, 0.32, 1.0), 0.5 + 0.35 * pulse_gb)
	var has_crouch: bool = f.rig != null and f.rig.sprite_frames.has_animation("crouch")
	var has_ko: bool = f.rig != null and f.rig.sprite_frames.has_animation("ko")
	var sy := 0.7 if (int(f.state) == f.S.CROUCH and not has_crouch) else 1.0
	var rot := -PI * 0.5 * float(f.facing) if (int(f.state) == f.S.KO and not has_ko) else 0.0
	if int(f.state) == f.S.HITSTUN:
		rot = -0.10 * float(f.facing) * clampf(1.0 - float(f.sf) / 12.0, 0.0, 1.0)
	var blocking_now: bool = bool(f._in_block()) or (bool(f.is_blocking()) and f.opp != null and int(f.opp.state) == f.S.ATTACK)
	var walk_back: bool = int(f.state) == f.S.WALK and signf(f.vel.x) != float(f.facing)
	f.rig.sync(int(f.state), f.atk, int(f.facing), col_mod, sy, rot, blocking_now, walk_back, f.vel, maxf(0.0, float(f.ground_y) - f.position.y), str(f.scripted_anim))
	_sync_glitch_shader(f)
	sync_goddess_rig(f, blocking_now)


static func _sync_glitch_shader(f: Node2D) -> void:
	## Activa aberración RGB y desgarre por scanlines sobre el SpriteRig cuando hay glitch_time o en picos de El Bug (c18).
	if f.rig == null:
		return
	var strength := clampf(float(f.glitch_time) * 2.1, 0.0, 1.0)
	if f.data != null and f.data.id == "c18":
		var is_dom := bool(f.domain_on) or float(f.transform_time) > 0.0
		var is_ovc := float(f.coffee_time) > 0.0
		if int(f.state) == f.S.HITSTUN:
			strength = maxf(strength, 0.42 if is_dom else 0.28)
		elif int(f.state) == f.S.ATTACK and f.atk != null and str(f.atk.key) in ["heavy", "sweep", "sb", "sa", "guard_break"]:
			strength = maxf(strength, 0.34 if is_dom else 0.20)
		elif int(f.state) != f.S.KO:
			var period := 0.95 if is_dom else 1.45
			var pulse_w := 0.11 if is_dom else 0.07
			var phase := fmod(float(Time.get_ticks_msec()) * 0.001 + float(f.facing) * 0.31, period)
			if phase < pulse_w:
				strength = maxf(strength, 0.30 if is_dom else (0.22 if is_ovc else 0.14))
	if strength > 0.005:
		var mat: ShaderMaterial = (f.rig.get_meta("glitch_mat") as ShaderMaterial) if f.rig.has_meta("glitch_mat") else null
		if mat == null:
			mat = ShaderMaterial.new()
			mat.shader = GLITCH_SHADER
			f.rig.set_meta("glitch_mat", mat)
		mat.set_shader_parameter("glitch_strength", strength)
		if f.rig.material != mat:
			f.rig.material = mat
	elif f.rig.material != null:
		f.rig.material = null


static func sync_aura_pose(f: Node2D, delta: float = 0.016) -> void:
	## Adapta escala, opacidad y capa de `active_aura` según pose (`CROUCH`, aire, `KO`).
	var aura: Node2D = f.active_aura
	if aura == null or not is_instance_valid(aura):
		return
	aura.z_index = -1
	if int(f.state) == f.S.KO:
		f.set_aura_state(false)
		aura.scale = Vector2.ONE
		aura.modulate.a = 1.0
		return
	var target_scale := Vector2.ONE
	var target_alpha := 1.0
	if int(f.state) == f.S.CROUCH:
		target_scale = Vector2(1.04, 0.72)
		target_alpha = 0.95
	elif not bool(f.grounded()):
		target_scale = Vector2(0.92, 1.08)
		target_alpha = 0.82
	var t_lerp := minf(1.0, maxf(0.0, delta) * 14.0)
	aura.scale = aura.scale.lerp(target_scale, t_lerp)
	aura.modulate.a = lerpf(aura.modulate.a, target_alpha, t_lerp)


static func setup_goddess_rig(f: Node2D) -> void:
	if f.goddess_rig != null and is_instance_valid(f.goddess_rig):
		(f.goddess_rig as Node).queue_free()
		f.goddess_rig = null
	if not ResourceLoader.exists("res://assets/vfx/miguel/goddess/idle/idle_00.png"):
		return
	var sf_g := SpriteFrames.new()
	for anim in ["idle", "l1", "l2", "l3", "heavy", "sweep", "block", "cast"]:
		sf_g.add_animation(anim)
		sf_g.set_animation_speed(anim, 11.0 if anim == "idle" else 16.0)
		sf_g.set_animation_loop(anim, anim in ["idle", "block"])
		for i in 8:
			var p := "res://assets/vfx/miguel/goddess/%s/%s_%02d.png" % [anim, anim, i]
			if ResourceLoader.exists(p):
				var tex := load(p) as Texture2D
				if tex != null:
					sf_g.add_frame(anim, tex)
	var gr := AnimatedSprite2D.new()
	gr.sprite_frames = sf_g
	gr.centered = true
	gr.offset = Vector2(0.0, -220.0)
	gr.z_index = 2
	gr.visible = false
	f.goddess_rig = gr
	f.add_child(gr)


static func sync_goddess_rig(f: Node2D, blocking_now: bool) -> void:
	var gr: AnimatedSprite2D = f.goddess_rig
	if gr == null:
		return
	var transformed: bool = (f.rig != null and f._domain_frames != null and f.rig.sprite_frames == f._domain_frames)
	var show_g: bool = transformed and not (int(f.state) in [f.S.HITSTUN, f.S.KO, f.S.FINISH_STUN])
	gr.visible = show_g
	if not show_g:
		return
	var sc_base: float = absf(f.rig.scale.y)
	gr.scale = Vector2(float(f.facing) * sc_base, sc_base)
	var bob := sin(float(Time.get_ticks_msec()) * 0.005) * 6.0
	gr.position = Vector2(float(f.facing) * 44.0, -68.0 + bob)
	var target_anim := "idle"
	if int(f.state) == f.S.ATTACK and f.atk != null:
		if f.atk.key in ["l1", "l2", "l3", "heavy", "sweep"]:
			target_anim = str(f.atk.key)
		elif f.atk.key == "air":
			target_anim = "l3"
		else:
			target_anim = "cast"
	elif blocking_now or int(f.state) == f.S.BLOCKSTUN:
		target_anim = "block"
	if gr.animation != target_anim and gr.sprite_frames.has_animation(target_anim):
		gr.play(target_anim)
	elif not gr.is_playing() and target_anim == "idle":
		gr.play("idle")


static func needs_canvas_draw(f: Node2D) -> bool:
	if f.data == null:
		return false
	if f.rig == null or float(f.pose_timer) > 0.0:
		return true
	if bool(f.fusion_16_active) and float(f.fusion_16_timer) > 0.0:
		return true
	if float(f.curse_16_time) > 0.0:
		return true
	if bool(f.domain_on) and f.active_aura == null:
		return true
	var gs: Node = f._get_gs()
	return gs != null and bool(gs.debug_boxes)


static func draw_fighter(f: Node2D) -> void:
	if f.data == null or not needs_canvas_draw(f):
		return
	var base_draw_col: Color = f.data.color.lerp(Color("4cc9f0"), 0.45) if bool(f.alt_palette) else f.data.color
	var col: Color = base_draw_col.lerp(Color.WHITE, float(f.flash))
	if bool(f.ghost):
		col = Color(1.0, 0.3, 0.45, 0.45) if f.data.id == "c2" else Color(0.15, 1.0, 0.4, 0.45)
	elif float(f.coffee_time) > 0.0:
		col = col.lerp(Color("c8873a"), 0.2)
	elif float(f.curse_16_time) > 0.0:
		col = col.lerp(Color("e63946"), 0.3)
	elif float(f.slow_time) > 0.0:
		col = col.lerp(Color("4cc9f0"), 0.45)
	var has_crouch: bool = f.rig != null and f.rig.sprite_frames.has_animation("crouch")
	var sy := 0.7 if (int(f.state) == f.S.CROUCH and not has_crouch) else 1.0
	var rot := 0.0
	if int(f.state) == f.S.KO:
		rot = -PI * 0.5 * float(f.facing)
	if bool(f.domain_on) and f.active_aura == null:
		var pulse := sin(Time.get_ticks_msec() * 0.012) * 8.0
		f.draw_arc(Vector2(0, -95), 105.0 + pulse, 0.0, TAU, 48, f.data.accent, 4.0)
	if bool(f.fusion_16_active) and float(f.fusion_16_timer) > 0.0:
		var prog := 1.0 - clampf(float(f.fusion_16_timer) / 1.6, 0.0, 1.0)
		var sep := lerpf(125.0, 8.0, prog)
		var cy := -195.0 - prog * 15.0
		f.draw_line(Vector2(-sep, cy), Vector2(sep, cy), Color("ffd166", 0.55 + prog * 0.45), 3.0 + prog * 4.0)
		f.draw_circle(Vector2(0, cy), 12.0 + prog * 18.0, Color("e63946", 0.25 + prog * 0.45))
		var cw := 44.0 + prog * 8.0
		var ch := 62.0 + prog * 10.0
		f.draw_set_transform(Vector2(-sep, cy), -0.18 * (1.0 - prog), Vector2.ONE)
		f.draw_circle(Vector2.ZERO, cw * 0.65, Color("e63946", 0.22 + prog * 0.25))
		f.draw_texture_rect(f.TEX_CARD_10S, Rect2(-cw * 0.5, -ch * 0.5, cw, ch), false)
		f.draw_set_transform(Vector2(sep, cy), 0.18 * (1.0 - prog), Vector2.ONE)
		f.draw_circle(Vector2.ZERO, cw * 0.65, Color("ffd166", 0.22 + prog * 0.25))
		f.draw_texture_rect(f.TEX_CARD_6H, Rect2(-cw * 0.5, -ch * 0.5, cw, ch), false)
		f.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if float(f.curse_16_time) > 0.0:
		var t := Time.get_ticks_msec() * 0.0035
		for i in 2:
			var ang := t + float(i) * PI
			var base_pt := Vector2(cos(ang) * 85.0, -110.0 + sin(ang) * 22.0)
			f.draw_set_transform(base_pt + Vector2(-14, 0), -0.15, Vector2.ONE)
			f.draw_texture_rect(f.TEX_CARD_10S, Rect2(-14, -20, 28, 40), false)
			f.draw_set_transform(base_pt + Vector2(14, 0), 0.15, Vector2.ONE)
			f.draw_texture_rect(f.TEX_CARD_6H, Rect2(-14, -20, 28, 40), false)
			f.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if f.rig == null:
		f.draw_set_transform(Vector2.ZERO, rot, Vector2(float(f.facing), sy))
		f.draw_rect(Rect2(-25, -80, 20, 80), col.darkened(0.25))
		f.draw_rect(Rect2(5, -80, 20, 80), col.darkened(0.25))
		f.draw_rect(Rect2(-32, -150, 64, 75), col)
		f.draw_rect(Rect2(-32, -85, 64, 10), f.data.accent)
		f.draw_circle(Vector2(0, -178), 27.0, Color(0.84, 0.65, 0.50) if f.data.id == "c4" else col.lightened(0.15))
		if f.data.id == "c4":
			f.draw_circle(Vector2(-8, -200), 14.0, Color("141218"))
			f.draw_circle(Vector2(6, -202), 14.0, Color("141218"))
			f.draw_circle(Vector2(-16, -190), 11.0, Color("141218"))
			f.draw_rect(Rect2(-32, -122, 64, 12), Color("ef4444"))
			f.draw_rect(Rect2(-32, -126, 64, 4), Color.WHITE)
			f.draw_rect(Rect2(-32, -110, 64, 4), Color.WHITE)
			f.draw_rect(Rect2(2, -188, 22, 11), Color(0.95, 0.85, 0.45, 0.65))
			f.draw_rect(Rect2(2, -188, 22, 11), Color("ffd166"), false, 2.0)
		else:
			f.draw_circle(Vector2(12, -182), 6.0, Color.WHITE)
			f.draw_circle(Vector2(14, -182), 3.0, Color.BLACK)
		if int(f.state) == f.S.ATTACK and f.atk != null and int(f.sf) >= int(f.atk.startup) and int(f.sf) < int(f.atk.startup) + int(f.atk.active):
			var reach := float(f.atk.offset.x) + float(f.atk.size.x) * 0.5
			f.draw_rect(Rect2(25, float(f.atk.offset.y) - 14.0, reach - 25.0, 28), f.data.accent)
		else:
			f.draw_rect(Rect2(28, -135, 24, 16), col.darkened(0.1))
		f.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var font := ThemeDB.fallback_font
	if float(f.pose_timer) > 0.0:
		f.draw_string(font, Vector2(-100, -255), str(f.pose_text), HORIZONTAL_ALIGNMENT_CENTER, 200, 30, f.data.accent)
	var gs: Node = f._get_gs()
	if gs != null and bool(gs.debug_boxes):
		var hb_hurt: Rect2 = f.hurtbox()
		f.draw_rect(Rect2(hb_hurt.position - f.position, hb_hurt.size), Color(0, 1, 0, 0.35))
		if int(f.state) == f.S.ATTACK and f.atk != null:
			var hb_hit: Rect2 = f.hitbox()
			f.draw_rect(Rect2(hb_hit.position - f.position, hb_hit.size), Color(1, 0, 0, 0.45))
