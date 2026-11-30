class_name StoryBookNegro
extends RefCounted
## Cuento ilustrado de Negro (c5).


static func build() -> StoryBookData:
	var b := StoryBookData.new()
	b.id = "c5"
	b.title = "Estrés al Límite"
	b.subtitle = "Crónica del Negro"
	b.hook = "Entre la presión del proyecto, los escapes de la moto de Aldana y las apuestas de Juls, el Negro estuvo a punto de explotar antes de encontrar la calma en la Mesa Final."
	b.cover_color = Color("160d24")
	b.spine_color = Color("0b0614")
	b.accent_color = Color("a855f7")
	b.pages = [
		{
			"chapter_tag": "CAPÍTULOS I – II",
			"heading": "Desahogo en cancha y ruido de moto",
			"body": "El Negro botaba chispas en la cancha intentando soltar el estrés del día cuando apareció Abner para aconsejarle bajarle dos rayitas. Apenas empezaba a respirar tranquilo, llegó Aldana acelerando su moto directo al portón.\n\nDespués de un buen cruce, subieron rumbo al campus.",
			"stage_dir": "res://assets/stages/negro_stress",
			"rival_id": "c1",
			"caption": "La cancha donde empezó el desahogo.",
		},
		{
			"chapter_tag": "CAPÍTULOS III – IV",
			"heading": "Del 21 a la calma zen",
			"body": "Juls quiso convencerlo de relajarse con una mano de 21 y terminó desatando otro combate. Con la adrenalina ya descargada, el Negro entró al laboratorio donde Fabián le recordó que la rabia no depura código.\n\nPor primera vez en la noche, respiró profundo.",
			"stage_dir": "res://assets/stages/profe_lab",
			"rival_id": "c10",
			"caption": "Laboratorio · Aprender a pelear sin perder la calma.",
		},
		{
			"chapter_tag": "EPÍLOGO · CAP. V",
			"heading": "Cero estrés junto al parche",
			"body": "En la Mesa Final unió fuerzas con Juls frente a Cristian y Fabián. Cabeza fría, golpes firmes y trabajo en equipo sellaron el último combate del semestre.\n\nAl caer el último rival, el Negro por fin soltó una carcajada junto a Juls y Aldana.",
			"stage_dir": "res://assets/stages/mesa_final",
			"rival_id": "c7",
			"caption": "Mesa Final · Negro y Juls celebran sin estrés.",
		},
	]
	return b
