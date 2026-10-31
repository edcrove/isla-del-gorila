---
name: character-skin
description: Skin texturing for the realistic MPFB characters — painting in 3D body space onto the MakeHuman skin atlas (tone, sun, freckles, beard, wrinkles, brows, lips), pore and muscle normal maps, roughness, and how it survives export to Godot. Use when skin looks plastic, flat, orange, too shiny, mottled, or lacks muscle definition, stubble, freckles or tone variation compared with the reference.
---

# Skin

Part of the realistic-character workflow.

MakeHuman skins are a 2048 diffuse atlas only: no normal or roughness maps. In
the atlas the face lies sideways, so atlas space is useless for placing
anything. Every skin pass in `tools/blender_mpfb.py` therefore works in **3D
body space**:

- `_mapa_de_posiciones(cuerpo)` stores the rest 3D position in each texel.
- `_mapa_de_vertices(cuerpo, valores)` rasterizes any per-vertex values
  (N × k) into the atlas in one pass, for example positions and normals
  together.

A pass then computes its mask in metres (distance to a bone axis, height, a
normal direction, vertex groups such as lips or ears) and changes the
diffuse pixels. Use `_posiciones()`, never `v.co`: on the MPFB body `v.co` is
the neutral base mesh, and the character's shape lives in shape keys.

## Order inside `crear()` (it matters)

`_barba` (also the tan and lip colour) → `_arrugas` → `_ceja_pintada` →
`_musculos_y_tono` → `_modelado_cara` → `_tierra_y_raspones` → `_poros`
(writes the normal map, including the muscle slope) → `_rugosidad_piel`.
Each pass reads the texture the previous one left.

For noise in body space use `_ruido_3d(P, longitudes, semilla)` (value noise
on a 3D grid): it has no seams between atlas islands. Sums of random sine
waves gave visible stripes.

## Calibrated values and what failed

| Pass | Setting | Lesson |
|---|---|---|
| Tan (`bronceado`) | multiplier on albedo, measured in Godot against the face crop | The orange skin came from the albedo tint, not from SSS. Sample both images and correct by the ratio **in linear space**: AgX compresses, so sRGB ratios barely move the result |
| Lips (`labios`) | dark rose, about (0.57, 0.45, 0.47) | MakeHuman's lip border is violet: desaturating it turns it grey. Tint it instead |
| Pores (`relieve_poros`) | 0.08 (woman), up to 0.22 | 1-px noise only. 3-px noise or strength 1.2 looks like lizard skin; 0.22 looked like orange peel in Godot close-ups |
| Muscles (`musculos_y_tono`) | `musculos` 1.7, plus `musculos_geometria` for the shape | The normal map alone is invisible under frontal light: grooves are also darkened 7 %. See character-likeness §4 |
| Sun / tone | sun on shoulders, upper back and arm tops; reddish elbows; inner arm +6 %; shoulder freckles | Limit body passes below the neck (z < 1.49 for Valentina), or they repaint the calibrated face |
| Wrinkles (`arrugas`) | grooves 0 for young characters; eye sockets 0.6; eyelid desaturation 0.8 | The female skin ships orange eyeshadow and a painted copper brow: neutralise both. Strong groove relief gives white specular lines in Godot |
| Brows (`ceja_pintada`) | full dark brow painted under the sparse brow mesh, opacity about 0.68, `arco` 0.003 | `arco` is in **metres**: 0.1 stretched the brow up to the hairline as two thin lines across the forehead. Opacity 0.75 plus an arch looked heavy and frowning |
| Face shading (`modelado_cara`) | 1.5: convex +6 %, concave −13 %, down-facing −8 %, head only (half on the neck) | From `_normales_y_pliegues`: each vertex's offset from a 40-step Laplacian-smoothed copy of the mesh, along the normal. The even MakeHuman skin made the face look flat next to the painted reference |
| Dirt and scrapes (`tierra`) | dirt 1.0, 12 scrapes on the arms | Blotches must be sparse (about a quarter of the skin): with a wide, saturated mask the arms just looked more tanned. Restrict scrapes to points near the arm bone axis (`rr` < 7 cm), or they land on the hips |
| Beard (`barba`) | per-vertex signed distance to the beard edge, strand noise smeared along the face, strand relief in the normal map | No beard asset exists: it is painted |
| Roughness (`rugosidad_piel`) | base 0.64 (woman), 0.55 (man) | 0.55 on her forehead looked like plastic under studio light |

## Godot side (`scripts/modelo_humano.gd`, `_ajustar_material`)

- Skin is made opaque with SSS (MakeHuman materials arrive alpha-blended).
- A roughness texture is exported as glTF metallicRoughness. Godot multiplies
  it by the material roughness, so that value is set to 1.0 when the texture
  exists.
- New texture files are imported with mipmaps off and uncompressed. Edit their
  `.import` files to `compress/mode=2`, `mipmaps/generate=true`, like the
  others, or they shimmer. Normal maps also need `normal_map=1`.
- A full reimport of every texture takes about 25 min. Never `git stash`
  `.import` changes casually: it invalidates the cache.

Units: every `PERSONAJES` option for a skin pass is in metres or 0–1, and the
comment next to it says which. When an artefact appears after a parameter
change, rebuild with the old value in memory (`PERSONAJES[q][...] = ...`)
before suspecting the geometry, and diff against the texture from an earlier
commit (`git show <rev>:<path>`).

## Iterating on a pass

A full rebuild takes about 100 s. To tune one albedo pass, build once without
it, keep the diffuse pixels in `bpy.app.driver_namespace`, and then restore
them and rerun only the pass for each try. A diff image of before and after
(darkening × 6) shows at a glance where a mask lands in the atlas.

## Checking

Use `.medir/brazos.tscn` (arms, shoulders, back) and `.medir/rostro.tscn`
(face) in Godot. For every pass, look at a before/after close-up, and also at
game distance: detail that only shows at 30 cm is not worth its cost.
