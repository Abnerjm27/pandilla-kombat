class_name StoryRouteCarito
extends RefCounted
## Ruta de historia de Carito (c8): 8 capítulos siguiendo el rastro de las llaves de Abner por el parche.

const VID_DIR := "res://assets/story/videos/carito/"


static func build() -> StoryRouteData:
	var r := StoryRouteData.new()
	r.id = "c8"
	r.title = "Las Llaves, el Rastro y el Parche"
	r.subtitle = "8 capítulos · Abner dejó las llaves en la cafetería; Carito sale tras su rastro con ayuda de Ronald y conoce al parche a punta de espresso y duelos."
	r.ending_title = "¡HISTORIA COMPLETADA!"
	r.ending_text = "Después de recorrer media ciudad siguiendo las pistas de Abner, conocer de golpe a todo su parche, hacer dúo con Ronald y cerrar hombro a hombro junto a Abner frente a Cristian y Borrego, Carito por fin entregó las llaves y regresó tranquila a su cafetería."
	r.ending_video_path = VID_DIR + "ending.ogv"
	r.map_texture_path = "res://assets/ui/story_map_carito.png"
	r.map_canvas_size = Vector2(1760.0, 990.0)
	r.map_node_positions = [
		Vector2(280.0, 265.0),
		Vector2(275.0, 765.0),
		Vector2(575.0, 680.0),
		Vector2(760.0, 325.0),
		Vector2(1010.0, 510.0),
		Vector2(1190.0, 705.0),
		Vector2(1585.0, 665.0),
		Vector2(1545.0, 250.0),
	]
	r.chapters = _build_chapters()
	return r


static func _l(speaker_id: String, side: String, text: String) -> Dictionary:
	return StoryChapterData.line(speaker_id, side, text)


