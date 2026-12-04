# 👑🇬🇧 Prompts Ultra Específicos — MISS ENGLISH («Queen of English»)

> [!IMPORTANT]
> **Flujo exacto para que quede 100% consistente con su foto real y el estilo del juego:**
> 1. **Foto base guardada:** [`referencias_personajes/miss_english.jpg`](../referencias_personajes/miss_english.jpg)
> 2. **Paso 1 (Forma Base):** Genera primero **`idle`** adjuntando [`referencias_personajes/miss_english.jpg`](../referencias_personajes/miss_english.jpg) en Gemini / Nano Banana.
> 3. **Paso 2 (Resto de Forma Base):** Pásame esa primera hoja de `idle` para recortarte **`miss_english_base_referencia.png`** (1 solo frame limpio). Con ese frame adjunto generas las otras **18 hojas del Bloque 1**.
> 4. **Paso 3 (Transformación Dominio):** Genera **`domain_idle`** adjuntando `miss_english_base_referencia.png`; pásamelo para recortarte **`miss_english_domain_base_referencia.png`** y con ese generas las otras **17 hojas del Bloque 2**.
> 5. **Regla estricta:** `16:9`, cuadrícula **`4 columns x 2 rows`** (`8 celdas` amplias con margen entre poses, **NO grid lines, NO text, NO floor shadows**), fondo sólido plano **`#FF00FF`** magenta puro.
> 6. **Importante en Forma Transformada:** En todas las hojas de **Queen of English**, dejamos **margen extra arriba de la corona** (`generous headroom above her golden crown`) para que la corona NUNCA se recorte en `jump` ni `block`.
> 7. **Nota del juego:** Miss English (`c15`) entra completa en **Versus**, **Torre Arcade** y **Crónicas** (excluida por ahora del selector de **Modo Historia**).

---

## ☕📚 BLOQUE 1: Miss English Forma Base (`assets/characters/miss_english/`) — 19 Hojas (`4×2`, 8 Frames)

### 1. `idle` (Guardia alegre y recochera — **Generar PRIMERO adjuntando `referencias_personajes/miss_english.jpg`**)
```text
2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Character "Miss English": warm cheerful Colombian woman strictly matching the attached reference photo — bright joyful beaming smile, expressive eyes, dark brown hair pulled back neatly into a clean high ponytail, distinctive long colorful woven handmade beaded earrings (bright yellow, red, orange, blue stripes). Outfit: a fitted dark navy-blue short-sleeve crew-neck t-shirt, a bright emerald-green teacher lanyard around her neck holding a white ID badge, classic blue denim jeans, and clean white comfortable sneakers with subtle navy trim.
Animation: seamless 8-frame looping IDLE cheerful energetic boxer-teacher bounce facing right:
- All 8 frames keep the EXACT same upright proportions and lively smiling fighting guard (fists playfully raised near chest/chin, green lanyard and colorful earrings swaying lightly), bouncing energetically in place across Frames 1 to 8.
```

