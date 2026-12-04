class_name AuraSpriteHelper
extends RefCounted
## Helper compartido para cargar y dibujar auras animadas de 8 frames desde assets/vfx/<subdir>/aura_XX.png.


static func load_frames(subdir: String) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for i in 8:
		var p := "res://assets/vfx/%s/aura_%02d.png" % [subdir, i]
		if ResourceLoader.exists(p):
			var tex := load(p) as Texture2D
			if tex != null:
				out.append(tex)
	return out


static func draw_aura(ci: CanvasItem, frames: Array[Texture2D], t: float, w: float = 285.0, h: float = 310.0, alpha: float = 0.90) -> bool:
	if frames.is_empty():
		return false
	var idx := int(t * 12.0) % frames.size()
	var tex: Texture2D = frames[idx]
	if tex == null or tex.get_width() <= 0 or tex.get_height() <= 0:
		return false
	ci.draw_texture_rect(tex, Rect2(-w * 0.5, -h + 18.0, w, h), false, Color(1, 1, 1, alpha))
	return true
