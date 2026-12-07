# 👾⚡ Prompts Ultra Específicos — EL BUG («Kernel Panic 0x00»)

> [!IMPORTANT]
> **Flujo exacto para que quede 100% consistente con su diseño conceptual y el estilo del juego:**
> 1. **Referencias limpias ya guardadas:**
>    - Forma Base: [`referencias_personajes/el_bug_base_referencia.png`](../referencias_personajes/el_bug_base_referencia.png)
>    - Forma Dominio (*Kernel Panic 0x00*): [`referencias_personajes/el_bug_domain_base_referencia.png`](../referencias_personajes/el_bug_domain_base_referencia.png)
> 2. **Paso 1 (Forma Base):** Genera primero **`idle`** adjuntando [`referencias_personajes/el_bug_base_referencia.png`](../referencias_personajes/el_bug_base_referencia.png) en Gemini / Nano Banana. Si quieres afinar la pose antes de las otras 19 hojas, pásame esa primera hoja de `idle` para verificarla y extraer el frame `idle_00` definitivo.
> 3. **Paso 2 (Resto de Forma Base):** Con `el_bug_base_referencia.png` (o `idle_00` extraído) adjunto generas las otras **19 hojas del Bloque 1**.
> 4. **Paso 3 (Transformación Dominio):** Genera **`domain_idle`** adjuntando [`referencias_personajes/el_bug_domain_base_referencia.png`](../referencias_personajes/el_bug_domain_base_referencia.png) (o su `domain_idle_00` extraído) y con ese generas las otras **19 hojas del Bloque 2**.
> 5. **Regla estricta:** `16:9`, cuadrícula **`4 columns x 2 rows`** (`8 celdas` amplias con margen entre poses, **NO grid lines, NO text, NO floor shadows**), fondo sólido plano **`#FF00FF`** magenta puro. **Cero recortes** arriba ni a los lados (dejar buen margen sobre cabello pixelado, halo semicircular azul/verde, hombreras `0x00` y punta de la espada-cursor!).
> 6. **Nota sobre magenta `#FF00FF` vs acentos `#EC4899`:** En el prompt pedimos mantener el filo/acentos de código en **verde ácido `#22C55E` y rosa-violeta oscuro / cian eléctrico** (evitando exactamente `#FF00FF` dentro del cuerpo para que el chroma-key no muerda píxeles de su visor o espada).
> 7. **Nota del juego:** **El Bug (`c18`)** entra completo en **Versus (1v1/2v2/Co-op)**, **Torre Arcade** y **Torneo** (`exclude_from_story = true`, dejando intacto el Modo Historia de 12 capítulos). Las auras, VFX (*NullPointer*, *FATAL*, *Memory Leak*) y el escenario de Dominio *Kernel Panic 0x00* se instalan automáticamente en `assets/vfx/el_bug/` y `assets/stages/el_bug_domain/`.

---

## 👾💻 BLOQUE 1: El Bug Forma Base (`assets/characters/el_bug/`) — 20 Hojas (`4×2`, 8 Frames)

> **Descripción base fija (usar siempre adjuntando `referencias_personajes/el_bug_base_referencia.png`):**
> Young urban glitch-code fighter "El Bug", spiky messy black hair with small acid-green `#22C55E` and hot-crimson-purple `#D946EF` pixel flecks on tips (NEVER pure `#FF00FF`), translucent pale-cyan cyber visor showing BOTH eyes cleanly (right pupil acid-green, left pupil bright pink-purple) with a sharp mischievous grin, black/charcoal tech bomber jacket with pixelated hem, dark inner shirt with glowing `#22C55E` `</>` code emblem, dark cargo pants with neon green circuit seams, black/green sneakers, holding a stylized glowing green-crimson pixelated mouse-cursor short sword in his back right hand and a small floating `ERR` glitch spark/cube near his front left hand.

