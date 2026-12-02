<div align="center">
  <img src="assets/ui/title_logo.png" alt="Parche Fighter" width="420" />
  <h1>Parche Fighter</h1>
  <p><strong>Juego de pelea 2D hecho en Godot 4.6 con 12 luchadores, Expansiones de Dominio, Fatalities, Torre Arcade, Modo Historia y soporte para PC y Android.</strong></p>

  <p>
    <img src="https://img.shields.io/badge/Godot-4.6%2B-478cbf?logo=godotengine&logoColor=white" alt="Godot 4.6+" />
    <img src="https://img.shields.io/badge/Lenguaje-GDScript-355570" alt="GDScript" />
    <img src="https://img.shields.io/badge/Plataformas-Windows%20%7C%20Android-2ea44f" alt="Windows y Android" />
    <img src="https://img.shields.io/badge/Licencia-MIT-yellow.svg" alt="Licencia MIT" />
  </p>
</div>

---

## Características principales

- **12 luchadores jugables** con estadísticas, proyectiles, movimientos especiales, **Expansiones de Dominio** (cambio de escenario + combo cinematográfico + mejora temporal) y **Fatalities** únicos.
- **Modos de juego:**
  - **Versus 1v1 y 2v2 Tag:** combate local para 2 jugadores, modo **Co-op** o **VS CPU** con selector de dificultad.
  - **Torre Arcade:** torre de pisos progresivos con modificadores de combate, créditos, récords por personaje y trofeos.
  - **Modo Historia y Crónicas:** ruta completa de 12 capítulos de Abner con cinemáticas `.ogv`, libro ilustrado de Crónicas y batalla final *El Consejo del Parche* (Abner + Carito contra 5 jefes con incursiones desde los tronos).
- **Sistema de combate profundo:** cadenas ligeras (`l1 → l2 → l3`), ataque pesado, barrido (*sweep*), ataque aéreo, *Guard Break* imbloqueable, *Parry*, *Clash* de proyectiles, *Combo Breaker* e interactuables de escenario.
- **12 escenarios + Aleatorio:** selector de mapas estilo *Injustice* con vista previa y capas `Parallax2D`.
- **PC, Gamepad y Android:** soporte para dos jugadores en teclado, mandos USB/Bluetooth y controles táctiles personalizables en móvil (cruceta o joystick virtual, opacidad, escala y posición guardadas en `user://touch_layout.cfg`).

---

## Capturas de pantalla

| Menú Principal | Selección de Personajes |
| :---: | :---: |
| ![Menú Principal](tools/ui_shots/main_menu_polished.png) | ![Selección de Personajes](tools/ui_shots/character_select_1v1.png) |

| Selector de Escenarios | Crónicas / Modo Historia |
| :---: | :---: |
| ![Selector de Escenarios](tools/ui_shots/stage_select.png) | ![Crónicas y Modo Historia](tools/ui_shots/story_books_open.png) |

<div align="center">
  <p><strong>Controles Táctiles en Android</strong></p>
  <img src="tools/ui_shots/mobile_touch_combat.png" alt="Controles táctiles en combate Android" width="720" />
</div>

---

## Plantel de luchadores (Roster)

| ID | Luchador | Expansión de Dominio |
| :---: | :--- | :--- |
| `c1` | **Abner** | *Root Access* |
| `c2` | **Juls** | *Mesa Final* |
| `c3` | **David** | *Fury of the Dealer* |
| `c4` | **Miguel** | *La Última Palabra* |
| `c5` | **Negro** | *¡YA ME ESTRESÉ!* |
| `c6` | **Virgen Borracho** | *¡¿Por Qué No Me Quieren?!* |
| `c7` | **Cristian** | *SUSTENTACIÓN FINAL* |
| `c8` | **Carito** | *Santuario Neko-Barista* |
| `c9` | **Ronald** | *Fiebre Disco 80s* |
| `c10` | **Fabian** | *Arquitectura Final: Mugetsu* |
| `c11` | **Santiago** | *Templo del Hierro* |
| `c12` | **Borrego** | *Santuario del Séptimo Descanso* |

---

## Controles

Las acciones (`p1_*` y `p2_*`) están definidas en `project.godot` y pueden reasignarse desde **Proyecto → Configuración del Proyecto → Mapa de Entrada** en Godot.

