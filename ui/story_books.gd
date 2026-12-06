extends Control
## Biblioteca y lector animado ("Crónicas del Parche"): apertura de tapa y paso de página 2D con shader de doblez.
## Los nodos visuales viven en res://scenes/story_books.tscn.

const GF := preload("res://ui/gamepad_focus.gd")
const RosterShared := preload("res://ui/ui_roster_shared.gd")
const PAGE_TURN_SHADER := preload("res://shaders/page_turn.gdshader")
const LOCK_TEX := preload("res://assets/ui/icono_candado.png")
const GLOW_TEX := preload("res://assets/ui/particula_glow.png")
const BOOK_COVER_TEX := preload("res://assets/ui/story_book_cover.png")

const GOLD := Color("ffd166")
const CYAN := Color("55f2ff")
const EMERALD := Color("80ed99")
const LOCKED_RED := Color("ff4d6d")
const COLS := 6

@onready var _fx_canvas: Control = $FxCanvas
@onready var _btn_volver: TextureButton = $TopBar/BtnVolver
@onready var _hint_label: Label = $TopBar/HintLabel
@onready var _books_grid: GridContainer = $ShelfView/BooksGrid

@onready var _hook_portrait: TextureRect = $ShelfView/HookPanel/HookPortrait
@onready var _hook_tag: Label = $ShelfView/HookPanel/HookTag
@onready var _hook_title: Label = $ShelfView/HookPanel/HookTitle
@onready var _hook_text: Label = $ShelfView/HookPanel/HookText
@onready var _btn_open: Button = $ShelfView/HookPanel/BtnOpenBook

@onready var _book_stage: Control = $BookStage
@onready var _dim_bg: ColorRect = $BookStage/DimBg
@onready var _open_book: Control = $BookStage/OpenBook
@onready var _page_left: Panel = $BookStage/OpenBook/PageLeft
@onready var _page_right: Panel = $BookStage/OpenBook/PageRight
@onready var _chapter_tag: Label = $BookStage/OpenBook/PageLeft/ChapterTag
@onready var _sky_tex: TextureRect = $BookStage/OpenBook/PageLeft/IllusFrame/SkyTex
@onready var _mid_tex: TextureRect = $BookStage/OpenBook/PageLeft/IllusFrame/MidTex
@onready var _portrait_badge: TextureRect = $BookStage/OpenBook/PageLeft/IllusFrame/PortraitBadge
@onready var _heading_lbl: Label = $BookStage/OpenBook/PageLeft/HeadingLabel
@onready var _caption_lbl: Label = $BookStage/OpenBook/PageLeft/CaptionLabel
@onready var _left_num: Label = $BookStage/OpenBook/PageLeft/LeftPageNum
@onready var _btn_prev: Button = $BookStage/OpenBook/PageLeft/BtnPrevCorner

@onready var _book_header: Label = $BookStage/OpenBook/PageRight/BookHeader
@onready var _body_lbl: Label = $BookStage/OpenBook/PageRight/BodyLabel
@onready var _right_num: Label = $BookStage/OpenBook/PageRight/RightPageNum
@onready var _btn_next: Button = $BookStage/OpenBook/PageRight/BtnNextCorner

@onready var _cast_shadow: ColorRect = $BookStage/OpenBook/CastShadow
@onready var _flip_leaf: TextureRect = $BookStage/OpenBook/FlipLeaf
@onready var _cover_rig: Panel = $BookStage/CoverRig
@onready var _cover_portrait: TextureRect = $BookStage/CoverRig/CoverPortrait
@onready var _cover_title: Label = $BookStage/CoverRig/CoverTitle
@onready var _cover_sub: Label = $BookStage/CoverRig/CoverSub
@onready var _btn_close_book: Button = $BookStage/BtnCloseBook

var _chars: Array = []
var _cursor_idx: int = 0
var _cards: Array[Button] = []
var _card_styles: Array[Dictionary] = []
var _book_open: bool = false
var _animating: bool = false
var _spread_idx: int = 0
var _current_book: StoryBookData = null
var _current_char: CharacterData = null

