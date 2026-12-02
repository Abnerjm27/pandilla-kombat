class_name StoryRouteAbner
extends RefCounted
## Ruta de historia de Abner (c1): 12 capítulos adaptados desde el trasnocho por los sprites hasta el descanso final.

const VID_DIR := "res://assets/story/videos/abner/"


static func build() -> StoryRouteData:
	var r := StoryRouteData.new()
	r.id = "c1"
	r.title = "Trasnocho, Espresso y Parche"
	r.subtitle = "12 capítulos · Del trasnocho arreglando sprites al café con Carito, la búsqueda del parche, dos parciales y el Consejo final."
	r.ending_title = "¡HISTORIA COMPLETADA!"
	r.ending_text = "Después de ganarse ese espresso doble de Carito, recorrer medio pueblo juntando al parche, sobrevivir a dos parciales y pasar por el gym y casa de Borrego, Abner por fin pudo cerrar los ojos tranquilo con todo el parche vivo en su videojuego."
	r.ending_video_path = VID_DIR + "ending.ogv"
	r.chapters = _build_chapters()
	return r


static func _l(speaker_id: String, side: String, text: String) -> Dictionary:
	return StoryChapterData.line(speaker_id, side, text)


static func _build_chapters() -> Array[StoryChapterData]:
	return [
		StoryChapterData.create(1, "El Espresso de Carito", "Trasnochado de arreglar sprites, Abner se gana el café entre risas y un abrazo.", "c8", 1,
			"res://assets/stages/story_abner_cap1", VID_DIR + "cap1.ogv",
			[_l("c8", "right", "¡Amor, qué alegría verte! Te hice un espresso doble cargadísimo para ese trasnocho."),
			 _l("c1", "left", "Llevo toda la noche generando y arreglando sprites del juego... necesito ese café ya."),
			 _l("c8", "right", "Primero demuestra que puedes ganártelo en un duelo, ¡a ver si sigues despierto!")],
			[_l("c1", "left", "*La abraza fuerte* Te amo demasiado, amor. Ahora sí venga ese espresso doble."),
			 _l("c8", "right", "Tómate todo el café, amor, que hoy el día viene largo.")]),
		StoryChapterData.create(2, "Piques por un Aventón", "David acelera su moto en la calle y apuesta llevar a Abner si le gana.", "c3", 1,
			"res://assets/stages/story_abner_cap2", VID_DIR + "cap2.ogv",
			[_l("c3", "right", "¡Ey Abner! ¿Pa' dónde vas tan apurado después de ese café?"),
			 _l("c1", "left", "Necesito cruzar la ciudad volando, David, voy contra el reloj."),
			 _l("c3", "right", "Enfréntame primero antes de irte: si me ganas, ¡te llevo yo mismo en la moto!")],
			[_l("c1", "left", "¡Ganado! Ahora sí súbeme a esa moto, hermano."),
			 _l("c3", "right", "¡Sube de una! Te dejo justo en el auditorio donde anda Miguel.")]),
		StoryChapterData.create(3, "Pelea de Palabras", "En el auditorio junto a su novia, Miguel reta a Abner a ver quién convence a quién.", "c4", 2,
			"res://assets/stages/story_abner_cap3", VID_DIR + "cap3.ogv",
			[_l("c4", "right", "Qué sorpresa verte por el auditorio, Abner. Estaba hablando justo con mi novia."),
			 _l("c1", "left", "Paso rápido, Miguel, pero veo que hoy vienes con ganas de soltar discurso."),
			 _l("c4", "right", "A ver quién convence a quién en una buena pelea de palabras. Si me ganas, sigues tu camino.")],
			[_l("c1", "left", "Quedó claro quién convence mejor, Miguel. Nos vemos luego."),
			 _l("c4", "right", "Bien peleado. Por cierto, por la cancha anda el Negro botando chispas.")]),
		StoryChapterData.create(4, "Cancha contra el Enojo", "Negro descarga su rabia jugando fútbol y reta a Abner a un partido.", "c5", 2,
			"res://assets/stages/story_abner_cap4", VID_DIR + "cap4.ogv",
			[_l("c5", "right", "¡Qué miércoles todo hoy! ¡Al menos en la cancha me desahogo solo!"),
			 _l("c1", "left", "Negro, cálmate un segundo, ¿todo bien?"),
			 _l("c5", "right", "¡No me digas que me calme! ¡Ven pa' acá y juégate un partido si tanto hablas!")],
			[_l("c1", "left", "Uf, como pude te lo gané. Hermano, deja de ser tan enojón que te hace daño."),
			 _l("c5", "right", "Tiene razón, tocó bajarle dos rayitas... ve a ver al Virgen Borracho, nadie sabe dónde anda.")]),
		StoryChapterData.create(5, "Rescate en la Cantina", "El Virgen Borracho ahoga la tusa mirando el celular; si Abner gana, se va a casa a tomar agua.", "c6", 2,
			"res://assets/stages/story_abner_cap5", VID_DIR + "cap5.ogv",
			[_l("c6", "right", "*Mira mujeres en el celular* Abner... ¿por qué no me quieren? Si yo doy todo..."),
			 _l("c1", "left", "Virgen Borracho, el parche está re preocupado porque nada que vuelves. Vámonos ya."),
			 _l("c6", "right", "¡No me voy nada! Solo si me ganas este duelo me voy pa' la casa y me tomo un agua.")],
			[_l("c1", "left", "Trato es trato: agua fría y directo para la casa a descansar."),
			 _l("c6", "right", "Ya entendí, hermano... avísale a Juls allá en el casino que ya me voy.")]),
		StoryChapterData.create(6, "Duelo de 21", "Abner avisa a Juls sobre el Virgen Borracho y termina aceptando su apuesta al 21.", "c2", 3,
			"res://assets/stages/story_abner_cap6", VID_DIR + "cap6.ogv",
			[_l("c1", "left", "Juls, ya despaché al Virgen Borracho sano y salvo para su casa."),
			 _l("c2", "right", "Menos mal, hermano. Justo estaba apostando a ver si este 16 me hace ganar."),
			 _l("c2", "right", "Ya que estás aquí, retémonos a ver quién gana de verdad en 21.")],
			[_l("c1", "left", "Hoy el 21 cayó de este lado, Juls. Sigo en ruta."),
			 _l("c2", "right", "Me ganaste limpio. Corre para la discoteca que Ronald sigue perdido allá.")]),
		StoryChapterData.create(7, "Pases antes del Trabajo", "Ronald no mira el reloj en la discoteca aunque entra a trabajar mañana.", "c9", 3,
			"res://assets/stages/story_abner_cap7", VID_DIR + "cap7.ogv",
			[_l("c9", "right", "¡Abner! ¡Llegaste justo para el mejor tema de la noche!"),
			 _l("c1", "left", "Ronald, mira la hora que es y mañana entras a trabajar temprano, necesitas descansar."),
			 _l("c9", "right", "¡Convénceme tirándonos unos buenos pases de baile entonces!")],
			[_l("c1", "left", "Con esos pases quedamos empatados en ritmo, ahora sí a dormir que ya es tarde."),
			 _l("c9", "right", "¡Jaja, hecho! Mañana llegas fresco también que tienes parcial de web.")]),
		StoryChapterData.create(8, "Parcial de Desarrollo Web", "Al día siguiente toca resolver el parcial demostrando el conocimiento ante Fabián.", "c10", 3,
			"res://assets/stages/story_abner_cap8", VID_DIR + "cap8.ogv",
			[_l("c10", "right", "Buenos días, Abner. Hoy toca parcial de desarrollo web para medir bases reales."),
			 _l("c1", "left", "Apenas dormí después de recoger al parche anoche, profe, pero le hacemos con toda."),
			 _l("c10", "right", "Demuestra ese conocimiento desde cero en la prueba.")],
			[_l("c10", "right", "Bien resuelto, Abner. Aunque no cantes victoria tan rápido todavía..."),
			 _l("c1", "left", "Por fin pasé ese... espera, ¿quién está ahí afuera del salón?")]),
		StoryChapterData.create(9, "Segundo Parcial, Sin IA", "Cristian esperaba para probar qué tanto sabía Abner y clavarle otro parcial sin IA.", "c7", 3,
			"res://assets/stages/story_abner_cap9", VID_DIR + "cap9.ogv",
			[_l("c7", "right", "Creíste que ya te ibas, ¿no? Te estaba esperando, Abner."),
			 _l("c1", "left", "Profe Cristian... acabo de salir del parcial con Fabián."),
			 _l("c7", "right", "¡Quiero probar qué tanto sabes de verdad! Otro parcial más... ¡y completamente sin IA!")],
			[_l("c1", "left", "Sobreviví de milagro... no quiero ver otra pantalla hoy."),
			 _l("c7", "right", "Aguantaste como un campeón. Ahora ve al gym que Santiago te busca por el proyecto.")]),
		StoryChapterData.create(10, "Proyecto en el Gym", "Abner busca a Santiago por un proyecto y termina entrenando entre pesas.", "c11", 4,
			"res://assets/stages/story_abner_cap10", VID_DIR + "cap10.ogv",
			[_l("c1", "left", "Santiago, ¿cómo vamos a terminar el proyecto? Vengo muerto de dos parciales."),
			 _l("c11", "right", "Bro, primero suelta esa cara de estrés. No terminamos nada sin entrenar primero."),
			 _l("c11", "right", "¡Venga esa serie pesada conmigo antes de sentarnos al proyecto!")],
			[_l("c1", "left", "Me dejaste sin brazos, Santiago... toca irme a descansar ya mismo."),
			 _l("c11", "right", "¡Buen entreno! Antes de dormir pásate un momento donde Borrego.")]),
		StoryChapterData.create(11, "Última Visita a Borrego", "Agotado del entrenamiento, Abner visita a Borrego antes de irse a descansar.", "c12", 4,
			"res://assets/stages/story_abner_cap11", VID_DIR + "cap11.ogv",
			[_l("c12", "right", "*Bosteza tranquilo* Abner... ¿vienes directo del gym con esa cara?"),
			 _l("c1", "left", "No quería irme a descansar sin pasar a saludarte primero, Borrego."),
			 _l("c12", "right", "Hagamos un duelo rápido antes de que vayas a caer rendido en la cama.")],
			[_l("c1", "left", "Ahora sí, misión cumplida con todo el parche. Me voy derecho a dormir."),
			 _l("c12", "right", "Descansa bien, Abner... aunque con ese espresso en la sangre quién sabe qué sueñes.")]),
		StoryChapterData.create(12, "El Consejo del Parche", "Entre sueños tras un día imposible, Abner y Carito enfrentan al Consejo en sus tronos.", "c2", 4,
			"res://assets/stages/story_abner_cap12", VID_DIR + "cap12.ogv",
			[_l("c2", "right", "El espresso sigue haciendo efecto hasta en sueños, Abner: toca pasar por el Consejo."),
			 _l("c7", "right", "Juls, David, Negro, Fabián y yo te vigilamos desde arriba. ¡Demuestra de qué estás hecho!"),
			 _l("c1", "left", "¡Carito está conmigo en el relevo! ¡Vamos a terminar esta historia juntos, amor!")],
			[_l("c1", "left", "¡LO LOGRAMOS, AMOR! Por fin todo el parche está listo para jugar."),
			 _l("c8", "right", "Despierta, amor... ya amaneció y tu videojuego quedó increíble.")],
			true, "c8", "c7", ["c2", "c3", "c5", "c10", "c7"]),
	]
