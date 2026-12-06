class_name ElParcialAura
extends Node2D
## Aura separada en 8 frames para El Parcial ("Corte Final"):
## - Forma base (Presión del Parcial): assets/vfx/el_parcial/aura_00..07.png
## - Forma transformada (Corte Final): assets/vfx/el_parcial/aura_domain_00..07.png
## Se dibuja detrás del personaje (z_index = -1) con centro 100% hueco (Regla 6).

const AuraSpriteHelperClass = preload("res://core/combat/aura_sprite_helper.gd")

var active: bool = false:
	set(v):
		active = v
		visible = active

var final_exam_mode: bool = false

var _base_frames: Array[Texture2D] = []
var _domain_frames: Array[Texture2D] = []


func _ready() -> void:
	visible = false
	for i in 8:
		var pb := "res://assets/vfx/el_parcial/aura_%02d.png" % i
		if ResourceLoader.exists(pb):
			var tex_b := load(pb) as Texture2D
			if tex_b != null:
				_base_frames.append(tex_b)
		var pd := "res://assets/vfx/el_parcial/aura_domain_%02d.png" % i
		if ResourceLoader.exists(pd):
			var tex_d := load(pd) as Texture2D
			if tex_d != null:
				_domain_frames.append(tex_d)


func _process(_delta: float) -> void:
	if active:
		queue_redraw()


func _draw() -> void:
	if not active:
		return
	var frames := _domain_frames if (final_exam_mode and not _domain_frames.is_empty()) else _base_frames
	if frames.is_empty():
		return
	var t := float(Time.get_ticks_msec()) * 0.001
	var w := 395.0 if final_exam_mode else 345.0
	var h := 405.0 if final_exam_mode else 360.0
	AuraSpriteHelperClass.draw_aura(self, frames, t, w, h, 0.92, 18.0)
