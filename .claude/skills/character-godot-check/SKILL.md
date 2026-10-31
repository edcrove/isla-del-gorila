---
name: character-godot-check
description: Export a realistic character from Blender and verify it in Godot 4 for this project — reimport, render harness scenes (reference views, face, arms, hair, overlaps), compare with the reference, and run the game test. Use after any change to tools/blender_mpfb.py or a character's PERSONAJES entry, when the user asks to see the character in Godot or in the game, or when the exported model looks different from Blender (grey skin, missing textures, shimmering, hangs).
---

# Export and check in Godot

Part of the realistic-character workflow. Godot is the real target: Blender
EEVEE renders differ in eyes, skin colour and cloth translucency.

## Export

```python
exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_comparar.py").read(), globals())
with contextlib.redirect_stdout(io.StringIO()):
    crear("valentina")
bpy.data.objects.remove(bpy.data.objects["Icosphere"])
medidas("valentina")
exportar("valentina")  # prints "<n> mallas, <m> materiales, ... triángulos"; fails on a bad export
```

## Import, then one Godot at a time

```bash
cd /Users/crove/dev/personal/isla-del-gorila
perl -e 'alarm 900; exec @ARGV' godot --headless --path . --import > /dev/null 2>&1
```

- macOS has no `timeout`: wrap every Godot run in `perl -e 'alarm N; exec @ARGV' ...`.
- **Never run two Godot instances at once** right after a new glTF or texture
  import: both hang silently for over 10 minutes. Import first, then run one
  scene at a time. A chain of several scenes can go in one background shell.
- Long chains (import plus several scenes) can exceed the 10-minute foreground
  limit: use a background command.

## Harness scenes

| Scene | Shows | Output |
|---|---|---|
| `tools/comparar_personaje.tscn` (tracked) | `QUIEN=nena\|varon ETIQUETA=x SALIDA=dir`: FRENTE, LADO, ESPALDA, 3/4 in Idle, no weapon, matching the reference sheet's views | `<quien>_<etiqueta>_<vista>.png` |
| `.medir/rostro.tscn` | face: front, 3/4 (ROSTRO crop), turn, profile; `PRUEBA` material variants, `NATIVO` render scale 1 | scratchpad `caras/` |
| `.medir/brazos.tscn` | arms, shoulders, back at close range | scratchpad `piel/` |
| `.medir/cola.tscn` | hair from behind and the nape; `PRUEBA=sin_<mesh>` | scratchpad `cola/` |
| `.medir/solape.tscn -- <label>` | both characters, idle and jog, 8 angles: clothing overlaps | scratchpad `solape/` |
| `pruebas/prueba_juego.tscn` (headless) | game smoke test: must end with `=== TODO OK ===` | stdout |

`.medir/` is local and not committed. If it is missing, rebuild the scene you
need from `tools/comparar_personaje.gd`: same lights (`ModeloHumano.luces_de_estudio`),
a telephoto camera, `ModeloHumano.new().armar(quien)`, and `save_png` after
two `frame_post_draw`.

**Window size.** The window sometimes comes out at 3600×2196 instead of the
requested size. Crop by the real image size: `sips -c <h> <w>` around the
centre, and only when the image is larger than requested. Padding a 900 px
render to 2196 leaves a tiny face in a black frame. Then downscale (`sips -Z`)
and delete the full-size file (2–3 MB each).

## Comparing

- Use `tools/blender_comparar.py` inside Blender to build sheets: `leer`,
  `figura` (crop and scale to equal figure height), `fila`, `columna` and
  `escribir`. There is no PIL. Typical sheet: reference | before | after for
  each view, with level lines.
- Colour checks: sample matching spots in the reference and the render, and
  compare in linear space.
- Show the sheets to the user every round (SendUserFile).

## When the export looks wrong

| Symptom | Cause |
|---|---|
| Grey skin, missing textures | the disk filled up while Blender saved; check `df -h` and look for "cannot save" |
| Shimmering textures | the `.import` has mipmaps off; set them on, compressed |
| Upper arms collapse in game poses | the `fix_silhouette` retarget option is missing in the `.import` |
| Feet point backwards / legs cross | `fix_silhouette` must exclude only the foot and toe bones |
| A new mesh shows black, shadowed or opaque | its name is not in the lists in `modelo_humano.gd` |
| IK or modifier effects missing from `get_bone_global_pose()` | Godot 4.7 restores poses after modifiers; only the render shows them |
