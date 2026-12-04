class_name StressPurpleAura
extends Node2D
## Aura separada en 8 frames para Negro ("¡YA ME ESTRESÉ!"):
## - Forma base: assets/vfx/stress/aura_base_00..07.png
## - Forma transformada (Demonio Morado): assets/vfx/stress/negro_demon_aura_00..07.png
## Se dibuja detrás del personaje (z_index = -1), sin aros en el suelo.

var active: bool = false:
	set(v):
		active = v
		visible = active

var demon_mode: bool = false

var _base_aura_frames: Array[Texture2D] = []
var _demon_aura_frames: Array[Texture2D] = []


func _ready() -> void:
	visible = false
	for i in 8:
		var pb := "res://assets/vfx/stress/aura_base_%02d.png" % i
		if ResourceLoader.exists(pb):
			var tex_b := load(pb) as Texture2D
			if tex_b != null:
				_base_aura_frames.append(tex_b)
		var pd := "res://assets/vfx/stress/negro_demon_aura_%02d.png" % i
		if ResourceLoader.exists(pd):
			var tex_d := load(pd) as Texture2D
			if tex_d != null:
				_demon_aura_frames.append(tex_d)


func _process(_delta: float) -> void:
	if active:
		queue_redraw()


func _draw() -> void:
	if not active:
		return
	var frames := _demon_aura_frames if (demon_mode and not _demon_aura_frames.is_empty()) else _base_aura_frames
	if frames.is_empty():
		return
	var t := float(Time.get_ticks_msec()) * 0.001
	var idx := int(t * 12.0) % frames.size()
	var tex: Texture2D = frames[idx]
	if tex == null or tex.get_width() <= 0 or tex.get_height() <= 0:
		return
	var w := 340.0 if demon_mode else 300.0
	var h := 365.0 if demon_mode else 320.0
	var alpha := 0.94 if demon_mode else 0.90
	draw_texture_rect(tex, Rect2(-w * 0.5, -h + 24.0, w, h), false, Color(1.0, 1.0, 1.0, alpha))