### 2. `walk` (Caminata animada hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, cheerful Colombian woman with bright beaming smile, dark hair in high ponytail, long colorful yellow-red-blue woven earrings, dark navy t-shirt, emerald-green teacher lanyard with white ID badge, blue jeans, white sneakers with navy trim). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: seamless 8-frame upbeat energetic FORWARD WALK facing right:
- Frames 1-4: Stepping briskly forward onto right sneaker with joyful confident posture, fists held playfully in guard, green lanyard and colorful earrings moving naturally.
- Frames 5-8: Alternating crisp stride onto left sneaker and cycling seamlessly back into Frame 1 with consistent head height.
```

### 3. `crouch` (Agachada en guardia — 8 frames, SIN patada)
```text
Keep the EXACT same character from the attached reference image (Miss English, bright beaming smile, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: agile CROUCHING defensive guard stance (NO kicking, NO punching):
- Frames 1-2: Bending both knees smoothly downward from standing fighting guard.
- Frames 3-8: Holding a low balanced crouch close to the floor with knees bent, fists guarding chin, playful alert expression facing right.
```

### 4. `jump` (Salto vertical — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (Miss English, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom above her head and ponytail so NOTHING is clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: lively vertical athletic JUMP cycle facing right:
- Frames 1-2: Quick knee bend anticipation before spring takeoff.
- Frames 3-4: Springing upward cleanly with energetic smile and ponytail flying.
- Frames 5-6: Peak mid-air hover with knees neatly tucked.
- Frames 7-8: Descending and landing softly on both white sneakers back in fighting guard.
```

### 5. `jump_fwd` (Salto acrobático hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: upbeat FORWARD VAULT / tucked flip jump toward the right:
- Frames 1-2: Forward-leaning launch off the ground.
- Frames 3-5: Mid-air forward tucked spin toward the right with a bright royal-gold and crimson motion arc.
- Frames 6-8: Untucking smoothly and landing cleanly facing right in guard.
```

### 6. `jump_back` (Salto evasivo hacia atrás — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive hop toward the left while ALWAYS facing right:
- Frames 1-2: Leaning back pushing off front sneaker.
- Frames 3-6: Airborne backward hop drifting left, knees lightly tucked, fists guarding facing right.
- Frames 7-8: Landing lightly on both white sneakers back into guard facing right.
```

### 7. `l1` (Golpe ligero 1 — Jab izquierdo rápido — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, beaming smile, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: snappy fast LEFT JAB (L1) forward to the right:
- Frames 1-2: Coiling left fist near chin.
- Frames 3-5: Snapping a crisp left jab straight right with a bright royal-gold and blue impact trail, right fist guarding chin.
- Frames 6-8: Retracting smoothly back into fighting guard.
```

### 8. `l2` (Golpe ligero 2 — Recto derecho animoso — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, beaming smile, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: energetic stepping RIGHT CROSS PUNCH (L2) forward to the right:
- Frames 1-2: Pivoting shoulders back charging right fist.
- Frames 3-5: Driving right punch straight forward with torso twist and golden-crimson punch streak.
- Frames 6-8: Recovering cleanly back into fighting stance.
```

### 9. `l3` (Combo 3 — Patada alta con ritmo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, beaming smile, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: lively HIGH ROUNDHOUSE KICK (L3) to the right:
- Frames 1-2: Planting left foot and chambering right knee high.
- Frames 3-5: Whipping right white sneaker cleanly in a high kick toward the right with a royal-gold and crimson crescent arc.
- Frames 6-8: Planting foot smoothly back down into fighting guard.
```

### 10. `heavy` (Golpe fuerte — Uppercut real dorado-carmesí — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, beaming energetic grin, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: powerful HEAVY LAUNCHING UPPERCUT toward the right:
- Frames 1-2: Dropping hips slightly and coiling right fist low.
- Frames 3-5: Stepping forward-right and blasting an energetic upward-forward uppercut with a bright royal-gold, crimson, and navy energy arc.
- Frames 6-8: Follow-through landing cleanly back into fighting guard.
```

### 11. `sweep` (Barrida baja ágil — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low agile SLIDING SWEEP KICK along the floor to the right:
- Frames 1-2: Dropping low bracing on left hand and bent leg.
- Frames 3-5: Extending right white sneaker swiftly along floor height in a clean low sweep kick with golden motion streak.
- Frames 6-8: Springing swiftly back upright into standing guard.
```

### 12. `air` (Patada aérea — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: cheerful mid-air FLYING DROP KICK angled down-right:
- Frames 1-2: Mid-air tucked knee wind-up.
- Frames 3-6: Extending flying kick diagonally downward-right with a bright royal-gold and crimson wind streak.
- Frames 7-8: Folding leg cleanly for landing.
```

### 13. `block` (Bloqueo firme — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (Miss English, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so her head and ponytail are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: sturdy defensive BLOCK guard facing right:
- Frames 1-2: Raising both forearms neatly across chest/chin.
- Frames 3-6: Bracing solidly behind forearms with a subtle golden-blue guard shimmer, full head and ponytail visible.
- Frames 7-8: Lowering arms cleanly back into fighting stance.
```

### 14. `hitstun` (Recibir golpe — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Head and torso snapping backward to the left from impact, ponytail and earrings swinging playfully, wincing expression.
- Frames 5-8: Catching balance and snapping right back into smiling fighting guard.
```

### 15. `ko` (Derrota / Caída al suelo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall backward:
- Frames 1-3: Knocked off her feet backward toward the left, tilting horizontally in mid-air.
- Frames 4-6: Hitting the floor on her back with a small impact bounce.
- Frames 7-8: Lying flat on the floor dizzy/unconscious with eyes closed.
```

### 16. `intro` (Entrada recochera de clase — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, warm beaming laughing smile, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. NO text bubbles.
Animation: lively playful teacher INTRO sequence facing right:
- Frames 1-2: Stepping in cheerfully adjusting her green lanyard badge with one hand and waving/laughing playfully.
- Frames 3-5: Pointing forward-right enthusiastically with a big confident grin as tiny golden star sparkles pop near her fingertip.
- Frames 6-8: Hopping playfully into her bouncy fighting guard facing right.
```

### 17. `espresso` (Especial `sc` «Break Time!» — sorbo alegre + chispas — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, bright laughing smile, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. NO text.
Animation: joyful "BREAK TIME!" coffee/tea boost activation:
- Frames 1-2: Holding up a cute bright red-blue-gold British-style coffee mug in her right hand and taking an energetic sip with a cheerful wink/smile.
- Frames 3-5: Lowering the cup away cleanly while radiant golden star sparkles and emerald-gold energy glints swirl lightly around her feet/hands (NO huge aura hiding her body).
- Frames 6-8: Snapping back happily into her fighting guard facing right.
```

### 18. `cast_sudo` (Especial `sa`/`sb`/`sd` «¡Verb To Be!» / «Pop Quiz!» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miss English, bright joyful grin, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO text/letters drawn.
Animation: charismatic GOLDEN-ROYAL VOICEWAVE / SPARK LAUNCH toward the right (keep effects compact near hand so she never shrinks):
- Frames 1-3: Pulling right hand back near shoulder with bright golden, royal-blue, and crimson star sparks spinning cleanly in her palm.
- Frames 4-6: Thrusting open palm/pointing forward decisively toward the RIGHT with a radiant gold-and-crimson energy burst cone.
- Frames 7-8: Recovering effortlessly back into her smiling fighting guard.
```

### 19. `throw` (Lanzar objeto del escenario — 8 frames, **SIN objeto en manos**)
```text
Keep the EXACT same character from the attached reference image (Miss English, bright smile, high ponytail, long colorful woven earrings, navy t-shirt, green lanyard with white ID badge, blue jeans, white sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in her hands (empty gripping hands only).
Animation: 8-frame rapid STAGE OBJECT PICKUP & OVERHAND THROW toward the RIGHT:
- Frames 1-2: Quick agile squat reaching both empty open hands down-right to grab an invisible heavy object and lift it briskly.
- Frames 3-4: Coiling torso back with right hand cocked behind shoulder.
- Frames 5-6: Energetic forward throw toward the RIGHT with empty open release hand and crisp gold-blue speed arc.
- Frames 7-8: Snapping cleanly back into fighting guard facing right.
```

---

## 👑❤️ BLOQUE 2: Transformación «Queen of English» (`assets/characters/miss_english_domain/`) — 18 Hojas

> [!TIP]
> **Paso 1:** Genera primero **`domain_idle`** adjuntando `miss_english_base_referencia.png`.
> **Paso 2:** Pásame esa hoja para recortarte **`miss_english_domain_base_referencia.png`**, y con ella generas las otras 17 hojas transformadas.

### 1. `domain_idle` (Guardia Queen of English — **Generar PRIMERO con `miss_english_base_referencia.png`**)
```text
Transform the exact same cheerful Colombian woman "Miss English" from the attached reference image (keeping her exact joyful beaming smile, expressive eyes, dark hair in a clean high ponytail, and her distinctive long colorful woven earrings now sparkling like bright royal gems) into an awakened "QUEEN OF ENGLISH" pop-royal anime fighting transformation:
- Wearing a sleek tilted GOLDEN ROYAL CROWN resting cleanly atop her head (leave generous extra space above the crown so it is NEVER clipped), plus cool subtle golden-tinted starlight confidence.
- Wearing a tailored deep navy-blue & crimson-red British pop-royal cropped blazer jacket with crisp gold trim and shoulder epaulettes, worn over her dark navy shirt, with her emerald-green lanyard now transformed into a glowing emerald-and-gold royal teacher medallion crest at her chest, and a flowing CRIMSON-RED ROYAL CAPE with golden fur-trim edge billowing neatly behind her shoulders (kept compact inside cell).
- Wearing sleek dark navy fitted pants with gold side piping and stylish navy-and-gold ankle boots.
2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with EXTRA generous headroom above her golden crown so the crown is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame looping IDLE playful queen fighting stance facing right, red cape swaying softly and tiny gold-crimson-blue sparkles twinkling near her crown and boots across Frames 1 to 8.
```

### 2. `domain_walk`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (joyful smiling face, high ponytail, colorful gem-like woven earrings, golden royal crown, navy-and-crimson British pop-royal cropped jacket with gold trim, emerald-gold chest medallion, crimson royal cape with gold trim, dark navy pants with gold piping, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame strutting confident FORWARD WALK facing right, crimson cape trailing heroically and cheerful fighting fists raised across Frames 1 to 8.
```

### 3. `domain_crouch`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low CROUCHING defensive stance (NO kicking, NO punching):
- Frames 1-2: Dropping smoothly into a neat royal combat crouch.
- Frames 3-8: Holding a low balanced crouch close to the ground with fists guarding chin, crimson cape draped tidily behind her, subtle playful bounce facing right.
```

### 4. `domain_jump`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA generous headroom above her golden crown so the crown is NEVER clipped even at peak jump, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: vertical lively royal JUMP cycle facing right:
- Frames 1-2: Crouch anticipation with golden sparkles at boots.
- Frames 3-4: Springing upward cheerfully with crimson cape flaring.
- Frames 5-6: Peak mid-air hover knees tucked cleanly, crown fully intact below top edge.
- Frames 7-8: Landing softly on both boots back into guard.
```

### 5. `domain_jump_fwd`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: energetic FORWARD VAULT FLIP toward the right:
- Frames 1-2: Forward launch off boots.
- Frames 3-5: Mid-air forward tucked spin toward the right leaving a bright royal-gold and crimson starlight ribbon trail.
- Frames 6-8: Untucking smoothly and landing cleanly facing right in guard.
```

### 6. `domain_jump_back`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive leap toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front boot leaning backward.
- Frames 3-6: Airborne backward arc drifting left, crimson cape flowing, fists guarding right.
- Frames 7-8: Landing softly in fighting guard facing right.
```

### 7. `domain_l1`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: blazing fast LEFT JAB (L1) forward to the right:
- Frames 1-2: Chambering left fist.
- Frames 3-5: Snapping left punch straight forward with a sparkling royal-gold and crimson shock cone.
- Frames 6-8: Retracting smoothly back into guard.
```

### 8. `domain_l2`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: fierce cheerful stepping RIGHT CROSS PUNCH (L2) forward to the right:
- Frames 1-2: Winding torso and right fist back.
- Frames 3-5: Driving right fist forward with bright royal-gold, blue, and crimson starlight streak.
- Frames 6-8: Recovering cleanly back into guard.
```

### 9. `domain_l3`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dazzling HIGH ROUNDHOUSE KICK (L3) to the right:
- Frames 1-2: Planting left boot, chambering right knee high.
- Frames 3-5: Whipping navy-gold ankle boot horizontally across toward the right with a brilliant gold-and-crimson royal crescent slash.
- Frames 6-8: Planting cleanly back into fighting guard.
```

### 10. `domain_heavy`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: royal HEAVY LAUNCHING "BIG BEN" UPPERCUT toward the right:
- Frames 1-2: Coiling low as golden-crimson energy gathers around right fist.
- Frames 3-5: Stepping forward and blasting a massive upward-forward uppercut with an intense golden star & crimson-blue vortex arc, crown fully clear at top.
- Frames 6-8: Landing firmly back into fighting guard.
```

### 11. `domain_sweep`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: fast low ROYAL SLIDE SWEEP KICK along the floor to the right:
- Frames 1-2: Dropping low onto left hand.
- Frames 3-5: Sweeping right boot smoothly along floor height with a sharp golden-crimson light trail.
- Frames 6-8: Springing cleanly back up into standing guard.
```

### 12. `domain_air`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air ROYAL STARLIGHT DROP KICK angled down-right:
- Frames 1-2: Mid-air tucked knee wind-up.
- Frames 3-6: Extending flying kick diagonally downward-right with glowing gold-and-crimson energy ribbon.
- Frames 7-8: Folding leg cleanly for landing.
```

### 13. `domain_block`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her golden crown so the crown is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: proud defensive BLOCK stance facing right:
- Frames 1-2: Crossing forearms neatly across chest/chin.
- Frames 3-6: Bracing behind a shimmering golden-royal-blue shield glint, full face and crown clearly visible.
- Frames 7-8: Returning smoothly to fighting guard.
```

### 14. `domain_hitstun`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown staying on head, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Upper body snapping backward to the left from impact, red cape and ponytail swinging while golden crown stays cleanly atop her head.
- Frames 5-8: Steadying stance and snapping back into guard.
```

### 15. `domain_ko`
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall backward:
- Frames 1-3: Launched backward off her boots to the left.
- Frames 4-6: Hitting the floor on her back with crimson cape fanned cleanly and a small bounce.
- Frames 7-8: Lying flat defeated on the floor with eyes closed.
```

### 16. `domain_espresso` (Especial `sc` «Royal Break Time!» — 8 frames)
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (joyful beaming grin, golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. NO text.
Animation: joyful awakened "ROYAL TEA OVERDRIVE" power-up:
- Frames 1-2: Raising her golden-royal teacup playfully to take a quick triumphant sip, big playful grin.
- Frames 3-5: Tossing cup aside / raising arms triumphantly as crisp golden starlight and emerald-crimson sparkles swirl symmetrically at her sides (character center 100% clear).
- Frames 6-8: Snapping cheerfully back into fighting guard facing right.
```

### 17. `domain_cast_sudo` (Especial `sa`/`sb`/`sd` — 8 frames)
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (joyful confident grin, golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO text/letters drawn.
Animation: launching radiant golden-crimson-blue royal soundwave bursts toward the right (compact glow near hand so character never shrinks):
- Frames 1-3: Drawing right hand back as bright golden crown-star sparks compress cleanly over her palm.
- Frames 4-6: Thrusting forward-right, firing a dazzling golden, crimson, and royal-blue sonic wave toward the RIGHT.
- Frames 7-8: Recovering effortlessly into fighting guard.
```

### 18. `domain_throw` (Lanzar objeto transformada — 8 frames, **SIN objeto en manos**)
```text
Keep the EXACT same transformed QUEEN OF ENGLISH character from the attached reference image (golden crown, colorful earrings, navy-crimson gold-trimmed royal jacket, crimson royal cape, emerald-gold medallion, dark navy pants, navy-gold ankle boots). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above her crown, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in her hands (empty gripping hands only).
Animation: 8-frame awakened STAGE OBJECT PICKUP & ROYAL HURL toward the RIGHT:
- Frames 1-2: Agile squat grabbing an invisible heavy object with both empty open hands and lifting fast.
- Frames 3-4: Winding back overhead/behind shoulder with red cape flaring neatly (crown fully clear of top edge).
- Frames 5-6: Explosive forward hurl toward the RIGHT with empty open release hand and crisp gold-crimson motion arc.
- Frames 7-8: Returning cleanly to fighting guard facing right.
```

---

## ✨👑 BLOQUE 3: Aura, Proyectiles, Trampa, Escenario de Dominio y Videos (`.ogv`)

### 1. Aura Animada (`miss_english_aura`, 8 frames `4×2`, centro hueco)
```text
2D anime fighting game character aura VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character inside — completely hollow center so a fighter sprite can be placed inside it) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO semi-transparent magenta glow.
Animation: seamless 8-frame looping QUEEN OF ENGLISH POP-ROYAL STARLIGHT AURA:
- Frames 1-8: An upbeat vertical anime battle aura featuring a glowing golden royal-crown seal ring at floor level, swirling crisp cel-shaded crimson-red, royal-blue, and bright gold energy ribbons rising cleanly along the left and right flanks around a completely hollow center, accented with tiny colorful yellow-red-emerald diamond sparks (nod to her colorful woven earrings) drifting upward in a smooth 8-frame loop.
```

### 2. Proyectil Ligero (`sa`: *Onda «¡Verb To Be!»*, 8 frames `4×2`)
```text
2D anime fighting game projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO semi-transparent magenta glow. STRICTLY NO text/letters drawn. A fast spinning glowing golden star-and-crown energy crest surrounded by crimson and royal-blue soundwave rings flying toward the RIGHT:
- Frames 1-2: Forming rapidly from bright golden star sparks.
- Frames 3-6: Flying rapidly right leaving a crisp crimson, royal-blue, and gold celebratory confetti-spark trail.
- Frames 7-8: Bursting into joyful golden-red-blue starlight rings on impact.
```

### 3. Proyectil Pesado (`sb`: *Gran Onda «Speaking Exam!»*, 8 frames `4×2`)
```text
2D anime fighting game heavy projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO semi-transparent magenta glow. STRICTLY NO text/letters drawn. A massive bright gold, crimson-red, and royal-blue sonic crescent wave crowned with sparkling star-emblems surging toward the RIGHT:
- Frames 1-2: Charging into a roaring golden-crimson megaphone shockwave crescent.
- Frames 3-6: Surging fast right with bright trailing golden stars and colorful woven-gem sparks.
- Frames 7-8: Detonating into a large golden-crimson-blue starlight burst on impact.
```

### 4. Trampa de Suelo (`sd`: *Timbre / Micrófono «Pop Quiz!»*, 8 frames `4×2`)
```text
2D anime fighting game ground trap VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO semi-transparent magenta glow. STRICTLY NO text/letters drawn. A flat-perspective glowing golden British desk bell / pop-stage microphone seal planted on the floor:
- Frames 1-2: Golden royal quiz bell slamming cleanly onto the floor with a royal-blue and crimson shock ring.
- Frames 3-6: Seal spinning and pulsing cheerfully on the ground with small rising gold star and red-blue warning sparks.
- Frames 7-8: Erupting upward into a dazzling golden-crimson-blue celebratory starlight geyser blast when triggered.
```

### 5. Escenario de Dominio — *«London Classroom»* (`assets/stages/miss_english_domain/`, 4 capas `16:9`)
- **`sky.png`** *(16:9 sin `#FF00FF`)*:
  `2D cel-shaded anime fighting-game SKY background blending a grand London golden-hour sunset sky (warm amber, royal-blue, and soft crimson clouds) with floating shimmering golden dust motes. Strictly NO foreground clock towers, NO buildings, NO characters, NO text.`
- **`far.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game FAR LAYER on a solid flat #FF00FF magenta background (center 65% empty): stylized golden-lit silhouettes of London's Big Ben clock tower and Tower Bridge framing only the far left and right edges, center, bottom and sky area 100% solid #FF00FF.`
- **`mid.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game MIDGROUND LAYER on a solid flat #FF00FF magenta background (center 65% empty): playful mashup of iconic red British telephone booths, glowing classroom smartboards, and university desks decorated with gold stars only on the far left and right edges.`
- **`floor.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game FLOOR LAYER on a solid flat #FF00FF magenta background (top 68% solid #FF00FF): polished university classroom tile floor merged with a regal royal-blue and crimson runway carpet trimmed in glowing golden lines along the bottom 32% in strong 1-point perspective.`

### 6. Prompts de Video Cinemáticos (`16:9`, 4–5 seg c/u para convertir a `.ogv`)
- **Intro (`assets/intros/miss_english/intro.mp4 → intro.ogv`):**
  `2D cel-shaded anime fighting game battle intro cutscene, dynamic camera push-in on Miss English (warm cheerful Colombian woman with beaming laugh, dark high ponytail, colorful long woven earrings, dark navy t-shirt, emerald-green teacher lanyard with badge, blue jeans) playfully waving and laughing as she checks her class lanyard, then pointing enthusiastically forward with bright golden star sparkles before hopping into a lively fighting guard.`
- **Expansión de Dominio (`assets/domains/miss_english/domain.mp4 → domain.ogv`):**
  `2D cel-shaded anime ultimate transformation cutscene: Miss English flashes a playful energetic grin and claps her hands, golden starlight and crimson-blue energy burst around her transforming her outfit into a navy-and-crimson British pop-royal jacket, billowing crimson royal cape, emerald-gold crest, and tilted golden crown atop her head, zooming out to reveal a sunlit London-meets-university classroom stage with Big Ben glowing in the background.`
- **Fatality Base (`assets/fatalities/miss_english/fatality.mp4 → fatality.ogv`) & Dominio (`fatality_domain.mp4 → fatality_domain.ogv`) — *«Final Oral Exam!»*:**
  `2D cel-shaded anime fighting game finishing move cutscene: Miss English winks playfully and snaps her fingers, summoning giant glowing golden star shockwaves and red-blue royal energy beams that launch the defeated opponent silhouette sky-high as a colossal golden chime shockwave bursts in front of Big Ben's clockface.`