var _fx_time: float = 0.0
var _sparkles: Array[Dictionary] = []
var _sparkle_cd: float = 0.0
var _flip_mat: ShaderMaterial
var _snap_vp_a: SubViewport
var _snap_vp_b: SubViewport


func _ready() -> void:
	Sfx.play_bgm("bgm_menu")
	_chars = Roster.get_story_roster()
	_btn_volver.focus_mode = Control.FOCUS_NONE
	_btn_volver.pressed.connect(_on_back_pressed)
	ArcadeButtonStyle.apply(_btn_open, "gold")
	ArcadeButtonStyle.apply(_btn_close_book, "red", -1, true)
	ArcadeButtonStyle.apply(_btn_prev, "blue", -1, true)
	ArcadeButtonStyle.apply(_btn_next, "blue", -1, true)
	_btn_open.pressed.connect(_try_open_selected_book)
	_btn_close_book.pressed.connect(_close_book)
	_btn_prev.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_turn_page(-1))
	_btn_next.pressed.connect(func() -> void:
		Sfx.play("ui_click")
		_turn_page(1))
	_fx_canvas.draw.connect(_on_fx_draw)

	_flip_mat = ShaderMaterial.new()
	_flip_mat.shader = PAGE_TURN_SHADER
	_flip_leaf.material = _flip_mat

	_snap_vp_a = _make_snapshot_viewport()
	_snap_vp_b = _make_snapshot_viewport()

	for i in _chars.size():
		var ch: CharacterData = _chars[i]
		if StoryBooks.is_unlocked(ch.id, GameState):
			_cursor_idx = i
			break

	_build_shelf()
	_refresh_shelf_selection(false)


func _make_snapshot_viewport() -> SubViewport:
	var vp := SubViewport.new()
	vp.size = Vector2i(450, 532)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vp)
	return vp


