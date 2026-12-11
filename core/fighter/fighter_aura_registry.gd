class_name FighterAuraRegistry
extends RefCounted
## Registro centralizado de auras y configuraciones de Dominio por personaje (`c1..c15`).

const BinarySaiyanAuraClass := preload("res://core/combat/binary_saiyan_aura.gd")
const CardGamblerAuraClass := preload("res://core/combat/card_gambler_aura.gd")
const FuryDealerAuraClass := preload("res://core/combat/fury_dealer_aura.gd")
const EloquenceAuraClass := preload("res://core/combat/eloquence_aura.gd")
const StressPurpleAuraClass := preload("res://core/combat/stress_purple_aura.gd")
const DrunkHeartbreakAuraClass := preload("res://core/combat/drunk_heartbreak_aura.gd")
const ProfeBossAuraClass := preload("res://core/combat/profe_boss_aura.gd")
const CaritoAuraClass := preload("res://core/combat/carito_aura.gd")
const RonaldAuraClass := preload("res://core/combat/ronald_aura.gd")
const FabianAuraClass := preload("res://core/combat/fabian_aura.gd")
const SantiagoAuraClass := preload("res://core/combat/santiago_aura.gd")
const BorregoAuraClass := preload("res://core/combat/borrego_aura.gd")
const WilsonAuraClass := preload("res://core/combat/wilson_aura.gd")
const SergioAuraClass := preload("res://core/combat/sergio_aura.gd")
const MissEnglishAuraClass := preload("res://core/combat/miss_english_aura.gd")
const RrotaAuraClass := preload("res://core/combat/rrota_aura.gd")
const ElParcialAuraClass := preload("res://core/combat/el_parcial_aura.gd")
const ElBugAuraClass := preload("res://core/combat/el_bug_aura.gd")
const EntregaFinalAuraClass := preload("res://core/combat/entrega_final_aura.gd")
const AstridAuraClass := preload("res://core/combat/astrid_aura.gd")

const CONFIGS := {
	"c1": {
		"script": BinarySaiyanAuraClass,
		"mode_prop": "domain_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "abner_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c2": {
		"script": CardGamblerAuraClass,
		"mode_prop": "",
		"buff_timer": "",
		"domain_dir": "juls_domain",
		"merge_base": true,
		"keep_after_domain": false,
	},
	"c3": {
		"script": FuryDealerAuraClass,
		"mode_prop": "domain_mode",
		"buff_timer": "rage_time",
		"domain_dir": "david_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c4": {
		"script": EloquenceAuraClass,
		"mode_prop": "domain_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "miguel_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c5": {
		"script": StressPurpleAuraClass,
		"mode_prop": "demon_mode",
		"buff_timer": "rage_time",
		"domain_dir": "negro_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c6": {
		"script": DrunkHeartbreakAuraClass,
		"mode_prop": "domain_mode",
		"buff_timer": "rage_time",
		"domain_dir": "cetina_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c7": {
		"script": ProfeBossAuraClass,
		"mode_prop": "",
		"buff_timer": "rage_time",
		"domain_dir": "profe_domain",
		"merge_base": false,
		"keep_after_domain": true,
	},
	"c8": {
		"script": CaritoAuraClass,
		"mode_prop": "neko_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "carito_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c9": {
		"script": RonaldAuraClass,
		"mode_prop": "",
		"buff_timer": "coffee_time",
		"domain_dir": "ronald_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c10": {
		"script": FabianAuraClass,
		"mode_prop": "mugetsu_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "fabian_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c11": {
		"script": SantiagoAuraClass,
		"mode_prop": "titan_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "santiago_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c12": {
		"script": BorregoAuraClass,
		"mode_prop": "angel_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "borrego_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c13": {
		"script": WilsonAuraClass,
		"mode_prop": "summit_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "wilson_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c14": {
		"script": SergioAuraClass,
		"mode_prop": "neon_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "sergio_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c15": {
		"script": MissEnglishAuraClass,
		"mode_prop": "queen_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "miss_english_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c16": {
		"script": RrotaAuraClass,
		"mode_prop": "absolute_zero_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "rrota_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c17": {
		"script": ElParcialAuraClass,
		"mode_prop": "final_exam_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "el_parcial_domain",
		"merge_base": true,
		"keep_after_domain": true,
	},
	"c18": {
		"script": ElBugAuraClass,
		"mode_prop": "kernel_panic_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "el_bug_domain",
		"merge_base": false,
		"keep_after_domain": true,
	},
	"c19": {
		"script": EntregaFinalAuraClass,
		"mode_prop": "deadline_zero_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "entrega_final_domain",
		"merge_base": false,
		"keep_after_domain": true,
	},
	"c20": {
		"script": AstridAuraClass,
		"mode_prop": "sanctuary_mode",
		"buff_timer": "coffee_time",
		"domain_dir": "astrid_domain",
		"merge_base": false,
		"keep_after_domain": true,
	},
}


static func get_config(char_id: String) -> Dictionary:
	## Devuelve la configuración de aura/dominio para `char_id`, o `{}` si no existe.
	if CONFIGS.has(char_id):
		return CONFIGS[char_id]
	return {}
