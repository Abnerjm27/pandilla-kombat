# 📋 Reglas Obligatorias de Integración — *Parche Fighter*

> **Para cualquier agente o desarrollador que integre nuevos sprites, transformaciones, objetos, auras, escenarios o videos en este proyecto:** sigue cada regla de este documento al pie de la letra antes de dar por terminada una tarea.

---

## 1. Catálogo Visual Obligatorio (Nunca Adivinar Nombres)
- Los generadores suelen producir nombres genéricos (`Character_animation_sprite_sheet_...jpg`).
- **Regla:** Antes de mapear archivos, genera siempre una hoja de contacto (`contact sheet`) con el nombre del archivo sobre cada miniatura y **ábrela visualmente** para confirmar qué animación es cada `.jpg` y detectar si alguno trae **líneas de grilla** (`W/4, 2W/4, 3W/4, H/2`).

---

## 2. Extracción Limpia de Spritesheets (`4×2`, `#FF00FF`)
1. **Prohibido cortar por grilla fija (`c * cw`):** Cortar a `W // 4` exacto mutila extremidades/armas extendidas y pega fragmentos del fotograma vecino.
   - **Obligatorio:** Usar corte por **valle mínimo de tinta** alrededor de cada división (`±14%`) + asignación por **componentes conexos** al centroide de cuerpo más cercano, y descartar motas lejanas (`clean_stray_far`).
2. **Chroma-key por *flood-fill* (nunca umbral global):**
   - Si el personaje o su aura tienen tonos morados, rosados o fucsia, un umbral global borra partes del cuerpo o VFX.
   - **Obligatorio:** Hacer *flood-fill* desde los bordes exteriores y las líneas de división de la grilla (`#FF00FF`), más un `despill` suave de `1 px` solo en el contorno que toca el fondo.
3. **Limpieza de líneas de grilla:**
   - Si un sheet trae rayas blancas/grises de separación entre celdas, limpiar una banda de `±4 px` en `W/4, 2W/4, 3W/4, H/2` antes de extraer.
4. **Regeneración limpia:**
   - Si se regenera un personaje desde cero, **borrar primero** su carpeta anterior (`assets/characters/<char>/`) para que no queden rastros de sprites antiguos.

---

## 3. Escala Uniforme y Cero Encogimiento Entre Animaciones
> **Problema clásico:** Cuando un ataque o aura tiene VFX anchos o altos, escalar por `min(440 / max_h, 504 / max_w)` encoge el cuerpo del personaje y hace que cambie de tamaño al atacar o agacharse.

1. **Escala por altura real del cuerpo (frames de pie):**
   - En animaciones de pie y ataques (`idle`, `walk`, `l1`, `l2`, `l3`, `heavy`, `sweep`, `air`, `block`, `hitstun`, `espresso`, `cast_sudo`), calcular `scale = TARGET_STAND_H / ref_h` usando **únicamente los frames de guardia/inicio/retorno sin VFX gigante** (típicamente `frames 0, 1, 7`).
   - Anclar los pies al `BASELINE = 488` dentro del lienzo `512×512`. Si el VFX excede los `512 px`, recortar solo el excedente del VFX al borde del lienzo **sin encoger jamás al personaje**.
2. **Regla exacta para `crouch` (agachado):**
   - **Caso A (el frame 0 empieza de pie en transición):** escalar con `TARGET_STAND_H` (`~448 px`) sobre `max(hs)` para que el frame 0 mida igual que `idle` y los frames agachados mantengan el tamaño exacto de cabeza y torso.
   - **Caso B (todos los frames ya están agachados):** nunca estirarlo a `448 px` (quedaría gigante) ni bajarlo de más (quedaría enano); usar una altura agachada proporcional (~`370–385 px`, `~82–86%` de `idle`).
3. **Consistencia Base ↔ Transformación:**
   - `<char>/idle` y `<char>_domain/idle` deben tener la misma altura corporal (`~440–450 px`).
4. **Cero parpadeos en bucles (`idle`):**
   - Revisar visualmente la tira de `idle`. Si algún frame salió borroso, deformado o corresponde a otra pose (p. ej. agachado/retroceso), reemplazarlo o armar el bucle suave (`04, 05, 06, 07, 07, 06, 05, 04`) solo con los frames limpios.

---

## 4. Integración del Luchador y su Transformación (`fighter.gd` & `match_controller.gd`)
1. **Completar todas las animaciones sin huecos (`SpriteRig.MOVE_TO_ANIM`):**
   - Asegurar que tanto `<char>/` como `<char>_domain/` tengan `cast_code` (`sa`) y `coldbrew` (`sd`) (copiados de `cast_sudo` si no tienen sheet propio), `block` (copiado de `crouch` si falta) y `jump_back` (copiado de `jump` si falta).
   - De lo contrario, el juego hará *fallback* a la forma base/antigua durante la transformación.
2. **Cambio inmediato al activar el dominio (y durante todo el combo inicial):**
   - En `match_controller.gd` (`_run_domain`), cambiar `f.rig.sprite_frames = f._domain_frames`, asignar `f.transform_time = maxf(f.transform_time, 12.0)` (y `domain_mode = true` en su aura) y llamar `f._sync_rig()` **inmediatamente antes** de `play_domain_video` y `f.run_domain_combo()`, para que los primeros golpes del combo de dominio **siempre** salgan transformados (incluida la segunda capa como `goddess_rig`).
   - En `fighter.gd` (`_tick`), no revertir `_domain_frames` a `_base_frames` mientras `not active` o `state == S.SCRIPTED`.
