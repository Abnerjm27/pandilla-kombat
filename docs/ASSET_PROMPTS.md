# Parche Fighter — Prompts y assets de Abner

Referencia base (NO cambiar): `assets/characters/abner/reference_sheet.jpg`
Jersey azul marino con "85", hombros blanco/teal/dorado, jeans azul claro, pelo negro lacio con raya, reloj en la muñeca izquierda.

## 0. Flujo recomendado (para que sea consistente y rápido)

1. **Bloquear diseño**: generar UNA imagen "Abner cartoon base" (pose T/idle de perfil). Esa imagen se adjunta como referencia en TODOS los prompts siguientes.
2. **Poses clave primero** (3-4 por animación) con Nano Banana usando la base como referencia.
3. **Interpolar** entre poses clave con Google Flow / Gemini (video corto, fondo verde plano `#00FF00`), extraer frames con ffmpeg.
4. **Quitar fondo** y normalizar (misma altura, pies en la misma línea).
5. Armar sprite sheet y cargarlo en Godot (`AnimatedSprite2D`, 12–16 fps; o 24 fps para ataques).

Comando para extraer frames de un video de Flow:
```
ffmpeg -i abner_idle.mp4 -vf "fps=16,scale=-1:512" abner_idle_%02d.png
```

## 1. Bloque de estilo (pegar al inicio de CADA prompt)

```
STYLE LOCK: 2D fighting-game character in a bold CARTOON style (Street Fighter x Cartoon Network),
thick black outlines, flat cel shading with one soft shadow tone, slightly exaggerated proportions
(bigger head, expressive face), dynamic squash-and-stretch posing. Same character in every image:
ABNER, a shy young man, short straight black hair with a center part, calm brown eyes,
dark navy football jersey with large "85" in outlined light-blue numbers, white-teal-gold shoulder panels,
light-blue straight jeans, black wristwatch on left wrist, white sneakers.
Side view facing RIGHT, full body, feet visible, plain solid #00FF00 green background,
no text, no shadows on the floor, no cropping.
```

## 2. Imagen de diseño base (paso 1)

```
[STYLE LOCK] Reference image attached: use it for face, hair, outfit and colors.
Create the definitive cartoon fighting-game version of Abner in a relaxed neutral fighting stance,
side view facing right, 3/4 turned slightly toward camera, one hand forward, shy but focused expression.
Add a subtle green hacker glow on the watch.
```

## 3. Sprite sheet por animación

Formato de TODAS las hojas: cuadrícula de celdas 512×512, 8 columnas, fondo `#00FF00`, personaje centrado,
pies sobre la MISMA línea horizontal en cada celda (y = 470 px).

Cuadros sugeridos (más cuadros = más fluido):

| Animación | Cuadros | fps | Notas |
|---|---|---|---|
| idle | 12 | 12 | respira, mueve el reloj, mira al rival |
| walk_fwd / walk_back | 12 / 12 | 14 | |
| crouch | 4 | 12 | bajar y mantener |
| jump (subida, pico, bajada, aterrizaje) | 8 | 14 | |
| l1 puño | 8 | 24 | anticipación 2, impacto 2, retorno 4 |
| l2 puño cruzado | 8 | 24 | |
| l3 patada alta | 10 | 24 | |
| heavy (patada giratoria) | 14 | 24 | |
| sweep (barrida) | 10 | 24 | |
| air (patada aérea) | 8 | 24 | |
| hitstun / blockstun | 4 / 4 | 12 | |
| ko (caída) | 10 | 14 | |
| win | 12 | 12 | se acomoda el jersey, pequeña sonrisa |
| cast_code (sa) | 10 | 24 | teclea en el aire un teclado holográfico |
| cast_sudo (sb) | 14 | 24 | empuja una ventana de terminal gigante |
| teleport_out / teleport_in | 10 / 10 | 24 | ver sección 4 |
| espresso (sc) | 12 | 18 | saca un vaso de espresso y lo toma |
| coldbrew (sd) | 12 | 18 | derrama una jarra de cold brew al suelo |
| domain_pose | 16 | 18 | manos abiertas, pantalla de código a su alrededor |

