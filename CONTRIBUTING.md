# Contribuir a Parche Fighter

¡Gracias por tu interés en contribuir a **Parche Fighter**! Para mantener la estabilidad del proyecto y compatibilidad con el editor de Godot, sigue estas indicaciones antes de enviar un Pull Request.

---

## Requisitos

- **Godot Engine 4.6+** (`GL Compatibility`, 1280×720).
- **Opcional:** Python 3 si vas a modificar o ejecutar scripts de procesamiento de assets en `tools/`.

---

## Flujo de trabajo

1. Haz un **fork** del repositorio y crea una rama descriptiva desde `main`:
   ```bash
   git checkout -b feat/mi-nueva-mejora
   ```
2. Realiza tus cambios respetando las reglas técnicas del proyecto.
3. Ejecuta la prueba automatizada (*smoke test*) antes de confirmar tus cambios:
   ```bash
   godot --headless --path . --script res://tests/smoke_test.gd
   ```
4. Haz commits claros siguiendo el formato de **Conventional Commits**:
   - `feat:` nueva funcionalidad
   - `fix:` corrección de error
   - `docs:` cambios en documentación
   - `refactor:` mejora interna sin cambiar comportamiento
   - `test:` pruebas automatizadas
   - `chore:` mantenimiento, configuración o limpieza
5. Abre un **Pull Request** usando la plantilla del repositorio.

---

## Reglas técnicas obligatorias

Consulta los detalles completos en [`AGENTS.md`](AGENTS.md) e [`INTEGRATION_RULES.md`](INTEGRATION_RULES.md). En resumen:

1. **Nodos visuales en `.tscn`:** Toda interfaz, menú, `TextureButton`, `TextureRect`, HUD o escenario (`Parallax2D` + `Sprite2D`) debe existir como nodo real en su `.tscn` conectado por `@onready`, salvo elementos dinámicos de combate (proyectiles, partículas, tarjetas generadas desde el roster).
2. **Preservar ediciones del editor:** Antes de modificar un `.tscn` existente, lee su estado actual y conserva `position`, `offset_*`, `scale`, `z_index`, `unique_id` y ajustes realizados desde el editor de Godot.
3. **Controles en `project.godot`:** Las acciones `p1_*` y `p2_*` viven en `project.godot` (`[input]`); no deben re-registrarse por código al iniciar.
4. **Escenarios (`Parallax2D`):** Cada escenario tiene su `.tscn` con 4 capas `Parallax2D` (`SkyParallax`, `MidParallax`, `FloorParallax`, `FgParallax` con `z_index = -5`) y 1 `Sprite2D` por capa.
5. **Sprites e integración de arte:**
   - Sprites de personajes en lienzo `512×512` con `BASELINE = 488` y altura de cuerpo de pie uniforme (~440–450 px), sin encoger al personaje por VFX grandes.
   - Nunca adivinar nombres de spritesheets; validar visualmente con hoja de contacto y usar *flood-fill* desde bordes para chroma-key (`#FF00FF`).
6. **Sin archivos generados en Git:** No incluyas `.godot/`, `*.import`, `builds/`, `.apk` ni `__pycache__/`.