### 1. `idle` (Guardia glitch — **Generar PRIMERO adjuntando `referencias_personajes/el_bug_base_referencia.png`**)
```text
2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, body in a front-three-quarter combat stance facing RIGHT, full body head-to-toe inside each cell with generous headroom so spiky pixelated hair and cursor sword are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Keep the EXACT same character from the attached reference image (El Bug: spiky messy black hair with small acid-green pixel tips, translucent pale-cyan cyber visor with BOTH glowing heterochromic eyes clearly visible, mischievous grin, black-and-charcoal tech bomber jacket with pixelated hem, dark shirt with glowing green </> symbol, dark tactical cargo pants with green circuit lines, dark sneakers with green soles, holding his glowing green/violet pixelated mouse-cursor short sword cleanly in his rear right hand and small acid-green glitch cube sparks near his front left hand). Avoid pure #FF00FF inside his body or weapon.
Animation: lively seamless 8-frame looping IDLE fighting bounce facing right with clear rhythmic torso/knee/head cadence (NOT static):
- Frames 1-2: Alert three-quarter fighting stance facing right, cursor blade angled down-back cleanly inside cell, knees slightly flexed.
- Frames 3-4: Smooth fighter bounce dipping knees and shoulders slightly down-forward while front hand shifts glitch sparks and spiky hair bobs cleanly.
- Frames 5-6: Springing back upward smoothly, chest rising, visor glinting, mischievous confident grin clear.
- Frames 7-8: Settling smoothly back into Frame 1 pose to complete the loop cleanly.
```

