class_name Roster
extends RefCounted
## Plantel de amigos. Cambia los nombres/colores aquí (o migra a .tres) cuando tengas los datos reales.
## Cada personaje tiene su propia Expansión de Dominio (escenario + combo + mejora) y su Fatality.

static var _cache: Array = []


static func get_all() -> Array:
	if _cache.is_empty():
		_cache = [_c1(), _c2(), _c3(), _c4(), _c5(), _c6(), _c7(), _c8(), _c9(), _c10(), _c11(), _c12(), _c13(), _c14(), _c15(), _c16(), _c17(), _c18(), _c19(), _c20()]
	return _cache


static func get_story_roster() -> Array:
	var out: Array = []
	for c in get_all():
		if not c.exclude_from_story:
			out.append(c)
	return out


static func by_id(id: String) -> CharacterData:
	for c in get_all():
		if c.id == id:
			return c
	return get_all()[0]


static func _mv(key: String, dmg: float, st: int, ac: int, rc: int, hs: int, bs: int, kb: float,
		launch: float, size: Vector2, off: Vector2, lunge: float = 0.0, meter: float = 6.0) -> AttackData:
	var a := AttackData.new()
	a.key = key
	a.damage = dmg
	a.startup = st
	a.active = ac
	a.recovery = rc
	a.hitstun = hs
	a.blockstun = bs
	a.knockback = kb
	a.launch = launch
	a.size = size
	a.offset = off
	a.lunge = lunge
	a.meter = meter
	return a


## speedf: <1 más rápido, >1 más lento. dmgf: multiplicador de daño. reach: multiplicador de alcance.
static func _moves(speedf: float, dmgf: float, reach: float) -> Dictionary:
	var base := [
		_mv("l1", 30, 4, 3, 8, 18, 10, 120, 0, Vector2(70, 40), Vector2(65, -120)),
		_mv("l2", 35, 5, 3, 9, 20, 11, 140, 0, Vector2(75, 40), Vector2(70, -110)),
		_mv("l3", 50, 6, 4, 14, 24, 12, 320, 0, Vector2(85, 50), Vector2(75, -115)),
		_mv("heavy", 90, 12, 4, 22, 30, 16, 500, 350, Vector2(95, 60), Vector2(80, -120)),
		_mv("sweep", 60, 9, 4, 20, 30, 14, 100, 600, Vector2(115, 40), Vector2(80, -25)),
		_mv("air", 55, 7, 8, 8, 22, 12, 250, 0, Vector2(80, 70), Vector2(60, -90)),
		_mv("sa", 70, 10, 4, 18, 28, 14, 400, 0, Vector2(90, 60), Vector2(75, -110), 650.0),
		_mv("sb", 130, 14, 6, 28, 34, 18, 650, 700, Vector2(110, 70), Vector2(85, -110), 1050.0, 12.0),
	]
	var out := {}
	for a in base:
		a.startup = maxi(2, roundi(a.startup * speedf))
		a.recovery = maxi(4, roundi(a.recovery * speedf))
		a.damage = roundf(a.damage * dmgf * 0.85)
		a.size.x *= reach
		a.offset.x *= reach
		out[a.key] = a
	var gb := _mv("guard_break", 45, 18, 4, 22, 34, 0, 180, 0, Vector2(105, 65), Vector2(85, -115), 260.0, 8.0)
	gb.startup = maxi(14, roundi(gb.startup * speedf))
	gb.recovery = maxi(16, roundi(gb.recovery * speedf))
	gb.damage = roundf(gb.damage * dmgf * 0.85)
	gb.size.x *= reach
	gb.offset.x *= reach
	gb.unblockable = true
	gb.guard_damage = 100.0
	out["guard_break"] = gb
	return out


static func _dcombo(names: Array, base: float, finisher: float) -> Array:
	var arr := []
	for i in names.size():
		arr.append({"name": names[i], "dmg": roundf((finisher if i == names.size() - 1 else base) * 0.65)})
	return arr


static func _make(id: String, nm: String, col: Color, acc: Color, hp: float, walk: float,
		speedf: float, dmgf: float, reach: float, fat: String, dom: Dictionary) -> CharacterData:
	var d := CharacterData.new()
	d.id = id
	d.display_name = nm
	d.color = col
	d.accent = acc
	d.max_hp = roundf(hp * 1.40)
	d.walk_speed = walk
	d.moves = _moves(speedf, dmgf, reach)
	d.fatality_name = fat
	d.domain = dom
	return d



