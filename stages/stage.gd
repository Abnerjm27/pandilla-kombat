class_name Stage
extends Node2D
## Escenario con parallax en capas (cielo, lejos, medio, cerca, piso, primer plano).
## Usa Parallax2D de Godot 4.3+. Cada capa se puede reemplazar por una Sprite2D generada con IA.

const DEFAULT_PALETTE := {
	"shape": "city", "sky_top": Color("0b1d3a"), "sky_bot": Color("3a7bd5"),
	"far": Color("27527f"), "mid": Color("1b3b60"), "near": Color("112742"),
	"floor": Color("0c1b2e"), "accent": Color("ffd166"),
}

# nombre, kind, scroll_scale, clave de color, amp, z
const LAYERS := [
	["sky", "sky", 0.0, "", 0.0, -100],
	["far", "band", 0.12, "far", 260.0, -80],
	["mid", "band", 0.30, "mid", 200.0, -60],
	["near", "band", 0.60, "near", 150.0, -40],
	["floor", "floor", 1.0, "floor", 0.0, -20],
	["fg", "fg", 1.35, "near", 0.0, -35],
]


func setup(p: Dictionary) -> void:
	var pal := DEFAULT_PALETTE.duplicate()
	pal.merge(p, true)
	var layers_dir: String = str(pal.get("layers", ""))
	if not layers_dir.is_empty():
		_setup_layered_stage(layers_dir, pal)
		return
	var img_path: String = str(pal.get("image", ""))
	if not img_path.is_empty() and ResourceLoader.exists(img_path):
		_setup_image_stage(img_path, pal)
		return
	var i := 0
	for l in LAYERS:
		var px := Parallax2D.new()
		px.scroll_scale = Vector2(l[2], 0.0)
		px.z_index = l[5]
		var sl := StageLayer.new()
		sl.kind = l[1]
		sl.shape = pal.shape
		sl.accent = pal.accent
		sl.seed_v = 7 + i * 13
		sl.amp = l[4]
		match l[0]:
			"sky":
				sl.col = pal.sky_top
				sl.col2 = pal.sky_bot
			"floor":
				sl.col = pal.floor
			_:
				sl.col = pal[l[3]]
				if l[0] == "fg":
					sl.col = Color(pal.near).darkened(0.5)
		px.add_child(sl)
		add_child(px)
		i += 1


const STAGE_SCENES := {
	"res://assets/stages/campus_cafe": "res://scenes/stage.tscn",
}


func _ready() -> void:
	_apply_seamless_to_tree(self, "campus_cafe")


func _setup_layered_stage(dir: String, _pal: Dictionary) -> void:
	if dir == "res://assets/stages/campus_cafe" and has_node("SkyParallax"):
		_apply_seamless_to_tree(self, dir)
		return
	for c in get_children():
		c.queue_free()
	var scene_path: String = STAGE_SCENES.get(dir, "")
	if not scene_path.is_empty() and ResourceLoader.exists(scene_path):
		var ps := load(scene_path) as PackedScene
		if ps != null:
			var inst := ps.instantiate()
			inst.set_script(null)
			_apply_seamless_to_tree(inst, dir)
			add_child(inst)
			return
	var is_root := dir.contains("root_access")
	var is_profe_dom := dir.contains("profe_domain")
	var is_gym := dir.contains("story_abner_cap10")
	var sky_path := "%s/sky.png" % dir if ResourceLoader.exists("%s/sky.png" % dir) else ("%s/sky.jpg" % dir)
	# archivo, scroll_scale, z_index, y_pos, target_height
	var defs := [
		[sky_path, 0.05, -100, 220.0, 920.0],
		["%s/far.png" % dir, 0.14, -80, 290.0, 740.0],
		["%s/mid.png" % dir, 0.28, -60, 305.0 if is_gym else (340.0 if is_profe_dom else (310.0 if is_root else 270.0)), 620.0 if is_profe_dom else (700.0 if is_root else 720.0)],
		["%s/floor.png" % dir, 1.0, -20, 463.0 if is_gym else 375.0, 860.0],
	]
	if not dir.contains("campus_cafe"):
		defs.append(["%s/fg.png" % dir, 1.35 if is_profe_dom else 1.45, -35, 345.0 if not is_root else 310.0, 760.0 if is_profe_dom else (860.0 if is_root else 880.0)])
	for d in defs:
		var path: String = d[0]
		if not ResourceLoader.exists(path):
			continue
		var tex := load(path) as Texture2D
		if tex == null:
			continue
		var px := Parallax2D.new()
		px.name = _parallax_name_for_z(int(d[2]))
		px.scroll_scale = Vector2(d[1], 0.0)
		px.z_index = d[2]
		var s: float = float(d[4]) / maxf(1.0, float(tex.get_height()))
		var scaled_w := float(tex.get_width()) * s
		px.repeat_size = Vector2(scaled_w, 0.0)
		px.repeat_times = 3
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.scale = Vector2(s, s)
		sp.position = Vector2(0.0, d[3])
		px.add_child(sp)
		_make_seamless_parallax(px, int(d[2]) == -60 and (dir.contains("profe_domain") or dir.contains("profe_lab") or dir.contains("root_access")))
		add_child(px)


