class_name StoryRouteDavid
extends RefCounted
## Ruta de historia de Aldana / David (c3): 5 capítulos conectados con Juls, Negro, Abner y los profes.

const VID_DIR := "res://assets/story/videos/david/"


static func build() -> StoryRouteData:
	var r := StoryRouteData.new()
	r.id = "c3"
	r.title = "Piques, Apuesta y Sustentación"
	r.subtitle = "5 capítulos · La apuesta del 16 con Juls, piques por un aventón con Abner, el estrés del Negro y la sustentación en dúo contra Cristian y Fabián."
	r.ending_title = "¡HISTORIA COMPLETADA!"
	r.ending_text = "Entre piques en moto, apuestas con Juls y calmar al Negro en la cancha, Aldana llegó con el equipo completo y superó la sustentación final frente a Cristian y Fabián."
	r.ending_video_path = VID_DIR + "ending.ogv"
	r.map_texture_path = "res://assets/ui/story_map_trio.png"
	r.map_canvas_size = Vector2(1760.0, 990.0)
	r.map_node_positions = [
		Vector2(360.0, 345.0),
		Vector2(535.0, 675.0),
		Vector2(980.0, 320.0),
		Vector2(1375.0, 665.0),
		Vector2(1515.0, 255.0),
	]
	r.chapters = _build_chapters()
	return r


static func _l(speaker_id: String, side: String, text: String) -> Dictionary:
	return StoryChapterData.line(speaker_id, side, text)


static func _build_chapters() -> Array[StoryChapterData]:
	return [
		StoryChapterData.create(1, "La Apuesta del 16", "Juls apuesta que Aldana no logra reunir al grupo a tiempo antes del parcial.", "c2", 1,
			"res://assets/stages/juls_campus", VID_DIR + "cap1.ogv",
			[_l("c2", "right", "Aldana, apuesto mi 16 a que ni en moto juntas al grupo antes del parcial."),
			 _l("c3", "left", "Con este cilindraje recojo al Negro y llego sobrado, Juls. ¡Ponle fecha!")],
			[_l("c3", "left", "Primera apuesta ganada. Voy prendiendo la moto pa' buscar al Negro."),
			 _l("c2", "right", "No te confíes en la calle, que la noche está movida.")]),
		StoryChapterData.create(2, "Piques por un Aventón", "En pleno pique, Aldana se cruza con Abner buscando transporte urgente.", "c1", 1,
			"res://assets/stages/david_fury", VID_DIR + "cap2.ogv",
			[_l("c1", "right", "¡David! Voy contra el reloj pa' cruzar la ciudad, dame un aventón."),
			 _l("c3", "left", "Mucho teclado pero cero cilindraje, Abner. ¡Si me ganas este pique, te llevo!")],
			[_l("c3", "left", "¡Buen pique, hermano! Sube de una que te tiro al auditorio."),
			 _l("c1", "right", "¡De una! Y pilas que el Negro anda botando chispas en la cancha.")]),
		StoryChapterData.create(3, "Moto en la Cancha", "Aldana llega acelerando a recoger al Negro, pero el ruido lo estresa más.", "c5", 2,
			"res://assets/stages/negro_stress", VID_DIR + "cap3.ogv",
			[_l("c5", "right", "¡Apaga esa moto que ya me tienes al borde del colapso!"),
			 _l("c3", "left", "Tranquilo, Negro, toca volar pa' la sustentación. ¡Bájale dos rayitas peleando!")],
			[_l("c5", "right", "Uf... listo, ya boté la rabia. Vamos pa' ese laboratorio de una vez."),
			 _l("c3", "left", "¡Súbete atrás y agárrate duro que Fabián no espera!")]),
		StoryChapterData.create(4, "Llegada Tarde al Lab", "Fabián le cobra la demora con una prueba relámpago de desarrollo web.", "c10", 3,
			"res://assets/stages/profe_lab", VID_DIR + "cap4.ogv",
			[_l("c10", "right", "Llegas acelerado y sobre el tiempo, David. Veamos si tus bases aguantan sin excusas."),
			 _l("c3", "left", "Profe, vengo directo de cruzar medio pueblo, pero hoy respondo en caliente.")],
			[_l("c10", "right", "Pasaste la prueba rápida, David. Ahora llama a tu compañero para la Mesa Final."),
			 _l("c3", "left", "¡Negro, entra que Cristian y Fabián nos esperan arriba!")]),
		StoryChapterData.create(5, "Sustentación a Todo Pique", "Aldana y Negro hacen dúo 2v2 contra Cristian y Fabián en la Mesa Final.", "c7", 4,
			"res://assets/stages/mesa_final", VID_DIR + "cap5.ogv",
			[_l("c7", "right", "Nada de excusas ni trucos: Cristian y Fabián frente a frente en sustentación."),
			 _l("c5", "left", "¡Ya llegamos juntos, Aldana! ¡Vamos a sacar esto adelante sin miedo!")],
			[_l("c3", "left", "¡Coronamos la sustentación, Negro! ¿Y Juls? ¡Hora de cobrar ese 16!"),
			 _l("c10", "right", "Bien peleado, muchachos. Merecido descanso.")],
			true, "c5", "c10"),
	]