func _process(delta: float) -> void:
	_fx_time += delta
	if not _book_open and _cursor_idx >= 0 and _cursor_idx < _cards.size():
		_sparkle_cd -= delta
		if _sparkle_cd <= 0.0:
			_sparkle_cd = 0.075
			_spawn_card_sparkle(_cards[_cursor_idx])
	GF.step_sparkles(_sparkles, delta)
	if not _book_open:
		_fx_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _animating or SceneTransition._busy:
		get_viewport().set_input_as_handled()
		return

	if _book_open:
		if event.is_action_pressed("ui_cancel"):
			_close_book()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("ui_left"):
			_turn_page(-1)
			get_viewport().set_input_as_handled()
			return
		elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept"):
			_turn_page(1)
			get_viewport().set_input_as_handled()
			return
		elif event is InputEventJoypadButton and event.pressed:
			if event.button_index == JOY_BUTTON_LEFT_SHOULDER:
				_turn_page(-1)
				get_viewport().set_input_as_handled()
			elif event.button_index == JOY_BUTTON_RIGHT_SHOULDER:
				_turn_page(1)
				get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_cancel"):
		_go_back_to_menu()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_left"):
		_move_cursor(-1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_move_cursor(1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_move_cursor(0, -1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_move_cursor(0, 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		_try_open_selected_book()
		get_viewport().set_input_as_handled()


func _on_back_pressed() -> void:
	if _book_open:
		_close_book()
	else:
		_go_back_to_menu()


func _go_back_to_menu() -> void:
	if SceneTransition._busy:
		return
	Sfx.play("ui_click")
	SceneTransition.change_scene("res://scenes/main_menu.tscn")


func _move_cursor(dx: int, dy: int) -> void:
	if _chars.is_empty():
		return
	var total := _chars.size()
	var col := _cursor_idx % COLS
	var row := _cursor_idx / COLS
	var rows := ceili(float(total) / float(COLS))
	if dx != 0:
		col = posmod(col + dx, COLS)
	if dy != 0:
		row = posmod(row + dy, rows)
	var next_idx := clampi(row * COLS + col, 0, total - 1)
	if next_idx != _cursor_idx:
		_cursor_idx = next_idx
		Sfx.play("ui_hover", -4.0)
		_refresh_shelf_selection(true)


func select_book_by_id(char_id: String) -> bool:
	for i in _chars.size():
		var c: CharacterData = _chars[i]
		if c.id == char_id:
			_cursor_idx = i
			_refresh_shelf_selection(false)
			return true
	return false


func _build_shelf() -> void:
	for ch in _books_grid.get_children():
		ch.queue_free()
	_cards.clear()
	_card_styles.clear()

	for i in _chars.size():
		var c: CharacterData = _chars[i]
		var unlocked := StoryBooks.is_unlocked(c.id, GameState)
		var book := StoryBooks.get_book(c.id)

		var card := Button.new()
		card.custom_minimum_size = Vector2(162, 206)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.focus_mode = Control.FOCUS_NONE
		card.flat = true
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.pivot_offset = Vector2(81, 186)
		card.text = ""

		var empty_sb := StyleBoxEmpty.new()
		card.add_theme_stylebox_override("normal", empty_sb)
		card.add_theme_stylebox_override("hover", empty_sb)
		card.add_theme_stylebox_override("pressed", empty_sb)
		card.add_theme_stylebox_override("focus", empty_sb)

		var book_tint := Color.WHITE.lerp(c.accent, 0.16) if unlocked else Color(0.46, 0.48, 0.56, 0.94)
		var norm_mod := book_tint
		var focus_mod := Color(1.16, 1.12, 0.96, 1.0) if unlocked else Color(0.78, 0.66, 0.72, 1.0)
		_card_styles.append({"normal": norm_mod, "focus": focus_mod})

		var cover_tex := TextureRect.new()
		cover_tex.name = "CoverTex"
		cover_tex.position = Vector2(2, 0)
		cover_tex.size = Vector2(158, 206)
		cover_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cover_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cover_tex.texture = BOOK_COVER_TEX
		cover_tex.modulate = norm_mod
		cover_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cover_tex)

		var spine_col := book.spine_color if (unlocked and book != null) else Color(0.20, 0.22, 0.30, 0.65)
		var spine := ColorRect.new()
		spine.position = Vector2(12, 22)
		spine.size = Vector2(10, 152)
		spine.color = Color(spine_col.r, spine_col.g, spine_col.b, 0.36)
		spine.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(spine)

		var port := TextureRect.new()
		port.position = Vector2(46, 28)
		port.size = Vector2(84, 78)
		port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		port.texture = SpriteRig.get_portrait_texture(c.sprite_dir)
		port.modulate = Color.WHITE if unlocked else Color(0.32, 0.34, 0.42, 0.90)
		port.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(port)

		if not unlocked:
			var lock_icon := TextureRect.new()
			lock_icon.position = Vector2(110, 88)
			lock_icon.size = Vector2(18, 18)
			lock_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			lock_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			lock_icon.texture = LOCK_TEX
			lock_icon.modulate = Color(1.0, 0.85, 0.90, 0.94)
			lock_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(lock_icon)

		var title_lbl := Label.new()
		title_lbl.position = Vector2(40, 108)
		title_lbl.size = Vector2(96, 36)
		title_lbl.text = (book.title.to_upper() if (unlocked and book != null) else c.display_name.to_upper())
		title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_lbl.add_theme_font_size_override("font_size", 9)
		title_lbl.add_theme_color_override("font_color", Color("261409") if unlocked else Color(0.88, 0.90, 0.96, 0.94))
		title_lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.72) if unlocked else Color(0.05, 0.06, 0.12, 0.92))
		title_lbl.add_theme_constant_override("outline_size", 2 if unlocked else 3)
		card.add_child(title_lbl)

		var tag_lbl := Label.new()
		tag_lbl.position = Vector2(40, 145)
		tag_lbl.size = Vector2(96, 16)
		tag_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag_lbl.add_theme_font_size_override("font_size", 8)
		tag_lbl.text = "★ ABIERTO" if unlocked else ("BLOQUEADO" if book != null else "PRÓXIMO")
		tag_lbl.add_theme_color_override("font_color", Color("0c6b3b") if unlocked else Color("ffb4c2"))
		if not unlocked:
			tag_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.05, 0.10, 0.90))
			tag_lbl.add_theme_constant_override("outline_size", 2)
		card.add_child(tag_lbl)

		var idx_copy := i
		card.mouse_entered.connect(func() -> void:
			if not _book_open and not _animating and _cursor_idx != idx_copy:
				_cursor_idx = idx_copy
				Sfx.play("ui_hover", -4.0)
				_refresh_shelf_selection(true))
		card.pressed.connect(func() -> void:
			if not _book_open and not _animating:
				_cursor_idx = idx_copy
				_refresh_shelf_selection(false)
				_try_open_selected_book())

		_books_grid.add_child(card)
		_cards.append(card)


