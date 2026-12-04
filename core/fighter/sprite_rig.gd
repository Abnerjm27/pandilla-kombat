class_name SpriteRig
extends AnimatedSprite2D
## Carga las animaciones PNG de res://assets/characters/<dir>/<anim>/<anim>_XX.png.

const ANIMS := {
	"idle": {"fps": 12.0, "loop": true},
	"intro": {"fps": 12.0, "loop": false},
	"walk": {"fps": 14.0, "loop": true},
	"crouch": {"fps": 12.0, "loop": false},
	"jump": {"fps": 12.0, "loop": false},
	"jump_fwd": {"fps": 12.0, "loop": false},
	"jump_back": {"fps": 12.0, "loop": false},
	"l1": {"fps": 24.0, "loop": false},
	"l2": {"fps": 24.0, "loop": false},
	"l3": {"fps": 24.0, "loop": false},
	"heavy": {"fps": 24.0, "loop": false},
	"sweep": {"fps": 24.0, "loop": false},
	"air": {"fps": 24.0, "loop": false},
	"hitstun": {"fps": 11.0, "loop": false},
	"block": {"fps": 12.0, "loop": false},
	"blockstun": {"fps": 12.0, "loop": false},
	"ko": {"fps": 14.0, "loop": false},
	"win": {"fps": 12.0, "loop": true},
	"cast_code": {"fps": 20.0, "loop": false},
	"cast_sudo": {"fps": 24.0, "loop": false},
	"espresso": {"fps": 18.0, "loop": false},
	"coldbrew": {"fps": 18.0, "loop": false},
	"throw": {"fps": 22.0, "loop": false},
}

const MOVE_TO_ANIM := {
	"sa": "cast_code",
	"sb": "cast_sudo",
	"sc": "espresso",
	"sd": "coldbrew",
	"guard_break": "heavy",
	"throw_prop": "cast_sudo",
}


static var _frames_cache: Dictionary = {}
static var _frames_cache_order: Array[String] = []
static var _preview_frames_cache: Dictionary = {}
static var _preview_pending: Dictionary = {}
static var _portrait_cache: Dictionary = {}
static var _dir_anim_paths: Dictionary = {}

const MAX_CACHED_FULL_DIRS := 8


static func get_portrait_texture(sprite_dir: String) -> Texture2D:
	if sprite_dir.is_empty():
		return null
	if _portrait_cache.has(sprite_dir):
		return _portrait_cache[sprite_dir] as Texture2D
	var path := "res://assets/characters/%s/idle/idle_00.png" % sprite_dir
	if not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex != null:
		_portrait_cache[sprite_dir] = tex
	return tex


static func request_preview_threaded(sprite_dir: String) -> void:
	if sprite_dir.is_empty() or has_preview_cache(sprite_dir) or _preview_pending.has(sprite_dir):
		return
	var folder := "res://assets/characters/%s/idle" % sprite_dir
	var files := _collect_frames(folder, "idle")
	if files.is_empty():
		return
	for path in files:
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			ResourceLoader.load_threaded_request(path, "Texture2D", false)
	_preview_pending[sprite_dir] = files


static func poll_preview_frames(sprite_dir: String) -> SpriteFrames:
	if sprite_dir.is_empty():
		return null
	if _frames_cache.has(sprite_dir):
		return _frames_cache[sprite_dir] as SpriteFrames
	if _preview_frames_cache.has(sprite_dir):
		return _preview_frames_cache[sprite_dir] as SpriteFrames
	if not _preview_pending.has(sprite_dir):
		return null
	var files: Array = _preview_pending[sprite_dir]
	for path in files:
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return null
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.set_animation_speed("idle", ANIMS["idle"].fps)
	frames.set_animation_loop("idle", ANIMS["idle"].loop)
	for path in files:
		var tex: Texture2D = null
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
			tex = ResourceLoader.load_threaded_get(path) as Texture2D
		if tex == null:
			tex = load(path) as Texture2D
		if tex != null:
			frames.add_frame("idle", tex)
	_preview_pending.erase(sprite_dir)
	if frames.get_frame_count("idle") == 0:
		return null
	_preview_frames_cache[sprite_dir] = frames
	return frames


