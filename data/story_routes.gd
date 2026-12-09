class_name StoryRoutes
extends RefCounted
## Registro central OOP de rutas de historia por personaje.
## Cada personaje apunta a su propia clase StoryRoute* para mantener archivos pequeños y escalables.

static var _cache: Dictionary = {}


static func get_all_routes() -> Dictionary:
	if _cache.is_empty():
		_cache = {
			"c1": StoryRouteAbner.build(),
			"c1_p2": StoryRouteAbner2.build(),
			"c2": StoryRouteJuls.build(),
			"c3": StoryRouteDavid.build(),
			"c5": StoryRouteNegro.build(),
			"c8": StoryRouteCarito.build(),
		}
	return _cache


static func get_acts_for_character(char_id: String) -> Array[Dictionary]:
	if char_id != "c1":
		return []
	return [
		{
			"route_id": "c1",
			"act_label": "PARTE 1 · ACTO INICIAL",
			"title": "Trasnocho, Espresso y Parche",
			"subtitle": "Mapa 1 · 12 capítulos (c1–c12) hasta el Consejo del Parche",
			"unlocked": true,
			"accent": Color("ffd166"),
		},
		{
			"route_id": "c1_p2",
			"act_label": "PARTE 2 · NUEVO MAPA",
			"title": "Nuevo Semestre: Kernel Panic",
			"subtitle": "Mapa 2 · 7 capítulos activos (+1 por llegar · c13–c20)",
			"unlocked": true,
			"accent": Color("00e5ff"),
		},
		{
			"route_id": "c1_p3",
			"act_label": "PARTE 3 · PRÓXIMAMENTE",
			"title": "Gran Final de la Trilogía",
			"subtitle": "Mapa 3 · Últimos 8 luchadores (c21–c28)",
			"unlocked": false,
			"accent": Color("ff4d6d"),
		},
	]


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