func _refresh_shelf_selection(play_pop: bool) -> void:
	for i in _cards.size():
		var card := _cards[i]
		var styles: Dictionary = _card_styles[i]
		var is_sel := (i == _cursor_idx)
		var cover := card.get_node_or_null("CoverTex") as TextureRect
		if cover != null:
			cover.modulate = styles["focus"] if is_sel else styles["normal"]
		card.z_index = 4 if is_sel else 0
		var target_scale := Vector2(1.08, 1.08) if is_sel else Vector2.ONE
		if DisplayServer.get_name() == "headless" or not play_pop:
			card.scale = target_scale
		else:
			var tw := card.create_tween()
			tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(card, "scale", target_scale, 0.14)
		if is_sel and not _book_open:
			for k in 5:
				_spawn_card_sparkle(card)

	if _cursor_idx < 0 or _cursor_idx >= _chars.size():
		return
	var c: CharacterData = _chars[_cursor_idx]
	var unlocked := StoryBooks.is_unlocked(c.id, GameState)
	var book := StoryBooks.get_book(c.id)
	_hook_portrait.texture = SpriteRig.get_portrait_texture(c.sprite_dir)
	_hook_portrait.modulate = Color.WHITE if unlocked else Color(0.32, 0.34, 0.42, 0.90)

	if unlocked and book != null:
		_hook_tag.text = "★ CUENTO DESBLOQUEADO · %s · %d PÁGINAS" % [c.display_name.to_upper(), book.get_spread_count()]
		_hook_tag.add_theme_color_override("font_color", EMERALD)
		_hook_title.text = book.title
		_hook_title.add_theme_color_override("font_color", GOLD)
		_hook_text.text = book.hook
		_btn_open.disabled = false
		_btn_open.text = "▶ ABRIR CUENTO"
	else:
		_hook_tag.text = "LIBRO SELLADO · %s" % c.display_name.to_upper()
		_hook_tag.add_theme_color_override("font_color", LOCKED_RED)
		_hook_title.text = "Crónica por descubrir"
		_hook_title.add_theme_color_override("font_color", Color(0.72, 0.76, 0.84, 1.0))
		_hook_text.text = "Completa los capítulos de la historia de %s en cualquier dificultad para abrir su cuento." % c.display_name
		_btn_open.disabled = true
		_btn_open.text = "BLOQUEADO"


func _spawn_card_sparkle(card: Control) -> void:
	var c: CharacterData = _chars[_cursor_idx]
	var unlocked := StoryBooks.is_unlocked(c.id, GameState)
	var palette := [GOLD, CYAN, Color.WHITE] if unlocked else [LOCKED_RED, Color(1.0, 0.8, 0.85, 1.0)]
	RosterShared.spawn_card_sparkle(_sparkles, _fx_canvas, card, palette, 26, 0.75)


