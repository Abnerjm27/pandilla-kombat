extends RefCounted
## Submódulo de controles, mandos, presets y layout táctil para `GameState`.


static func get_connected_joypad_ids(gs: Node) -> Array[int]:
	if int(gs.test_joy_count_override) >= 0:
		var mock: Array[int] = []
		var cnt: int = int(gs.test_joy_count_override)
		for i in cnt:
			mock.append(i)
		return mock
	return Input.get_connected_joypads()


static func get_joypad_count(gs: Node) -> int:
	if int(gs.test_joy_count_override) >= 0:
		return int(gs.test_joy_count_override)
	return Input.get_connected_joypads().size()


static func get_player_joypad_device(gs: Node, pid: int) -> int:
	var pads: Array[int] = get_connected_joypad_ids(gs)
	if pid == 1:
		return pads[0] if pads.size() >= 1 else -1
	return pads[1] if pads.size() >= 2 else -1


static func get_joypad_player(gs: Node, device_id: int) -> int:
	var p1_dev: int = get_player_joypad_device(gs, 1)
	if p1_dev >= 0 and device_id == p1_dev:
		return 1
	var p2_dev: int = get_player_joypad_device(gs, 2)
	if p2_dev >= 0 and device_id == p2_dev:
		return 2
	return 1 if get_joypad_count(gs) <= 1 else 2


static func get_player_input_scheme(gs: Node, pid: int) -> String:
	var jc: int = get_joypad_count(gs)
	if pid == 1:
		if bool(gs.should_show_touch_controls()):
			return "touch"
		return "gamepad" if jc >= 1 else "wasd"
	return "gamepad" if jc >= 2 else ("wasd" if jc == 1 else "arrows")


static func is_playstation_pad(gs: Node, pid: int) -> bool:
	var dev: int = get_player_joypad_device(gs, pid)
	if dev < 0:
		return false
	var jname: String = Input.get_joy_name(dev).to_lower()
	return jname.find("ps") != -1 or jname.find("playstation") != -1 or jname.find("dualshock") != -1 or jname.find("dualsense") != -1 or jname.find("sony") != -1


static func get_action_prompt(gs: Node, pid: int, action: String) -> String:
	var scheme: String = get_player_input_scheme(gs, pid)
	match scheme:
		"touch":
			match action:
				"tag": return "TAG"
				"assist": return "ESP"
				"interact": return "OBJ"
				"domain": return "DOMINIO"
				"light": return "GOLPE"
				"heavy": return "FUERTE"
				"special": return "ESP"
				"block": return "BLOQ"
				"jump": return "ARRIBA"
				"crouch": return "ABAJO"
				"move": return "CRUCETA / STICK"
		"gamepad":
			var ps: bool = is_playstation_pad(gs, pid)
			match action:
				"tag": return "R1" if ps else "RB"
				"assist": return "□" if ps else "X"
				"interact": return "L1" if ps else "LB"
				"domain": return "L2+R2" if ps else "LT+RT"
				"light": return "○" if ps else "B"
				"heavy": return "✕" if ps else "A"
				"special": return "□" if ps else "X"
				"block": return "△" if ps else "Y"
				"jump": return "D-PAD ↑ / STICK"
				"crouch": return "D-PAD ↓ / STICK"
				"move": return "D-PAD / STICK"
		"wasd":
			match action:
				"tag": return "Q"
				"assist": return "H"
				"interact": return "E"
				"domain": return "T"
				"light": return "F"
				"heavy": return "G"
				"special": return "H"
				"block": return "R"
				"jump": return "W"
				"crouch": return "S"
				"move": return "W A S D"
		"arrows":
			match action:
				"tag": return "U"
				"assist": return "P"
				"interact": return "J"
				"domain": return "I"
				"light": return "K"
				"heavy": return "L"
				"special": return "P"
				"block": return "O"
				"jump": return "↑"
				"crouch": return "↓"
				"move": return "FLECHAS"
	return action.to_upper()


