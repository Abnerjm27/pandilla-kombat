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

const HORIZON_Y := 520.0
const FLOOR_BOT_Y := 775.0
const FLOOR_TOP_FRACS := {
	"borrego_domain": 0.639, "campus_cafe": 0.621, "carito_cafe": 0.620,
	"carito_domain": 0.672, "cetina_cantina": 0.555, "david_fury": 0.628,
	"el_parcial_domain": 0.500, "entrega_final_domain": 0.669, "fabian_domain": 0.653, "juls_campus": 0.621,
	"mesa_final": 0.679, "miguel_debate": 0.628, "miss_english_domain": 0.500,
	"negro_stress": 0.606, "profe_domain": 0.642, "profe_lab": 0.556,
	"ronald_domain": 0.620, "ronald_studio": 0.622, "root_access": 0.601,
	"rrota_domain": 0.528, "santiago_domain": 0.639, "sergio_domain": 0.501,
	"story_abner_cap1": 0.581, "story_abner_cap2": 0.584, "story_abner_cap3": 0.601,
	"story_abner_cap4": 0.628, "story_abner_cap5": 0.547, "story_abner_cap6": 0.593,
	"story_abner_cap7": 0.602, "story_abner_cap8": 0.554, "story_abner_cap9": 0.598,
	"story_abner_cap10": 0.589, "story_abner_cap11": 0.588, "story_abner_cap12": 0.499,
	"story_abner_p2_entrega": 0.606,
	"wilson_domain": 0.507,
}
const MID_BOUNDS := {
	"carito_cafe": [0.174, 0.952], "carito_domain": [0.068, 0.924], "david_fury": [0.032, 0.968],
	"entrega_final_domain": [0.009, 0.770],
	"juls_campus": [0.560, 0.897], "mesa_final": [0.057, 0.936], "miguel_debate": [0.093, 0.968],
	"miss_english_domain": [0.113, 0.953], "negro_stress": [0.101, 0.960], "profe_domain": [0.014, 0.687],
	"profe_lab": [0.000, 0.712], "ronald_domain": [0.022, 0.937], "ronald_studio": [0.453, 0.816],
	"root_access": [0.140, 0.912], "santiago_domain": [0.000, 0.968],
	"story_abner_cap1": [0.000, 0.942], "story_abner_cap2": [0.242, 0.877], "story_abner_cap3": [0.000, 0.878],
	"story_abner_cap4": [0.017, 0.958], "story_abner_cap5": [0.081, 0.925], "story_abner_cap7": [0.116, 0.868],
	"story_abner_cap8": [0.000, 0.896],
	"story_abner_p2_entrega": [0.049, 0.760],
}
const FAR_BOUNDS := {
	"carito_cafe": [0.098, 0.966], "fabian_domain": [0.143, 0.879], "mesa_final": [0.028, 0.839],
	"miguel_debate": [0.000, 0.864], "ronald_studio": [0.000, 0.769],
}
static var _floor_horizon_cache: Dictionary = {}


