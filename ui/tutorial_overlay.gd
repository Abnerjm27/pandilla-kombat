extends CanvasLayer
## Guía interactiva paso a paso adaptable a Teclado PC, Mando Xbox/PlayStation y Móvil Táctil.

const GF := preload("res://ui/gamepad_focus.gd")

const LESSONS := [
	{
		"id": "move",
		"title": "MOVIMIENTO Y SALTO",
		"desc": "Avanza, retrocede o salta en la arena para soltar la pausa.",
		"prompt_actions": ["move", "jump"],
		"check": "move_or_jump",
	},
	{
		"id": "light",
		"title": "GOLPE LIGERO",
		"desc": "Conecta un golpe rápido para iniciar combos.",
		"prompt_actions": ["light"],
		"check": "light",
	},
	{
		"id": "heavy",
		"title": "GOLPE FUERTE",
		"desc": "Remata el combo con un golpe pesado de mayor alcance.",
		"prompt_actions": ["heavy"],
		"check": "heavy",
	},
	{
		"id": "crouch",
		"title": "AGACHARSE",
		"desc": "Agáchate para esquivar proyectiles altos o preparar barrida.",
		"prompt_actions": ["crouch"],
		"check": "crouch",
	},
	{
		"id": "block",
		"title": "BLOQUEO Y GUARDIA",
		"desc": "¡Viene un golpe fuerte! Mantén Bloqueo para proteger tu barra de vida.",
		"prompt_actions": ["block"],
		"check": "block",
	},
	{
		"id": "interact",
		"title": "OBJETOS DEL ESCENARIO",
		"desc": "Acércate al objeto luminoso y lánzalo contra el rival.",
		"prompt_actions": ["interact"],
		"check": "interact",
	},
	{
		"id": "special",
		"title": "HABILIDAD ESPECIAL",
		"desc": "Dispara tu poder especial (combina con direcciones para variantes).",
		"prompt_actions": ["special"],
		"check": "special",
	},
	{
		"id": "domain",
		"title": "EXPANSIÓN DE DOMINIO",
		"desc": "Con la barra de energía al 100%, desata tu Dominio.",
		"prompt_actions": ["domain"],
		"check": "domain",
	},
	{
		"id": "tag",
		"title": "RELEVO 2v2",
		"desc": "Llama a tu compañero de equipo para continuar el combate.",
		"prompt_actions": ["tag"],
		"check": "tag",
	},
]

@onready var _top_card: PanelContainer = $RootControl/TopCard
@onready var _step_badge: Label = $RootControl/TopCard/VBox/HeaderRow/StepBadge
@onready var _device_badge: Label = $RootControl/TopCard/VBox/HeaderRow/DeviceBadge
@onready var _btn_skip: Button = $RootControl/TopCard/VBox/HeaderRow/BtnSkip
@onready var _btn_exit: Button = $RootControl/TopCard/VBox/HeaderRow/BtnExit
@onready var _title_lbl: Label = $RootControl/TopCard/VBox/TitleLabel
@onready var _desc_lbl: Label = $RootControl/TopCard/VBox/DescLabel
@onready var _key_pill: Label = $RootControl/TopCard/VBox/PromptRow/KeyPill
@onready var _success_lbl: Label = $RootControl/TopCard/VBox/PromptRow/SuccessLabel

@onready var _complete_overlay: ColorRect = $RootControl/CompleteOverlay
@onready var _complete_panel: PanelContainer = $RootControl/CompleteOverlay/CompletePanel
@onready var _btn_replay: Button = $RootControl/CompleteOverlay/CompletePanel/CompleteVBox/CompleteBtns/BtnReplay
@onready var _btn_finish_menu: Button = $RootControl/CompleteOverlay/CompletePanel/CompleteVBox/CompleteBtns/BtnFinishMenu

var _mc: Node = null
var _step_idx: int = 0
var _phase: String = "wait"  # "wait" | "play" | "complete"
var _play_timer: float = 0.0
var _prev_triggers: bool = false
var _pulse_t: float = 0.0
var _card_tween: Tween = null