static func get_default_touch_positions() -> Dictionary:
	return {
		"dpad": Vector2(142.0, 568.0),
		"light": Vector2(1055.0, 595.0),
		"heavy": Vector2(1178.0, 628.0),
		"special": Vector2(1178.0, 508.0),
		"block": Vector2(1055.0, 480.0),
		"domain": Vector2(1204.0, 386.0),
		"tag": Vector2(944.0, 612.0),
		"interact": Vector2(944.0, 490.0),
		"pause": Vector2(640.0, 108.0),
	}


static func get_default_touch_preset(preset_idx: int, preset_count: int) -> Dictionary:
	var idx: int = clampi(preset_idx, 0, preset_count - 1)
	if idx == 1:
		return {
			"opacity": 0.32,
			"scale": 0.95,
			"move_mode": "joystick",
			"positions": {
				"dpad": Vector2(148.0, 562.0),
				"light": Vector2(1048.0, 578.0),
				"heavy": Vector2(1132.0, 646.0),
				"special": Vector2(1210.0, 568.0),
				"block": Vector2(1130.0, 492.0),
				"domain": Vector2(1206.0, 382.0),
				"tag": Vector2(938.0, 622.0),
				"interact": Vector2(942.0, 502.0),
				"pause": Vector2(640.0, 108.0),
			},
		}
	if idx == 2:
		return {
			"opacity": 0.36,
			"scale": 0.95,
			"move_mode": "joystick",
			"positions": {
				"dpad": Vector2(150.0, 564.0),
				"block": Vector2(150.0, 260.0),
				"domain": Vector2(1140.0, 250.0),
				"interact": Vector2(1015.0, 290.0),
				"light": Vector2(1038.0, 588.0),
				"heavy": Vector2(1166.0, 626.0),
				"special": Vector2(1166.0, 504.0),
				"tag": Vector2(920.0, 616.0),
				"pause": Vector2(640.0, 108.0),
			},
		}
	return {
		"opacity": 0.38,
		"scale": 1.0,
		"move_mode": "dpad",
		"positions": get_default_touch_positions(),
	}


static func sanitize_touch_preset(preset_idx: int, raw: Dictionary, preset_count: int) -> Dictionary:
	var base: Dictionary = get_default_touch_preset(preset_idx, preset_count)
	var base_pos: Dictionary = base.get("positions", get_default_touch_positions())
	var raw_pos: Variant = raw.get("positions", {})
	var clean_pos: Dictionary = {}
	for k: String in base_pos.keys():
		var v: Variant = raw_pos.get(k, base_pos[k]) if raw_pos is Dictionary else base_pos[k]
		clean_pos[k] = v if v is Vector2 else base_pos[k]
	return {
		"opacity": clampf(float(raw.get("opacity", base.get("opacity", 0.38))), 0.15, 1.00),
		"scale": clampf(float(raw.get("scale", base.get("scale", 1.0))), 0.70, 1.35),
		"move_mode": "joystick" if str(raw.get("move_mode", base.get("move_mode", "dpad"))) == "joystick" else "dpad",
		"positions": clean_pos,
	}


static func ensure_touch_presets(gs: Node) -> void:
	var presets: Array[Dictionary] = gs.touch_presets
	var count: int = int(gs.TOUCH_PRESET_COUNT)
	if presets.size() != count:
		presets.clear()
		for i in range(count):
			presets.append(get_default_touch_preset(i, count))
	gs.touch_active_preset = clampi(int(gs.touch_active_preset), 0, count - 1)


static func apply_active_preset_to_vars(gs: Node) -> void:
	ensure_touch_presets(gs)
	var idx: int = int(gs.touch_active_preset)
	var presets: Array[Dictionary] = gs.touch_presets
	var count: int = int(gs.TOUCH_PRESET_COUNT)
	var p: Dictionary = sanitize_touch_preset(idx, presets[idx], count)
	presets[idx] = p
	gs.touch_opacity = float(p.get("opacity", 0.38))
	gs.touch_scale = float(p.get("scale", 1.0))
	gs.touch_move_mode = str(p.get("move_mode", "dpad"))
	gs.touch_positions = (p.get("positions", {}) as Dictionary).duplicate()


