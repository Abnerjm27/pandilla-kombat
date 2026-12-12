class_name TeleportBurst
extends Node2D
## Efectos de teletransporte personalizados (8 frames RGBA) por personaje.

const TP_MAP := {
	"c1": "res://assets/vfx/teleports/abner",
	"c2": "res://assets/vfx/teleports/juls",
	"c3": "res://assets/vfx/teleports/david",
	"c4": "res://assets/vfx/teleports/miguel",
	"c5": "res://assets/vfx/teleports/negro",
	"c6": "res://assets/vfx/teleports/cetina",
	"c7": "res://assets/vfx/teleports/profe",
	"c8": "res://assets/vfx/teleports/carito",
	"c9": "res://assets/vfx/teleports/ronald",
	"c10": "res://assets/vfx/teleports/fabian",
	"c11": "res://assets/vfx/teleports/santiago",
	"c12": "res://assets/vfx/teleports/borrego",
	"c13": "res://assets/vfx/teleports/wilson",
	"c14": "res://assets/vfx/teleports/sergio",
	"c15": "res://assets/vfx/teleports/miss_english",
	"c16": "res://assets/vfx/teleports/rrota",
	"c17": "res://assets/vfx/teleports/el_parcial",
	"c18": "res://assets/vfx/teleports/el_bug",
	"c19": "res://assets/vfx/teleports/entrega_final",
	"c20": "res://assets/vfx/astrid/teleport",
}

static var _frames_cache: Dictionary = {}


static func _get_frames(char_id: String) -> SpriteFrames:
	if _frames_cache.has(char_id):
		return _frames_cache[char_id] as SpriteFrames
	var dir_path: String = str(TP_MAP.get(char_id, ""))
	if dir_path.is_empty():
		return null
	var sf := SpriteFrames.new()
	sf.add_animation("burst")
	sf.set_animation_speed("burst", 22.0)
	sf.set_animation_loop("burst", false)
	var loaded := 0
	for i in 8:
		var p := ("%s_%02d.png" % [dir_path, i]) if dir_path.ends_with("/teleport") else ("%s/tp_%02d.png" % [dir_path, i])
		if ResourceLoader.exists(p):
			var tex := load(p) as Texture2D
			if tex != null:
				sf.add_frame("burst", tex)
				loaded += 1
	if loaded == 0:
		return null
	_frames_cache[char_id] = sf
	return sf


static func has_frames(char_id: String) -> bool:
	return _get_frames(char_id) != null


static func spawn(parent: Node, pos: Vector2, char_id: String, appear: bool = false) -> bool:
	"""Reproduce el burst personalizado del personaje; retorna false si no hay carpeta registrada."""
	if parent == null or not is_instance_valid(parent):
		return false
	var sf := _get_frames(char_id)
	if sf == null:
		return false
	var fx := Node2D.new()
	fx.position = pos
	fx.z_index = 25
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = sf
	spr.scale = Vector2(1.22, 1.22) if appear else Vector2(1.12, 1.12)
	if appear:
		spr.modulate = Color(1.12, 1.12, 1.12, 1.0)
	fx.add_child(spr)
	parent.add_child(fx)
	spr.play("burst")
	spr.animation_finished.connect(fx.queue_free)
	return true