### Prompt plantilla de sprite sheet
```
[STYLE LOCK] Reference: the attached Abner base design (keep identical face, outfit and proportions).
Create a SPRITE SHEET: 8 columns x {FILAS} rows, each cell 512x512, transparent-looking solid #00FF00 background,
{N} sequential animation frames of "{ANIMACION}", frames read left-to-right, top-to-bottom,
character always the same size, feet on the same baseline in every cell, no overlap between cells,
no text, no grid lines, smooth in-between frames (anticipation, action, follow-through).
Action description: {DESCRIPCION}
```

### Descripciones listas
- **idle**: respiración suave, hombros suben y bajan, mueve ligeramente las manos, parpadea en el cuadro 8.
- **l1**: jab rápido con la derecha, retrae.
- **l2**: segundo golpe con la izquierda y torso girado.
- **l3**: patada frontal alta con empuje de cadera.
- **heavy**: gira 360° y patada baja-alta, el jersey ondea.
- **sweep**: se agacha y barre con la pierna derecha.
- **cast_code**: teclea rápido en un teclado holográfico verde y lanza una línea de código `print('hola')` hacia adelante.
- **cast_sudo**: junta ambas manos, abre una ventana de terminal verde gigante con `sudo rm -rf /` y la empuja.
- **espresso**: saca un vaso pequeño de espresso, lo bebe de un trago, ojos brillan, aura marrón-dorada.
- **coldbrew**: saca una jarra de cold brew, la inclina y derrama café frío al suelo frente a él.

## 4. Teletransporte (0 y 1 verdes con silueta)

Sprite de Abner:
```
[STYLE LOCK] Abner dissolving into a digital glitch: his body turns into a translucent bright-green silhouette
(#33FF73) made of falling binary digits "0" and "1", the outline of his body (arms, legs, jersey shape) still readable,
progressive disintegration over 10 frames, from solid character (frame 1) to only a faint green silhouette
and scattered binary digits (frame 10). Sprite sheet 8 columns, 512x512 cells, solid #FF00FF background.
```
`teleport_in`: lo mismo en reversa (silueta verde → sólido).
(En Godot ya hay `BinaryBurst` y la silueta verde por código; el sheet las reemplaza/mejora.)

## 5. Escenarios con parallax (capas PNG separadas)

Cada capa: 2560×720 px, **repetible horizontalmente** (tileable), fondo transparente excepto cielo.

**Escenario normal – "Cafetería-Laboratorio de Sistemas"** (barrio universitario):
- `sky.png`: atardecer cálido, cielo naranja-azul, sin nada más.
- `far.png`: skyline de ciudad en silueta azul oscuro con antenas.
- `mid.png`: fachadas de edificios universitarios, ventanas encendidas, letreros de café.
- `near.png`: la calle con una cafetería, mesas y sillas, plantas, neón "CAFÉ".
- `floor.png`: piso de adoquín 2560×200.
- `fg.png`: postes, ramas y una cafetera gigante borrosas en primer plano.

Prompt:
```
Side-scrolling 2D fighting-game background layer, cartoon style, thick outlines, flat colors,
seamless horizontally tileable, 2560x720, {CAPA_DESC}, warm sunset palette, no characters.
```

**Dominio "Root Access"** (cada capa en verde):
- `sky.png`: negro con lluvia de código verde.
- `far.png`: servidores gigantes en silueta con LEDs verdes.
- `mid.png`: pasillos de racks con luces parpadeantes.
- `near.png`: monitores flotantes con código y ventanas de terminal.
- `floor.png`: piso tipo placa de circuito con brillo verde.

Prompt:
```
Side-scrolling fighting-game background layer, "Root Access" hacker dimension, black and neon green (#33FF73),
Matrix-like digital rain, server racks, circuit-board floor, thick cartoon outlines, seamless horizontal tile 2560x720, {CAPA_DESC}.
```

## 6. Videos largos (Google Flow / Gemini Veo)

**Expansión de Dominio – Root Access** (6–8 s, 16:9, cámara fija):
```
Cartoon 2D fighting-game cinematic. Abner, the same character as the reference, stands calmly, closes his eyes,
opens his hands; the whole arena shatters into green binary code (0 and 1), the sky turns black with neon-green
digital rain, giant server racks rise from the ground, a huge terminal window opens behind him showing "ROOT ACCESS GRANTED".
Camera pushes in, glitch effects, thick black outlines, cel shading.
```

