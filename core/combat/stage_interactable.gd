class_name StageInteractable
extends Node2D
## Objeto interactivo del escenario estilo Injustice: 1 uso por ronda, animaciones por spritesheet.

signal broken_shake(amount: float)

enum State { READY, PICKUP, FLYING, BREAKING, USED }

const PICKUP_DURATION := 0.18
const THROW_SPEED_X := 840.0
const THROW_VEL_Y := -210.0
const THROW_GRAVITY := 720.0
const INTERACT_RANGE_X := 115.0

@onready var shadow: Polygon2D = $Shadow
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var prompt_lbl: Label = $PromptLabel

var prop_id: String = ""
var home_x: float = 0.0
var ground_y: float = 600.0
var state: int = State.READY
var thrower: Fighter = null
var dir: int = 1
var vel: Vector2 = Vector2.ZERO
var _pickup_t: float = 0.0
var _pickup_start: Vector2 = Vector2.ZERO
var _hit_done: bool = false
var _respawn_timer: float = 0.0


func _ready() -> void:
	add_to_group("stage_interactables")
	if sprite != null and not sprite.animation_finished.is_connected(_on_sprite_anim_finished):
		sprite.animation_finished.connect(_on_sprite_anim_finished)


func setup(p_id: String, p_home_x: float, gy: float) -> void:
	prop_id = p_id
	home_x = p_home_x
	ground_y = gy
	var sf := _build_sprite_frames(prop_id)
	if sprite != null and sf != null:
		sprite.sprite_frames = sf
		sprite.scale = Vector2(0.68, 0.68)
		sprite.position = Vector2(0.0, -78.0)
	reset_for_round()


func reset_for_round() -> void:
	position = Vector2(home_x, ground_y)
	state = State.READY
	thrower = null
	vel = Vector2.ZERO
	_pickup_t = 0.0
	_hit_done = false
	visible = true
	if shadow != null:
		shadow.visible = true
	if prompt_lbl != null:
		prompt_lbl.visible = false
	if sprite != null:
		sprite.flip_h = false
		sprite.modulate = Color.WHITE
		if sprite.sprite_frames != null and sprite.sprite_frames.has_animation("idle"):
			sprite.play("idle")


func is_in_range(f: Fighter) -> bool:
	return state == State.READY and f != null and is_instance_valid(f) and f.active and f.grounded() and absf(f.position.x - position.x) <= INTERACT_RANGE_X


func update_prompt(f1: Fighter, f2: Fighter) -> void:
	if prompt_lbl == null:
		return
	if state != State.READY:
		prompt_lbl.visible = false
		return
	var p1_near := is_in_range(f1) and not f1.is_cpu
	var p2_near := is_in_range(f2) and not f2.is_cpu
	if p1_near:
		var gs := get_node_or_null("/root/GameState")
		var scheme := str(gs.call("get_player_input_scheme", 1)) if gs != null else "wasd"
		if scheme == "touch":
			prompt_lbl.visible = false
		else:
			prompt_lbl.text = "LB" if scheme == "gamepad" else "[E]"
			prompt_lbl.add_theme_color_override("font_color", Color("70f3ff"))
			prompt_lbl.visible = true
	elif p2_near:
		var gs := get_node_or_null("/root/GameState")
		var scheme2 := str(gs.call("get_player_input_scheme", 2)) if gs != null else "arrows"
		prompt_lbl.text = "LB" if scheme2 == "gamepad" else "[J]"
		prompt_lbl.add_theme_color_override("font_color", Color("ffd166"))
		prompt_lbl.visible = true
	else:
		prompt_lbl.visible = false
	if sprite != null:
		if p1_near or p2_near:
			var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.01)
			sprite.modulate = Color(1.0 + 0.25 * pulse, 1.0 + 0.25 * pulse, 1.15, 1.0)
		else:
			sprite.modulate = Color.WHITE


func activate(f: Fighter) -> bool:
	if not is_in_range(f) or f.opp == null:
		return false
	state = State.PICKUP
	thrower = f
	dir = 1 if f.opp.position.x >= f.position.x else -1
	_pickup_t = 0.0
	_pickup_start = position
	_hit_done = false
	if prompt_lbl != null:
		prompt_lbl.visible = false
	if shadow != null:
		shadow.visible = false
	if sprite != null:
		sprite.modulate = Color.WHITE
	f.play_prop_throw(dir)
	Sfx.play("whoosh_light")
	return true


