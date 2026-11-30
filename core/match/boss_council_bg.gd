class_name BossCouncilBg
extends Node2D
## Escenario animado de los 5 tronos del Consejo (nodos visuales editables en boss_council_bg.tscn).

enum ThroneState { SEATED, ACTIVE, RAIDING, DEFEATED }

const ASSET_DIR := "res://assets/stages/story_abner_cap12"
const BASE_POS := Vector2(0.0, -41.0)
const BASE_SCALE := Vector2(0.33, 0.33)

var _slots: Array[Node2D] = []
var _accents: Array[Color] = []
var _states: Array[int] = []
var _tweens: Array[Tween] = []
var _has_throne_tex: bool = false
var _elapsed: float = 0.0


func setup(boss_ids: Array[String]) -> void:
	_slots = [$Throne0, $Throne1, $Throne2, $Throne3, $Throne4]
	_accents.clear()
	_states.clear()
	_tweens.clear()
	var throne_path := "%s/throne.png" % ASSET_DIR
	var throne_tex := load(throne_path) as Texture2D if ResourceLoader.exists(throne_path) else null
	_has_throne_tex = throne_tex != null

	var dais: Sprite2D = get_node_or_null("DaisSprite") as Sprite2D
	var dais_path := "%s/council_dais.png" % ASSET_DIR
	if dais != null:
		if ResourceLoader.exists(dais_path):
			dais.texture = load(dais_path) as Texture2D
			dais.visible = dais.texture != null
		else:
			dais.visible = false

	for i in _slots.size():
		_tweens.append(null)
		_states.append(ThroneState.SEATED)
		var slot: Node2D = _slots[i]
		if i >= boss_ids.size():
			slot.visible = false
			_accents.append(Color.WHITE)
			continue
		slot.visible = true
		var c := Roster.by_id(boss_ids[i])
		_accents.append(c.accent)
		_apply_slot_textures(slot, c, throne_tex)
		var lbl := slot.get_node_or_null("NameLabel") as Label
		if lbl != null:
			lbl.text = c.display_name.to_upper()
			lbl.visible = false
		var start_st := ThroneState.ACTIVE if i == 0 else ThroneState.SEATED
		_states[i] = start_st
		_apply_instant_state(i, start_st)


func _apply_slot_textures(slot: Node2D, c: CharacterData, throne_tex: Texture2D) -> void:
	var seat: Polygon2D = slot.get_node("Seat")
	var t_sp: Sprite2D = slot.get_node("ThroneSprite")
	var trim: Line2D = slot.get_node("Trim")
	t_sp.visible = _has_throne_tex
	seat.visible = not _has_throne_tex
	trim.visible = not _has_throne_tex
	if _has_throne_tex:
		t_sp.texture = throne_tex

	var portrait: Sprite2D = slot.get_node("Portrait")
	var seated_path := "%s/seated_%s.png" % [ASSET_DIR, c.sprite_dir]
	if ResourceLoader.exists(seated_path):
		portrait.texture = load(seated_path) as Texture2D
	else:
		portrait.texture = SpriteRig.get_portrait_texture(c.sprite_dir)


func _process(delta: float) -> void:
	_elapsed += delta
	for i in _slots.size():
		if i >= _states.size() or not _slots[i].visible:
			continue
		if _states[i] == ThroneState.SEATED and (_tweens[i] == null or not _tweens[i].is_running()):
			var p: Sprite2D = _slots[i].get_node("Portrait")
			var bob := sin(_elapsed * 2.2 + float(i) * 1.1)
			p.position = BASE_POS + Vector2(0.0, bob * 2.5)
			p.scale = BASE_SCALE * Vector2(1.0 + bob * 0.015, 1.0 - bob * 0.015)


func set_throne_state(idx: int, st: ThroneState) -> void:
	if idx < 0 or idx >= _slots.size():
		return
	var prev := _states[idx]
	_states[idx] = st
	_kill_slot_tween(idx)
	_apply_slot_colors(idx, st)
	var portrait: Sprite2D = _slots[idx].get_node("Portrait")

	if st == ThroneState.SEATED:
		if prev == ThroneState.RAIDING:
			_animate_land(idx, portrait)
		else:
			portrait.visible = true
			portrait.position = BASE_POS
			portrait.scale = BASE_SCALE
			portrait.modulate = Color.WHITE
	elif st in [ThroneState.ACTIVE, ThroneState.RAIDING] and prev == ThroneState.SEATED:
		_animate_leap(idx, portrait)
	else:
		portrait.visible = false
		if st == ThroneState.DEFEATED:
			_animate_defeat_shake(idx)


