# 🎙️💙 Prompts Ultra Específicos en HD — MIGUEL Base («Puro Verbo / La Última Palabra»)

> [!IMPORTANT]
> **¿Por qué regenerar a Miguel Base en HD?**
> Las hojas originales de Miguel Base estaban en baja resolución (`1024×571`, ~`256×285 px` por frame) y sobre fondo verde, lo que causaba bordes pixelados y pérdida de nitidez al escalar a `512 px`. Al regenerarlas en **`16:9` HD (`4×2`) sobre `#FF00FF`** (igual que Wilson / Juls / Ronald), el resultado queda súper nítido y sin encogimientos.
>
> **Flujo exacto para 100% de consistencia visual:**
> 1. **Imagen base guardada:** [`referencias_personajes/miguel.png`](../referencias_personajes/miguel.png)
> 2. **Paso 1:** Genera primero **`idle`** adjuntando [`referencias_personajes/miguel.png`](../referencias_personajes/miguel.png) en Gemini / Nano Banana.
> 3. **Paso 2:** Pásame esa hoja de `idle` para recortarte **`referencias_personajes/miguel_base_referencia.png`** (1 solo frame limpio en HD). Con ese frame adjunto generas las otras **19 hojas** para que ropa, cara, gafas y proporciones no cambien nunca.
> 4. **Regla estricta:** `16:9`, cuadrícula **`4 columns x 2 rows`** (`8 celdas` amplias con margen entre poses, **NO grid lines, NO text, NO floor shadows**), fondo sólido plano **`#FF00FF`** magenta puro.
> 5. **Nota rápida:** Si quieres ahorrar generaciones al final, las 4 animaciones de especiales (`cast_code`, `cast_sudo`, `espresso`, `coldbrew`) tienen cada una su prompt dedicado abajo; como mínimo genera `idle` + movimiento/ataques + `cast_code` + `espresso` + `throw`.

---

## 🎙️ BLOQUE B: Miguel Forma Base HD (`assets/characters/miguel/`) — 20 Hojas (`4×2`, 8 Frames)

### 1. `idle` (Guardia confiada — **Generar PRIMERO adjuntando `referencias_personajes/miguel.png`**)
```text
2D cel-shaded anime fighting game sprite sheet, bold clean dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows.
Character "Miguel": young Colombian man strictly matching the attached reference image — medium-warm tan skin, short messy curly dark black hair, dark-rimmed rectangular eyeglasses, confident charismatic smirk. Outfit: royal-blue retro soccer polo jersey (white polo collar with thin red/blue trim, red-white-blue shoulder and sleeve stripes, small gold crest on left chest, horizontal red chest band with three thin white horizontal stripes below it), fitted dark blue denim jeans, and light grey low-top sneakers with dark soles.
Animation: seamless 8-frame looping IDLE rhythmic boxing-debater fighting stance facing right:
- All 8 frames maintain the EXACT same upright proportions and confident fighting guard (hands raised near chest/chin ready to strike or gesture), gently bobbing in place with subtle weight shift across Frames 1 to 8.
```

### 2. `walk` (Caminata firme hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (young Colombian man Miguel, short black curly hair, dark-rimmed eyeglasses, confident grin, royal-blue retro soccer polo jersey with white collar, red chest band, three white horizontal stripes, red-white-blue shoulder stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: seamless 8-frame brisk athletic FORWARD WALK facing right:
- Frames 1-4: Stepping forward decisively on right sneaker while keeping fists raised in crisp combat guard.
- Frames 5-8: Alternating stride cleanly onto left sneaker and cycling seamlessly back into Frame 1 with consistent head height.
```

### 3. `crouch` (Agachado en guardia defensiva — 8 frames, SIN patada)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: agile CROUCHING defensive guard stance (NO kicking, NO punching):
- Frames 1-2: Smoothly bending both knees downward from standing fighting stance.
- Frames 3-8: Holding a low, balanced crouching guard close to the ground with knees bent, fists guarding chin/chest, subtle breathing bounce facing right.
```