func _try_open_selected_book() -> void:
	if _cursor_idx < 0 or _cursor_idx >= _chars.size() or _animating:
		return
	var c: CharacterData = _chars[_cursor_idx]
	if not StoryBooks.is_unlocked(c.id, GameState):
		Sfx.play("ui_hover", -8.0)
		return
	var book := StoryBooks.get_book(c.id)
	if book == null or book.get_spread_count() <= 0:
		return
	_open_book_with_animation(c, book)


func _open_book_with_animation(c: CharacterData, book: StoryBookData) -> void:
	_current_char = c
	_current_book = book
	_spread_idx = 0
	_book_open = true
	_hint_label.text = "← / → o LB / RB: Pasar página · A: Siguiente · B / Esc: Cerrar libro"
	Sfx.play("ui_click")

	_apply_spread_to_pages(_spread_idx)
	_book_stage.visible = true
	_flip_leaf.visible = false
	_cast_shadow.visible = false

	_cover_portrait.texture = SpriteRig.get_portrait_texture(c.sprite_dir)
	_cover_title.text = book.title.to_upper()
	_cover_sub.text = book.subtitle

	if DisplayServer.get_name() == "headless":
		_open_book.visible = true
		_open_book.scale = Vector2.ONE
		_cover_rig.visible = false
		_animating = false
		return

	_animating = true
	_open_book.visible = false
	_cover_rig.visible = true
	_cover_rig.position = Vector2(415.0, 98.0)
	_cover_rig.pivot_offset = Vector2(0.0, 266.0)
	_cover_rig.scale = Vector2(0.86, 0.86)
	_dim_bg.modulate.a = 0.0

	var left_snap := await _snapshot_page(_snap_vp_a, _page_left)

	var intro_tw := create_tween().set_parallel(true)
	intro_tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	intro_tw.tween_property(_dim_bg, "modulate:a", 1.0, 0.22)
	intro_tw.tween_property(_cover_rig, "scale", Vector2.ONE, 0.24)
	intro_tw.tween_property(_cover_rig, "position:x", 640.0, 0.26)
	await intro_tw.finished

	# Muestra la página derecha debajo mientras la portada gira hacia el lomo
	_open_book.visible = true
	_page_left.visible = false

	var fold_close_tw := create_tween()
	fold_close_tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fold_close_tw.tween_property(_cover_rig, "scale:x", 0.02, 0.20)
	await fold_close_tw.finished

	_cover_rig.visible = false
	_configure_flip_leaf(left_snap, Vector2(20.0, 14.0), Vector2(450.0, 266.0), -1.0, 0.5)
	_flip_leaf.scale.x = 0.02
	_flip_leaf.visible = true

	var unfold_tw := create_tween()
	unfold_tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	unfold_tw.tween_method(func(t: float) -> void:
		_flip_leaf.scale.x = lerpf(0.02, 1.0, t)
		_flip_mat.set_shader_parameter("turn_t", 0.5 + 0.5 * t)
	, 0.0, 1.0, 0.24)
	await unfold_tw.finished

	_flip_leaf.visible = false
	_page_left.visible = true
	_animating = false