static func get_preview_frames(sprite_dir: String) -> SpriteFrames:
	if sprite_dir.is_empty():
		return null
	var full: SpriteFrames = _frames_cache.get(sprite_dir, null)
	if full != null:
		return full
	var cached: SpriteFrames = _preview_frames_cache.get(sprite_dir, null)
	if cached != null:
		return cached
	var folder := "res://assets/characters/%s/idle" % sprite_dir
	var files := _collect_frames(folder, "idle")
	if files.is_empty():
		return null
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.set_animation_speed("idle", ANIMS["idle"].fps)
	frames.set_animation_loop("idle", ANIMS["idle"].loop)
	for path in files:
		var tex := load(path) as Texture2D
		if tex != null:
			frames.add_frame("idle", tex)
	if frames.get_frame_count("idle") == 0:
		return null
	_preview_frames_cache[sprite_dir] = frames
	return frames


static func has_preview_cache(sprite_dir: String) -> bool:
	return _frames_cache.has(sprite_dir) or _preview_frames_cache.has(sprite_dir)


static func try_create_preview(sprite_dir: String) -> SpriteRig:
	var frames := get_preview_frames(sprite_dir)
	if frames == null:
		return null
	var rig := SpriteRig.new()
	rig.sprite_frames = frames
	rig.offset = Vector2(0, -232)
	rig.scale = Vector2(0.5, 0.5)
	rig.play("idle")
	return rig


static func _get_anim_paths(sprite_dir: String) -> Dictionary:
	if _dir_anim_paths.has(sprite_dir):
		return _dir_anim_paths[sprite_dir]
	var base := "res://assets/characters/%s" % sprite_dir
	var map := {}
	for anim in ANIMS:
		var folder := "%s/%s" % [base, anim]
		var files := _collect_frames(folder, anim)
		if not files.is_empty():
			map[anim] = files
	_dir_anim_paths[sprite_dir] = map
	return map


static func _touch_frames_cache(sprite_dir: String) -> void:
	var idx := _frames_cache_order.find(sprite_dir)
	if idx >= 0:
		_frames_cache_order.remove_at(idx)
	_frames_cache_order.append(sprite_dir)


static func prune_frames_cache(keep_dirs: Array[String] = []) -> void:
	for k in _frames_cache.keys():
		var dir_key := str(k)
		if not (dir_key in keep_dirs):
			_frames_cache.erase(dir_key)
	var next_order: Array[String] = []
	for dir_key in _frames_cache_order:
		if _frames_cache.has(dir_key):
			next_order.append(dir_key)
	_frames_cache_order = next_order


static func clear_menu_caches() -> void:
	_preview_frames_cache.clear()
	_preview_pending.clear()
	_portrait_cache.clear()


static func clear_all_caches() -> void:
	clear_menu_caches()
	_frames_cache.clear()
	_frames_cache_order.clear()
	_dir_anim_paths.clear()


static func request_threaded_dir(sprite_dir: String) -> Array[String]:
	var requested: Array[String] = []
	if sprite_dir.is_empty() or _frames_cache.has(sprite_dir):
		return requested
	var map := _get_anim_paths(sprite_dir)
	for anim in map:
		var files: Array = map[anim]
		for path in files:
			var status := ResourceLoader.load_threaded_get_status(path)
			if status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				ResourceLoader.load_threaded_request(path, "Texture2D", false)
			requested.append(path)
	return requested


static func get_or_build_frames(sprite_dir: String) -> SpriteFrames:
	if sprite_dir.is_empty():
		return null
	var cached: SpriteFrames = _frames_cache.get(sprite_dir, null)
	if cached != null:
		_touch_frames_cache(sprite_dir)
		return cached
	var map := _get_anim_paths(sprite_dir)
	if map.is_empty():
		return null
	var frames := SpriteFrames.new()
	var loaded := 0
	for anim in map:
		var files: Array = map[anim]
		if not frames.has_animation(anim):
			frames.add_animation(anim)
		frames.set_animation_speed(anim, ANIMS[anim].fps)
		frames.set_animation_loop(anim, ANIMS[anim].loop)
		for path in files:
			var tex: Texture2D = null
			if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
				tex = ResourceLoader.load_threaded_get(path) as Texture2D
			if tex == null:
				tex = load(path) as Texture2D
			if tex != null:
				frames.add_frame(anim, tex)
		loaded += 1
	if loaded == 0:
		return null
	_frames_cache[sprite_dir] = frames
	_touch_frames_cache(sprite_dir)
	while _frames_cache.size() > MAX_CACHED_FULL_DIRS and not _frames_cache_order.is_empty():
		var evict_dir: String = _frames_cache_order.pop_front()
		if evict_dir != sprite_dir:
			_frames_cache.erase(evict_dir)
	return frames


static func try_create(sprite_dir: String) -> SpriteRig:
	var frames := get_or_build_frames(sprite_dir)
	if frames == null:
		return null
	var rig := SpriteRig.new()
	rig.sprite_frames = frames
	rig.offset = Vector2(0, -232)
	rig.scale = Vector2(0.5, 0.5)
	rig.play("idle")
	return rig


