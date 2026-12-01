# ⛰️⚡ Prompts Ultra Específicos — WILSON («Cumbre Sin Caretas»)

> [!IMPORTANT]
> **Flujo exacto para que quede 100% consistente con su foto real y el estilo del juego:**
> 1. **Foto base guardada:** [`referencias_personajes/wilson.jpg`](../referencias_personajes/wilson.jpg)
> 2. **Paso 1 (Forma Base):** Genera primero **`idle`** adjuntando [`referencias_personajes/wilson.jpg`](../referencias_personajes/wilson.jpg) en Gemini / Nano Banana.
> 3. **Paso 2 (Resto de Forma Base):** Pásame esa primera hoja de `idle` para recortarte **`wilson_base_referencia.png`** (1 solo frame limpio). Con ese frame adjunto generas las otras **18 hojas del Bloque 1**.
> 4. **Paso 3 (Transformación Dominio):** Genera **`domain_idle`** adjuntando `wilson_base_referencia.png`; pásamelo para recortarte **`wilson_domain_base_referencia.png`** y con ese generas las otras **17 hojas del Bloque 2**.
> 5. **Regla estricta:** `16:9`, cuadrícula **`4 columns x 2 rows`** (`8 celdas` amplias, **NO grid lines, NO text, NO floor shadows**), fondo sólido plano **`#FF00FF`**.
> 6. **Nota del juego:** Wilson es un luchador completo para **Versus**, **Torre Arcade** y **Crónicas** (no entra en el selector de **Modo Historia**).

---

## 🟢 BLOQUE 1: Wilson Forma Base (`assets/characters/wilson/`) — 19 Hojas (`4×2`, 8 Frames)

### 1. `idle` (Guardia deportiva impaciente — **Generar PRIMERO adjuntando `referencias_personajes/wilson.jpg`**)
```text
2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, arranged in a wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Character "Wilson": young Colombian man strictly matching the attached reference photo — medium-warm skin tone, athletic sporty build, short dark black wavy hair neatly styled to the side, thick expressive dark eyebrows, warm confident wide smile showing charming dimples on his cheeks, very light subtle stubble/mustache. Outfit: a fitted black athletic polo shirt with white-and-grey striped collar and white shoulder panels (just like his photo) tucked neatly into dark charcoal athletic jogger pants with subtle emerald-green side piping, a sleek black-and-green sport watch on his left wrist, and rugged black-emerald-yellow trail-running hiking sneakers.
Animation: seamless 8-frame looping IDLE sporty-boxer stance:
- All 8 frames keep the EXACT same energetic impatient fighting bounce facing right (light on the balls of his feet, fists raised in a nimble athletic guard, confident charismatic smile), bouncing rhythmically in place across Frames 1 to 8 as if eager for the fight to start immediately.
```

### 2. `walk` (Trote/paso atlético impaciente hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Wilson, short black wavy hair styled to the side, thick eyebrows, confident dimpled smile, light stubble, black athletic polo with white-grey collar and shoulder panels, black-green sport watch, dark charcoal joggers with emerald side stripe, trail-running sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame brisk athletic FORWARD WALK / light boxer-runner press facing right:
- Frames 1-4: Stepping briskly forward on right foot then driving left knee forward with impatient competitive energy, fists held tight near chin in guard.
- Frames 5-8: Alternating crisp forward stride on left foot and swinging right foot ahead cleanly, closing seamlessly back into Frame 1.
```

### 3. `crouch` (Agachado en guardia deportiva — 8 frames, SIN patada)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, dimpled smile, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: CROUCHING agile defensive stance (NO kicking, NO lunging):
- Frames 1-2: Dropping knees smoothly downward from standing athletic guard to half height.
- Frames 3-8: Holding a low, coiled sprinter-boxer crouch with knees bent, torso angled slightly forward, both fists up guarding chin, subtle impatient bounce.
```

