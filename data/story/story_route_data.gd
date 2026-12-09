class_name StoryRouteData
extends RefCounted
## Modelo OOP de la campaña completa de un personaje (puede tener 12, 8, 6 o N capítulos).

var id: String = ""
var protagonist_id: String = ""
var act_label: String = ""
var title: String = "Historia en desarrollo"
var subtitle: String = "Esta ruta se añadirá próximamente con sus propios capítulos y videos."
var ending_title: String = ""
var ending_text: String = ""
var ending_video_path: String = ""
var map_texture_path: String = "res://assets/ui/story_map_bg.png"
var map_canvas_size: Vector2 = Vector2(2200.0, 900.0)
var map_node_positions: Array[Vector2] = []
var chapters: Array[StoryChapterData] = []


func get_protagonist_id() -> String:
	return protagonist_id if not protagonist_id.is_empty() else id


func has_chapters() -> bool:
	return not chapters.is_empty()


func get_chapter_count() -> int:
	return chapters.size()


func get_chapter(idx: int) -> StoryChapterData:
	if idx >= 0 and idx < chapters.size():
		return chapters[idx]
	return null
