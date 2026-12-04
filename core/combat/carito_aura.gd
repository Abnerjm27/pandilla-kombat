class_name CaritoAura
extends Node2D
## Aura animada de 8 frames para Carito:
## - Modo Base (buff café): vapor dorado + patitas rosas (base_aura_00..07.png)
## - Modo Neko-Barista (Dominio / Transformación Gatuna): llamas rosa/dorado + silueta felina (neko_aura_00..07.png)

var active: bool = false:
	set(v):
		active = v
		visible = active

var neko_mode: bool = false
var _t: float = 0.0
var _base_frames: Array[Texture2D] = []
var _neko_frames: Array[Texture2D] = []


func _ready() -> void:
	visible = false
	for i in 8:
		var pb := "res://assets/vfx/carito/base_aura_%02d.png" % i
		if ResourceLoader.exists(pb):
			var tex_b := load(pb) as Texture2D
			if tex_b != null:
				_base_frames.append(tex_b)
		var pn := "res://assets/vfx/carito/neko_aura_%02d.png" % i
		if ResourceLoader.exists(pn):
			var tex_n := load(pn) as Texture2D
			if tex_n != null:
				_neko_frames.append(tex_n)


func _process(delta: float) -> void:
	if not active:
		return
	_t += delta
	queue_redraw()


func _draw() -> void:
	if not active:
		return
	var frames := _neko_frames if (neko_mode and not _neko_frames.is_empty()) else _base_frames
	if frames.is_empty():
		return
	var idx := int(_t * 12.0) % frames.size()
	var tex: Texture2D = frames[idx]
	if tex == null or tex.get_width() <= 0 or tex.get_height() <= 0:
		return
	var w := 290.0 if neko_mode else 245.0
	var h := 315.0 if neko_mode else 270.0
	var alpha := 0.92 if neko_mode else 0.85
	draw_texture_rect(tex, Rect2(-w * 0.5, -h + 18.0, w, h), false, Color(1, 1, 1, alpha))