func _parallax_name_for_z(z: int) -> String:
	match z:
		-100: return "SkyParallax"
		-60: return "MidParallax"
		-20: return "FloorParallax"
		_: return "FgParallax"


func _apply_seamless_to_tree(root: Node, dir_hint: String) -> void:
	if root == null:
		return
	var no_mirror_mid := dir_hint.contains("profe_domain") or dir_hint.contains("profe_lab") or dir_hint.contains("root_access")
	if root is Parallax2D:
		var px_self := root as Parallax2D
		_make_seamless_parallax(px_self, px_self.z_index == -60 and no_mirror_mid)
	for child in root.get_children():
		if child is Parallax2D:
			var px := child as Parallax2D
			_make_seamless_parallax(px, px.z_index == -60 and no_mirror_mid)
		else:
			_apply_seamless_to_tree(child, dir_hint)


func _make_seamless_parallax(px: Parallax2D, skip_mirror: bool) -> void:
	if px == null or px.has_meta("seamless_applied"):
		return
	px.set_meta("seamless_applied", true)
	var orig_sprites: Array[Sprite2D] = []
	for c in px.get_children():
		if c is Sprite2D and (c as Sprite2D).texture != null:
			orig_sprites.append(c as Sprite2D)
	if orig_sprites.is_empty():
		return
	var w := px.repeat_size.x
	if w <= 1.0:
		var first := orig_sprites[0]
		w = float(first.texture.get_width()) * absf(first.scale.x)
	if w <= 1.0:
		return
	if skip_mirror:
		px.repeat_size = Vector2(maxf(w + 260.0, 1720.0), 0.0)
		px.repeat_times = 3
		return
	for sp in orig_sprites:
		var sp_m := Sprite2D.new()
		sp_m.texture = sp.texture
		sp_m.scale = sp.scale
		sp_m.flip_h = not sp.flip_h
		sp_m.modulate = sp.modulate
		sp_m.position = Vector2(sp.position.x + w, sp.position.y)
		px.add_child(sp_m)
	px.repeat_size = Vector2(w * 2.0, 0.0)
	px.repeat_times = 3


func _setup_image_stage(img_path: String, pal: Dictionary) -> void:
	var tex := load(img_path) as Texture2D
	if tex == null:
		return
	var px := Parallax2D.new()
	px.scroll_scale = Vector2(0.35, 0.0)
	px.z_index = -90
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	var s := 740.0 / maxf(1.0, th)
	var scaled_w := tw * s
	px.repeat_size = Vector2(scaled_w * 2.0, 0.0)
	px.repeat_times = 3
	for k in 2:
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.scale = Vector2(s, s)
		sp.flip_h = (k % 2 == 1)
		sp.position = Vector2((k - 0.5) * scaled_w, 360.0)
		px.add_child(sp)
	add_child(px)
	# Línea de piso nítida para marcar el plano de combate
	var floor_px := Parallax2D.new()
	floor_px.scroll_scale = Vector2(1.0, 0.0)
	floor_px.z_index = -20
	var fl := StageLayer.new()
	fl.kind = "floor"
	fl.col = Color(pal.floor, 0.55)
	fl.accent = pal.accent
	floor_px.add_child(fl)
	add_child(floor_px)
