class_name SantiagoAura
extends Node2D
## Aura separada en 8 frames para Santiago ("El Titán del Hierro"):
## - Forma base (buff Pre-Entreno): assets/vfx/santiago/aura_buff_00..07.png
## - Forma transformada (Dominio / Titán Desatado): assets/vfx/santiago/aura_titan_00..07.png
## Se dibuja detrás del personaje (z_index = -1).

var active: bool = false:
	set(v):
		active = v
		visible = active

var titan_mode: bool = false

var _buff_frames: Array[Texture2D] = []
var _titan_frames: Array[Texture2D] = []


func _ready() -> void:
	visible = false
	for i in 8:
		var pb := "res://assets/vfx/santiago/aura_buff_%02d.png" % i
		if ResourceLoader.exists(pb):
			var tex_b := load(pb) as Texture2D
			if tex_b != null:
				_buff_frames.append(tex_b)
		var pt := "res://assets/vfx/santiago/aura_titan_%02d.png" % i
		if ResourceLoader.exists(pt):
			var tex_t := load(pt) as Texture2D
			if tex_t != null:
				_titan_frames.append(tex_t)


func _process(_delta: float) -> void:
	if active:
		queue_redraw()


func _draw() -> void:
	if not active:
		return
	var frames := _titan_frames if (titan_mode and not _titan_frames.is_empty()) else _buff_frames
	if frames.is_empty():
		return
	var t := float(Time.get_ticks_msec()) * 0.001
	var idx := int(t * 12.0) % frames.size()
	var tex: Texture2D = frames[idx]
	if tex == null or tex.get_width() <= 0 or tex.get_height() <= 0:
		return
	var w := 320.0 if titan_mode else 300.0
	var h := 340.0 if titan_mode else 320.0
	draw_texture_rect(tex, Rect2(-w * 0.5, -h + 18.0, w, h), false, Color(1, 1, 1, 0.92))
