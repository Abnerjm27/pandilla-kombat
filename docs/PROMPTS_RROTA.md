# ❄️🧊 Prompts Ultra Específicos — RROTA («Cero Absoluto»)

> [!IMPORTANT]
> **Flujo exacto para que quede 100% consistente con su foto real y el estilo del juego:**
> 1. **Foto base guardada:** [`referencias_personajes/rrota.jpg`](../referencias_personajes/rrota.jpg)
> 2. **Paso 1 (Forma Base):** Genera primero **`idle`** adjuntando [`referencias_personajes/rrota.jpg`](../referencias_personajes/rrota.jpg) en Gemini / Nano Banana.
> 3. **Paso 2 (Resto de Forma Base):** Pásame esa primera hoja de `idle` para recortarte **`rrota_base_referencia.png`** (1 solo frame limpio). Con ese frame adjunto generas las otras **17 hojas del Bloque 1**.
> 4. **Paso 3 (Transformación Dominio):** Genera **`domain_idle`** adjuntando `rrota_base_referencia.png`; pásamelo para recortarte **`rrota_domain_base_referencia.png`** y con ese generas las otras **17 hojas del Bloque 2**.
> 5. **Regla estricta:** `16:9`, cuadrícula **`4 columns x 2 rows`** (`8 celdas` amplias con margen entre poses, **NO grid lines, NO text, NO floor shadows**), fondo sólido plano **`#FF00FF`** magenta puro. Sin logos ni marcas reales en ropa o carné (limpio para Steam).
> 6. **Importante en Forma Transformada:** En todas las hojas de **Cero Absoluto**, dejamos **margen extra arriba de su cabello y hombreras cristalinas** (`generous headroom above his hair and ice shoulder spikes`) para que NUNCA se recorten en `jump`, `heavy` ni `block`.
> 7. **Nota del juego:** Rrota (`c16`) entra completo en **Versus (1v1/2v2/Co-op)**, **Torre Arcade** y **Torneo** (`exclude_from_story = true`, dejando intacto el Modo Historia de 12 capítulos). No se genera carpeta `intro/` (el juego ya no usa sprite sheets de intro).

---

## ❄️🧊 BLOQUE 1: Rrota Forma Base (`assets/characters/rrota/`) — 18 Hojas (`4×2`, 8 Frames)

### 1. `idle` (Guardia tranquila «Sangre Fría» — **Generar PRIMERO adjuntando `referencias_personajes/rrota.jpg`**)
```text
2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, body in a front-three-quarter combat stance facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Character "Rrota": young Colombian man strictly matching the attached reference photo — calm cool expression, short messy wavy black hair, bold solid thick dark-black rectangular glasses with opaque pale-cyan/white diagonal lens glint (STRICTLY turn his head slightly toward the camera in a clean 3/4 angle so BOTH lenses and the outer black frame sit 100% INSIDE the outline of his face/cheek and NEVER protrude out into the magenta background). Outfit: oversized plain white crew-neck t-shirt with STRICTLY NO logos or printed text, simple yellow neck lanyard holding a blank plain white ID badge, dark charcoal-black straight pants, and dark forest-green sneakers with clean white soles.
Animation: lively seamless 8-frame looping IDLE fighting bounce facing right with noticeable head and body motion (NOT static):
- Keep feet planted steadily in a wide balanced stance while his knees, torso, shoulders, and head bob rhythmically up and down across Frames 1 to 8:
  - Frames 1-2: Upright alert fighting guard, chin level, fists raised near chest/jaw.
  - Frames 3-4: Knees bend and torso/shoulders dip smoothly downward in a rhythmic fighter bounce, head bobbing slightly down/forward while keeping both eyes and full glasses clear, yellow lanyard swinging lightly, subtle cold cyan-white vapor puffing off his front hand.
  - Frames 5-6: Springing back upward smoothly, chest lifting, head tilting subtly up-forward with cool calm focus, fists shifting in cadence.
  - Frames 7-8: Settling smoothly back into Frame 1 guard pose to complete the energetic breathing loop.
```

