extends SceneTree
## Prueba de humo sin interfaz: godot --headless --path . -s tests/smoke_test.gd

const SmokeCore := preload("res://tests/smoke_core_combat.gd")
const SmokeUiRoster := preload("res://tests/smoke_ui_and_roster.gd")
const SmokeStoryModes := preload("res://tests/smoke_story_and_modes.gd")

var _fail := 0


func _check(cond: bool, msg: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + msg)
	if not cond:
		_fail += 1


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _initialize() -> void:
	create_timer(260.0).timeout.connect(func() -> void:
		push_error("smoke_test timeout (260s)")
		quit(1))
	_run()


func _run() -> void:
	var ctx: Dictionary = await SmokeCore.run(self)
	await SmokeUiRoster.run(self, ctx)
	await SmokeStoryModes.run(self)
	print("RESULT: ", "OK" if _fail == 0 else "%d FALLOS" % _fail)
	quit(_fail)
