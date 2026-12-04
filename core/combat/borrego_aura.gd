class_name BorregoAura
extends Node2D
## Aura separada en 8 frames para Borrego ("El Ángel Perezoso"):
## - Forma base (buff Siesta Estratégica): assets/vfx/borrego/aura_buff_00..07.png
## - Forma transformada (Ángel Sereno / Serafín): assets/vfx/borrego/aura_angel_00..07.png
## Se dibuja detrás del personaje (z_index = -1) para que las alas luminosas no encogan el sprite.

var active: bool = false:
	set(v):
		active = v
		visible = active

var angel_mode: bool = false

var _buff_frames: Array[Texture2D] = []
var _angel_frames: Array[Texture2D] = []


func _ready() -> void:
	visible = false
	for i in 8:
		var pb := "res://assets/vfx/borrego/aura_buff_%02d.png" % i
		if ResourceLoader.exists(pb):
			var tex_b := load(pb) as Texture2D
			if tex_b != null:
				_buff_frames.append(tex_b)
		var pa := "res://assets/vfx/borrego/aura_angel_%02d.png" % i
		if ResourceLoader.exists(pa):
			var tex_a := load(pa) as Texture2D
			if tex_a != null:
				_angel_frames.append(tex_a)


func _process(_delta: float) -> void:
	if active:
		queue_redraw()


func _draw() -> void:
	if not active:
		return
	var frames := _angel_frames if (angel_mode and not _angel_frames.is_empty()) else _buff_frames
	if frames.is_empty():
		return
	var t := float(Time.get_ticks_msec()) * 0.001
	var idx := int(t * 12.0) % frames.size()
	var tex: Texture2D = frames[idx]
	if tex == null or tex.get_width() <= 0 or tex.get_height() <= 0:
		return
	var w := 340.0 if angel_mode else 300.0
	var h := 345.0 if angel_mode else 320.0
	draw_texture_rect(tex, Rect2(-w * 0.5, -h + 18.0, w, h), false, Color(1, 1, 1, 0.92))
