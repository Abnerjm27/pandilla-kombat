# 🪑💥 Prompts Ultra Específicos Frame por Frame — Animación `throw` (Lanzar Objetos de Escenario)

> [!IMPORTANT]
> **Reglas clave para que todos los sprites queden perfectos en Godot (`SpriteRig` + `StageInteractable`):**
> 1. **NUNCA dibujes ningún objeto en las manos del personaje** (ni silla, ni barril, ni monitor, ni botella extra). Godot mueve el `StageInteractable` real hasta sus manos y lo dispara; el personaje debe hacer el gesto de **agarrar del suelo, levantar y lanzar un objeto pesado imaginario hacia la DERECHA** con manos abiertas/empuñadas sobre vacío.
> 2. **Formato obligatorio de todas las hojas:** relación **`16:9`**, cuadrícula estricta **`4 columns x 2 rows`** (`8 frames` amplios, fila superior `1-4`, fila inferior `5-8`, **SIN** líneas de grilla, **SIN** texto, **SIN** sombras en el suelo), fondo sólido plano **`#FF00FF`** (magenta).
> 3. **Misma escala y postura base:** en los Frames `1` y `8`, los pies y estatura deben coincidir con `idle_00.png` (`BASELINE = 488` dentro de `512×512`).
> 4. **¿Qué foto base adjuntar en Gemini / Nano Banana?**
>    - Adjunta siempre el `idle_00.png` exacto del personaje (y forma) que vas a generar; ya tiene el estilo cel-shaded final, la paleta exacta y la cara definitiva del juego.

---

## 📸 Tabla de Fotos Base a Adjuntar

### Formas Base (`assets/characters/<personaje>/throw/`)

| # | Luchador | Carpeta destino | Foto base principal a adjuntar (recomendada) | Referencia extra opcional en el repo |
| :---: | :--- | :--- | :--- | :--- |
| 1 | **Abner** (`c1`) | `assets/characters/abner/throw/` | `assets/characters/abner/idle/idle_00.png` | `assets/characters/abner/base_design.jpg` · `referencias_personajes/abner.png` |
| 2 | **Juls** (`c2`) | `assets/characters/juls/throw/` | `assets/characters/juls/idle/idle_00.png` | `assets/characters/juls/base_design.png` · `referencias_personajes/juls.png` |
| 3 | **David** (`c3`) | `assets/characters/david/throw/` | `assets/characters/david/idle/idle_00.png` | `referencias_personajes/david.png` |
| 4 | **Miguel** (`c4`) | `assets/characters/miguel/throw/` | `assets/characters/miguel/idle/idle_00.png` | `referencias_personajes/miguel.png` |
| 5 | **Negro** (`c5`) | `assets/characters/negro/throw/` | `assets/characters/negro/idle/idle_00.png` | `referencias_personajes/negro.png` |
| 6 | **Cetina** (`c6`) | `assets/characters/cetina/throw/` | `assets/characters/cetina/idle/idle_00.png` | `referencias_personajes/cetina_foto.jpg` |
| 7 | **Cristian (Profe)** (`c7`) | `assets/characters/profe/throw/` | `assets/characters/profe/idle/idle_00.png` | — |
| 8 | **Carito** (`c8`) | `assets/characters/carito/throw/` | `assets/characters/carito/idle/idle_00.png` | `referencias_personajes/carito_sheets/01_base_idle.jpg` |
| 9 | **Ronald** (`c9`) | `assets/characters/ronald/throw/` | `assets/characters/ronald/idle/idle_00.png` | — |
| 10 | **Fabián** (`c10`) | `assets/characters/fabian/throw/` | `assets/characters/fabian/idle/idle_00.png` | — |
| 11 | **Santiago** (`c11`) | `assets/characters/santiago/throw/` | `assets/characters/santiago/idle/idle_00.png` | — |
| 12 | **Borrego** (`c12`) | `assets/characters/borrego/throw/` | `assets/characters/borrego/idle/idle_00.png` | — |

### Formas Transformadas / Dominio (`assets/characters/<personaje>_domain/throw/`) — *(Opcional; si falta, Godot hereda la base)*

