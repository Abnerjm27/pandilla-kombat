class_name StoryRouteJuls
extends RefCounted
## Ruta de historia de Juls (c2): 5 capítulos conectados con Aldana, Negro, Abner y los profes.

const VID_DIR := "res://assets/story/videos/juls/"


static func build() -> StoryRouteData:
	var r := StoryRouteData.new()
	r.id = "c2"
	r.title = "El 16 antes del Parcial"
	r.subtitle = "5 capítulos · La apuesta con Aldana, el cruce de 21 con Abner, la calma frente al Negro, el parcial de Cristian y el dúo final contra los profes."
	r.ending_title = "¡HISTORIA COMPLETADA!"
	r.ending_text = "Apostando hasta la última carta sin perder la calma, Juls sobrevivió al parcial sin IA de Cristian y remató en pareja con Aldana frente a los dos profes."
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
		StoryChapterData.create(1, "Todo al 16", "Juls y Aldana cruzan apuesta en el campus antes de buscar al resto.", "c3", 1,
			"res://assets/stages/juls_campus", VID_DIR + "cap1.ogv",
			[_l("c2", "left", "Aldana, este 16 nunca me falla. Te apuesto que ni llegas primero donde los profes."),
			 _l("c3", "right", "¡Acepto esa apuesta, Juls! Veamos si tus cartas corren más que mi moto.")],
			[_l("c2", "left", "La casa siempre cobra, Aldana. Nos vemos allá arriba en la sustentación."),
			 _l("c3", "right", "Arranco ya mismo, nos topamos en la Mesa Final.")]),
		StoryChapterData.create(2, "Duelo de 21", "En el casino, Abner le avisa a Juls sobre el Virgen Borracho y aceptan una mano.", "c1", 2,
			"res://assets/stages/story_abner_cap6", VID_DIR + "cap2.ogv",
			[_l("c1", "right", "Juls, ya despaché al Virgen Borracho pa' la casa. ¿Sigues firme con ese 16?"),
			 _l("c2", "left", "Ni tu código descifra mi siguiente carta, Abner. ¡Échate este duelo de 21!")],
			[_l("c2", "left", "Buena mano, hermano. Yo sigo recogiendo al Negro antes del parcial."),
			 _l("c1", "right", "¡Suerte con los profes, Juls!")]),
		StoryChapterData.create(3, "Cartas contra el Estrés", "Juls llega tranquilo hablando de apuestas justo cuando Negro bota chispas.", "c5", 2,
			"res://assets/stages/negro_stress", VID_DIR + "cap3.ogv",
			[_l("c5", "right", "¡No me hables de apuestas ni de 16 ahora que estoy re estresado!"),
			 _l("c2", "left", "Relájate, Negro. Un par de manos limpias y te quito ese estrés de encima.")],
			[_l("c2", "left", "Viste que no era pa' tanto. Nos vemos arriba con Aldana."),
			 _l("c5", "right", "Voy respirando hondo... toca ir entrando al parcial.")]),
		StoryChapterData.create(4, "Parcial sin Cartas ni IA", "Cristian sorprende a Juls confiado y lo mete de cabeza en un parcial sin IA.", "c7", 3,
			"res://assets/stages/profe_domain", VID_DIR + "cap4.ogv",
			[_l("c7", "right", "Guarda esa baraja, Juls. Hoy quiero ver qué sabes sin suerte y sin IA."),
			 _l("c2", "left", "Profe Cristian, cuando toca demostrar nivel también juego sin trucos.")],
			[_l("c7", "right", "Sólido, Juls. Pero falta defender el proyecto completo en pareja."),
			 _l("c2", "left", "¡Aldana, sube que nos toca la ronda final contra ambos profes!")]),
		StoryChapterData.create(5, "Mesa Final del Semestre", "Juls y Aldana hacen dúo 2v2 contra Cristian y Fabián en la Mesa Final.", "c7", 4,
			"res://assets/stages/mesa_final", VID_DIR + "cap5.ogv",
			[_l("c3", "left", "¡Listo, Juls! Moto parqueada y listos para cerrar esta apuesta."),
			 _l("c7", "right", "Fabián y yo cerramos la noche. ¡Muestren el trabajo en equipo!")],
			[_l("c2", "left", "¡21 perfecto, Aldana! Hoy salvamos el semestre con estilo."),
			 _l("c3", "left", "¡Jaja, y el Negro ya viene riéndose allá atrás!")],
			true, "c3", "c10"),
	]