### 4. `jump` (Salto vertical atlético — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: vertical athletic JUMP cycle:
- Frames 1-2: Deep knee bend anticipation before spring takeoff.
- Frames 3-4: Launching cleanly upward with strong legs and fists poised.
- Frames 5-6: Peak of jump mid-air with knees neatly tucked and focused grin.
- Frames 7-8: Descending and landing softly on both trail sneakers with knees bent.
```

### 5. `jump_fwd` (Salto acrobático hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: athletic FORWARD PARKOUR VAULT / tucked flip toward the right:
- Frames 1-2: Forward-leaning launch off the ground.
- Frames 3-5: Mid-air forward tucked parkour vault spin toward the right with subtle emerald-gold motion arc.
- Frames 6-8: Untucking smoothly and landing cleanly facing right in guard.
```

### 6. `jump_back` (Salto evasivo hacia atrás — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive hop toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front foot leaning backward.
- Frames 3-6: Airborne backward hop drifting left, knees tucked, fists in guard facing right.
- Frames 7-8: Landing lightly on both trail sneakers in fighting guard facing right.
```

### 7. `l1` (Golpe ligero 1 — Jab veloz — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: snappy fast LEFT JAB (L1) forward to the right:
- Frames 1-2: Chambering left fist slightly at chin.
- Frames 3-5: Extending a lightning-fast left jab straight right with crisp white-emerald motion trail, right fist guarding chin.
- Frames 6-8: Snapping left fist back smoothly into guard.
```

### 8. `l2` (Golpe ligero 2 — Recto derecho competitivo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: crisp stepping RIGHT CROSS PUNCH (L2) forward to the right:
- Frames 1-2: Pivoting hips and pulling right fist back.
- Frames 3-5: Driving right fist straight forward with torso twist and bright emerald-gold punch streak.
- Frames 6-8: Recovering cleanly back into fighting guard.
```

### 9. `l3` (Combo 3 — Patada futbolera / taekwondo al pecho — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: explosive athletic HIGH ROUNDHOUSE / SOCCER VOLLEY KICK (L3) to the right:
- Frames 1-2: Planting left sneaker and chambering right knee high.
- Frames 3-5: Whipping right trail sneaker horizontally to chest/head height toward the right with a sleek emerald-gold crescent arc.
- Frames 6-8: Folding knee and planting cleanly back into guard.
```

### 10. `heavy` (Golpe fuerte — Gancho / Embestida de Cumbre — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: powerful HEAVY LAUNCHING UPPERCUT / HAYMAKER forward to the right:
- Frames 1-2: Dropping hips low and coiling right fist down-back near hip.
- Frames 3-5: Stepping forward-right and blasting an explosive upward-forward uppercut with glowing emerald-and-gold wind arc.
- Frames 6-8: Follow-through landing firmly back into fighting guard.
```

### 11. `sweep` (Barrida deportiva deslizante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low athletic SOCCER SLIDE-TACKLE SWEEP along the ground to the right:
- Frames 1-2: Dropping low onto left hand and bent left leg.
- Frames 3-5: Extending right trail sneaker in a fast low sweep kick along the floor with emerald motion arc.
- Frames 6-8: Retracting leg and springing swiftly back up into standing guard.
```

### 12. `air` (Patada aérea — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dynamic mid-air FLYING KNEE / DROP KICK angled down-right:
- Frames 1-2: Mid-air knee tuck ready to strike.
- Frames 3-6: Extending flying kick diagonally downward-right with crisp emerald-white wind streak.
- Frames 7-8: Folding leg smoothly to land.
```

### 13. `block` (Bloqueo firme — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom above his hair so his head is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: sturdy athletic BLOCK guard:
- Frames 1-2: Raising both forearms tightly across face/chest.
- Frames 3-6: Bracing firmly behind crossed forearms with a subtle emerald-gold guard shimmer, full hair visible.
- Frames 7-8: Lowering arms back into fighting stance.
```

### 14. `hitstun` (Recibir golpe — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Head and torso snapping backward to the left from impact, annoyed wincing face.
- Frames 5-8: Catching footing and snapping right back into guard impatiently.
```

### 15. `ko` (Derrota / Caída al suelo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall:
- Frames 1-3: Knocked backward off his feet to the left, tilting horizontally in mid-air.
- Frames 4-6: Hitting the ground on his back with a small bounce.
- Frames 7-8: Lying flat on the floor unconscious with eyes closed.
```

