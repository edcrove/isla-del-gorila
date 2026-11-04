---
name: character-likeness
description: Match a realistic MPFB character's body proportions, muscle shape and face to a reference image (concept sheet, body reference, face crop). Use when the user says the character does not look like the reference, asks to fix proportions, body shape, muscles, head size or facial features, or provides a new body or face reference. Covers measuring the reference, choosing MPFB macros and targets, fitting measurements with ajustar_medidas, live shape-key variants, and geometric muscles.
---

# Body and face likeness

Part of the realistic-character workflow. Read that skill first for the tools and the loop.

## 1. Measure the reference, not your impression of it

- Put the reference figure and a render of ours side by side, **scaled to the
  same total figure height** (hair top to sole), and compare levels and widths
  as fractions of that height. Use `hoja_silueta` from
  `tools/blender_comparar.py`, or `figura`/`fila` for any crop. Draw lines
  every 5 % of the height.
- Use the straight views for width (ESPALDA, FRENTE when it is not rotated)
  and the profile (LADO) for depth: bust projection, belly, glutes, back
  curve. A 3/4 FRENTE understates widths by cos(angle).
- Convert a width into a circumference with the ellipse perimeter (Ramanujan),
  taking a depth from the profile. For example, a waist 0.14 of a 1.78 m
  figure = 25 cm wide → about 66 cm round.
- Body parts hidden under clothes come from a body reference if the user has
  one. On 2026-10-31 the bikini sheet was the source for bust, glutes, thighs,
  arms and abs, and the clothed sheet for the waist.
- Concept art is often stylised. The Valentina sheet has a head about 6 % larger
  relative to height than a realistic one. Ask yourself whether to copy that,
  and say what you chose.
- Pixel-level automatic segmentation of a painted sheet does not work: the
  background is a gradient and neighbouring figures overlap. Measure by eye on
  zoomed crops with a grid instead.

## 2. Macros set the body type, targets fine-tune it

Macros live in `PERSONAJES[q]["macro"]`. Targets live in `PERSONAJES[q]["detalles"]`
(file names under `.../mpfb/data/targets/<category>/`, values 0–1).

| Want | Use | Note |
|---|---|---|
| Lean and defined ("fibrosa") | lower `weight`, higher `muscle` | Valentina: weight 0.44, muscle 0.85. Weight 0.52 / muscle 0.68 looked solid and wide |
| High, round bust | `firmness` 1.0, `breast-trans-up` 0.8, `breast-volume-vert-up` 0.4 | firmness 0.5 sags. Do not push `cupsize` against a `measure-bust-circ-decr`, because they fight |
| Flat belly | `stomach-pregnant-decr` 1.0 | |
| V-shaped back, narrow waist | `torso-vshape-incr` ≤ 0.4 | 0.8 together with shoulder muscle made a shoulder-pad step when the arms come down |
| Round glutes | `buttocks-volume-incr` 1.0, `pelvis-tone-incr` 0.6 | |
| Visible arm muscle | `*-upperarm-fat-decr`/`*-lowerarm-fat-decr` 1.0 + `*-upperarm-muscle-incr` 1.0 | fat-decr is what makes the muscle read. `*-upperarm-shoulder-muscle-incr` ≤ 0.5 |
| Long, slender neck | `measure-neck-height-incr` 0.5, `neck-scale-horiz-decr` 0.3, `measure-neck-circ-decr` 0.3 | |
| Bigger or smaller head | `head-scale-vert/horiz/depth-incr` together | vertical alone makes the face long and gaunt |
| Shorter, wider face | `head-scale-vert` down, `head-scale-horiz` up, `forehead-scale-vert-decr`, `nose-scale-vert-decr`, `chin-width-incr`, `chin-bones-incr` | |
| Almond eyes, heavy lid | `*-eye-eyefold-down` 0.45, `*-eye-height2-decr` 0.55, `*-eye-scale-incr` 0.35, `*-eye-corner1-up` 0.6 (outer corner up) | eye-scale 0.5 gives a staring look; 0.2 plus eyefold 0.6 made small, droopy, sad eyes |
| Brows | `eyebrows-trans-down` 0.6, `eyebrows-angle-down` 0.3 once the lid is heavy | `angle-up` reads worried; `angle-down` read angry only while the eyes were wide open |
| Defined, adult face | `head-fat-decr` 0.45–0.8, `chin-bones-incr` 0.6–0.9, lips ≤ 0.45 volume | fat cheeks and lips at 0.7–0.8 looked childish and swollen. With a narrow, lean face, `cheek-volume` 0.25 keeps it from looking bony and masculine |
| Narrower face | `head-scale-horiz-decr` 0.25, `cheek-bones` ≤ 0.6, `nose-scale-horiz-decr` 0.2, `mouth-scale-horiz` ≤ 0.25 | `head-scale-horiz-incr` read wide and flat from the front |
| Face (current Valentina) | see the commented block in `PERSONAJES["valentina"]["detalles"]` | Chosen from a parallel search (§7): `head-age-decr` 0.7 and `head-invertedtriangular` 0.3 for the shape, no `cheek-bones`, larger and more open eyes, thin upper lip with a marked bow |
| Head pitch | `head-angle-in` 0.5 | The MakeHuman head looks about 9° higher than the sheet (ear–nasion line), so the face slants: forehead back, chin forward. At 1.0 she looked down from the front |
| Lower face (fitted) | `chin-prominent-incr` 0.7, `chin-prognathism-decr` 0.2, `chin-height-decr` 0.4, `chin-width-decr` 0.3, `mouth-scale-horiz-decr` 0.4, `mouth-trans-backward` 0.2, `head-fat-decr` 1.0 | Fitted with `ajustar_perfil`. Prognathism and prominent at 1.0 (chosen by eye to "bring the jaw forward") pushed the chin 2 cm past the reference and made the jaw square |

