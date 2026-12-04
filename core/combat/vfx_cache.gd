class_name VfxCache
extends RefCounted
## Caché en memoria de texturas de proyectiles y trampas durante el combate.
## Se limpia automáticamente al volver a menús para liberar VRAM sin provocar tirones por load() repetido.

const AmorStrikerClass = preload("res://core/combat/amor_striker.gd")
const MotoGirlStrikerClass = preload("res://core/combat/moto_girl_striker.gd")
const BossRaidStrikerClass = preload("res://core/combat/boss_raid_striker.gd")
const CmdMonsterClass = preload("res://core/match/cmd_monster.gd")

static var _tex_cache: Dictionary = {}
static var _seq_cache: Dictionary = {}


static func get_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var tex: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
	_tex_cache[path] = tex
	return tex


static func get_seq(pattern: String, count: int = 8) -> Array[Texture2D]:
	var k := "%s|%d" % [pattern, count]
	if _seq_cache.has(k):
		return _seq_cache[k]
	var out: Array[Texture2D] = []
	for i in count:
		var tex := get_tex(pattern % i)
		if tex != null:
			out.append(tex)
	_seq_cache[k] = out
	return out


static func clear_combat_caches() -> void:
	_tex_cache.clear()
	_seq_cache.clear()
	AmorStrikerClass.clear_cache()
	MotoGirlStrikerClass.clear_cache()
	BossRaidStrikerClass.clear_cache()
	CmdMonsterClass.clear_cache()
