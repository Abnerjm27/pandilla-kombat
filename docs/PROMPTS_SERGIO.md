# 🎧✝️ Prompts Ultra Específicos — SERGIO («Gótico Neón 39»)

> [!IMPORTANT]
> **Flujo exacto para que quede 100% consistente con su foto real y el estilo del juego:**
> 1. **Foto base guardada:** [`referencias_personajes/sergio.jpg`](../referencias_personajes/sergio.jpg)
> 2. **Paso 1 (Forma Base):** Genera primero **`idle`** adjuntando [`referencias_personajes/sergio.jpg`](../referencias_personajes/sergio.jpg) en Gemini / Nano Banana.
> 3. **Paso 2 (Resto de Forma Base):** Pásame esa primera hoja de `idle` para recortarte **`sergio_base_referencia.png`** (1 solo frame limpio). Con ese frame adjunto generas las otras **18 hojas del Bloque 1**.
> 4. **Paso 3 (Transformación Dominio):** Genera **`domain_idle`** adjuntando `sergio_base_referencia.png`; pásamelo para recortarte **`sergio_domain_base_referencia.png`** y con ese generas las otras **17 hojas del Bloque 2**.
> 5. **Regla estricta:** `16:9`, cuadrícula **`4 columns x 2 rows`** (`8 celdas` amplias con margen entre poses, **NO grid lines, NO text, NO floor shadows**), fondo sólido plano **`#FF00FF`** magenta puro.
> 6. **Nota del juego:** Sergio (`c14`) entra completo en **Versus**, **Torre Arcade** y **Crónicas** (excluido por ahora del selector de **Modo Historia**).

---

## 🎧 BLOQUE 1: Sergio Forma Base (`assets/characters/sergio/`) — 19 Hojas (`4×2`, 8 Frames)

### 1. `idle` (Guardia serena/cool — **Generar PRIMERO adjuntando `referencias_personajes/sergio.jpg`**)
```text
2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Character "Sergio": young Colombian man strictly matching the attached reference photo — light-medium skin tone, stylized calm cool expression, long layered black wolfcut/mullet hair reaching his neck and shoulders, black rectangular eyeglasses, a small silver hanging cross earring in his ear. Outfit: an open unbuttoned white long-sleeve button-up shirt with rolled-up sleeves worn over a black graphic t-shirt with grey-silver urban print, a long silver chain necklace with a crystal pendant, silver rings on his fingers, black and light-blue beaded wrist bracelets, relaxed light beige/off-white casual pants, and black urban sneakers with crisp white and turquoise accents.
Animation: seamless 8-frame looping IDLE cool poised fighting stance facing right:
- All 8 frames keep the EXACT same upright proportions and relaxed yet alert martial guard (hands raised at chest level showing his silver rings and bracelets, open white shirt hem swaying subtly), breathing rhythmically in place across Frames 1 to 8.
```

### 2. `walk` (Caminata rítmica hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Sergio, long black layered wolfcut hair, black rectangular eyeglasses, small silver cross earring, open white shirt with rolled sleeves over black silver-print t-shirt, long silver crystal necklace, silver rings, black/light-blue beaded bracelets, light beige casual pants, black sneakers with white-turquoise accents). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: seamless 8-frame smooth rhythmic FORWARD WALK facing right:
- Frames 1-4: Stepping forward calmly onto right sneaker with relaxed stylish posture, white overshirt flowing lightly back, fists/hands raised in crisp guard.
- Frames 5-8: Alternating stride cleanly onto left sneaker and cycling seamlessly back into Frame 1 with consistent head height.
```

### 3. `crouch` (Agachado en guardia — 8 frames, SIN patada)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: agile CROUCHING defensive guard stance (NO kicking, NO punching):
- Frames 1-2: Bending both knees smoothly downward from standing guard.
- Frames 3-8: Holding a low balanced crouch close to the floor with knees bent, both hands guarding chin/chest, white shirt tails resting neatly, subtle breathing bounce facing right.
```

