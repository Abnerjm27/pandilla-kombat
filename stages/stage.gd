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
	"astrid_domain": 0.667, "borrego_domain": 0.637, "campus_cafe": 0.646,
	"carito_cafe": 0.626, "carito_domain": 0.652, "cetina_cantina": 0.601,
	"david_fury": 0.646, "el_bug_domain": 0.646, "el_parcial_domain": 0.561,
	"entrega_final_domain": 0.605, "fabian_domain": 0.663, "juls_campus": 0.648,
	"mesa_final": 0.604, "miguel_debate": 0.666, "miss_english_domain": 0.702,
	"negro_stress": 0.663, "profe_domain": 0.649, "profe_lab": 0.605,
	"ronald_domain": 0.661, "ronald_studio": 0.625, "root_access": 0.667,
	"rrota_domain": 0.629, "santiago_domain": 0.646, "sergio_domain": 0.616,
	"story_abner_cap1": 0.673, "story_abner_cap2": 0.687, "story_abner_cap3": 0.743,
	"story_abner_cap4": 0.649, "story_abner_cap5": 0.712, "story_abner_cap6": 0.738,
	"story_abner_cap7": 0.699, "story_abner_cap8": 0.725, "story_abner_cap9": 0.755,
	"story_abner_cap10": 0.738, "story_abner_cap11": 0.733, "story_abner_cap12": 0.706,
	"story_abner_p2_entrega": 0.671,
	"story_abner_p2_wilson": 0.725, "story_abner_p2_sergio": 0.659, "story_abner_p2_miss_english": 0.726,
	"story_abner_p2_rrota": 0.710, "story_abner_p2_parcial": 0.725, "story_abner_p2_bug": 0.672,
	"story_abner_p2_astrid": 0.682,
	"wilson_domain": 0.699,
}
const MID_BOUNDS := {
	"astrid_domain": [0.000, 0.828], "borrego_domain": [0.000, 1.000], "campus_cafe": [0.063, 1.000],
	"carito_cafe": [0.000, 1.000], "carito_domain": [0.045, 1.000], "cetina_cantina": [0.000, 1.000],
	"david_fury": [0.057, 0.894], "el_bug_domain": [0.088, 0.846], "el_parcial_domain": [0.000, 0.835],
	"entrega_final_domain": [0.000, 1.000], "fabian_domain": [0.000, 1.000], "juls_campus": [0.167, 0.859],
	"mesa_final": [0.158, 0.873], "miguel_debate": [0.000, 0.887], "miss_english_domain": [0.000, 1.000],
	"negro_stress": [0.000, 0.913], "profe_domain": [0.000, 0.867], "profe_lab": [0.204, 0.873],
	"ronald_domain": [0.039, 0.997], "ronald_studio": [0.000, 1.000], "root_access": [0.000, 1.000],
	"rrota_domain": [0.000, 1.000], "santiago_domain": [0.000, 1.000], "sergio_domain": [0.000, 1.000],
	"story_abner_cap1": [0.551, 1.000], "story_abner_cap2": [0.063, 0.793], "story_abner_cap3": [0.000, 0.939],
	"story_abner_cap4": [0.087, 0.815], "story_abner_cap5": [0.000, 0.873], "story_abner_cap6": [0.000, 0.975],
	"story_abner_cap7": [0.000, 0.965], "story_abner_cap8": [0.240, 1.000], "story_abner_cap9": [0.002, 0.986],
	"story_abner_cap10": [0.000, 1.000], "story_abner_cap11": [0.000, 0.897], "story_abner_cap12": [0.000, 0.819],
	"story_abner_p2_entrega": [0.000, 0.944],
	"wilson_domain": [0.168, 1.000],
}
const FAR_BOUNDS := {
	"astrid_domain": [0.450, 1.000], "borrego_domain": [0.307, 0.858], "campus_cafe": [0.380, 1.000],
	"carito_cafe": [0.376, 1.000], "carito_domain": [0.242, 1.000], "cetina_cantina": [0.522, 1.000],
	"david_fury": [0.568, 1.000], "el_bug_domain": [0.361, 1.000], "el_parcial_domain": [0.282, 1.000], "entrega_final_domain": [0.244, 1.000],
	"fabian_domain": [0.074, 1.000], "juls_campus": [0.470, 0.834], "mesa_final": [0.224, 1.000],
	"miguel_debate": [0.408, 1.000], "miss_english_domain": [0.222, 1.000], "negro_stress": [0.503, 1.000],
	"profe_domain": [0.115, 0.816], "profe_lab": [0.495, 0.837], "ronald_domain": [0.290, 1.000],
	"ronald_studio": [0.412, 0.901], "root_access": [0.397, 1.000], "rrota_domain": [0.175, 1.000],
	"santiago_domain": [0.341, 0.929], "sergio_domain": [0.234, 1.000], "wilson_domain": [0.353, 1.000],
	"story_abner_cap1": [0.000, 0.746], "story_abner_cap2": [0.542, 1.000], "story_abner_cap3": [0.446, 1.000],
	"story_abner_cap4": [0.472, 1.000], "story_abner_cap5": [0.673, 1.000], "story_abner_cap6": [0.492, 0.978],
	"story_abner_cap7": [0.500, 0.961], "story_abner_cap8": [0.372, 0.800], "story_abner_cap9": [0.494, 0.910],
	"story_abner_cap10": [0.361, 0.943], "story_abner_cap11": [0.593, 1.000], "story_abner_p2_entrega": [0.264, 1.000],
	"story_abner_p2_wilson": [0.280, 1.000], "story_abner_p2_sergio": [0.466, 1.000], "story_abner_p2_miss_english": [0.507, 0.952],
	"story_abner_p2_rrota": [0.358, 1.000], "story_abner_p2_parcial": [0.110, 1.000], "story_abner_p2_bug": [0.384, 1.000],
	"story_abner_p2_astrid": [0.310, 1.000],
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
	var stage_key := dir.get_file()
	var is_2k_stage := true
	var center_framed := true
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
	var wide_unmirrored := is_profe_dom or is_root or is_profe_lab
	var far_y := 250.0
	var far_h := 740.0 if is_2k_stage else 540.0
	if FAR_BOUNDS.has(stage_key):
		var fb: Array = FAR_BOUNDS[stage_key]
		var f_top := float(fb[0])
		var f_bot := float(fb[1])
		if f_top <= 0.04:
			far_h = maxf(far_h, (HORIZON_Y + 8.0 + 35.0) / maxf(0.55, f_bot))
		far_y = (HORIZON_Y + 8.0) - (f_bot - 0.5) * far_h
	var mid_y := 262.0 if wide_unmirrored else 272.0
	var mid_h := 740.0 if is_2k_stage else (660.0 if wide_unmirrored else 560.0)
	if MID_BOUNDS.has(stage_key):
		var mb: Array = MID_BOUNDS[stage_key]
		var m_top := float(mb[0])
		var m_bot := float(mb[1])
		if m_top <= 0.04:
			mid_h = maxf(mid_h, (HORIZON_Y + 8.0 + 35.0) / maxf(0.55, m_bot))
		mid_y = (HORIZON_Y + 8.0) - (m_bot - 0.5) * mid_h
	# archivo, scroll_scale, z_index, y_pos, target_height
	var defs := [
		[sky_path, 0.05, -100, 340.0 if is_2k_stage else 285.0, 740.0 if is_2k_stage else 680.0],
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
		var skip_mirror := false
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
	var no_mirror_mid := false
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
