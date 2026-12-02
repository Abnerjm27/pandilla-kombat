# Parche Fighter — Resumen del Proyecto

**Motor:** Godot 4.6.3 (`GL Compatibility`, 1280×720)  
**Ruta del proyecto:** `C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat`  
**Escena principal:** `res://scenes/main_menu.tscn`

## Arquitectura principal
- **Estado global (`autoloads/game_state.gd`):** Personajes seleccionados (`p1_id`, `p2_id`, `p1_partner_id`, `p2_partner_id`), `tag_mode`, `vs_cpu`, `cpu_level`, progreso del Modo Historia (`user://story_save.cfg`), configuración táctil móvil (`user://touch_layout.cfg`), catálogo de mapas Versus (`VERSUS_STAGES`) y soporte del botón Atrás en Android (`NOTIFICATION_WM_GO_BACK_REQUEST`).
- **Roster (`characters/roster.gd`):** 12 luchadores jugables (`c1` Abner, `c2` Juls, `c3` David, `c4` Miguel, `c5` Negro, `c6` Virgen Borracho, `c7` Cristian, `c8` Carito, `c9` Ronald, `c10` Fabian, `c11` Santiago, `c12` Borrego).
- **Combate (`core/match/match_controller.gd`, `core/fighter/fighter.gd`):**
  - 1v1 y 2v2 Tag, Expansión de Dominio, Parry, Clash de proyectiles, Combo Breaker y Fatalities.
  - Intros híbridas (`core/match/match_intro.gd`): video `.ogv` + subtítulos en VS (sin subtítulos en Modo Historia).
  - Selector de escenario estilo *Injustice* (`ui/character_select.gd`): 12 mapas + **Aleatorio** con temporizador de 15s.
- **Modo Historia y Crónicas (`data/story/`, `ui/story_*.gd`, `core/match/boss_gauntlet_controller.gd`):**
  - Ruta completa de 12 capítulos de Abner con videos intro/ending `.ogv`.
  - Capítulo 12 (*El Consejo del Parche*): Abner + Carito con **2 oportunidades** vs 5 jefes precargados (`c2, c3, c5, c10, c7`) de 1 vida cada uno, incursiones desde los tronos y botón **VER FINAL ★** + epílogo automático.
- **Móvil y Android (`ui/touch_controls.gd`, `ui/touch_layout_editor.gd`, `export_presets.cfg`):**
  - Controles táctiles exclusivos de móvil con `TouchScreenButton` (cruceta o joystick virtual, opacidad/escala/posición editables, botón `¡FATALITY!` en `M.FINISH` y escudo `BLOQ` resaltado durante Dominio rival).
  - En móvil, Versus queda en VS CPU salvo que haya 2+ mandos conectados.

## Comandos clave

### Pruebas automatizadas (`smoke_test.gd`)
```powershell
& "C:\Users\abner\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat" --script "res://tests/smoke_test.gd"
```

### Exportar APK de prueba e instalar por ADB
```powershell
& "C:\Users\abner\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe" --headless --path "C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat" --export-debug "Android" "builds/parche-fighter-debug.apk"
adb install -r "C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\builds\parche-fighter-debug.apk"
```