3. **Sin filtros de tinte encima del sprite transformado:**
   - Desactivar tintes planos (`col_mod.lerp(...)`) cuando el luchador ya está usando `_domain_frames`.
4. **Conservar transformación hasta el Fatality:**
   - En `match_controller.gd` (`_end_round`), guardar `_winner_was_transformed = (winner.domain_on or winner.transform_time > 0.0)` **antes** de `end_domain()` y mantener `transform_time` vivo durante `¡REMÁTALO!` para no perder la transformación antes de ejecutar el Fatality.

---

## 5. Objetos, Proyectiles (3 Fases) y Auras
1. **Proyectiles y trampas en 3 fases (8 frames `4×2`):**
   - **Frames `0..1`:** Creación / aparición.
   - **Frames `2..5`:** Loop en movimiento / vuelo (o reposo en trampa).
   - **Frames `6..7`:** Destrucción / explosión al impactar (spawneando un `Sprite2D` temporal en `projectile.gd` o manteniendo el hold de detonación en trampas como `card_trap.gd`).
2. **Auras limpias (`domain_mode`) y orden (`z_index = -1`):**
   - Cuando un personaje transformado tiene su nueva aura animada (`*_aura_00..07.png`), debe ir **detrás del sprite del personaje** (`z_index = -1`) para nunca quitar visibilidad al jugador, dibujar **únicamente** la nueva aura limpia con centro hueco y hacer `return` para no mezclarla con las llamas vectoriales, vórtices o partículas del aura vieja.

---

## 6. Escenarios de 4 Capas (`assets/stages/<stage>/`)
1. **Nombres de archivo obligatorios (en `stage.gd`):**
   - `sky.png` (1280×720 opaco, **sin** `#FF00FF`).
   - `far.png` (1280×720 RGBA con centro 65% vacío, `#FF00FF` removido por *flood-fill*).
   - `mid.png` (1280×720 RGBA con centro 65% vacío, `#FF00FF` removido por *flood-fill*).
   - `floor.png` (1280×720 RGBA con el 72% superior vacío y el 28% inferior de piso en perspectiva, `#FF00FF` removido).
2. **Limpieza de archivos y escenas viejas:**
   - Borrar `sky.jpg` / `fg.png` antiguos de esa carpeta y asegurarse de que `STAGE_SCENES` en `stages/stage.gd` no apunte a un `.tscn` viejo que siga referenciando `sky.jpg` o `fg.png`.

---

## 7. Videos Cinemáticos y Fatalities Dobles (`.ogv`)
1. **Formato obligatorio:** Convertir `.mp4` con `ffmpeg` a `1280×720` Theora/Vorbis (`.ogv`):
   - Intro: `assets/intros/<char>/intro.ogv`
   - Dominio: `assets/domains/<char>/domain.ogv`
   - Fatality forma base: `assets/fatalities/<char>/fatality.ogv`
   - Fatality transformado (si tiene 2): `assets/fatalities/<char>/fatality_domain.ogv`
2. **Selección automática:** `MatchIntro.find_fatality_video(sprite_dir, is_transformed)` elige `fatality_domain.ogv` cuando el ganador dio el K.O. estando transformado (`domain_on or transform_time > 0.0 or _winner_was_transformed`) y `fatality.ogv` en forma base.

---

## 8. Verificación y Auditoría Visual Obligatoria
Antes de reportar como terminado cualquier personaje o escenario nuevo:
1. **Auditoría visual de escala 1:1 vs `idle` base:**
   - Generar una tira de comparación `1:1` en altura (`512 px`) con línea guía verde en los pies (`BASELINE = 488`) y línea guía cian en la coronilla del `idle` base (`<char>/idle`).
   - Revisar visualmente **todas** las animaciones (tanto forma base como `<char>_domain`, en especial `espresso`, `cast_sudo`, `l1..l3`, `heavy`, `hitstun` y `idle`) para confirmar que el cuerpo mantiene la misma estatura que el `idle` base, con los pies apoyados en `y = 488` y sin encogerse ni flotar por auras, llamas o portales.
2. **Auditoría de fragmentos desconectados (*wrap-around*):**
   - Escanear los frames en busca de componentes desconectados detrás de la espalda del personaje (`cx < main_cx - 45` en `cast_sudo`, `cast_code`, `coldbrew`, `l1..l3`, `heavy`, `sweep`) y eliminar cualquier trozo de proyectil o efecto vecino que haya quedado atrás, re-centrando el cuerpo si se desplazó.
3. **Auditoría de alturas y escenarios:**
   - Imprimir las alturas `min..max` de todas las animaciones generadas y confirmar que no hay saltos bruscos ni frames enanos.
   - En escenarios nuevos, verificar que `fg.png` quede detrás de `floor.png` (`z_index = -35` frente a `-20`) y que `floor.png` tenga el borde superior completamente transparente.
4. Ejecutar importación en Godot:
   ```powershell
   & "<Godot_console.exe>" --headless --path "<ruta_proyecto>" --import --quit
   ```
5. Ejecutar la suite completa y confirmar **`RESULT: OK`** (código de salida `0`, 0 fallos):
   ```powershell
   & "<Godot_console.exe>" --headless --path "<ruta_proyecto>" -s tests/smoke_test.gd
   ```
