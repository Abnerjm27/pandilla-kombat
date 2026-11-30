class_name StoryBookJuls
extends RefCounted
## Cuento ilustrado de Juls (c2).


static func build() -> StoryBookData:
	var b := StoryBookData.new()
	b.id = "c2"
	b.title = "El 16 antes del Parcial"
	b.subtitle = "Crónica de Juls"
	b.hook = "Convencido de que su 16 nunca falla, Juls apostó con Aldana antes del parcial, jugó una mano con Abner, enfrentó el genio del Negro y se midió sin IA frente a Cristian."
	b.cover_color = Color("1f1235")
	b.spine_color = Color("11081f")
	b.accent_color = Color("c77dff")
	b.pages = [
		{
			"chapter_tag": "CAPÍTULOS I – II",
			"heading": "Apuesta cruzada y mano de 21",
			"body": "Mientras Aldana prendía la moto confiando en su velocidad, Juls apostaba a que su frialdad con las cartas lo llevaría primero. En el camino se topó con Abner en el casino y cerraron un duelo rápido de 21 antes de seguir la noche.\n\nCon la baraja caliente, Juls salió hacia la cancha.",
			"stage_dir": "res://assets/stages/story_abner_cap6",
			"rival_id": "c1",
			"caption": "Casino · Ni el código frena una buena mano.",
		},
		{
			"chapter_tag": "CAPÍTULOS III – IV",
			"heading": "Sin suerte ante Cristian",
			"body": "En la cancha intentó bajarle el estrés al Negro a su manera, y luego subió confiado donde el profe Cristian—quien le quitó las cartas de la mesa y le soltó un parcial sorpresa completamente sin IA.\n\nDemostrando que también tenía cabeza fría, Juls pasó al duelo final.",
			"stage_dir": "res://assets/stages/profe_domain",
			"rival_id": "c7",
			"caption": "Parcial sin IA bajo la mirada de Cristian.",
		},
		{
			"chapter_tag": "EPÍLOGO · CAP. V",
			"heading": "21 perfecto en la Mesa Final",
			"body": "Juls y Aldana dejaron la rivalidad a un lado y formaron dúo frente a Cristian y Fabián en la Mesa Final. Entre cartas luminosas y piques certeros, sellaron el semestre con victoria.\n\nAl final, los tres amigos terminaron riéndose juntos del caos de la noche.",
			"stage_dir": "res://assets/stages/mesa_final",
			"rival_id": "c7",
			"caption": "Mesa Final · Juls y Aldana frente a ambos profes.",
		},
	]
	return b
