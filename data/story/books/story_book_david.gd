class_name StoryBookDavid
extends RefCounted
## Cuento ilustrado de Aldana / David (c3).


static func build() -> StoryBookData:
	var b := StoryBookData.new()
	b.id = "c3"
	b.title = "Piques, Apuesta y Sustentación"
	b.subtitle = "Crónica de Aldana"
	b.hook = "Entre una apuesta con Juls, un aventón a toda velocidad para Abner y recoger al Negro en la cancha, Aldana cruzó media ciudad en moto para llegar a tiempo a la sustentación."
	b.cover_color = Color("2b1215")
	b.spine_color = Color("18080a")
	b.accent_color = Color("ff6b35")
	b.pages = [
		{
			"chapter_tag": "CAPÍTULOS I – II",
			"heading": "El 16 y el aventón en moto",
			"body": "Todo arrancó con una apuesta: Juls juraba que Aldana no lograría juntar al grupo antes del parcial. Sin pensarlo dos veces prendió la moto, y en la primera esquina se cruzó con Abner pidiendo un aventón urgente tras un buen pique.\n\nCon la adrenalina al máximo, dejó a Abner en ruta y siguió volando hacia la cancha.",
			"stage_dir": "res://assets/stages/david_fury",
			"rival_id": "c1",
			"caption": "Piques nocturnos rumbo al auditorio y la cancha.",
		},
		{
			"chapter_tag": "CAPÍTULOS III – IV",
			"heading": "Cancha caliente y prueba en el lab",
			"body": "El ruido del escape disparó el genio del Negro en la cancha, así que tocó soltar tensiones a punta de puños antes de subirlo a la moto. Llegaron justos al laboratorio, donde el profe Fabián cobró la demora con un examen relámpago.\n\nSuperado el filtro de Fabián, solo quedaba subir juntos a la Mesa Final.",
			"stage_dir": "res://assets/stages/profe_lab",
			"rival_id": "c10",
			"caption": "Laboratorio web · Prueba relámpago bajo presión.",
		},
		{
			"chapter_tag": "EPÍLOGO · CAP. V",
			"heading": "Sustentación en dúo",
			"body": "En la Mesa Final esperaban Cristian y Fabián juntos. Aldana y el Negro pelearon hombro a hombro en relevo hasta tumbar al último profesor.\n\nCon la sustentación coronada, solo faltaba buscar a Juls para cobrarle aquella apuesta del 16.",
			"stage_dir": "res://assets/stages/mesa_final",
			"rival_id": "c7",
			"caption": "Mesa Final · Aldana y Negro frente a Cristian y Fabián.",
		},
	]
	return b