### 2. `walk` (Caminata hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug: spiky black hair with acid-green pixel tips, translucent cyan visor with both eyes clear, black/charcoal bomber jacket with pixelated hem, green </> tee, dark cargo pants with green seams, green-soled sneakers, pixelated mouse-cursor short sword in rear right hand). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. Avoid pure #FF00FF inside body/VFX.
Animation: seamless 8-frame agile street-fighter FORWARD WALK facing right:
- Frames 1-4: Stepping smoothly forward onto right sneaker while keeping front hand poised in guard and cursor short sword steady at rear hip, subtle green pixel sparks trailing footsteps.
- Frames 5-8: Alternating clean stride onto left sneaker cycling smoothly back into Frame 1 with uniform head height.
```

### 3. `crouch` (Agachado en guardia — 8 frames, SIN patada)
```text
Keep the EXACT same character from the attached reference image (El Bug: spiky black hair with acid-green pixel tips, translucent cyan visor with both eyes clear, black/charcoal bomber jacket with pixelated hem, green </> tee, dark cargo pants with green seams, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: continuous descent into a low CROUCHING defensive guard stance (NO kicking, NO punching):
- Frames 1-2: Bending both knees smoothly downward from standing fighting guard.
- Frames 3-8: Holding a low balanced combat crouch close to the floor with knees bent, front arm guarding face and cursor blade tucked low at side, head staying at consistent crouch scale facing right.
```

### 4. `jump` (Salto vertical — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug: spiky black hair with acid-green pixel tips, translucent cyan visor, black/charcoal bomber jacket with pixelated hem, green </> tee, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom so hair and sneakers are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: energetic vertical agile JUMP cycle facing right:
- Frames 1-2: Quick knee crouch anticipation with small green pixel sparks under sneakers.
- Frames 3-4: Springing vertically upward, jacket coattails lifting cleanly.
- Frames 5-6: Peak mid-air hover with knees tucked and cursor sword held compact near torso (head well clear below top cell edge).
- Frames 7-8: Descending and landing neatly back into standing fighting guard.
```

### 5. `jump_fwd` (Salto hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. Avoid pure #FF00FF inside VFX.
Animation: acrobatic FORWARD GLITCH VAULT toward the right:
- Frames 1-2: Forward launch pushing off sneakers.
- Frames 3-5: Mid-air forward tucked dash spin toward the right leaving a sharp neon acid-green and electric-cyan pixel streak arc.
- Frames 6-8: Untucking cleanly and landing facing right in guard.
```

### 6. `jump_back` (Salto evasivo hacia atrás — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive hop toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front sneaker leaning back.
- Frames 3-6: Airborne backward arc drifting left, knees lightly tucked, cursor sword guarding close while facing right with green glitch wisps.
- Frames 7-8: Landing cleanly back into guard facing right.
```

### 7. `l1` (Golpe ligero 1 — Jab rápido / corte corto — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor with both eyes clear, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. Avoid pure #FF00FF inside VFX.
Animation: crisp fast LEFT JAB WITH PIXEL IMPACT SPARK (L1) forward to the right:
- Frames 1-2: Coiling left fist near jaw while keeping cursor blade tucked right.
- Frames 3-5: Snapping a sharp fast left punch straight forward to the right with a compact neon acid-green pixel burst cone, staying well inside cell width.
- Frames 6-8: Retracting smoothly back into fighting guard.
```

### 8. `l2` (Golpe ligero 2 — Tajo rápido con espada-cursor — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, pixelated mouse-cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. Avoid pure #FF00FF inside VFX.
Animation: rapid horizontal CURSOR-BLADE SLASH (L2) toward the right:
- Frames 1-2: Rotating torso slightly back drawing his pixelated cursor short sword across left shoulder.
- Frames 3-5: Whipping a fast horizontal right-handed cursor-sword slash forward to the right with a sharp acid-green & cyan-blue glitch crescent trail.
- Frames 6-8: Recovering cleanly back into fighting stance.
```

### 9. `l3` (Combo 3 — Patada giratoria glitch — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. Avoid pure #FF00FF inside VFX.
Animation: snappy HIGH ROUNDHOUSE KICK (L3) toward the right:
- Frames 1-2: Planting left foot and chambering right knee high.
- Frames 3-5: Whipping right sneaker cleanly in a crisp high kick toward the right leaving a sharp acid-green pixel-shard arc (hair and foot never clipped).
- Frames 6-8: Planting foot smoothly back into guard.
```

### 10. `heavy` (Golpe fuerte — Corte ascendente «Runtime Error!» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, pixelated cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with EXTRA headroom above raised blade so NOTHING is clipped at y=0, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. Avoid pure #FF00FF inside VFX.
Animation: explosive HEAVY LAUNCHING CURSOR-BLADE UPPERCUT SLASH toward the right:
- Frames 1-2: Dropping weight low coiling cursor short sword behind right hip as acid-green binary sparks ignite along the edge.
- Frames 3-5: Stepping forward-right and unleashing a powerful upward-diagonal cursor slash with a bright neon green and electric-cyan crescent arc (keep blade tip cleanly inside top margin!).
- Frames 6-8: Follow-through landing cleanly back into guard.
```

### 11. `sweep` (Barrida baja — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: swift low SLIDING GLITCH SWEEP KICK along the floor toward the right:
- Frames 1-2: Dropping low bracing on left hand.
- Frames 3-5: Extending right sneaker swiftly across floor height kicking up a sharp neon acid-green pixelated spark wave.
- Frames 6-8: Springing quickly upright back into standing guard.
```

### 12. `air` (Ataque aéreo en picada — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: agile mid-air DIAGONAL CURSOR SLASH & DROP KICK angled down-right:
- Frames 1-2: Mid-air coiled slash preparation.
- Frames 3-6: Striking diagonally downward-right with cursor sword and extended lead boot trailing crisp acid-green glitch streaks.
- Frames 7-8: Tucking smoothly for landing.
```

### 13. `block` (Bloqueo — escudo pixelado — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, spiky black hair with pixel tips, cyan visor clearly visible, black/green bomber jacket, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: solid defensive FIREWALL GLITCH BLOCK stance facing right:
- Frames 1-2: Raising left forearm and angled cursor blade across chest.
- Frames 3-6: Bracing steadily behind crossed arms with a subtle translucent hexagonal green-cyan firewall shimmer in front of forearms (face and visor clearly visible).
- Frames 7-8: Returning cleanly to fighting guard.
```

### 14. `hitstun` (Recibir golpe — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, spiky black hair, cyan visor staying securely on face, black/green bomber jacket, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN glitch recoil reaction:
- Frames 1-4: Upper body snapping backward to the left from impact with tiny green pixel sparks scattering off shoulder while visor stays on face, grimacing expression.
- Frames 5-8: Regaining footing and snapping cleanly right back into fighting guard.
```

### 15. `ko` (Derrota / Caída — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall backward:
- Frames 1-3: Knocked backward off sneakers toward the left, cursor blade dropping beside hip.
- Frames 4-6: Crashing flat onto back on invisible floor line with small pixel-spark bounce.
- Frames 7-8: Lying completely flat horizontal defeated with visor dimmed and eyes closed.
```

### 16. `cast_code` (Inicio ataque código / proyectil corto — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO readable text/words drawn.
Animation: quick ONE-HANDED GLITCH CUBE FLICK toward the RIGHT:
- Frames 1-2: Pulling front left hand slightly back as tiny neon green pixel cubes swirl tightly around fingertips.
- Frames 3-5: Snapping left palm forward toward the RIGHT launching a compact burst of green-cyan glitch sparks (keep VFX compact near hand so character never shrinks).
- Frames 6-8: Snapping cleanly back into guard.
```

### 17. `cast_sudo` (Especial `sa` / `sb` / `sd` — *NullPointer / FATAL / Memory Leak* — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO text/letters drawn.
Animation: dynamic GLITCH SURGE LAUNCH toward the RIGHT (keep burst compact near hands so character scale stays identical to idle):
- Frames 1-3: Drawing front left arm and cursor blade back as electric-cyan and acid-green code sparks condense tightly over palm.
- Frames 4-6: Thrusting palm decisively forward toward the RIGHT unleashing a crisp neon green-cyan shock pulse.
- Frames 7-8: Recovering smoothly back into fighting stance.
```

### 18. `espresso` (Especial `sc` «Hotfix» + activación Dominio — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. NO text.
Animation: slick "HOTFIX OVERCLOCK" power-up pose:
- Frames 1-2: Tapping temple of his translucent cyan visor with left fingers and smirking as eyes flash bright acid-green and cyan.
- Frames 3-5: Clenching fists smoothly at sides as compact digital pixel sparks crackle around cuffs and boots (NO giant aura blocking body).
- Frames 6-8: Snapping steadily back into fighting guard facing right.
```

### 19. `coldbrew` (Power-up secundario / carga calma — 8 frames)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. NO text.
Animation: calm DATA-SYNC recharge stance:
- Frames 1-3: Spinning pixelated cursor blade once cleanly in right hand while raising left hand calmly to chest.
- Frames 4-6: Exhaling cool cyan pixel mist as visor flickers steadily.
- Frames 7-8: Returning smoothly into guard stance facing right.
```

### 20. `throw` (Lanzar objeto del escenario — 8 frames, **SIN objeto extra en mano izquierda**)
```text
Keep the EXACT same character from the attached reference image (El Bug, black/green pixelated bomber jacket, cyan visor, dark cargo pants, green-soled sneakers, cursor short sword tucked at belt/back hand). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO floating cube or prop in throwing hands (empty gripping hands only).
Animation: 8-frame rapid STAGE OBJECT PICKUP & OVERHAND THROW toward the RIGHT:
- Frames 1-2: Agile squat reaching both empty open hands down-right to grab an invisible heavy object and hoist it fast.
- Frames 3-4: Coiling torso back with empty right/left throwing hand cocked behind shoulder.
- Frames 5-6: Sharp forward overhand hurl toward the RIGHT with empty open release hand and crisp neon green motion arc.
- Frames 7-8: Returning cleanly back into fighting guard facing right.
```

---

## 💀🟦 BLOQUE 2: Transformación «Kernel Panic 0x00» (`assets/characters/el_bug_domain/`) — 20 Hojas (`4×2`, 8 Frames)

> [!TIP]
> **Paso 1:** Adjunta [`referencias_personajes/el_bug_domain_base_referencia.png`](../referencias_personajes/el_bug_domain_base_referencia.png) para generar primero **`domain_idle`**.
> **Paso 2:** Usa el mismo frame de referencia (o el `domain_idle_00` limpio) para las otras **19 hojas transformadas**, manteniendo **siempre** el **halo semicircular azul/verde** detrás de su cabeza, las **hombreras BSOD (`0x00`)**, la **gabardina digital pixelada**, la **espada-cursor larga verde/cian con `0` y `1`** y la mano izquierda libre/cargando energía azul-violeta — con **EXTRA headroom** para no recortar nunca el halo ni la hoja larga.

### 1. `domain_idle` (Guardia Kernel Panic 0x00 — **Generar PRIMERO**)
```text
Keep the EXACT same awakened "KERNEL PANIC" character from the attached reference image (El Bug Domain form: spiky black hair cracking with neon green and electric-cyan lightning tips, broken cyber visor revealing BOTH fiercely glowing heterochromic eyes, black digital trench coat disintegrating into floating cyan/green pixel cubes at the lower hem, asymmetric electric-blue BSOD "0x00" and neon-green shoulder pauldrons, hovering broken semicircular blue-and-green code HALO behind his head/shoulders, dark tactical cargo pants, black/green combat boots, holding his enlarged glowing electric-green and cyan pixelated cursor greatsword pointing cleanly down-forward/right inside cell, and compact blue-violet error energy hovering near left palm). Avoid pure #FF00FF inside his body or VFX.
2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, front-three-quarter combat stance facing RIGHT, full body head-to-toe inside each cell with EXTRA generous headroom above the floating semicircular halo so NOTHING is ever clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: steady menacing 8-frame looping IDLE stance facing right — KEEP KNEES, HIPS, AND FEET LOCKED STEADY (NO crouching drops; head & halo height stays consistent with subtle 2-3% breathing cadence): subtle trench-hem pixel flicker, binary `0`/`1` sparks rising lightly along cursor greatsword, halo glowing steadily behind head across Frames 1 to 8.
```

### 2. `domain_walk`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: black digital trench coat with pixelated hem, BSOD 0x00 shoulder pauldrons, hovering semicircular blue/green code halo behind head, glowing eyes behind broken cyber visor, green/cyan cursor greatsword, combat boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: menacing 8-frame glitch-empowered FORWARD WALK facing right, digital coat hem fluttering smoothly and pixel sparks drifting off boots across Frames 1 to 8.
```

### 3. `domain_crouch`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD shoulder pauldrons, semicircular blue/green halo behind head, broken visor, cursor greatsword, combat boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: continuous descent into a low CROUCHING defensive Kernel Panic guard (NO kicking, NO punching):
- Frames 1-2: Dropping smoothly into low combat crouch.
- Frames 3-8: Holding tight crouch near floor with left forearm guarding visor and cursor greatsword braced low at side, halo centered behind shoulders.
```

### 4. `domain_jump`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD shoulder pauldrons, semicircular blue/green halo, broken visor, cursor greatsword, combat boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA generous headroom above halo so NOTHING is clipped at peak jump, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: vertical high-powered JUMP cycle facing right:
- Frames 1-2: Quick knee crouch charge with cyan pixel sparks under boots.
- Frames 3-4: Launching vertically upward cleanly, trench coattails flaring.
- Frames 5-6: Peak mid-air hover knees tucked neatly, halo completely inside top margin.
- Frames 7-8: Landing cleanly back into guard.
```

### 5. `domain_jump_fwd`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: blazing FORWARD GLITCH AIR-DASH SPIN toward the right:
- Frames 1-2: Forward launch off combat boots.
- Frames 3-5: Tucked forward airborne spin toward the right leaving a sharp electric-cyan and acid-green binary slash trail.
- Frames 6-8: Landing smoothly facing right in guard.
```

### 6. `domain_jump_back`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive leap toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front boot leaning backward.
- Frames 3-6: Airborne backward arc drifting left trailing cyan pixel cubes, keeping cursor greatsword poised facing right.
- Frames 7-8: Landing solidly back in fighting guard facing right.
```

### 7. `domain_l1`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, broken visor, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. Avoid pure #FF00FF inside VFX.
Animation: razor-fast LEFT BSOD-GAUNTLET JAB (L1) forward to the right:
- Frames 1-2: Coiling left fist near jaw.
- Frames 3-5: Snapping left punch straight forward to the right with a compact cyan-blue & green pixel shock cone.
- Frames 6-8: Retracting smoothly back into guard.
```

### 8. `domain_l2`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. Avoid pure #FF00FF inside VFX.
Animation: fierce stepping CURSOR GREATSWORD CROSS SLASH (L2) toward the right:
- Frames 1-2: Winding torso and long cursor blade back across chest.
- Frames 3-5: Driving a wide horizontal right-handed cursor-greatsword cleave to the right with a dazzling electric-cyan & acid-green binary slash arc (keep blade tip inside cell width).
- Frames 6-8: Recovering smoothly back into guard.
```

### 9. `domain_l3`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: crushing HIGH SYSTEM-CRASH ROUNDHOUSE KICK (L3) to the right:
- Frames 1-2: Chambering right knee high.
- Frames 3-5: Whipping combat boot horizontally across toward the right with a crisp electric-cyan and acid-green energy crescent arc.
- Frames 6-8: Planting cleanly back into guard.
```

### 10. `domain_heavy`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA generous headroom above halo and raised greatsword tip so NOTHING is clipped at y=0, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. Avoid pure #FF00FF inside VFX.
Animation: devastating HEAVY LAUNCHING "FATAL OVERWRITE" GREATSWORD UPPERCUT toward the right:
- Frames 1-2: Coiling cursor greatsword low at right side blazing with cyan-green binary fire.
- Frames 3-5: Stepping forward-right and cleaving upward-forward in a massive crescent energy wave keeping sword tip & halo completely inside top cell margin.
- Frames 6-8: Landing firmly back into fighting guard.
```

### 11. `domain_sweep`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: fast low BSOD-SPARK SLIDE SWEEP KICK along the floor to the right:
- Frames 1-2: Dropping low bracing on left hand.
- Frames 3-5: Sweeping boot swiftly along floor height carving a sharp trail of electric-cyan & acid-green pixel shards.
- Frames 6-8: Springing cleanly back upright into standing guard.
```

### 12. `domain_air`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air KERNEL PANIC DIVING CLEAVE angled down-right:
- Frames 1-2: Mid-air coiled slash stance.
- Frames 3-6: Driving cursor greatsword and lead boot diagonally downward-right with glowing electric-cyan & green speed streaks.
- Frames 7-8: Folding cleanly for landing.
```

### 13. `domain_block`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, broken visor, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: impenetrable "KERNEL FIREWALL" BLOCK stance facing right:
- Frames 1-2: Raising cursor greatsword vertically with left armored gauntlet braced behind blade.
- Frames 3-6: Holding behind a translucent glowing cyan-blue hexagonal error firewall glint (face, glowing eyes, and halo clearly visible).
- Frames 7-8: Returning smoothly to fighting guard.
```

### 14. `domain_hitstun`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, broken visor staying on face, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Upper body snapping backward to the left from impact as tiny cyan pixel shards flicker off shoulder pauldrons while visor stays on face.
- Frames 5-8: Steadying stance and snapping back into Kernel Panic guard.
```

### 15. `domain_ko`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, halo flickering out, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall backward:
- Frames 1-3: Launched backward off boots to the left as halo glitches apart.
- Frames 4-6: Hitting the floor flat on back with tiny pixel sparks scattering and small bounce.
- Frames 7-8: Lying completely flat horizontal defeated on the floor line with eyes shut.
```

### 16. `domain_cast_code`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO readable text/words drawn.
Animation: snappy ONE-HANDED FATAL ORB SNAP toward the RIGHT (keep burst compact near palm):
- Frames 1-2: Pulling left gauntlet back as cyan/violet error sparks condense around fingertips.
- Frames 3-5: Snapping left palm forward launching a crisp blue-green pixel surge to the RIGHT.
- Frames 6-8: Returning smoothly to fighting guard.
```

### 17. `domain_cast_sudo`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO text/letters drawn.
Animation: overwhelming KERNEL PANIC SURGE LAUNCH toward the RIGHT (compact energy pulse near hand so character scale stays steady):
- Frames 1-3: Drawing left gauntlet and greatsword back as intense BSOD-blue and acid-green energy compresses tightly in left palm.
- Frames 4-6: Thrusting palm decisively forward toward the RIGHT releasing a brilliant cyan-green error shockwave.
- Frames 7-8: Recovering smoothly into fighting guard.
```

### 18. `domain_espresso`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. NO text.
Animation: awakened "KERNEL OVERCLOCK" power-up:
- Frames 1-2: Touching broken visor calmly as both heterochromic eyes flare blinding green/cyan and halo spins briefly.
- Frames 3-5: Clenching fists as electric-cyan and acid-green binary arcs swirl compactly at shoulders and boots (body center clear).
- Frames 6-8: Snapping steadily back into guard facing right.
```

### 19. `domain_coldbrew`
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. NO text.
Animation: cool SYSTEM SYNC recharge:
- Frames 1-3: Resting cursor greatsword upright near shoulder while raising left hand to adjust coat collar.
- Frames 4-6: Blue/green binary mist rising softly around trench hem and halo pulsing steadily.
- Frames 7-8: Returning smoothly into guard facing right.
```

### 20. `domain_throw` (Lanzar objeto transformado — 8 frames, **SIN objeto extra en manos**)
```text
Keep the EXACT same awakened KERNEL PANIC character from the attached reference image (El Bug Domain form: pixelated trench coat, BSOD pauldrons, semicircular halo, cursor greatsword holstered/at side). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above halo, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO orb or prop drawn in his gripping hands.
Animation: 8-frame rapid STAGE OBJECT PICKUP & GLITCH HURL toward the RIGHT:
- Frames 1-2: Agile crouch reaching both empty open gauntleted hands down-right to hoist an invisible heavy object.
- Frames 3-4: Coiling torso back with empty throwing arm cocked behind shoulder.
- Frames 5-6: Explosive forward hurl toward the RIGHT with empty open release hand and crisp cyan-green speed arc.
- Frames 7-8: Returning cleanly to fighting guard facing right.
```

---

## 🎬 BLOQUE 3: Prompts de Video Cinemáticos (`16:9`, 4–5 seg c/u para `.ogv`)

> Nota: Las **Auras Base/Dominio**, **Proyectiles (`NullPointer` / `FATAL`)**, **Trampa (`Memory Leak`)** y el **Escenario de Dominio (`Kernel Panic 0x00`)** ya se generan e instalan directamente en `assets/vfx/el_bug/` y `assets/stages/el_bug_domain/`.

- **Intro (`assets/intros/el_bug/intro.mp4 → intro.ogv`):**
  ```text
  2D cel-shaded anime fighting game battle intro cutscene, dynamic camera push-in on El Bug (young urban glitch fighter with spiky black hair with green pixel tips, translucent cyan cyber visor over glowing heterochromic acid-green and pink eyes, black tech bomber jacket with </> logo, holding a glowing pixelated mouse-cursor short sword): he glitches cleanly into frame out of digital static, flips a glowing green ERR cube on his fingertips, draws his cursor blade across chest with a sharp neon green smirk into a ready combat stance, crisp sakuga anime lighting, no text overlay.
  ```
- **Dominio Total (`assets/domains/el_bug/domain.mp4 → domain.ogv`):**
  ```text
  2D cel-shaded anime ultimate transformation cutscene: El Bug raises two fingers to his broken cyber visor as his eyes ignite blazing green and magenta, a shockwave of blue BSOD screen shards and green binary code erupts from the floor transforming his jacket into a black digital trench coat with glowing 0x00 blue shoulder pauldrons, a rotating blue-and-green code halo ignites behind his head and his cursor sword lengthens into a blazing neon greatsword while the entire arena fractures into collapsing servers and blue error skies, high-impact cel-shaded sakuga animation, no text overlay.
  ```
- **Remate Final Base (`assets/fatalities/el_bug/fatality.mp4 → fatality.ogv`) & Dominio (`fatality_domain.mp4 → fatality_domain.ogv`) — *«Segmentation Fault (0x0000DEAD)»*:**
  ```text
  2D cel-shaded anime fighting game finishing move cutscene: El Bug dashes forward in a flash of acid-green glitch static, traps the opponent silhouette inside floating blue system-error windows, leaps spinning through multiple slash angles leaving glowing cyan-and-green cursor blade trails across the dark server backdrop, then snaps his fingers causing the error windows to implode into a blinding blue-green pixel burst shattering into harmless digital cubes, stylish non-gore cel-shaded anime action, no text overlay.
  ```