static func get_touch_preset(gs: Node, idx: int) -> Dictionary:
	ensure_touch_presets(gs)
	var count: int = int(gs.TOUCH_PRESET_COUNT)
	var i: int = clampi(idx, 0, count - 1)
	var presets: Array[Dictionary] = gs.touch_presets
	return sanitize_touch_preset(i, presets[i], count)


static func set_touch_preset(gs: Node, idx: int, data: Dictionary) -> void:
	ensure_touch_presets(gs)
	var count: int = int(gs.TOUCH_PRESET_COUNT)
	var i: int = clampi(idx, 0, count - 1)
	var presets: Array[Dictionary] = gs.touch_presets
	presets[i] = sanitize_touch_preset(i, data, count)
	if i == int(gs.touch_active_preset):
		apply_active_preset_to_vars(gs)


static func select_touch_preset(gs: Node, idx: int, persist: bool = true) -> void:
	ensure_touch_presets(gs)
	var count: int = int(gs.TOUCH_PRESET_COUNT)
	gs.touch_active_preset = clampi(idx, 0, count - 1)
	apply_active_preset_to_vars(gs)
	if persist:
		save_touch_layout(gs)
	else:
		gs.touch_layout_changed.emit()


static func get_touch_position(gs: Node, key: String) -> Vector2:
	var defs: Dictionary = get_default_touch_positions()
	var pos_map: Dictionary = gs.touch_positions
	var val: Variant = pos_map.get(key, defs.get(key, Vector2(640.0, 360.0)))
	return val if val is Vector2 else defs.get(key, Vector2(640.0, 360.0))


static func load_touch_layout(gs: Node) -> void:
	var count: int = int(gs.TOUCH_PRESET_COUNT)
	gs.touch_active_preset = 0
	var presets: Array[Dictionary] = gs.touch_presets
	presets.clear()
	for i in range(count):
		presets.append(get_default_touch_preset(i, count))
	var cfg := ConfigFile.new()
	if cfg.load(str(gs.TOUCH_LAYOUT_PATH)) == OK:
		if cfg.has_section("presets"):
			gs.touch_active_preset = clampi(int(cfg.get_value("presets", "active", 0)), 0, count - 1)
			for i in range(count):
				var sec: String = "preset_%d" % i
				var def_p: Dictionary = get_default_touch_preset(i, count)
				var def_pos: Dictionary = def_p.get("positions", get_default_touch_positions())
				if cfg.has_section(sec):
					var loaded_pos: Dictionary = {}
					for k: String in def_pos.keys():
						var v: Variant = cfg.get_value(sec, "pos_" + k, def_pos[k])
						loaded_pos[k] = v if v is Vector2 else def_pos[k]
					presets[i] = sanitize_touch_preset(i, {
						"opacity": cfg.get_value(sec, "opacity", def_p["opacity"]),
						"scale": cfg.get_value(sec, "scale", def_p["scale"]),
						"move_mode": cfg.get_value(sec, "move_mode", def_p["move_mode"]),
						"positions": loaded_pos,
					}, count)
		else:
			# Migración limpia del formato anterior (1 solo layout) al Preset 1
			var def0: Dictionary = get_default_touch_preset(0, count)
			var def0_pos: Dictionary = def0.get("positions", get_default_touch_positions())
			var mig_pos: Dictionary = {}
			for k: String in def0_pos.keys():
				var v: Variant = cfg.get_value("positions", k, def0_pos[k])
				mig_pos[k] = v if v is Vector2 else def0_pos[k]
			presets[0] = sanitize_touch_preset(0, {
				"opacity": cfg.get_value("style", "opacity", def0["opacity"]),
				"scale": cfg.get_value("style", "scale", def0["scale"]),
				"move_mode": cfg.get_value("style", "move_mode", def0["move_mode"]),
				"positions": mig_pos,
			}, count)
	apply_active_preset_to_vars(gs)


