class_name StageProps
extends RefCounted
## Catálogo de objetos interactivos por escenario para Versus (1v1 y 2v2 Tag).

const STAGE_PROP_MAP := {
	"campus_cafe": [
		{"id": "cafe_chair", "x": -560.0},
		{"id": "coffee_machine", "x": 560.0},
	],
	"carito_cafe": [
		{"id": "coffee_machine", "x": -560.0},
		{"id": "cafe_chair", "x": 560.0},
	],
	"juls_campus": [
		{"id": "casino_stool", "x": -560.0},
		{"id": "barrel", "x": 560.0},
	],
	"story_abner_cap2": [
		{"id": "traffic_cone", "x": -560.0},
		{"id": "barrel", "x": 560.0},
	],
	"story_abner_cap3": [
		{"id": "debate_podium", "x": -560.0},
		{"id": "cafe_chair", "x": 560.0},
	],
	"story_abner_cap4": [
		{"id": "traffic_cone", "x": -560.0},
		{"id": "cafe_chair", "x": 560.0},
	],
	"story_abner_cap5": [
		{"id": "barrel", "x": -560.0},
		{"id": "casino_stool", "x": 560.0},
	],
	"david_fury": [
		{"id": "traffic_cone", "x": -560.0},
		{"id": "barrel", "x": 560.0},
	],
	"cetina_cantina": [
		{"id": "barrel", "x": -560.0},
		{"id": "casino_stool", "x": 560.0},
	],
	"negro_stress": [
		{"id": "traffic_cone", "x": -560.0},
		{"id": "cafe_chair", "x": 560.0},
	],
	"profe_lab": [
		{"id": "crt_monitor", "x": -560.0},
		{"id": "cafe_chair", "x": 560.0},
	],
	"miguel_debate": [
		{"id": "debate_podium", "x": -560.0},
		{"id": "cafe_chair", "x": 560.0},
	],
	"ronald_studio": [
		{"id": "disco_ball", "x": -560.0},
		{"id": "casino_stool", "x": 560.0},
	],
	"story_abner_cap10": [
		{"id": "gym_dumbbell", "x": -560.0},
		{"id": "barrel", "x": 560.0},
	],
	"story_abner_cap11": [
		{"id": "angel_urn", "x": -560.0},
		{"id": "throne_brazier", "x": 560.0},
	],
	"story_abner_cap12": [
		{"id": "throne_brazier", "x": -560.0},
		{"id": "angel_urn", "x": 560.0},
	],
	"astrid_domain": [
		{"id": "angel_urn", "x": -560.0},
		{"id": "throne_brazier", "x": 560.0},
	],
	"borrego_domain": [
		{"id": "angel_urn", "x": -560.0},
		{"id": "throne_brazier", "x": 560.0},
	],
	"carito_domain": [
		{"id": "coffee_machine", "x": -560.0},
		{"id": "casino_stool", "x": 560.0},
	],
	"mesa_final": [
		{"id": "throne_brazier", "x": -560.0},
		{"id": "casino_stool", "x": 560.0},
	],
	"profe_domain": [
		{"id": "crt_monitor", "x": -560.0},
		{"id": "debate_podium", "x": 560.0},
	],
	"ronald_domain": [
		{"id": "disco_ball", "x": -560.0},
		{"id": "casino_stool", "x": 560.0},
	],
	"santiago_domain": [
		{"id": "gym_dumbbell", "x": -560.0},
		{"id": "barrel", "x": 560.0},
	],
	"rrota_domain": [
		{"id": "ice_crystal", "x": -560.0},
		{"id": "throne_brazier", "x": 560.0},
	],
	"wilson_domain": [
		{"id": "ice_crystal", "x": -560.0},
		{"id": "traffic_cone", "x": 560.0},
	],
	"root_access": [
		{"id": "cyber_server", "x": -560.0},
		{"id": "crt_monitor", "x": 560.0},
	],
	"el_bug_domain": [
		{"id": "cyber_server", "x": -560.0},
		{"id": "crt_monitor", "x": 560.0},
	],
	"fabian_domain": [
		{"id": "cyber_server", "x": -560.0},
		{"id": "debate_podium", "x": 560.0},
	],
	"el_parcial_domain": [
		{"id": "clock_pedestal", "x": -560.0},
		{"id": "debate_podium", "x": 560.0},
	],
	"entrega_final_domain": [
		{"id": "clock_pedestal", "x": -560.0},
		{"id": "cyber_server", "x": 560.0},
	],
	"sergio_domain": [
		{"id": "neon_amp", "x": -560.0},
		{"id": "casino_stool", "x": 560.0},
	],
	"miss_english_domain": [
		{"id": "tea_cart", "x": -560.0},
		{"id": "cafe_chair", "x": 560.0},
	],
	"story_abner_p2_wilson": [
		{"id": "ice_crystal", "x": -560.0},
		{"id": "traffic_cone", "x": 560.0},
	],
	"story_abner_p2_sergio": [
		{"id": "neon_amp", "x": -560.0},
		{"id": "casino_stool", "x": 560.0},
	],
	"story_abner_p2_miss_english": [
		{"id": "tea_cart", "x": -560.0},
		{"id": "cafe_chair", "x": 560.0},
	],
	"story_abner_p2_rrota": [
		{"id": "ice_crystal", "x": -560.0},
		{"id": "barrel", "x": 560.0},
	],
	"story_abner_p2_parcial": [
		{"id": "clock_pedestal", "x": -560.0},
		{"id": "debate_podium", "x": 560.0},
	],
	"story_abner_p2_bug": [
		{"id": "cyber_server", "x": -560.0},
		{"id": "crt_monitor", "x": 560.0},
	],
	"story_abner_p2_astrid": [
		{"id": "angel_urn", "x": -560.0},
		{"id": "tea_cart", "x": 560.0},
	],
}

const FALLBACK_PROPS := [
	{"id": "cafe_chair", "x": -560.0},
	{"id": "barrel", "x": 560.0},
]

const AVAILABLE_FALLBACK_ORDER := [
	"cafe_chair",
	"coffee_machine",
	"casino_stool",
	"barrel",
	"traffic_cone",
	"crt_monitor",
	"debate_podium",
	"disco_ball",
	"gym_dumbbell",
	"angel_urn",
	"throne_brazier",
	"ice_crystal",
	"cyber_server",
	"clock_pedestal",
	"neon_amp",
	"tea_cart",
]


static func for_stage(layers_path: String) -> Array:
	var key := layers_path.get_file()
	var list: Array = STAGE_PROP_MAP.get(key, FALLBACK_PROPS)
	var out: Array = []
	for entry: Dictionary in list:
		var pid := resolve_available_id(str(entry.get("id", "cafe_chair")))
		if not pid.is_empty():
			out.append({"id": pid, "x": float(entry.get("x", 0.0))})
	return out


static func resolve_available_id(prop_id: String) -> String:
	if _has_prop_frames(prop_id):
		return prop_id
	for alt_id: String in AVAILABLE_FALLBACK_ORDER:
		if _has_prop_frames(alt_id):
			return alt_id
	return ""


static func _has_prop_frames(prop_id: String) -> bool:
	return ResourceLoader.exists("res://assets/props/%s/idle_00.png" % prop_id)