| # | Luchador (Dominio) | Carpeta destino | Foto base a adjuntar |
| :---: | :--- | :--- | :--- |
| 1 | **Abner (Root Access)** | `assets/characters/abner_domain/throw/` | `assets/characters/abner_domain/idle/idle_00.png` |
| 2 | **Juls (Mesa Final)** | `assets/characters/juls_domain/throw/` | `assets/characters/juls_domain/idle/idle_00.png` |
| 3 | **David (Piloto Infernal)** | `assets/characters/david_domain/throw/` | `assets/characters/david_domain/idle/idle_00.png` |
| 4 | **Miguel (Arcano)** | `assets/characters/miguel_domain/throw/` | `assets/characters/miguel_domain/idle/idle_00.png` |
| 5 | **Negro (Demonio Morado)** | `assets/characters/negro_domain/throw/` | `assets/characters/negro_domain/idle/idle_00.png` |
| 6 | **Cetina (Despecho)** | `assets/characters/cetina_domain/throw/` | `assets/characters/cetina_domain/idle/idle_00.png` |
| 7 | **Cristian (Gear 5 + SSJ)** | `assets/characters/profe_domain/throw/` | `assets/characters/profe_domain/idle/idle_00.png` |
| 8 | **Carito (Neko-Barista)** | `assets/characters/carito_domain/throw/` | `assets/characters/carito_domain/idle/idle_00.png` |
| 9 | **Ronald (Disco 80s)** | `assets/characters/ronald_domain/throw/` | `assets/characters/ronald_domain/idle/idle_00.png` |
| 10 | **Fabián (Mugetsu)** | `assets/characters/fabian_domain/throw/` | `assets/characters/fabian_domain/idle/idle_00.png` |
| 11 | **Santiago (Titán del Hierro)** | `assets/characters/santiago_domain/throw/` | `assets/characters/santiago_domain/idle/idle_00.png` |
| 12 | **Borrego (Serafín)** | `assets/characters/borrego_domain/throw/` | `assets/characters/borrego_domain/idle/idle_00.png` |

---

## 🟢 BLOQUE 1: Prompts Forma Base (12 Luchadores)

### 1. Abner — Forma Base
**Adjuntar:** `assets/characters/abner/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (young man "Abner", short straight black hair with center part, calm focused brown eyes, dark navy-blue football jersey with large outlined light-blue "85" on the chest and white-teal-gold shoulder stripes, black wristwatch on left wrist, light-blue straight jeans, white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, arranged in a wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin between poses so limbs never overlap, left-to-right top row 1-4 then bottom row 5-8) on a flat solid #FF00FF magenta background. NO grid lines, NO text, NO floor shadows, and STRICTLY NO object/chair/crate/prop drawn in his hands (empty open gripping hands only).
Animation: 8-frame heavy STAGE OBJECT PICKUP & OVERHEAD THROW toward the RIGHT:
- Frame 1: Leaning forward-right from fighting stance, bending knees and reaching both open hands downward to grab an invisible heavy object near waist/knee level.
- Frame 2: Gripping tightly with both hands low and tensing shoulders/legs to lift.
- Frame 3: Heaving upward swiftly, lifting both gripping hands up toward chest and shoulder height.
- Frame 4: Winding back overhead/behind right shoulder with both hands cocked back, front left foot planted, torso coiled for a strong throw.
- Frame 5: Explosive forward snap throwing toward the RIGHT, torso lunging forward, both arms whipping rapidly forward-right to release.
- Frame 6: Full throw extension toward the right, arms stretched forward with open released palms and white motion-arc swoosh, weight on front foot.
- Frame 7: Follow-through decelerating smoothly, pulling arms back toward torso.
- Frame 8: Recovering cleanly back into his standing fighting stance facing right.
```

