class_name AstridAura
extends Node2D
## Aura separada en 8 frames para Astrid ("Santuario Celestial"):
## - Usa assets/vfx/astrid/domain_aura_00..07.png con centro 100% hueco (Regla 6).

const AuraSpriteHelperClass = preload("res://core/combat/aura_sprite_helper.gd")

var active: bool = false:
	set(v):
		active = v
		visible = active

var sanctuary_mode: bool = false

var _frames: Array[Texture2D] = []


func _ready() -> void:
	visible = false
	for i in 8:
		var p := "res://assets/vfx/astrid/domain_aura_%02d.png" % i
		if ResourceLoader.exists(p):
			var tex := load(p) as Texture2D
			if tex != null:
				_frames.append(tex)


func _process(_delta: float) -> void:
	if active:
		queue_redraw()


func _draw() -> void:
	if not active or _frames.is_empty():
		return
	var t := float(Time.get_ticks_msec()) * 0.001
	var w := 405.0 if sanctuary_mode else 350.0
	var h := 415.0 if sanctuary_mode else 365.0
	AuraSpriteHelperClass.draw_aura(self, _frames, t, w, h, 0.92, 18.0)
