class_name StoryBookCarito
extends RefCounted
## Cuento ilustrado de Carito (c8): la búsqueda de las llaves por todo el parche.


static func build() -> StoryBookData:
	var b := StoryBookData.new()
	b.id = "c8"
	b.title = "Las Llaves, el Rastro y el Parche"
	b.subtitle = "Crónica de Carito"
	b.hook = "Abner salió volado después de su espresso doble y dejó las llaves sobre la barra. Sin conocer a casi nadie de su parche salvo a Ronald, Carito cerró un momento la cafetería y salió a seguirle el rastro por toda la ciudad."
	b.cover_color = Color("3b2314")
	b.spine_color = Color("24140b")
	b.accent_color = Color("ff8fab")
	b.pages = [
		{
			"chapter_tag": "CAPÍTULOS I – II",
			"heading": "La pista de Ronald y el pique",
			"body": "Apenas encontró las llaves olvidadas sobre la barra, Carito se topó con Ronald, el único del parche al que ya conocía. Entre pasos disco y risas, Ronald le confirmó que Abner había salido disparado en moto.\n\nSiguiendo la pista llegó hasta David, a quien solo conocía por las anécdotas de Abner. Bastó verlo quemar llanta para reconocerlo y ganarse a pulso la siguiente dirección.",
			"stage_dir": "res://assets/stages/carito_cafe",
			"rival_id": "c9",
			"caption": "Cafetería de Carito · Punto de partida del rastro.",
		},
		{
			"chapter_tag": "CAPÍTULOS III – IV",
			"heading": "Latte contra el estrés y la tusa",
			"body": "En la cancha encontró al Negro botando chispas y en la cantina al Virgen Borracho mirando el celular con el corazón roto. Ninguno la conocía en persona, pero ambos sabían exactamente quién era la barista de la que tanto hablaba Abner.\n\nA fuerza de carácter, agilidad felina y promesas de un buen latte, Carito logró sacarles el dato clave: Abner iba rumbo al campus.",
			"stage_dir": "res://assets/stages/cetina_cantina",
			"rival_id": "c6",
			"caption": "Cantina · Un tinto o un buen latte para bajar la tusa.",
		},
		{
			"chapter_tag": "CAPÍTULOS V – VII",
			"heading": "Dúo con Ronald, parcial y gym",
			"body": "Frente a Juls y Miguel, Carito no estuvo sola: Ronald apareció para hacer dúo en relevo y abrirse paso entre cartas y discursos. Luego tocó aprobar el exigente ojo del profe Fabián y aguantar la serie pesada de Santiago en el gimnasio.\n\nPara cuando salió del gym, Carito ya conocía de frente a casi todo el parche que antes solo existía en historias.",
			"stage_dir": "res://assets/stages/juls_campus",
			"rival_id": "c2",
			"caption": "Carito y Ronald haciendo dúo frente a Juls y Miguel.",
		},
		{
			"chapter_tag": "EPÍLOGO · CAP. VIII",
			"heading": "Llaves entregadas en dúo final",
			"body": "En la Mesa Final por fin alcanzó a Abner y le entregó las llaves entre risas. Pero antes de poder marcharse, Cristian y Borrego —los dos que faltaban por ponerlos a prueba— los retaron a un último combate en pareja.\n\nCarito y Abner pelearon hombro a hombro, sellaron la victoria con un abrazo y volvieron por fin a casa con todo el parche ya presentado.",
			"stage_dir": "res://assets/stages/mesa_final",
			"rival_id": "c7",
			"caption": "Mesa Final · Carito y Abner frente a Cristian y Borrego.",
		},
	]
	return b