### 4. `jump` (Salto vertical — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom above his curly hair so the head is NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: vertical athletic JUMP cycle facing right:
- Frames 1-2: Quick knee bend anticipation before takeoff.
- Frames 3-4: Springing upward cleanly with arms balanced and full head visible.
- Frames 5-6: Peak mid-air hover with knees neatly tucked.
- Frames 7-8: Descending and landing firmly on both grey sneakers back in guard.
```

### 5. `jump_fwd` (Salto acrobático hacia adelante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: energetic FORWARD VAULT / tucked flip jump toward the right:
- Frames 1-2: Forward-leaning push-off from the ground.
- Frames 3-5: Mid-air forward tucked spin moving toward the right with a subtle royal-blue and gold speed arc.
- Frames 6-8: Untucking and landing smoothly facing right in fighting guard.
```

### 6. `jump_back` (Salto evasivo hacia atrás — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: quick BACKWARD evasive hop toward the left while ALWAYS facing right:
- Frames 1-2: Leaning back pushing off front sneaker.
- Frames 3-6: Airborne backward hop drifting left, knees tucked slightly, both fists guarding facing right.
- Frames 7-8: Landing softly on both grey sneakers ready to counter.
```

### 7. `l1` (Golpe ligero 1 — Jab izquierdo veloz — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: snappy fast LEFT JAB (L1) forward to the right:
- Frames 1-2: Coiling left fist tightly near chin.
- Frames 3-5: Snapping a crisp left jab straight right with a sleek royal-blue and gold motion trail, right fist guarding chin.
- Frames 6-8: Retracting smoothly back into fighting guard.
```

### 8. `l2` (Golpe ligero 2 — Recto derecho — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: crisp stepping RIGHT CROSS PUNCH (L2) forward to the right:
- Frames 1-2: Pivoting shoulders back charging right fist.
- Frames 3-5: Driving right punch forward with torso rotation and bright golden-blue impact streak.
- Frames 6-8: Recovering cleanly back into fighting stance.
```

### 9. `l3` (Combo 3 — Patada alta tipo volea futbolera — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: stylish HIGH SOCCER VOLLEY / ROUNDHOUSE KICK (L3) to the right:
- Frames 1-2: Planting left foot and chambering right knee up.
- Frames 3-5: Whipping right leg in an athletic high volley kick to the right with a royal-blue and gold crescent motion arc.
- Frames 6-8: Planting foot smoothly back down into fighting stance.
```

### 10. `heavy` (Golpe fuerte — Remate ascendente azul-dorado — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: powerful HEAVY LAUNCHING UPPERCUT / PALM STRIKE toward the right:
- Frames 1-2: Dropping hips slightly and coiling right fist down-back.
- Frames 3-5: Stepping forward-right and unleashing an explosive upward-forward uppercut with a vivid royal-blue and golden-amber energy arc.
- Frames 6-8: Clean follow-through returning into fighting guard.
```

### 11. `sweep` (Barrida baja deslizante — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: low agile SOCCER SLIDE-TACKLE SWEEP along the ground to the right:
- Frames 1-2: Dropping low bracing on left hand and bent leg.
- Frames 3-5: Extending right grey sneaker smoothly along the floor in a fast low sweep kick with subtle blue-gold arc.
- Frames 6-8: Tucking leg and springing swiftly back upright into guard.
```

### 12. `air` (Patada aérea — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dynamic mid-air FLYING DROP KICK angled down-right:
- Frames 1-2: Mid-air tucked knee wind-up.
- Frames 3-6: Extending flying kick diagonally down-right with a crisp royal-blue and gold wind streak.
- Frames 7-8: Folding leg cleanly for landing.
```

### 13. `block` (Bloqueo con antebrazos — 8 frames, cabeza 100% completa)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell with generous headroom above his hair so head and glasses are NEVER clipped, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: firm defensive BLOCK guard facing right:
- Frames 1-2: Raising both forearms tightly in front of torso/chin (keeping glasses & eyes visible over/behind guard).
- Frames 3-6: Bracing solidly against impact with a subtle royal-blue & gold defensive shimmer.
- Frames 7-8: Lowering forearms cleanly back into fighting stance.
```