func _close_book() -> void:
	if not _book_open or _animating:
		return
	Sfx.play("ui_click")

	if DisplayServer.get_name() == "headless":
		_book_stage.visible = false
		_book_open = false
		_hint_label.text = "D-Pad: Elegir libro · A: Abrir · ←/→: Páginas · B: Volver"
		return

	_animating = true
	var left_snap := await _snapshot_page(_snap_vp_a, _page_left)
	_page_left.visible = false
	_configure_flip_leaf(left_snap, Vector2(20.0, 14.0), Vector2(450.0, 266.0), -1.0, 1.0)
	_flip_leaf.scale.x = 1.0
	_flip_leaf.visible = true

	var fold_left_tw := create_tween()
	fold_left_tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fold_left_tw.tween_method(func(t: float) -> void:
		_flip_leaf.scale.x = lerpf(1.0, 0.02, t)
		_flip_mat.set_shader_parameter("turn_t", 1.0 - 0.5 * t)
	, 0.0, 1.0, 0.20)
	await fold_left_tw.finished

	_flip_leaf.visible = false
	_open_book.visible = false
	_cover_rig.visible = true
	_cover_rig.position = Vector2(640.0, 98.0)
	_cover_rig.scale = Vector2(0.02, 1.0)

	var close_cover_tw := create_tween().set_parallel(true)
	close_cover_tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	close_cover_tw.tween_property(_cover_rig, "scale:x", 1.0, 0.22)
	close_cover_tw.tween_property(_cover_rig, "position:x", 415.0, 0.22)
	await close_cover_tw.finished

	var out_tw := create_tween().set_parallel(true)
	out_tw.tween_property(_cover_rig, "scale", Vector2(0.84, 0.84), 0.16)
	out_tw.tween_property(_dim_bg, "modulate:a", 0.0, 0.16)
	await out_tw.finished

	_cover_rig.visible = false
	_page_left.visible = true
	_book_stage.visible = false
	_book_open = false
	_animating = false
	_hint_label.text = "D-Pad: Elegir libro · A: Abrir · ←/→: Páginas · B: Volver"


func _turn_page(dir: int) -> void:
	if not _book_open or _animating or _current_book == null:
		return
	var next_idx := _spread_idx + dir
	if next_idx < 0 or next_idx >= _current_book.get_spread_count():
		return

	Sfx.play("ui_hover", -2.0)
	if DisplayServer.get_name() == "headless":
		_spread_idx = next_idx
		_apply_spread_to_pages(_spread_idx)
		return

	_animating = true
	var front_snap: ImageTexture
	var back_snap: ImageTexture
	if dir > 0:
		front_snap = await _snapshot_page(_snap_vp_a, _page_right)
		_apply_spread_to_pages(next_idx)
		back_snap = await _snapshot_page(_snap_vp_b, _page_left)
		# Restaura temporalmente la página izquierda anterior mientras pasa la hoja
		_apply_spread_to_pages(_spread_idx)
		_apply_right_only(next_idx)
		_configure_flip_leaf(front_snap, Vector2(470.0, 14.0), Vector2(0.0, 266.0), 1.0, 0.0)
		_cast_shadow.position = Vector2(472.0, 14.0)
	else:
		front_snap = await _snapshot_page(_snap_vp_a, _page_left)
		_apply_spread_to_pages(next_idx)
		back_snap = await _snapshot_page(_snap_vp_b, _page_right)
		_apply_spread_to_pages(_spread_idx)
		_apply_left_only(next_idx)
		_configure_flip_leaf(front_snap, Vector2(20.0, 14.0), Vector2(450.0, 266.0), -1.0, 0.0)
		_cast_shadow.position = Vector2(18.0, 14.0)

	_flip_leaf.visible = true
	_cast_shadow.visible = true

	var tw1 := create_tween()
	tw1.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw1.tween_method(func(p: float) -> void:
		_flip_leaf.scale.x = lerpf(1.0, 0.02, p)
		_flip_mat.set_shader_parameter("turn_t", 0.5 * p)
		_cast_shadow.color.a = 0.28 * (1.0 - p)
	, 0.0, 1.0, 0.21)
	await tw1.finished

	if dir > 0:
		_configure_flip_leaf(back_snap, Vector2(20.0, 14.0), Vector2(450.0, 266.0), -1.0, 0.5)
		_cast_shadow.position = Vector2(18.0, 14.0)
	else:
		_configure_flip_leaf(back_snap, Vector2(470.0, 14.0), Vector2(0.0, 266.0), 1.0, 0.5)
		_cast_shadow.position = Vector2(472.0, 14.0)

	var tw2 := create_tween()
	tw2.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw2.tween_method(func(p: float) -> void:
		_flip_leaf.scale.x = lerpf(0.02, 1.0, p)
		_flip_mat.set_shader_parameter("turn_t", 0.5 + 0.5 * p)
		_cast_shadow.color.a = 0.24 * (1.0 - p)
	, 0.0, 1.0, 0.22)
	await tw2.finished

	_spread_idx = next_idx
	_apply_spread_to_pages(_spread_idx)
	_flip_leaf.visible = false
	_cast_shadow.visible = false
	_animating = false


