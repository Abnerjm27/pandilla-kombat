class_name StoryRouteData
extends RefCounted
## Modelo OOP de la campaña completa de un personaje (puede tener 12, 8, 6 o N capítulos).

var id: String = ""
var title: String = "Historia en desarrollo"
var subtitle: String = "Esta ruta se añadirá próximamente con sus propios capítulos y videos."
var ending_title: String = ""
var ending_text: String = ""
var ending_video_path: String = ""
var chapters: Array[StoryChapterData] = []


func has_chapters() -> bool:
	return not chapters.is_empty()


func get_chapter_count() -> int:
	return chapters.size()


func get_chapter(idx: int) -> StoryChapterData:
	if idx >= 0 and idx < chapters.size():
		return chapters[idx]
	return null