static func save_touch_layout(gs: Node) -> void:
	ensure_touch_presets(gs)
	var count: int = int(gs.TOUCH_PRESET_COUNT)
	var active_idx: int = int(gs.touch_active_preset)
	var presets: Array[Dictionary] = gs.touch_presets
	presets[active_idx] = sanitize_touch_preset(active_idx, {
		"opacity": gs.touch_opacity,
		"scale": gs.touch_scale,
		"move_mode": gs.touch_move_mode,
		"positions": gs.touch_positions,
	}, count)
	apply_active_preset_to_vars(gs)
	var cfg := ConfigFile.new()
	cfg.set_value("presets", "active", active_idx)
	for i in range(count):
		var p: Dictionary = sanitize_touch_preset(i, presets[i], count)
		var sec: String = "preset_%d" % i
		cfg.set_value(sec, "opacity", p["opacity"])
		cfg.set_value(sec, "scale", p["scale"])
		cfg.set_value(sec, "move_mode", p["move_mode"])
		var ppos: Dictionary = p.get("positions", {})
		for k: String in ppos.keys():
			cfg.set_value(sec, "pos_" + k, ppos[k])
	cfg.save(str(gs.TOUCH_LAYOUT_PATH))
	gs.touch_layout_changed.emit()


static func reset_touch_layout(gs: Node) -> void:
	ensure_touch_presets(gs)
	var count: int = int(gs.TOUCH_PRESET_COUNT)
	var active_idx: int = int(gs.touch_active_preset)
	var presets: Array[Dictionary] = gs.touch_presets
	presets[active_idx] = get_default_touch_preset(active_idx, count)
	apply_active_preset_to_vars(gs)
	save_touch_layout(gs)


static func refresh_input_bindings(gs: Node) -> void:
	var pads: Array[int] = get_connected_joypad_ids(gs)
	var jc: int = pads.size()
	var p1_dev: int = pads[0] if jc >= 1 else 0
	var p2_dev: int = pads[1] if jc >= 2 else 1
	var wasd: Dictionary = gs.WASD_KEYS
	var arrows: Dictionary = gs.ARROW_KEYS
	var actions: Array = gs.ACTIONS
	var p1_keys: Dictionary = {} if jc == 1 else wasd
	var p2_keys: Dictionary = {}
	if jc == 1:
		for act: String in actions:
			var combined: Array = []
			combined.append_array(wasd.get(act, []))
			combined.append_array(arrows.get(act, []))
			p2_keys[act] = combined
	else:
		p2_keys = arrows
	for act: String in actions:
		set_action_keys("p1_" + act, p1_keys.get(act, []))
		set_action_keys("p2_" + act, p2_keys.get(act, []))
		set_action_joypad_device("p1_" + act, p1_dev)
		set_action_joypad_device("p2_" + act, p2_dev)
	gs.input_schemes_changed.emit()


static func set_action_joypad_device(action_name: String, dev_id: int) -> void:
	if not InputMap.has_action(action_name):
		return
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
			ev.device = dev_id


static func set_action_keys(action_name: String, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		return
	var existing: Array[InputEvent] = InputMap.action_get_events(action_name).duplicate()
	for ev in existing:
		if ev is InputEventKey:
			InputMap.action_erase_event(action_name, ev)
	for kc in keys:
		var kev := InputEventKey.new()
		kev.physical_keycode = int(kc) as Key
		kev.device = -1
		InputMap.action_add_event(action_name, kev)


static func ensure_extra_key(action_name: String, keycode: int) -> void:
	if not InputMap.has_action(action_name):
		return
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey and existing.physical_keycode == keycode:
			return
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode as Key
	ev.device = -1
	InputMap.action_add_event(action_name, ev)


static func ensure_tag_action(action_name: String, keycode: int) -> void:
	if InputMap.has_action(action_name):
		return
	InputMap.add_action(action_name)
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode as Key
	InputMap.action_add_event(action_name, ev)
