class_name FabianAura
extends Node2D
## Aura separada en 8 frames para Fabian ("El Relajado"):
## - Forma base (buff espresso / "Arquitectura Zen"): assets/vfx/fabian/aura_buff_00..07.png
## - Forma transformada (Dominio / Mugetsu): assets/vfx/fabian/aura_mugetsu_00..07.png
## Se reproduce encima del sprite para evitar recortes y conservar la estatura original.

var active: bool = false:
	set(v):
		active = v
		visible = active

var mugetsu_mode: bool = false

var _buff_frames: Array[Texture2D] = []
var _mugetsu_frames: Array[Texture2D] = []


func _ready() -> void:
	visible = false
	for i in 8:
		var pb := "res://assets/vfx/fabian/aura_buff_%02d.png" % i
		if ResourceLoader.exists(pb):
			var tex_b := load(pb) as Texture2D
			if tex_b != null:
				_buff_frames.append(tex_b)
		var pm := "res://assets/vfx/fabian/aura_mugetsu_%02d.png" % i
		if ResourceLoader.exists(pm):
			var tex_m := load(pm) as Texture2D
			if tex_m != null:
				_mugetsu_frames.append(tex_m)


func _process(_delta: float) -> void:
	if active:
		queue_redraw()


func _draw() -> void:
	if not active:
		return
	var frames := _mugetsu_frames if (mugetsu_mode and not _mugetsu_frames.is_empty()) else _buff_frames
	if frames.is_empty():
		return
	var t := float(Time.get_ticks_msec()) * 0.001
	var idx := int(t * 12.0) % frames.size()
	var tex: Texture2D = frames[idx]
	if tex == null or tex.get_width() <= 0 or tex.get_height() <= 0:
		return
	var w := 315.0 if mugetsu_mode else 300.0
	var h := 335.0 if mugetsu_mode else 320.0
	draw_texture_rect(tex, Rect2(-w * 0.5, -h + 18.0, w, h), false, Color(1, 1, 1, 0.92))