func _physics_process(delta: float) -> void:
	match state:
		State.PICKUP:
			_pickup_t += delta
			var t := clampf(_pickup_t / PICKUP_DURATION, 0.0, 1.0)
			if is_instance_valid(thrower):
				var hand_pos := thrower.position + Vector2(dir * 26.0, -108.0)
				position = _pickup_start.lerp(hand_pos, t)
			if t >= 1.0:
				_launch()
		State.FLYING:
			vel.y += THROW_GRAVITY * delta
			position += vel * delta
			if not _hit_done and is_instance_valid(thrower) and is_instance_valid(thrower.opp):
				var target := thrower.opp
				if target.visible and target.active and not target.ghost and not target.domain_invuln and target.tag_invuln <= 0.0 and not (target.state in [Fighter.S.KO, Fighter.S.FINISH_STUN, Fighter.S.SCRIPTED]):
					var prop_box := Rect2(position - Vector2(46.0, 92.0), Vector2(92.0, 92.0))
					if prop_box.intersects(target.hurtbox()):
						_hit_done = true
						var prop_atk := AttackData.new()
						prop_atk.key = "stage_prop"
						var gs := get_node_or_null("/root/GameState")
						var is_rain := (gs != null and bool(gs.get("arcade_mode")) and str(gs.get("arcade_active_mod")) == "prop_rain")
						prop_atk.damage = 98.0 if is_rain else 75.0
						prop_atk.guard_damage = 38.0
						prop_atk.unblockable = false
						prop_atk.hitstun = 28
						prop_atk.blockstun = 18
						prop_atk.knockback = 460.0
						prop_atk.launch = 260.0
						prop_atk.meter = 8.0
						target.take_hit(thrower, prop_atk, true)
						_trigger_break()
						return
			if position.y >= ground_y or absf(position.x) > 1180.0:
				position.y = minf(position.y, ground_y)
				_trigger_break()
		State.USED:
			var gs_u := get_node_or_null("/root/GameState")
			if gs_u != null and bool(gs_u.get("arcade_mode")) and str(gs_u.get("arcade_active_mod")) == "prop_rain":
				_respawn_timer -= delta
				if _respawn_timer <= 0.0:
					reset_for_round()


func _launch() -> void:
	state = State.FLYING
	vel = Vector2(float(dir) * THROW_SPEED_X, THROW_VEL_Y)
	if sprite != null:
		sprite.flip_h = dir < 0
		if sprite.sprite_frames != null and sprite.sprite_frames.has_animation("throw"):
			sprite.play("throw")
	Sfx.play("whoosh_heavy")


func _trigger_break() -> void:
	if state == State.BREAKING or state == State.USED:
		return
	state = State.BREAKING
	_respawn_timer = 10.0
	vel = Vector2.ZERO
	broken_shake.emit(8.0)
	Sfx.play("hit_heavy")
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation("break"):
		sprite.play("break")
	else:
		state = State.USED
		visible = false


func _on_sprite_anim_finished() -> void:
	if state == State.BREAKING:
		state = State.USED
		visible = false


static func _build_sprite_frames(p_id: String) -> SpriteFrames:
	var sf := SpriteFrames.new()
	var specs := {
		"idle": {"fps": 6.0, "loop": true},
		"throw": {"fps": 18.0, "loop": true},
		"break": {"fps": 18.0, "loop": false},
	}
	for anim: String in specs.keys():
		sf.add_animation(anim)
		sf.set_animation_speed(anim, float(specs[anim].fps))
		sf.set_animation_loop(anim, bool(specs[anim].loop))
		for i in 8:
			var path := "res://assets/props/%s/%s_%02d.png" % [p_id, anim, i]
			if ResourceLoader.exists(path):
				var tex := load(path) as Texture2D
				if tex != null:
					sf.add_frame(anim, tex)
			else:
				break
	if sf.get_frame_count("idle") == 0:
		return null
	return sf
