class_name MissEnglishAura
extends Node2D
## Aura separada en 8 frames para Miss English ("Queen of English"):
## - Break Time! / London Classroom: assets/vfx/miss_english/aura_00..07.png
## Se dibuja detrás del personaje (z_index = -1) con centro hueco.

var active: bool = false:
	set(v):
		active = v
		visible = active

var queen_mode: bool = false

var _frames: Array[Texture2D] = []


func _ready() -> void:
	visible = false
	for i in 8:
		var p := "res://assets/vfx/miss_english/aura_%02d.png" % i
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
	var idx := int(t * 12.0) % _frames.size()
	var tex: Texture2D = _frames[idx]
	if tex == null or tex.get_width() <= 0 or tex.get_height() <= 0:
		return
	var w := 335.0 if queen_mode else 295.0
	var h := 345.0 if queen_mode else 315.0
	draw_texture_rect(tex, Rect2(-w * 0.5, -h + 18.0, w, h), false, Color(1, 1, 1, 0.92))
