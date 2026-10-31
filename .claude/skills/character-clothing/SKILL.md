---
name: character-clothing
description: Clothes, gear and accessories on the realistic MPFB characters — fitting MakeHuman garments, hiding skin under them without holes or poke-through, tucking pants into boots, building straps, belts, necklaces and backpacks procedurally, tinting to the reference colours, and checking overlaps in motion. Use when skin pokes through clothes, garments show holes or dark gaps, accessories float or sink, colours do not match the reference, or a garment needs to be added or reshaped.
---

# Clothes and gear

Part of the realistic-character workflow.

## Garments (MakeHuman `.mhclo`)

- Garments are low-poly (the pants have about 180 vertices). They rely on MASK
  modifiers that hide the body underneath (`Delete.<garment>`). Let the glTF
  exporter apply them (`export_apply`); do not delete vertices by hand.
- The masks cut skin in a zigzag along body polygons, which shows holes at
  armholes. Keep the mask only at least 4 cm from garment edges
  (`_mascara_lejos_del_borde`, skin whose normal matches the fabric only).
  `_tapar_debajo_del_torso` handles the edges: it finds the nearest garment
  point (signed), and sinks a 3.5 cm band near the edges, measured along the
  fabric (Dijkstra), with the shape key `Ajuste.torso` (9 mm plus a slope).
  Exempting skin, or sinking it only 5 mm, let skin poke through while
  jogging.
- **Never cut by a threshold** (a fixed height, or a face centre). It leaves
  hanging patches or hollow dark holes in game poses. Cut per sector or bisect
  along the line. To reshape an edge, slide the garment's own vertices along
  its surface: `_escote_redondo` ray-casts onto the original garment, keeps
  the hem texture band, and snaps the boundary to the curve.
- Moved garment vertices need weights: copy them from the body with
  DATA_TRANSFER, then drop the non-bone groups (the `BONE_DEFORM` enum does
  not exist in Blender 5).
- Pants into boots: `_ajustar_canas` fits the boot shaft to the calf with ray
  casts from the calf bone axis, and the pants are tucked to the shaft radius
  for each angle. Averaging boot vertices for the shin centre lands off-axis,
  and nearest-vertex sampling left rings.
- Garment rise and length shape how long the torso reads. A low-rise cargo
  with a hip belt made the torso look long next to the reference, where the
  belt sits at the navel and a cropped top shows the midriff.
  `_subir_pantalon` (`tiro_alto`) stretches the top band upward and keeps each
  vertex's offset from the skin, using a ray from the body axis.
  `_acortar_musculosa` (`musculosa_corta`) slides the hem up over the same
  fabric and unmasks the belly skin.
- Per-angle edges: always use `_bordes_por_sector`. MakeHuman meshes are
  sparse, so some angular sectors are empty and must be interpolated. A
  default value (the max, or 0) put the front edge at the back's height. Mask
  skin against the edge of each sector, never against one global height: the
  front edge is lower than the back.
- When a garment edge moves, look for older passes that assumed the old
  layout. `_tapar_debajo_del_pantalon` used to hide the waist skin between the
  tank and the pants; with a cropped top that was the visible belly, and it
  left a dark band.
- Garments fit when they are added. Anything that changes the body's shape
  (targets, `Ajuste.musculos`) must happen **before** the clothes in `crear()`.

## Procedural gear

- Belts, holsters, straps, the watch and the backpack (`_mochila`) are
  generated in the script, following the real garment or body contour. Use
  skeleton axes as centres and ray-cast the subdivided surface
  (`_superficie`, `_contorno_rayos`): the raw garment vertices are too sparse.
- The necklace ray-casts from the neck axis against the unmasked skin
  (`BVHTree.FromPolygons` on `_posiciones`, "body" group). A fixed ellipse
  sank into the trapezius when the shoulders changed.
- Weights: backpack straps drop upper-arm and neck weights (`_sin_brazos`);
  belt and thigh straps copy the pants' weights. Laces go on `foot_*`, not
  `ball_*`, or they stick out when the foot bends.

## Colour and material

- `_tenir` keeps the garment texture's relative brightness and replaces the
  hue. Tinting happens late in `crear()`, so anything that samples garment
  colour (`_bolsillos_de_tela`) runs after it. Tinted textures have more than
  50 % black unused texels: filter them out.
- Match colours by sampling the reference and a Godot studio render at the
  same spots, then correct by the ratio in **linear** space.
- MakeHuman cargo and boot normal maps are long-streak noise: at strength 1,
  cloth looks like fur and leather like bark. Cap them at 0.15. Real relief
  comes from the PBR pack's tileable detail normal on a second UV
  (`_uv_detalle`, layer "detalle"), which Godot adds at runtime.
  `exportar()` swaps the garment's own normal back in, and
  `_verificar_exportado()` fails the export if a normal map uses
  texCoord ≠ 0.

## Checking in motion

- In Blender: `posar(quien, "Jog_Fwd_Loop", 0.25)`, then close-ups.
- In Godot: `.medir/solape.tscn -- <label>` renders both characters in idle
  and jog from 8 angles. In the front view, the character's LEFT arm is on
  image RIGHT. The window sometimes comes out at 3600×2196: crop the centre.
- A black underside that looks fine in Blender is usually the studio sky's
  dark ground colour (no bounce light), not a geometry hole.