## Abner: rápido, hacker, de largo alcance, con teletransporte y especial de café.
##   Proyectil ligero (sa):      Especial               -> "print('hola')"
##   Proyectil pesado (sb):      ↓ ↘ → + Especial       -> "sudo rm -rf /"
##   Teletransporte (tp):        ↓ ↓ + Especial         -> 0 y 1 verdes, reaparece detrás del rival
##   Espresso (sc):              ↓ ↙ ← + Especial       -> cura un poco y +25% de velocidad 6 s
static func _c1() -> CharacterData:
	var d := _make("c1", "Abner", Color("1b2a44"), Color("f2b632"), 1000.0, 392.0, 0.81, 1.00, 1.04,
		"Fork Bomb", {
			"name": "Root Access", "tagline": "Permiso concedido. Sin escapatoria.",
			"duration": 12.0, "dmg_mult": 1.55, "speed_mult": 1.38,
			"combo": _dcombo(["sudo", "git push -f", "SELECT *", "chmod 777", "ping -t", "kill -9",
				"DROP TABLE", "sudo rm -rf /"], 27.0, 108.0),
			"palette": {"shape": "matrix", "layers": "res://assets/stages/root_access", "sky_top": Color("000a03"), "sky_bot": Color("03300f"),
				"far": Color("04210d"), "mid": Color("03170a"), "near": Color("020f06"),
				"floor": Color("010a04"), "accent": Color("33ff73")}})
	d.fatality_style = "fork_bomb"
	d.sprite_dir = "abner"
	d.intro_line = "Listo el código. Que empiece el combate."
	d.intro_vs = {
		"c2": "Juls, ni con todas tus cartas me vas a enredar hoy.",
		"c3": "David, baja la moto que aquí se gana a punta de lógica.",
		"c4": "Miguel, mucho verbo... veamos si te corre el código.",
		"c5": "Negro, respira que apenas vamos en el primer round.",
		"c6": "El Virgen, deja el celular antes de que te cierre el programa.",
		"c7": "Profe, ¡el código ya corre sin un solo error!",
		"c8": "Amor... ¿en serio me vas a tirar un michi?",
		"c9": "Ronald, mucho moonwalk... pero hoy te falta código.",
		"c10": "Profe Fabian, la IA ayuda... pero yo sí entiendo el código.",
		"c11": "Santiago, mucho gimnasio y Corvette, pero hoy te gano con lógica.",
		"c12": "Borrego, deja tanta pereza que toca entregar el trabajo ya.",
		"c13": "Wilson, buen parche y todo... pero deja el afán mientras compilo esto.",
		"c14": "Sergio, mucho estilo gótico neón... pero hoy te desconecto el ecualizador.",
		"c15": "Miss, hoy le sustento todo... ¡hasta en inglés si toca!",
		"c16": "Rrota, baja ese frío que me congelas el teclado.",
		"c17": "El Parcial, ni con ese reloj de arena nos vas a rajar hoy.",
		"c18": "El Bug, saca ese NullPointer de mi repo que voy con git revert.",
		"c19": "Entrega Final... ya tengo el ZIP listo, ¡no me cierres a las 23:59!",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 10
	sa.active = 1
	sa.recovery = 20
	sa.proj_speed = 700.0
	sa.proj_text = "print('hola')"
	sa.size = Vector2(190, 44)
	sa.offset = Vector2(0, -115)
	sa.knockback = 300.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 120.0
	sb.startup = 16
	sb.active = 1
	sb.recovery = 30
	sb.proj_speed = 1100.0
	sb.proj_text = "sudo rm -rf /"
	sb.size = Vector2(260, 80)
	sb.offset = Vector2(0, -115)
	sb.launch = 650.0
	sb.lunge = 0.0
	var sc := _mv("sc", 0, 14, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "coffee"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 24, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "coldbrew"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d




static func _c1_old() -> CharacterData:
	return _make("c1", "Abner", Color("1b2a44"), Color("f2b632"), 950.0, 400.0, 0.8, 0.9, 1.0,
		"Mil Cortes", {
			"name": "Tormenta Carmesí", "tagline": "Nadie escapa a la velocidad",
			"duration": 10.0, "dmg_mult": 1.4, "speed_mult": 1.35,
			"combo": _dcombo(["¡ZAS!", "¡ZAS!", "¡ZAS!", "¡ZAS!", "¡ZAS!", "¡ZAS!", "¡ZAS!", "¡MIL CORTES!"], 22.0, 70.0),
			"palette": {"shape": "spikes", "sky_top": Color("2b0008"), "sky_bot": Color("8a0f1f"),
				"far": Color("5c0a14"), "mid": Color("3d0610"), "near": Color("24030a"),
				"floor": Color("1a0207"), "accent": Color("ff4d5e")}})


## Juls: peleador táctico con baraja de póker, calculador y veloz.
##   Proyectil ligero (sa):      Especial               -> "Ráfaga de Dealer" (3 naipes giratorios en abanico)
##   Proyectil pesado (sb):      ↓ ↘ → + Especial       -> "Maldita Suma" (Abanico de 6 cartas que suman 16)
##   Pide Carta (sc):            ↓ ↙ ← + Especial       -> "Pide Carta" ([10♠]+[6♥]=16, entra en tilt +40% daño)
##   Deck Cut (sd):              ← ↙ ↓ + Especial       -> Trampa de naipes cortantes en el suelo
##   Teletransporte (tp):        ↓ ↓ + Especial         -> Se desintegra en cartas y reaparece detrás del rival
static func _c2() -> CharacterData:
	var d := _make("c2", "Juls", Color("18181c"), Color("e63946"), 1005.0, 385.0, 0.82, 1.01, 1.05,
		"52 Pick-Up", {
			"name": "Mesa Final", "tagline": "La casa nunca pierde... y a Juls siempre le suma 16.",
			"duration": 12.0, "dmg_mult": 1.56, "speed_mult": 1.38,
			"combo": _dcombo(["Barajar", "Apuesta Ciega", "El Flop", "El Turn", "El River", "All-In", "10 en mano... cae un 6...", "¡10 + 6 = 16! (BOOM)"], 27.0, 114.0),
			"palette": {"shape": "diamonds", "layers": "res://assets/stages/mesa_final", "sky_top": Color("1a0520"), "sky_bot": Color("420c54"),
				"far": Color("2b0838"), "mid": Color("1b0524"), "near": Color("120318"),
				"floor": Color("0b0210"), "accent": Color("e63946")}})
	d.fatality_style = "card_storm"
	d.sprite_dir = "juls"
	d.intro_line = "La casa nunca pierde... aunque siempre sume 16."
	d.intro_vs = {
		"c1": "Abner, ni tu código descifra mi siguiente carta.",
		"c3": "David, deja las fichas quietas que la mesa es mía.",
		"c4": "Miguel, buena labia... pero yo tengo póker.",
		"c5": "Negro, no te pongas morado que apenas estoy barajando.",
		"c6": "El Virgen, aquí no fiamos tragos... solo derrotas.",
		"c7": "Profe, hoy apuesto el semestre en una sola mano.",
		"c8": "Carito, ¿un café cargado mientras reparto?",
		"c9": "Ronald, ni bailando te escapas del Filo del 16.",
		"c10": "Fabian, ¿Corte del Vacío contra mi Filo del 16? Me gusta ese reto.",
		"c11": "Santiago, veamos si ese músculo aguanta la maldición del 16.",
		"c12": "Borrego, mucha mente tranquila, pero hoy te barajo el destino.",
		"c13": "Wilson, dices ir de frente, pero nadie lee mis cartas antes de que caigan.",
		"c14": "Sergio, ni tus ondas turquesas le ganan a una buena jugada.",
		"c15": "Miss, sorry... pero hoy la casa apuesta fuerte y en inglés.",
		"c16": "Rrota, muy frío y todo, pero aquí el 16 también quema.",
		"c17": "El Parcial, hoy apuesto el semestre entero a que saco 16 sobre 10.",
		"c18": "El Bug, tus pantallazos azules no ganan ni contra un 16 de mano.",
		"c19": "Entrega Final, ni con el reloj en 23:59 vas a apostar más fuerte que yo.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 22.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 780.0
	sa.proj_text = "[A♠]"
	sa.size = Vector2(56, 56)
	sa.offset = Vector2(0, -115)
	sa.knockback = 180.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 21.0
	sb.startup = 15
	sb.active = 1
	sb.recovery = 28
	sb.proj_speed = 980.0
	sb.proj_text = "[10♠]+[6♥]=16"
	sb.size = Vector2(56, 56)
	sb.offset = Vector2(0, -115)
	sb.launch = 520.0
	sb.lunge = 0.0
	var sc := _mv("sc", 0, 14, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "curse_16"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "card_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d




## David: "El Crupier Bilingüe" — rápido, táctico con fichas de póker y la moto en pique.
##   Proyectil ligero (sa):      H / P                  -> "ALL IN!" (ficha dorada veloz)
##   ¿Tienes moto? (sb):         → + H/P (o ↓ → + H/P)  -> Aparece la chica ("¿Tienes moto?") y lanza la moto en pique
##   House Rules (sc):           ← + H/P (o ↓ ← + H/P)  -> "House Rules" (cura + velocidad)
##   Split the Pot (sd):         ↓ + H/P                -> Trampa de fichas/cartas en el suelo
##   Teletransporte (tp):        ↓ ↓ + H/P              -> "Sleight of Hand" (reaparece detrás del rival)
static func _c3() -> CharacterData:
	var d := _make("c3", "David", Color("1d3557"), Color("ffd166"), 1005.0, 390.0, 0.82, 1.00, 1.04,
		"¡A Todo Pique!", {
			"name": "Fury of the Dealer", "tagline": "Se acabó la paciencia. ¡The house is FURIOUS!",
			"duration": 12.0, "dmg_mult": 1.55, "speed_mult": 1.38,
			"combo": _dcombo(["¡NO ME PROVOQUES!", "Double Down!", "¡MESA VOLTEADA!", "Checkmate!", "¡FURIA TOTAL!", "¿Tienes moto?", "¡A PURO PIQUE!"], 30.0, 122.0),
			"palette": {"shape": "spikes", "layers": "res://assets/stages/david_fury", "sky_top": Color("1f0204"), "sky_bot": Color("a3161b"),
				"far": Color("6b0b10"), "mid": Color("420609"), "near": Color("260305"),
				"floor": Color("160203"), "accent": Color("ffaa00")}})
	d.fatality_style = "moto_frenzy"
	d.sprite_dir = "david"
	d.intro_line = "¿Tienes moto... o prefieres irte caminando?"
	d.intro_vs = {
		"c1": "Abner, mucho teclado pero cero cilindraje.",
		"c2": "Juls, te apuesto las llaves a que no aguantas un pique.",
		"c4": "Miguel, a mí no me convences ni con tu novia.",
		"c5": "Negro, ¡escucha cómo ruge este motor!",
		"c6": "El Virgen, súbete atrás pero sin botar el trago.",
		"c7": "Profe, ¡me vine en moto para no llegar tarde al parcial!",
		"c8": "Carito, ¡un espresso doble para el pique!",
		"c9": "Ronald, ¡baila al ritmo del escape!",
		"c10": "Profe Fabian, ¿calculamos a qué velocidad pasa mi moto?",
		"c11": "Santiago, ¡tu Corvette naranja contra mi moto infernal!",
		"c12": "Borrego, ¿ese halo aguanta que le pase por encima en moto?",
		"c13": "Wilson, ¡el primero en llegar a la cima gana! Lástima que yo traje moto.",
		"c14": "Sergio, sube el volumen que hoy te paso por encima a todo pique.",
		"c15": "Miss English! Watch out que hoy vine con moto y en inglés.",
		"c16": "Rrota, traes hielo y yo traigo llantas calientes.",
		"c17": "El Parcial, ¡ni pienses que ese bolígrafo rojo me alcanza en moto!",
		"c18": "El Bug, acelero más rápido que tu bucle infinito en producción.",
		"c19": "Entrega Final, subo ese archivo en moto antes de que marque 00:00.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 22.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 760.0
	sa.proj_text = "ALL IN!"
	sa.size = Vector2(96, 48)
	sa.offset = Vector2(0, -115)
	sa.knockback = 240.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 15
	sb.active = 1
	sb.recovery = 26
	sb.proj_speed = 860.0
	sb.proj_text = "¡PIQUE!"
	sb.size = Vector2(118, 86)
	sb.offset = Vector2(0, -82)
	sb.knockback = 380.0
	sb.launch = 340.0
	sb.lunge = 0.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "rage_buff"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "chip_mine"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d




## Miguel: carismático, elocuente y luchador en dúo con su novia ("Amor").
##   Proyectil ligero (sa):      H / P                  -> "Puro Verbo" (onda de diálogo)
##   Combo Dúo (sb):             → + H/P (o ↓ → + H/P)  -> "¡Amor, Míralo!" (Amor aparece y golpea en conjunto)
##   Convencimiento (sc):        ← + H/P (o ↓ ← + H/P)  -> "Poder de Convencimiento" (cura + buff + medidor)
##   Emboscada (sd):             ↓ + H/P                -> "Emboscada de Pareja" (Amor sale del suelo)
##   Teletransporte (tp):        ↓ ↓ + H/P              -> "Cambio de Escena" (aparece detrás del rival)
static func _c4() -> CharacterData:
	var d := _make("c4", "Miguel", Color("1d4ed8"), Color("ffd166"), 1005.0, 382.0, 0.83, 1.00, 1.04,
		"Discurso Final", {
			"name": "La Última Palabra", "tagline": "Nadie le gana una discusión... menos los dos juntos.",
			"duration": 12.0, "dmg_mult": 1.55, "speed_mult": 1.37,
			"combo": _dcombo(["¡Escúchame!", "Punto 1...", "¡Amor, míralo!", "Sin excusas", "¡A dos voces!", "¡CASO CERRADO!"], 34.0, 130.0),
			"palette": {"shape": "pillars", "layers": "res://assets/stages/miguel_debate", "sky_top": Color("07102a"), "sky_bot": Color("1b3b8b"),
				"far": Color("132966"), "mid": Color("0d1c47"), "near": Color("08112e"),
				"floor": Color("050b1f"), "accent": Color("ffd166")}})
	d.fatality_style = "duo_speech"
	d.sprite_dir = "miguel"
	d.intro_line = "Hablemos claro... hoy pierdes."
	d.intro_vs = {
		"c1": "Abner, te voy a debatir hasta la última línea de código.",
		"c2": "Juls, tus cartas no valen contra un buen argumento.",
		"c3": "Amor, mira al de la moto.",
		"c5": "Respira hondo, que esto va a ser rápido.",
		"c6": "El Virgen, deja la tusa y concéntrate en el combate.",
		"c7": "Profe, ¡le sustento el proyecto de palabra!",
		"c8": "Carito, ¡Amor dice que le des suave con el café!",
		"c9": "Ronald, buen baile, pero aquí gana el argumento.",
		"c10": "Profe Fabian, muy buenas clases, pero aquí gana el que habla mejor.",
		"c11": "Santiago, la fuerza bruta no vence a un buen argumento.",
		"c12": "Borrego, eres brillante, pero hoy te gana quien sí se mueve.",
		"c13": "Wilson, qué actitud tan directa... tranquilo, que hoy te gano sonriendo.",
		"c14": "Sergio, muy serio con esas gafas... pero aquí se gana hablando claro.",
		"c15": "Miss, excuse me! Hoy Amor y yo le debatimos hasta en inglés.",
		"c16": "Rrota, con un par de argumentos te derrito ese cero absoluto.",
		"c17": "El Parcial, aquí no se reprueba con argumentos sólidos y labia.",
		"c18": "El Bug, hasta un Kernel Panic se rinde ante un buen discurso.",
		"c19": "Entrega Final, dame cinco minutos de prórroga y te convenzo con hechos.",
		"c20": "Astrid... ¿segura que quieres pelear conmigo? ¡Luego no digas que no te avisé!",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 760.0
	sa.proj_text = "¡ESCÚCHAME!"
	sa.size = Vector2(165, 48)
	sa.offset = Vector2(0, -115)
	sa.knockback = 260.0
	var sb := _mv("sb", 118, 11, 5, 22, 32, 16, 480, 560, Vector2(150, 85), Vector2(95, -110), 420.0, 12.0)
	sb.effect = "amor_combo"
	d.moves["sb"] = sb
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "eloquence_buff"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "amor_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d




## Negro: enojón, futbolero y cómico ("¡Se fue la luz!" + "¡YA ME ESTRESÉ!").
##   Proyectil ligero (sa):      H / P                  -> "¡BALONAZO!" (balón morado en llamas)
##   Ráfaga Futbolera (sb):      → + H/P (o ↓ → + H/P)  -> "¡HAT-TRICK DE RABIA!" (3 balones morados)
##   Estrés Máximo (sc):         ← + H/P (o ↓ ← + H/P)  -> "¡YA ME ESTRESÉ!" (se pone morado + +35% DMG)
##   Trampa de Falta (sd):       ↓ + H/P                -> "¡TARJETA ROJA!" (cono + tarjeta en el suelo)
##   Teletransporte (tp):        ↓ ↓ + H/P              -> "¡Se fue la luz!" (apagón + reflector atrás)
static func _c5() -> CharacterData:
	var d := _make("c5", "Negro", Color("9333ea"), Color("e879f9"), 1015.0, 372.0, 0.85, 1.01, 1.05,
		"¡Tiro Libre al Arco!", {
			"name": "¡YA ME ESTRESÉ!", "tagline": "Pausa incómoda... ¡y se pone morado a balonazos!",
			"duration": 12.0, "dmg_mult": 1.55, "speed_mult": 1.36,
			"combo": _dcombo(["...", "¡YA ME ESTRESÉ!", "¡BALONAZO!", "¡CHILENA!", "¡TARJETA ROJA!", "¡GOLAZO!"], 34.0, 132.0),
			"palette": {"shape": "circles", "layers": "res://assets/stages/negro_stress", "sky_top": Color("18052e"), "sky_bot": Color("5b21b6"),
				"far": Color("3b0764"), "mid": Color("240b42"), "near": Color("140529"),
				"floor": Color("142e1b"), "accent": Color("e879f9")}})
	d.fatality_style = "soccer_frenzy"
	d.sprite_dir = "negro"
	d.intro_line = "Ojalá no me hagan estresar hoy..."
	d.intro_vs = {
		"c1": "¡Mucho código y poco fútbol!",
		"c2": "¡Deja de sacar ese 16 que ya me estresé!",
		"c3": "¡Deja el ruido de esa moto que me estreso!",
		"c4": "¡Miguel, deja tanta habladera y juega!",
		"c6": "¡El Virgen, suelta esa botella que esto es cancha!",
		"c7": "¡Profe, otro parcial sorpresa y me pongo morado!",
		"c8": "¡Carito, no me sueltes los gatos que me estreso!",
		"c9": "¡Ronald, apaga esa música disco que me estreso!",
		"c10": "Profe Fabian, ¿cómo está tan relajado con tanta matemática?",
		"c11": "Santiago, ¡deja de entrenar un segundo que me estresas!",
		"c12": "Borrego, ¿cómo puedes estar tan tranquilo mientras todo arde?",
		"c13": "Wilson, al fin alguien que va de frente sin rodeos. ¡Vamos a darle duro!",
		"c14": "¡Sergio, baja esa música turquesa que ya me estresaste!",
		"c15": "¡Miss, no me saque pop quiz ahora que apenas estoy calentando!",
		"c16": "Rrota, qué envidia esa calma tuya... ¡y qué frío hace!",
		"c17": "¡Ay no, otro parcial sorpresa! ¡Sálvame estrés morado!",
		"c18": "¡Viernes 5 PM y salió otro bug en producción! ¡Me va a dar algo!",
		"c19": "¡23:59 y el PDF pesa 101 MB! ¡El servidor no me carga!",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 56.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 760.0
	sa.proj_text = "¡BALONAZO!"
	sa.size = Vector2(72, 64)
	sa.offset = Vector2(0, -108)
	sa.knockback = 280.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 40.0
	sb.startup = 11
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 780.0
	sb.proj_text = "¡HAT-TRICK!"
	sb.size = Vector2(70, 62)
	sb.offset = Vector2(0, -108)
	sb.knockback = 310.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "stress_buff"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "redcard_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d




## El Virgen (c6): estilo Drunken Master, recarga viendo el celular, botellazos y tanque en dominio.
##   Proyectil ligero (sa):      H / P                  -> "¡Botellazo!" (botella giratoria verde)
##   Ronda de Tragos (sb):       → + H/P (o ↓ → + H/P)  -> "¡Ronda de Tragos!" (3 botellas en abanico)
##   Celular y Tusa (sc):        ← + H/P (o ↓ ← + H/P)  -> "¡Qué lindas... pero por qué no me aman!" (+medidor, +HP, +35% DMG)
##   Visto ✓✓ y Charco (sd):     ↓ + H/P                -> Trampa de licor y "Visto ✓✓" que frena al rival
##   Teletransporte (tp):        ↓ ↓ + H/P              -> "¡Laguna Mental!" (mareado detrás del rival)
##   Dominio:                    +45% DMG y -15% daño recibido, pero más lento (0.78×) y puntería borracha.
static func _c6() -> CharacterData:
	var d := _make("c6", "El Virgen", Color("7c3aed"), Color("f59e0b"), 1020.0, 368.0, 0.86, 1.00, 1.04,
		"¡Me Tiemblan Las Piernas!", {
			"name": "¡¿Por Qué No Me Quieren?!", "tagline": "Se tomó el trago... ¡más duro y aguantador, pero más lento y chueco!",
			"duration": 12.0, "dmg_mult": 1.54, "speed_mult": 0.82,
			"combo": _dcombo(["*Ve el celular*", "*Toma un trago*", "¡¿POR QUÉ NO ME QUIEREN?!", "¡BOTELLAZO!", "¡OTRO TRAGO!", "¡PA' LA CASA!"], 34.0, 134.0),
			"palette": {"shape": "circles", "layers": "res://assets/stages/cetina_cantina", "sky_top": Color("1a0628"), "sky_bot": Color("4c1d95"),
				"far": Color("3b0764"), "mid": Color("2a0a3d"), "near": Color("180524"),
				"floor": Color("1b1008"), "accent": Color("f59e0b")}})
	d.fatality_style = "drunk_frenzy"
	d.sprite_dir = "cetina"
	d.intro_line = "¡Qué lindas... pero por qué no me aman!"
	d.intro_vs = {
		"c1": "Abner, dame otro código... pero en botella.",
		"c2": "Juls, hoy me tomo hasta el 16.",
		"c3": "David, ¿tienes moto pa' llevarme a tomar?",
		"c4": "Miguel, tú sí tienes novia... ¡qué envidia!",
		"c5": "Negro, no te estreses y tómate un trago conmigo.",
		"c7": "Profe, ¡no me deje en habilitación por favor!",
		"c8": "Carito, dame un tinto bien cargado pa' la tusa.",
		"c9": "Ronald, pon una de despecho pa' bailar la tusa.",
		"c10": "Profe Fabian, ¡hoy pasamos web y cálculo con un traguito!",
		"c11": "Santiago, ¿cambiamos ese pre-entreno por una fría?",
		"c12": "Borrego, un trago y se te quita hasta la pereza celestial.",
		"c13": "Wilson, tanto senderismo y agua... tómate un traguito mejor antes de pelear.",
		"c14": "Sergio, préstame esa playlist sad... pero que traiga aguardiente.",
		"c15": "Miss, hoy sí aprendo inglés... ¡pero después de este brindis!",
		"c16": "Rrota, préstame ese hielo para enfriar el trago pues.",
		"c17": "El Parcial, ¿cómo que examen hoy si todavía tengo guayabo?",
		"c18": "El Bug, ese error 404 parece mi cuenta bancaria después de la rumba.",
		"c19": "Entrega Final, mañana domingo sí la mando... ¿cómo que era hoy?",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 56.0
	sa.startup = 10
	sa.active = 1
	sa.recovery = 19
	sa.proj_speed = 730.0
	sa.proj_text = "¡BOTELLAZO!"
	sa.size = Vector2(54, 54)
	sa.offset = Vector2(0, -110)
	sa.knockback = 280.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 39.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 25
	sb.proj_speed = 740.0
	sb.proj_text = "¡SALUD!"
	sb.size = Vector2(54, 54)
	sb.offset = Vector2(0, -110)
	sb.knockback = 310.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 14, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "phone_recharge"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "visto_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d




## Cristian ("El Profe · Jefe Final"): carismático, divertido y exigente.
##   Proyectil ligero (sa):      H / P                  -> "¡Build Failed!" (shuriken de error </>)
##   Ráfaga de Rúbrica (sb):     → + H/P (o ↓ → + H/P)  -> "¡Nota 0.0!" (3 shurikens de código en abanico)
##   Un Sorbo y Sigan (sc):      ← + H/P (o ↓ ← + H/P)  -> Toma de su termo negro 🤙 (+HP, +medidor, Modo Exigente)
##   Parcial Sorpresa (sd):      ↓ + H/P                -> Sello QUIZ en el suelo que detona y ralentiza
##   Teletransporte (tp):        ↓ ↓ + H/P              -> "Revisión de Código" (Hiraishin dorado/azul detrás)
##   Dominio:                    "SUSTENTACIÓN FINAL" — transformación Goku/Naruto (profe_domain), +45% DMG y +25% velocidad.
static func _c7() -> CharacterData:
	var d := _make("c7", "Cristian", Color("1d4ed8"), Color("fbbf24"), 1020.0, 372.0, 0.85, 1.02, 1.05,
		"¡Nos Vemos en Habilitación!", {
			"name": "SUSTENTACIÓN FINAL", "tagline": "Modo Exigente + Ki Saiyajin y Chakra Sabio: ¡explícame esa línea!",
			"duration": 12.0, "dmg_mult": 1.55, "speed_mult": 1.32,
			"combo": _dcombo(["¡Explícame esa línea!", "¿Y las pruebas unitarias?", "¡Faltó el punto y coma!", "¡Revisión de código!", "¡APLAZADO!"], 40.0, 140.0),
			"palette": {"shape": "circles", "layers": "res://assets/stages/profe_domain", "sky_top": Color("07102a"), "sky_bot": Color("1e3a8a"),
				"far": Color("172554"), "mid": Color("0f172a"), "near": Color("080d1a"),
				"floor": Color("111827"), "accent": Color("fbbf24")}})
	d.fatality_style = "profe_fail"
	d.sprite_dir = "profe"
	d.intro_line = "Abran el editor... hoy hay parcial sorpresa."
	d.intro_vs = {
		"c1": "Abner, ¿y el código sin IA dónde está?",
		"c2": "Juls, esto no es póker... ¡susténtame el código!",
		"c3": "David, baja la moto y entrega el taller.",
		"c4": "Miguel, hablas muy bonito... pero ¿dónde está el proyecto?",
		"c5": "Negro, no te estreses que apenas es el primer quiz.",
		"c6": "El Virgen, deja el celular que ya voy a cerrar la plataforma.",
		"c8": "Carito, veamos si ese latte art pasa mis pruebas.",
		"c9": "Ronald, ¿esto es sustentación o discoteca de los 80?",
		"c10": "Fabian, ¡veamos esa página web y ese Corte del Vacío en vivo!",
		"c11": "Santiago, ¡buen PR en el gym, ahora demuestra lógica aquí!",
		"c12": "Borrego, tienes el talento de sobra... ¡demuéstralo en vivo!",
		"c13": "Wilson, me gusta esa energía directa... ¡veamos qué tal tu defensa!",
		"c14": "Sergio, quítate los audífonos imaginarios que hoy toca sustentación.",
		"c15": "Colega de Inglés, ¡hoy mezclamos algoritmos con verbos irregulares!",
		"c16": "Rrota, silencio absoluto en clase y lógica fría — ¡excelente!",
		"c17": "El Parcial, calma: el verdadero jefe del examen en clase soy yo.",
		"c18": "El Bug, ¿quién subió código sin probar? Hoy depuramos a punta de golpes.",
		"c19": "Entrega Final, la fecha estaba en el sílabo desde el primer día de clase.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 56.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 860.0
	sa.proj_text = "BUILD FAILED"
	sa.size = Vector2(56, 56)
	sa.offset = Vector2(0, -110)
	sa.knockback = 280.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 40.0
	sb.startup = 11
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 840.0
	sb.proj_text = "0.0!"
	sb.size = Vector2(54, 54)
	sb.offset = Vector2(0, -110)
	sb.knockback = 310.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "profe_coffee"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "quiz_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## Carito: barista felina rápida y técnica, con gatito que araña, arte latte y Transformación Gatuna.
##   Proyectil ligero (sa):      H / P                  -> "Zarpazo Latte" (onda de espuma felina)
##   Proyectil pesado (sb):      → + H/P (o ↓ → + H/P)  -> "¡Triple Espresso + Garra!" (proyectil felino pesado)
##   Arte Latte Perfecto (sc):   ← + H/P (o ↓ ← + H/P)  -> Toma su taza de arte latte (+70 HP, +25% vel 6s)
##   ¡Michi al Ataque! (sd):     ↓ + H/P                -> Invoca un gatito negro en el suelo que salta y araña
##   Teletransporte (tp):        ↓ ↓ + H/P              -> "Paso Felino" (reaparece detrás entre vapor y patitas)
##   Dominio:                    "Santuario Neko-Barista" — Transformación Gatuna (carito_domain), +42% DMG y +32% vel.
static func _c8() -> CharacterData:
	var d := _make("c8", "Carito", Color("3b2314"), Color("ff8fab"), 1000.0, 392.0, 0.81, 1.01, 1.04,
		"Nueve Vidas en Taza", {
			"name": "Santuario Neko-Barista", "tagline": "Hoy el menú es espresso doble y nueve vidas.",
			"duration": 12.0, "dmg_mult": 1.56, "speed_mult": 1.39,
			"combo": _dcombo(["Molienda Fina", "Prensa Francesa", "Vapor a Presión", "Maullido Supersónico",
				"Lluvia de Granos", "Manada de Michis", "Arte Latte Supremo", "¡Cuenta Pagada con Propina!"], 27.0, 108.0),
			"palette": {"shape": "circles", "layers": "res://assets/stages/carito_domain", "sky_top": Color("1a0a18"), "sky_bot": Color("4c1d45"),
				"far": Color("2b1228"), "mid": Color("1f0d1c"), "near": Color("120710"),
				"floor": Color("1c0f0a"), "accent": Color("ff8fab")}})
	d.fatality_style = "cat_barista"
	d.sprite_dir = "carito"
	d.intro_line = "¿Un espresso doble... o nueve vidas?"
	d.intro_vs = {
		"c1": "Amor, hoy te toca perder contra la barista.",
		"c2": "Juls, ni con todas tus cartas le ganas a mis michis.",
		"c3": "David, ¡baja esa moto que asustas a los gatos!",
		"c4": "Miguel, ¡ni con discursos te salvas de un arañazo!",
		"c5": "Negro, tómate un latte y deja de estresarte.",
		"c6": "El Virgen, deja esa cerveza y tómate un buen latte.",
		"c7": "Profe, ¡este proyecto sí tiene arte latte 5.0!",
		"c9": "Ronald, ¡música disco con un buen latte suena brutal!",
		"c10": "Profe Fabian, ¿un café tranquilo mientras revisamos variables?",
		"c11": "Santiago, ¡te preparo un espresso doble antes de tu serie!",
		"c12": "Borrego, ¡tómate este café bien cargado para despertar esas alas!",
		"c13": "Wilson, qué ánimo tan chévere traes hoy... ¡tómate un café mientras subes!",
		"c14": "Sergio, qué pinta tan aesthetic... ¿te provoca un espresso neón?",
		"c15": "Miss, ¡tómese un tinto bien cargado antes de empezar el pop quiz!",
		"c16": "Rrota, ¿hoy prefieres granizado de café o espresso caliente?",
		"c17": "El Parcial, ¿un espresso doble mientras nos calificas suavecito?",
		"c18": "El Bug, ni con tres cafés arreglas ese código en viernes por la tarde.",
		"c19": "Entrega Final, un espresso doble y subimos ese proyecto antes de medianoche.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 19
	sa.proj_speed = 740.0
	sa.proj_text = "¡ZARPAZO LATTE!"
	sa.size = Vector2(70, 58)
	sa.offset = Vector2(0, -110)
	sa.knockback = 280.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 25
	sb.proj_speed = 820.0
	sb.proj_text = "¡NEKO LATTE!"
	sb.size = Vector2(96, 82)
	sb.offset = Vector2(0, -110)
	sb.knockback = 420.0
	sb.launch = 620.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "coffee_cat"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "michi_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d




## Ronald ("El Rey del Flow / Disco 80s"): ágil bailarín urbano que se transforma en leyenda disco de los 80s.
##   Proyectil ligero (sa):      H / P                  -> "Onda Groove" (onda musical neón)
##   Proyectil pesado (sb):      → + H/P (o ↓ → + H/P)  -> "Bola Disco Láser" (bola giratoria con rayos)
##   Subir el Beat (sc):         ← + H/P (o ↓ ← + H/P)  -> Cura +65 HP, +28% velocidad 6s y activa RonaldAura
##   Pista Electrizante (sd):    ↓ + H/P                -> Baldosa luminosa 80s en el suelo que lanza al rival
##   Teletransporte (tp):        ↓ ↓ + H/P              -> "Moonwalk Warp" (reaparece detrás al ritmo)
##   Dominio:                    "Fiebre Disco 80s" — Transformación Bailarín 80s (ronald_domain), +44% DMG y +36% vel.
static func _c9() -> CharacterData:
	var d := _make("c9", "Ronald", Color("0891b2"), Color("22d3ee"), 995.0, 392.0, 0.81, 1.00, 1.03,
		"Último Baile Mortal", {
			"name": "Fiebre Disco 80s", "tagline": "Luces neón, bola disco y el mejor paso de los 80.",
			"duration": 12.0, "dmg_mult": 1.55, "speed_mult": 1.40,
			"combo": _dcombo(["Toprock", "Moonwalk", "Giro 360°", "Windmill",
				"Flare Kick", "Fiebre Disco", "Rayo Láser", "¡FINAL DEL SHOW!"], 27.0, 108.0),
			"palette": {"shape": "circles", "layers": "res://assets/stages/ronald_domain", "sky_top": Color("1a0536"), "sky_bot": Color("6b21a8"),
				"far": Color("3b0764"), "mid": Color("240b42"), "near": Color("140529"),
				"floor": Color("0f0720"), "accent": Color("22d3ee")}})
	d.fatality_style = "disco_fever"
	d.sprite_dir = "ronald"
	d.intro_line = "¡Sube el volumen que empezó la fiesta!"
	d.intro_vs = {
		"c1": "Abner, deja el código y tírate un paso.",
		"c2": "Juls, ni con tu Filo del 16 sigues este ritmo.",
		"c3": "David, baja de esa moto y baila.",
		"c4": "Miguel, menos discurso y más groove.",
		"c5": "Negro, relájate que con este beat se te quita el estrés.",
		"c6": "El Virgen, guarda esa botella que vamos a bailar.",
		"c7": "Profe, ¡este proyecto merece 5.0 en ritmo!",
		"c8": "Carito, ¡prepara un espresso que hoy bailamos toda la noche!",
		"c10": "Profe Fabian, ¿su Corte del Vacío aguanta el ritmo de los 80?",
		"c11": "Santiago, ¡baila al beat mientras levantas esas pesas!",
		"c12": "Borrego, ni modo de quedarse dormido con este temazo ochentoso.",
		"c13": "Wilson, deja el afán un segundo y disfruta el ritmo antes del KO.",
		"c14": "Sergio, buen ritmo synth... ¡veamos si bailas al compás de los 80!",
		"c15": "Miss, ¡subamos el beat en clase de inglés! Showtime!",
		"c16": "Rrota, este ritmo ochentoso derrite hasta un glaciar.",
		"c17": "El Parcial, ¡ponle pausa a ese reloj que apenas voy por la pregunta 1!",
		"c18": "El Bug, dale F5 al servidor que la fiesta sigue al ritmo disco.",
		"c19": "Entrega Final, a las 23:59 apenas empieza el solo de guitarra.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 760.0
	sa.proj_text = "¡ONDA GROOVE!"
	sa.size = Vector2(72, 60)
	sa.offset = Vector2(0, -110)
	sa.knockback = 270.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 840.0
	sb.proj_text = "¡BOLA DISCO!"
	sb.size = Vector2(96, 84)
	sb.offset = Vector2(0, -110)
	sb.knockback = 420.0
	sb.launch = 620.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "disco_beat"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "dance_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d



## Fabian ("El Relajado"): profe de desarrollo web y matemática computacional; enseña a usar IA dominando variables y arquitectura.
## Transformación: Forma Getsuga Tensho Final (Mugetsu).
static func _c10() -> CharacterData:
	var d := _make("c10", "Fabian", Color("0d9488"), Color("2dd4bf"), 1015.0, 385.0, 0.83, 1.01, 1.05,
		"Corte Final: Vacío", {
			"name": "Arquitectura Final: Vacío", "tagline": "Variables claras, lógica limpia y el tajo final del vacío.",
			"duration": 12.0, "dmg_mult": 1.56, "speed_mult": 1.37,
			"combo": _dcombo(["Variable Cero", "Grafo Limpio", "Refactor", "Dominio DOM",
				"Vector Propio", "Presión Oscura", "Tajo Final", "¡VACÍO TOTAL!"], 27.0, 110.0),
			"palette": {"shape": "grid", "layers": "res://assets/stages/fabian_domain", "sky_top": Color("070b14"), "sky_bot": Color("1e1b4b"),
				"far": Color("111827"), "mid": Color("0f172a"), "near": Color("090d16"),
				"floor": Color("060911"), "accent": Color("2dd4bf")}})
	d.fatality_style = "mugetsu_final"
	d.sprite_dir = "fabian"
	d.intro_line = "La IA ayuda, pero tú mandas en las variables y tu lógica."
	d.intro_vs = {
		"c1": "Abner, la IA acelera, pero mira siempre qué variables tocas.",
		"c2": "Juls, buena lógica... vamos a ordenar ese 16.",
		"c3": "David, antes de acelerar la moto revisa bien tu código.",
		"c4": "Miguel, buena idea... pero falta armar bien el programa.",
		"c5": "Negro, respira tranquilo; con código ordenado no hay estrés.",
		"c6": "El Virgen, dejar variables sueltas es como esa botella: siempre da error.",
		"c7": "Colega Cristian, hoy toca duelo de programación y cálculo.",
		"c8": "Carito, un buen café y una página bien hecha no fallan nunca.",
		"c9": "Ronald, buen ritmo... pero aquí manda la lógica.",
		"c11": "Santiago, mucha fuerza de gym... recuerda calcular bien las palancas.",
		"c12": "Borrego, mente brillante: usa la IA a favor sin quedarte dormido.",
		"c13": "Wilson, buen espíritu competitivo — ¡veamos qué tan firme pisas en la cumbre!",
		"c14": "Sergio, buen diseño visual... recuerda cuidar las variables del ecualizador.",
		"c15": "Miss, hoy los estudiantes practican lógica y speaking al tiempo.",
		"c16": "Rrota, buena sangre fría... perfecta para depurar sin estrés.",
		"c17": "El Parcial, veamos si tu rúbrica aguanta un análisis sin errores.",
		"c18": "El Bug, hoy sí encapsulo tus excepciones en un try-catch definitivo.",
		"c19": "Entrega Final, el commit quedó a las 23:58:59 — todo bajo control.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 860.0
	sa.proj_text = "¡NODO MATRIZ!"
	sa.size = Vector2(104, 72)
	sa.offset = Vector2(0, -112)
	sa.knockback = 310.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 120.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 980.0
	sb.proj_text = "¡TAJO DEL VACÍO!"
	sb.size = Vector2(138, 108)
	sb.offset = Vector2(0, -112)
	sb.knockback = 460.0
	sb.launch = 650.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 11, 1, 16, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "fabian_zen"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 10, 1, 18, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "var_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## Santiago ("El Titán del Hierro"): físico de gym, disco de 45 lb y transformación estilo Toji/Titán Desatado.
static func _c11() -> CharacterData:
	var d := _make("c11", "Santiago", Color("ea580c"), Color("fb923c"), 1020.0, 375.0, 0.85, 1.02, 1.05,
		"Impacto Sísmico: PR Máximo", {
			"name": "Templo del Hierro", "tagline": "Camisa rasgada, puro hierro y récord personal al límite.",
			"duration": 12.0, "dmg_mult": 1.56, "speed_mult": 1.34,
			"combo": _dcombo(["Calentamiento", "Press Titán", "Disco 45", "Drop Set",
				"Sin Camisa", "Furia Titán", "Récord Personal", "¡PR MÁXIMO!"], 27.0, 112.0),
			"palette": {"shape": "grid", "layers": "res://assets/stages/santiago_domain", "sky_top": Color("110805"), "sky_bot": Color("431407"),
				"far": Color("1c1917"), "mid": Color("292524"), "near": Color("0c0a09"),
				"floor": Color("09090b"), "accent": Color("fb923c")}})
	d.fatality_style = "titan_smash"
	d.sprite_dir = "santiago"
	d.intro_line = "No hay excusas: hoy rompemos el récord personal en la arena."
	d.intro_vs = {
		"c1": "Abner, suelta el teclado un rato y carga discos de 45 conmigo.",
		"c2": "Juls, tus cartas no pesan nada comparadas con mi barra.",
		"c3": "David, ¡el Corvette naranja le saca ventaja a cualquier moto!",
		"c4": "Miguel, menos labia y más repeticiones al fallo.",
		"c5": "Negro, ven al gym conmigo y se te quita todo ese estrés.",
		"c6": "El Virgen, deja la cerveza que hoy toca pierna pesada.",
		"c7": "Profe Cristian, ¡a prueba física también se gana el semestre!",
		"c8": "Carito, ese espresso cargado es el mejor pre-entreno.",
		"c9": "Ronald, pon ese beat bien duro que voy por PR máximo.",
		"c10": "Profe Fabian, el código manda, pero el músculo también empuja.",
		"c12": "Borrego, levántate de esa silla que hoy toca levantar fierro.",
		"c13": "Wilson, tú sí entrenas de verdad y sin excusas. ¡Que gane el más fuerte!",
		"c14": "Sergio, buen flow... pero hoy levantas más que cadenas plateadas.",
		"c15": "Miss, ¡no pain, no gain! Aprendimos bien esa frase en clase.",
		"c16": "Rrota, ni el cero absoluto frena estas piernas en el gym.",
		"c17": "El Parcial, hoy cargo este 0.0 en press banca hasta volverlo 5.0.",
		"c18": "El Bug, tanta pantalla azul y cero fuerza física en los brazos.",
		"c19": "Entrega Final, con una espada de reloj no rompes ni la barra del gym.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 10
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 730.0
	sa.proj_text = "¡DISCO DE 45 LB!"
	sa.size = Vector2(76, 64)
	sa.offset = Vector2(0, -112)
	sa.knockback = 300.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 14
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 820.0
	sb.proj_text = "¡ONDA TITÁN!"
	sb.size = Vector2(100, 90)
	sb.offset = Vector2(0, -112)
	sb.knockback = 440.0
	sb.launch = 630.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "santiago_preworkout"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "gym_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## Borrego ("El Ángel Perezoso"): muy bueno y brillante aunque perezoso; alas compactas y transformación Serafín Dorado.
static func _c12() -> CharacterData:
	var d := _make("c12", "Borrego", Color("38bdf8"), Color("facc15"), 995.0, 388.0, 0.82, 1.00, 1.04,
		"Juicio del Descanso", {
			"name": "Santuario del Séptimo Descanso", "tagline": "Mente brillante, cero esfuerzo y luz serafín dorada.",
			"duration": 12.0, "dmg_mult": 1.55, "speed_mult": 1.38,
			"combo": _dcombo(["Bostezo", "Pluma Blanca", "Halo Justo", "Mente Fría",
				"Vuelo Sereno", "Lanza de Luz", "Descanso Eterno", "¡AMÉN!"], 27.0, 110.0),
			"palette": {"shape": "grid", "layers": "res://assets/stages/borrego_domain", "sky_top": Color("1e3a8a"), "sky_bot": Color("92400e"),
				"far": Color("475569"), "mid": Color("334155"), "near": Color("1e293b"),
				"floor": Color("cbd5e1"), "accent": Color("facc15")}})
	d.fatality_style = "angel_judgment"
	d.sprite_dir = "borrego"
	d.intro_line = "Qué pereza pelear... mejor terminamos esto rápido y elegante."
	d.intro_vs = {
		"c1": "Abner, mucho código... yo lo resuelvo en dos líneas sin esforzarme.",
		"c2": "Juls, qué estrés andar contando cartas... mejor descansa un rato.",
		"c3": "David, aceleras demasiado para algo tan fácil de calcular.",
		"c4": "Miguel, tanta charla cansa; deja que hable una sola pluma.",
		"c5": "Negro, te tomas todo muy en serio, deberías tomar una siesta.",
		"c6": "El Virgen, al menos compartimos la calma... aunque yo sin resaca.",
		"c7": "Profe Cristian, ya calculé toda su clase antes de bostezar.",
		"c8": "Carito, pásame un latte bien dulce para aguantar la ronda.",
		"c9": "Ronald, lindo baile, pero la paz celestial es mucho más cómoda.",
		"c10": "Profe Fabian, usted también sabe que pensar claro ahorra trabajo.",
		"c11": "Santiago, tanto gym... ¿no te cansas? Mira qué fácil es flotar.",
		"c13": "Wilson, eres buen parche... pero deja de apurar que la montaña no se va a mover.",
		"c14": "Sergio, esa estética fría combina con mi calma... aunque da pereza.",
		"c15": "Miss, my homework? Qué pereza... mejor lo resumimos en dos líneas.",
		"c16": "Rrota, ese aire acondicionado tuyo invita a echar siesta.",
		"c17": "El Parcial, qué pereza otro examen... mejor déjame dormir 5 minutos.",
		"c18": "El Bug, reinicia esa cosa mañana que hoy quiero dormir.",
		"c19": "Entrega Final, faltan dos minutos para cerrar... mejor me echo una siesta.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 10
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 760.0
	sa.proj_text = "¡PLUMA CELESTIAL!"
	sa.size = Vector2(74, 62)
	sa.offset = Vector2(0, -112)
	sa.knockback = 275.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 14
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 840.0
	sb.proj_text = "¡LANZA SERAFÍN!"
	sb.size = Vector2(98, 88)
	sb.offset = Vector2(0, -112)
	sb.knockback = 425.0
	sb.launch = 620.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "borrego_siesta"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "halo_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## Wilson ("Cumbre Sin Caretas"): sociable, competitivo, deportivo, amante del senderismo, gracioso y cero hipocresía.
static func _c13() -> CharacterData:
	var d := _make("c13", "Wilson", Color("10b981"), Color("fbbf24"), 1005.0, 385.0, 0.83, 1.00, 1.04,
		"Avalancha Sin Filtros", {
			"name": "Cumbre Sin Caretas", "tagline": "Sin excusas ni hipocresía — cima andina y viento dorado.",
			"duration": 12.0, "dmg_mult": 1.55, "speed_mult": 1.38,
			"combo": _dcombo(["Sin Excusas", "Paso Firme", "Fuera Caretas", "Ritmo de Cumbre",
				"Viento Andino", "Mosquetón", "Cima Directa", "¡A CORRER!"], 27.0, 110.0),
			"palette": {"shape": "grid", "layers": "res://assets/stages/wilson_domain", "sky_top": Color("064e3b"), "sky_bot": Color("f59e0b"),
				"far": Color("1e3a3a"), "mid": Color("0f766e"), "near": Color("065f46"),
				"floor": Color("78716c"), "accent": Color("fbbf24")}})
	d.exclude_from_story = true
	d.fatality_style = "summit_rush"
	d.sprite_dir = "wilson"
	d.intro_line = "¡Ya estemos listos pues! Sin poses ni caretas — ¡el primero en llegar a la cima gana!"
	d.intro_vs = {
		"c1": "Abner, deja tanto código que nos enfriamos... ¡al grano y a sudar!",
		"c2": "Juls, conmigo no sirven las cartas escondidas; aquí jugamos de frente y rápido.",
		"c3": "David, ¡buena energía! A ver si tu moto aguanta esta subida sin quejarse.",
		"c4": "Miguel, eres buen parche cuando no metes cuento... ¡menos charla y más acción!",
		"c5": "Negro, tú y yo sí nos entendemos: en la cancha y en la montaña todo se dice claro.",
		"c6": "El Virgen, deja la pereza y tómate agua pues — ¡esta ruta no espera a nadie!",
		"c7": "Profe Cristian, ¡sin excusas ni trabajos largos hoy! En el ring todos somos iguales.",
		"c8": "Carito, qué buena onda siempre... pero hoy ese café toca ganárselo caminando.",
		"c9": "Ronald, me caes re bien, pero si vienes con actitud rara te bajo de una.",
		"c10": "Profe Fabian, respeto total al buen rollo — ¡vamos a ver quién tiene mejor cardio!",
		"c11": "Santiago, ¡esa es! Puro deporte sin hipocresías — ¿echamos carrera hasta la cumbre?",
		"c12": "Borrego, deja tanta siesta que ya salió el sol hace rato. ¡Ponte las pilas!",
		"c14": "Sergio, menos pose misteriosa y más acción — ¡vamos con toda!",
		"c15": "Miss, hoy traemos energía al 100%... ¡let's go sin excusas!",
		"c16": "Rrota, qué buena ruta nevada armaste — ¡a correr sin excusas!",
		"c17": "El Parcial, sin excusas en el Aula 404 — hoy coronamos esa nota.",
		"c18": "El Bug, sin excusas en el log: te arreglo a golpes y listo.",
		"c19": "Entrega Final, ¡entregado con 40 segundos de sobra y sin excusas!",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 10
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 780.0
	sa.proj_text = "¡SIN EXCUSAS!"
	sa.size = Vector2(74, 62)
	sa.offset = Vector2(0, -112)
	sa.knockback = 280.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 14
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 860.0
	sb.proj_text = "¡RITMO DE CUMBRE!"
	sb.size = Vector2(98, 88)
	sb.offset = Vector2(0, -112)
	sb.knockback = 430.0
	sb.launch = 620.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "wilson_segundo_aire"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "trail_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## Sergio ("Gótico Neón 39"): estilo anime alternativo con gafas, anillos de plata, cadenas y ecualizador turquesa.
static func _c14() -> CharacterData:
	var d := _make("c14", "Sergio", Color("0f172a"), Color("00f0d4"), 1000.0, 390.0, 0.82, 1.01, 1.04,
		"Réquiem 39", {
			"name": "Catedral Sintética 39", "tagline": "Frecuencia turquesa, cadenas de plata y silencio antes del beat.",
			"duration": 12.0, "dmg_mult": 1.56, "speed_mult": 1.39,
			"combo": _dcombo(["Frecuencia 39", "Sub-Bajo", "Anillo de Plata", "Eco Neón",
				"Sello Cruz", "Cadena Sintética", "Beat Roto", "¡CRESCENDO 39!"], 27.0, 112.0),
			"palette": {"shape": "grid", "layers": "res://assets/stages/sergio_domain", "sky_top": Color("071022"), "sky_bot": Color("0f766e"),
				"far": Color("1e1b4b"), "mid": Color("0f172a"), "near": Color("090d16"),
				"floor": Color("0a101d"), "accent": Color("00f0d4")}})
	d.exclude_from_story = true
	d.fatality_style = "requiem_39"
	d.sprite_dir = "sergio"
	d.intro_line = "Baja un poco el ruido... que cuando empieza la Frecuencia 39 no queda nadie en pie."
	d.intro_vs = {
		"c1": "Abner, tu código corre rápido... veamos si aguanta esta frecuencia turquesa.",
		"c2": "Juls, buenas cartas, pero hoy tu 16 cae fuera de ritmo.",
		"c3": "David, baja el motor que ni con nitro tapas este bajo sintético.",
		"c4": "Miguel, hablas bastante... deja que hablen los ecualizadores.",
		"c5": "Negro, ponte los audífonos y respira — hoy pierdes sin estresarte.",
		"c6": "El Virgen, esa tusa suena mejor en modo synthwave, pero hoy pierdes igual.",
		"c7": "Profe Cristian, ya compiló todo en silencio... solo falta darle play.",
		"c8": "Carito, qué buen latte... acompáñame este beat antes de empezar.",
		"c9": "Ronald, buen groove ochentoso... vamos a ver cómo combina con neón turquesa.",
		"c10": "Profe Fabian, variables ordenadas y estética limpia — justo como mi dominio.",
		"c11": "Santiago, levantas hierro, pero no puedes cargar cadenas de frecuencia.",
		"c12": "Borrego, qué calma... casi da envidia antes de encender la catedral.",
		"c13": "Wilson, directo y al punto — me parece justo, sin rodeos.",
		"c15": "Miss, ¡time to drop the beat! Vamos a darle con estilo.",
		"c16": "Rrota, buenas gafas... veamos si tu hielo vibra en frecuencia 39.",
		"c17": "El Parcial, esa tinta carmesí tuya combina con la frecuencia 39.",
		"c18": "El Bug, ese glitch tuyo suena bien sobre un bajo sintético en 39.",
		"c19": "Entrega Final, 23:59 suena justo a compás del último track del semestre.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 770.0
	sa.proj_text = "FRECUENCIA 39"
	sa.size = Vector2(74, 62)
	sa.offset = Vector2(0, -112)
	sa.knockback = 275.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 860.0
	sb.proj_text = "CRESCENDO 39!"
	sb.size = Vector2(98, 88)
	sb.offset = Vector2(0, -112)
	sb.knockback = 435.0
	sb.launch = 620.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "sergio_playlist"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "synth_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## Miss English ("Queen of English"): profe recochera y chévere de inglés; verbos en vuelo y corona británica.
static func _c15() -> CharacterData:
	var d := _make("c15", "Miss English", Color("1e3a8a"), Color("facc15"), 1005.0, 385.0, 0.83, 1.01, 1.04,
		"Final Oral Exam!", {
			"name": "London Classroom", "tagline": "Only English in class! Corona real, recocha total y examen oral.",
			"duration": 12.0, "dmg_mult": 1.56, "speed_mult": 1.38,
			"combo": _dcombo(["Excuse me?!", "Verb To Be!", "Present Perfect", "Speaking!",
				"Pop Quiz!", "Big Ben Chime", "No Translation!", "¡FIVE POINT ZERO!"], 27.0, 112.0),
			"palette": {"shape": "circles", "layers": "res://assets/stages/miss_english_domain", "sky_top": Color("1e1b4b"), "sky_bot": Color("b45309"),
				"far": Color("1e3a8a"), "mid": Color("7f1d1d"), "near": Color("172554"),
				"floor": Color("334155"), "accent": Color("facc15")}})
	d.exclude_from_story = true
	d.fatality_style = "final_oral_exam"
	d.sprite_dir = "miss_english"
	d.intro_line = "Hello everybody! Only English in class today — ready or not, let's play!"
	d.intro_vs = {
		"c1": "Abner! Translate 'bug en producción' to English right now!",
		"c2": "Juls, sixteen in English is STILL a loss today, honey!",
		"c3": "David! Do you have a motorcycle? Let's race in English!",
		"c4": "Miguel, very cute speech... now say it all in Present Perfect!",
		"c5": "Negro! Don't get stressed, breathe in, breathe out, ¡y a reír!",
		"c6": "El Virgen, put down the phone — break time is later!",
		"c7": "Colega Cristian! Hoy reemplazamos el código por puro Speaking!",
		"c8": "Carito! Un buen café en clase es el mejor Break Time del mundo.",
		"c9": "Ronald! Love the disco vibes — ¡vamos a bailar en London!",
		"c10": "Profe Fabian! Qué buen ambiente traes siempre — let's make it fun!",
		"c11": "Santiago! Strong muscles, yes — now let's test that vocabulary!",
		"c12": "Borrego! Wake up, sleepyhead! Hoy no se duerme nadie en clase!",
		"c13": "Wilson! That competitive spirit gets an A+ — ¡sin excusas, go!",
		"c14": "Sergio! Cool glasses and nice vibe — show me your English beat!",
		"c16": "Rrota! So calm and cold today... let's melt that ice with Speaking!",
		"c17": "El Parcial! Time is ticking — let's see your score in English too!",
		"c18": "El Bug! Stop crashing the class — today we fix every error!",
		"c19": "Final Deadline! Upload your paper before 00:00 — no excuses!",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 770.0
	sa.proj_text = "¡VERB TO BE!"
	sa.size = Vector2(128, 92)
	sa.offset = Vector2(0, -112)
	sa.knockback = 275.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 860.0
	sb.proj_text = "SPEAKING EXAM!"
	sb.size = Vector2(164, 132)
	sb.offset = Vector2(0, -112)
	sb.knockback = 435.0
	sb.launch = 620.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "miss_english_break"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "english_quiz_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## Rrota ("Cero Absoluto"): tranquilo y de sangre fría; lanzas de escarcha, ventisca cero y sello glaciar.
static func _c16() -> CharacterData:
	var d := _make("c16", "Rrota", Color("0ea5e9"), Color("bae6fd"), 1005.0, 384.0, 0.83, 1.01, 1.04,
		"Escultura de Cero Absoluto", {
			"name": "Cero Absoluto", "tagline": "Sangre fría, armadura de cristal y ventisca glacial.",
			"duration": 12.0, "dmg_mult": 1.56, "speed_mult": 1.38,
			"combo": _dcombo(["Sangre Fría", "Filo de Escarcha", "Lanza Glaciar", "Paso Helado",
				"Sello Glacial", "Ventisca Cero", "Cristalización", "¡CERO ABSOLUTO!"], 27.0, 112.0),
			"palette": {"shape": "grid", "layers": "res://assets/stages/rrota_domain", "sky_top": Color("050b18"), "sky_bot": Color("0c4a6e"),
				"far": Color("0369a1"), "mid": Color("0ea5e9"), "near": Color("082f49"),
				"floor": Color("0f172a"), "accent": Color("bae6fd")}})
	d.exclude_from_story = true
	d.fatality_style = "absolute_zero"
	d.sprite_dir = "rrota"
	d.intro_line = "No hace falta gritar... a cero grados todo se rompe solo."
	d.intro_vs = {
		"c1": "Abner, hasta el procesador más rápido se congela cuando baja la temperatura.",
		"c2": "Juls, tus cartas heladas en la mano no suman ni 16.",
		"c3": "David, cuidado con la moto... esta pista está cubierta de hielo.",
		"c4": "Miguel, tanta charla cálida no alcanza para derretir esto.",
		"c5": "Negro, baja las revoluciones — un poco de frío calma el estrés.",
		"c6": "El Virgen, esa botella se va a congelar antes del primer trago.",
		"c7": "Profe Cristian, todo compila mejor en frío y sin afán.",
		"c8": "Carito, perdón... pero hoy el café se convierte en granizado.",
		"c9": "Ronald, ni con luces disco subes la temperatura aquí.",
		"c10": "Profe Fabian, lógica fría y variables congeladas en cero.",
		"c11": "Santiago, tanto músculo también se entumece en el ártico.",
		"c12": "Borrego, si te duermes aquí te quedas hecho escultura.",
		"c13": "Wilson, buena ruta... lástima que hoy la montaña amaneció nevada.",
		"c14": "Sergio, frecuencia limpia... veamos si resuena en hielo sólido.",
		"c15": "Miss, break time — hoy la clase se congela un momento.",
		"c17": "El Parcial, ese reloj tuyo tampoco late cuando congelo el aula.",
		"c18": "El Bug, bajo cero ningún servidor se calienta ni falla.",
		"c19": "Entrega Final, hasta la medianoche duda cuando congelo el cronómetro.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 780.0
	sa.proj_text = "¡LANZA DE ESCARCHA!"
	sa.size = Vector2(140, 82)
	sa.offset = Vector2(0, -112)
	sa.knockback = 280.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 860.0
	sb.proj_text = "¡VENTISCA CERO!"
	sb.size = Vector2(160, 130)
	sb.offset = Vector2(0, -112)
	sb.knockback = 435.0
	sb.launch = 620.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "rrota_sangre_fria"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "frost_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## El Parcial ("Corte Final"): espectro académico de evaluación final; hojas en rojo, sello reprobado y reloj de arena.
static func _c17() -> CharacterData:
	var d := _make("c17", "El Parcial", Color("991b1b"), Color("facc15"), 1000.0, 376.0, 0.84, 1.01, 1.05,
		"Sentencia 0.0", {
			"name": "Aula 404 · Corte Final", "tagline": "¡Se acabó el semestre... entrega tu hoja!",
			"duration": 12.0, "dmg_mult": 1.54, "speed_mult": 1.36,
			"combo": _dcombo(["Falta Media Hora", "Tinta Carmesí", "Pregunta Trampa", "Paso del Reloj",
				"Hoja en Rojo", "Corte Final", "Tiempo Agotado", "¡REPROBADO 0.0!"], 27.0, 112.0),
			"palette": {"shape": "circles", "layers": "res://assets/stages/el_parcial_domain", "sky_top": Color("140509"), "sky_bot": Color("450a0a"),
				"far": Color("2a0810"), "mid": Color("1c050a"), "near": Color("110306"),
				"floor": Color("0a0204"), "accent": Color("facc15")}})
	d.exclude_from_story = true
	d.fatality_style = "final_verdict"
	d.sprite_dir = "el_parcial"
	d.intro_line = "No trajiste calculadora ni borrador... entrega esa hoja."
	d.intro_vs = {
		"c1": "Abner, sin autocompletado ni Copilot... quiero ver ese código en papel.",
		"c2": "Juls, hoy ni los 16 ases salvan esta calificación.",
		"c3": "David, aparca esa moto afuera que ya empezó el parcial.",
		"c4": "Miguel, aquí no valen discursos largos: solo respuesta exacta.",
		"c5": "Negro, te tiembla el pulso apenas ves la primera página.",
		"c6": "El Virgen, ni el trago te quita el susto del último punto.",
		"c7": "Profe Cristian, veamos si aprueba su propio examen sorpresa.",
		"c8": "Carito, ese espresso doble no alcanza para los 5 puntos.",
		"c9": "Ronald, apaga la consola que quedan diez minutos en el reloj.",
		"c10": "Profe Fabian, hoy cada variable sin inicializar vale -1.0.",
		"c11": "Santiago, tanta fuerza y te bloqueas con un enunciado.",
		"c12": "Borrego, despierta ya que voy recogiendo las hojas.",
		"c13": "Wilson, sin excusas en la fila... firma el parcial.",
		"c14": "Sergio, silencio total en el Aula 404... corre el reloj.",
		"c15": "Miss, ni en inglés te libras de esta rúbrica.",
		"c16": "Rrota, mantén esa sangre fría... vas a necesitarla aquí.",
		"c18": "El Bug, ni tus excepciones sin capturar salvan el examen final.",
		"c19": "Entrega Final, tú cierras la plataforma y yo sello la nota roja.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 9
	sa.active = 1
	sa.recovery = 18
	sa.proj_speed = 860.0
	sa.proj_text = "¡HOJA EN ROJO!"
	sa.size = Vector2(126, 86)
	sa.offset = Vector2(0, -112)
	sa.knockback = 275.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 800.0
	sb.proj_text = "¡REPROBADO!"
	sb.size = Vector2(158, 132)
	sb.offset = Vector2(0, -112)
	sb.knockback = 435.0
	sb.launch = 620.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 13, 1, 20, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "parcial_tiempo"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 22, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "hourglass_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## El Bug ("Kernel Panic 0x00"): espectro de error en producción; cubos NullPointer, Memory Leak y pantalla azul BSOD.
static func _c18() -> CharacterData:
	var d := _make("c18", "El Bug", Color("0b132b"), Color("22c55e"), 990.0, 394.0, 0.80, 1.01, 1.04,
		"Segmentation Fault", {
			"name": "Kernel Panic 0x00", "tagline": "¡Error en producción viernes 5 PM — sin backup ni rollback!",
			"duration": 12.0, "dmg_mult": 1.56, "speed_mult": 1.40,
			"combo": _dcombo(["Sin Backup", "¡NullPointer!", "Memory Leak", "Loop Infinito",
				"Merge Conflict", "Pantallazo Azul", "Rollback Fallido", "¡KERNEL PANIC!"], 27.0, 112.0),
			"palette": {"shape": "grid", "layers": "res://assets/stages/el_bug_domain", "sky_top": Color("050b1c"), "sky_bot": Color("0b2466"),
				"far": Color("0f172a"), "mid": Color("0284c7"), "near": Color("090d16"),
				"floor": Color("111827"), "accent": Color("22c55e")}})
	d.exclude_from_story = true
	d.fatality_style = "segfault_crash"
	d.sprite_dir = "el_bug"
	d.intro_line = "¡En mi máquina sí compilaba! Lástima que hoy peleamos en producción."
	d.intro_vs = {
		"c1": "Abner, ¿quién despliega a producción un viernes a las 5? Aquí nací yo.",
		"c2": "Juls, tus 16 cartas tienen un bug de índice fuera de rango hoy.",
		"c3": "David, sin frenos y sin try-catch... directo al pantallazo azul.",
		"c4": "Miguel, mucha labia, pero esa promesa viene sin .catch().",
		"c5": "Negro, respira hondo que el servidor acaba de reiniciar tres veces.",
		"c6": "El Virgen, ni el mejor café arregla este Memory Leak.",
		"c7": "Profe Cristian, ¡me pilló sin comentarios ni tests unitarios!",
		"c8": "Carito, sirve otro espresso doble porque hoy toca depurar de madrugada.",
		"c9": "Ronald, la pista disco se quedó pegada en un loop infinito.",
		"c10": "Profe Fabian, ¿esto era variable global o referencia nula? Ya explotó.",
		"c11": "Santiago, levantas pesas de hierro, pero no levantas este servicio caído.",
		"c12": "Borrego, despierta que se cayó el backend otra vez.",
		"c13": "Wilson, sin excusas en el log: el stack trace apunta directo a ti.",
		"c14": "Sergio, tu frecuencia 39 entró en buffer overflow.",
		"c15": "Miss English, today's error message only says FATAL EXCEPTION.",
		"c16": "Rrota, hasta tu cero absoluto se congela cuando salta el Kernel Panic.",
		"c17": "El Parcial, tú tumbas el promedio... y yo tumbo el servidor del aula.",
		"c19": "Entrega Final, ¿23:59? Yo soy el bug que tumba tu subida en el último segundo.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 56.0
	sa.startup = 8
	sa.active = 1
	sa.recovery = 17
	sa.proj_speed = 820.0
	sa.proj_text = "¡NULLPOINTER!"
	sa.size = Vector2(124, 92)
	sa.offset = Vector2(0, -112)
	sa.knockback = 270.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 116.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 860.0
	sb.proj_text = "¡STACK OVERFLOW!"
	sb.size = Vector2(162, 132)
	sb.offset = Vector2(0, -112)
	sb.knockback = 435.0
	sb.launch = 620.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 12, 1, 19, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "bug_hotfix"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 21, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "memory_leak_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## La Entrega Final ("00:00 · Plataforma Cerrada"): cronometría implacable de cierre; espada-manecilla, archivo corrupto y sello candado 23:59.
static func _c19() -> CharacterData:
	var d := _make("c19", "La Entrega Final", Color("1e1b4b"), Color("f59e0b"), 980.0, 412.0, 0.78, 1.02, 1.06,
		"Plataforma Cerrada 00:00", {
			"name": "00:00 · Plataforma Cerrada", "tagline": "¡23:59 expirado — se acabó el tiempo para subir archivos!",
			"duration": 12.0, "dmg_mult": 1.56, "speed_mult": 1.42,
			"combo": _dcombo(["23:59:50", "¡Archivo Pesado!", "Subida Lenta", "Error de Red",
				"Sin Prórroga", "Enlace Expirado", "¡Tiempo Cero!", "¡PLATAFORMA CERRADA!"], 27.0, 114.0),
			"palette": {"shape": "grid", "layers": "res://assets/stages/entrega_final_domain", "sky_top": Color("11061f"), "sky_bot": Color("451a03"),
				"far": Color("1e1b4b"), "mid": Color("ef4444"), "near": Color("0f172a"),
				"floor": Color("1f2937"), "accent": Color("f59e0b")}})
	d.exclude_from_story = true
	d.fatality_style = "deadline_zero"
	d.sprite_dir = "entrega_final"
	d.intro_line = "23:59 en el reloj. Si no compilas antes de medianoche, la plataforma se cierra."
	d.intro_vs = {
		"c1": "Abner, siempre subiendo el último commit a las 23:58:59... hoy no alcanzas.",
		"c2": "Juls, ni con todas tus cartas compras un minuto extra en la plataforma.",
		"c3": "David, ni en moto llegas antes de que el reloj toque las 00:00.",
		"c4": "Miguel, cero prórrogas — tu discurso no convence al servidor.",
		"c5": "Negro, no te estreses que todavía te quedan cuarenta segundos en rojo.",
		"c6": "El Virgen, esa costumbre de dejar el taller para el último día se paga hoy.",
		"c7": "Profe Cristian, su rúbrica cierra exactamente igual que mi cronómetro: sin piedad.",
		"c8": "Carito, ni el espresso más fuerte detiene las manecillas hacia cero.",
		"c9": "Ronald, la música se apaga en punto cuando marca medianoche.",
		"c10": "Profe Fabian, incluso su algoritmo sabe que 23:59 es límite estricto.",
		"c11": "Santiago, levantas kilos en el gym, pero no levantas una entrega vencida.",
		"c12": "Borrego, dormir cinco minutos más te costó todo el porcentaje final.",
		"c13": "Wilson, buena actitud y cero excusas... veremos si entregas a tiempo.",
		"c14": "Sergio, marca el último compás — la pista termina en 00:00.",
		"c15": "Miss English, time is almost up — final submission closes right now!",
		"c16": "Rrota, tu frío no congela mi reloj digital cuando cae la medianoche.",
		"c17": "El Parcial, tú calificas la hoja... yo cierro la puerta de la entrega.",
		"c18": "El Bug, ¿apareces a las 23:58? Somos el combo más cruel del semestre.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 8
	sa.active = 1
	sa.recovery = 17
	sa.proj_speed = 830.0
	sa.proj_text = "¡ARCHIVO CORRUPTO!"
	sa.size = Vector2(126, 94)
	sa.offset = Vector2(0, -112)
	sa.knockback = 275.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 118.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 870.0
	sb.proj_text = "¡CIERRE 00:00!"
	sb.size = Vector2(164, 134)
	sb.offset = Vector2(0, -112)
	sb.knockback = 440.0
	sb.launch = 625.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 12, 1, 19, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "deadline_overdrive"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 21, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "deadline_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d


## Astrid ("Santuario Celestial"): ágil combatiente que desciende como Diosa dorada y azul; asistida por Miguel en combate.
static func _c20() -> CharacterData:
	var d := _make("c20", "Astrid", Color("1d4ed8"), Color("f59e0b"), 990.0, 405.0, 0.79, 1.03, 1.05,
		"Juicio Celestial", {
			"name": "Santuario Celestial", "tagline": "Égida dorada, luz azul y el respaldo incondicional del dúo.",
			"duration": 12.0, "dmg_mult": 1.56, "speed_mult": 1.40,
			"combo": _dcombo(["¡Destello Égida!", "Paso Divino", "¡Miguel, Cúbreme!", "Lanza Solar",
				"Sello Sagrado", "Luz Celestial", "Égida Total", "¡JUICIO CELESTIAL!"], 27.0, 112.0),
			"palette": {"shape": "pillars", "layers": "res://assets/stages/astrid_domain", "sky_top": Color("0b1236"), "sky_bot": Color("1e3a8a"),
				"far": Color("1e40af"), "mid": Color("f59e0b"), "near": Color("0f172a"),
				"floor": Color("e2e8f0"), "accent": Color("f59e0b")}})
	d.exclude_from_story = true
	d.fatality_style = "duo_speech"
	d.sprite_dir = "astrid"
	d.intro_line = "No subestimes a la Diosa del Santuario — ¡hoy brillo yo!"
	d.intro_vs = {
		"c1": "Abner, ni tu código aguanta un destello directo del Santuario.",
		"c2": "Juls, tus cartas son buenas, pero el destino ya está escrito en oro.",
		"c3": "David, baja la velocidad que aquí no alcanzas mi luz.",
		"c4": "Miguel, hoy no me quedo atrás... ¡hoy peleamos de frente, amor!",
		"c5": "Negro, respira profundo — esta luz dorada no perdona.",
		"c6": "Cetina, deja esas botellas que hoy no te salvas.",
		"c7": "Profe Cristian, lista para sacar 5.0 en combate.",
		"c8": "Carito, ¡prepara otro espresso después de que termine el combate!",
		"c9": "Ronald, buen ritmo, veamos si sigues el compás celestial.",
		"c10": "Profe Fabian, ni su vacío apaga la luz del Santuario.",
		"c11": "Santiago, la fuerza sin precisión no toca a una diosa.",
		"c12": "Borrego, despierta que este brillo dorado no espera.",
		"c13": "Wilson, buena actitud... ¡veamos quién cae primero!",
		"c14": "Sergio, tu frecuencia neón suena bien junto a mi luz dorada.",
		"c15": "Miss English, today I'm taking the spotlight!",
		"c16": "Rrota, ni tu hielo congela el fuego del sol.",
		"c17": "El Parcial, cero nervios — tengo todas las respuestas.",
		"c18": "El Bug, purificado con un solo sello del Santuario.",
		"c19": "Entrega Final, ni a las 00:00 me cierras el cielo.",
	}
	var sa: AttackData = d.moves["sa"]
	sa.damage = 58.0
	sa.startup = 8
	sa.active = 1
	sa.recovery = 16
	sa.proj_speed = 840.0
	sa.proj_text = "¡DESTELLO ÉGIDA!"
	sa.size = Vector2(126, 94)
	sa.offset = Vector2(0, -112)
	sa.knockback = 275.0
	var sb: AttackData = d.moves["sb"]
	sb.damage = 116.0
	sb.startup = 13
	sb.active = 1
	sb.recovery = 24
	sb.proj_speed = 870.0
	sb.proj_text = "¡LANZA SOLAR!"
	sb.size = Vector2(162, 132)
	sb.offset = Vector2(0, -112)
	sb.knockback = 435.0
	sb.launch = 620.0
	sb.lunge = 0.0
	sb.meter = 12.0
	var sc := _mv("sc", 0, 12, 1, 19, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sc.effect = "astrid_combo"
	d.moves["sc"] = sc
	var sd := _mv("sd", 0, 12, 1, 21, 0, 0, 0, 0, Vector2(10, 10), Vector2(0, -120))
	sd.effect = "astrid_trap"
	d.moves["sd"] = sd
	d.moves["tp"] = _mv("tp", 0, 1, 1, 1, 0, 0, 0, 0, Vector2(10, 10), Vector2.ZERO)
	return d
