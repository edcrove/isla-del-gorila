---
name: realistic-character
description: End-to-end workflow for creating or revising a realistic game character in this project (MPFB/MakeHuman in Blender → glTF → Godot 4), matched to a reference sheet. Use when the user asks to make a new realistic character, to make an existing one (Valentina, Nicolás) look more like its reference, or to change its body, face, skin, hair or clothes. It is the entry point and links to the focused skills character-likeness, character-skin, character-hair, character-clothing and character-godot-check.
---

# Realistic character: from reference sheet to Godot

The characters are not modelled by hand. `tools/blender_mpfb.py` builds each
one from scratch out of a `PERSONAJES[<name>]` entry: MPFB macros and targets,
MakeHuman CC0/CC-BY assets, and procedural passes (skin painting, hair cards,
accessories). Every change goes into that script and is rebuilt with `crear()`,
never as a manual edit in Blender: a manual fix is lost on the next build.

```
- [ ] Reference prepared: views cropped, measured (character-likeness)
- [ ] PERSONAJES entry: macro, medidas, detalles, assets, passes
- [ ] Body + face matched in Blender (character-likeness)
- [ ] Skin, hair, clothes passes (character-skin / -hair / -clothing)
- [ ] crear + exportar, then Godot import and harness renders (character-godot-check)
- [ ] Overlap check in motion (solape) and the game test pass
- [ ] Before/after sheets sent to the user; memory updated with new gotchas
```

## Tools

| File | What it does |
|---|---|
| `tools/blender_mpfb.py` | `crear(quien)` builds the character (~90 s), `exportar(quien)` writes `assets/modelos/personajes_realistas/<quien>.gltf` and checks it |
| `tools/blender_control.py` | `medidas(quien)` tape measurements of the naked rest body; `ajustar_medidas(quien)` fits the `measure-*` targets; `posar(quien, accion, fraccion)` poses with a game animation; `control()`/`rostro()` fixed renders |
| `tools/blender_comparar.py` | renders in the reference sheet's views and builds side-by-side sheets; live shape-key variants for body and face |
| `tools/comparar_personaje.tscn` | the same views in Godot, with the game's materials and the Idle animation |
| `scripts/modelo_humano.gd` | runtime material fixes, animations, weapons (any new mesh name must be added to its lists) |

All Blender work runs through the Blender MCP (`mcp__blender__execute_blender_code`).
The namespace does not persist between calls, so start every call with:

```python
exec(open("/Users/crove/dev/personal/isla-del-gorila/tools/blender_comparar.py").read(), globals())
```

That loads `blender_control.py` and `blender_mpfb.py` as well. Wrap
`crear`/`exportar` in `contextlib.redirect_stdout(io.StringIO())`: they print a
lot. After `crear`, delete the stray `Icosphere` object that MPFB leaves behind.

## The loop

1. **Compare first, then change.** Render the current state in the reference's
   views and put the two side by side at the same figure height
   (`silueta` + `hoja_silueta`). Write down the differences before you change
   anything: what is wider, higher or longer, and by how much, as a fraction
   of the height.
2. **Try changes live** on shape keys (`probar`, `variantes`,
   `variantes_cara`). This takes seconds, but bones do not follow (see
   character-likeness).
3. **Put the chosen values into `PERSONAJES`**, with a comment saying why. If a
   value was tried and rejected, add a "(Con X se veía Y)" note so nobody tries
   it again.
4. **Rebuild and measure.** Run `crear`, then `medidas`; use `ajustar_medidas`
   when the targets moved the measurements.
5. **Export and check in Godot**, which is the real target. Blender EEVEE
   renders differ: different eye and skin colours, translucent cloth.
6. **Show the user before/after sheets** (reference | before | after) for
   every round.

## Rules that hold for every round

- Code and comments follow the codebase: Spanish names and comments.
  Commits, PRs and anything published go in English.
- Do not commit `.medir/` (local harnesses) or
  `assets/texturas/Isla_del_Gorila_PBR_4K/`. Commit only when the user asks.
- Use only CC0/CC-BY MakeHuman assets (several are AGPL3). Credit CC-BY
  authors in `CREDITOS.md`.
- Disk: renders are 2–3 MB each and the disk has filled up before, which made
  Blender write broken exports (grey skin in Godot). Crop and delete full-size
  renders, and check `df -h` when a save fails.
- Read `AUDITORIA_VISUAL.md` before visual work, and verify each of its points
  before acting on it.