func _ready() -> void:
	ArcadeButtonStyle.apply(_btn_skip, "blue", 13)
	ArcadeButtonStyle.apply(_btn_exit, "red", 13)
	ArcadeButtonStyle.apply(_btn_replay, "blue", 18)
	ArcadeButtonStyle.apply(_btn_finish_menu, "green", 18)
	GF.wire_horizontal([_btn_replay, _btn_finish_menu])
	_btn_skip.pressed.connect(func() -> void:
		_play_sfx("ui_click")
		_advance_step())
	_btn_exit.pressed.connect(func() -> void:
		_play_sfx("ui_click")
		_exit_to_menu())
	_btn_replay.pressed.connect(func() -> void:
		_play_sfx("ui_click")
		_restart_tutorial())
	_btn_finish_menu.pressed.connect(func() -> void:
		_play_sfx("ui_click")
		_exit_to_menu())
	var gs := _gs()
	if gs != null and not gs.is_connected("input_schemes_changed", _refresh_prompt_ui):
		gs.connect("input_schemes_changed", _refresh_prompt_ui)


func setup(mc: Node) -> void:
	_mc = mc
	_step_idx = 0
	_complete_overlay.visible = false
	_top_card.visible = true
	_begin_step(0)


func get_current_step_index() -> int:
	return _step_idx


func get_phase() -> String:
	return _phase


func _gs() -> Node:
	return get_node_or_null("/root/GameState")


func _play_sfx(sound_name: String) -> void:
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.call("play", sound_name)


func _restart_tutorial() -> void:
	_complete_overlay.visible = false
	_top_card.visible = true
	if _mc != null:
		if _mc.f1 != null and _mc.f1.domain_on:
			_mc.f1.end_domain()
		_mc.f1.position.x = -120.0
		_mc.f2.position.x = 120.0
	_begin_step(0)