### 4. `jump` (Salto vertical — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so head, wolfcut hair, and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: vertical sleek JUMP cycle facing right:
- Frames 1-2: Quick knee bend anticipation before takeoff.
- Frames 3-4: Springing upward cleanly with white overshirt flaring slightly.
- Frames 5-6: Peak mid-air hover with knees tucked and hair flowing naturally.
- Frames 7-8: Descending and landing softly on both sneakers back into fighting guard.
```

### 5. `jump_fwd` (Salto acrobático hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: sleek FORWARD ACROBATIC VAULT / tucked flip toward the right:
- Frames 1-2: Forward push-off from the ground.
- Frames 3-5: Mid-air forward tucked spin toward the right leaving a crisp neon-turquoise and silver motion arc.
- Frames 6-8: Untucking smoothly and landing cleanly facing right in guard.
```

### 6. `jump_back` (Salto evasivo hacia atrás — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: quick BACKWARD evasive hop toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front sneaker leaning back.
- Frames 3-6: Airborne backward arc drifting left, knees tucked lightly, hands guarding facing right, white overshirt flowing.
- Frames 7-8: Landing softly on both sneakers in fighting guard facing right.
```

### 7. `l1` (Golpe ligero 1 — Jab izquierdo rápido — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: snappy fast LEFT JAB (L1) forward to the right:
- Frames 1-2: Coiling ringed left hand back near chin.
- Frames 3-5: Snapping a crisp left jab straight forward toward the right with a sleek neon-turquoise and silver motion streak, right hand guarding chin.
- Frames 6-8: Retracting smoothly back into fighting guard.
```

### 8. `l2` (Golpe ligero 2 — Corte / recto derecho — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: crisp stepping RIGHT KNIFE-HAND / CROSS STRIKE (L2) forward to the right:
- Frames 1-2: Pivoting shoulders back charging right hand.
- Frames 3-5: Driving right hand forward with torso twist and a sharp silver-and-turquoise crescent streak.
- Frames 6-8: Recovering cleanly back into fighting stance.
```

### 9. `l3` (Combo 3 — Patada alta elegante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: stylish HIGH ROUNDHOUSE KICK (L3) to the right:
- Frames 1-2: Planting left foot and chambering right knee up smoothly.
- Frames 3-5: Whipping right leg in a clean high arc kick toward the right with a bright neon-turquoise and silver crescent trail.
- Frames 6-8: Planting foot smoothly back down into fighting guard.
```

### 10. `heavy` (Golpe fuerte — Impacto ascendente plata-turquesa — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: powerful HEAVY LAUNCHING PALM UPPERCUT toward the right:
- Frames 1-2: Dropping hips slightly and coiling ringed right hand low near waist.
- Frames 3-5: Stepping forward-right and unleashing an explosive upward-forward palm uppercut with a vivid turquoise-cyan and silver shock arc.
- Frames 6-8: Clean follow-through returning into fighting guard.
```

### 11. `sweep` (Barrida baja elegante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: low agile SLIDING SWEEP KICK along the ground to the right:
- Frames 1-2: Dropping low bracing on left hand and bent leg.
- Frames 3-5: Extending right sneaker swiftly along floor height in a clean low sweep kick with neon-turquoise streak.
- Frames 6-8: Tucking leg and springing smoothly back up into standing guard.
```

### 12. `air` (Patada aérea — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: stylish mid-air FLYING DROP KICK angled down-right:
- Frames 1-2: Mid-air tucked knee wind-up.
- Frames 3-6: Extending flying kick diagonally downward-right with a sleek neon-turquoise and silver wind ribbon.
- Frames 7-8: Folding leg cleanly for landing.
```

### 13. `block` (Bloqueo con antebrazos — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so head, wolfcut hair, and eyeglasses are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: firm cool defensive BLOCK guard facing right:
- Frames 1-2: Raising both forearms tightly in front of torso/chin showing silver rings and bracelets (eyeglasses visible above guard).
- Frames 3-6: Bracing solidly against impact with a subtle turquoise-and-silver barrier glint.
- Frames 7-8: Lowering forearms cleanly back into fighting stance.
```

### 14. `hitstun` (Recibir golpe — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses staying on face, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Head and torso snapping backward to the left from impact, long hair and open white shirt flaring while eyeglasses stay cleanly on his face.
- Frames 5-8: Regaining balance and snapping right back into guard.
```

### 15. `ko` (Derrota / Caída al suelo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: dramatic KNOCKOUT fall backward:
- Frames 1-3: Knocked off his feet backward toward the left, tilting horizontally in mid-air.
- Frames 4-6: Hitting the floor on his back with a small impact bounce, long hair fanned cleanly.
- Frames 7-8: Lying flat on the ground defeated with eyes closed.
```

