class_name StoryRouteAbner2
extends RefCounted
## Parte 2 de la trilogía de historia de Abner (c1_p2): Nuevo semestre, nuevos retos y Kernel Panic.

const VID_DIR := "res://assets/story/videos/abner_p2/"


static func build() -> StoryRouteData:
	var r := StoryRouteData.new()
	r.id = "c1_p2"
	r.protagonist_id = "c1"
	r.act_label = "PARTE 2"
	r.title = "Nuevo Semestre: Kernel Panic"
	r.subtitle = "Parte 2 · 7 capítulos activos (+1 en camino): Wilson, Sergio, Miss English, Rrota, La Entrega Final, El Parcial y El Bug."
	r.ending_title = "¡PARTE 2 COMPLETADA!"
	r.ending_text = "Con los nervios de acero tras sobrevivir a la cumbre de Wilson, el ritmo de Sergio, el examen de Miss English, el frío de Rrota, la plaza de las 23:59 contra La Entrega Final, el Aula 404 y el Kernel Panic de El Bug, Abner dejó listo el parche para el último gran acto."
	r.ending_video_path = VID_DIR + "ending.ogv"
	r.map_texture_path = "res://assets/ui/story_map_abner_2.png"
	r.map_canvas_size = Vector2(1760.0, 990.0)
	r.map_node_positions = [
		Vector2(300.0, 825.0),
		Vector2(355.0, 315.0),
		Vector2(795.0, 340.0),
		Vector2(655.0, 700.0),
		Vector2(1185.0, 695.0),
		Vector2(1505.0, 810.0),
		Vector2(1485.0, 330.0),
	]
	r.chapters = _build_chapters()
	return r


static func _l(speaker_id: String, side: String, text: String) -> Dictionary:
	return StoryChapterData.line(speaker_id, side, text)


