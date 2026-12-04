class_name ArcadeTowerData
extends RefCounted
## Definición de pisos, modificadores y premios para la Torre Arcade (8 pisos, 1v1 y 2v2 Relevo).

const TOTAL_FLOORS := 8

const MODIFIERS := {
	"none": {
		"id": "none",
		"name": "Combate Limpio",
		"icon": "⚔️",
		"desc": "Reglas estándar de la Torre.",
		"color": "#38bdf8",
	},
	"domain_surge": {
		"id": "domain_surge",
		"name": "Sobrecarga",
		"icon": "⚡",
		"desc": "Inicias cada ronda con 65% de energía y carga x1.5.",
		"color": "#a855f7",
	},
	"turbo": {
		"id": "turbo",
		"name": "Modo Turbo",
		"icon": "💨",
		"desc": "Velocidad de movimiento y golpes aumentada x1.20.",
		"color": "#22d3ee",
	},
	"glass_guard": {
		"id": "glass_guard",
		"name": "Guardia de Cristal",
		"icon": "🛡️",
		"desc": "La barra de guardia recibe +50% de daño al bloquear.",
		"color": "#f59e0b",
	},
	"prop_rain": {
		"id": "prop_rain",
		"name": "Lluvia de Objetos",
		"icon": "📦",
		"desc": "Los objetos del mapa reaparecen cada 10s y hacen +30% daño.",
		"color": "#fb7185",
	},
	"critical_fury": {
		"id": "critical_fury",
		"name": "Furia Crítica",
		"icon": "🔥",
		"desc": "Por debajo del 35% de vida haces +30% de daño.",
		"color": "#ef4444",
	},
}

const TROPHIES := [
	{
		"id": "tower_champ",
		"name": "Campeón de la Torre",
		"desc": "Completa los 8 pisos de la Torre Arcade.",
		"icon": "🏆",
	},
	{
		"id": "perfect_round",
		"name": "Intocable",
		"desc": "Gana un piso con al menos un round Perfecto (100% vida).",
		"icon": "💎",
	},
	{
		"id": "guard_crusher",
		"name": "Rompemuros",
		"desc": "Rompe la guardia de un rival en la Torre.",
		"icon": "💥",
	},
	{
		"id": "tag_master",
		"name": "Dúo Imparable",
		"desc": "Completa la Torre en modo 2v2 Relevo.",
		"icon": "🤝",
	},
	{
		"id": "no_continue",
		"name": "Sin Parpadear",
		"desc": "Corona los 8 pisos sin gastar ningún crédito de continuar.",
		"icon": "⚡",
	},
	{
		"id": "impossible_legend",
		"name": "Leyenda Imposible",
		"desc": "Supera la Torre Arcade en dificultad Imposible.",
		"icon": "👑",
	},
]


static func get_modifier_info(mod_id: String) -> Dictionary:
	return MODIFIERS.get(mod_id, MODIFIERS["none"])


static func score_mult_for_difficulty(diff: int) -> float:
	match clampi(diff, 1, 4):
		1:
			return 1.0
		2:
			return 1.2
		3:
			return 1.5
		4:
			return 2.0
		_:
			return 1.0


static func medal_for_score(score: int) -> String:
	if score >= 28000:
		return "S+"
	if score >= 20000:
		return "ORO"
	if score >= 13000:
		return "PLATA"
	return "BRONCE"


static func medal_color(medal: String) -> Color:
	match medal:
		"S+":
			return Color("ff4dff")
		"ORO":
			return Color("ffd166")
		"PLATA":
			return Color("cbd5e1")
		"BRONCE":
			return Color("d97706")
		_:
			return Color("64748b")


static func build_tower(p1_id: String, p1_partner_id: String, is_tag: bool, diff: int) -> Array[Dictionary]:
	var all_chars: Array = Roster.get_all()
	var pool: Array[String] = []
	for ch in all_chars:
		if ch.id != p1_id and (not is_tag or ch.id != p1_partner_id):
			pool.append(ch.id)
	pool.shuffle()

	var boss_id: String = "c7" if ("c7" in pool) else (pool[pool.size() - 1] if not pool.is_empty() else "c7")
	if boss_id in pool:
		pool.erase(boss_id)
	var sub_id: String = str(pool.pop_back()) if not pool.is_empty() else "c5"

	var ordered_rivals: Array[String] = []
	for i in 6:
		if i < pool.size():
			ordered_rivals.append(pool[i])
		else:
			ordered_rivals.append(str(all_chars[i % all_chars.size()].id))
	ordered_rivals.append(sub_id)
	ordered_rivals.append(boss_id)

	var all_ids: Array[String] = []
	for ch in all_chars:
		all_ids.append(str(ch.id))

	var stage_pool: Array[String] = []
	for st: Dictionary in GameState.VERSUS_STAGES:
		var lp := str(st.get("layers", ""))
		if not lp.is_empty() and not lp.ends_with("story_abner_cap12"):
			stage_pool.append(lp)
	stage_pool.shuffle()

	var mod_pool: Array[String] = ["domain_surge", "turbo", "glass_guard", "prop_rain", "critical_fury"]
	mod_pool.shuffle()
	var extra_mods: Array[String] = ["domain_surge", "turbo", "glass_guard", "prop_rain", "critical_fury"]
	extra_mods.shuffle()

	var base_diff := clampi(diff, 1, 4)
	var floors: Array[Dictionary] = []
	for idx in TOTAL_FLOORS:
		var floor_num := idx + 1
		var rival_id := ordered_rivals[idx]
		var partner_pool: Array[String] = all_ids.duplicate()
		partner_pool.erase(rival_id)
		partner_pool.erase(p1_id)
		if is_tag:
			partner_pool.erase(p1_partner_id)
		partner_pool.shuffle()
		var partner_id: String = partner_pool[0] if not partner_pool.is_empty() else "c2"

		var mod_id := "none"
		if idx >= 2:
			var m_idx := idx - 2
			mod_id = mod_pool[m_idx] if m_idx < mod_pool.size() else extra_mods[m_idx % extra_mods.size()]

		var role := ""
		var hp_mult := 1.0
		var floor_cpu := base_diff
		if floor_num <= 2:
			floor_cpu = maxi(1, base_diff - 1)
		elif floor_num == 7:
			role = "SUB-JEFE"
			hp_mult = 1.15
			floor_cpu = mini(4, base_diff + 1)
		elif floor_num == 8:
			role = "JEFE FINAL"
			hp_mult = 1.25
			floor_cpu = mini(4, maxi(3, base_diff + 1))

		var stage_layers := "res://assets/stages/story_abner_cap12" if floor_num == 8 else stage_pool[idx % stage_pool.size()]
		floors.append({
			"floor_num": floor_num,
			"rival_id": rival_id,
			"rival_partner_id": partner_id,
			"stage_layers": stage_layers,
			"mod_id": mod_id,
			"role": role,
			"cpu_level": floor_cpu,
			"boss_hp_mult": hp_mult,
		})
	return floors
