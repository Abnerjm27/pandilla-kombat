class_name BlackoutTeleport
extends CanvasLayer
## Teletransporte cómico de Negro ("¡Se fue la luz!"):
## Fase 1: Apagón total con ojitos furiosos donde estaba Negro.
## Fase 2: Se enciende un reflector/foco sobre la nueva posición detrás del rival.

var _ctrl: _BlackoutDraw
var _origin_world: Vector2 = Vector2.ZERO
var _dest_world: Vector2 = Vector2.ZERO
var _phase: int = 0
var _age: float = 0.0
var _owner_node: Node2D


class _BlackoutDraw:
	extends Control
	var host: BlackoutTeleport

	func _draw() -> void:
		if host == null:
			return
		var sz := get_viewport_rect().size
		var cxf := get_viewport().get_canvas_transform()
		if host._phase == 0:
			# Apagón total
			draw_rect(Rect2(Vector2.ZERO, sz), Color(0.01, 0.01, 0.03, 0.93))
			var sp: Vector2 = cxf * (host._origin_world + Vector2(0, -145))
			# Dos ojitos furiosos en la oscuridad + chispazo eléctrico
			draw_circle(sp + Vector2(-10, 0), 4.5, Color.WHITE)
			draw_circle(sp + Vector2(10, 0), 4.5, Color.WHITE)
			draw_line(sp + Vector2(-16, -7), sp + Vector2(-4, -2), Color("c084fc"), 2.5)
			draw_line(sp + Vector2(16, -7), sp + Vector2(4, -2), Color("c084fc"), 2.5)
			var font := ThemeDB.fallback_font
			draw_string(font, sp + Vector2(-110, -34), "¡SE FUE LA LUZ!", HORIZONTAL_ALIGNMENT_CENTER, 220, 22, Color("e879f9"))
		else:
			# Se prende un foco atrás sobre Negro y se desvanece el apagón
			var t := clampf((host._age - 0.18) / 0.34, 0.0, 1.0)
			var bg_a := (1.0 - t) * 0.76
			draw_rect(Rect2(Vector2.ZERO, sz), Color(0.01, 0.01, 0.03, bg_a))
			var dp: Vector2 = cxf * (host._dest_world + Vector2(0, -100))
			var beam_a := (1.0 - t * t) * 0.55
			var cone := PackedVector2Array([
				Vector2(dp.x - 16.0, 0.0),
				Vector2(dp.x + 16.0, 0.0),
				Vector2(dp.x + 145.0, dp.y + 115.0),
				Vector2(dp.x - 145.0, dp.y + 115.0),
			])
			draw_colored_polygon(cone, Color(1.0, 0.96, 0.68, beam_a))
			draw_set_transform(Vector2(dp.x, dp.y + 100.0), 0.0, Vector2(1.0, 0.28))
			draw_circle(Vector2.ZERO, 130.0, Color(1.0, 0.95, 0.65, beam_a * 0.9))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			var font := ThemeDB.fallback_font
			draw_string(font, dp + Vector2(-120, -125), "¡VOLVIÓ LA LUZ!", HORIZONTAL_ALIGNMENT_CENTER, 240, 22, Color(1.0, 0.95, 0.45, 1.0 - t))


static func start(parent: Node, origin_world: Vector2) -> BlackoutTeleport:
	var b := BlackoutTeleport.new()
	b.layer = 35
	b._origin_world = origin_world
	b._dest_world = origin_world
	b._ctrl = _BlackoutDraw.new()
	b._ctrl.host = b
	b._ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	b._ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(b._ctrl)
	parent.add_child(b)
	return b


func switch_to_spotlight(dest_world: Vector2) -> void:
	_dest_world = dest_world
	_phase = 1
	if _ctrl != null:
		_ctrl.queue_redraw()


func _process(delta: float) -> void:
	_age += delta
	if _age >= 0.54:
		queue_free()
		return
	if _ctrl != null:
		_ctrl.queue_redraw()
