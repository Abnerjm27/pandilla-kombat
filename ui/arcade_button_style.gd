class_name ArcadeButtonStyle
extends RefCounted
## Aplica la cápsula estilizada cómic-arcade (btn_pill_blue.png en 9-slice) a cualquier Button sin modificar .tscn.

const PILL_PATH := "res://assets/ui/btn_pill_blue.png"

static var _tex: Texture2D = null
static var _style_cache: Dictionary = {}

const PRESETS := {
	"blue": {
		"tint": Color(1.0, 1.0, 1.0, 1.0),
		"hover": Color(1.16, 1.18, 1.24, 1.0),
		"pressed": Color(0.84, 0.88, 0.96, 1.0),
		"disabled": Color(0.55, 0.58, 0.68, 0.65),
		"font": Color.WHITE,
	},
	"gold": {
		"tint": Color(1.18, 1.08, 0.88, 1.0),
		"hover": Color(1.28, 1.18, 0.96, 1.0),
		"pressed": Color(0.95, 0.86, 0.72, 1.0),
		"disabled": Color(0.58, 0.56, 0.60, 0.65),
		"font": Color("ffd166"),
	},
	"green": {
		"tint": Color(0.84, 1.16, 0.94, 1.0),
		"hover": Color(0.96, 1.26, 1.06, 1.0),
		"pressed": Color(0.72, 0.96, 0.82, 1.0),
		"disabled": Color(0.55, 0.60, 0.62, 0.65),
		"font": Color("86efac"),
	},
	"red": {
		"tint": Color(1.24, 0.80, 0.86, 1.0),
		"hover": Color(1.34, 0.90, 0.96, 1.0),
		"pressed": Color(0.96, 0.66, 0.72, 1.0),
		"disabled": Color(0.58, 0.54, 0.60, 0.65),
		"font": Color("fecdd3"),
	},
	"purple": {
		"tint": Color(1.08, 0.88, 1.24, 1.0),
		"hover": Color(1.20, 0.98, 1.34, 1.0),
		"pressed": Color(0.88, 0.74, 1.04, 1.0),
		"disabled": Color(0.56, 0.54, 0.64, 0.65),
		"font": Color("e9d5ff"),
	},
	"slate": {
		"tint": Color(0.76, 0.80, 0.88, 0.94),
		"hover": Color(0.96, 1.00, 1.10, 1.0),
		"pressed": Color(0.68, 0.72, 0.82, 1.0),
		"disabled": Color(0.48, 0.50, 0.58, 0.55),
		"font": Color("cbd5e1"),
	},
}


static func _get_tex() -> Texture2D:
	if _tex == null and ResourceLoader.exists(PILL_PATH):
		_tex = load(PILL_PATH) as Texture2D
	return _tex


static func _resolve_size_tier(btn: Button, compact: bool) -> String:
	var w := btn.custom_minimum_size.x if btn.custom_minimum_size.x > 0.0 else btn.size.x
	var h := btn.custom_minimum_size.y if btn.custom_minimum_size.y > 0.0 else btn.size.y
	if (w > 0.0 and w <= 56.0) or (h > 0.0 and h <= 34.0):
		return "mini"
	if compact or (w > 0.0 and w <= 180.0) or (h > 0.0 and h <= 46.0):
		return "compact"
	return "wide"


static func _get_box(variant: String, state: String, tier: String) -> StyleBoxTexture:
	var tex := _get_tex()
	if tex == null:
		return null
	var key := "%s_%s_%s" % [variant, state, tier]
	if _style_cache.has(key):
		return _style_cache[key] as StyleBoxTexture
	var preset: Dictionary = PRESETS.get(variant, PRESETS["blue"])
	var st := StyleBoxTexture.new()
	st.texture = tex
	st.modulate_color = preset.get(state, preset["tint"])
	match tier:
		"mini":
			st.texture_margin_left = 10.0
			st.texture_margin_right = 10.0
			st.texture_margin_top = 8.0
			st.texture_margin_bottom = 8.0
			st.content_margin_left = 4.0
			st.content_margin_right = 4.0
			st.content_margin_top = 2.0
			st.content_margin_bottom = 2.0
		"compact":
			st.texture_margin_left = 18.0
			st.texture_margin_right = 18.0
			st.texture_margin_top = 10.0
			st.texture_margin_bottom = 10.0
			st.content_margin_left = 10.0
			st.content_margin_right = 10.0
			st.content_margin_top = 4.0
			st.content_margin_bottom = 4.0
		_:
			st.texture_margin_left = 36.0
			st.texture_margin_right = 36.0
			st.texture_margin_top = 14.0
			st.texture_margin_bottom = 14.0
			st.content_margin_left = 14.0
			st.content_margin_right = 14.0
			st.content_margin_top = 5.0
			st.content_margin_bottom = 5.0
	_style_cache[key] = st
	return st


static func apply(btn: Button, variant: String = "blue", font_size: int = -1, compact: bool = false) -> void:
	if btn == null:
		return
	btn.flat = false
	var tier := _resolve_size_tier(btn, compact)
	var preset: Dictionary = PRESETS.get(variant, PRESETS["blue"])
	var norm := _get_box(variant, "tint", tier)
	if norm != null:
		var hov := _get_box(variant, "hover", tier)
		var prs := _get_box(variant, "pressed", tier)
		var dis := _get_box(variant, "disabled", tier)
		btn.add_theme_stylebox_override("normal", norm)
		btn.add_theme_stylebox_override("hover", hov)
		btn.add_theme_stylebox_override("focus", hov)
		btn.add_theme_stylebox_override("pressed", prs)
		btn.add_theme_stylebox_override("disabled", dis)
	var fcol: Color = preset.get("font", Color.WHITE)
	btn.add_theme_color_override("font_color", fcol)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_focus_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", fcol)
	btn.add_theme_color_override("font_disabled_color", Color(0.62, 0.65, 0.72, 0.75))
	btn.add_theme_color_override("font_outline_color", Color("0b0614"))
	btn.add_theme_constant_override("outline_size", 4)
	if font_size > 0:
		btn.add_theme_font_size_override("font_size", font_size)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func clear_cache() -> void:
	_style_cache.clear()
	_tex = null
