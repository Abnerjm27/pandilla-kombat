# 🕺🪩 Prompts Ultra Específicos Frame por Frame — RONALD ("El Rey del Flow / Disco 80s")

> [!IMPORTANT]
> **Flujo exacto (igual que Carito y Juls):**
> 1. **Paso 1:** Genera primero **`idle`** (Forma Base #1) adjuntando **la foto real de Ronald** en Gemini.
> 2. **Paso 2:** Pásame ese primer sheet de `idle` para recortarte **`ronald_base_referencia.png`** (1 solo frame limpio). Con ese frame adjunto generas las otras **17 hojas del Bloque 1**.
> 3. **Paso 3 (Transformación 80s):** Genera **`domain_idle`** adjuntando `ronald_base_referencia.png`; pásamelo para recortarte **`ronald_domain_base_referencia.png`** y con ese generas las otras **16 hojas del Bloque 2**.
> 4. **Regla estricta:** `4 columns x 2 rows` (8 celdas amplias en `16:9`), fondo plano `#FF00FF`, **NO grid lines, NO text, NO floor shadows**.

---

## 🟢 BLOQUE 1: Ronald Forma Base (`assets/characters/ronald/`) — 18 Hojas (`4×2`, 8 Frames)

### 1. `idle` (Postura base con flow de baile — **Generar primero adjuntando la foto real**)
```text
2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, arranged in a wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Character "Ronald": young Colombian man strictly matching the attached reference photo — lean agile dancer build, dark curly textured hair with curly bangs, sleek dark rectangular glasses, confident stylish smile. Outfit: an open distressed blue denim jacket with a white sherpa fleece collar worn over a fitted white sleeveless tank top, wide dark-blue knee-length denim jorts (baggy denim shorts), tall white athletic crew socks, and chunky white streetwear sneakers.
Animation: seamless 8-frame looping IDLE dance-fighter stance:
- All 8 frames keep the EXACT same rhythmic breakdance "toprock" fighting bounce facing right (knees grooving lightly, hands stylishly poised in a rhythmic dancer guard), with smooth head-nod and shoulder-groove bounce across Frames 1 to 8.
```

### 2. `walk` (Caminar con paso de baile / Moonwalk groove — 8 frames en ciclo)
```text
Keep the EXACT same character from the attached reference image (young Colombian dancer Ronald, dark curly hair, glasses, open blue denim jacket with white sherpa collar over white tank top, knee-length dark-blue denim jorts, white crew socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame forward WALK cycle with smooth street-dance groove facing right:
- Frames 1-4: Gliding forward smoothly with rhythmic hip-hop/breakdance step-touch footwork, arms swaying to the beat in guard.
- Frames 5-8: Alternating smooth foot slide forward, keeping torso balanced and stylishly locked onto the opponent, looping cleanly into Frame 1.
```

### 3. `crouch` (Agachado estilo breakdance — 8 frames, SIN patada)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket over white tank top, dark denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: CROUCHING defensive b-boy stance (NO kicking):
- Frames 1-2: Dropping knees low toward the floor in a stylish breakdance freeze-prep crouch.
- Frames 3-8: Holding a low stable rhythmic squat close to the floor, knees deeply bent, one hand lightly near the floor and the other guarding his chest, subtle beat bounce.
```

### 4. `jump` (Salto vertical con pose de baile en el aire — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: vertical dancer JUMP cycle:
- Frames 1-2: Deep knee bend anticipation crouching before takeoff.
- Frames 3-4: Launching upward into the air with stylish knees-tucked b-boy air pose.
- Frames 5-6: Peak of jump hovering mid-air with one arm raised to the beat.
- Frames 7-8: Descending and landing softly on both chunky white sneakers in rhythm.
```

### 5. `jump_fwd` (Salto mortal adelante estilo Breakdance Flip — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: athletic FORWARD BREAKDANCE FLIP toward the right:
- Frames 1-2: Crouching launch leaning dynamically forward-right.
- Frames 3-5: Mid-air stylish b-boy front tuck flip toward the right with cyan-magenta motion arc.
- Frames 6-8: Untucking and landing smoothly on his feet facing right in dancer guard.
```

### 6. `jump_back` (Salto evasivo hacia atrás — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD moonwalk-hop toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front foot leaning back.
- Frames 3-6: Airborne backward arc drifting left, knees tucked, hands in stylish guard facing right.
- Frames 7-8: Landing lightly in rhythmic stance facing right.
```

### 7. `l1` (Golpe ligero 1 — Golpe rítmico rápido — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: snappy LEFT RHYTHMIC JAB (L1) forward to the right:
- Frames 1-2: Pulling left fist back with a quick shoulder pop.
- Frames 3-5: Snapping left fist forward at chest/head height with a bright cyan-neon speed arc.
- Frames 6-8: Retracting smoothly back into dancer guard.
```

### 8. `l2` (Golpe ligero 2 — Giro con revés / Spin Backfist — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: stylish SPINNING BACKFIST / CROSS STRIKE (L2) forward to the right:
- Frames 1-2: Pivoting into a quick dance spin wind-up.
- Frames 3-5: Whipping his right arm forward to the right with a vibrant neon-cyan and magenta rhythm trail.
- Frames 6-8: Snapping cleanly back to fighting guard.
```

### 9. `l3` (Golpe combo 3 — Patada alta estilo Capoeira / Breakdance — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: high-energy B-BOY HIGH KICK (L3) to the right:
- Frames 1-2: Pivoting on left chunky sneaker, leaning slightly back in dance balance.
- Frames 3-5: Snapping right leg high and straight to the right with a bright neon-cyan and gold crescent trail.
- Frames 6-8: Planting foot smoothly back down into groove stance.
```

### 10. `heavy` (Golpe Fuerte — Handstand Flare Kick / Onda de Bajo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: signature HEAVY BREAKDANCE FLARE KICK smashing forward:
- Frames 1-2: Dropping one hand toward the floor to launch a breakdance flare.
- Frames 3-5: Sweeping both legs upward and forward toward the right in a powerful aerial flare kick unleashing a neon-cyan and magenta sonic bass burst!
- Frames 6-8: Flipping back onto his feet smoothly into fighting guard.
```

### 11. `sweep` (Barrida baja — Molino / Windmill Breakdance Sweep — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: classic BREAKDANCE 6-STEP / FOOTWORK LOW SWEEP:
- Frames 1-2: Dropping onto both hands near the floor.
- Frames 3-5: Whipping his extended leg in a wide circular sweep along the floor to the right with a bright neon-cyan motion trail.
- Frames 6-8: Hopping smoothly back up to standing dancer guard.
```

### 12. `air` (Patada aérea estilo Freeze Kick — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air B-BOY FLYING KICK angled down-right:
- Frames 1-2: Mid-air stylish tuck with one hand behind head.
- Frames 3-6: Extending a sharp flying kick diagonally downward-right with neon-magenta energy streaks.
- Frames 7-8: Folding legs back cleanly for landing.
```

### 13. `block` (Bloqueo con pose de brazo cruzado + ondas de ritmo — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body with generous headroom above his curly hair so his head is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: tight defensive BLOCK guard:
- Frames 1-2: Crossing both denim-sleeved forearms in front of his chest/chin.
- Frames 3-6: Bracing behind crossed arms with a glowing translucent cyan-and-magenta soundwave equalizer barrier shield, full head and curly hair clearly visible.
- Frames 7-8: Lowering guard back to dance stance.
```

### 14. `hitstun` (Recibir golpe — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Head and torso snapping backward to the left from an impact, jacket flaring back, glasses slightly tilted.
- Frames 5-8: Catching balance and snapping back into his rhythm guard.
```

### 15. `ko` (Derrota / Caída al suelo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall:
- Frames 1-3: Launched backward off his feet to the left in mid-air.
- Frames 4-6: Hitting the floor on his back and bouncing once.
- Frames 7-8: Lying flat on the floor unconscious with eyes closed.
```

### 16. `intro` (Entrada con paso de baile y ajuste de gafas — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: signature battle INTRO sequence:
- Frames 1-3: Sliding smoothly onto the floor in a cool moonwalk/shuffle step while adjusting his glasses with two fingers.
- Frames 4-6: Doing a sharp spin and pointing forward confidently as cyan musical notes sparkle around him.
- Frames 7-8: Dropping smoothly into his rhythmic fighting stance facing right.
```

### 17. `espresso` (Especial `sc` «Subir el Beat» — se pone audífonos / activa ritmo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: signature "TURN UP THE BEAT" speed & heal buff:
- Frames 1-2: Tapping the air / snapping his fingers as glowing cyan-magenta headphones or musical equalizer rings appear around his shoulders.
- Frames 3-5: Doing a hype shoulder groove as warm cyan, magenta, and gold neon music notes and energy surge upward around him.
- Frames 6-8: Smiling confidently with glowing cyan energy sparks around his sneakers, returning to guard.
```

### 18. `cast_sudo` (Especial `sa` / `sb` / `sd` — Lanzar Onda Disco / Invocar Pista — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Ronald, dark curly hair, glasses, blue sherpa-collar denim jacket, white tank top, denim jorts, white socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: firing neon rhythm waves / summoning dance-floor trap:
- Frames 1-3: Spinning smoothly and pulling both hands back at hip charging a glowing cyan-and-magenta disco soundwave orb.
- Frames 4-6: Thrusting both hands forward toward the right in a stylish dance pose, launching a bright neon soundwave burst.
- Frames 7-8: Recovering smoothly back into fighting guard.
```

---

## 🕺🪩 BLOQUE 2: Transformación de Dominio — «Bailarín Disco 80s» (`assets/characters/ronald_domain/`) — 17 Hojas

> [!TIP]
> **Paso 1 del Bloque 2:** Genera primero **`domain_idle`** subiendo `ronald_base_referencia.png`.
> **Paso 2 del Bloque 2:** Pásame esa hoja de `domain_idle` para recortarte **`ronald_domain_base_referencia.png`** y con esa generas las otras 16 hojas transformadas.

### 1. `domain_idle` (Postura Base Bailarín 80s — **Generar primero con `ronald_base_referencia.png`**)
```text
Transform the exact same young Colombian man "Ronald" from the attached reference image (keeping his exact face, dark curly hair, and confident smile) into a super stylish RETRO 1980s DISCO & FUNK DANCER TRANSFORMATION:
- Wearing glowing retro 80s neon mirror-visor sunglasses (cyan/magenta reflection) and a glamorous open white-and-gold sequined 80s disco blazer jacket with wide sharp lapels over a shimmering metallic-purple open-collar disco shirt and a golden chain.
- Wearing crisp white flared 80s disco bell-bottom trousers with glowing neon-gold side stripes and shiny white platform disco dance shoes.
- Wearing ONE sparkling silver-sequined Michael-Jackson-style dance glove on his right hand, with glowing neon-cyan, hot-pink, and golden musical notes and mini disco-ball sparkles orbiting around him.
2D cel-shaded anime fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous horizontal margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: all 8 frames keep the EXACT same iconic 80s disco fighting stance facing right (one hand pointing/poised like Saturday Night Fever / MJ groove, knees bouncing to the funk beat), with glowing disco sparkles and musical notes pulsing in a seamless 8-frame loop.
```

### 2. `domain_walk` (Moonwalk / Deslizamiento 80s — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (dark curly hair, neon mirror sunglasses, white-and-gold sequined 80s disco jacket, shimmering purple shirt, white flared bell-bottom pants with gold stripes, white disco shoes, sparkling silver right glove). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body head-to-toe, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame slick 80s funk glide / moonwalk-step forward facing right, leaving golden-pink disco floor sparkles under his white disco shoes.
```

### 3. `domain_crouch` (Agachado Disco 80s — 8 frames, SIN patada)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low CROUCHING 80s funk freeze stance (NO kicking):
- Frames 1-2: Dropping knees deep toward the floor smoothly.
- Frames 3-8: Holding a low stylish funk squat close to the floor, sparkling silver glove poised in guard, neon disco sparkles pulsing.
```

### 4. `domain_jump` (Salto vertical Disco Star — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: explosive vertical 80s DISCO STAR JUMP:
- Frames 1-2: Deep crouch launch with golden-pink star sparks under shoes.
- Frames 3-6: Soaring upward into a mid-air iconic disco freeze pose pointing one finger skyward with neon rainbow-gold trails.
- Frames 7-8: Descending and landing smoothly in funk stance.
```

### 5. `domain_jump_fwd` (Salto adelante con giro 80s — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: athletic FORWARD DISCO SOMERSAULT toward the right leaving a neon-cyan, pink, and gold ribbon trail, landing cleanly facing right.
```

### 6. `domain_jump_back` (Salto evasivo atrás 80s — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: rapid BACKWARD moonwalk-hop to the left while ALWAYS facing right, sparkling silver glove in guard.
```

### 7. `domain_l1` (Golpe veloz de guante brillante L1 — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: blazing fast SPARKLING GLOVE JAB (L1) forward to the right with a neon-gold and cyan starlight streak, snapping back cleanly to dance guard.
```

### 8. `domain_l2` (Giro 360° con golpe cruzado L2 — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: stylish 360-degree DISCO SPIN BACKFIST (L2) forward to the right leaving a bright neon-pink and gold energy arc.
```

### 9. `domain_l3` (Patada alta Funk con destello L3 — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: high-speed 80s DISCO HIGH KICK (L3) to the right with a blazing neon-cyan, pink, and gold starlight crescent trail.
```

### 10. `domain_heavy` (Golpe Fuerte — Smash de Bola Disco Gigante 80s — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: signature heavy GIANT DISCO BALL SMASH forward:
- Frames 1-2: Spinning dramatically and pulling his sparkling silver-gloved fist back as dazzling 80s neon laser beams condense around his hand.
- Frames 3-5: Lunging forward and slamming his fist to the right as a MASSIVE oversized glowing mirror-disco-ball energy sphere with laser beams materializes over his punch!
- Frames 6-8: Follow-through pose as neon star sparks scatter, returning cleanly to 80s dance guard.
```

### 11. `domain_sweep` (Barrida Funk con chispas neón — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low crouching 80s DISCO SPIN SWEEP along the floor to the right leaving a neon-pink and gold laser trail on the ground.
```

### 12. `domain_air` (Patada aérea en pose disco — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air FLYING DISCO KICK angled down-right with dazzling neon-cyan and gold laser streaks.
```

### 13. `domain_block` (Escudo de Espejos Disco — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body with generous headroom above his curly hair so his head is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: tight defensive DISCO BLOCK guard crossing both arms in front of chest projecting a glowing translucent neon-pink and gold hexagonal mirror-ball energy barrier shield.
```

### 14. `domain_hitstun` (Recibir golpe transformado — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: anime HITSTUN recoil snapping back to the left from impact and recovering cleanly into 80s dance stance.
```

### 15. `domain_ko` (K.O. transformado — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall launched backward to the left, bouncing once, and lying flat unconscious on the floor.
```

### 16. `domain_espresso` (Sobrecarga «Fiebre del 80s» `sc` — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: iconic 80s DISCO FEVER power-up pose:
- Frames 1-2: Spinning once and pointing right arm diagonally skyward (Saturday Night Fever pose).
- Frames 3-5: Erupting in a blinding pillar of neon-cyan, hot-pink, and golden disco laser energy and spinning musical notes.
- Frames 6-8: Dropping smoothly into fierce 80s guard with sparkling glove glowing.
```

### 17. `domain_cast_sudo` (Lanzamiento «Bola Disco / Rayo Funk» `sa`/`sb` — 8 frames)
```text
Keep the EXACT same transformed RETRO 1980s DISCO DANCER Ronald from the attached reference image (white-gold sequined disco jacket, purple shirt, white flared pants, silver glove, neon mirror glasses). 2D cel-shaded anime fighting game sprite sheet, facing RIGHT, full body, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: launching a dazzling neon disco laser ball forward to the right:
- Frames 1-3: Pulling sparkling silver-gloved hands back charging a bright mirror-disco energy orb.
- Frames 4-6: Thrusting both hands forward to the right unleashing a blazing neon-pink, cyan, and gold laser disco wave.
- Frames 7-8: Returning smoothly to 80s guard.
```

---

## 🪩🎶 BLOQUE 3: Objetos, Proyectiles y Aura de 8 Frames (`4×2`, `16:9`, `#FF00FF`)

### 1. `ronald_sound_proj` (`sa` Base — Onda Musical Neón)
```text
2D anime fighting game projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background. A glowing neon-cyan and hot-pink musical equalizer crescent wave infused with floating eighth-notes traveling toward the RIGHT:
- Frames 1-2: Condensing from bright neon-cyan rhythm sparks into a sharp glowing soundwave crescent.
- Frames 3-6: Flying fast toward the right pulsing to the beat and trailing glowing pink and gold music notes.
- Frames 7-8: Bursting outward into colorful neon star sparks on impact.
```

### 2. `ronald_disco_proj` (`sb` / Dominio — Bola Disco Láser Giratoria)
```text
2D anime fighting game super projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background. A blazing spinning 1980s mirror disco ball shooting neon-cyan, magenta, and golden laser beams as it rockets toward the RIGHT:
- Frames 1-2: Igniting in golden-pink starlight and forming a glowing mirror disco sphere.
- Frames 3-6: Spinning rapidly right while radiating crisp neon laser rays and disco sparkles.
- Frames 7-8: Detonating in a colossal 80s neon starlight shockwave burst on impact.
```

### 3. `ronald_dance_trap` (`sd` — Trampa Baldosa Luminosa de Pista de Baile)
```text
2D anime fighting game ground trap VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a flat solid #FF00FF magenta background. A flat-perspective glowing 1980s neon-colored illuminated dance-floor tile pad on the ground:
- Frames 1-2: Glowing neon-cyan, pink, and gold checkerboard dance tile lighting up on the floor.
- Frames 3-6: Pulsing rhythmically with floating musical notes and equalizer bars hovering above the tile.
- Frames 7-8: Erupting upward in a dazzling pillar of neon disco laser beams and starlight sparks on detonation.
```

### 4. `ronald_aura` (Aura Animada 8 Frames — Ritmo & Disco 80s)
```text
2D anime fighting game character aura VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character inside — completely hollow center so a fighter sprite can be placed inside it) on a flat solid #FF00FF magenta background with hard crisp cel-shaded comic outlines and ZERO magenta gradient bleed.
Animation: seamless 8-frame looping 80s DISCO & DANCE RHYTHM AURA:
- Frames 1-8: A vibrant vertical anime aura featuring a glowing neon-cyan and gold vinyl-record / dance-floor ring at the base, crisp cel-shaded flames of electric cyan, hot-magenta, and golden starlight rising along both sides around an empty center, and floating neon musical notes and 4-point disco sparkles drifting upward in a smooth 8-frame loop.
```

---

## 🏮 BLOQUE 4: Escenarios Multicapa por Separado (`16:9` — 4 Capas Independientes c/u)

### 🎧 Escenario 1 (Normal): «Estudio & Tarima Urbana de Baile» (`assets/stages/ronald_studio/`)

#### 1. `bg_sky.png` (Fondo estudio de baile urbano con espejos y luces — SIN `#FF00FF`)
```text
2D anime cel-shaded fighting game stage background, wide 16:9 landscape, bold dark comic outlines. Interior of a cool modern urban street-dance studio at night seen straight-on: wide brick and concrete back wall with giant studio mirrors reflecting warm neon cyan and purple LED strip lights, acoustic foam panels, and glowing rooftop city windows high in the background. NO characters, NO foreground speakers blocking the center, NO floor in the foreground, NO text.
```

#### 2. `bg_far.png` (Torres de parlantes y luces en los costados — SOBRE `#FF00FF`)
```text
2D fighting game parallax prop layer, wide 16:9 landscape, isolated objects ONLY on a 100% empty flat solid #FF00FF magenta background (NO sky, NO floor, NO walls, NO horizon): on the far left edge, a tall stack of glowing neon-cyan studio subwoofer speakers and a clothing rack; on the far right edge, a DJ booth corner with turntables and colorful stage spotlights. The entire middle 65% of the image is completely empty #FF00FF magenta. Bold cel-shaded comic outlines.
```

#### 3. `bg_mid.png` (Boombox retro y mochilas urbanas en los extremos — SOBRE `#FF00FF`)
```text
2D fighting game midground side-prop layer, wide 16:9 landscape, isolated props ONLY on a 100% empty flat solid #FF00FF magenta background (NO sky, NO floor, NO walls, NO horizon): on the far left side, a large classic silver boombox stereo blasting subtle cyan sound rings and a water bottle; on the far right side, a wooden studio bench with a varsity jacket, cap, and glowing neon sign icon. The entire center 65% of the image is completely empty #FF00FF magenta. Bold cel-shaded comic outlines.
```

#### 4. `floor.png` (Piso de duela de madera de estudio de baile — SOBRE `#FF00FF`)
```text
2D fighting game floor strip ONLY, wide 16:9 landscape: upper 72% of the image is 100% empty flat solid #FF00FF magenta, bottom 28% is a clean perspective-angled polished light-oak dance studio wooden floor with crisp comic perspective planks and subtle neon cyan-magenta light reflections. NO walls, NO speakers above the floor line, NO sky, NO characters.
```

---

### 🪩 Escenario 2 (Dominio): «FIEBRE DISCO 80s — Pista Neón Infinita» (`assets/stages/ronald_domain/`)

#### 1. `bg_sky.png` (Cielo Synthwave / Discoteca Retro 80s con Bola Disco Gigante — SIN `#FF00FF`)
```text
2D epic anime fighting game domain background, wide 16:9 landscape, 1980s retro synthwave disco style, bold cel-shaded comic outlines. Dramatic cosmic 80s neon night sky in deep purple, hot magenta, and electric cyan: a colossal glittering mirror disco ball hanging high in the upper center radiating crisp golden, cyan, and pink laser beams and retro synthwave grid horizons in the far distance. NO floor, NO buildings blocking the center, NO characters, NO text.
```

#### 2. `bg_far.png` (Ecualizadores gigantes flotantes y bolas disco laterales — SOBRE `#FF00FF`)
```text
2D anime fighting game parallax layer, wide 16:9 landscape, isolated floating elements ONLY on a 100% empty flat solid #FF00FF magenta background (NO sky, NO floor, NO horizon): floating in the upper-left and upper-right areas are glowing 80s neon music equalizer columns, giant floating vinyl records, and smaller glittering disco balls, leaving the center 65% and bottom completely empty #FF00FF magenta. Bold cel-shaded comic outlines.
```

#### 3. `bg_mid.png` (Columnas neón retro y rayos láser en los costados — SOBRE `#FF00FF`)
```text
2D anime fighting game midground prop layer, wide 16:9 landscape, isolated pillars ONLY on a 100% empty flat solid #FF00FF magenta background (NO sky, NO floor, NO horizon): retro 80s glowing neon-pink and cyan chrome speaker pillars and laser projectors placed ONLY on the far left and far right sides, leaving the center 65% completely empty #FF00FF magenta. Bold cel-shaded comic outlines.
```

#### 4. `floor.png` (Pista de Baile Iluminada Retro 80s — SOBRE `#FF00FF`)
```text
2D anime fighting game floor strip ONLY, wide 16:9 landscape: upper 72% of the image is 100% empty flat solid #FF00FF magenta, bottom 28% is an iconic 1980s glowing illuminated checkerboard dance floor in front perspective with radiant neon-cyan, hot-pink, yellow, and purple square tiles. NO sky, NO pillars above the horizon, NO characters.
```

---

## 🎬 BLOQUE 5: 3 Videos Cinemáticos (`16:9` — Google Flow / Veo)

### 1. Video de Intro de Combate (`assets/intros/ronald/intro.ogv` — 4 a 6 segundos, `16:9`)
```text
2D anime cel-shaded fighting game cinematic intro video, wide 16:9 landscape, bold dark comic outlines, vibrant lighting. Keep the EXACT same character design from the reference image: young Colombian dancer "Ronald" with dark curly hair, glasses, open distressed blue denim jacket with white sherpa collar over a white tank top, knee-length dark-blue denim jorts, tall white socks, and chunky white sneakers.
Cinematic sequence:
- Seconds 0-2: Inside a neon-lit urban dance studio, Ronald glides smoothly forward in a slick moonwalk step, spins sharply on one sneaker, and adjusts his glasses with a cool grin.
- Seconds 2-4: He snaps his fingers as neon-cyan musical notes and equalizer rings pulse around his feet to the beat.
- Seconds 4-6: Dynamic anime camera zoom-in as Ronald drops smoothly into his rhythmic breakdance fighting stance. No text, smooth 24fps anime motion.
```

### 2. Video de Expansión de Dominio + Transformación 80s (`assets/domains/ronald/domain.ogv` — 6 a 8 segundos, `16:9`)
```text
2D epic anime fighting game Domain Expansion & Transformation cinematic video, wide 16:9 landscape, bold cel-shaded comic outlines, dazzling 1980s disco neon VFX. Keep the EXACT same character "Ronald" from the reference image (dark curly hair, glasses, denim jacket, white tank, denim jorts, white sneakers).
Cinematic sequence ("Fiebre Disco 80s"):
- Seconds 0-2: Extreme close-up on Ronald's face; he snaps his fingers and his regular glasses flash into glowing retro 80s neon mirror-visor sunglasses as disco spotlights lock onto him.
- Seconds 2-4: A colossal pillar of neon-cyan, hot-pink, and gold disco starlight erupts around him; his outfit transforms instantly into a dazzling white-and-gold sequined 80s disco blazer, shimmering purple shirt, flared white disco pants with gold stripes, and a sparkling silver dance glove!
- Seconds 4-8: The camera pulls back wide as the arena turns into a dazzling 1980s neon checkerboard dance floor under a colossal glittering mirror disco ball; Retro 80s Ronald hits the iconic Saturday Night Fever skyward finger-point pose as laser beams explode across the screen. No text.
```

### 3. Video de Fatality — «Último Baile Mortal» (`assets/fatalities/ronald/fatality.ogv` — 8 a 10 segundos, `16:9`)
```text
2D anime cel-shaded fighting game FATALITY cinematic finisher video, wide 16:9 landscape, bold dark comic outlines, dramatic 1980s disco spotlight lighting. Character: Retro 80s Disco Dancer "Ronald" (dark curly hair, neon mirror sunglasses, white-and-gold sequined disco blazer, shimmering purple shirt, white flared pants, sparkling silver glove).
Cinematic sequence ("Último Baile Mortal"):
- Seconds 0-3: The arena goes pitch-black with a glowing 80s neon dance-floor spotlight trapping the dizzy opponent silhouette; Retro 80s Ronald moonwalks smoothly into the spotlight and points his sparkling silver-gloved finger.
- Seconds 3-6: Giant glittering disco balls drop around the opponent firing rapid crisscrossing neon-cyan, pink, and gold laser beams to a fast funk beat, launching the opponent upward into the giant center disco ball.
- Seconds 6-10: Ronald leaps and finishes with a colossal 80s spin-kick that shatters the giant mirror disco ball in a blinding rainbow-gold starlight explosion; final close-up of Ronald striking a smooth moonwalk freeze pose and tipping his neon sunglasses with a cool smile. No text.
```