### 2. Juls — Forma Base
**Adjuntar:** `assets/characters/juls/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (young Colombian man "Juls", short-medium dark wavy black hair, subtle light mustache, confident smirk, fitted dark navy/black crewneck long-sleeve shirt with sleeves pushed up to mid-forearm, black wristwatch on left wrist, slim dark charcoal jeans, dark navy sneakers with white soles; keep hands empty for throwing, NO cards in hands). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping/throwing hands only).
Animation: 8-frame cool tactical ONE-ARMED / TWO-HANDED STAGE OBJECT PICKUP & HURL toward the RIGHT:
- Frame 1: Dropping hips slightly and reaching down-right with both open hands to grab an invisible stage object smoothly.
- Frame 2: Lifting the invisible object smoothly up to waist/chest height with composed gambler poise.
- Frame 3: Coiling torso back, hoisting both hands high near his right shoulder to aim.
- Frame 4: Deep wind-up leaning slightly back with front left hand guiding and right hand cocked back behind shoulder.
- Frame 5: Sharp forward whip throwing toward the RIGHT with torso rotation and intense focus.
- Frame 6: Full release extension toward the right with outstretched arm and open hand, crisp subtle crimson/white motion swoosh, weight planted forward.
- Frame 7: Smooth follow-through recoiling arm back while keeping balance.
- Frame 8: Settling cleanly back into his sharp standing fighting guard facing right.
```

### 3. David — Forma Base
**Adjuntar:** `assets/characters/david/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (young Colombian man "David", short dark curly/textured hair, sharp confident scowl, fitted black long-sleeve t-shirt, slim dark blue jeans, black-and-white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame aggressive fast STAGE OBJECT PICKUP & POWER HURL toward the RIGHT:
- Frame 1: Quick athletic squat reaching low-right with both open gripping hands to snatch an invisible heavy object.
- Frame 2: Ripping upward explosively from squat to mid-torso with tense arms.
- Frame 3: Hoisting both hands high over right shoulder, torso twisting back fiercely.
- Frame 4: Maximum wind-up cocked back like a pitcher/brawler, left leg lifted slightly before stomp.
- Frame 5: Front foot stomping forward, snapping torso and whipping both arms forward-right in a violent throw.
- Frame 6: Full high-velocity throw extension toward the right, palms open on release with sharp orange-white speed lines.
- Frame 7: Aggressive follow-through leaning forward then pulling arms back into guard.
- Frame 8: Snapping cleanly back into his standing fighting stance facing right.
```

### 4. Miguel — Forma Base
**Adjuntar:** `assets/characters/miguel/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (young man "Miguel", short curly dark hair, round thin glasses, royal-blue football jersey with white horizontal chest stripes and red collar/sleeve accents, medium-blue jeans, white-grey sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame expressive TWO-HANDED STAGE OBJECT LIFT & CHEST-PASS / OVERHEAD THROW toward the RIGHT:
- Frame 1: Bending knees and leaning forward-right with both hands open to grasp an invisible stage object.
- Frame 2: Pulling the invisible object up toward waist height with bent elbows.
- Frame 3: Raising both hands near chest/chin level, bracing core and looking sharply right.
- Frame 4: Winding both arms back behind chest/right shoulder while stepping back slightly for momentum.
- Frame 5: Lunging forward-right and shoving/hurling forward with both arms extending explosively.
- Frame 6: Full release extension toward the right with open hands pushed forward and subtle blue-gold motion lines.
- Frame 7: Follow-through pulling hands back smoothly while stabilizing glasses and stance.
- Frame 8: Returning cleanly to his upright standing fighting guard facing right.
```

### 5. Negro — Forma Base
**Adjuntar:** `assets/characters/negro/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (young man "Negro", medium-tan/brown skin, very short dark buzz-cut hair, grumpy furrowed brow, black polo shirt, dark charcoal/black pants, white sneakers with black soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame irritated heavy STAGE OBJECT RIP & ANGRY HEAVE toward the RIGHT:
- Frame 1: Bending down angrily with knees bent and both hands open to yank an invisible heavy object off the floor.
- Frame 2: Pulling upward forcefully with clenched jaw and straining shoulders.
- Frame 3: Lifting both hands high overhead with elbows wide, furious expression.
- Frame 4: Leaning torso far back overhead, cocking both hands back to slam-throw forward.
- Frame 5: Whipping torso forward aggressively, hurling downward-forward toward the RIGHT.
- Frame 6: Full forceful throw extension toward the right, open palms thrust forward with sharp motion lines.
- Frame 7: Recoiling arms back sharply after the heave, glaring forward.
- Frame 8: Returning cleanly to his grounded grumpy fighting guard facing right.
```