func _apply_instant_state(idx: int, st: ThroneState) -> void:
	_apply_slot_colors(idx, st)
	var portrait: Sprite2D = _slots[idx].get_node("Portrait")
	portrait.visible = (st == ThroneState.SEATED)
	portrait.position = BASE_POS
	portrait.scale = BASE_SCALE


func _apply_slot_colors(idx: int, st: ThroneState) -> void:
	var slot: Node2D = _slots[idx]
	var seat: Polygon2D = slot.get_node("Seat")
	var t_sp: Sprite2D = slot.get_node("ThroneSprite")
	var trim: Line2D = slot.get_node("Trim")
	var lbl: Label = slot.get_node_or_null("NameLabel") as Label
	var acc := _accents[idx] if idx < _accents.size() else Color.GOLD

	match st:
		ThroneState.SEATED:
			seat.color = Color(0.14, 0.11, 0.22, 0.96)
			t_sp.modulate = Color.WHITE
			trim.default_color = Color(acc, 0.85)
			if lbl != null:
				lbl.modulate = Color.WHITE
		ThroneState.ACTIVE:
			seat.color = Color(acc.r * 0.35, acc.g * 0.35, acc.b * 0.35, 0.96)
			t_sp.modulate = Color(1.25, 1.15, 0.95, 1.0)
			trim.default_color = acc
			if lbl != null:
				lbl.modulate = acc
		ThroneState.RAIDING:
			seat.color = Color(0.45, 0.12, 0.15, 0.98)
			t_sp.modulate = Color(1.4, 0.55, 0.65, 1.0)
			trim.default_color = Color("ff3b5c")
			if lbl != null:
				lbl.modulate = Color("ff3b5c")
		ThroneState.DEFEATED:
			seat.color = Color(0.06, 0.06, 0.08, 0.65)
			t_sp.modulate = Color(0.35, 0.35, 0.4, 0.72)
			trim.default_color = Color(0.28, 0.28, 0.32, 0.5)
			if lbl != null:
				lbl.modulate = Color(0.45, 0.45, 0.5, 0.65)


func _kill_slot_tween(idx: int) -> void:
	if _tweens[idx] != null and _tweens[idx].is_valid():
		_tweens[idx].kill()
	_tweens[idx] = null


func _animate_leap(idx: int, p: Sprite2D) -> void:
	p.visible = true
	p.position = BASE_POS
	p.scale = BASE_SCALE
	p.modulate = Color.WHITE
	var tw := create_tween()
	_tweens[idx] = tw
	tw.tween_property(p, "scale", BASE_SCALE * Vector2(1.18, 0.78), 0.07)
	tw.parallel().tween_property(p, "position:y", BASE_POS.y + 8.0, 0.07)
	tw.tween_property(p, "scale", BASE_SCALE * Vector2(0.84, 1.24), 0.22)
	tw.parallel().tween_property(p, "position:y", BASE_POS.y - 165.0, 0.22)
	tw.parallel().tween_property(p, "modulate:a", 0.0, 0.22)
	tw.tween_callback(func() -> void: p.visible = false)


func _animate_land(idx: int, p: Sprite2D) -> void:
	p.visible = true
	p.position = BASE_POS + Vector2(0.0, -140.0)
	p.scale = BASE_SCALE * Vector2(0.88, 1.18)
	p.modulate = Color(1, 1, 1, 0.0)
	var tw := create_tween()
	_tweens[idx] = tw
	tw.tween_property(p, "position:y", BASE_POS.y + 6.0, 0.18)
	tw.parallel().tween_property(p, "modulate:a", 1.0, 0.14)
	tw.parallel().tween_property(p, "scale", BASE_SCALE * Vector2(1.16, 0.82), 0.18)
	tw.tween_property(p, "position", BASE_POS, 0.10)
	tw.parallel().tween_property(p, "scale", BASE_SCALE, 0.10)


func _animate_defeat_shake(idx: int) -> void:
	var slot: Node2D = _slots[idx]
	var orig_x := slot.position.x
	var tw := create_tween()
	_tweens[idx] = tw
	tw.tween_property(slot, "position:x", orig_x - 8.0, 0.04)
	tw.tween_property(slot, "position:x", orig_x + 8.0, 0.05)
	tw.tween_property(slot, "position:x", orig_x, 0.05)