### 14. `hitstun` (Recibir golpe — 8 frames completos, no 4)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses staying on face, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: HITSTUN recoil reaction:
- Frames 1-4: Head and upper torso snapping backward to the left from impact, wincing expression while eyeglasses stay cleanly on his face.
- Frames 5-8: Regaining balance and snapping right back into guard.
```

### 15. `ko` (Derrota / Caída al suelo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic KNOCKOUT fall backward:
- Frames 1-3: Knocked off his feet backward toward the left, tilting horizontally in mid-air.
- Frames 4-6: Hitting the floor on his back with a small impact bounce.
- Frames 7-8: Lying flat on the ground defeated with eyes closed.
```

### 16. `cast_code` (Especial `sa` «Puro Verbo / ¡Escúchame!» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, confident charismatic smirk, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: charismatic DEBATER RHETORICAL SHOCKWAVE LAUNCH toward the right:
- Frames 1-3: Raising one hand near chest/mouth gathering glowing royal-blue and golden soundwave rings in his palm.
- Frames 4-6: Thrusting his open palm boldly forward toward the RIGHT with a charismatic grin, firing a crisp blue-and-gold shockwave burst.
- Frames 7-8: Snapping cleanly back into his fighting guard.
```

### 17. `cast_sudo` (Especial `sb` «¡Amor, Míralo!» — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, confident smirk, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: dramatic DUO COMMAND POINT & IMPACT STRIKE toward the right (NO second character drawn, Miguel solo):
- Frames 1-3: Pulling right arm back while glowing golden-blue energy gathers around his pointing fingers.
- Frames 4-6: Lunging slightly and pointing sharply forward to the RIGHT with a radiant golden-and-royal-blue command flare burst from his hand.
- Frames 7-8: Returning smoothly into his fighting stance.
```

### 18. `espresso` (Especial `sc` «Poder de Convencimiento» — acomoda lentes + buff dorado — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, charismatic confident grin, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: iconic ANIME GLASSES PUSH-UP & CHARISMATIC BUFF activation:
- Frames 1-2: Raising index/middle fingers smoothly to push his eyeglasses up the bridge of his nose.
- Frames 3-5: Glasses flash bright white-gold as warm golden and royal-blue charisma aura swirls upward around his body while standing confident and tall.
- Frames 6-8: Dropping hands cleanly back into fighting stance facing right.
```

### 19. `coldbrew` (Especial `sd` «Emboscada de Pareja» — chasquido / señal al suelo — 8 frames)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, playful confident smirk, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background.
Animation: stylish FINGER SNAP / DOWNWARD GROUND TRAP SIGNAL facing right:
- Frames 1-3: Raising right hand snapping his fingers with bright golden-blue sparks.
- Frames 4-6: Sweeping hand downward toward the floor in front of him, summoning a small golden-blue rune glint near ground level.
- Frames 7-8: Recovering effortlessly back into his fighting guard.
```

### 20. `throw` (Lanzar objeto del escenario — 8 frames, **SIN objeto en manos**)
```text
Keep the EXACT same character from the attached reference image (Miguel, short black curly hair, dark-rimmed eyeglasses, royal-blue retro soccer polo with red band and white stripes, dark blue jeans, light grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame rapid STAGE OBJECT PICKUP & OVERHAND THROW toward the RIGHT:
- Frames 1-2: Quick agile squat reaching both empty open hands down-right to grab an invisible heavy object and lift it to chest level.
- Frames 3-4: Coiling torso back with right hand cocked behind shoulder.
- Frames 5-6: Explosive forward overhand throw toward the RIGHT with empty open release hand and crisp royal-blue speed arc.
- Frames 7-8: Snapping cleanly back into fighting guard facing right.
```