### 2. `walk` (Caminata serena hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, calm deadpan young man, short messy wavy black hair, dark rectangular glasses, oversized plain white t-shirt with NO logos, yellow lanyard with blank white ID card, dark charcoal pants, dark forest-green sneakers with white soles). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so hair and limbs are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Animation: seamless 8-frame cool composed FORWARD WALK facing right:
- Frames 1-4: Stepping steadily forward onto forest-green right sneaker while keeping fighting fists poised and cold breath mist drifting off knuckles, yellow lanyard swinging softly.
- Frames 5-8: Alternating clean stride onto left sneaker and cycling seamlessly back into Frame 1 with consistent head height.
```

### 3. `crouch` (Agachado en guardia — 8 frames, SIN patada)
```text
Keep the EXACT same character from the attached reference image (Rrota, short messy black hair, dark rectangular glasses, plain white oversized t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers with white soles). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: controlled CROUCHING defensive guard stance (NO kicking, NO punching):
- Frames 1-2: Bending both knees smoothly downward from standing fighting guard.
- Frames 3-8: Holding a low balanced crouch close to the floor with knees bent, fists guarding chin with subtle icy vapor wisps, calm alert gaze facing right.
```

### 4. `jump` (Salto vertical — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (Rrota, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers with white soles). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom above his hair and shoes so NOTHING is clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: clean vertical athletic JUMP cycle facing right:
- Frames 1-2: Quick knee bend anticipation before spring takeoff.
- Frames 3-4: Springing upward cleanly with composed gaze, white t-shirt and yellow lanyard billowing upward.
- Frames 5-6: Peak mid-air hover with knees neatly tucked and hands in frost-mist guard.
- Frames 7-8: Descending and landing softly on both green-and-white sneakers back in fighting guard.
```

### 5. `jump_fwd` (Salto hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: sleek FORWARD VAULT / tucked aerial leap toward the right:
- Frames 1-2: Forward-leaning launch off the ground.
- Frames 3-5: Mid-air forward tucked dash spin toward the right leaving a crisp glacial-cyan and frost-white motion arc.
- Frames 6-8: Untucking smoothly and landing cleanly facing right in guard.
```

### 6. `jump_back` (Salto evasivo hacia atrás — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive hop toward the left while ALWAYS facing right:
- Frames 1-2: Leaning back pushing off front sneaker.
- Frames 3-6: Airborne backward hop drifting left, knees lightly tucked, fists guarding facing right with faint icy wind wisps.
- Frames 7-8: Landing smoothly on both forest-green sneakers back into guard facing right.
```

### 7. `l1` (Golpe ligero 1 — Jab frío rápido — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, calm deadpan focus, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: crisp lightning-fast LEFT JAB (L1) forward to the right:
- Frames 1-2: Coiling left fist near chin.
- Frames 3-5: Snapping a sharp left jab straight right with a crisp pale-cyan frost impact trail, right fist guarding jaw.
- Frames 6-8: Retracting smoothly back into fighting guard.
```

### 8. `l2` (Golpe ligero 2 — Palma / revés cortante de escarcha — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, calm focus, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: precise stepping RIGHT BACKFIST / ICE PALM STRIKE (L2) forward to the right:
- Frames 1-2: Pivoting shoulders slightly back charging right hand.
- Frames 3-5: Driving right palm/backfist straight forward with torso twist and sharp cyan-white ice slash arc.
- Frames 6-8: Recovering cleanly back into fighting stance.
```