static func _build_chapters() -> Array[StoryChapterData]:
	return [
		StoryChapterData.create(1, "Las Llaves en la Barra", "Abner dejó las llaves en la cafetería; Ronald pasa por café y le da la primera pista.", "c9", 1,
			"res://assets/stages/carito_cafe", VID_DIR + "cap1.ogv",
			[_l("c8", "left", "Ronald, ¡menos mal pasaste! Abner salió volado con su espresso y dejó las llaves aquí."),
			 _l("c9", "right", "Jaja, clásico de Abner cuando anda trasnochado. Yo sé para dónde cogió, Carito."),
			 _l("c9", "right", "Pero primero échame un duelo rápido al ritmo disco antes de soltarte la pista.")],
			[_l("c8", "left", "Listo, Ronald, ¡con café y nueve vidas nadie me frena! ¿Hacia dónde fue?"),
			 _l("c9", "right", "Salió en moto con un amigo que hace piques en la esquina. Quédate cerca por si necesitas refuerzo.")]),
		StoryChapterData.create(2, "Ruido de Moto en la Esquina", "Siguiendo el rastro, Carito se topa con David sin conocerlo, pero lo reconoce al instante.", "c3", 1,
			"res://assets/stages/david_fury", VID_DIR + "cap2.ogv",
			[_l("c3", "right", "¿Y tú quién eres? Cuidado con la moto que vengo caliente del pique."),
			 _l("c8", "left", "¡Baja esa moto que asustas a los gatos! Tú eres David, ¿cierto? Abner me habla mucho de ti."),
			 _l("c3", "right", "¡Aaah, la famosa Carito! Si quieres saber dónde dejé a Abner, aguántame un duelo primero.")],
			[_l("c8", "left", "Uf, ya entendí por qué Abner decía que vives acelerado. ¿Para dónde cogió?"),
			 _l("c3", "right", "Lo dejé por el auditorio, pero seguro ya bajó hacia la cancha donde anda el Negro.")]),
		StoryChapterData.create(3, "El Enojón de la Cancha", "En la cancha, Carito conoce al Negro y trata de calmarlo con un latte antes de seguir.", "c5", 2,
			"res://assets/stages/negro_stress", VID_DIR + "cap3.ogv",
			[_l("c5", "right", "¡Hoy todo sale mal! ¿Y ahora quién viene a interrumpir en la cancha?"),
			 _l("c8", "left", "Tranquilo, tú debes ser el Negro... Abner siempre dice que te estresas por todo. Tómate un latte."),
			 _l("c5", "right", "¡No me digas que me calme! ¡Si buscas a Abner, primero gáname aquí!")],
			[_l("c8", "left", "Respira hondo, Negro, que el estrés hace daño. ¿Viste hacia dónde fue Abner?"),
			 _l("c5", "right", "Tenía prisa buscando a un man en la cantina... ve por allá antes de que se pierda.")]),
		StoryChapterData.create(4, "Un Tinto pa' la Tusa", "Carito encuentra al Virgen Borracho en la cantina y lo reconoce por las anécdotas de Abner.", "c6", 2,
			"res://assets/stages/cetina_cantina", VID_DIR + "cap4.ogv",
			[_l("c6", "right", "*Mira el celular* ¿Por qué no me quieren...? Ey, ¿tú eres la esposa de Abner?"),
			 _l("c8", "left", "Sí, soy Carito. Y tú eres el Virgen Borracho, ¿verdad? Deja esa cerveza y tómate un buen latte, porfa."),
			 _l("c6", "right", "Abner ya me mandó pa' la casa... pero si me ganas, te digo dónde anda ahora mismo.")],
			[_l("c8", "left", "Hecho: directo a tomar agua y a descansar, Virgen Borracho. ¿Dónde lo veo?"),
			 _l("c6", "right", "Fue rumbo al campus/casino donde están Juls y Miguel. ¡Cuidado que andan juntos!")]),
		StoryChapterData.create(5, "Dúo al Rescate: Pista y Espresso", "Ronald alcanza a Carito y hacen dúo 2v2 contra Juls y Miguel para abrirse paso.", "c2", 2,
			"res://assets/stages/juls_campus", VID_DIR + "cap5.ogv",
			[_l("c9", "left", "¡Te alcancé justo a tiempo, Carito! Juls y Miguel no dejan pasar a nadie sin aceptar su reto."),
			 _l("c2", "right", "Conque Carito en persona... veamos si con Ronald al lado le ganan a mis cartas."),
			 _l("c4", "right", "Entre apuestas y debate nadie cruza este patio. ¡Demuéstrenlo en relevo!")],
			[_l("c8", "left", "¡Eso estuvo brutal, Ronald! Gracias por caer justo a tiempo."),
			 _l("c2", "right", "Bien jugado. Abner salió corriendo a presentar parcial con el profe Fabián.")],
			true, "c9", "c4"),
		StoryChapterData.create(6, "Examen de Arte Latte", "En el laboratorio, Fabián aprovecha para probar el nivel de la famosa Carito.", "c10", 3,
			"res://assets/stages/profe_lab", VID_DIR + "cap6.ogv",
			[_l("c10", "right", "Buenas, Carito. Abner acaba de salir de aquí tras sobrevivir al parcial de web."),
			 _l("c8", "left", "Profe Fabián, ¿cierto? Necesito alcanzarlo rápido, trae mis llaves... digo, las suyas en el café."),
			 _l("c10", "right", "Te digo hacia dónde fue, pero primero veamos si tu estilo barista saca 5.0.")],
			[_l("c10", "right", "Aprobada con honores, Carito. Se nota por qué Abner presume tanto tu café."),
			 _l("c8", "left", "¡Gracias, profe! ¿Para dónde salió?"),
			 _l("c10", "right", "Fue directo al gimnasio buscando a Santiago por un proyecto pendiente.")]),
		StoryChapterData.create(7, "Pre-Entreno en el Gym", "Carito llega al gimnasio donde Santiago le pide un espresso doble y una serie pesada.", "c11", 3,
			"res://assets/stages/santiago_domain", VID_DIR + "cap7.ogv",
			[_l("c11", "right", "¡Ey! Tú eres Carito, ¿no? Abner siempre dice que preparas el mejor espresso del mundo."),
			 _l("c8", "left", "¡Santiago! Sí, y vengo persiguiéndolo por toda la ciudad con sus llaves. ¿Sigue aquí?"),
			 _l("c11", "right", "Acaba de salir rumbo a la Mesa Final, pero antes aguántame una serie pesada en el gym.")],
			[_l("c8", "left", "Uf, pegas durísimo... la próxima te llevo un espresso doble de verdad."),
			 _l("c11", "right", "¡Trato hecho! Corre para allá que ya casi lo alcanzas.")]),
		StoryChapterData.create(8, "Llaves Entregadas, Dúo Final", "Carito alcanza a Abner y juntos en dúo enfrentan a Cristian y Borrego en la Mesa Final.", "c7", 4,
			"res://assets/stages/mesa_final", VID_DIR + "cap8.ogv",
			[_l("c1", "left", "¡Amor! ¿Qué haces aquí? Me dejaste preocupado... espera, ¿mis llaves?"),
			 _l("c8", "left", "¡Las dejaste en la barra cuando saliste volado! Recorrí medio pueblo con Ronald detrás de ti."),
			 _l("c7", "right", "Qué buen cierre, pero antes de irse a casa, Borrego y yo queremos probar a la pareja completa.")],
			[_l("c8", "left", "¡LO LOGRAMOS, AMOR! Toma tus llaves y vámonos por fin a descansar."),
			 _l("c1", "left", "*La abraza fuerte* Te amo demasiado, amor. Hoy sí que conociste a todo el parche.")],
			true, "c1", "c12"),
	]
