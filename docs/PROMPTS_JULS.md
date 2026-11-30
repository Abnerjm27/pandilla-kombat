# 🃏♠️ Prompts Ultra Específicos Frame por Frame — JULS ("El Tahúr del 16")

> [!IMPORTANT]
> **Flujo exacto (igual que Carito) para que quede 100% consistente con sus fotos reales:**
> 1. **Paso 1:** Genera primero **`idle`** (Forma Base #1) adjuntando **las 2 fotos reales de Juls** en Gemini.
> 2. **Paso 2:** Pásame ese primer sheet de `idle` para recortarte **`juls_base_referencia.png`** (1 solo frame limpio). Con ese frame adjunto generas las otras **17 hojas del Bloque 1**.
> 3. **Paso 3 (Transformación):** Genera **`domain_idle`** adjuntando `juls_base_referencia.png`; pásamelo para recortarte **`juls_domain_base_referencia.png`** y con ese generas las otras **16 hojas del Bloque 2**.
> 4. **Regla estricta en todas las hojas:** `4 columns x 2 rows` (8 celdas amplias en `16:9`), fondo plano `#FF00FF`, **NO grid lines, NO text, NO floor shadows**.

---

## 🟢 BLOQUE 1: Juls Forma Base (`assets/characters/juls/`) — 18 Hojas (`4×2`, 8 Frames)

### 1. `idle` (Postura base en guardia — **Generar primero adjuntando las 2 fotos reales**)
```text
2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, arranged in a wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Character "Juls": young Colombian man strictly matching the attached reference photos — lean athletic build, short-medium dark wavy/textured black hair, defined dark eyebrows, expressive dark eyes, very subtle light mustache/stubble, confident calculating smirk. Outfit: a fitted dark navy-blue / black crewneck long-sleeve shirt with sleeves casually pushed up to mid-forearm, a sleek black wristwatch on his left wrist, slim dark charcoal-black jeans, and dark navy-blue low-top sneakers with white rubber soles (just like the second reference photo). He holds a glowing crimson-edged playing card subtly in one hand.
Animation: seamless 8-frame looping IDLE fighting stance:
- All 8 frames keep the EXACT same relaxed, sharp gambler fighting guard facing right (knees slightly bent, front hand poised with a playing card ready, rear fist guarding chest), with only a smooth rhythmic breathing bounce in the shoulders and subtle card-flick wrist motion across Frames 1 to 8.
```

### 2. `walk` (Caminar táctico hacia adelante — 8 frames en ciclo)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, short-medium dark wavy black hair, subtle light mustache, confident smirk, dark navy/black long-sleeve shirt with pushed-up sleeves, black wristwatch, slim dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame forward WALK cycle in calm gambler fighting guard:
- Frame 1: Right leg stepping forward, left leg back, hands poised in fighting guard.
- Frame 2: Weight shifting smoothly onto front right sneaker, left knee passing center.
- Frame 3: Left leg swinging forward calmly, right foot pushing back.
- Frame 4: Left heel planting forward, shoulders balanced, cool confident expression.
- Frame 5: Weight on left leg, torso upright, right knee passing center.
- Frame 6: Right leg lifting forward, left leg pushing back.
- Frame 7: Right foot reaching forward just before contact.
- Frame 8: Closing smoothly back into Frame 1 stride.
```

### 3. `crouch` (Agachado en guardia — 8 frames, SIN patada)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: CROUCHING defensive stance transition and hold (NO kicking, NO lunging):
- Frames 1-2: Bending knees downward from standing guard, lowering center of mass to half height.
- Frames 3-8: Holding a low, stable tactical fighting crouch with knees deeply bent, torso angled slightly forward, both hands up in tight guard near chin, subtle breathing bounce.
```

### 4. `jump` (Salto vertical ágil — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: vertical JUMP cycle:
- Frames 1-2: Deep knee bend anticipation crouching before takeoff.
- Frames 3-4: Launching upward into the air, body extended, arms poised in guard.
- Frames 5-6: Peak of jump floating mid-air with knees tucked cleanly and focused smirk.
- Frames 7-8: Descending and landing softly on both sneakers with knees bent to absorb impact.
```

### 5. `jump_fwd` (Salto acrobático hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: athletic FORWARD JUMP / aerial somersault toward the right:
- Frames 1-2: Crouching launch leaning dynamically forward-right.
- Frames 3-5: Mid-air forward tucked spin / dynamic vault toward the right.
- Frames 6-8: Untucking legs smoothly in the air and landing cleanly facing right in fighting guard.
```

### 6. `jump_back` (Salto evasivo hacia atrás — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive hop toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front foot leaning slightly backward.
- Frames 3-6: Airborne backward arc drifting left, knees slightly tucked, hands raised in defensive guard facing right.
- Frames 7-8: Touching down lightly on his feet in fighting stance facing right.
```

### 7. `l1` (Golpe ligero 1 — Jab rápido con naipe cortante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: snappy LEFT JAB / CARD SLASH (L1 light attack) forward to the right:
- Frames 1-2: Pulling left fist holding a glowing playing card back slightly at shoulder.
- Frames 3-5: Snapping left arm straight forward at head/chest height with a crisp crimson-and-white slash arc.
- Frames 6-8: Retracting left hand smoothly back into fighting guard.
```

### 8. `l2` (Golpe ligero 2 — Recto cruzado con derecha — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: crisp RIGHT CROSS PUNCH (L2 medium attack) forward to the right:
- Frames 1-2: Rotating hips and right shoulder back to wind up.
- Frames 3-5: Driving right fist straight forward to the right, torso twisting into punch with a sharp ruby-red motion trail, left hand guarding chin.
- Frames 6-8: Snapping back to balanced fighting guard.
```

### 9. `l3` (Golpe combo 3 — Patada media-alta elegante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: fast MID-HIGH ROUNDHOUSE KICK (L3 combo finisher) to the right:
- Frames 1-2: Pivoting on left sneaker, raising right knee toward chest.
- Frames 3-5: Snapping right leg straight horizontally at chest height toward the right with a crimson-gold crescent motion arc.
- Frames 6-8: Folding knee back and planting foot cleanly down into guard.
```

### 10. `heavy` (Golpe Fuerte — Abanico Cortante de Naipes — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: powerful HEAVY POKER FAN SLASH forward to the right:
- Frames 1-2: Drawing back his right arm holding a wide fanned hand of glowing ruby-red playing cards behind his shoulder.
- Frames 3-5: Lunging forward and whipping the fanned cards in a massive downward-forward slash arc with a blazing crimson-and-gold energy wave.
- Frames 6-8: Follow-through pose as cards/sparks fade, recovering cleanly into fighting guard.
```

### 11. `sweep` (Barrida baja — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low crouching SWEEP KICK along the floor:
- Frames 1-2: Dropping low onto left hand and bent left knee near the floor.
- Frames 3-5: Extending right leg straight along the ground in a wide sweeping kick to the right with a low crimson-red motion arc.
- Frames 6-8: Pulling right leg back and rising smoothly to standing guard.
```

### 12. `air` (Patada aérea — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air FLYING KICK angled down-right:
- Frames 1-2: Mid-air knee chamber tuck with hands in guard.
- Frames 3-6: Extending a sharp flying kick diagonally downward-right with a glowing crimson energy trail.
- Frames 7-8: Folding leg back cleanly for landing.
```

### 13. `block` (Bloqueo con abanico de cartas — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom above his hair so the top of his head is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: tight defensive BLOCK guard:
- Frames 1-2: Raising both forearms crossed in front of his chest while fanning glowing playing cards in his hand.
- Frames 3-6: Bracing behind crossed forearms and a glowing ruby-gold playing-card energy shield, full head and hair clearly visible with margin above.
- Frames 7-8: Lowering guard back to fighting stance.
```

### 14. `hitstun` (Recibir golpe — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Head and upper torso snapping backward to the left from an impact, wincing expression, arms pushed back.
- Frames 5-8: Catching balance on his back foot and steadying back into fighting stance.
```

### 15. `ko` (Derrota / Caída al suelo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall:
- Frames 1-3: Launched backward off his feet to the left, body tilting horizontally in mid-air.
- Frames 4-6: Hitting the ground on his back and bouncing once as a couple of playing cards scatter.
- Frames 7-8: Lying flat on the floor unconscious with eyes closed.
```

### 16. `intro` (Entrada al combate barajando cartas — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: signature battle INTRO sequence:
- Frames 1-2: Standing relaxed doing a flashy one-handed poker card cascade shuffle between his hands.
- Frames 3-5: Pulling two glowing cards ("10" and "6") with a subtle annoyed-then-confident smirk as crimson sparks flare.
- Frames 6-8: Snapping the cards into his hand and dropping smoothly into his fighting guard facing right.
```

### 17. `espresso` (Especial `sc` «Pide Carta — 10 + 6 = 16» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: signature Blackjack "Hit Me / 16 Tilt" power-up buff:
- Frames 1-2: Drawing a glowing playing card from mid-air with his right hand and squinting at his hand.
- Frames 3-5: Realizing the cards total 16 again, entering fiery crimson-and-gold tilt rage aura erupting around his shoulders.
- Frames 6-8: Glaring forward fiercely with glowing crimson energy around his fists, returning to guard.
```

### 18. `cast_sudo` (Especial `sa` / `sb` / `sd` «Ráfaga de Dealer / Maldita Suma» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Juls, dark wavy hair, subtle mustache, dark navy/black pushed-up long-sleeve shirt, wristwatch, dark charcoal jeans, dark navy sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: throwing rapid glowing poker cards / activating floor card trap:
- Frames 1-3: Pulling his right arm back behind shoulder as glowing ruby-red and gold energy charges around fanned playing cards.
- Frames 4-6: Whipping his arm forward toward the right, launching a glowing fan of crimson playing cards forward.
- Frames 7-8: Recovering smoothly back into his fighting guard.
```

---

## 🔥⚔️ BLOQUE 2: Transformación Bleach (Ichigo Bankai + Hollow) — «Tensa Zangetsu del 16» (`assets/characters/juls_domain/`) — 17 Hojas

> [!TIP]
> **Paso 1 del Bloque 2:** Genera primero **`domain_idle`** subiendo `juls_base_referencia.png`.
> **Paso 2 del Bloque 2:** Pásame esa hoja de `domain_idle` para recortarte **`juls_domain_base_referencia.png`** y con esa generas las otras 16 hojas transformadas.

### 1. `domain_idle` (Postura Base Bankai + Hollow — **Generar primero con `juls_base_referencia.png`**)
```text
Transform the exact same young Colombian man "Juls" from the attached reference image (keeping his exact face, dark wavy hair, and subtle light mustache) into a BLEACH ICHIGO BANKAI + HOLLOWFICATION anime transformation:
- Half white-and-black Hollow skull mask with jagged crimson markings over the left side of his face, revealing a glowing golden-amber Hollow eye with black sclera, while his other eye glows bright crimson-red.
- Wearing the iconic flowing long black Bankai haori coat (Tensa Zangetsu style) with a bright crimson-red inner lining and torn coattails billowing behind him, over his dark shirt and jeans.
- Holding a sleek all-black anime Bankai katana sword (Zangetsu style with a chain at the pommel) wrapped in crackling black-and-crimson spiritual energy (Reiatsu), with two glowing playing cards ("10♠" and "6♥") floating behind his shoulder.
2D cel-shaded anime fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin so katana and coat never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: all 8 frames keep the EXACT same badass Bankai fighting stance facing right (holding black katana ready at his side/front), with only his torn black-and-red Bankai coat billowing, black-crimson Reiatsu wisps flickering, and floating cards hovering in a seamless 8-frame loop.
```

### 2. `domain_walk` (Shunpo / Avance veloz Bankai — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half white-crimson Hollow mask with golden-black eye, flowing long black Bankai coat with red lining, sleek black katana with pommel chain, crackling black-crimson Reiatsu, dark jeans and sneakers). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame high-speed anime forward dash-walk (Shunpo step) holding his black Bankai katana angled back:
- Frames 1-2: Stepping forward with right leg leaning forward, black coat and katana trailing.
- Frames 3-4: Shifting weight forward with black-red Reiatsu sparks under sneakers, left leg driving ahead.
- Frames 5-6: Left foot planting forward, right knee passing center, katana poised.
- Frames 7-8: Right leg stepping forward smoothly back into Frame 1 stride.
```

### 3. `domain_crouch` (Agachado Bankai — 8 frames, SIN patada)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low CROUCHING Bankai guard stance (NO kicking):
- Frames 1-2: Dropping knees deep toward the floor while holding his black katana horizontally in front.
- Frames 3-8: Holding a low predatory Bankai crouch close to the floor, knees deeply bent, katana ready to draw-slash, torn coat pooling behind him.
```

### 4. `domain_jump` (Salto vertical Bankai — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: explosive vertical anime JUMP:
- Frames 1-2: Deep crouch launch charging black-crimson Reiatsu under sneakers.
- Frames 3-4: Blasting upward into the air, Bankai coat streaming downward, katana raised.
- Frames 5-6: Hovering at peak height with knees tucked and crimson Reiatsu flaring.
- Frames 7-8: Descending and landing softly on both feet with knees bent in Bankai guard.
```

### 5. `domain_jump_fwd` (Salto mortal adelante Bankai — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: athletic FORWARD ANIME SOMERSAULT toward the right:
- Frames 1-2: Leaning forward launching off his feet with a black-red Reiatsu burst.
- Frames 3-5: Mid-air forward tucked spin toward the right leaving a glowing black-and-crimson crescent ribbon trail.
- Frames 6-8: Untucking and landing cleanly facing right with katana in guard.
```

### 6. `domain_jump_back` (Salto evasivo atrás Bankai — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: rapid BACKWARD Shunpo evasive hop to the left while ALWAYS facing right:
- Frames 1-2: Pushing off front foot leaning back.
- Frames 3-6: Airborne backward arc drifting left, black coat trailing, katana held in guard facing right.
- Frames 7-8: Landing lightly in Bankai stance facing right.
```

### 7. `domain_l1` (Corte veloz de katana L1 — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: blazing fast HORIZONTAL KATANA SLASH (L1) forward to the right:
- Frames 1-2: Drawing black Bankai katana back at his waist.
- Frames 3-5: Whipping a razor-fast horizontal slash to the right with a sharp black-and-crimson Reiatsu blade arc.
- Frames 6-8: Returning katana smoothly to fighting guard.
```

### 8. `domain_l2` (Corte ascendente en X L2 — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: explosive DIAGONAL UPWARD KATANA SLASH (L2) forward to the right:
- Frames 1-2: Twisting hips back with black katana held low.
- Frames 3-5: Slashing diagonally upward-right creating a blazing black-and-crimson X-shaped Reiatsu slash trail.
- Frames 6-8: Snapping back to balanced Bankai guard.
```

### 9. `domain_l3` (Patada + tajo giratorio L3 — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: high-speed SPINNING KICK & KATANA FOLLOW-THROUGH (L3) to the right:
- Frames 1-2: Pivoting on left foot, raising right knee.
- Frames 3-5: Extending a powerful high kick to the right with a blazing black-crimson-gold crescent slash wave.
- Frames 6-8: Landing cleanly back into Bankai guard.
```

### 10. `domain_heavy` (GETSUGA TENSHO GIGANTE DE NAIPES — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: signature heavy BLEACH GETSUGA TENSHO GIANT SLASH forward:
- Frames 1-2: Raising his black Bankai katana overhead with both hands as massive pitch-black and neon-crimson Getsuga Reiatsu erupts around the blade.
- Frames 3-5: Slamming the katana downward-forward to the right, unleashing a COLOSSAL crescent-shaped black-and-crimson Getsuga Tensho energy wave infused with burning playing card sparks!
- Frames 6-8: Follow-through low stance as the black-crimson Reiatsu dissipates, returning cleanly to guard.
```

### 11. `domain_sweep` (Barrida baja con tajo al ras del piso — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low crouching SWEEP KICK & LOW KATANA SLASH along the floor:
- Frames 1-2: Dropping low near the floor.
- Frames 3-5: Sweeping right leg and black katana along the floor to the right with a blazing black-and-crimson ground wave.
- Frames 6-8: Rising smoothly back to standing Bankai guard.
```

### 12. `domain_air` (Tajo aéreo en picada Bankai — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air DIVING GETSUGA SLASH angled down-right:
- Frames 1-2: Mid-air tuck with black katana raised behind head.
- Frames 3-5: Slashing diagonally downward-right in mid-air with a blazing black-and-crimson crescent wave.
- Frames 6-8: Recovering pose for landing.
```

### 13. `domain_block` (Guardia Bankai con filo — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body with generous headroom above his hair so his head is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: tight defensive BANKAI BLOCK guard:
- Frames 1-2: Raising black katana vertically in front of face/chest braced with free hand.
- Frames 3-8: Holding a rock-solid defensive blade guard with a glowing translucent black-and-crimson Reiatsu barrier shield.
```

### 14. `domain_hitstun` (Recibir golpe transformado — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: anime HITSTUN recoil:
- Frames 1-4: Head and torso snapping back to the left from impact, Bankai coat flaring back, crimson sparks scattering.
- Frames 5-8: Digging heels in and steadying back into his Bankai stance.
```

### 15. `domain_ko` (K.O. transformado — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall:
- Frames 1-3: Launched backward off his feet to the left in mid-air, Hollow mask cracking slightly.
- Frames 4-6: Hitting the floor on his back and bouncing once.
- Frames 7-8: Lying flat on the floor defeated as the crimson Reiatsu fades.
```

### 16. `domain_espresso` (Fusión «10 + 6 = 16» — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: awakened "10 + 6 = 16" Reiatsu fusion power-up:
- Frames 1-2: Holding two glowing playing cards ("10" in left hand, "6" in right hand) apart in front of him.
- Frames 3-5: Slamming both cards together in front of his chest as they fuse in a colossal explosion of black-and-crimson Bankai Reiatsu!
- Frames 6-8: Standing fierce with blazing black-crimson energy swirling around his katana, ready to unleash Getsuga 16.
```

### 17. `domain_cast_sudo` (Lanzamiento «GETSUGA 16» `sa`/`sb` — 8 frames)
```text
Keep the EXACT same transformed BLEACH BANKAI + HOLLOW Juls from the attached reference image (half Hollow mask, long black-and-red Bankai coat, black katana, black-crimson Reiatsu). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: launching a massive black-and-crimson Getsuga Tensho wave of cards:
- Frames 1-3: Pulling black Bankai katana back beside his shoulder as blazing black-and-crimson energy wraps the blade.
- Frames 4-6: Swinging katana forward in a wide horizontal arc toward the right, firing a massive crescent wave of black-crimson Reiatsu and glowing cards.
- Frames 7-8: Returning smoothly to Bankai guard.
```

## 🏛️ BLOQUE 3: Escenario Base Nuevo de Historia — «Plazoleta Universitaria & Mesa Clandestina» (`assets/stages/juls_campus/`)

*(Inspirado en su segunda foto: entrada de piedra/ladrillo universitario con el muro blanco conmemorativo, árboles tropicales y una mesa clandestina de póker al atardecer. Su escenario de Dominio `mesa_final` ya está instalado).*

### 1. `bg_sky.png` (Fondo principal campus universitario al atardecer — SIN `#FF00FF`)
```text
2D anime cel-shaded fighting game stage background, wide 16:9 landscape, bold dark comic outlines. A Colombian university campus courtyard ("Plazoleta Universitaria") at golden-purple twilight: a wide white stone monument wall in the background with an ornate golden academic crest (no readable text), warm red-brick university building walls on the far sides, lush tropical green trees arching behind the wall, and a warm amber-and-violet sunset sky glowing above. NO characters, NO foreground tables blocking the center, NO floor in the foreground, NO text.
```

### 2. `bg_far.png` (Árboles, faroles del campus y perro moteado observando en los costados — SOBRE `#FF00FF`)
```text
2D fighting game parallax prop layer, wide 16:9 landscape, isolated objects ONLY on a 100% empty flat solid #FF00FF magenta background (NO sky, NO floor, NO walls, NO horizon): on the far left edge, a classic campus lamppost glowing warmly and red-brick planter bushes; on the far right edge, a low brick ledge with a cute friendly black-and-white spotted dog sitting alertly watching the fight beside lush tropical potted shrubs. The entire middle 65% of the image is completely empty #FF00FF magenta. Bold cel-shaded comic outlines.
```

### 3. `bg_mid.png` (Mesa de apuestas clandestina y mochilas en los extremos — SOBRE `#FF00FF`)
```text
2D fighting game midground side-prop layer, wide 16:9 landscape, isolated props ONLY on a 100% empty flat solid #FF00FF magenta background (NO sky, NO floor, NO walls, NO horizon): on the far left side, a small folding green-felt poker table covered with scattered playing cards, poker chips, and a student backpack; on the far right side, wooden campus benches with stacked notebooks and a glowing crimson lantern. The entire center 65% of the image is completely empty #FF00FF magenta. Bold cel-shaded comic outlines.
```

### 4. `floor.png` (Franja inferior de piso de adoquín y ladrillo del campus — SOBRE `#FF00FF`)
```text
2D fighting game floor strip ONLY, wide 16:9 landscape: upper 72% of the image is 100% empty flat solid #FF00FF magenta, bottom 28% is a clean perspective-angled university courtyard floor made of warm red-brick border strips and dark grey stone pavers with subtle twilight reflections and a couple of scattered playing cards flat on the ground. NO walls, NO benches above the floor line, NO sky, NO characters.
```

---

## 🎬 BLOQUE 4: 3 Videos Cinemáticos (`16:9` — Google Flow / Veo)

### 1. Video de Intro de Combate (`assets/intros/juls/intro.ogv` — 4 a 6 segundos, `16:9`)
```text
2D anime cel-shaded fighting game cinematic intro video, wide 16:9 landscape, bold dark comic outlines, vibrant lighting. Keep the EXACT same character design from the reference image: young Colombian man "Juls" with short-medium dark wavy hair, light mustache, confident calculating smirk, dark navy/black long-sleeve crewneck shirt with pushed-up sleeves, black wristwatch, slim dark charcoal jeans, and dark navy sneakers with white soles.
Cinematic sequence:
- Seconds 0-2: Standing at the university courtyard twilight backdrop, Juls performs a dazzling one-handed poker card cascade shuffle between his hands as glowing crimson energy traces the flying cards.
- Seconds 2-4: He snatches two cards from mid-air ("10♠" and "6♥") — they hover slowly drifting closer together with glowing crimson sparks as he smirks knowingly.
- Seconds 4-6: Dynamic anime camera zoom-in as Juls flicks the cards into a tight fan and drops smoothly into his fighting stance. No text, smooth 24fps anime motion.
```

### 2. Video de Expansión de Dominio + Transformación Bleach (`assets/domains/juls/domain.ogv` — 6 a 8 segundos, `16:9`)
```text
2D epic anime fighting game Domain Expansion & Transformation cinematic video (inspired by Bleach Ichigo Bankai + Hollowfication), wide 16:9 landscape, bold cel-shaded comic outlines, high-impact anime VFX. Keep the EXACT same character "Juls" from the reference image (dark wavy hair, light mustache, dark navy/black shirt, wristwatch, dark jeans, navy sneakers).
Cinematic sequence ("Mesa Final — BANKAI: Tensa Zangetsu del 16"):
- Seconds 0-2: Extreme close-up on Juls's face; he swipes two glowing cards ("10" and "6") across his face like summoning a Hollow mask, whispering "Bankai..." as his left eye turns golden-amber Hollow with black sclera and a half white-and-crimson Hollow mask cracks onto his face!
- Seconds 2-4: A colossal pillar of pitch-black and neon-crimson Reiatsu explodes skyward around him; his shirt transforms into a flowing torn black Bankai haori coat with crimson inner lining, and a sleek black katana materializes in his hand.
- Seconds 4-8: The camera pulls back wide as reality shatters into the cosmic "Mesa Final" dimension filled with giant floating cards and crimson spiritual storms behind Bankai Juls as he swings his black katana unleashing a blinding black-and-crimson Getsuga Tensho wave toward the camera. No text.
```

### 3. Video de Fatality — «52 Pick-Up: Getsuga 16» (`assets/fatalities/juls/fatality.ogv` — 8 a 10 segundos, `16:9`)
```text
2D anime cel-shaded fighting game FATALITY cinematic finisher video (Bleach Bankai x Poker style), wide 16:9 landscape, bold dark comic outlines, dramatic dark spotlight lighting. Character: Bankai Hollow Juls (half white-crimson Hollow mask, glowing golden/crimson eyes, flowing long black Bankai coat with red lining, sleek black katana, dark jeans, navy sneakers).
Cinematic sequence ("52 Pick-Up: Getsuga 16"):
- Seconds 0-3: The arena plunges into pitch-black darkness lit by a crimson spotlight over the dizzy, defeated opponent; Bankai Juls steps forward calmly and tosses an entire 52-card deck into the air while charging his black katana with blazing black-and-crimson Reiatsu.
- Seconds 3-6: Two giant glowing cards ("10♠" and "6♥") collide in mid-air forming a blazing "16" seal that freezes the opponent inside a vortex of 52 razor-sharp cards.
- Seconds 6-10: Juls swings his black katana in a colossal diagonal anime slash, firing a gigantic black-and-crimson Getsuga Tensho crescent beam that slices through all 52 cards and engulfs the opponent in a massive ruby explosion; final close-up of Juls resting the katana on his shoulder as the Hollow mask dissolves with a cool smirk. No text.
```


---

## ⚔️🃏 BLOQUE 5: Objeto Animado Nuevo — «GETSUGA 16» (Fusión `10♠ + 6♥` → Tajo Gigante Bleach, 8 Frames)

### 1. `getsuga_16_proj` (`assets/vfx/cards/getsuga16_00..07.png` — Proyectil Tocho Getsuga Tensho de Naipes)
```text
2D anime fighting game super projectile VFX sprite sheet (Bleach Getsuga Tensho x Poker Cards style), wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background. A colossal crescent energy slash beam in pitch-black and blazing neon crimson-red with golden-white edges and burning playing cards ("10♠" and "6♥" embers) swirling in its wake, traveling toward the RIGHT:
- Frames 1-2: Two glowing playing cards ("10" and "6") slamming together in a blinding crimson-and-gold flash, igniting a sharp black-and-red crescent energy wave.
- Frames 3-6: A massive, towering black-and-crimson Getsuga Tensho crescent energy slash surging rapidly toward the right with crackling red spiritual lightning and burning card sparks trailing behind it.
- Frames 7-8: Detonating outward on impact in a colossal black-crimson-and-gold Reiatsu shockwave burst and scattering glowing card embers.
```
