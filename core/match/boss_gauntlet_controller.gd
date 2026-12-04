class_name BossGauntletController
extends Node
## Controla el combate final estilo Hollow Knight ("El Consejo del Parche"):
## 5 jefes por turnos sentados en sus tronos, con incursiones telegrafiadas de los que esperan.

const COUNCIL_SCENE := preload("res://scenes/boss_council_bg.tscn")
const HP_SCALE := 0.65

var queue: Array[String] = []
var boss_fighters: Array[Fighter] = []
var current_idx: int = 0
var _bg: BossCouncilBg
var _raid_timer: float = 6.5
var _swapping: bool = false
var _domain_hidden: bool = false


func setup(mc: Node2D, boss_ids: Array[String]) -> void:
	queue = boss_ids.duplicate()
	boss_fighters.clear()
	current_idx = 0
	_bg = COUNCIL_SCENE.instantiate() as BossCouncilBg
	mc.add_child(_bg)
	_bg.setup(queue)
	scale_boss_hp(mc.f2)
	boss_fighters.append(mc.f2)
	for i in range(1, queue.size()):
		var bf := Fighter.new()
		bf.name = "Boss_%d_%s" % [i + 1, queue[i]]
		bf.z_index = 10
		mc.add_child(bf)
		mc._init_fighter(bf, queue[i], 2)
		bf.set_cpu(true, GameState.cpu_level)
		scale_boss_hp(bf)
		bf.opp = mc.f1
		bf.visible = false
		bf.active = false
		bf.process_mode = Node.PROCESS_MODE_DISABLED
		boss_fighters.append(bf)
	mc.hud.set_gauntlet_progress(1, queue.size())
	mc.hud.banner("EL CONSEJO DEL PARCHE", Color("ffd166"), "1/5 · %s" % mc.f2.data.display_name.to_upper(), 2.2)


func scale_boss_hp(f: Fighter) -> void:
	if f == null or f.data == null:
		return
	var scaled := roundf(f.data.max_hp * HP_SCALE)
	f.data = _clone_scaled(f.data, scaled)
	f.hp = scaled


func _clone_scaled(src: CharacterData, scaled: float) -> CharacterData:
	var c := CharacterData.new()
	c.id = src.id
	c.display_name = src.display_name
	c.color = src.color
	c.accent = src.accent
	c.max_hp = scaled
	c.walk_speed = src.walk_speed
	c.jump_v = src.jump_v
	c.dmg_mult = src.dmg_mult
	c.moves = src.moves
	c.domain = src.domain
	c.fatality_name = src.fatality_name
	c.fatality_style = src.fatality_style
	c.sprite_dir = src.sprite_dir
	c.intro_line = src.intro_line
	c.intro_vs = src.intro_vs
	return c


func set_council_visible(vis: bool) -> void:
	_domain_hidden = not vis
	if _bg != null:
		_bg.visible = vis


func tick(delta: float, mc: Node2D) -> void:
	if _swapping or _domain_hidden or mc.mode != mc.M.FIGHT or queue.size() <= 1:
		return
	_raid_timer -= delta
	if _raid_timer > 0.0:
		return
	var climax: bool = (current_idx == queue.size() - 1) and (mc.f2.hp < mc.f2.data.max_hp * 0.55)
	_raid_timer = 4.6 if climax else 7.4
	_spawn_raid_wave(mc, 2 if climax else 1)


func _spawn_raid_wave(mc: Node2D, count: int) -> void:
	var candidates: Array[int] = []
	for i in range(current_idx + 1, queue.size()):
		candidates.append(i)
	if candidates.is_empty():
		return
	candidates.shuffle()
	var wave := mini(count, candidates.size())
	for k in wave:
		var idx: int = candidates[k]
		if k > 0:
			await get_tree().create_timer(0.85).timeout
			if not is_instance_valid(mc) or mc.mode != mc.M.FIGHT:
				return
		_launch_single_raid(mc, idx)


func _launch_single_raid(mc: Node2D, idx: int) -> void:
	if _bg != null:
		_bg.set_throne_state(idx, BossCouncilBg.ThroneState.RAIDING)
	var striker := BossRaidStriker.new()
	mc.add_child(striker)
	striker.setup(queue[idx], idx, mc.f1)
	striker.finished.connect(func(b_idx: int) -> void:
		if _bg != null and b_idx > current_idx:
			_bg.set_throne_state(b_idx, BossCouncilBg.ThroneState.SEATED))


func handle_boss_ko(mc: Node2D, f2: Fighter) -> bool:
	if _swapping:
		return true
	if current_idx + 1 >= queue.size():
		if _bg != null:
			_bg.set_throne_state(current_idx, BossCouncilBg.ThroneState.DEFEATED)
		return false

	_swapping = true
	if _bg != null:
		_bg.set_throne_state(current_idx, BossCouncilBg.ThroneState.DEFEATED)
	current_idx += 1
	var next_id := queue[current_idx]
	f2.active = false
	mc.hud.banner("¡ENTRA %s!" % Roster.by_id(next_id).display_name.to_upper(),
		Roster.by_id(next_id).accent, "Jefe %d / %d" % [current_idx + 1, queue.size()], 1.3, true)
	Sfx.play("ko")
	await get_tree().create_timer(0.8).timeout
	if not is_instance_valid(mc) or not mc.is_inside_tree() or mc._lan_aborted or not is_instance_valid(f2) or not is_instance_valid(mc.f1) or (mc.mode != mc.M.FIGHT and mc.mode != mc.M.DOMAIN):
		_swapping = false
		return true

	var was_domain: bool = (mc.mode == mc.M.DOMAIN)
	if f2.domain_on:
		f2.end_domain()
	f2.active = false
	f2.visible = false
	f2.process_mode = Node.PROCESS_MODE_DISABLED

	var next_boss: Fighter = boss_fighters[current_idx] if current_idx < boss_fighters.size() else f2
	if next_boss != f2:
		next_boss.process_mode = Node.PROCESS_MODE_INHERIT
		next_boss.visible = true
	var spawn_x: float = clampf(mc.f1.position.x + 280.0, -520.0, 520.0)
	var face: int = -1 if mc.f1.position.x <= spawn_x else 1
	next_boss.reset_round(spawn_x, face)
	next_boss.position.y = 260.0
	next_boss.vel = Vector2(0.0, 120.0)
	next_boss.tag_invuln = 0.85
	next_boss.active = not was_domain
	mc.f2 = next_boss
	if mc.teams.size() >= 2 and mc.teams[1].size() >= 1:
		mc.teams[1][0] = next_boss
	mc.f1.opp = next_boss
	next_boss.opp = mc.f1
	if mc.tag_mode and mc.teams.size() >= 1:
		for tf in mc.teams[0]:
			if is_instance_valid(tf):
				tf.opp = next_boss
	mc.hud.setup(mc.f1, next_boss)
	mc.hud.set_gauntlet_progress(current_idx + 1, queue.size())
	mc.pause_menu.setup(mc.f1, next_boss, func() -> bool: return mc.mode == mc.M.FIGHT)
	if _bg != null:
		_bg.set_throne_state(current_idx, BossCouncilBg.ThroneState.ACTIVE)
	_swapping = false
	return true
