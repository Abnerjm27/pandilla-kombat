class_name CardBurst
extends Node2D
## Ráfaga explosiva de naipes giratorios (para el teletransporte e impactos de Juls).

const CARD_TEXTURES := [
	"res://assets/vfx/cards/card_10s.png",
	"res://assets/vfx/cards/card_6h.png",
	"res://assets/vfx/cards/card_9d.png",
	"res://assets/vfx/cards/card_7c.png",
	"res://assets/vfx/cards/card_as.png",
	"res://assets/vfx/cards/card_back.png",
]

var _cards: Array = []
var _texs: Array[Texture2D] = []


static func spawn(parent: Node, pos: Vector2, count: int = 24, implode: bool = false, chips_only: bool = false) -> void:
	var b := CardBurst.new()
	b.position = pos
	b.z_index = 26
	var paths: Array = ["res://assets/vfx/cards/casino_chip.png"] if chips_only else CARD_TEXTURES
	for p in paths:
		if ResourceLoader.exists(p):
			var t := load(p) as Texture2D
			if t != null:
				b._texs.append(t)
	var labels := ["$", "ALL", "IN", "$$", "100"] if chips_only else ["10♠", "6♥", "9♦", "7♣", "A♠"]
	for i in count:
		var ang := randf() * TAU
		var spd := randf_range(160.0, 460.0)
		var start_p := Vector2(cos(ang), sin(ang)) * (randf_range(75.0, 145.0) if implode else randf_range(0.0, 28.0))
		var vel := (-Vector2(cos(ang), sin(ang)) * spd * 1.15) if implode else (Vector2(cos(ang), sin(ang)) * spd + Vector2(0, -80.0))
		b._cards.append({
			"p": start_p,
			"v": vel,
			"rot": randf() * TAU,
			"rot_v": randf_range(-14.0, 14.0),
			"life": randf_range(0.35, 0.72),
			"max_life": 0.72,
			"tex_idx": i % max(1, b._texs.size()),
			"lbl": labels[i % labels.size()],
			"is_red": (i % 5 == 1 or i % 5 == 2),
			"scale": randf_range(0.55, 0.95),
		})
	parent.add_child(b)


func _process(delta: float) -> void:
	for idx in range(_cards.size() - 1, -1, -1):
		var c: Dictionary = _cards[idx]
		var life := float(c["life"]) - delta
		if life <= 0.0:
			_cards.remove_at(idx)
		else:
			var vel: Vector2 = c["v"] as Vector2
			c["p"] = (c["p"] as Vector2) + vel * delta
			c["v"] = vel * 0.94
			c["rot"] = float(c["rot"]) + float(c["rot_v"]) * delta
			c["life"] = life
	if _cards.is_empty():
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	for c in _cards:
		var a := clampf(c.life / (c.max_life * 0.45), 0.0, 1.0)
		var sc: float = c.scale
		draw_set_transform(c.p, c.rot, Vector2(sc, sc))
		if not _texs.is_empty():
			var tex: Texture2D = _texs[c.tex_idx]
			var sz := Vector2(44.0, 62.0)
			draw_texture_rect(tex, Rect2(-sz * 0.5, sz), false, Color(1, 1, 1, a))
		else:
			var r := Rect2(-16, -24, 32, 48)
			draw_rect(r, Color(0.98, 0.98, 1.0, a))
			var col := Color("e63946", a) if c.is_red else Color(0.12, 0.12, 0.18, a)
			draw_rect(r, col, false, 2.0)
			draw_string(font, Vector2(-16, 5), c.lbl, HORIZONTAL_ALIGNMENT_CENTER, 32, 13, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
