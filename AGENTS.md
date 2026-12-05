# Reglas del Proyecto — Parche Fighter

1. **Nodos visuales y con imágenes siempre en `.tscn`:**
   - Toda interfaz, menú, botón con textura (`TextureButton`), imagen (`TextureRect`), HUD, escenario (`Parallax2D` + `Sprite2D`) y subescena instanciable debe existir como **nodos reales dentro de su `.tscn`** (conectados por `@onready` en GDScript), nunca creados dinámicamente con `.new()` + `add_child()` en `_ready()` salvo elementos puramente dinámicos de combate (proyectiles, partículas, tarjetas generadas desde el roster).
2. **Preservar ediciones del usuario en el Editor de Godot:**
   - Antes de modificar cualquier `.tscn` existente (`scenes/main_menu.tscn`, `scenes/character_select.tscn`, `scenes/match.tscn`, `scenes/stage*.tscn`, `scenes/hud.tscn`, `scenes/pause_menu.tscn`), leer el archivo actual y conservar `position`, `offset_*`, `scale`, `z_index`, `unique_id` y ajustes hechos desde el editor.
3. **Controles en el Mapa de Entrada:**
   - Las acciones (`p1_*`, `p2_*`) viven en `project.godot` (`[input]`) para editarlas desde **Proyecto → Configuración del Proyecto → Mapa de Entrada**; no re-registrarlas por código al iniciar.
4. **Escenarios (`Parallax2D`) y Sprites:**
   - Cada escenario tiene su `.tscn` con 4 `Parallax2D` (`SkyParallax`, `MidParallax`, `FloorParallax`, `FgParallax` con `z_index = -5` detrás de los jugadores) y 1 `Sprite2D` por capa.
   - Los sprites de personajes van en `512×512` con `BASELINE = 488` y altura de cuerpo de pie uniforme (`~445 px`), sin recortar cabeza ni extremidades.
5. **Mapa de arquitectura con Graphify:**
   - Antes de hacer búsquedas amplias en el código, consultar `graphify-out/GRAPH_REPORT.md` o usar `graphify query "<pregunta>"`, `graphify explain "<Nodo>"` y `graphify path "<A>" "<B>"`.
   - Tras añadir scripts/escenas o hacer refactors estructurales, regenerar el grafo con `python tools/build_graphify.py` (no ejecutar `/graphify` plano sobre la raíz porque no parsea `.gd`/`.tscn` e intentaría leer `assets/`).
6. **Estándar de Auras 2D (`assets/vfx/` y `*aura*.gd`):**
   - Prohibido dibujar aros, discos o plataformas sólidas en perspectiva en el suelo dentro del spritesheet: las auras deben ser energía vertical/envolvente (llamas, ki, rayos, chispas, humo, plumas) que nace difuminada desde la base y sube por los costados.
   - Toda aura se dibuja detrás del personaje (`z_index = -1`) con el centro 100% hueco (prohibida cualquier silueta humana en el spritesheet).
   - Formato obligatorio: `8` frames en `512×512` RGBA sin halo de fondo, margen libre `>= 15%` arriba y a los lados (puntas completas sin cortes), movimiento real entre frames (`MOTION >= 55`) y base estable sin saltos verticales (`BOT_JITTER <= 10 px`).
   - Todas las auras adaptan automáticamente su escala y opacidad según la pose del luchador (`CROUCH`, aire, `KO`) vía `FighterVisuals.sync_aura_pose()` y se validan con `python tools/audit_auras.py`.
7. **Estándar de Escala de Personajes, Línea de Cabeza y Cero Recortes (`assets/characters/` y `tools/audit_character_scale.py`):**
   - La referencia única de cada forma es su `idle_00.png` (`BASELINE = 488` línea verde de suelo, `HEAD_TOP_Y` línea roja de tope de cabeza y ancho de cabeza de referencia `head_px`).
   - En toda animación apoyada en piso que arranca en guardia (`walk`, `crouch`, `l1`, `l2`, `l3`, `heavy`, `sweep`, `block`, `hitstun`, `espresso`, `cast_sudo`, `throw`), el frame `00` **debe coincidir con `HEAD_TOP_Y` (`±12 px`)** y mantener la escala de cabeza/cuerpo dentro de **`±6%`** en toda la secuencia (expandiendo el ancho `W >= 512` cuando haya ráfagas o tajos amplios en vez de encoger al personaje).
   - **Cero extremidades o partes del cuerpo recortadas (`TOP_CLIP == 0`, `SIDE_CLIP == 0`):** nunca cortar puños/manos alzadas, cuernos, armas o pies en `y = 0` ni en los bordes laterales (especialmente en golpes hacia arriba como `heavy`, `l3`, `throw` o `jump`).
   - `crouch` (`loop: false`, queda fijo en `07`) debe descender de forma continua desde `idle_00` (`00`) hasta la guardia baja (`03..07`) conservando el mismo tamaño de cabeza/hombros (`±6%`), sin agrandarse ni volver a levantarse al final.
   - Verificación obligatoria tras crear o editar sprites de personaje: ejecutar `python tools/audit_character_scale.py <sprite_dir>` (o `--all`) y revisar la imagen generada con las líneas roja (`HEAD_TOP_Y`) y verde (`488`).
