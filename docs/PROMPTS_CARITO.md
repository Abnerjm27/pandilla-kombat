# 🐾☕ Prompts Ultra Específicos Frame por Frame — CARITO ("La Barista Felina")

> [!IMPORTANT]
> **Cómo pegar en Gemini para que NO deforme ni cambie el diseño:**
> 1. Sube siempre tu frame individual recortado [carito_base_referencia.png](file:///C:/Users/abner/Desktop/juegos%20hechos/videos/carito_base_referencia.png) **como imagen de referencia** en el chat de Gemini para todo el **Bloque 1 (Forma Base)**.
> 2. En el **Bloque 2 (Transformación Gatuna)**, genera primero `domain_idle` adjuntando [carito_base_referencia.png](file:///C:/Users/abner/Desktop/juegos%20hechos/videos/carito_base_referencia.png); una vez generado ese primer sheet transformado, recorta su frame 0 y úsalo como referencia para los otros 16 sheets transformados.
> 3. Cada prompt ya incluye el **prefijo completo de consistencia**, la regla **`strict 4 columns x 2 rows grid (8 spacious equal cells)`** en `16:9` y la coreografía **frame por frame (`Frames 1..8`)** sobre fondo **`#FF00FF`**.

---

## 🟢 BLOQUE 1: Sprites Forma Base (`assets/characters/carito/`) — 17 Hojas (`4×2`, 8 Frames)

### 1. `idle` (Postura base en guardia — ✅ *YA GENERADO*)
```text
Keep the EXACT same character from the attached reference image (young Latina woman "Carito", shoulder-length straight black hair with parted bangs, warm brown eyes, playful confident smile, thin gold necklace with an "A" pendant, open two-tone hoodie jacket with black body and heather-grey long sleeves and grey hood worn over a cream t-shirt with a cute black cat face printed on the chest, feminine high-waisted flowing soft linen palazzo trousers in warm latte-beige with a cute fabric bow-belt at the waist (completely smooth linen fabric with NO side pockets), and black low-top Converse sneakers with white rubber toe caps and soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, arranged in a wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: seamless 8-frame looping IDLE fighting stance:
- All 8 frames keep the EXACT same agile feline fighting guard facing right (knees slightly bent, both hands raised in a playful cat-claw guard pose), with only a smooth rhythmic breathing bounce in the shoulders, chest, and hair tips across Frames 1 to 8.
```

### 2. `walk` (Caminata felina fluida — 8 frames en ciclo)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, shoulder-length straight black hair with parted bangs, gold "A" necklace, open black-and-grey two-tone hoodie over cream t-shirt with black cat print, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers with white toe caps). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame forward WALK cycle in cat-claw fighting guard (hands raised near chest):
- Frame 1: Right leg stepping forward, left leg back, hands poised in cat-claw guard.
- Frame 2: Weight shifting smoothly onto front right Converse sneaker, left knee passing center.
- Frame 3: Left leg swinging forward in a light agile feline step, right foot pushing back.
- Frame 4: Left heel planting forward, shoulders relaxed and confident smile.
- Frame 5: Weight on left leg, torso upright, right knee passing center.
- Frame 6: Right leg lifting forward, left leg pushing back.
- Frame 7: Right foot reaching forward just before contact.
- Frame 8: Closing smoothly back into Frame 1 stride.
```

### 3. `crouch` (Agachado felino en guardia — 8 frames, SIN patada)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: CROUCHING defensive feline stance transition and hold (NO kicking, NO lunging):
- Frames 1-2: Bending knees downward from standing fighting stance, lowering center of mass to half height.
- Frames 3-8: Holding a low, stable feline squat crouch with knees deeply bent, hips low near heels, torso angled slightly forward, both hands up in a tight cat-claw guard near chin, subtle breathing bounce.
```

### 4. `jump` (Salto vertical ágil — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: vertical feline JUMP cycle:
- Frames 1-2: Deep knee bend anticipation crouching before takeoff.
- Frames 3-4: Launching upward into the air, body extended, arms poised in cat-claw guard.
- Frames 5-6: Peak of jump floating in mid-air with knees agilely tucked like a leaping cat, playful confident smile.
- Frames 7-8: Descending and landing softly on both Converse sneakers with knees bent to absorb impact.
```

### 5. `jump_fwd` (Salto acrobático hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: athletic FORWARD JUMP / feline mid-air vault toward the right:
- Frames 1-2: Crouching launch leaning dynamically forward-right.
- Frames 3-5: Mid-air forward tucked cat-flip / agile aerial vault toward the right.
- Frames 6-8: Untucking legs smoothly in the air and landing cleanly facing right in cat-claw guard.
```

### 6. `jump_back` (Salto evasivo hacia atrás — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive feline hop toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front foot leaning slightly backward.
- Frames 3-6: Airborne backward arc drifting left, knees slightly tucked, hands raised in defensive cat-claw guard facing right.
- Frames 7-8: Touching down lightly on her feet in fighting stance facing right.
```

### 7. `l1` (Golpe ligero 1 — Zarpazo rápido de mano izquierda — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: snappy LEFT CAT-CLAW SWIPE (L1 light attack) forward to the right:
- Frames 1-2: Pulling left hand back slightly at shoulder in cat-claw pose.
- Frames 3-5: Whipping left hand forward and across at chest/head height with a crisp pink-and-cream 3-claw scratch motion arc.
- Frames 6-8: Retracting left hand smoothly back into fighting guard.
```

### 8. `l2` (Golpe ligero 2 — Zarpazo cruzado ascendente con derecha — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: crisp RIGHT CROSS CLAW SLASH (L2 medium attack) forward to the right:
- Frames 1-2: Rotating hips and right shoulder back to wind up.
- Frames 3-5: Driving right clawed hand diagonally forward-upward to the right, torso twisting into the slash with a bright pink-and-golden latte slash trail, left hand guarding chin.
- Frames 6-8: Snapping back to balanced fighting guard.
```

### 9. `l3` (Golpe combo 3 — Patada felina media-alta — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: fast MID-HIGH ROUNDHOUSE KICK (L3 combo finisher) to the right:
- Frames 1-2: Pivoting on left Converse sneaker, raising right knee toward chest.
- Frames 3-5: Snapping right leg straight horizontally at chest height toward the right with a golden-pink crescent motion arc.
- Frames 6-8: Folding knee back and planting foot cleanly down into guard.
```

### 10. `heavy` (Golpe Fuerte — Jarrazo de Barista con Espuma Hirviendo y Garras — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: powerful HEAVY BARISTA STRIKE swinging a shiny stainless-steel barista milk pitcher:
- Frames 1-2: Pulling a stainless-steel barista milk pitcher back behind her right shoulder with steaming golden latte foam brimming at the spout.
- Frames 3-5: Swinging the milk pitcher forcefully forward to the right, whipping out a dense golden-cream splash arc and three glowing neon-pink cat-claw scratch marks right in front of her.
- Frames 6-8: Follow-through pose as the foam splash dissipates, returning cleanly to empty-handed cat-claw guard.
```

### 11. `sweep` (Barrida baja felina — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low crouching SWEEP KICK along the floor:
- Frames 1-2: Dropping low onto left hand and bent left knee near the floor.
- Frames 3-5: Extending right leg straight along the ground in a wide sweeping kick to the right with a low pink-and-cream motion arc.
- Frames 6-8: Pulling right leg back and rising smoothly to standing guard.
```

### 12. `air` (Ataque aéreo — Zarpazo doble + patada en el aire — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air FLYING CAT SLASH & KICK angled down-right:
- Frames 1-2: Mid-air knee chamber tuck with both hands raised above chest.
- Frames 3-6: Extending a diagonal kick and double-hand cat-claw X-slash downward-right with a glowing pink X-claw trail.
- Frames 7-8: Folding limbs back cleanly for landing.
```

### 13. `block` (Bloqueo con bandeja metálica de cafetería — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom above the hair so the top of her head is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: tight defensive BLOCK guard:
- Frames 1-2: Raising both grey-sleeved forearms crossed in front of her chest while holding up a round metallic barista serving tray engraved with a cat-paw icon.
- Frames 3-6: Bracing behind the metallic serving tray shield with a warm golden coffee-steam barrier aura absorbing impact, full head and hair clearly visible with margin above.
- Frames 7-8: Lowering the tray and returning to cat-claw guard.
```

### 14. `hitstun` (Recibir golpe — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Head and upper torso snapping backward to the left from an impact, wincing expression, hair flying slightly back, arms pushed open.
- Frames 5-8: Catching her balance on her back foot and steadying back into her cat-claw fighting stance.
```

### 15. `ko` (Derrota / Caída al suelo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall:
- Frames 1-3: Launched backward off her feet to the left, body tilting horizontally in mid-air.
- Frames 4-6: Hitting the ground on her back and bouncing once.
- Frames 7-8: Lying flat on the floor unconscious with eyes closed.
```

### 16. `intro` (Entrada al combate con gatito negro y taza de Arte Latte — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: signature battle INTRO sequence:
- Frames 1-2: Standing relaxed holding a steaming ceramic latte cup while a cute small black cat rubs against her ankles.
- Frames 3-5: She winks playfully and blows a wisp of golden-pink heart-shaped coffee steam as the black cat leaps away in a sparkle of pink light.
- Frames 6-8: The cup vanishes in a golden sparkle and she drops into her agile cat-claw fighting stance facing right.
```

### 17. `espresso` (Especial `sc` «Arte Latte Perfecto» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: signature barista coffee heal & speed buff:
- Frames 1-2: Holding a steaming ceramic mug with glowing cat-face latte art in her right hand, raising it to her lips.
- Frames 3-5: Taking a delighted sip while her left hand makes a cute cat-paw gesture; warm golden coffee steam and tiny pink paw sparkles rise around her shoulders.
- Frames 6-8: Lowering the mug with a bright confident smile and a golden-pink energy shimmer, returning to guard.
```

### 18. `cast_sudo` (Especial `sa` / `sb` / `sd` «Zarpazo Latte / ¡Michi al Ataque!» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Latina woman Carito, straight black hair, gold "A" necklace, two-tone black/grey hoodie over cream cat-print t-shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: projecting latte-art cat energy / summoning her black cat trap:
- Frames 1-3: Pulling both hands back near her waist as swirling golden espresso steam and neon-pink cat-paw energy gather between her palms.
- Frames 4-6: Thrusting both clawed hands forward toward the right, releasing a glowing pink-and-cream cat-head energy burst from her palms.
- Frames 7-8: Returning smoothly to her agile cat-claw fighting guard.
```

---

## 🔥🐾 BLOQUE 2: Transformación Gatuna — Modo «Reina Neko-Barista» (`assets/characters/carito_domain/`) — 17 Hojas

> [!TIP]
> **Paso 1 del Bloque 2:** Genera primero **`domain_idle`** subiendo [carito_base_referencia.png](file:///C:/Users/abner/Desktop/juegos%20hechos/videos/carito_base_referencia.png).
> **Paso 2 del Bloque 2:** Pásame esa hoja de `domain_idle` apenas la tengas para recortarte **`carito_domain_base_referencia.png`** (1 solo frame transformada) y con esa generas las otras 16 hojas transformadas sin que cambie ni un detalle.

### 1. `domain_idle` (Postura Base Transformada — **Generar primero con `carito_base_referencia.png`**)
```text
Transform the exact same young Latina woman "Carito" from the attached reference image (keeping her exact face, shoulder-length black hair with parted bangs, gold "A" necklace, open black-and-grey two-tone hoodie over cream t-shirt with black cat print, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), and black low-top Converse sneakers) into her AWAKENED NEKO-BARISTA CAT TRANSFORMATION:
- Sleek black cat ears on top of her head with glowing neon-pink and golden inner aura.
- A long, expressive black cat tail curving behind her with a blazing neon-pink and golden flame tip.
- Glowing golden-amber feline eyes and sharp glowing neon-pink energy claws extending from all ten fingers.
- Subtle floating golden espresso sparks and neon-pink cat-paw wisps orbiting her hands and shoulders.
2D cel-shaded anime fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin so tail and energy claws never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: all 8 frames keep the EXACT same powered-up feline fighting guard stance facing right, with only her cat tail swaying smoothly, hair tips floating, and neon-pink energy claws crackling in a seamless 8-frame loop.
```

### 2. `domain_walk` (Acecho veloz felino transformada — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black cat ears with neon-pink glow, long black cat tail with glowing pink-gold tip, golden feline eyes, neon-pink energy claws on both hands, gold "A" necklace, black/grey hoodie over cream cat shirt, feminine high-waisted warm latte-beige linen palazzo trousers with a fabric bow-belt at the waist (smooth linen fabric with NO side pockets), black low-top Converse). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin so tail and claws never overlap, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame high-speed predatory feline dash-walk cycle in glowing claw guard:
- Frames 1-2: Stepping forward with right leg leaning slightly forward like a hunting panther, black cat tail trailing backward.
- Frames 3-4: Shifting weight forward with pink-gold sparks under her sneakers, left leg driving ahead.
- Frames 5-6: Left foot planting forward, right knee passing center, neon-pink energy claws poised at chest.
- Frames 7-8: Right leg stepping forward smoothly back into Frame 1 stride.
```

### 3. `domain_crouch` (Agachado de pantera lista para saltar — 8 frames, SIN patada)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same hoodie and cargo pants outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low predatory CROUCHING feline stance (NO kicking):
- Frames 1-2: Dropping knees deep toward the floor while raising neon-pink clawed hands in guard.
- Frames 3-8: Holding a very low stable panther crouch close to the floor, knees deeply bent, glowing pink claws poised near her chin, black cat tail curling low behind her with a subtle pink-gold pulse.
```

### 4. `domain_jump` (Salto vertical super-felino — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: explosive vertical super-feline JUMP:
- Frames 1-2: Deep crouch launch charging pink-and-gold sparks under her Converse sneakers.
- Frames 3-4: Blasting upward into the air, cat tail streaming down, glowing claws raised.
- Frames 5-6: Hovering at peak height with knees tucked in an agile mid-air cat pose and crackling pink-gold aura wisps.
- Frames 7-8: Descending and landing softly on both feet with knees bent in claw guard.
```

### 5. `domain_jump_fwd` (Salto de pantera hacia adelante — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: athletic FORWARD PANTHER POUNCE / somersault toward the right:
- Frames 1-2: Leaning forward launching off her feet with a pink-gold burst.
- Frames 3-5: Mid-air forward tucked spin toward the right leaving a neon-pink and golden cat-tail ribbon trail.
- Frames 6-8: Untucking and landing cleanly facing right in glowing claw guard.
```

### 6. `domain_jump_back` (Salto evasivo felino hacia atrás — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: rapid BACKWARD evasive feline backflip/hop to the left while ALWAYS facing right:
- Frames 1-2: Pushing off front foot leaning back.
- Frames 3-6: Airborne backward arc drifting left, cat tail balancing in air, neon-pink claws in guard facing right.
- Frames 7-8: Landing lightly in fighting guard facing right.
```

### 7. `domain_l1` (Zarpazo láser veloz L1 — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: blazing fast LEFT NEON CLAW SLASH (L1) forward to the right:
- Frames 1-2: Pulling left neon-clawed hand back at shoulder.
- Frames 3-5: Slashing left hand forward to the right, carving three razor-sharp neon-pink and golden-espresso claw streaks through the air.
- Frames 6-8: Retracting smoothly back to fighting guard.
```

### 8. `domain_l2` (Zarpazo cruzado en X L2 — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: explosive RIGHT CROSS DOUBLE-CLAW REND (L2) forward to the right:
- Frames 1-2: Twisting hips and right shoulder back, energy claws flaring bright pink-gold.
- Frames 3-5: Tearing forward with her right hand (and follow-up left) creating a blazing X-shaped neon-pink and golden-amber claw energy slash.
- Frames 6-8: Snapping back to balanced fighting guard.
```

### 9. `domain_l3` (Patada alta + latigazo de cola felina L3 — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: high-speed ROUNDHOUSE KICK & TAIL WHIP (L3) to the right:
- Frames 1-2: Pivoting on left foot, raising right knee and coiling her glowing cat tail.
- Frames 3-5: Extending right leg straight to the right while whipping her glowing cat tail in a blazing neon-pink and golden crescent slash arc.
- Frames 6-8: Folding knee back and planting foot down into guard.
```

### 10. `domain_heavy` (Garra Gigante Espectral de Pantera + Espresso — equivalente al Puño Gigante — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: signature heavy GIANT SPECTRAL CAT-PAW SMASH forward:
- Frames 1-2: Pulling right clawed arm back as dark-espresso lightning and neon-pink energy condense around her forearm.
- Frames 3-5: Lunging forward and slamming her arm to the right as a MASSIVE oversized translucent black-and-neon-pink spectral panther paw with glowing golden razor claws materializes over her hand, tearing forward with a huge shockwave.
- Frames 6-8: Follow-through impact pose as the giant spectral cat paw dissolves into pink-gold sparks, returning cleanly to guard.
```

### 11. `domain_sweep` (Barrida baja con estela de garras — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low crouching SWEEP KICK & TAIL SWIPE:
- Frames 1-2: Dropping low onto left hand near the floor.
- Frames 3-5: Extending right leg and whipping her glowing tail along the floor to the right with a neon-pink and gold ground wave.
- Frames 6-8: Pulling leg back and rising smoothly to standing guard.
```

### 12. `domain_air` (Zarpazo aéreo de pantera en picada — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air DIVING PANTHER CLAW SLASH angled down-right:
- Frames 1-2: Mid-air tuck with both neon-clawed hands crossed at chest.
- Frames 3-5: Slashing both clawed hands and kicking diagonally downward-right with a blazing neon-pink and golden 6-claw slash burst.
- Frames 6-8: Folding limbs back for landing.
```

### 13. `domain_block` (Escudo Espectral Felino — 8 frames, cabeza y orejas 100% completas)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body with generous headroom above her cat ears so they are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: tight defensive AWAKENED BLOCK guard:
- Frames 1-2: Crossing both neon-clawed forearms in front of chest and face.
- Frames 3-8: Holding a rock-solid guard projecting a glowing translucent neon-pink and golden cat-head energy barrier shield in front of her arms.
```

### 14. `domain_hitstun` (Recibir golpe transformada — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: anime HITSTUN recoil:
- Frames 1-4: Head and torso snapping back to the left from impact, cat ears flattened back, tail bristling, pink sparks scattering.
- Frames 5-8: Digging heels in and recovering back into her glowing claw stance.
```

### 15. `domain_ko` (K.O. transformada — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall:
- Frames 1-3: Launched backward off her feet to the left in mid-air.
- Frames 4-6: Hitting the floor on her back and bouncing once.
- Frames 7-8: Lying flat on the floor defeated as the pink claw glow fades.
```

### 16. `domain_espresso` (Sobrecarga «Espresso Nueve Vidas» `sc` — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: awakened coffee power-up buff:
- Frames 1-2: Raising a glowing golden espresso cup with neon-pink cat latte art to her mouth.
- Frames 3-5: Taking a sip as her cat ears perk up and a blazing burst of golden-amber steam and neon-pink paw energy erupts around her.
- Frames 6-8: Lowering the cup with a fierce glowing-eyed smile, ready to strike.
```

### 17. `domain_cast_sudo` (Lanzamiento de Esfera Felina Gigante `sa` / `sb` — 8 frames)
```text
Keep the EXACT same transformed AWAKENED NEKO-BARISTA Carito from the attached reference image (black/pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, same outfit). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: two-handed giant cat-spirit energy blast:
- Frames 1-3: Pulling both neon-clawed hands back at her hip charging a blazing neon-pink, golden-cream, and dark-espresso energy orb with cat-ear silhouettes.
- Frames 4-6: Thrusting both clawed palms forward to the right unleashing a massive pink-and-gold feline energy blast.
- Frames 7-8: Returning smoothly to fighting guard.
```

---

## 🐱☕ BLOQUE 3: Objetos, Proyectiles y Trampas (`4×2` — 8 Frames en `16:9` sobre `#FF00FF`)

### 1. `michi_trap` (`assets/vfx/carito/michi_trap_00..07.png` — Gatito Negro que Salta y Araña `sd`)
```text
2D anime fighting game summon/trap VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between cells, NO grid lines, NO text, NO floor shadows, NO human character) on a flat solid #FF00FF magenta background. A cute but fierce black cat with glowing golden eyes facing RIGHT performing a pounce-and-scratch trap attack:
- Frames 1-2: The black cat sitting alert on a glowing golden latte-art paw circle, then crouching low with ears back ready to pounce.
- Frames 3-4: Leaping forward dynamically through the air toward the right with front paws extended and glowing neon-pink claws unsheathed.
- Frames 5-7: Unleashing a wild flurry of rapid cat scratches in mid-air with huge bright neon-pink and golden claw slash streaks criss-crossing in front of it.
- Frame 8: Landing agilely and vanishing in a burst of golden coffee steam and pink paw sparkles.
```

### 2. `latte_proj` (`assets/vfx/carito/latte_proj_00..07.png` — Proyectil Base «Zarpazo Latte» `sa`)
```text
2D anime fighting game projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background. A flying barista projectile made of glowing creamy latte-art foam shaped like a cat head with three sharp neon-pink claw crescents at the front, traveling toward the RIGHT:
- Frames 1-2: Condensing from swirling golden espresso and creamy white latte foam into a cat-shaped wave with glowing pink claw tips.
- Frames 3-6: Flying forward at high speed toward the right, rotating slightly and trailing warm golden steam and tiny foam hearts.
- Frames 7-8: Splashing and detonating outward on impact into a burst of golden latte foam droplets and neon-pink scratch sparks.
```

### 3. `domain_cat_proj` (`assets/vfx/carito/domain_proj_00..07.png` — Bola Felina Gigante Transformada `sa`/`sb`)
```text
2D anime fighting game super projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background. A massive, high-energy spectral panther/cat head energy sphere infused with neon-pink flames, golden espresso foam rings, and dark lightning flying toward the RIGHT:
- Frames 1-2: Igniting and expanding from crackling dark-espresso lightning and neon-pink sparks into a giant glowing cat-spirit orb.
- Frames 3-6: Full blazing giant black-pink-and-gold spectral cat-head fireball surging right with roaring feline eyes, orbiting latte rings, and trailing pink-gold plasma.
- Frames 7-8: Exploding outward in a colossal neon-pink and golden claw-mark shockwave burst on impact.
```

### 4. `pitcher_splash` (`assets/vfx/carito/pitcher_splash_00..07.png` — Explosión de Jarra de Barista + Garras)
```text
2D anime fighting game attack VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background. A stainless-steel barista milk pitcher unleashing a boiling espresso wave and claw slash toward the RIGHT:
- Frames 1-2: A shiny silver barista milk pitcher tilting forward as glowing golden latte foam surges from its spout.
- Frames 3-6: A massive crescent tidal wave of hot espresso and creamy latte foam erupting to the right, torn through by three huge glowing neon-pink cat-claw slash marks.
- Frames 7-8: Dissipating into golden steam rings and sparkling pink foam droplets.
```

---

## ✨ BLOQUE 4: Auras Animadas en Sprite Sheet (`4×2` — 8 Frames Fluidos en Bucle sobre `#FF00FF`)

### 1. `carito_base_aura` (`assets/vfx/carito/base_aura_00..07.png` — Aura Barista de Vapor Dorado y Patitas)
```text
2D anime fighting game character aura VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character inside — completely hollow center so a fighter sprite can be placed inside it) on a flat solid #FF00FF magenta background with hard crisp cel-shaded edges and ZERO semi-transparent magenta glow.
Animation: seamless 8-frame looping BARISTA LATTE & CAT-PAW AURA:
- Frames 1-8: A vertical fighter-sized aura ring featuring a glowing golden latte-art summoning ring at the base, crisp cel-shaded ribbons of warm golden-amber and cream coffee steam spiralling upward around an empty center, and bright neon-pink cat-paw icons and sparkles rising and cycling smoothly from Frame 1 to Frame 8 for a fluid continuous loop.
```

### 2. `carito_neko_aura` (`assets/vfx/carito/neko_aura_00..07.png` — Aura Transformación Gatuna Despertada)
```text
2D anime fighting game awakened boss aura VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character inside — hollow center for the fighter sprite) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO magenta gradient bleed.
Animation: seamless 8-frame looping AWAKENED NEKO-BARISTA BATTLE AURA:
- Frames 1-8: An intense vertical anime energy aura featuring a rotating neon-pink and golden cat-crest ring on the floor, surging cel-shaded flames of neon-pink and golden-amber energy rising along the left and right sides, crackling dark-espresso lightning bolts, and a tall spectral outline of glowing cat ears and twin cat tails flickering behind the aura column in a smooth 8-frame loop.
```

---

## 🏮 BLOQUE 5: Escenarios Multicapa por Separado (`16:9` — 4 Capas Independientes c/u)

> [!CAUTION]
> **Regla de Oro de las 4 Capas (igual que en Cristian):**
> - **`bg_sky.png`** es el **fondo completo** (NO lleva `#FF00FF`).
> - **`bg_far.png`** y **`bg_mid.png`** se piden como **objetos aislados en los costados izquierdo y derecho** sobre `#FF00FF` (`NO sky, NO floor, NO horizon`), dejando el centro vacío (`60-65%`) para que no tapen el cielo ni a los peleadores.
> - **`floor.png`** lleva el **72% superior vacío en `#FF00FF`** y solo el **28% inferior** con la franja del piso en perspectiva.

---

### ☕ Escenario 1 (Normal): «Cafetería de Especialidad & Cat Café» (`assets/stages/carito_cafe/`)

#### 1. `bg_sky.png` (Fondo principal interior/ventanal — SIN `#FF00FF`)
```text
2D anime cel-shaded fighting game stage background, wide 16:9 landscape, bold dark comic outlines. Interior back wall of a cozy, trendy specialty coffee shop and Cat Café seen straight-on: large warm vintage brick and wooden back wall with wide glass windows showing a twilight purple-and-amber city street outside, hanging warm Edison fairy lights across the ceiling, a glowing neon sign on the upper center wall showing a steaming coffee cup with cat ears, wooden wall shelves with coffee jars and cute sleeping cats in the high background. NO characters, NO foreground tables blocking the center, NO floor in the foreground, NO text.
```

#### 2. `bg_far.png` (Barras de espresso y estanterías para gatos en los costados — SOBRE `#FF00FF`)
```text
2D fighting game parallax prop layer, wide 16:9 landscape, isolated objects ONLY on a 100% empty flat solid #FF00FF magenta background (NO sky, NO floor, NO walls, NO horizon): on the far left edge, a wooden cat-tree shelf with a cute black cat and a vintage espresso grinder; on the far right edge, a specialty coffee counter corner with a gleaming copper-and-steel espresso machine steaming gently and hanging ceramic mugs. The entire middle 65% of the image is completely empty #FF00FF magenta. Bold cel-shaded comic outlines.
```

#### 3. `bg_mid.png` (Mesitas de cafetería y plantas en los extremos — SOBRE `#FF00FF`)
```text
2D fighting game midground side-prop layer, wide 16:9 landscape, isolated props ONLY on a 100% empty flat solid #FF00FF magenta background (NO sky, NO floor, NO walls, NO horizon): on the far left side, a small round wooden café table with two steaming latte cups showing heart foam art and a potted monstera plant; on the far right side, a cozy café armchair with a cat-paw cushion and a chalkboard menu stand (with cat & cup icons, no text). The entire center 65% of the image is completely empty #FF00FF magenta. Bold cel-shaded comic outlines.
```

#### 4. `floor.png` (Franja inferior de piso de madera y tapete de gatito — SOBRE `#FF00FF`)
```text
2D fighting game floor strip ONLY, wide 16:9 landscape: upper 72% of the image is 100% empty flat solid #FF00FF magenta, bottom 28% is a clean perspective-angled warm polished dark-oak wooden coffee shop floor with crisp comic perspective planks and a circular cream-and-brown woven rug in the center featuring a cute stylized cat-paw latte emblem. NO walls, NO furniture above the floor line, NO sky, NO characters.
```

---

### 🌌🐾 Escenario 2 (Dominio): «SANTUARIO NEKO-BARISTA — Cafetería de las Nueve Vidas» (`assets/stages/carito_domain/`)

#### 1. `bg_sky.png` (Cielo místico nocturno con Luna Felina y Nebulosa Latte — SIN `#FF00FF`)
```text
2D epic anime fighting game domain background, wide 16:9 landscape, bold cel-shaded comic outlines. Mystical cosmic night dimension in deep espresso-indigo, glowing magenta-pink, and warm golden-amber: a colossal glowing golden full moon in the upper center shaped subtly like a luminous cat iris surrounded by swirling creamy-gold latte-art nebula clouds and floating pink paw-print constellations radiating across the sky. NO floor, NO buildings, NO characters, NO text.
```

#### 2. `bg_far.png` ( Espíritus de gatos gigantes y tazas flotantes en los costados — SOBRE `#FF00FF`)
```text
2D anime fighting game parallax layer, wide 16:9 landscape, isolated floating elements ONLY on a 100% empty flat solid #FF00FF magenta background (NO sky, NO floor, NO horizon): floating in the upper-left and upper-right areas are translucent glowing neon-pink and golden spectral cat guardians sitting on swirling clouds of golden coffee steam alongside levitating golden espresso cups, leaving the center 65% and bottom completely empty #FF00FF magenta. Bold cel-shaded comic outlines.
```

#### 3. `bg_mid.png` (Columnas de cafetería mística y rayos rosa/dorado a los lados — SOBRE `#FF00FF`)
```text
2D anime fighting game midground prop layer, wide 16:9 landscape, isolated floating pillars ONLY on a 100% empty flat solid #FF00FF magenta background (NO sky, NO floor, NO horizon): levitating dark-obsidian and gold ornate cat-statue pillars and floating barista portafilters placed ONLY on the far left and far right sides, wrapped in crackling neon-pink claw energy and golden coffee-steam ribbons, leaving the center 65% completely empty #FF00FF magenta. Bold cel-shaded comic outlines.
```

#### 4. `floor.png` (Arena mística con sello de Arte Latte y Garras Neón — SOBRE `#FF00FF`)
```text
2D anime fighting game floor strip ONLY, wide 16:9 landscape: upper 72% of the image is 100% empty flat solid #FF00FF magenta, bottom 28% is a dark espresso-stone mystical arena floor in front perspective inlaid with a massive glowing golden latte-art cat summoning circle and neon-pink claw shockwave cracks along the surface. NO sky, NO pillars above the horizon, NO characters.
```


---

## 🎬 BLOQUE 6: Videos Cinemáticos (Google Flow / Veo / Kling — `16:9`)

> [!TIP]
> **Consejo para que el video mantenga el diseño exacto de Carito:**
> Al generar cada video en Google Flow / Veo (o si primero generas el *primer fotograma* en Gemini y lo animas como *Image-to-Video*), **sube [carito_base_referencia.png](file:///C:/Users/abner/Desktop/juegos%20hechos/videos/carito_base_referencia.png) como imagen de referencia**. Cuando tengas los `.mp4`, yo los convierto automáticamente a `.ogv` y los instalo en `assets/intros/carito/`, `assets/domains/carito/` y `assets/fatalities/carito/`.

---

### 1. Video de Intro de Combate (`assets/intros/carito/intro.ogv` — 4 a 6 segundos, `16:9`)
```text
2D anime cel-shaded fighting game cinematic intro video, wide 16:9 landscape, bold dark comic outlines, vibrant lighting. Keep the EXACT same character design from the reference image: young Latina woman "Carito" with shoulder-length straight black hair and parted bangs, gold "A" necklace, open waist-length two-tone black-and-grey hoodie over a cream top with a black cat face print, high-waisted warm latte-beige linen palazzo trousers with a waist bow-belt, and black low-top Converse sneakers.
Cinematic sequence:
- Seconds 0-2: Inside a warm, cozy neon-lit Cat Café at night, Carito stands behind an espresso bar pouring steaming milk from a silver barista pitcher into a ceramic mug, forming a glowing golden cat-face latte art while a cute black cat with golden eyes sits on her shoulder.
- Seconds 2-4: She takes a quick sip, winks playfully at the camera with a confident smile, and the black cat leaps forward dissolving into swirling neon-pink and golden coffee-steam sparks.
- Seconds 4-6: Dynamic anime camera zoom-in as Carito steps onto the wooden fighting floor and snaps both hands up into her agile cat-claw fighting stance surrounded by floating pink paw sparkles. No text, smooth 24fps anime motion.
```

---

### 2. Video de Expansión de Dominio + Transformación Gatuna (`assets/domains/carito/domain.ogv` — 6 a 8 segundos, `16:9`)
```text
2D epic anime fighting game Domain Expansion & Transformation cinematic video, wide 16:9 landscape, bold cel-shaded comic outlines, high-impact anime VFX. Keep the EXACT same character "Carito" from the reference image (black hair with parted bangs, gold "A" necklace, black-and-grey short hoodie, cream black-cat top, warm latte-beige linen palazzo trousers with bow-belt, black low-top Converse).
Cinematic sequence ("Santuario Neko-Barista — Cafetería de las Nueve Vidas"):
- Seconds 0-2: Extreme close-up on Carito's face and hands; she crosses her arms and forms a cat-claw hand seal as her brown eyes ignite into blazing golden-amber feline slits with a confident smile.
- Seconds 2-4: A colossal shockwave of golden espresso steam and neon-pink energy erupts around her; sleek black cat ears with neon-pink inner glow sprout from her head, a long black cat tail with a blazing pink-gold flame tip unfurls behind her, and razor-sharp neon-pink energy claws extend from her fingers.
- Seconds 4-8: The camera pulls back wide as reality shatters into a mystical cosmic Cat Café dimension under a giant golden cat-eye full moon; nine giant glowing spectral black-and-pink cat guardians materialize in the swirling latte-art nebula sky behind Awakened Neko-Barista Carito as she slashes the camera with a blinding pink-gold claw burst. No text.
```

---

### 3. Video de Fatality — «Nueve Vidas en Taza» (`assets/fatalities/carito/fatality.ogv` — 8 a 10 segundos, `16:9`)
```text
2D anime cel-shaded fighting game FATALITY cinematic finisher video, wide 16:9 landscape, bold dark comic outlines, dramatic dark café spotlight lighting. Character: Awakened Neko-Barista "Carito" (shoulder-length black hair, glowing black-and-pink cat ears, glowing black cat tail, golden feline eyes, neon-pink energy claws, gold "A" necklace, black-and-grey hoodie, cream cat top, warm latte-beige linen palazzo trousers with bow-belt, black low-top Converse).
Cinematic sequence ("Nueve Vidas en Taza"):
- Seconds 0-3: The arena plunges into midnight darkness lit only by warm golden café spotlights; nine fierce black cats with glowing golden eyes surround the dizzy, defeated opponent silhouette in a glowing latte-art summoning circle on the floor.
- Seconds 3-6: At Carito's finger snap, all nine cats pounce simultaneously in an ultra-fast anime flurry of criss-crossing neon-pink and golden claw slash streaks that fill the entire screen, launching the opponent into a giant floating porcelain espresso cup.
- Seconds 6-10: Carito leaps high above in her awakened cat form with a giant spectral panther paw and pours a massive boiling tidal wave of golden espresso and creamy foam from a gleaming barista pitcher down into the giant cup, creating a colossal glowing cat-face latte art explosion; final close-up of Carito winking and playfully sticking out the tip of her tongue in victory as pink paw sparks fall around her. No text.
```