**Fatality – Fork Bomb** (8–10 s):
```
Cartoon 2D fighting-game cinematic, dark arena. Abner types on a holographic keyboard: "$ :(){ :|:& };:".
Hundreds of tiny green terminal-window monsters with ">_" faces pour in from both sides, swarm the defeated
opponent, and the opponent dissolves into floating green 0s and 1s. Abner adjusts his watch. Glitch transition. Black outlines.
```

**Intro de pelea (2 s)** y **victoria**: pedir con "same character, short 2-second intro: he pushes his glasses-less face forward, tiny smirk, 'Abner' name card in green terminal font".

## 7. VFX 2D sueltos (PNG con transparencia)
- Línea de código proyectil `print('hola')`, `sudo rm -rf /` (ventana de terminal).
- Charco de cold brew (3 estados: derramado, brillante, evaporándose).
- Vaso de espresso con vapor dorado.
- Impacto cartoon "POW" verde (4 cuadros).
- Monstruo-comando `>_` (idle ×4, correr ×6).

## 8. Integración en Godot
```
assets/characters/abner/
  idle/  idle_00.png ...        -> SpriteFrames "idle"
  l1/    l1_00.png ...
  ...
```
Cada animación = una `SpriteFrames` en un `AnimatedSprite2D` hijo de `Fighter`. Cuando estén listos los sheets,
sustituimos `Fighter._draw()` por el sprite y mantenemos hitboxes por datos.

---

# Juls — Prompts y assets

Referencia base: `assets/characters/juls/base_design.png` (foto real en `assets/characters/juls/real_photo.jpg`)
Joven latino elegante y seguro, cabello oscuro ondulado con estilo, bigote fino bien definido, suéter negro de cuello redondo con mangas ligeramente recogidas, reloj de pulsera negro en la muñeca izquierda, jeans gris oscuro/carbón, zapatillas negras con sutiles acentos rojos. Expresión confiada, calculadora y con sutil sonrisa de tahúr.

## Estilo de Pelea: "El Tahúr del 16" (Cartas / Blackjack & Póker)
En los juegos de cartas (especialmente Blackjack), el **16** es la peor mano posible y se forma con combinaciones de 2 o 3 cartas (por ejemplo: `[10♠] + [6♥] = 16`, `[9♦] + [7♣] = 16`, o `[8♠] + [8♥] = 16`). Juls tiene la maldición cómica de que siempre le suma 16, y ha convertido esa frustración en su mayor arma:
- **sa (Poker Dart)**: Lanza un As de Picas afilado `[A♠]` como proyectil veloz en línea recta.
- **sb (Maldita Suma)**: Lanza a dos manos la combinación fatal: dos cartas gigantes `[10♠]` y `[6♥]` que viajan juntas sumando 16 con impacto explosivo carmesí.
- **sc (Pide Carta)**: Saca una carta de su baraja esperando mejorar su mano... ¡y cómicamente siempre le cae la combinación del 16! Entra en furia/tilt total (`¡10 + 6 = 16!`) con dos cartas orbitando y +40% de daño crítico por 7.5 s.
- **sd (Deck Cut)**: Clava un abanico de naipes cortantes en el piso con combinaciones del 16 que detonan al ser pisadas.
- **Dominio ("Mesa Final")**: La arena se transforma en un casino subterráneo de neón morado y rubí. Tagline: *"La casa nunca pierde... y a Juls siempre le suma 16."*
- **Fatality ("52 Pick-Up")**: Tormenta de naipes afilados que envuelven al rival hasta desintegrarlo en una lluvia de naipes de la baraja.

## Bloque de estilo de Juls (pegar al inicio de CADA prompt de Juls)

```
STYLE LOCK: 2D fighting-game character in a bold CARTOON style (Street Fighter x Cartoon Network),
thick black outlines, flat cel shading with one soft shadow tone, slightly exaggerated proportions.
Same character in every image:
JULS, a handsome young Latino man, wavy dark hair with slight volume, neat thin mustache,
calm confident expression with a subtle gambler smirk, black crewneck long-sleeve sweater,
black sports wristwatch on left wrist, charcoal straight jeans, black sneakers with subtle red accents.
Holding a fan of standard casino playing cards (spades/hearts) in one hand, other hand in a relaxed boxer guard.
Side view facing RIGHT, full body, feet visible, plain solid #00FF00 green background,
no text, no shadows on the floor, no cropping.
```