### 9. `l3` (Combo 3 — Patada alta congelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, calm focus, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: crisp HIGH ROUNDHOUSE KICK (L3) to the right:
- Frames 1-2: Planting left foot and chambering right knee high.
- Frames 3-5: Whipping right forest-green sneaker cleanly in a high kick toward the right leaving a sharp glacial-cyan and frost-white crescent arc.
- Frames 6-8: Planting foot smoothly back down into fighting guard.
```

### 10. `heavy` (Golpe fuerte — Rompeguardia / Gancho de escarcha — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, cool determined focus behind dark rectangular glasses, short messy black hair, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: powerful HEAVY LAUNCHING FROST UPPERCUT toward the right:
- Frames 1-2: Dropping hips slightly and coiling right fist low as jagged cyan ice forms briefly around his knuckles.
- Frames 3-5: Stepping forward-right and blasting an explosive upward-forward ice-encrusted uppercut with a sharp sky-blue and frost-white kinetic arc.
- Frames 6-8: Follow-through landing cleanly back into fighting guard.
```

### 11. `sweep` (Barrida baja deslizante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low swift SLIDING FROST SWEEP KICK along the floor to the right:
- Frames 1-2: Dropping low bracing on left hand and bent leg.
- Frames 3-5: Extending right forest-green sneaker swiftly along floor height in a clean low sweep kick kicking up a sharp cyan ice-crystal streak.
- Frames 6-8: Springing swiftly back upright into standing guard.
```

### 12. `air` (Patada aérea en picada — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: focused mid-air GLACIAL FLYING DROP KICK angled down-right:
- Frames 1-2: Mid-air tucked knee wind-up.
- Frames 3-6: Extending flying kick diagonally downward-right with a sharp icy cyan and white wind streak off his sneaker.
- Frames 7-8: Folding leg cleanly for landing.
```

### 13. `block` (Bloqueo firme — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (Rrota, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom so his hair and head are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: sturdy defensive ICE-GUARD BLOCK stance facing right:
- Frames 1-2: Raising both forearms cleanly crossed across chest/chin.
- Frames 3-6: Bracing solidly behind forearms with a subtle translucent cyan-white frost barrier shimmer in front of his arms, full head and glasses clearly visible.
- Frames 7-8: Lowering arms cleanly back into fighting stance.
```

### 14. `hitstun` (Recibir golpe — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Head and torso snapping backward to the left from impact, yellow lanyard swinging and glasses tilting slightly while staying on his face, wincing expression.
- Frames 5-8: Catching balance and snapping cleanly right back into calm fighting guard.
```

### 15. `ko` (Derrota / Caída al suelo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall backward:
- Frames 1-3: Knocked off his feet backward toward the left, tilting horizontally in mid-air.
- Frames 4-6: Hitting the floor on his back with a small impact bounce.
- Frames 7-8: Lying completely horizontal flat on the invisible floor line defeated with eyes closed.
```

### 16. `espresso` (Especial `sc` «Sangre Fría» + Activación Dominio — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, calm cool expression, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. NO text.
Animation: cool composed "SANGRE FRÍA" ice power-up activation:
- Frames 1-2: Raising two fingers smoothly to adjust the bridge of his dark rectangular glasses while exhaling a crisp breath of cold winter mist.
- Frames 3-5: Clenching both fists calmly at waist height as crisp glacial-cyan frost crystals and cold mist sparks swirl lightly near his wrists and shoes (NO giant aura hiding his body).
- Frames 6-8: Snapping steadily back into his fighting guard facing right.
```