Face targets are subtle: 0.1–0.2 cannot be seen in a 420 px render, and useful
values are 0.3–0.8. When two variants look the same, make the step bigger
before you conclude that the target does nothing.

## 3. Fit the measurements with `ajustar_medidas`

`PERSONAJES[q]["medidas"]` holds the target centimetres. `medidas(q)` measures
the naked rest body: height, biacromial, crotch height, bust, underbust,
waist, hips, thigh, calf and upper arm.

`ajustar_medidas(q)` (in `blender_control.py`) fits the signed `measure-*`
targets by damped least squares. It rebuilds the body alone with its rig
(`_solo_cuerpo`, ~2.5 s) for each probe and needs 30–120 s. It returns the
`measure-*` values to paste into `detalles`.

- **Always fit after any change** to macros or shape targets. Muscle, vshape
  and neck targets move the tape measurements, and the shoulder width depends
  on the bones.
- **Never fit the underbust.** The detected fold jumps when the bust shape
  changes, so the measurement is discontinuous and the fit diverges. It is
  left out of `TARGETS_DE_MEDIDAS`.
- **Bust, underbust and waist are coupled, and each `-incr`/`-decr` pair is
  nonlinear at zero.** If the fit oscillates, zero those targets and fit again
  (the step is damped: it halves until the error drops).
- **A target saturated at ±1 means the macros disagree with the goal.**
  Change the macro or soften the other targets instead. A saturated
  `measure-shoulder-dist-decr` gave a boxy torso.
- **Fix the height last** with the `height` macro (about +0.015 = +2.2 cm).
  Longer necks and heads add height.
- **Live edits (`probar`) do not move the bones.** In a pose, the arms come
  loose from the shoulders, and biacromial and arm measurements stay stale.
  Live editing is for looking at shape and comparing variants. Measure after
  a rebuild.

## 4. Muscles in the geometry, not only in the texture

MPFB bodies are smooth tubes. `_relieve_muscular(Q, huesos)` in
`blender_mpfb.py` defines muscles as bumps in each bone's (t, phi)
coordinates (`_bulto`): deltoid, biceps, both triceps heads, forearm groups,
plus `_abdomen` (rectus columns, linea alba, three tendinous lines above the
navel, linea semilunaris, obliques). The same field feeds three places:

- `_musculos_en_la_malla` → shape key `Ajuste.musculos`, which pushes along the
  normal. It runs right after the rig and before clothes, so garments fit over
  it. Its strength is `PERSONAJES[q]["musculos_geometria"]` (3.0 for
  Valentina, about 6–13 mm at the peaks). Abs get only 0.35 of that, because
  more printed through the tank top.
- `_musculos_y_tono` → the slope goes into the skin normal map (`_poros`), and
  the grooves are darkened 7 % in albedo.
- Add a muscle by adding a `_bulto` term. The coordinates are `t` along the
  bone (0 head, 1 tail) and `phi` around it (0 front, 90 outside, 180 back).
  Check it in a close-up (`variantes`/`primer_plano`) with the shape key at 0
  and at 1.

## 5. Pose is not shape

Before blaming the body for a silhouette difference, check the pose. Quaternius'
Idle opens the upper arms about 20°, leaving a gap between arm and torso that
reads as wide shoulders and thin arms. `scripts/brazos_al_costado.gd`
(`BrazosAlCostado`) lowers the upper arms 13° in the frontal plane, only while
`quieto`. Measure hand distance to the body against the sheet first: the hands
were already right, so the forearms are left alone.

## 6. Fit the face to landmarks, not by eye

Judging a face by eye went wrong twice: "jaw forward" overshot by 2 cm, and
the face still read long. Measure instead (`tools/blender_comparar.py`):

- `perfil_cara(q)` ray-casts the midline profile of the rest mesh.
  `comparar_perfil(q, inclinacion_max)` compares it with hand-read points of
  the sheet's LADO head (`REFERENCIAS[q]["perfil"]`), scaled to the same
  nasion–chin height. With a free tilt it tells head pitch apart from shape.
- `comparar_rostro(q)` projects the eyes, nose tip, mouth corners, chin and the
  far-side jaw contour into the ROSTRO crop, aligned on the eyes, searching
  the camera yaw and height. `superponer_rostro` renders the same alignment as
  a 50 % overlay with our hairless outline drawn in cyan: the fastest way to
  see what is off.
- `ajustar_perfil(q, pares, inicio)` fits signed target pairs to both by
  damped least squares, live, in 1–3 min. Fix the camera during the fit (a
  grid-searched camera makes the error jump and the fit stall), and use
  `_posiciones_np` and cached vertex groups, or one try takes 5 s instead of 1.
- Read the reference points zoomed with a grid (3–6×), and expect ±2 mm of
  reading noise on a 135 px head. Do not chase residuals below that, and
  drop points the fit cannot reach without wrecking others (the subnasal
  point stayed at +7 mm in every fit).
- Pitch and shape are confounded in a 3/4 view: a shorter lower face and a
  head tilted down project alike. Pin pitch from the profile (ear–nasion
  line) and check the front view for a downward gaze.
- Our points must be the same feature as the reference points. Reference eyes
  are visible iris centres, so ours are the cornea apex: the front of the
  body's `helper-*-eye` group, which follows targets live. The `joint-*-eye`
  centroid sits 16.5 mm behind it, and in a 3/4 view that moved the eyes
  10–15 px, scaling everything below by 4.5 %. Mouth corners are base-mesh
  vertex 527 and its mirror; the edge of the `lips` group is a skin ring
  4 mm outside. Both biases were found on 2026-11-04. Earlier fits (both
  Valentina rounds) compensated them, for example with eye-trans-out.
- Read the reference edges by computing them, not by eye: per row, find where
  the colour crosses midway between skin and background. Under a beard, move
  the points inward by the beard thickness (~3.5 mm) when ours is painted.
  Drop a point that lands in a shadow (Nicolás' subnasal fell in the nostril
  shadow, 13 mm deep).
- Check the measuring code on each new character: Nicolás' longer face made
  the 9–13.5 cm chin window catch the lower lip
  (`REFERENCIAS[q]["ventana_menton"]`).
- Pitch first, and decide whether it is pose or shape. Nicolás started at
  15 mm, mostly because his head in the LADO view is pitched ~11° down: the
  ear sits 2 cm higher relative to the nasion than ours, so the whole head is
  tilted, which is pose. `head-angle-in` rotates only the face (the ears
  stay). At 0.9 the profile matched, but in Godot he looked at the floor;
  levelling the eyeballs did not help, because the whole face pointed down.
  When it is pose, give the profile a free tilt
  (`REFERENCIAS[q]["inclinacion_perfil"]`) and fit only the shape: without
  head-angle he scored 3.0 mm, better than 3.4 with it.
