class_name StoryBookAbner
extends RefCounted
## Cuento ilustrado de Abner (c1): historia completa adaptada con voz cercana y ritmo ágil.


static func build() -> StoryBookData:
	var b := StoryBookData.new()
	b.id = "c1"
	b.title = "Trasnocho, Espresso y Parche"
	b.subtitle = "Crónica de Abner"
	b.hook = "Con las ojeras de toda la noche arreglando y generando sprites para su videojuego, Abner entró a la cafetería buscando aliento. Su esposa Carito lo recibió feliz con un espresso doble hirviendo... pero antes de dárselo, lo retó a ganárselo."
	b.cover_color = Color("1b2a4a")
	b.spine_color = Color("0f1930")
	b.accent_color = Color("ffd166")
	b.pages = [
		{
			"chapter_tag": "PRÓLOGO · CAP. I",
			"heading": "Un espresso ganado a risas",
			"body": "Abner venía trasnochado de pasar horas arreglando y generando sprites para los personajes de su videojuego. Apenas cruzó la puerta de la cafetería, su esposa Carito se iluminó al verlo y le preparó un espresso doble tan cargado que lo mantendría despierto hasta el otro día.\n\nPero Carito no se lo entregó tan fácil: lo retó a un duelo para ver si de verdad se ganaba ese café. Entre risas terminaron la pelea, Abner la abrazó fuerte, le dijo lo mucho que la amaba y por fin se tomó el espresso, sintiendo cómo le devolvía el alma al cuerpo.",
			"stage_dir": "res://assets/stages/story_abner_cap1",
			"rival_id": "c8",
			"caption": "Cafetería de Carito · Primer espresso del día.",
		},
		{
			"chapter_tag": "CAPÍTULOS II – IV",
			"heading": "Piques, verbo y cancha caliente",
			"body": "Ya despierto salió a la calle, donde David quemaba llanta haciendo piques en su moto. Al verlo tan apurado, David le propuso un trato: si Abner le ganaba una pelea allí mismo, lo llevaba en moto hasta su destino. Abner salió victorioso y se ganó el aventón.\n\nDavid lo dejó en el auditorio, donde Miguel conversaba con su novia y lo retó de inmediato a una pelea de palabras para ver quién convencía a quién. Tras demostrar quién mandaba, Abner salió hacia la cancha y encontró al Negro botando todo su enojo jugando fútbol; le ganó como pudo y le aconsejó dejar tanta rabia atrás.",
			"stage_dir": "res://assets/stages/story_abner_cap4",
			"rival_id": "c5",
			"caption": "La cancha donde el Negro descargaba todo su enojo.",
		},
		{
			"chapter_tag": "CAPÍTULOS V – VII",
			"heading": "Cantina, casino y medianoche",
			"body": "Como el Virgen Borracho no aparecía y todo el parche andaba preocupado, Abner fue a buscarlo a la cantina. Lo halló borracho mirando fotos de mujeres en el celular, preguntándose por qué nadie lo quería. Le lanzó un reto claro: si Abner ganaba, el Virgen Borracho se iba directo a la casa y se tomaba un buen vaso de agua.\n\nYa con el Virgen Borracho rumbo a descansar, pasó al casino a avisarle a Juls, que apostaba confiado en que su 16 le haría ganar y lo retó a 21. Después salió volando a la discoteca por Ronald, que seguía bailando sin mirar el reloj aunque mañana entraba a trabajar; entre pases de baile logró convencerlo.",
			"stage_dir": "res://assets/stages/story_abner_cap6",
			"rival_id": "c2",
			"caption": "El casino donde Juls no suelta su 16.",
		},
		{
			"chapter_tag": "CAPÍTULOS VIII – XI",
			"heading": "Dos parciales, gym y descanso",
			"body": "Abner alcanzó a acostarse un rato antes del parcial de desarrollo web con Fabián. Como pudo lo resolvió demostrando lo que sabía, pero no contaba con que Cristian lo estuviera esperando para probar su nivel y clavarle otro parcial sorpresa, esta vez completamente sin IA.\n\nSobreviviendo a punta de puro pulso, salió molido hacia el gimnasio buscando a Santiago para terminar un proyecto pendiente, aunque terminó persuadido de entrenar con él entre pesas. Agotado pero cumplido, solo le faltaba visitar a Borrego antes de irse por fin a descansar.",
			"stage_dir": "res://assets/stages/story_abner_cap9",
			"rival_id": "c7",
			"caption": "Parcial sin IA bajo la mirada de Cristian.",
		},
		{
			"chapter_tag": "EPÍLOGO · CAP. XII",
			"heading": "El sueño del Consejo",
			"body": "Al caer por fin sobre la almohada —con el espresso doble, los piques, dos parciales y el gym encima— la mente le jugó una última prueba: el Consejo del Parche reunido en cinco tronos altos, con Juls, David, el Negro, Fabián y Cristian bajando por turnos.\n\nEn medio del combate entró Carito a su lado como compañera inseparable. Juntos tumbaron al último rival, y al abrir los ojos con la luz de la mañana, Abner abrazó a Carito, encendió la pantalla y vio que todos los sprites del parche estaban vivos.",
			"stage_dir": "res://assets/stages/story_abner_cap12",
			"rival_id": "c8",
			"caption": "El Consejo del Parche · Misión cumplida.",
		},
	]
	return b