### 17. `cast_sudo` (Especial `sa`/`sb`/`sd` «Lanza de Escarcha» / «Ventisca Cero» / «Sello Glaciar» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Rrota, calm focused expression, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO text/letters drawn.
Animation: crisp FREEZING ICE WAVE / PROJECTILE LAUNCH toward the right (keep frost effects compact near hand so character never shrinks):
- Frames 1-3: Drawing right hand back near shoulder as sharp sky-blue and frost-white ice crystal sparks condense tightly over his palm.
- Frames 4-6: Thrusting open palm/two-handed frost blast decisively forward toward the RIGHT with a sharp cyan-blue freezing burst cone.
- Frames 7-8: Recovering effortlessly back into his calm fighting guard.
```

### 18. `throw` (Lanzar objeto del escenario — 8 frames, **SIN objeto en manos**)
```text
Keep the EXACT same character from the attached reference image (Rrota, short messy black hair, dark rectangular glasses, plain white t-shirt, yellow lanyard with blank white badge, dark charcoal pants, forest-green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame rapid STAGE OBJECT PICKUP & OVERHAND THROW toward the RIGHT:
- Frames 1-2: Quick agile squat reaching both empty open hands down-right to grab an invisible heavy object and hoist it up cleanly.
- Frames 3-4: Coiling torso back with right hand cocked behind shoulder.
- Frames 5-6: Sharp forward overhand throw toward the RIGHT with empty open release hand and crisp icy cyan motion arc.
- Frames 7-8: Snapping cleanly back into fighting guard facing right.
```

---

## 🥶💎 BLOQUE 2: Transformación «Cero Absoluto» (`assets/characters/rrota_domain/`) — 18 Hojas (`4×2`, 8 Frames)

> [!TIP]
> **Paso 1:** Genera primero **`domain_idle`** adjuntando el frame de Rrota transformado (`idle_00.png` / `rrota_domain_base_referencia.png`) + la imagen de referencia de los cuernos de Oni (los cuernos quedan **pequeños/compactos**).
> **Paso 2:** Pásame esa nueva hoja para recortarte **`rrota_domain_base_referencia.png`**, y con esa sola imagen generas las otras **17 hojas transformadas**.

### 1. `domain_idle` (Guardia Cero Absoluto con Cuernos Oni — **Generar PRIMERO**)
```text
Transform the exact same calm young man "Rrota" from the attached reference image (keeping his exact facial structure, 3/4 head angle slightly toward the camera so BOTH lenses and the bold solid thick black rectangular frames of his glasses sit 100% INSIDE the outline of his face/cheek and NEVER protrude into the magenta background, plus short messy wavy black hair accented with subtle frosted ice-cyan tips) into an awakened "ABSOLUTE ZERO" glacial fighting transformation, AND ADD two small, compact, sleek, slightly inward-curving ridged Oni horns rising modestly above his forehead/hairline (about half forehead-to-hair height, NOT oversized or overly tall — styled in dark glacial slate-blue and frozen obsidian with crisp cel-shaded cyan frost highlights along the ridges):
- Bold thick dark rectangular glasses with bright glowing glacial-cyan #38BDF8 eyes and crisp opaque ice-blue lens sheen shining inside the frames, calm piercing expression.
- Jagged translucent crystalline ice-blue armor pauldrons over both shoulders and sleek frosted ice-crystal gauntlets wrapping his forearms and knuckles (keep shoulder ice spikes compact so headroom stays clean).
- Torn frost-rimmed white-and-ice-blue oversized t-shirt (NO logos) frozen slightly stiff along the hem, frozen frosted-yellow neck lanyard, dark charcoal pants encrusted with light frost near the ankles, and dark forest-green sneakers with crisp ice crystals rimming the soles.
2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, front-three-quarter fighting stance facing RIGHT, full body head-to-toe inside each cell with EXTRA generous headroom above his hair, small Oni horns, and ice shoulder spikes so NOTHING is ever clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: steady seamless 8-frame looping IDLE breathing stance facing right — KEEP KNEES, HIPS, AND FEET LOCKED STEADY (STRICTLY NO squatting, NO crouching, NO big vertical drops; head height stays nearly level with at most a subtle 2-3% breathing lift): subtle chest inhale/exhale, slight guard shift in his crystal gauntlets, faint cold cyan-white vapor wisps drifting off his forearms and horn tips across Frames 1 to 8.
```

### 2. `domain_walk`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (short messy black hair with cyan frost tips, two small compact inward-curving dark-glacial Oni horns, dark rectangular glasses with glowing glacial-cyan eyes, jagged ice crystal shoulder pauldrons and forearm gauntlets, frost-rimmed torn white-and-ice-blue t-shirt, frozen yellow lanyard, frosted dark pants, green sneakers rimmed with ice). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his hair, Oni horns, and pauldrons, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame menacing icy FORWARD WALK facing right, frost vapor trailing smoothly behind his crystalline gauntlets and sneakers across Frames 1 to 8.
```

### 3. `domain_crouch`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind dark glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed white-ice shirt, frozen lanyard, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low CROUCHING icy defensive stance (NO kicking, NO punching):
- Frames 1-2: Dropping smoothly into a tight glacial combat crouch.
- Frames 3-8: Holding a low balanced crouch close to the floor with crystal gauntlets guarding chin, cold vapor swirling low facing right.
```

### 4. `domain_jump`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA generous headroom above his hair, Oni horns, and ice pauldrons so NOTHING is clipped at peak jump, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: vertical powerful glacial JUMP cycle facing right:
- Frames 1-2: Crouch anticipation with icy blue sparkles at boots.
- Frames 3-4: Springing upward cleanly with cold frost wind rising.
- Frames 5-6: Peak mid-air hover knees tucked cleanly, hair, Oni horns, and ice pauldrons fully clear below top edge.
- Frames 7-8: Landing solidly on both ice-rimmed sneakers back into guard.
```

### 5. `domain_jump_fwd`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: rapid FORWARD GLACIAL VAULT FLIP toward the right:
- Frames 1-2: Forward launch off sneakers.
- Frames 3-5: Mid-air forward tucked spin toward the right leaving a bright electric-cyan and frost-crystal wind trail.
- Frames 6-8: Untucking smoothly and landing cleanly facing right in guard.
```

### 6. `domain_jump_back`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive leap toward the left while ALWAYS facing right:
- Frames 1-2: Pushing off front sneaker leaning backward.
- Frames 3-6: Airborne backward arc drifting left, cold frost mist trailing, crystal gauntlets guarding right.
- Frames 7-8: Landing smoothly in fighting guard facing right.
```

### 7. `domain_l1`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: razor-fast CRYSTAL-GAUNTLET LEFT JAB (L1) forward to the right:
- Frames 1-2: Chambering left ice-armored fist.
- Frames 3-5: Snapping left crystal punch straight forward with a sharp glacial-cyan shock cone and flying ice shards.
- Frames 6-8: Retracting smoothly back into guard.
```

### 8. `domain_l2`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: fierce stepping RIGHT ICE-BLADE CROSS / SLASH (L2) forward to the right:
- Frames 1-2: Winding torso and right forearm blade back.
- Frames 3-5: Driving right crystal forearm forward with bright electric-cyan and white frost crescent arc.
- Frames 6-8: Recovering cleanly back into guard.
```

### 9. `domain_l3`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: shattering HIGH GLACIAL ROUNDHOUSE KICK (L3) to the right:
- Frames 1-2: Planting left foot, chambering right knee high.
- Frames 3-5: Whipping ice-rimmed sneaker cleanly horizontally across toward the right with a brilliant jagged cyan crystal crescent slash.
- Frames 6-8: Planting cleanly back into fighting guard.
```

### 10. `domain_heavy`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: colossal HEAVY LAUNCHING "GLACIER BREAKER" UPPERCUT toward the right:
- Frames 1-2: Coiling low as dense jagged crystal ice builds into an enlarged frost fist around his right gauntlet.
- Frames 3-5: Stepping forward and smashing a devastating upward-forward glacial uppercut with a huge electric-cyan & white ice-shard eruption arc, head, hair, and Oni horns clear at top.
- Frames 6-8: Landing firmly back into fighting guard.
```

### 11. `domain_sweep`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: fast low ABSOLUTE-ZERO SLIDE SWEEP KICK along the floor to the right:
- Frames 1-2: Dropping low bracing on left ice gauntlet.
- Frames 3-5: Sweeping right sneaker swiftly along floor height carving a sharp jagged trail of cyan crystal ice spikes.
- Frames 6-8: Springing cleanly back up into standing guard.
```

### 12. `domain_air`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: mid-air GLACIAL LANCE DIVE KICK angled down-right:
- Frames 1-2: Mid-air tucked knee wind-up.
- Frames 3-6: Extending flying kick diagonally downward-right with glowing cyan ice shards and frost ribbon trail.
- Frames 7-8: Folding leg cleanly for landing.
```

### 13. `domain_block`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom so hair, Oni horns, and ice armor are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: impenetrable defensive ICE CRYSTAL WALL BLOCK stance facing right:
- Frames 1-2: Crossing crystal-armored forearms firmly across chest/chin.
- Frames 3-6: Bracing behind a shimmering jagged translucent blue-cyan ice shield glint, glowing eyes, glasses, and small Oni horns clearly visible.
- Frames 7-8: Returning smoothly to fighting guard.
```

### 14. `domain_hitstun`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glasses staying on face, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Upper body snapping backward to the left from impact, tiny ice splinters cracking off shoulder armor while glasses stay cleanly on his face.
- Frames 5-8: Steadying stance and snapping back into icy guard.
```

### 15. `domain_ko`
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, dark glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with generous headroom, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall backward:
- Frames 1-3: Launched backward off his sneakers to the left.
- Frames 4-6: Hitting the floor on his back with tiny ice crystals scattering off his gauntlets and a small bounce.
- Frames 7-8: Lying completely flat defeated on the floor line with eyes closed.
```

### 16. `domain_espresso` (Especial `sc` «Sangre Fría: Cero Absoluto» — 8 frames)
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. NO text.
Animation: awakened "ABSOLUTE ZERO OVERDRIVE" power-up:
- Frames 1-2: Adjusting his dark glasses calmly with two frost-armored fingers as his eyes flare bright electric cyan.
- Frames 3-5: Clenching both crystal fists as sharp icy diamond sparks and freezing vapor bursts swirl symmetrically at his sides (character center 100% unobstructed).
- Frames 6-8: Snapping steadily back into fighting guard facing right.
```

### 17. `domain_cast_sudo` (Especial `sa`/`sb`/`sd` — 8 frames)
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO text/letters drawn.
Animation: unleashing overwhelming glacial spear / absolute-zero blizzard bursts toward the right (compact frost burst near hands so character never shrinks):
- Frames 1-3: Drawing right crystal gauntlet back as blinding frost-white and electric-cyan ice energy compresses tightly over his palm.
- Frames 4-6: Thrusting both armored arms powerfully forward toward the RIGHT releasing a fierce glacial cone shockwave.
- Frames 7-8: Recovering effortlessly into fighting guard.
```

### 18. `domain_throw` (Lanzar objeto transformado — 8 frames, **SIN objeto en manos**)
```text
Keep the EXACT same transformed ABSOLUTE ZERO character from the attached reference image (frosted hair, two small compact inward-curving dark-glacial Oni horns, glowing cyan eyes behind glasses, ice crystal shoulder pauldrons & forearm gauntlets, torn frost-rimmed shirt, frosted dark pants, ice-rimmed green sneakers). 2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe with EXTRA headroom above his Oni horns, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame awakened STAGE OBJECT PICKUP & GLACIAL HURL toward the RIGHT:
- Frames 1-2: Quick agile squat grabbing an invisible heavy object with both empty crystal-armored hands and hoisting fast.
- Frames 3-4: Winding back overhead/behind shoulder with icy mist trailing cleanly.
- Frames 5-6: Explosive forward hurl toward the RIGHT with empty open release hand and crisp cyan-white speed arc.
- Frames 7-8: Returning cleanly to fighting guard facing right.
```

---

## ❄️✨ BLOQUE 3: Auras Regla 6, Proyectiles, Trampa, Escenario de Dominio y Videos (`.ogv`)

### 1. Aura Base (`assets/vfx/rrota/aura_00..07.png` — *Sangre Fría*, Regla 6)
```text
2D anime fighting game VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text) on a pure solid black #000000 background.
CRITICAL REGLA 6 RULES: STRICTLY NO human silhouette inside, STRICTLY NO circular floor ring, disc, or perspective ellipse on the ground.
Animation: seamless 8-frame looping "COLD BLOOD FROST" vertical energy aura:
- Draw ONLY two crisp symmetrical vertical curtains of rising pale-cyan frost flames, floating faceted ice crystals, and swirling cold winter mist curving up along the left and right edges around a 100% EMPTY HOLLOW BLACK CENTER.
- Palette: glacial cyan #38BDF8, pale ice blue #BAE6FD, and bright frost-white cores.
- Distinct energetic upward flickering motion between every consecutive frame, generous 15% empty black margin on top, left, and right edges of every cell so tips are NEVER cut off, soft feathered mist anchored evenly at the bottom.
```

### 2. Aura Transformada (`assets/vfx/rrota/aura_domain_00..07.png` — *Cero Absoluto*, Regla 6)
```text
2D anime fighting game VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text) on a pure solid black #000000 background.
CRITICAL REGLA 6 RULES: STRICTLY NO human silhouette inside, STRICTLY NO circular floor ring, disc, or perspective ellipse on the ground.
Animation: seamless 8-frame looping fierce "ABSOLUTE ZERO BLIZZARD" vertical energy aura:
- Draw ONLY two intense swirling vertical side pillars of sharp jagged glacier ice shards, roaring electric-blue frost fire, and spiraling snow-crystal streaks framing a 100% EMPTY HOLLOW BLACK CENTER.
- Palette: deep arctic cobalt #0284C7, glowing electric cyan #38BDF8, and blinding frost-white streaks.
- Bold upward surging motion across all 8 frames, generous 15% empty black margin on top and both sides of every cell (zero clipped crystal tips), soft even mist anchored steadily at the bottom.
```

### 3. Proyectil Ligero (`sa`: *Lanza de Escarcha*, `assets/vfx/rrota/ice_lance_00..07.png`, `4×2`)
```text
2D anime fighting game projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a pure solid black #000000 background. STRICTLY NO text/letters drawn. A razor-sharp faceted crystalline glacial ice spear pointing RIGHT, surrounded by swirling freezing vapor and tiny diamond ice shards:
- Frames 1-2: Crystallizing rapidly from bright electric-cyan and white frost sparks.
- Frames 3-6: Flying fast toward the RIGHT trailing crisp cold mist ribbons and orbiting ice splinters.
- Frames 7-8: Shattering outward into a bright cyan-white frost star burst on impact.
Generous black margin inside every cell so tips are never cut.
```

### 4. Proyectil Pesado (`sb`: *Ventisca Cero*, `assets/vfx/rrota/blizzard_orb_00..07.png`, `4×2`)
```text
2D anime fighting game heavy projectile VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a pure solid black #000000 background. STRICTLY NO text/letters drawn. A massive spinning jagged arctic glacier boulder / condensed blizzard vortex orb surging toward the RIGHT:
- Frames 1-2: Condensing into a roaring crystal-spiked blue-white blizzard core.
- Frames 3-6: Hurtling rapidly toward the RIGHT trailing fierce jagged ice crescent waves and swirling snow streaks.
- Frames 7-8: Detonating into a large blinding glacial-cyan and white crystal explosion on impact.
Generous black margin inside every cell.
```

### 5. Trampa de Suelo (`sd`: *Sello Glaciar*, `assets/vfx/rrota/frost_trap_00..07.png`, `4×2`)
```text
2D anime fighting game ground trap VFX sprite sheet, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO human character) on a pure solid black #000000 background. STRICTLY NO text/letters drawn. A sharp glowing cyan snowflake-rune ice trap planted on the ground:
- Frames 1-2: Geometric glowing ice rune forming crisp and low near the bottom with tiny frost wisps.
- Frames 3-4: Rune pulsing ominously with freezing mist rising upward along the sides.
- Frames 5-8: Sharp jagged translucent blue glacier spikes erupting violently upward from the seal with shattering frost shards when triggered.
Generous empty margin above spike tips in every cell.
```

### 6. Escenario de Dominio — *«Cero Absoluto»* (`assets/stages/rrota_domain/`, 4 capas `16:9`)
- **`sky.png`** *(16:9 sin `#FF00FF`)*:
  `2D cel-shaded anime fighting-game SKY background blending a deep arctic midnight sky (#050B18 at top to glowing glacial cyan-blue #0C4A6E near the horizon) with shimmering pale cyan-and-emerald aurora borealis ribbons and subtle drifting snow dust. Seamless horizontal edges. Strictly NO buildings, NO glaciers, NO characters, NO text.`