func _exit_to_menu() -> void:
	if _mc != null:
		_mc.tutorial_paused = false
	var gs := _gs()
	if gs != null:
		gs.set("tutorial_mode", false)
	var st := get_node_or_null("/root/SceneTransition")
	if st != null:
		st.call("change_scene", "res://scenes/main_menu.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _begin_step(idx: int) -> void:
	if idx >= LESSONS.size():
		_finish_all()
		return
	_step_idx = idx
	_phase = "wait"
	_pulse_t = 0.0
	_success_lbl.visible = false
	_key_pill.modulate = Color.WHITE
	_key_pill.scale = Vector2.ONE
	if _mc != null:
		_mc.tutorial_paused = true
		var f1: Fighter = _mc.f1
		var f2: Fighter = _mc.f2
		if is_instance_valid(f1) and is_instance_valid(f2):
			f1.hp = f1.data.max_hp
			f2.hp = f2.data.max_hp
			f1.guard = Fighter.MAX_GUARD
			f2.guard = Fighter.MAX_GUARD
			f1._ai_block = false
			f1.tutorial_freeze = true
			f2.tutorial_freeze = true
			var lid := str(LESSONS[idx]["id"])
			match lid:
				"light", "heavy", "block":
					f1.position.x = -75.0
					f2.position.x = 55.0
				"interact":
					f1.position.x = -160.0
					f2.position.x = 140.0
					_place_prop_near_p1()
				"domain":
					f1.position.x = -110.0
					f2.position.x = 110.0
					f1.meter = 100.0
				"tag":
					f1.position.x = -140.0
					f2.position.x = 140.0
					_mc.tag_cd[0] = 0.0
				_:
					f1.position.x = -120.0
					f2.position.x = 120.0
		if _mc.touch_controls != null:
			_mc.touch_controls.set_interact_available(str(LESSONS[idx]["id"]) == "interact")
	_refresh_prompt_ui()
	_animate_card_enter()


func _place_prop_near_p1() -> void:
	if _mc == null:
		return
	for prop in _mc._stage_props:
		if is_instance_valid(prop):
			prop.reset_for_round()
			prop.position = Vector2(_mc.f1.position.x + 62.0, _mc.GROUND_Y)
			prop.update_prompt(_mc.f1, _mc.f2)
			break


func _refresh_prompt_ui() -> void:
	if _step_idx < 0 or _step_idx >= LESSONS.size():
		return
	var step: Dictionary = LESSONS[_step_idx]
	_step_badge.text = "LECCIÓN %d / %d" % [_step_idx + 1, LESSONS.size()]
	_title_lbl.text = str(step["title"])
	_desc_lbl.text = str(step["desc"])

	var gs := _gs()
	var scheme := str(gs.call("get_player_input_scheme", 1)) if gs != null else "wasd"
	var ps := bool(gs.call("is_playstation_pad", 1)) if gs != null else false
	var dev_name := "TECLADO PC"
	if scheme == "touch":
		dev_name = "CONTROLES TÁCTILES (MÓVIL)"
	elif scheme == "gamepad":
		dev_name = "MANDO PLAYSTATION" if ps else "MANDO XBOX / PC"
	_device_badge.text = "DISPOSITIVO: %s" % dev_name

	var parts: Array[String] = []
	var acts: Array = step.get("prompt_actions", [])
	for act_v in acts:
		var act_s := str(act_v)
		var lbl := str(gs.call("get_action_prompt", 1, act_s)) if gs != null else act_s.to_upper()
		parts.append("[ %s ]" % lbl)
	_key_pill.text = "  o  ".join(parts)


func _process(delta: float) -> void:
	if _mc == null or not is_inside_tree():
		return
	if _phase == "complete":
		return
	if _phase == "play":
		_play_timer -= delta
		if _play_timer <= 0.0:
			_advance_step()
		return

	# Fase "wait": congelado esperando la acción del jugador
	_pulse_t += delta
	if DisplayServer.get_name() != "headless" and is_instance_valid(_key_pill):
		_key_pill.pivot_offset = _key_pill.size * 0.5
		_key_pill.scale = Vector2.ONE * (1.0 + 0.045 * sin(_pulse_t * 5.2))
	_refresh_prompt_ui()
	var step: Dictionary = LESSONS[_step_idx]
	var chk := str(step["check"])
	if _detect_player_action(chk):
		_trigger_step_success(chk)


func _detect_player_action(chk: String) -> bool:
	var domain_triggers := false
	var gs := _gs()
	var dev_id := int(gs.call("get_player_joypad_device", 1)) if gs != null else 0
	if dev_id >= 0:
		var lt := Input.get_joy_axis(dev_id, JOY_AXIS_TRIGGER_LEFT)
		var rt := Input.get_joy_axis(dev_id, JOY_AXIS_TRIGGER_RIGHT)
		var both_now := InputBuffer.is_both_triggers_pressed(lt, rt)
		domain_triggers = both_now and not _prev_triggers
		_prev_triggers = both_now
	match chk:
		"move_or_jump":
			return (
				Input.is_action_pressed("p1_left")
				or Input.is_action_pressed("p1_right")
				or Input.is_action_just_pressed("p1_up")
				or Input.is_action_pressed("p1_up")
			)
		"light":
			return Input.is_action_just_pressed("p1_light")
		"heavy":
			return Input.is_action_just_pressed("p1_heavy")
		"crouch":
			return Input.is_action_pressed("p1_down")
		"block":
			return Input.is_action_pressed("p1_block")
		"interact":
			return Input.is_action_just_pressed("p1_interact")
		"special":
			return Input.is_action_just_pressed("p1_special")
		"domain":
			return Input.is_action_just_pressed("p1_domain") or domain_triggers
		"tag":
			return Input.is_action_just_pressed("p1_tag")
	return false


func _trigger_step_success(chk: String) -> void:
	_play_sfx("ui_click")
	_phase = "play"
	_success_lbl.visible = true
	_key_pill.scale = Vector2.ONE
	_key_pill.modulate = Color(0.45, 1.0, 0.65, 1.0)
	if DisplayServer.get_name() != "headless":
		_success_lbl.pivot_offset = _success_lbl.size * 0.5
		_success_lbl.scale = Vector2(0.45, 0.45)
		var tw := create_tween().set_parallel(true)
		tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_success_lbl, "scale", Vector2.ONE, 0.22)
		_top_card.pivot_offset = _top_card.size * 0.5
		_top_card.scale = Vector2(1.03, 1.03)
		tw.tween_property(_top_card, "scale", Vector2.ONE, 0.20)
	if _mc != null:
		_mc.tutorial_paused = false
		var f1: Fighter = _mc.f1
		var f2: Fighter = _mc.f2
		if is_instance_valid(f1):
			f1.tutorial_freeze = false
		if is_instance_valid(f2):
			f2.tutorial_freeze = false
		match chk:
			"move_or_jump":
				_play_timer = 0.85
			"light":
				if is_instance_valid(f1):
					f1.start_attack("l1")
				_play_timer = 0.75
			"heavy":
				if is_instance_valid(f1):
					f1.start_attack("heavy")
				_play_timer = 0.85
			"crouch":
				if is_instance_valid(f1):
					f1.state = Fighter.S.CROUCH
				_play_timer = 0.75
			"block":
				if is_instance_valid(f1) and is_instance_valid(f2):
					f1._ai_block = true
					f2.start_attack("heavy")
				_play_timer = 0.95
			"interact":
				if is_instance_valid(f1):
					_mc._on_interact_requested(f1)
				_play_timer = 1.05
			"special":
				if is_instance_valid(f1):
					f1.start_attack("sa")
				_play_timer = 0.95
			"domain":
				if is_instance_valid(f1):
					f1.meter = 100.0
					_mc._on_domain_requested(f1)
				_play_timer = 1.65
			"tag":
				_mc.tag_cd[0] = 0.0
				_mc.execute_tag(0, false)
				_play_timer = 1.15


