class_name StoryRoutes
extends RefCounted
## Registro central OOP de rutas de historia por personaje.
## Cada personaje apunta a su propia clase StoryRoute* para mantener archivos pequeños y escalables.

static var _cache: Dictionary = {}


static func get_all_routes() -> Dictionary:
	if _cache.is_empty():
		_cache = {
			"c1": StoryRouteAbner.build(),
			"c2": StoryRouteJuls.build(),
			"c3": StoryRouteDavid.build(),
			"c5": StoryRouteNegro.build(),
			"c8": StoryRouteCarito.build(),
		}
	return _cache


static func has_route(char_id: String) -> bool:
	var route := get_route(char_id)
	return route != null and route.has_chapters()


static func get_route(char_id: String) -> StoryRouteData:
	var routes := get_all_routes()
	if routes.has(char_id):
		return routes[char_id]
	var empty_route := StoryRouteData.new()
	empty_route.id = char_id
	return empty_route


static func get_chapter_count(char_id: String) -> int:
	return get_route(char_id).get_chapter_count()


static func get_chapter(char_id: String, idx: int) -> StoryChapterData:
	return get_route(char_id).get_chapter(idx)