static func _get_floor_top_frac(dir: String, tex: Texture2D) -> float:
	if _floor_horizon_cache.has(dir):
		return float(_floor_horizon_cache[dir])
	var key := dir.get_file()
	if FLOOR_TOP_FRACS.has(key):
		var cached := float(FLOOR_TOP_FRACS[key])
		_floor_horizon_cache[dir] = cached
		return cached
	var frac := 0.50
	var img := tex.get_image()
	if img != null and not img.is_empty():
		if img.is_compressed():
			img.decompress()
		if not img.is_compressed():
			var w := img.get_width()
			var h := img.get_height()
			var cols := maxi(1, int(floor(float(w) / 8.0)))
			for y in h:
				var opaque := 0
				var x := 0
				while x < w:
					if img.get_pixel(x, y).a > 0.15:
						opaque += 1
					x += 8
				if float(opaque) / float(cols) >= 0.50:
					frac = float(y) / maxf(1.0, float(h))
					break
	_floor_horizon_cache[dir] = frac
	return frac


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
	var is_profe_lab := dir.contains("profe_lab")
	var is_miss := dir.contains("miss_english_domain")
	var is_parcial := dir.contains("el_parcial_domain")
	var is_entrega_dom := dir.contains("entrega_final_domain")
	var is_ronald_studio := dir.contains("ronald_studio")
	var is_gym := dir.contains("story_abner_cap10")
	var center_framed := is_miss or is_parcial or is_entrega_dom or is_profe_dom or is_root or is_profe_lab or is_ronald_studio
	var stage_key := dir.get_file()
	var sky_path := "%s/sky.png" % dir if ResourceLoader.exists("%s/sky.png" % dir) else ("%s/sky.jpg" % dir)
	var floor_path := "%s/floor.png" % dir
	var floor_y := 520.0
	var floor_h := 510.0
	if ResourceLoader.exists(floor_path):
		var floor_tex := load(floor_path) as Texture2D
		if floor_tex != null:
			var top_frac := _get_floor_top_frac(dir, floor_tex)
			var opaque_frac := clampf(1.0 - top_frac, 0.25, 0.75)
			floor_h = (FLOOR_BOT_Y - HORIZON_Y) / opaque_frac
			floor_y = HORIZON_Y - (top_frac - 0.5) * floor_h
			if is_gym:
				# Meseta superior plana en 0.589..0.675 y acantilado de lava debajo de 0.675.
				# Escalar para que la roca plana cubra y=512..622 y los pies (GROUND_Y=600)
				# pisen firmemente sobre la roca y no sobre el borde/acantilado de lava.
				floor_h = 1280.0
				floor_y = 512.0 - (top_frac - 0.5) * floor_h
	var wide_unmirrored := is_profe_dom or is_root or is_profe_lab
	var far_y := 250.0
	var far_h := 720.0 if is_ronald_studio else 540.0
	if FAR_BOUNDS.has(stage_key):
		var fb: Array = FAR_BOUNDS[stage_key]
		var f_top := float(fb[0])
		var f_bot := float(fb[1])
		if f_top <= 0.04:
			far_h = maxf(far_h, (HORIZON_Y + 8.0 + 35.0) / maxf(0.55, f_bot))
		far_y = (HORIZON_Y + 8.0) - (f_bot - 0.5) * far_h
	var mid_y := 262.0 if wide_unmirrored else 272.0
	var mid_h := 720.0 if is_ronald_studio else (660.0 if wide_unmirrored else 560.0)
	if MID_BOUNDS.has(stage_key):
		var mb: Array = MID_BOUNDS[stage_key]
		var m_top := float(mb[0])
		var m_bot := float(mb[1])
		if m_top <= 0.04:
			mid_h = maxf(mid_h, (HORIZON_Y + 8.0 + 35.0) / maxf(0.55, m_bot))
		mid_y = (HORIZON_Y + 8.0) - (m_bot - 0.5) * mid_h
	# archivo, scroll_scale, z_index, y_pos, target_height
	var defs := [
		[sky_path, 0.05, -100, 285.0, 680.0],
		["%s/far.png" % dir, 0.14, -80, far_y, far_h],
		["%s/mid.png" % dir, 0.28, -60, mid_y, mid_h],
		[floor_path, 1.0, -20, floor_y, floor_h],
	]
	if not dir.contains("campus_cafe"):
		defs.append(["%s/fg.png" % dir, 1.35 if is_profe_dom else 1.45, -35, 272.0, 560.0])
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
		px.repeat_times = 1
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.scale = Vector2(s, s)
		var x_comp := 640.0 * (1.0 - float(d[1])) if center_framed else 0.0
		sp.position = Vector2(x_comp, d[3])
		px.add_child(sp)
		var skip_mirror := (int(d[2]) == -60 and (is_profe_dom or is_profe_lab or is_root)) or ((is_miss or is_parcial or is_entrega_dom or is_ronald_studio) and int(d[2]) in [-60, -80])
		_make_seamless_parallax(px, skip_mirror)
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
	var no_mirror_mid := dir_hint.contains("profe_domain") or dir_hint.contains("profe_lab") or dir_hint.contains("root_access") or dir_hint.contains("miss_english_domain")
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
		px.repeat_times = 2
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
	px.repeat_times = 1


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
	px.repeat_times = 1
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
