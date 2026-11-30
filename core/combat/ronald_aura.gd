class_name RonaldAura
extends Node2D
## Aura animada de 8 frames para Ronald ("El Rey del Flow / Disco 80s"):
## Usa assets/vfx/ronald/aura_00..07.png vía AuraSpriteHelper.

const AuraSpriteHelperClass = preload("res://core/combat/aura_sprite_helper.gd")

var active: bool = false:
	set(v):
		active = v
		visible = active

var _frames: Array[Texture2D] = []


func _ready() -> void:
	visible = false
	_frames = AuraSpriteHelperClass.load_frames("ronald")


func _process(_delta: float) -> void:
	if active:
		queue_redraw()


func _draw() -> void:
	if not active:
		return
	AuraSpriteHelperClass.draw_aura(self, _frames, float(Time.get_ticks_msec()) * 0.001, 290.0, 315.0, 0.92)