func preview_turn_pose(turn_t: float) -> void:
	## Helper para inspeccionar visualmente el doblez 2D a mitad del paso de página.
	if not _book_open or _current_book == null:
		return
	var snap := await _snapshot_page(_snap_vp_a, _page_right)
	var clamped_t := clampf(turn_t, 0.05, 0.48)
	_configure_flip_leaf(snap, Vector2(470.0, 14.0), Vector2(0.0, 266.0), 1.0, clamped_t)
	_flip_leaf.scale.x = cos(clamped_t * PI)
	_flip_leaf.visible = true
	_cast_shadow.position = Vector2(472.0, 14.0)
	_cast_shadow.color.a = 0.24
	_cast_shadow.visible = true


func _configure_flip_leaf(tex: Texture2D, pos: Vector2, piv: Vector2, fold_side: float, turn_t: float) -> void:
	_flip_leaf.texture = tex
	_flip_leaf.position = pos
	_flip_leaf.size = Vector2(450.0, 532.0)
	_flip_leaf.pivot_offset = piv
	_flip_mat.set_shader_parameter("fold_side", fold_side)
	_flip_mat.set_shader_parameter("turn_t", turn_t)


func _snapshot_page(vp: SubViewport, source_panel: Control) -> ImageTexture:
	for child in vp.get_children():
		child.queue_free()
	var clone := source_panel.duplicate() as Control
	clone.position = Vector2.ZERO
	clone.visible = true
	vp.add_child(clone)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	for child in vp.get_children():
		child.queue_free()
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)


func _apply_spread_to_pages(idx: int) -> void:
	_apply_left_only(idx)
	_apply_right_only(idx)


func _apply_left_only(idx: int) -> void:
	if _current_book == null:
		return
	var sp := _current_book.get_spread(idx)
	if sp.is_empty():
		return
	_chapter_tag.text = str(sp.get("chapter_tag", ""))
	_heading_lbl.text = str(sp.get("heading", ""))
	_caption_lbl.text = str(sp.get("caption", ""))
	_left_num.text = "Lámina %d" % (idx + 1)

	var sdir := str(sp.get("stage_dir", ""))
	if not sdir.is_empty():
		var sky_path := sdir + "/sky.jpg" if ResourceLoader.exists(sdir + "/sky.jpg") else (sdir + "/sky.png" if ResourceLoader.exists(sdir + "/sky.png") else "")
		_sky_tex.texture = load(sky_path) as Texture2D if not sky_path.is_empty() else null
		_mid_tex.texture = load(sdir + "/mid.png") as Texture2D if ResourceLoader.exists(sdir + "/mid.png") else null
	else:
		_sky_tex.texture = null
		_mid_tex.texture = null

	var rid := str(sp.get("rival_id", ""))
	var rc := Roster.by_id(rid) if not rid.is_empty() else null
	_portrait_badge.texture = SpriteRig.get_portrait_texture(rc.sprite_dir) if rc != null else null
	_btn_prev.visible = idx > 0


func _apply_right_only(idx: int) -> void:
	if _current_book == null:
		return
	var sp := _current_book.get_spread(idx)
	if sp.is_empty():
		return
	var total := _current_book.get_spread_count()
	var cname := _current_char.display_name.to_upper() if _current_char != null else ""
	_book_header.text = "%s · %s" % [_current_book.title.to_upper(), cname]
	_body_lbl.text = str(sp.get("body", ""))
	_right_num.text = "Página %d de %d" % [idx + 1, total]
	_btn_next.visible = idx < total - 1


func _on_fx_draw() -> void:
	if not _book_open:
		GF.draw_sparkles(_fx_canvas, _sparkles)