- **`far.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game FAR LAYER on a solid flat #FF00FF magenta background (center 65% empty): towering jagged silhouettes of distant arctic glaciers and frozen modern campus arches encased in glowing blue ice framing ONLY the far left and right edges, center, bottom and sky area 100% solid #FF00FF, seamless left/right edges.`
- **`mid.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game MIDGROUND LAYER on a solid flat #FF00FF magenta background (center 65% empty): frozen classroom glass partitions, broken frosted frames, and colossal translucent cyan ice stalactite pillars hanging and rising ONLY along the far left and right edges leaving the center clear for fighting, NO real logos or text, seamless horizontal edges.`
- **`floor.png`** *(16:9 sobre `#FF00FF`)*:
  `2D cel-shaded anime fighting-game FLOOR LAYER on a solid flat #FF00FF magenta background (top 68% solid #FF00FF): cracked dark slate classroom tiles fused with glossy reflective glacial ice slabs and glowing electric-cyan frost veins along the bottom 32% in clean 1-point fighting-stage perspective, seamless horizontal edges.`

### 7. Prompts de Video Cinemáticos (`16:9`, 4–5 seg c/u para convertir a `.ogv`)
- **Intro (`assets/intros/rrota/intro.mp4 → intro.ogv`):**
  `2D cel-shaded anime fighting game battle intro cutscene, dynamic camera push-in on Rrota (calm young man with short messy wavy black hair, dark rectangular glasses, oversized plain white t-shirt with NO logos, yellow lanyard with blank white card, dark pants) adjusting his glasses calmly with two fingers as freezing winter mist curls off his breath and sharp blue frost crystals freeze around his raised fist into a calm fighting stance, crisp anime lighting, no text.`
- **Dominio Total (`assets/domains/rrota/domain.mp4 → domain.ogv`):**
  `2D cel-shaded anime ultimate transformation cutscene: Rrota flashes a cold intense stare as bright glacial-cyan light ignites behind his dark rectangular glasses, a shockwave of frost erupts from his sneakers encasing his shoulders and forearms in jagged translucent crystalline ice armor while two small sleek dark-glacial Oni horns crystallize modestly from his forehead and the entire battlefield flash-freezes into towering arctic glaciers and swirling blizzard wind, high-impact cel-shaded sakuga animation, no text.`
- **Remate Final Base (`assets/fatalities/rrota/fatality.mp4 → fatality.ogv`) & Dominio (`fatality_domain.mp4 → fatality_domain.ogv`) — *«Escultura de Cero Absoluto»*:**
  `2D cel-shaded anime fighting game finishing move cutscene: Rrota dashes swiftly through blinding freezing mist, strikes the opponent silhouette cleanly with an open frost palm unleashing a tidal wave of translucent blue ice crystal across the screen, then calmly snaps his fingers causing colossal ice spikes to erupt and shatter into dazzling sparkling frost dust against a deep arctic sky, stylish non-gore cel-shaded anime action, no text.`