### 16. `intro` (Entrada impaciente — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, thick eyebrows, dimpled smile, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: impatient friendly battle INTRO sequence:
- Frames 1-2: Standing tapping his left wrist sport watch impatiently with a playful smirk ("let's hurry up!").
- Frames 3-5: Twisting shoulders to stretch, cracking knuckles with a confident dimpled grin and subtle emerald-gold sparks.
- Frames 6-8: Hopping cleanly onto the balls of his feet into his bouncy fighting stance facing right.
```

### 17. `espresso` (Especial `sc` «Segundo Aire» — toma termo deportivo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, dimpled smile, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: sporty "SECOND WIND" hydration power-up:
- Frames 1-2: Pulling a sleek metallic emerald-and-black hiking sports flask/water bottle with his right hand and taking a quick energetic sip.
- Frames 3-5: Tossing the flask away off-frame / putting it away while energized emerald-gold wind aura swirls upward around him, flexing with a big grin.
- Frames 6-8: Dropping swiftly back into his fast fighting guard facing right.
```

### 18. `cast_sudo` (Especial `sa`/`sb`/`sd` «¡Sin Excusas!» / «¡Ritmo de Cumbre!» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, thick eyebrows, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: explosive athletic WIND-BALL / TRAIL SHOCKWAVE LAUNCH toward the right:
- Frames 1-3: Pivoting hips back and charging swirling emerald-green and golden mountain wind energy between his palms/foot.
- Frames 4-6: Thrusting both hands forward (or kicking an energy wave forward) toward the RIGHT, firing a fast glowing emerald-gold burst forward.
- Frames 7-8: Recovering cleanly back into his fighting guard.
```

### 19. `throw` (Lanzar objeto del escenario — 8 frames, **SIN objeto en manos**)
```text
Keep the EXACT same character from the attached reference image (Wilson, short black wavy hair, dimpled smile, black polo with white-grey collar/shoulders, sport watch, dark joggers with emerald stripe, trail sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame competitive rapid STAGE OBJECT PICKUP & ATHLETIC HURL toward the RIGHT:
- Frames 1-2: Quick agile squat reaching both open hands down-right to grab an invisible heavy object, lifting briskly to chest height.
- Frames 3-4: Coiling torso back like a quarterback/javelin thrower with right hand cocked high behind shoulder.
- Frames 5-6: Explosive forward throw toward the RIGHT with extended arm, open palm release, and crisp emerald-gold speed arc.
- Frames 7-8: Snapping cleanly back into his bouncy fighting stance facing right.
```

---

## 🔥⛰️ BLOQUE 2: Transformación «Espíritu de Cumbre / Sin Caretas» (`assets/characters/wilson_domain/`) — 18 Hojas

> [!TIP]
> **Paso 1:** Genera primero **`domain_idle`** adjuntando `wilson_base_referencia.png`.
> **Paso 2:** Pásame esa hoja para recortarte **`wilson_domain_base_referencia.png`**, y con ella generas las otras 17 hojas transformadas.

### 1. `domain_idle` (Guardia Cumbre Sin Caretas — **Generar PRIMERO con `wilson_base_referencia.png`**)
```text
Transform the exact same young Colombian man "Wilson" from the attached reference image (keeping his exact face, short dark black wavy hair styled to the side, thick eyebrows, confident grin with dimples) into an awakened PEAK HIKER / APEX ATHLETE anime transformation ("Summit Without Masks"):
- Wearing a sleek unzipped technical alpine windbreaker jacket in matte black and glowing emerald-green (#10B981) with bright golden-amber mountain trim and rolled-up sleeves, over a fitted black compression athletic shirt.
- Wearing a stylish emerald-and-gold sports headband (or reflective golden-tinted trail sunglasses pushed onto his forehead/eyes — choose cool sleek golden sports visor/headband so his confident eyes/smile still shine), black fingerless kinetic sports gloves with glowing golden-emerald knuckles, dark technical hiking/trail cargo joggers with subtle gold carabiner clip at the hip, and rugged glowing emerald-soled trail boots.
- Subtle crisp emerald mountain wind wisps and golden lightning sparks crackling cleanly around his forearms and boots (keep center clean).
2D cel-shaded anime fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame looping IDLE awakened fighting stance facing right, bouncing lightly on his feet with jacket flaps swaying and subtle emerald-gold summit wind sparks across Frames 1 to 8.
```

### 2. `domain_walk`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (matte black and glowing emerald-green unzipped alpine windbreaker with gold trim over black athletic shirt, emerald-gold headband, glowing knuckle sports gloves, dark technical trail joggers with hip carabiner, emerald-soled trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame aggressive fast FORWARD SPRINT-WALK facing right with jacket trailing slightly and crisp emerald wind sparks under trail boots across Frames 1 to 8.
```

### 3. `domain_crouch`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, emerald-gold headband, glowing sports gloves, technical trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low CROUCHING defensive stance (NO kicking):
- Frames 1-2: Dropping into a tight sprinter crouch.
- Frames 3-8: Holding a low coiled trail-runner fighting crouch close to the floor, gloved fists guarding chin, subtle bounce.
```

### 4. `domain_jump`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: vertical alpine JUMP cycle:
- Frames 1-2: Deep crouch launch with emerald wind sparks at boots.
- Frames 3-4: Blasting upward with windbreaker flaring.
- Frames 5-6: Peak mid-air knees tucked cleanly.
- Frames 7-8: Descending and landing firmly on both trail boots.
```

### 5. `domain_jump_fwd`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: high-speed FORWARD ACROBATIC VAULT FLIP toward the right:
- Frames 1-2: Forward-leaning launch.
- Frames 3-5: Mid-air forward tucked spin toward the right leaving a glowing emerald-and-gold wind ribbon trail.
- Frames 6-8: Landing cleanly facing right in guard.
```

### 6. `domain_jump_back`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive leap toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front boot leaning back.
- Frames 3-6: Airborne backward arc drifting left, jacket flaring, gloved fists guarding right.
- Frames 7-8: Landing softly in fighting guard facing right.
```

### 7. `domain_l1`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: blazing fast LEFT JAB (L1) forward to the right:
- Frames 1-2: Chambering left gloved fist.
- Frames 3-5: Snapping left punch straight forward with a crisp emerald-gold wind shock cone.
- Frames 6-8: Retracting smoothly back to guard.
```

### 8. `domain_l2`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: ferocious stepping RIGHT CROSS PUNCH (L2) forward to the right:
- Frames 1-2: Winding hips and right shoulder back.
- Frames 3-5: Driving golden-emerald glowing right fist straight forward with bright storm-wind streak.
- Frames 6-8: Recovering back into guard.
```

### 9. `domain_l3`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: blazing HIGH ROUNDHOUSE KICK (L3) to the right:
- Frames 1-2: Pivoting on left boot, chambering right knee.
- Frames 3-5: Snapping right emerald-soled boot horizontally to chest/head height with a bright emerald-and-gold wind slash crescent.
- Frames 6-8: Planting cleanly back into guard.
```

### 10. `domain_heavy`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: colossal HEAVY SUMMIT UPPERCUT / GALE CRUSHER forward to the right:
- Frames 1-2: Coiling low with roaring emerald-gold wind gathering around right fist.
- Frames 3-5: Lunging forward and blasting a huge upward-forward uppercut with an intense emerald-gold storm vortex arc.
- Frames 6-8: Landing firmly back into fighting guard.
```

### 11. `domain_sweep`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: fast low TRAIL-SLIDE SWEEP KICK along the floor:
- Frames 1-2: Dropping low onto left hand.
- Frames 3-5: Sweeping right trail boot along the ground with a sharp emerald-gold gust trail.
- Frames 6-8: Springing cleanly back up to standing guard.
```

### 12. `domain_air`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air APEX METEOR DROP KICK angled down-right:
- Frames 1-2: Tucking knee mid-air.
- Frames 3-6: Extending flying kick diagonally downward-right with glowing emerald-gold wind trail.
- Frames 7-8: Folding leg cleanly for landing.
```

### 13. `domain_block`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe with generous headroom above hair, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: unbreakable defensive BLOCK stance:
- Frames 1-2: Crossing glowing-knuckle forearms across chest.
- Frames 3-6: Bracing behind a shimmering emerald-gold wind barrier arc, head and headband fully visible.
- Frames 7-8: Returning smoothly to fighting guard.
```

### 14. `domain_hitstun`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Snapping upper body backward to the left from impact, windbreaker flaring.
- Frames 5-8: Steadying stance and snapping back into guard.
```

### 15. `domain_ko`
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall:
- Frames 1-3: Launched backward off his boots to the left.
- Frames 4-6: Hitting the floor on his back with a small bounce.
- Frames 7-8: Lying flat on the floor unconscious with eyes closed.
```

### 16. `domain_espresso` (Especial `sc` «Segundo Aire — Espíritu de Cumbre» — 8 frames)
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: awakened "SUMMIT OVERDRIVE" power surge:
- Frames 1-2: Dropping slightly and clenching both fists downward as emerald mountain winds spiral around his boots.
- Frames 3-5: Throwing arms out wide in a triumphant battle roar as blazing emerald-green and gold summit wind currents burst upward cleanly around him.
- Frames 6-8: Snapping back into his electric fighting guard with glowing eyes and grin.
```

### 17. `domain_cast_sudo` (Especial `sa`/`sb`/`sd` — 8 frames)
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: launching blazing emerald-gold mountain gale shockwaves toward the right:
- Frames 1-3: Drawing right fist/arm back as intense emerald-green and golden summit storm energy compresses around his hand.
- Frames 4-6: Thrusting forward-right, blasting a fierce emerald-and-gold tempest crescent wave toward the RIGHT.
- Frames 7-8: Recovering smoothly into fighting guard.
```

### 18. `domain_throw` (Lanzar objeto del escenario transformado — 8 frames, **SIN objeto en manos**)
```text
Keep the EXACT same transformed APEX HIKER Wilson from the attached reference image (black-emerald-gold alpine windbreaker, headband, glowing sports gloves, trail joggers, trail boots). 2D cel-shaded anime fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame awakened STAGE OBJECT PICKUP & GALE-HURL toward the RIGHT:
- Frames 1-2: Agile squat grabbing an invisible heavy object with both gloved open hands and lifting fast.
- Frames 3-4: Winding back overhead/behind shoulder with windbreaker tail flaring.
- Frames 5-6: Explosive forward hurl toward the RIGHT with outstretched arm, open palm release, and crisp emerald-gold motion arc.
- Frames 7-8: Returning cleanly to his awakened fighting guard facing right.
```

---

## ✨⛰️ BLOQUE 3: Aura, Proyectiles, Trampa, Escenario de Dominio y Videos (`.ogv`)

### 1. Aura Animada (`wilson_aura`, 8 frames `4×2`, centro hueco)
```text
2D anime fighting game character aura VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character inside — completely hollow center so a fighter sprite can be placed inside it) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO semi-transparent magenta glow.
Animation: seamless 8-frame looping ALPINE SUMMIT GALE & GOLD LIGHTNING AURA:
- Frames 1-8: An energetic vertical anime battle aura featuring a glowing emerald-green (#10B981) and gold compass/summit wind ring at the base, surging crisp cel-shaded emerald gale wind ribbons and golden-yellow lightning sparks spiraling upward on the left and right sides around an empty center, plus tiny golden mountain wind particles drifting upward in a smooth 8-frame loop.
```

### 2. Proyectil Ligero (`sa`: *Balón / Onda «¡Sin Excusas!»*, 8 frames `4×2`)
```text
2D anime fighting game projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background. A fast spinning glowing emerald-green and gold athletic energy sphere/soccer-trail comet flying toward the RIGHT:
- Frames 1-2: Forming from sharp golden-emerald wind sparks.
- Frames 3-6: Flying rapidly right leaving a sleek emerald-and-gold cyclone wake.
- Frames 7-8: Bursting into golden-green shockwaves and wind rings on impact.
```

### 3. Proyectil Pesado (`sb`: *Ráfaga «¡Ritmo de Cumbre!»*, 8 frames `4×2`)
```text
2D anime fighting game heavy projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background. A massive emerald-green and bright gold vertical mountain gale crescent slash wave flying toward the RIGHT:
- Frames 1-2: Charging into a roaring emerald-gold tempest crescent.
- Frames 3-6: Surging forward right at blazing speed with trailing golden lightning sparks.
- Frames 7-8: Detonating into a huge emerald-gold vortex burst on impact.
```

### 4. Trampa de Suelo (`sd`: *Baliza / Mosquetón de Senderismo «¡Fuera Caretas!»*, 8 frames `4×2`)
```text
2D anime fighting game ground trap VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background. A flat-perspective glowing emerald-green and gold climbing carabiner / trail beacon planted on the floor:
- Frames 1-2: Heavy golden-and-emerald trail beacon slamming into the ground with an emerald shock ring.
- Frames 3-6: Beacon pulsing on the ground with a spinning emerald compass-ring seal and rising golden warning sparks.
- Frames 7-8: Erupting upward into a fierce emerald-and-gold mountain geyser blast when triggered.
```

### 5. Escenario de Dominio — *«Cumbre Sin Caretas»* (`assets/stages/wilson_domain/`, 4 capas `16:9`)
- **`sky.png`** *(16:9 sin `#FF00FF`)*:
  `2D cel-shaded anime fighting-game SKY background of a dramatic Andean mountain summit at golden sunrise breaking through emerald-teal storm clouds, glowing sunbeams, distant snow-dusted peaks and sea of clouds. Strictly NO foreground rocks, NO characters, NO text.`
- **`far.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game FAR LAYER on a solid flat #FF00FF magenta background (center 65% empty): jagged misty mountain ridge silhouettes and windswept pine/páramo cliffs framing only the far left and right sides, bottom and sky area 100% #FF00FF.`
- **`mid.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game MIDGROUND LAYER on a solid flat #FF00FF magenta background (center 65% empty): weathered summit trail wooden signposts, fluttering emerald-and-gold expedition prayer flags, and mossy rocky outcrops with glowing emerald trail markers only on left and right edges.`
- **`floor.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game FLOOR LAYER on a solid flat #FF00FF magenta background (top 68% solid #FF00FF): flat wide rocky mountain summit stone plateau & compacted hiking trail floor in strong 1-point perspective with subtle glowing emerald-gold carved summit circle lines along the bottom 32%.`

### 6. Prompts de Video Cinemáticos (`16:9`, 4–5 seg c/u para convertir a `.ogv`)
- **Intro (`assets/intros/wilson/intro.mp4 → intro.ogv`):**
  `2D cel-shaded anime fighting game battle intro cutscene, dynamic camera push-in on Wilson (young Colombian man in black-white athletic polo, black hair, dimpled confident smile) looking impatiently at his sport watch, then flashing a big grin, tightening his fists with emerald-green mountain wind swirling around his sneakers as he hops into fighting stance ready to go.`
- **Expansión de Dominio (`assets/domains/wilson/domain.mp4 → domain.ogv`):**
  `2D cel-shaded anime ultimate transformation cutscene: Wilson snaps his fingers impatiently ("no more masks!"), emerald wind and golden lightning erupt around him transforming his outfit into the black-emerald-gold alpine windbreaker with glowing headband and gloves, zooming out to reveal a breathtaking storm-lit Andean mountain peak above a sea of clouds.`
- **Fatality Base (`assets/fatalities/wilson/fatality.mp4 → fatality.ogv`) & Dominio (`fatality_domain.mp4 → fatality_domain.ogv`):**
  `2D cel-shaded anime fighting game finishing move cutscene: Wilson sprints across a rocky mountain ridge at blinding speed with emerald wind trails, delivers a soaring uppercut launching the defeated silhouette high above the clouds, then leaps up and slams down a massive emerald-and-gold summit meteor kick causing a dramatic mountain-crest shockwave flash.`