static func _build_chapters() -> Array[StoryChapterData]:
	return [
		StoryChapterData.create(1, "Cumbre Sin Caretas", "Nuevo semestre: Wilson reta a Abner en lo alto para probar que no se rinde ni con sueño.", "c13", 1,
			"res://assets/stages/story_abner_p2_wilson", VID_DIR + "cap1.ogv",
			[_l("c13", "right", "¡Ey Abner! Arranca semestre nuevo y ya te veo queriendo saltarte la subida sin filtro."),
			 _l("c1", "left", "Vengo de armar todo Parche Fighter, Wilson, pero no vine a echar para atrás."),
			 _l("c13", "right", "¡Entonces demuéstralo aquí arriba! ¡Sin excusas y sin caretas!")],
			[_l("c1", "left", "Aire fresco y cero excusas, hermano. Ahora sí sigo bajando hacia la ciudad."),
			 _l("c13", "right", "Así me gusta. Pásate por el estudio de Sergio que está probando pistas nuevas.")]),
		StoryChapterData.create(2, "Frecuencia 39", "Entre luces neón, Sergio sincroniza su playlist con el combate para medir el pulso de Abner.", "c14", 2,
			"res://assets/stages/story_abner_p2_sergio", VID_DIR + "cap2.ogv",
			[_l("c14", "right", "Justo a tiempo, Abner. La pista 39 apenas va entrando en frecuencia."),
			 _l("c1", "left", "Sergio, necesito ajustar el ritmo del proyecto antes de que se me junte todo."),
			 _l("c14", "right", "Entonces sigue el tempo en la catedral sintética: si aguantas el compás, sigues.")],
			[_l("c1", "left", "Brutal esa mezcla, Sergio. Me llevo el beat para el siguiente tramo."),
			 _l("c14", "right", "Ojo al reloj que Miss English ya anda pasando lista en el salón.")]),
		StoryChapterData.create(3, "Pop Quiz Oral!", "Miss English sorprende a Abner en clase con un examen oral en pleno pasillo.", "c15", 2,
			"res://assets/stages/story_abner_p2_miss_english", VID_DIR + "cap3.ogv",
			[_l("c15", "right", "Good morning, Abner! Creíste que te ibas a escapar sin tu Pop Quiz de hoy."),
			 _l("c1", "left", "Miss English, ¡apenas estoy abriendo el cuaderno del semestre!"),
			 _l("c15", "right", "Break time se acabó: ¡examen oral y práctico ahora mismo!")],
			[_l("c1", "left", "¡Passed! Casi me deja sin aire ese oral exam, Miss."),
			 _l("c15", "right", "Well done! Aunque allá afuera está cayendo una helada con Rrota.")]),
		StoryChapterData.create(4, "Cero Absoluto", "En la plaza congelada, Rrota obliga a Abner a pelear con cabeza fría bajo presión.", "c16", 3,
			"res://assets/stages/story_abner_p2_rrota", VID_DIR + "cap4.ogv",
			[_l("c16", "right", "Tanto afán no te sirve de nada, Abner. Si te aceleras, te congelas."),
			 _l("c1", "left", "Rrota, todo el sistema se está poniendo pesado hoy. Toca abrir paso."),
			 _l("c16", "right", "Enfría la mente primero. Si superas mi cero absoluto, puedes continuar.")],
			[_l("c1", "left", "Uff, ni el hielo me frena hoy... espera, ¿qué es esa alarma naranja en la plaza?"),
			 _l("c16", "right", "Falta un minuto para medianoche. Ya apareció La Entrega Final cerrando la plataforma.")]),
		StoryChapterData.create(5, "23:59 · Último Minuto", "En la plaza nocturna iluminada, Abner intenta subir el proyecto antes de que La Entrega Final cierre el enlace.", "c19", 3,
			"res://assets/stages/story_abner_p2_entrega", VID_DIR + "cap5.ogv",
			[_l("c19", "right", "23:59:12... Quedan 48 segundos. Ningún archivo pasa sin enfrentar el cierre."),
			 _l("c1", "left", "¡Ya tengo el repo compilado y el ZIP en la mano! ¡No me tumbes la subida ahora!"),
			 _l("c19", "right", "Entonces demuestra que tu build aguanta presión antes de las 00:00.")],
			[_l("c1", "left", "¡Subido a las 23:59:58! Con comprobante en verde y todo."),
			 _l("c19", "right", "Archivo recibido... pero al fondo ya suena el timbre rojo del Aula 404.")]),
		StoryChapterData.create(6, "Aula 404 · Corte Final", "El Parcial reaparece convertido en jefe de aula con reloj de arena en rojo.", "c17", 3,
			"res://assets/stages/story_abner_p2_parcial", VID_DIR + "cap6.ogv",
			[_l("c17", "right", "Falta media hora, estudiante Abner. Hoja en rojo lista y sello de reprobado."),
			 _l("c1", "left", "¡Otra vez no! Ya pasé dos parciales la vez pasada, este también cae."),
			 _l("c17", "right", "Tiempo corriendo en el Aula 404. ¡Demuestra que no vas a habilitar!")],
			[_l("c1", "left", "¡Aprobado al límite del reloj! Pero... la pantalla empezó a glitchear."),
			 _l("c17", "right", "El código se fracturó arriba del puente... allá te espera El Bug.")]),
		StoryChapterData.create(7, "Kernel Panic 0x00", "En la fortaleza corrupta sobre las nubes, Abner enfrenta al Bug que amenaza Parche Fighter.", "c18", 4,
			"res://assets/stages/story_abner_p2_bug", VID_DIR + "cap7.ogv",
			[_l("c18", "right", "0x000000FF... Tu compilación entera va a colapsar aquí, Abner."),
			 _l("c1", "left", "¡Ni un NullPointer ni un Stack Overflow me va a tumbar el juego ahora!"),
			 _l("c18", "right", "¡Hotfix rechazado! ¡Veamos si aguantas un Kernel Panic en vivo!")],
			[_l("c1", "left", "¡Bug parcheado en producción! Todo volvió a compilar en verde."),
			 _l("c8", "right", "Bien peleado, amor. Aunque dicen que todavía vienen más retadores para la Parte 3...")]),
	]