### 6. Cetina — Forma Base
**Adjuntar:** `assets/characters/cetina/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (young man "Cetina", messy dark brown/black hair with swooping bangs, rosy flushed cheeks, purple short-sleeve t-shirt, dark grey/black jeans, white sneakers with dark soles; keep hands empty for throwing, NO bottles in hands). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/bottle/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame tipsy-clumsy yet forceful STAGE OBJECT PICKUP & FLING toward the RIGHT:
- Frame 1: Bending knees unsteadily forward-right, reaching both open hands down to grab an invisible object.
- Frame 2: Heaving upward with knees slightly wobbly, hoisting the invisible weight to torso height.
- Frame 3: Swinging both hands up past his right shoulder with an exaggerated off-balance lean back.
- Frame 4: Wide wind-up behind shoulder, left leg raised slightly for comedic heavy throw momentum.
- Frame 5: Stumbling forward-right as he flings violently toward the RIGHT with both arms.
- Frame 6: Full extended fling toward the right, open palms releasing forward, slightly dramatic forward lean.
- Frame 7: Catching his balance smoothly, stepping front foot firmly and pulling arms back.
- Frame 8: Returning cleanly to his standing fighting stance facing right.
```

### 7. Cristian (Profe) — Forma Base
**Adjuntar:** `assets/characters/profe/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (professor "Cristian", short dark hair, neatly trimmed full dark beard, thick black rectangular glasses, light-blue and white vertically striped long-sleeve button-up shirt with sleeves rolled to mid-forearm, green university ID lanyard around neck, dark charcoal trousers, dark sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame commanding authoritative STAGE OBJECT PICKUP & LAUNCH toward the RIGHT:
- Frame 1: Bending knees firmly and reaching both hands downward-right with calm authority to grasp an invisible object.
- Frame 2: Lifting upward smoothly with straight back and strong forearms.
- Frame 3: Raising both hands near right shoulder/chest, lanyard swaying subtly.
- Frame 4: Confident coiled wind-up behind right shoulder, front left arm aimed toward the target.
- Frame 5: Powerful forward-right throw snap, torso pivoting and right arm whipping forward toward the RIGHT.
- Frame 6: Full decisive release extension toward the right with open palm and crisp motion arc.
- Frame 7: Smooth composed follow-through pulling arm back into guard.
- Frame 8: Returning cleanly to his upright standing fighting stance facing right.
```

### 8. Carito — Forma Base
**Adjuntar:** `assets/characters/carito/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (young Latina woman "Carito", shoulder-length straight black hair with parted bangs, warm brown eyes, playful confident smile, thin gold necklace, open two-tone hoodie jacket with black body and heather-grey sleeves over a cream t-shirt with a cute black cat face print, high-waisted warm latte-beige flowing linen palazzo trousers with waist tie-belt, black low-top Converse sneakers with white toe caps). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in her hands (empty gripping hands only).
Animation: 8-frame agile nimble feline STAGE OBJECT PICKUP & TOSS toward the RIGHT:
- Frame 1: Quick graceful crouch reaching both open hands down-right to catch/grab an invisible object.
- Frame 2: Springing smoothly upward from crouch, lifting both hands neatly to chest height.
- Frame 3: Twisting torso playfully to the left/back while raising both hands near right shoulder.
- Frame 4: Light athletic wind-up with knees spring-loaded and bright confident smile.
- Frame 5: Snapping forward-right cleanly, whipping arms forward to toss toward the RIGHT.
- Frame 6: Full agile release extension toward the right with open hands, hair tips and palazzo pant legs flowing with momentum.
- Frame 7: Light bounce follow-through retracting hands smoothly toward cat-claw guard.
- Frame 8: Settling cleanly back into her standing feline fighting guard facing right.
```

