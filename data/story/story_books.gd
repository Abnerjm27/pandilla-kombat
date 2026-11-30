class_name StoryBooks
extends RefCounted
## Registro central OOP de cuentos ilustrados desbloqueables ("Crónicas del Parche").

## Desbloqueo temporal para previsualizar el libro y su animación desde el menú.
## Cuando quieras activarlo solo al completar la historia, deja este arreglo vacío: []
const PREVIEW_UNLOCK_IDS: Array[String] = ["c1"]

static var _cache: Dictionary = {}


static func get_all_books() -> Dictionary:
	if _cache.is_empty():
		_cache = {
			"c1": StoryBookAbner.build(),
			"c2": StoryBookJuls.build(),
			"c3": StoryBookDavid.build(),
			"c5": StoryBookNegro.build(),
			"c8": StoryBookCarito.build(),
		}
	return _cache


static func has_book(char_id: String) -> bool:
	return get_all_books().has(char_id)


static func get_book(char_id: String) -> StoryBookData:
	var books := get_all_books()
	if books.has(char_id):
		return books[char_id]
	return null


static func is_unlocked(char_id: String, gs: Node = null) -> bool:
	if char_id in PREVIEW_UNLOCK_IDS:
		return has_book(char_id)
	if not has_book(char_id):
		return false
	var total := StoryRoutes.get_chapter_count(char_id)
	if total <= 0 or gs == null:
		return false
	for diff in [1, 2, 3, 4]:
		if int(gs.get_story_completed(char_id, diff)) >= total:
			return true
	return false