| Acción | Jugador 1 (Teclado) | Jugador 2 (Teclado) | Gamepad |
| :--- | :---: | :---: | :---: |
| **Mover / Saltar / Agacharse** | `W` `A` `S` `D` | `Flechas` | `D-Pad` / `Stick Izquierdo` |
| **Golpe Ligero** | `F` | `K` / `Num 1` | Botón Este (`B` / `○`) |
| **Golpe Pesado** | `G` | `L` / `Num 2` | Botón Sur (`A` / `✕`) |
| **Especial** | `H` | `P` / `Num 3` | Botón Oeste (`X` / `□`) |
| **Bloqueo / Parry** | `R` | `I` / `Num 0` / `Num 4` | Botón Norte (`Y` / `△`) |
| **Expansión de Dominio** | `T` | `O` / `Num 5` | Combinación / HUD |
| **Relevo (Tag 2v2)** | `Q` | `U` / `Num 6` | `R3` / Stick Derecho |
| **Interactuar con escenario** | `E` | `J` / `Num 7` | `L3` / Stick Izquierdo |

> En **Android**, el juego activa automáticamente la capa de controles táctiles configurables (cruceta o joystick virtual, editor de posición, escala y opacidad, más botón rápido de `¡FATALITY!` al entrar en `M.FINISH`).

---

## Requisitos y ejecución

### Requisitos
- **Godot Engine 4.6+** (el proyecto usa el renderizador `GL Compatibility` en resolución base `1280×720`).
- **Opcional:** Android SDK + plantillas de exportación de Godot 4.6 para generar el `.apk`, y Python 3 para los scripts de procesamiento en `tools/`.

### Ejecutar desde el editor
1. Clona el repositorio:
   ```bash
   git clone https://github.com/Abnerjm27/pandilla-kombat.git
   cd pandilla-kombat
   ```
2. Abre **Godot 4.6+** e importa el archivo `project.godot`.
3. Presiona **`F5`** (o el botón **Play**) para iniciar desde la escena principal (`res://scenes/main_menu.tscn`).

---

## Pruebas y exportación Android

### Pruebas automatizadas (*smoke test*)
Ejecuta la suite headless para verificar arranque de pelea, animaciones, colisiones, mecánicas y escenas principales:

```bash
godot --headless --path . --script res://tests/smoke_test.gd
```

### Exportar e instalar APK de depuración (Android)
El preset `Android` ya está configurado en `export_presets.cfg`:

```bash
godot --headless --path . --export-debug "Android" "builds/parche-fighter-debug.apk"
adb install -r builds/parche-fighter-debug.apk
```

---

## Estructura del proyecto

```text
pandilla-kombat/
├── assets/          # Sprites 512x512, escenarios, UI, fuentes, audio y videos .ogv
├── autoloads/       # Estado global (GameState), transiciones y bus de SFX
├── characters/      # Roster de 12 luchadores y estadísticas (roster.gd)
├── core/            # Motor de combate, luchador, IA, proyectiles y controladores
├── data/            # Rutas de Modo Historia, Torre Arcade y props de escenario
├── docs/            # Documentación interna y prompts de arte
├── scenes/          # Escenas .tscn (menús, selector, combate, escenarios y HUD)
├── shaders/         # Shaders visuales (efectos, aura, transiciones)
├── stages/          # Lógica base y capas Parallax2D de los escenarios
├── tests/           # Pruebas automatizadas headless (smoke_test.gd)
├── tools/           # Scripts auxiliares de procesamiento de sprites y capturas
├── ui/              # Scripts de menús, HUD, crónicas y controles táctiles
├── AGENTS.md        # Reglas de arquitectura y convenciones del proyecto
└── INTEGRATION_RULES.md  # Reglas estrictas de spritesheets, escala y assets
```

---

## Contribuir y licencia

- Lee [`CONTRIBUTING.md`](CONTRIBUTING.md), [`AGENTS.md`](AGENTS.md) e [`INTEGRATION_RULES.md`](INTEGRATION_RULES.md) antes de enviar un Pull Request.
- Distribuido bajo la licencia **MIT**. Consulta [`LICENSE`](LICENSE) para más detalles.
