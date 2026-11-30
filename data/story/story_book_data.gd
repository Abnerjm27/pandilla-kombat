class_name StoryBookData
extends RefCounted
## Modelo OOP de un libro de cuento desbloqueable por personaje.

var id: String = ""
var title: String = ""
var subtitle: String = ""
var hook: String = ""
var cover_color: Color = Color("1f2a44")
var spine_color: Color = Color("131a2c")
var accent_color: Color = Color("ffd166")
## Cada elemento: {chapter_tag, heading, body, stage_dir, rival_id, caption}
var pages: Array[Dictionary] = []


func get_spread_count() -> int:
	return pages.size()


func get_spread(idx: int) -> Dictionary:
	if idx >= 0 and idx < pages.size():
		return pages[idx]
	return {}