### 9. Ronald — Forma Base
**Adjuntar:** `assets/characters/ronald/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (young Colombian man "Ronald", dark curly hair with curly bangs, sleek dark rectangular glasses, open blue denim jacket with white sherpa fleece collar over white sleeveless tank top, knee-length dark-blue denim jorts, tall white athletic crew socks, chunky white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame stylish rhythmic dancer STAGE OBJECT SCOOP & SPIN-TOSS toward the RIGHT:
- Frame 1: Dropping smoothly into a rhythmic b-boy squat, reaching both open hands down-right to scoop an invisible object.
- Frame 2: Rising with smooth dance groove, cradling invisible object at waist/chest level.
- Frame 3: Stylish shoulder-coil back toward left, raising throwing hand up near right ear like a frisbee/disco toss.
- Frame 4: Smooth grooved wind-up leaning back on rear foot with front toe pointed.
- Frame 5: Snapping hips and torso forward with flair, whipping arm forward-right toward the RIGHT.
- Frame 6: Full flashy release pose toward the right, arm extended cleanly with open palm and subtle cyan motion arc.
- Frame 7: Stylish follow-through spin recovery bringing hands back to rhythm guard.
- Frame 8: Returning cleanly to his upright dancer fighting stance facing right.
```

### 10. Fabián — Forma Base
**Adjuntar:** `assets/characters/fabian/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (young man "Fabian", short dark hair, neatly trimmed full dark beard, muscular build, beige-tan patterned camouflage short-sleeve t-shirt, ID lanyard around neck, dark blue jeans, black sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame calm precise heavyweight STAGE OBJECT LIFT & CLEAN THROW toward the RIGHT:
- Frame 1: Bending knees in a solid grounded stance, reaching both strong open hands downward-right to grasp an invisible heavy object.
- Frame 2: Lifting steadily upward with controlled strength to waist/chest height.
- Frame 3: Raising both hands cleanly over his right shoulder, calm composed expression.
- Frame 4: Balanced power wind-up, torso coiled back with lanyard swinging slightly and feet firmly planted.
- Frame 5: Clean powerful forward lunge driving arms forward toward the RIGHT.
- Frame 6: Full decisive release extension toward the right, palms open with subtle teal motion arc.
- Frame 7: Smooth grounded follow-through retracting arms back to guard.
- Frame 8: Returning cleanly to his calm standing fighting stance facing right.
```

### 11. Santiago — Forma Base
**Adjuntar:** `assets/characters/santiago/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (muscular athletic young man "Santiago", backward black baseball cap over dark hair, fitted black short-sleeve t-shirt showing muscular arms, light-blue straight jeans, black sneakers with white soles). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame powerhouse gym-athlete STAGE OBJECT DEADLIFT & TITAN THROW toward the RIGHT:
- Frame 1: Deep powerful gym deadlift squat, reaching both large open hands low to grip an invisible heavy object.
- Frame 2: Explosive leg-drive lifting the invisible heavy weight rapidly up to chest height, flexing arms.
- Frame 3: Hoisting both hands high overhead/behind right shoulder with intense determination.
- Frame 4: Massive coiled power wind-up leaning back, front foot braced for a heavy shot-put/overhead heave.
- Frame 5: Titan-strength forward thrust hurling explosively toward the RIGHT with torso snapping forward.
- Frame 6: Full explosive release extension toward the right, both arms outstretched with crisp orange-white shock lines.
- Frame 7: Heavy follow-through landing firmly on front foot and pulling hands back.
- Frame 8: Returning cleanly to his upright powerhouse fighting guard facing right.
```

### 12. Borrego — Forma Base
**Adjuntar:** `assets/characters/borrego/idle/idle_00.png`
```text
Keep the EXACT same character from the attached reference image (young man "Borrego", medium-dark wavy/curly black hair, calm relaxed expression, unbuttoned dark charcoal/black long-sleeve dress shirt with rolled sleeves over a black tee, silver wristwatch on left wrist, light stone-grey slim trousers, black dress shoes/sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells with generous margin, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame effortless sleek STAGE OBJECT PICKUP & CASUAL FLICK-THROW toward the RIGHT:
- Frame 1: Leaning smoothly down-right with relaxed knees, reaching both open hands casually to scoop an invisible object.
- Frame 2: Rising effortlessly to standing height, lifting the invisible object near chest/shoulder.
- Frame 3: Smooth unhurried twist back, balancing the invisible weight casually on his right hand/shoulder.
- Frame 4: Calm poised wind-up with left hand lightly forward and relaxed confident gaze.
- Frame 5: Crisp fluid whip forward throwing effortlessly toward the RIGHT.
- Frame 6: Full sleek release extension toward the right with open hand and subtle golden-blue motion arc.
- Frame 7: Graceful unbothered follow-through lowering arm smoothly back to relaxed guard.
- Frame 8: Returning cleanly to his calm standing fighting stance facing right.
```

