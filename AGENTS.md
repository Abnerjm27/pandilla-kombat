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