- Fits push targets to extremes (upper-lip volume 1.0, mouth width −0.93).
  Look at every fitted variant, cap targets known to look bad, and prefer a
  moderate variant with slightly more error.

## 7. Parallel search with agents

When the user asks to try several approaches at once, give each agent its
own headless Blender and its own project root, and judge them all the same
way:

- `ISLA_RAIZ=<root> blender -b --python tools/blender_juez.py -- cambios.json out/`
  builds with target changes and writes `puntaje.json` (profile and ROSTRO
  error combined in mm), `hoja.png` and `superpuesta.png`. Headless Blender
  does not enable MPFB by itself; the judge does it without saving prefs.
- `crear()` writes textures under `ISLA_RAIZ`. Give each agent a root with a
  copy of `assets/modelos/personajes_realistas` and symlinks to
  `arte-concepto` and `assets/texturas`. Never let agents use the live
  Blender (MCP) or Godot, or edit the repo.
- 3 agents fit in 16 GB next to the live Blender. Give them distinct
  strategies; on 2026-10-31 these were head shape (4.08 mm), features and
  expression (4.17 mm) and broad numeric fitting (4.56 mm, the worst), from
  4.77 mm. Shape and features touch different targets, so combining the two
  best gave 3.83 mm and looked better than either. Always look at the
  results: one agent's eyes scored well but looked doll-like.
- Check the landmarks before a second round. On 2026-11-01 one agent found
  profile points read off the hair or shadow instead of the skin edge; once
  they were re-read on the skin edge, the ranking flipped. The skull-shape
  winner (3.76 mm with the old points) fell to 3.43, and the local numeric
  fit won (3.02 from 3.25). Re-judge every candidate after fixing points.
- Options that are not targets (the painted brow, head scale) go in the
  changes file as `"@<option>"` keys; the judge sets them on the character.
- Take each part of a combination on its own. The painted brows helped, but
  the same agent's eyelid and brow-angle targets moved the nasion and cost
  0.17 mm in profile. Final: local fit + painted brows + cheek-bones-decr
  0.15, 3.01 mm.
- Nicolás (2026-11-04): two agents, one for pitch, skull and jaw and one for
  features, plus a local fit, took him from 14.6 to 3.4 mm. Ask agents to
  report measurement doubts with evidence: that is how the two biases above
  surfaced. To moderate a fit, average it with the previous values. A
  target the earlier set did not list still had its value in `detalles`,
  so average against that value, not against the fit.
- Under a real beard the reference silhouette includes it, but a painted
  beard has no volume. Keep the chin a little fuller than the skin points ask
  for.
- Three headless Blenders plus the live one pushed the load to 250 on 10
  cores. Two judges at a time are enough. An agent that dies from a network
  error (ENOTFOUND) keeps its context: resume it with SendMessage.

## 8. Face checks

- Compare against the reference's face crop in the same view. The ROSTRO crop
  is a 3/4 with the face turned to image right, which is `VISTAS_ROSTRO["tres_cuartos"]`.
- Frame faces large enough to judge: `variantes_cara(..., distancia=0.7)`
  fills the frame. At the old 0.9 m, four variants looked the same.
- `variantes_cara` re-fits eyes, brows, lashes and the base hair after each
  shape change (`ClothesService.fit_clothes_to_human`). Without it, the eyes
  float.
- Check the jaw in **profile** against the reference's LADO view, with the
  hair hidden (`hide_render` on the hair objects): strands cover the jaw
  line. Crop the sheet's profile head as the reference image.
- Compare variants side by side at a large size before judging: at
  thumbnail size a jaw-drop of 0.8 looked like no change.
- Expression matters as much as shape: brow angle and eyelid height change
  the read (angry, worried, surprised) more than jaw width does.
- Godot (`.medir/rostro.tscn` or `tools/comparar_personaje.tscn`) is the final
  check: the Blender eye and skin materials differ.