### 16. `intro` (Entrada con celular Hatsune Miku — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: cool battle INTRO sequence facing right:
- Frames 1-2: Standing calmly holding a black smartphone with a cute turquoise anime girl sticker on the back case near face level, calm cool expression.
- Frames 3-5: Slipping the phone smoothly into his pocket while pushing up his eyeglasses with one finger as subtle neon-turquoise sparks glint off his silver rings.
- Frames 6-8: Raising both hands smoothly into his poised fighting stance facing right.
```

### 17. `espresso` (Especial `sc` «Playlist Aesthetic» — acomoda gafas + aura synth — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: stylish "PLAYLIST AESTHETIC" GLASSES ADJUST & SYNTH BUFF activation:
- Frames 1-2: Raising index/middle fingers with silver rings to adjust his black eyeglasses up his nose smoothly.
- Frames 3-5: Eyeglasses flash crisp neon-turquoise while small clean turquoise equalizer bars and silver crystal sparkles swirl gently right around his torso/feet (NO huge aura hiding him).
- Frames 6-8: Lowering hands back smoothly into fighting stance facing right.
```

### 18. `cast_sudo` (Especial `sa`/`sb`/`sd` «Frecuencia 39» / «Sello Sintético» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: sleek NEON-TURQUOISE & SILVER SHOCKWAVE CAST toward the right (keep effects compact near hand so character stays full-sized):
- Frames 1-3: Pulling ringed right hand back near chest as a compact bright turquoise-and-silver crystal energy ring spins over his palm.
- Frames 4-6: Thrusting open palm decisively toward the RIGHT, firing a crisp neon-turquoise & silver pulse wave forward.
- Frames 7-8: Snapping cleanly back into fighting guard.
```

### 19. `throw` (Lanzar objeto del escenario — 8 frames, **SIN objeto en manos**)
```text
Keep the EXACT same character from the attached reference image (Sergio, long black wolfcut hair, black eyeglasses, cross earring, open white shirt over black t-shirt, silver crystal necklace, rings/bracelets, light beige pants, black-turquoise sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame rapid STAGE OBJECT PICKUP & OVERHAND THROW toward the RIGHT:
- Frames 1-2: Quick agile squat reaching both empty open hands down-right to grab an invisible heavy object and lift it to chest level.
- Frames 3-4: Coiling torso back with right ringed hand cocked behind shoulder.
- Frames 5-6: Explosive forward overhand throw toward the RIGHT with empty open release hand and crisp neon-turquoise speed arc.
- Frames 7-8: Snapping cleanly back into fighting guard facing right.
```

---

## 💠🌑 BLOQUE 2: Transformación «Gótico Neón 39» (`assets/characters/sergio_domain/`) — 18 Hojas

> [!TIP]
> **Paso 1:** Genera primero **`domain_idle`** adjuntando `sergio_base_referencia.png`.
> **Paso 2:** Pásame esa hoja para recortarte **`sergio_domain_base_referencia.png`**, y con ella generas las otras 17 hojas transformadas.

### 1. `domain_idle` (Guardia Gótico Neón 39 — **Generar PRIMERO con `sergio_base_referencia.png`**)
```text
Transform the exact same young Colombian man "Sergio" from the attached reference image (keeping his exact stylized face, cool poised look, long layered black wolfcut/mullet hair now flowing with subtle neon-turquoise #00F0D4 tips/highlights, silver hanging cross earring now glowing silver-cyan) into an awakened "NEON GOTHIC 39" anime fighting transformation:
- Wearing his signature black rectangular eyeglasses now framed with subtle glowing neon-turquoise (#00F0D4) inner rim highlights (eyes still clearly visible behind lenses).
- His open white shirt evolves into a sleek long asymmetrical WHITE-AND-BLACK gothic cyber trenchcoat with rolled sleeves, crisp neon-turquoise equalizer trim lines along the lapels/hem, and silver belt buckles, worn over a fitted black gothic-cyber shirt with glowing silver-crystal pendant.
- Wearing black fingerless gothic leather gloves showing his glowing silver rings, stacked turquoise-black beaded bracelets, dark charcoal fitted pants with subtle silver hip chain accent, and sleek black combat boots with glowing neon-turquoise soles.
- Keep center body clean and readable (NO huge flames obscuring outfit).
2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and coat are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame looping IDLE awakened fighting stance facing right, coat hems and long hair swaying rhythmically with tiny silver-turquoise sparks around his fingerless gloves across Frames 1 to 8.
```

### 2. `domain_walk`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black wolfcut hair with turquoise highlights, neon-rimmed black eyeglasses, glowing silver cross earring, asymmetrical white-and-black cyber trenchcoat with neon-turquoise equalizer trim over black shirt & glowing crystal pendant, fingerless black gloves with silver rings, dark pants with silver hip chain, neon-turquoise-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame brisk menacing yet stylish FORWARD WALK facing right, trenchcoat tails trailing fluidly and subtle neon-turquoise floor glints beneath boots across Frames 1 to 8.
```

### 3. `domain_crouch`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low CROUCHING defensive stance (NO kicking, NO punching):
- Frames 1-2: Dropping smoothly into a compact crouch.
- Frames 3-8: Holding a low poised crouch close to the ground with gloved ringed hands guarding chin, trenchcoat hem draped neatly, subtle bounce facing right.
```

### 4. `domain_jump`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom so hair is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: sleek vertical gothic JUMP cycle facing right:
- Frames 1-2: Crouch anticipation with cyan sparks at boots.
- Frames 3-4: Soaring upward with white-black coat flaring dramatically.
- Frames 5-6: Peak mid-air hover knees tucked, hair billowing.
- Frames 7-8: Descending cleanly onto both neon-soled boots back into guard.
```

### 5. `domain_jump_fwd`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: high-speed FORWARD VAULT FLIP toward the right:
- Frames 1-2: Forward launch off boots.
- Frames 3-5: Mid-air forward tucked spin toward the right leaving a glowing neon-turquoise and silver soundwave ribbon trail.
- Frames 6-8: Untucking and landing cleanly facing right in guard.
```

### 6. `domain_jump_back`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive leap toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front boot leaning backward.
- Frames 3-6: Airborne backward arc drifting left, coat flaring, gloved hands guarding right.
- Frames 7-8: Landing softly in fighting guard facing right.
```

### 7. `domain_l1`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: razor-fast LEFT SLASH JAB (L1) forward to the right:
- Frames 1-2: Chambering left gloved hand.
- Frames 3-5: Snapping left strike straight forward with a glowing neon-turquoise and silver blade-like energy trail.
- Frames 6-8: Retracting smoothly back into guard.
```

### 8. `domain_l2`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: fierce stepping RIGHT CROSS STRIKE (L2) forward to the right:
- Frames 1-2: Winding torso back.
- Frames 3-5: Driving right silver-ringed gloved fist forward with bright turquoise-violet & silver frequency shock streak.
- Frames 6-8: Recovering cleanly back into guard.
```

### 9. `domain_l3`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: stylish HIGH SPINNING ROUNDHOUSE KICK (L3) to the right:
- Frames 1-2: Planting left boot, chambering right knee high.
- Frames 3-5: Whipping neon-soled black boot horizontally across toward the right with a bright neon-turquoise and silver crescent equalizer slash.
- Frames 6-8: Planting cleanly back into fighting guard.
```

### 10. `domain_heavy`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: colossal HEAVY CRESCENDO UPPERCUT SLASH toward the right:
- Frames 1-2: Coiling low as silver-turquoise soundwave light gathers around right hand.
- Frames 3-5: Lunging forward and unleashing a massive upward-forward slash uppercut with a radiant neon-turquoise, silver, and deep-violet crescent arc.
- Frames 6-8: Landing firmly back into fighting guard.
```

### 11. `domain_sweep`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: fast low CYBER SLIDE SWEEP KICK along the floor to the right:
- Frames 1-2: Dropping low onto left gloved hand.
- Frames 3-5: Sweeping right neon-soled boot along floor height with a sharp turquoise-silver light arc.
- Frames 6-8: Springing cleanly back up into standing guard.
```

### 12. `domain_air`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air NEON METEOR DROP KICK angled down-right:
- Frames 1-2: Mid-air tucked knee wind-up.
- Frames 3-6: Extending flying kick diagonally downward-right with glowing neon-turquoise & silver energy ribbon.
- Frames 7-8: Folding leg cleanly for landing.
```

### 13. `domain_block`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom so hair is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: sleek defensive BLOCK stance facing right:
- Frames 1-2: Crossing black-gloved forearms across chest/chin.
- Frames 3-6: Bracing behind a crisp neon-turquoise & silver geometric cross-equalizer shield shimmer, eyeglasses and hair fully visible.
- Frames 7-8: Returning smoothly to fighting guard.
```

### 14. `domain_hitstun`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses staying on face, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Upper body snapping backward to the left from impact, long coat tails and wolfcut hair flaring while eyeglasses remain cleanly on face.
- Frames 5-8: Steadying stance and snapping back into guard.
```

### 15. `domain_ko`
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall backward:
- Frames 1-3: Launched backward off his boots to the left.
- Frames 4-6: Hitting the floor on his back with coat spread neatly and a small bounce.
- Frames 7-8: Lying flat defeated on the floor with eyes closed.
```

### 16. `domain_espresso` (Especial `sc` «Frecuencia 39 Desatada» — 8 frames)
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: awakened "FREQUENCY 39 OVERDRIVE" power surge:
- Frames 1-2: Raising two gloved fingers to flash his neon-turquoise eyeglasses while turquoise-silver sparkles rise neatly around his cuffs.
- Frames 3-5: Throwing arms slightly wide as crisp neon-turquoise equalizer wave rings and silver crystal glints surge symmetrically at his sides (character center 100% clear).
- Frames 6-8: Snapping cleanly back into his fighting guard facing right.
```

### 17. `domain_cast_sudo` (Especial `sa`/`sb`/`sd` — 8 frames)
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: launching radiant neon-turquoise and silver crescendo shockwaves toward the right (compact muzzle glow near hand so character never shrinks):
- Frames 1-3: Drawing ringed gloved hand back near chest as intense turquoise-cyan & silver gothic soundwave energy compresses over his palm.
- Frames 4-6: Thrusting forward-right, firing a sharp glowing neon-turquoise & silver pulse wave toward the RIGHT.
- Frames 7-8: Recovering smoothly into fighting guard.
```

### 18. `domain_throw` (Lanzar objeto transformado — 8 frames, **SIN objeto en manos**)
```text
Keep the EXACT same transformed NEON GOTHIC 39 Sergio from the attached reference image (long black-turquoise hair, neon eyeglasses, white-black cyber trenchcoat with turquoise trim, fingerless gloves & silver rings, dark pants, neon-soled black boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame awakened STAGE OBJECT PICKUP & OVERHAND HURL toward the RIGHT:
- Frames 1-2: Agile squat grabbing an invisible heavy object with both black-gloved open hands and lifting fast.
- Frames 3-4: Winding back overhead/behind shoulder with white-black trenchcoat tail flaring.
- Frames 5-6: Explosive forward hurl toward the RIGHT with empty open release hand and crisp neon-turquoise & silver motion arc.
- Frames 7-8: Returning cleanly to fighting guard facing right.
```

---

## ✨💠 BLOQUE 3: Aura, Proyectiles, Trampa, Escenario de Dominio y Videos (`.ogv`)

### 1. Aura Animada (`sergio_aura`, 8 frames `4×2`, centro hueco)
```text
2D anime fighting game character aura VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character inside — completely hollow center so a fighter sprite can be placed inside it) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO semi-transparent magenta glow.
Animation: seamless 8-frame looping NEON GOTHIC 39 SYNTH EQUALIZER AURA:
- Frames 1-8: An energetic vertical anime aura featuring a glowing neon-turquoise (#00F0D4) and silver circular soundwave equalizer ring at floor level, crisp cel-shaded turquoise-cyan equalizer frequency bars, silver gothic cross sparks, and sleek cyan-violet energy ribbons rising cleanly on the left and right flanks around a completely hollow center in a smooth 8-frame loop.
```

### 2. Proyectil Ligero (`sa`: *Disco «Frecuencia 39»*, 8 frames `4×2`)
```text
2D anime fighting game projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO semi-transparent magenta glow. A fast spinning glowing neon-turquoise (#00F0D4) and silver equalizer vinyl/ring disc with a sharp silver cross emblem in the core flying toward the RIGHT:
- Frames 1-2: Forming rapidly from silver-cyan sparks.
- Frames 3-6: Flying rapidly right leaving a sleek neon-turquoise and violet soundwave trail.
- Frames 7-8: Shattering into crisp turquoise-silver shockwave rings on impact.
```

### 3. Proyectil Pesado (`sb`: *Onda «Crescendo de Plata»*, 8 frames `4×2`)
```text
2D anime fighting game heavy projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO semi-transparent magenta glow. A massive neon-turquoise (#00F0D4), silver-white, and deep-violet vertical gothic soundwave crescent slash surging toward the RIGHT:
- Frames 1-2: Charging with silver chain-like sparkles and equalizer bars.
- Frames 3-6: Surging fast to the right trailing sharp cyan-silver sonic ripples.
- Frames 7-8: Detonating into a large turquoise-silver sonic vortex burst on impact.
```

### 4. Trampa de Suelo (`sd`: *Sello «Ecualizador Sintético»*, 8 frames `4×2`)
```text
2D anime fighting game ground trap VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO semi-transparent magenta glow. A flat-perspective glowing neon-turquoise and silver gothic cross-equalizer seal planted on the floor:
- Frames 1-2: Dropping cleanly onto the floor with a crisp cyan-silver ring ripple.
- Frames 3-6: Seal spinning slowly on the ground with small rising silver music/spark motes and glowing turquoise perimeter bars.
- Frames 7-8: Erupting upward into a fierce vertical neon-turquoise and silver sonic pillar blast when triggered.
```

### 5. Escenario de Dominio — *«Catedral Sintética 39»* (`assets/stages/sergio_domain/`, 4 capas `16:9`)
- **`sky.png`** *(16:9 sin `#FF00FF`)*:
  `2D cel-shaded anime fighting-game SKY background of a moody futuristic midnight gothic sky bathed in neon-turquoise (#00F0D4) and deep cyber-violet aurora light beams, glowing digital soundwave constellations, distant moonlight breaking through dramatic dark clouds. Strictly NO foreground buildings, NO characters, NO text.`
- **`far.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game FAR LAYER on a solid flat #FF00FF magenta background (center 65% empty): soaring dark gothic cathedral spires and neon-lit cyber-stained-glass arches silhouettes framing only the far left and right edges, center, bottom and sky area 100% solid #FF00FF.`
- **`mid.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game MIDGROUND LAYER on a solid flat #FF00FF magenta background (center 65% empty): broken obsidian cathedral pillars wrapped in silver chains and glowing holographic neon-turquoise vertical soundwave equalizer screens on the far left and right sides only.`
- **`floor.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game FLOOR LAYER on a solid flat #FF00FF magenta background (top 68% solid #FF00FF): dark reflective gothic marble cathedral walkway in strong 1-point perspective inlaid with crisp glowing neon-turquoise equalizer lines and silver geometric rune borders along the bottom 32%.`

### 6. Prompts de Video Cinemáticos (`16:9`, 4–5 seg c/u para convertir a `.ogv`)
- **Intro (`assets/intros/sergio/intro.mp4 → intro.ogv`):**
  `2D cel-shaded anime fighting game battle intro cutscene, dynamic camera push-in on Sergio (young Colombian man with long black wolfcut hair, black rectangular eyeglasses, silver cross earring, open white shirt over black t-shirt, silver rings) calmly glancing at his black phone with a turquoise anime sticker, tucking it away, pushing his glasses up with a flash of cyan-silver light as he enters a sleek poised fighting stance.`
- **Expansión de Dominio (`assets/domains/sergio/domain.mp4 → domain.ogv`):**
  `2D cel-shaded anime ultimate transformation cutscene: Sergio adjusts his eyeglasses with a cool smirk, silver rings and crystal pendant flare bright neon-turquoise (#00F0D4), equalizer waves shatter the air transforming him into his long asymmetrical white-and-black gothic cyber trenchcoat with glowing turquoise-rimmed glasses and fingerless gloves, zooming out into a towering neon-lit gothic cathedral filled with holographic soundwaves.`
- **Fatality Base (`assets/fatalities/sergio/fatality.mp4 → fatality.ogv`) & Dominio (`fatality_domain.mp4 → fatality_domain.ogv`) — *«Réquiem 39»*:**
  `2D cel-shaded anime fighting game finishing move cutscene: Sergio raises his silver-ringed hand calmly, neon-turquoise soundwave rings lock around the defeated opponent silhouette inside a holographic equalizer cage, then Sergio snaps his fingers triggering a massive crescendo blast of neon-turquoise light and silver shockwaves that shatters the dark arena floor.`