---

## 🔥 BLOQUE 2: Prompts Formas Transformadas (`*_domain/throw/`)

> *(Si quieres que al activar **Expansión de Dominio** también cambie su ropa/aura al lanzar un objeto, usa estos 12 prompts adjuntando el `idle_00.png` de cada carpeta `*_domain`.)*

### 1. Abner — Dominio (`abner_domain`)
**Adjuntar:** `assets/characters/abner_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Cyber Hacker "Abner": dark hooded cyberpunk trench coat glowing with neon emerald-green circuit lines and code patterns, glowing green face mask/collar, glowing neon-green eyes, cyan/green holographic sparks around hands, light-blue jeans, white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame cyber-powered STAGE OBJECT PICKUP & THROW toward the RIGHT:
- Frames 1-2: Dropping slightly into coat-billowing crouch, reaching both glowing green-sparked open hands down-right to grab an invisible object.
- Frames 3-4: Lifting forcefully upward and winding back behind right shoulder, trench coat tail whipping back.
- Frames 5-6: Explosive forward lunge hurling toward the RIGHT, arms extended cleanly with open palms and neon-green motion arc.
- Frames 7-8: Trench coat settling smoothly as he recovers into his hooded cyber fighting stance facing right.
```

### 2. Juls — Dominio (`juls_domain`)
**Adjuntar:** `assets/characters/juls_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Hollow-Mask Swordsman "Juls": white-and-black half hollow mask over left side of face with glowing red eye, black long trench coat with jagged crimson-red inner lining, dark pants, black sneakers, sheathed/held dark katana at his waist/off-hand; keep throwing hand empty, NO extra objects or cards in throwing hand, NO pink/magenta glow — crimson red only). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO prop/chair/crate drawn in his hands.
Animation: 8-frame menacing ONE-ARMED STAGE OBJECT PICKUP & HURL toward the RIGHT:
- Frames 1-2: Reaching down-right with his free right hand while left hand steadies katana scabbard at hip, gripping an invisible object.
- Frames 3-4: Hoisting arm back sharply over shoulder, crimson coat tails flaring behind.
- Frames 5-6: Slashing-whip throw forward toward the RIGHT, arm extended cleanly with open hand and sharp crimson-black motion arc.
- Frames 7-8: Coat settling smoothly as he returns to his masked swordsman stance facing right.
```

### 3. David — Dominio (`david_domain`)
**Adjuntar:** `assets/characters/david_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Infernal Rider "David": fiery spiked black leather biker jacket with roaring orange flames on shoulders, glowing orange-gold skull/oni lower face mask, fiery orange chain wraps around forearms, dark blue jeans, black-and-white sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame blazing STAGE OBJECT RIP & INFERNAL HEAVE toward the RIGHT:
- Frames 1-2: Fierce biker squat grabbing an invisible object with both chain-wrapped open hands and lifting forcefully.
- Frames 3-4: Coiling torso back with shoulder flames flaring violently and arms cocked overhead.
- Frames 5-6: Explosive throw forward toward the RIGHT, arms fully extended with open palms and blazing orange motion arc.
- Frames 7-8: Follow-through pulling chain-wrapped arms back into his fiery biker guard facing right.
```

### 4. Miguel — Dominio (`miguel_domain`)
**Adjuntar:** `assets/characters/miguel_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Arcane Orator "Miguel": curly dark hair, round glasses, ornate royal-blue and gold trimmed wizard-orator long coat over dark shirt and pants, dark boots; keep hands empty for throwing, NO tome/book in hands). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/book/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame grand arcane STAGE OBJECT LIFT & TELEKINETIC-HEAVE toward the RIGHT:
- Frames 1-2: Bending knees smoothly, robe hems flowing, reaching both open hands low to grab an invisible object.
- Frames 3-4: Lifting both hands upward past chest and winding back dramatically with royal-blue/gold coat flaring.
- Frames 5-6: Commanding two-handed forward thrust toward the RIGHT, open palms releasing with royal-blue and gold motion arc.
- Frames 7-8: Coat settling neatly as he returns to his arcane fighting stance facing right.
```

