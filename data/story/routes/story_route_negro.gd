class_name StoryRouteNegro
extends RefCounted
## Ruta de historia de Negro (c5): 5 capítulos conectados con Abner, Aldana, Juls y los profes.

const VID_DIR := "res://assets/story/videos/negro/"


static func build() -> StoryRouteData:
	var r := StoryRouteData.new()
	r.id = "c5"
	r.title = "Estrés al Límite"
	r.subtitle = "5 capítulos · Desahogo en la cancha con Abner, los piques de Aldana, la calma burlona de Juls, el parcial zen de Fabián y el cierre 2v2 sin estrés."
	r.ending_title = "¡HISTORIA COMPLETADA!"
	r.ending_text = "Después de botar toda la rabia en la cancha, aguantar a Aldana y a Juls y superar a los profes en equipo, el Negro por fin soltó el estrés y terminó riéndose con sus amigos."
	r.ending_video_path = VID_DIR + "ending.ogv"
	r.map_texture_path = "res://assets/ui/story_map_trio.png"
	r.map_canvas_size = Vector2(1760.0, 990.0)
	r.map_node_positions = [
		Vector2(980.0, 320.0),
		Vector2(535.0, 675.0),
		Vector2(360.0, 345.0),
		Vector2(1375.0, 665.0),
		Vector2(1515.0, 255.0),
	]
	r.chapters = _build_chapters()
	return r


static func _l(speaker_id: String, side: String, text: String) -> Dictionary:
	return StoryChapterData.line(speaker_id, side, text)


static func _build_chapters() -> Array[StoryChapterData]:
	return [
		StoryChapterData.create(1, "Cancha contra el Enojo", "Negro descarga su rabia jugando fútbol cuando llega Abner a hablarle.", "c1", 1,
			"res://assets/stages/negro_stress", VID_DIR + "cap1.ogv",
			[_l("c5", "left", "¡Qué miércoles todo hoy! ¡Al menos en la cancha me desahogo solo!"),
			 _l("c1", "right", "Negro, cálmate un segundo, ¿todo bien? Échate un partido y sueltas eso.")],
			[_l("c1", "right", "Hermano, deja de ser tan enojón que te hace daño."),
			 _l("c5", "left", "Tienes razón, Abner... aunque todavía me falta cruzarme con Aldana.")]),
		StoryChapterData.create(2, "Ruido de Escape", "Aldana llega tarde acelerando la moto y vuelve a subirle el estrés al Negro.", "c3", 2,
			"res://assets/stages/david_fury", VID_DIR + "cap2.ogv",
			[_l("c3", "right", "¡Sube rápido, Negro, que vamos tarde donde los profes!"),
			 _l("c5", "left", "¡Deja de acelerar ese escape en mi cara, Aldana! ¡Ven pa' acá!")],
			[_l("c5", "left", "Listo, ya descargué contigo. Ahora sí muévete que nos espera Juls."),
			 _l("c3", "right", "¡Jaja, ya te bajó el genio! Vamos pa'l campus.")]),
		StoryChapterData.create(3, "¿Qué 16 ni qué nada?", "Juls intenta relajar al Negro ofreciéndole un duelo de 21 y Negro explota.", "c2", 2,
			"res://assets/stages/juls_campus", VID_DIR + "cap3.ogv",
			[_l("c2", "right", "Negro, baja esa cara y juégate una mano de 21 conmigo pa' desestresarte."),
			 _l("c5", "left", "¡Qué 16 ni qué nada, Juls! ¡Vamos a arreglar esto a golpes limpios!")],
			[_l("c2", "right", "Jaja, ahora sí entras con la mente fría al parcial."),
			 _l("c5", "left", "Tocó enfrentar al profe Fabián de una vez por todas.")]),
		StoryChapterData.create(4, "Paciencia en el Lab", "Negro llega sin paciencia al parcial y debe aguantar el ritmo zen de Fabián.", "c10", 3,
			"res://assets/stages/profe_lab", VID_DIR + "cap4.ogv",
			[_l("c10", "right", "Respira, Negro. Con rabia no se depura código ni se arma arquitectura."),
			 _l("c5", "left", "Tiene razón, profe... ¡pero igual voy con toda en esta prueba!")],
			[_l("c10", "right", "Mucho mejor dominio propio. Ve con Juls a la Mesa Final."),
			 _l("c5", "left", "¡Gracias, profe! Esta vez sí cierro sin estresarme.")]),
		StoryChapterData.create(5, "Cero Estrés en la Mesa Final", "Negro y Juls hacen dúo 2v2 contra Cristian y Fabián para cerrar la noche.", "c7", 4,
			"res://assets/stages/mesa_final", VID_DIR + "cap5.ogv",
			[_l("c2", "left", "Espalda con espalda, Negro. Sin afán y con cabeza fría."),
			 _l("c7", "right", "Fabián y yo ponemos la última barrera. ¡Demuestren calma bajo presión!")],
			[_l("c5", "left", "¡LO LOGRAMOS, JULS! Por fin cero estrés y semestre salvado."),
			 _l("c2", "left", "¡Jaja, ahí llegó Aldana! ¡A celebrar los tres!")],
			true, "c2", "c10"),
	]