static func _collect_frames(folder: String, anim: String) -> Array[String]:
	var out: Array[String] = []
	for i in 32:
		var path := "%s/%s_%02d.png" % [folder, anim, i]
		if ResourceLoader.exists(path):
			out.append(path)
		else:
			break
	return out


func sync(state: int, atk: AttackData, facing: int, col_mod: Color, squash_y: float, rot: float,
		blocking: bool = false, walk_back: bool = false, vel: Vector2 = Vector2.ZERO, air_h: float = 0.0,
		scripted_anim: String = "") -> void:
	flip_h = facing < 0
	modulate = col_mod
	scale = Vector2(0.5, 0.5 * squash_y)
	rotation = rot
	var target := _resolve_anim(state, atk, blocking, vel, facing, scripted_anim)
	if not sprite_frames.has_animation(target):
		if target == "blockstun" and sprite_frames.has_animation("block"):
			target = "block"
		elif (target == "jump_fwd" or target == "jump_back") and sprite_frames.has_animation("jump"):
			target = "jump"
		elif target in ["cast_sudo", "espresso", "coldbrew", "throw"] and sprite_frames.has_animation("cast_code"):
			target = "cast_code"
		elif target in ["cast_code", "coldbrew", "throw"] and sprite_frames.has_animation("cast_sudo"):
			target = "cast_sudo"
		elif target == "air":
			if sprite_frames.has_animation("heavy"):
				target = "heavy"
			elif sprite_frames.has_animation("l1"):
				target = "l1"
			else:
				target = "idle"
		elif target == "sweep":
			if sprite_frames.has_animation("l3"):
				target = "l3"
			elif sprite_frames.has_animation("crouch"):
				target = "crouch"
			else:
				target = "idle"
		elif target == "hitstun" and sprite_frames.has_animation("block"):
			target = "block"
		else:
			target = "idle"
	if target in ["jump", "jump_fwd", "jump_back"]:
		if animation != target:
			animation = target
		pause()
		var cnt := sprite_frames.get_frame_count(target)
		var fidx := 0
		if cnt >= 8:
			if vel.y < -500.0:
				fidx = 1
			elif vel.y < -150.0:
				fidx = 2
			elif vel.y < 150.0:
				fidx = 3
			elif air_h > 80.0:
				fidx = 5
			elif air_h > 35.0:
				fidx = 6
			else:
				fidx = 7
		else:
			if vel.y < -280.0:
				fidx = 0
			elif vel.y < 180.0:
				fidx = mini(1, cnt - 1)
			elif air_h > 45.0:
				fidx = mini(2, cnt - 1)
			else:
				fidx = cnt - 1
		frame = fidx
		# Inclinación dinámica según dirección del salto
		if target == "jump_fwd":
			rotation = 0.06 * signf(vel.x) * signf(facing)
		elif target == "jump_back":
			rotation = -0.06 * signf(vel.x) * signf(facing)
		elif absf(vel.x) > 30.0:
			rotation = 0.10 * signf(vel.x) * signf(facing)
		else:
			rotation = 0.0
		return
	speed_scale = -1.0 if (target == "walk" and walk_back) else 1.0
	if animation != target:
		play(target)


func _resolve_anim(state: int, atk: AttackData, blocking: bool, vel: Vector2, facing: int = 1, scripted_anim: String = "") -> String:
	match state:
		Fighter.S.SCRIPTED:
			return scripted_anim if not scripted_anim.is_empty() else "idle"
		Fighter.S.WALK: return "block" if blocking else "walk"
		Fighter.S.CROUCH: return "block" if blocking else "crouch"
		Fighter.S.JUMP:
			var dir := vel.x * float(facing)
			if dir > 30.0:
				return "jump_fwd" if sprite_frames.has_animation("jump_fwd") else "jump"
			elif dir < -30.0:
				return "jump_back" if sprite_frames.has_animation("jump_back") else ("jump_fwd" if sprite_frames.has_animation("jump_fwd") else "jump")
			return "jump"
		Fighter.S.HITSTUN: return "hitstun"
		Fighter.S.FINISH_STUN: return "hitstun"
		Fighter.S.BLOCKSTUN: return "blockstun"
		Fighter.S.KO: return "ko"
		Fighter.S.WIN: return "win"
		Fighter.S.ATTACK:
			if atk != null:
				return MOVE_TO_ANIM.get(atk.key, atk.key)
			return "idle"
		_:
			return "block" if blocking else "idle"