### 5. Negro — Dominio (`negro_domain`)
**Adjuntar:** `assets/characters/negro_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Purple Stress Demon "Negro": glowing violet-purple skin, curved dark-purple demon horns, glowing white-violet eyes, dark torn sleeveless vest with glowing neon-purple trim, dark jeans with purple rim highlights, dark sneakers — keep background strictly solid #FF00FF and keep character shades deep indigo/violet so edges stay crisp). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame berserk demon STAGE OBJECT RIP & SLAM-THROW toward the RIGHT:
- Frames 1-2: Ferocious low squat yanking an invisible heavy object up with both clawed open hands.
- Frames 3-4: Lifting overhead angrily, arching back with roaring expression.
- Frames 5-6: Brutal forward hurl toward the RIGHT, both arms driving forward with open palms and deep violet lightning arcs.
- Frames 7-8: Recovering aggressively back into his demon fighting stance facing right.
```

### 6. Cetina — Dominio (`cetina_domain`)
**Adjuntar:** `assets/characters/cetina_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Despecho Fighter "Cetina": dark undercut hair with purple headband tied around forehead and trailing tails, flushed cheeks, open purple overshirt over white tee, dark charcoal jeans, white sneakers; keep hands empty for throwing, NO bottle in hands). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/bottle/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame wild dramatic STAGE OBJECT PICKUP & FLING toward the RIGHT:
- Frames 1-2: Deep staggered crouch grabbing an invisible object with both open hands and heaving upward.
- Frames 3-4: Heavy dramatic wind-up leaning back, headband tails flying behind.
- Frames 5-6: Full-force clumsy-power fling toward the RIGHT, extended arms with open palms and amber-gold motion arc.
- Frames 7-8: Catching footing cleanly and returning to his standing fighting stance facing right.
```

### 7. Cristian (Profe) — Dominio (`profe_domain`)
**Adjuntar:** `assets/characters/profe_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Awakened Boss "Cristian": spiky glowing golden-blonde Super Saiyan hair, full dark beard, black rectangular glasses, white billowing Gear-5 cartoon steam cloud scarf around shoulders, striped button-up shirt with green ID lanyard, dark trousers, dark sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame godlike boss STAGE OBJECT SNATCH & METEOR THROW toward the RIGHT:
- Frames 1-2: Quick intense crouch grabbing an invisible object effortlessly, white cloud scarf swirling.
- Frames 3-4: Rising powerfully and cocking right arm high over shoulder, golden hair and lanyard flaring.
- Frames 5-6: Cataclysmic forward throw snap toward the RIGHT, arm extended with open palm and bright golden-white shock arc.
- Frames 7-8: Calm supreme follow-through returning into his awakened boss stance facing right.
```

### 8. Carito — Dominio (`carito_domain`)
**Adjuntar:** `assets/characters/carito_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Neko-Barista "Carito": cute black cat ears on top of her head, long curved black cat tail, shoulder-length straight black hair, gold necklace, open black-and-grey hoodie over cream cat-face t-shirt, latte-beige high-waisted palazzo trousers, black low-top Converse sneakers). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in her hands (empty gripping hands only).
Animation: 8-frame acrobatic neko-feline STAGE OBJECT PICKUP & POUNCE-TOSS toward the RIGHT:
- Frames 1-2: Agile cat crouch scooping an invisible object with both open hands, tail curving behind for balance.
- Frames 3-4: Coiling playfully to the back-left with cat ears perked and tail flicked up.
- Frames 5-6: Swift nimble whip-toss toward the RIGHT, arms extended forward with open palms and soft rose-gold speed arc.
- Frames 7-8: Graceful feline rebound back into her neko-barista fighting guard facing right.
```