func _advance_step() -> void:
	_begin_step(_step_idx + 1)


func _finish_all() -> void:
	_phase = "complete"
	if _mc != null:
		_mc.tutorial_paused = true
		if is_instance_valid(_mc.f1):
			_mc.f1.tutorial_freeze = true
		if is_instance_valid(_mc.f2):
			_mc.f2.tutorial_freeze = true
	_top_card.visible = false
	_complete_overlay.visible = true
	if DisplayServer.get_name() != "headless":
		_complete_overlay.modulate.a = 0.0
		_complete_panel.pivot_offset = _complete_panel.size * 0.5
		_complete_panel.scale = Vector2(0.88, 0.88)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(_complete_overlay, "modulate:a", 1.0, 0.22)
		tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_complete_panel, "scale", Vector2.ONE, 0.28)
	var gs := _gs()
	if gs != null:
		gs.set("tutorial_completed", true)
		gs.call("save_tutorial_progress")
	_btn_finish_menu.grab_focus()


func _animate_card_enter() -> void:
	if DisplayServer.get_name() == "headless":
		_top_card.modulate = Color.WHITE
		_top_card.scale = Vector2.ONE
		_top_card.position.y = 84.0
		return
	if _card_tween != null and _card_tween.is_valid():
		_card_tween.kill()
	_top_card.pivot_offset = _top_card.size * 0.5
	_top_card.modulate.a = 0.0
	_top_card.scale = Vector2(0.92, 0.92)
	_top_card.position.y = 66.0
	_card_tween = create_tween().set_parallel(true)
	_card_tween.tween_property(_top_card, "modulate:a", 1.0, 0.18)
	_card_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_card_tween.tween_property(_top_card, "scale", Vector2.ONE, 0.24)
	_card_tween.tween_property(_top_card, "position:y", 84.0, 0.24)
