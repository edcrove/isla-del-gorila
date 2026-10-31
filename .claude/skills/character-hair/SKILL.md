---
name: character-hair
description: Hair for the realistic MPFB characters — hair cards generated from scripts over a MakeHuman base cap, the strand atlas baked from Blender curves, ponytails, hairline and nape fades, and Godot alpha/shadow settings. Use when hair looks like ribbons, grey or translucent rectangles, spiky, bald at the hairline, has a hard dark edge, or does not match the reference hairstyle.
---

# Hair

Part of the realistic-character workflow.

## How it is built (`tools/blender_mpfb.py`)

- **Base cap.** A MakeHuman hair asset (`PERSONAJES[q]["pelo"]`, for example
  `ponytail01`) is fitted to the head. It gives the dark mass and the scalp
  coverage.
- **Card batches.** `PERSONAJES[q]["pelo_tarjetas"]` is a list of batches.
  Each batch has roots picked on the cap (`filtro`: `_raices_sienes`,
  `_raices_raya`, `_raices_nuca`...) and a direction function (`peinado`:
  `_peinado_recogido`, `_peinado_cortina`, `_peinado_mechones`...), plus count,
  length, width, wave, volume, clinging, seed and the clumps of the atlas it
  uses. A `peinado` may return a third value, a per-zone volume factor: low on
  top/front (otherwise a pompadour), high on the sides for width.
- **Atlas.** `_hornear_atlas_pelo()` renders real Blender hair curves (clumps,
  sub-clumps, flyaways, dark root to light tip) ortho in Cycles in about 20 s.
  Keep transparent margins on each strip: full-width strips showed the card
  rectangles. Keep tip contrast moderate: high contrast plus sheen looked grey.
- **Ponytail.** `_cola_de_caballo` runs before the other batches, deletes the
  asset's own tail islands (`_sacar_cola_base`) and builds locks that all start
  at the tie. Each lock gets its own angle, length, wave phase and tip spread.
  The path goes back, then down with gravity, and collides with the body,
  clothes and gear (`_bvh_del_cuerpo`). Cards rooted on the old tail's surface
  read as a flat, narrow ribbon.
- **Nape.** The cap ends in a hard edge. `_borde_suave` writes the alpha into a
  colour attribute (`borde_pelo`, exported with
  `export_vertex_color="NAME"`), and Godot uses it through
  `vertex_color_use_as_albedo`, which multiplies alpha too. A "nuca" batch,
  combed up to the tie, covers the edge. The cap has only about 1,000 vertices,
  so the fade is coarse.

## Godot (`scripts/modelo_humano.gd`)

- **Every new card mesh name must be added** to the card material list and to
  the cast-shadow-OFF list. Card-on-card shadows drew dark streaks on the crown.
- Hair specular stays low (about ≤ 0.2). Above that, cards facing the sky
  reflect it and brown hair turns grey or silver.
- Thin strands over skin (face locks, fringe) use `ALPHA_DEPTH_PRE_PASS`.
  Alpha hash renders them as dotted speckle, and alpha scissor makes cards
  read as solid ribbons.

## Failures already seen

| Symptom | Cause | Fix |
|---|---|---|
| Translucent grey rectangles | the atlas alpha was too soft after downscaling (1 % opaque) | contrast boost, fade at the roots, crop between strands |
| Darker stripe along the part | a dead-straight part shows the darker base cap | shift the part and add a fringe batch from it |
| Spiky tips on top | short cards pointing backwards | send the top cards to the tie, with length bounded by the distance to it |
| Strands over the eyes | `cortu_short_messy_hair` asset | rejected; it also has an object-space normal map |
| Hard "V" at the nape | the cap edge, with no cards rooted there | `_borde_suave` + "nuca" batch |

## Checking

Use `.medir/cola.tscn` in Godot (views: atras, atras34, perfil, nuca;
`PRUEBA=sin_<mesh>` hides one mesh to find which one causes an artefact) and
`.medir/rostro.tscn` for the hairline and face locks.