### 9. Ronald — Dominio (`ronald_domain`)
**Adjuntar:** `assets/characters/ronald_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Disco King "Ronald": dark curly hair, sleek retro neon-cyan/pink gradient visor sunglasses, sparkly white-and-gold sequined 80s disco suit jacket over a sparkling purple/gold shirt, crisp white flared disco trousers, white platform shoes — NO floating music notes around him and NO pink background spill). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame flashy 80s disco STAGE OBJECT SCOOP & GROOVE-TOSS toward the RIGHT:
- Frames 1-2: Smooth disco knee-dip grabbing an invisible object with both open hands.
- Frames 3-4: Stylish disco wind-up pivoting hips back with jacket lapels flaring.
- Frames 5-6: Flashy whip-toss toward the RIGHT with extended arm, open hand, and sparkling cyan-gold motion arc.
- Frames 7-8: Smooth moonwalk-style recovery back into his disco fighting pose facing right.
```

### 10. Fabián — Dominio (`fabian_domain`)
**Adjuntar:** `assets/characters/fabian_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Final Mugetsu "Fabian": long flowing jet-black hair reaching down his back, dark beard, dark grey/black wrapped ninja-shinigami bandages around lower face/neck and forearms, sleeveless dark black haori/hakama martial arts outfit with flowing sash, black sandals/boots). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame serene lethal shinigami STAGE OBJECT LIFT & VOID-HURL toward the RIGHT:
- Frames 1-2: Grounded low hakama stance grabbing an invisible object effortlessly with both bandaged open hands.
- Frames 3-4: Raising arm cleanly behind shoulder, long black hair and dark sash billowing behind.
- Frames 5-6: Razor-sharp forward hurl toward the RIGHT, extended arm with open palm and sleek teal-black motion arc.
- Frames 7-8: Flowing hair and hakama settling cleanly into his calm Mugetsu stance facing right.
```

### 11. Santiago — Dominio (`santiago_domain`)
**Adjuntar:** `assets/characters/santiago_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Unleashed Titan "Santiago": bare-chested heavily muscled physique with NO shirt, short spiky dark hair without cap, fierce expression, dark black-grey baggy martial trousers with chain belt, black forearm wrist-wraps, heavy black combat boots). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame seismic shirtless-titan STAGE OBJECT DEADLIFT & CATAPULT THROW toward the RIGHT:
- Frames 1-2: Massive deep powerlifter squat ripping an invisible colossal weight upward with both wrapped open hands.
- Frames 3-4: Coiling muscular torso back overhead, muscles tensed, trousers and chain swinging back.
- Frames 5-6: Cataclysmic forward catapult throw toward the RIGHT, both arms thrusting forward with fiery orange shock arc.
- Frames 7-8: Stomping front boot down cleanly and returning to his unleashed titan guard facing right.
```

### 12. Borrego — Dominio (`borrego_domain`)
**Adjuntar:** `assets/characters/borrego_domain/idle/idle_00.png`
```text
Keep the EXACT same transformed character from the attached reference image (Seraphim "Borrego": medium-dark wavy black hair, glowing pale-gold halo floating above head, large feathered white-and-gold angel wings on his back, ornate white-and-gold long celestial coat with gold trim over white shirt and white trousers, white-gold boots). 2D cel-shaded fighting game sprite sheet, bold dark comic outlines, facing RIGHT, full body head-to-toe inside each cell without cropping, wide 16:9 landscape aspect ratio, strict 4 columns x 2 rows grid (8 spacious equal cells, NO grid lines, NO text, NO floor shadows) on a flat solid #FF00FF magenta background. STRICTLY NO object/prop drawn in his hands (empty gripping hands only).
Animation: 8-frame serene celestial STAGE OBJECT PICKUP & EFFORTLESS ANGELIC THROW toward the RIGHT:
- Frames 1-2: Graceful slight dip bending knees calmly, feathered wings lifting slightly, scooping an invisible object with open hands.
- Frames 3-4: Effortless poised wind-up with one arm raised back, halo and gold-trimmed coat gleaming.
- Frames 5-6: Fluid celestial flick-throw toward the RIGHT, arm extended cleanly with open palm and radiant golden motion arc.
- Frames 7-8: Wings folding softly back into place as he returns to his serene seraphim guard facing right.
```
