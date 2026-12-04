class_name InputBuffer
extends RefCounted
## Buffer de entradas: botones recientes e historial de direcciones (notación numpad,
## relativa al lado al que mira el luchador: 6 = adelante, 4 = atrás).

const BUTTONS := ["light", "heavy", "special", "domain", "tag", "interact"]

var prefix: String = "p1_"
var frame: int = 0
var _presses: Dictionary = {}
var _dir_hist: Array = []
var _last_dir: int = 5
var _prev_both_triggers: bool = false


static func is_both_triggers_pressed(lt: float, rt: float) -> bool:
	return lt > 0.5 and rt > 0.5


func update(facing: int) -> void:
	frame += 1
	for b in BUTTONS:
		if Input.is_action_just_pressed(prefix + b):
			_presses[b] = frame
	var pid := 1 if prefix == "p1_" else 2
	var dev_id := _get_joypad_device(pid)
	var both := dev_id >= 0 and is_both_triggers_pressed(
		Input.get_joy_axis(dev_id, JOY_AXIS_TRIGGER_LEFT),
		Input.get_joy_axis(dev_id, JOY_AXIS_TRIGGER_RIGHT)
	)
	if both and not _prev_both_triggers:
		_presses["domain"] = frame
	_prev_both_triggers = both
	var ax := Input.get_axis(prefix + "left", prefix + "right")
	var h := (1 if ax > 0.35 else (-1 if ax < -0.35 else 0)) * facing
	var v := 0
	if Input.is_action_pressed(prefix + "down"):
		v = -1
	elif Input.is_action_pressed(prefix + "up"):
		v = 1
	_record_dir(h, v)


func update_ai(facing: int, h_axis: float, up: bool, down: bool) -> void:
	## Actualiza frame e historial direccional para luchadores controlados por la IA.
	frame += 1
	var h := int(roundf(clampf(h_axis, -1.0, 1.0))) * facing
	var v := -1 if down else (1 if up else 0)
	_record_dir(h, v)


func _record_dir(h: int, v: int) -> void:
	var dir := _numpad(h, v)
	if dir != _last_dir:
		_dir_hist.append([frame, dir])
		_last_dir = dir
		if _dir_hist.size() > 24:
			_dir_hist.pop_front()


func pressed_within(action: String, window: int = 8) -> bool:
	return _presses.has(action) and frame - int(_presses[action]) <= window


func consume(action: String) -> void:
	_presses.erase(action)


func inject(action: String) -> void:
	## Para pruebas automáticas y botones móviles futuros.
	_presses[action] = frame


func clear() -> void:
	_presses.clear()
	_dir_hist.clear()
	_last_dir = 5
	_prev_both_triggers = false


## ¿Se hizo esta secuencia de direcciones dentro de la ventana de frames?
func motion(seq: Array, window: int = 36) -> bool:
	var idx := 0
	for entry in _dir_hist:
		if frame - int(entry[0]) > window:
			continue
		if int(entry[1]) == int(seq[idx]):
			idx += 1
			if idx >= seq.size():
				return true
	return false


static func _numpad(h: int, v: int) -> int:
	if v < 0:
		return 1 if h < 0 else (3 if h > 0 else 2)
	if v > 0:
		return 7 if h < 0 else (9 if h > 0 else 8)
	return 4 if h < 0 else (6 if h > 0 else 5)


func _get_joypad_device(pid: int) -> int:
	var ml := Engine.get_main_loop()
	if ml is SceneTree:
		var gs := (ml as SceneTree).root.get_node_or_null("GameState")
		if gs != null and gs.has_method("get_player_joypad_device"):
			return int(gs.call("get_player_joypad_device", pid))
	var pads := Input.get_connected_joypads()
	return pads[pid - 1] if pads.size() >= pid else -1
