# Realistic human skin for real-time characters (MPFB 2 -> glTF -> Godot 4)

Research date: 2026-10-26. Scope: texture maps and values, Godot 4 material support, skin texture sources and licenses, transferring detail onto the MPFB/MakeHuman UV layout, procedural detail, MPFB skin specifics.

## 1. Which maps make real-time skin look real, typical values, and how Godot 4 supports them

### Takeaway
Realistic real-time skin comes mostly from roughness and specular varying across the face (T-zone oily, pores and cavities dull), plus cavity/AO, a tiling micro-normal, and subsurface scattering. Godot 4's StandardMaterial3D covers SSS with skin mode, transmittance, back lighting, rim, clearcoat, AO and a detail layer. Its detail layer only takes albedo and normal, though, and it has one specular scalar, so painted specular, cavity-driven specular or tiling micro-roughness need a custom shader. Two open-source Godot 4 skin shader projects exist and are worth studying.

### Cited Findings
**Maps and values from real-time references**
- GPU Gems 3 (NVIDIA, d'Eon & Luebke) uses an unpolarized dielectric Fresnel with F0 = 0.028 for skin specular, on a Kelemen/Szirmay-Kalos style Beckmann lobe — [GPU Gems 3 ch.14](https://developer.nvidia.com/gpugems/gpugems3/part-iii-rendering/chapter-14-advanced-techniques-realistic-real-time-skin)
- Same chapter: Weyrich et al. measured roughness `m` and intensity `rho_s` for ten face regions across 149 faces. "Their data can be easily painted onto a face using a low-resolution two-channel map that specifies m and rho_s for each facial region." In practice that is a low-res per-zone roughness/specular map — [GPU Gems 3 ch.14](https://developer.nvidia.com/gpugems/gpugems3/part-iii-rendering/chapter-14-advanced-techniques-realistic-real-time-skin)
- Same chapter: multilayer skin diffusion profiles needed six Gaussians to match the Donner & Jensen 2005 three-layer model. Red light diffuses about 16 mm, far wider than green or blue, which is why "skin mode" in engines boosts red scattering — [GPU Gems 3 ch.14](https://developer.nvidia.com/gpugems/gpugems3/part-iii-rendering/chapter-14-advanced-techniques-realistic-real-time-skin)
- Saurabh Jethani's UE4 skin breakdown lists these maps:
  - Primary: Albedo, Cavity, AO, Normal, Roughness.
  - Secondary: MicroNormal, Normal weight, detail tileables (normal and cavity) with per-zone masks, roughness tileables.
  - Optional: Specular, Translucency, Height.
  - Values: subsurface scatter radius 0.95 for a real-sized head, specular default 0.5.
  - Quote: "Adding a cavity map helps remove specular reflections inside pores non-destructively."
  - [Texturing XYZ article](https://texturing.xyz/pages/saurabh-jethani-creating-realistic-skin-in-ue4)
- Isac Stahl's UE skin shader "puts great emphasis on ... tiling details. Tiling detail normal maps and tiling detail cavity texture maps are used" — [ArtStation](https://isacstahl.artstation.com/projects/zOqlq6)
- Reallusion's Digital Human shader exposes "Micro Roughness Scale" (example −0.050) on top of the base roughness. That is a separate micro-roughness term — [iClone 8 manual](https://manual.reallusion.com/iClone-8/Content/ENU/8.0/41-Digital-Human-Shader/Skin/Roughness.htm)
- RoboPoets' Godot skin shader describes specular as stronger where skin is stretched and absent in pores and wrinkles. Subsurface is strongest around the eyes, ears, nose and lips. Transmission covers thin areas (ears, nose) — [RoboPoets/digital_human](https://github.com/RoboPoets/digital_human)

**Godot 4 StandardMaterial3D (BaseMaterial3D) support**
- SSS is Forward+ only (not Mobile or Compatibility). The docs say it "is useful to create realistic skin, marble, colored liquids" — [Godot docs: StandardMaterial3D](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)
- SSS properties and defaults — [BaseMaterial3D class ref](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html):
  - `subsurf_scatter_enabled` false, `subsurf_scatter_strength` 0.0
  - `subsurf_scatter_skin_mode` false ("Enables the skin mode for subsurface scattering")
  - `subsurf_scatter_texture` (strength map)
  - `subsurf_scatter_transmittance_enabled` false, `_color` (1,1,1,1), `_depth` 0.1, `_boost` 0.0, `_texture`
- Shader equivalents — [Godot spatial shader ref](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html):
  - `render_mode sss_mode_skin`: "optimizes visuals for human skin, e.g. boosted red channel"
  - `SSS_STRENGTH`, `SSS_TRANSMITTANCE_COLOR`
  - `SSS_TRANSMITTANCE_DEPTH`: "Higher values allow the effect to reach deeper into the object"
  - `SSS_TRANSMITTANCE_BOOST`
- Godot 4.0 rebuilt SSS with a new scattering model and added transmittance, so light from behind can come through — [Godot Vulkan progress report 7](https://godotengine.org/article/vulkan-progress-report-7)
- Back lighting carries light from the lit side to the dark side, useful for ears. `backlight` is a color, default (0,0,0) — [StandardMaterial3D docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html), [class ref](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html)
- Rim simulates light scattering from micro-fur and depends on scene light ("no light means no rim"). Its size depends on roughness. `rim_tint` runs from 0 (light color) to 1 (albedo), and "Using intermediate values generally works best." Defaults are `rim` 1.0 and `rim_tint` 0.5 when enabled — [docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html), [class ref](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html)
- Specular is a scalar `metallic_specular`, default 0.5. It is "not energy-conserving", and the docs advise to "leave it at 0.5". In shaders, `SPECULAR` "(not physically accurate to change). Defaults to 0.5. 0.0 disables reflections" — [docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html), [spatial shader ref](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html)
- `roughness_texture_channel` defaults to Red. The roughness texture can be read from any channel — [class ref](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html)
- Clearcoat adds "a smaller specular blob on top", with `clearcoat` strength default 1.0. In shaders it is `CLEARCOAT` / `CLEARCOAT_GLOSS` — [docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html), [spatial shader ref](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html)
- The detail layer is a secondary albedo and normal blended through a mask ("White is for the detail textures"). Blend modes are Mix/Add/Sub/Mul, and it can use UV2 (`detail_uv_layer`) or triplanar. The detail normal works even when the main normal map is off. There is no detail roughness slot — [docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html), [class ref](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html)
- UV1/UV2 can be scaled and offset for repeating textures, which is what lets a micro-normal tile — [docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)
- Normal maps use only R and G and must be OpenGL-style (Y+), so DirectX maps need Y flipped. `normal_scale` defaults to 1.0 — [docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html), [class ref](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html)
- AO: `ao_light_affect` defaults to 0.0 ("If 0, ambient occlusion only affects ambient light"), and `ao_texture_channel` is selectable. The shader `AO_LIGHT_AFFECT` range is 0–1 — [class ref](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html), [spatial shader ref](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html)
- Heightmap/parallax exists (`heightmap_enabled`, `heightmap_deep_parallax`) — [class ref](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html)

**Custom Godot 4 skin shaders**
- **MatMADNESS "Human Shaders"**
  - Contents: skin, eye and eye-wetness shaders, sample models and a viewer.
  - Engine: Godot 4.5+, "probably works on 4.4".
  - License: shaders under MIT and CC BY 4.0. The bundled sample heads are licensed separately (Lee Perry-Smith head CC BY 3.0; Digital Emily 2 "not clearly stated").
  - Status: "work in progress and not actively maintained".
  - [GitHub matmadness/HumanShaders](https://github.com/matmadness/HumanShaders), [Digital Production article](https://digitalproduction.com/2025/09/23/skin-deep-code-clean-free-human-shaders-for-godot-yes-godot-not-unreal/), [itch.io](https://matmadness.itch.io/godot-human-shaders)
- **RoboPoets "digital_human"**
  - Godot 4 skin and eye shaders. Maps: Albedo, Normal, Roughness, Specular, Subsurface, Transmission.
  - Roughness can be derived from the normal map on import, or an artist roughness map can be used instead.
  - Features: adjustable skin tone, tattoos, make-up (own normal/PBR masks), animatable wrinkles.
  - License: MIT code, CC0 art. 43 commits, no releases.
  - [GitHub RoboPoets/digital_human](https://github.com/RoboPoets/digital_human)
- godotshaders.com has a "Performant SSS approximation" shader with a per-material factor uniform. It is a cheap fake, not a skin-specific shader — [godotshaders.com](https://godotshaders.com/shader/performant-sss-sub-surface-scattering-approximation/)
- An old Godot forum thread says there was no SSS color control. That predates the Godot 4 rewrite, which added transmittance color — [Godot forums 22001](https://godotforums.org/d/22001-subsurface-scattering-color), [spatial shader ref](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html)

### Inferences
- **Map set for this project** (2K head, glTF to Godot):
  - albedo, with no baked lighting
  - normal (pores and wrinkles)
  - roughness map packed with zones: T-zone/nose/forehead lower (oily, sweaty), cheeks higher, pores/cavities highest
  - cavity
  - AO
  - SSS strength map (ears, nose, lips, eyelids higher)
  - transmittance (ears, nostrils)
- The values above give a starting point. F0 0.028 sits close to Godot's default specular 0.5, which is about 0.04 F0 in the usual Filament-style mapping (inference, not verified in Godot source), so leaving 0.5 is reasonable. GPU Gems and the breakdowns don't give one roughness number; artists commonly use roughly 0.35–0.6 base. Treat that range as unverified and tune by eye.
- **Tanned, sweaty look:** lower roughness on the T-zone, cheekbones and upper lip via the roughness map. Optionally add a weak clearcoat (low strength, high gloss) masked to sweaty areas. Plain StandardMaterial3D cannot mask clearcoat by texture (only the `clearcoat` scalar and gloss), so sweat masking needs a custom shader that writes `CLEARCOAT` from a texture.
- **Micro detail:** Godot's built-in detail layer can carry a tiling micro-normal (UV1 scaled ×20–40, or UV2) masked to the face. A tiling micro-roughness and cavity-driven specular dampening, which pros use, require a ShaderMaterial. Converting the StandardMaterial3D to a ShaderMaterial in the editor gives an editable base.
- **glTF limits:** standard glTF 2.0 carries base color, metallicRoughness (roughness in G, metal in B per the glTF spec), normal, occlusion and emissive. SSS, transmittance, back lighting, rim and the detail layer are not carried. They have to be set in Godot after import (import script, material override or saved .tres). That matches the project memory note about Godot material modifiers.
- Freckles and tan belong in the albedo (painted, delit). Blood-flow or redness is usually an albedo overlay or a mask in a custom shader. Godot has no built-in redness map.

### Gaps
- Godot project settings for SSS quality and scale weren't verified. Under `rendering/environment/subsurface_scattering/` there are, from memory, quality, scale and depth-scale settings with small defaults (about 0.05 and 0.01). Searches did not surface the doc entry, so verify in the editor with Advanced Settings.
- No measured per-region roughness numbers were retrieved; Weyrich et al. 2006 has the table but was not fetched.
- No Godot-specific benchmark of SSS cost or recommended `subsurf_scatter_strength` for a head was found. Tune visually; start around 0.3–0.6 with skin mode on (unverified).
- No details were found on HumanShaders' exact parameters (README lists features only).

## 2. Scan-based and free skin texture sources and their licenses

### Takeaway
For an open-source or freely redistributed game, the only clearly safe sources found are MakeHuman's own CC0 skins and community CC0 skin packs, plus assets under CC0 or CC-BY such as RoboPoets' art (CC0) and the Lee Perry-Smith head (CC BY 3.0, attribution required). Commercial scan vendors (3D Scan Store, Texturing XYZ) allow use in a sold game under a paid commercial license but forbid redistributing raw maps. 3D Scan Store explicitly forbids open-source release and commercial use of its free giveaway scans.

### Cited Findings
- **MakeHuman system skins:** every skin in `makehuman_system_assets` (young/middleage/old × african/asian/caucasian × male/female, plus specials) is listed as CC0 — [MakeHuman system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html)
- **MakeHuman 2023 skin packs:** the 2023-05-20 release added "New CC0 skins packs with natural female, natural male and non-natural skins" — [MakeHuman Asset Packs](https://static.makehumancommunity.org/assets/assetpacks.html)
- **3D Scan Store (Ten24) license** — [3D Scan Store T&C](https://www.3dscanstore.com/terms-and-conditions-licensing):
  - Personal license: non-commercial only.
  - Business R&D license: no for-sale product.
  - Business Commercial Single Project license: allows "Integration of scans into a SINGLE for sale commercial project such as video games", with one license per project.
  - Never permitted:
    - distributing the scans or textures "by itself" or as "material / texture packs"
    - "Release the 3D models or scans or derivative products under Open Source Licences"
    - "Use commercially or for profit a free download or giveaway product without expressed permission"
    - AI training sets
- **Texturing XYZ license:** "Materials may only be incorporated into permitted end products ... such as video games, films". The Business Commercial license excludes "Resale of the raw Materials; Redistribution of the raw Materials". Prohibited without written permission: distributing Materials "in an unmodified form" or where the product "is itself primarily a material, texture, scan". Only an excerpt was retrieved; tier prices and an open-source clause were not seen — [Texturing XYZ T&C](https://texturing.xyz/pages/terms-of-service)
- **Lee Perry-Smith head (Infinite Realities):** CC BY 3.0 Unported, as stated in the HumanShaders README — [HumanShaders](https://github.com/matmadness/HumanShaders)
- **Digital Emily 2 (USC ICT / Wikihuman):** the license is "not clearly stated", and the README recommends contacting USC ICT for non-personal use — [HumanShaders](https://github.com/matmadness/HumanShaders), [3dart.it Wikihuman listing](https://www.3dart.it/en/3d-scan-head-free-3d-model-2/)
- **RoboPoets digital_human:** art assets CC0 unless noted, "no third-party assets" — [RoboPoets/digital_human](https://github.com/RoboPoets/digital_human)
- **Other vendors (common pattern):** compiled games are allowed, extractable raw assets are not. Per's Scan Collection permits "compiled executable game builds where raw 3D assets cannot be extracted" — [Superhive Market](https://superhivemarket.com/products/cliff-scan-collection/docs)

### Inferences
- Godot games ship textures in a .pck that is trivially extractable. A strict "raw assets cannot be extracted" clause (Superhive-style) is therefore risky even for a closed-source Godot game. 3D Scan Store's and Texturing XYZ's wording (incorporated into a game, not redistributed standalone) is the normal game-dev reading, but confirm with the vendor if the repo or game will be open source.
- If the game's repository is public or open source, keep commercial-scan-derived textures out of the repo. That likely violates 3D Scan Store's open-source clause even if the game itself is sold.
- **Practical safe path:**
  - base albedo from the MakeHuman CC0 skins (already on the MPFB UV)
  - detail from procedural noise (yours, no license issue)
  - optionally the Lee Perry-Smith CC BY 3.0 head for pore/normal reference, with credit
- Poly Haven and ambientCG (both CC0) are generally known not to offer human face skin scans; nothing was found to the contrary. Their generic "skin/leather/organic" materials are not suitable for faces.

### Gaps
- Not verified:
  - FaceForm/R3DS sample heads license
  - BlenderKit human-skin materials license terms (BlenderKit has royalty-free plus CC0 tiers, but this wasn't fetched)
  - Infinite Realities' own download page for the CC BY head (only the secondary README claim was seen)
- Texturing XYZ's full tier list (Personal/Indie/Studio) and any open-source clause weren't retrieved; the license page path changed (the old `/pages/license` is a 404).
- Whether 3D Scan Store's free head (offered as a giveaway) can be used in an indie commercial game "with expressed permission" — you would need to email them.

## 3. Transferring skin detail onto the MakeHuman/MPFB UV layout

### Takeaway
There are three routes, from cheapest to most realistic:
1. Paint directly on MPFB's existing UV, using MakeHuman CC0 skins as base and Blender texture paint with stencil/projection from reference.
2. Project a photo or painting from the camera view, then delight it.
3. Wrap the MPFB head onto a scanned head (R3DS Wrap / ZWrap or Blender shrinkwrap plus manual fit) and bake Selected-to-Active (albedo, normal) back to the MPFB UV.

Delighting is mandatory for any photo- or painting-derived albedo.

### Cited Findings
- Baking scan detail to a different mesh in Blender (high-to-low):
  - select the high-res mesh first and the low-poly (target) last as active, then Bake with "Selected to Active"
  - an image texture node holding the target image must be active, otherwise the bake errors
  - for normals: Cycles, bake type Normal, a Non-Color image wired into a Normal Map node
  - if results are poor, increase Extrusion (the cage distance)
  - Margin extends the bake past UV island borders to hide seams
  - the target must be UV-unwrapped
  - [Katsbits: Texture Bake and Blender 4.3](https://www.katsbits.com/codex/?p=9548), [Sculpt-Retopo-Bake devlog](https://synthnostate.itch.io/sanguinity-demo/devlog/543539/howto-sculpt-retopo-bake-pbr-textures-in-blender3)
- Production texture transfer from a scan onto a different head: the 3D Scan Store tutorial (Nirmalendu Paul) transfers texture and detail from their free head scan onto a sculpt using ZBrush and ZWrap — [3D Scan Store: Texture Transfer For Production](https://www.3dscanstore.com/blog/Texture-Transfer)
- **Delighting:** Agisoft Texture De-Lighter is "a free stand-alone tool designed to remove shadows from model textures ... targeted at removing cast shadows" and ambient occlusion from scanned textures. Free on Mac, Windows and Linux — [Agisoft helpdesk](https://agisoft.freshdesk.com/support/solutions/articles/31000158376-agisoft-texture-de-lighter-general-workflow), [CG Channel](https://www.cgchannel.com/2019/07/download-free-texture-de-lighting-tool-agisoft-de-lighter/), [Gamefromscratch video](https://www.youtube.com/watch?v=iEpBaqf7SwE)
- MakeHuman's own guide on creating skins says the easiest start is to take a model exported from MakeHuman and paint a texture on it — [MakeHuman: How can I create skin textures?](https://static.makehumancommunity.org/assets/creatingassets/faq/how_can_i_create_skin_textures.html)
- MakeSkin (the MakeHuman/MPFB material plugin) has a demo covering texture painting and baking a skin — [YouTube: MakeSkin](https://www.youtube.com/watch?v=0amcxq4Ik60)

### Inferences
- **Turning a concept painting into a texture:**
  - Use Blender texture paint with the painting as a Stencil, or as a Clone source projected from a camera view matched to the painting.
  - Alternative: create a temporary UV map with "Project from View" from a camera aligned to the painting, then bake (Emit or Diffuse color-only) from that projected UV onto the MPFB UV.
- **Delighting a painting:** paintings carry strong baked key light and shadow. Delighting with Agisoft De-Lighter needs a 3D model with the texture, which works here because you can project onto the MPFB mesh.
- Simpler delighting: in an image editor, high-pass the painting to keep only color variation (freckles, tan, redness) and overlay that on a neutral CC0 skin albedo. This avoids importing the painted shading.
- **Wrapping in Blender without R3DS Wrap:** align the scan to the MPFB head, add a Shrinkwrap modifier (or Surface Deform) on a copy of the MPFB mesh, then bake Selected-to-Active from the scan to the original MPFB UV.
- **Why wrap first:** MakeHuman's topology is fixed and animated via its own rig and shape keys. Baking onto the original UV keeps rigging intact. Only the textures change.
- Bake albedo with Diffuse plus "Color" contribution only (no Direct/Indirect) so lighting isn't baked in. This is standard Blender bake practice; the manual page could not be retrieved.

### Gaps
- The Blender manual Render Baking page could not be extracted (fetch returned only navigation), so exact option names for Blender 4.x/5.x were not verified from the manual.
- No Blender-native free equivalent of R3DS Wrap was confirmed. FaceBuilder (KeenTools) and similar tools weren't researched; they are commercial.
- No source specifically on projecting a 2D concept painting onto an MPFB head was found; the steps above are inference.

## 4. Procedural skin detail in Blender and texture resolution

### Takeaway
Pores and fine wrinkles can be generated procedurally in Blender (Voronoi/noise into bump) and baked to a normal map. MPFB's enhanced skin already builds pores from Voronoi textures. For a game face, a separate head material or UV tile helps: put the base maps at 2K for the head, and get micro detail from a small tiling micro-normal rather than raising the base resolution.

### Cited Findings
- MPFB's enhanced skin builds its pore bump procedurally. Settings — [MPFB Enhanced skin](https://static.makehumancommunity.org/mpfb/docs/materials/skinv1.html):
  - "Pore scale / detail / distortion": Voronoi values generating the bump
  - "Pore strength": bump height
  - plus colorMixIn, Roughness, Clearcoat, and SSS color/radius with radius scale (~0.1 for meter scale)
- In pro real-time skin shaders, micro detail comes from tiling detail normal and cavity maps, blended by zones, rather than higher base resolution — [Isac Stahl](https://isacstahl.artstation.com/projects/zOqlq6), [Jethani/Texturing XYZ](https://texturing.xyz/pages/saurabh-jethani-creating-realistic-skin-in-ue4)
- The GPU Gems 3 reference implementation stored about 4 texels per millimeter on the face for its irradiance texture, which indicates the density used for close-up skin — [GPU Gems 3 ch.14](https://developer.nvidia.com/gpugems/gpugems3/part-iii-rendering/chapter-14-advanced-techniques-realistic-real-time-skin)
- The example normal-bake walkthrough uses a 2048×2048 Non-Color target — [Katsbits](https://www.katsbits.com/codex/?p=9548)

### Inferences
- **Workflow:**
  - Build a procedural pore and wrinkle height (Voronoi F1/distance-to-edge for pores, Noise/Wave for creases) masked by face zone.
  - Bake it as Normal (Selected-to-Active from a subdivided, displaced copy, or bake the Bump through a Normal bake on the same mesh) to the MPFB UV.
  - Separately bake a seamless tiling micro-normal (e.g. 512–1024 px) for use as Godot's detail normal.
- **Resolution:** the MPFB body skin uses one 2K atlas for the whole body, so the face gets only a fraction of those texels. For close-up camera shots, a dedicated head material or texture (2K head plus 2K body) beats a single 4K body atlas.
  - 4K head textures are rarely needed if a tiling micro-normal is used.
  - The face occupies a small share of the screen most of the time.
- Since MPFB already separates body sections into material instances (body, lips, fingernails), splitting the head into its own material slot is plausible. Whether the MakeHuman UV lets you re-layout the head into its own tile without breaking assets/proxies was not verified.

### Gaps
- No source quantifying 2K vs 4K head textures for Godot specifically was found.
- No authoritative tutorial for procedural pore baking for game export in Blender was retrieved.

## 5. MPFB / MakeHuman skin specifics and limitations

### Takeaway
MPFB offers several skin material models:
- **MakeSkin:** a plain image texture material, the default since December 2024
- **Enhanced:** skin v1, semi-procedural with Voronoi pores, colorMixIn and SSS
- **Layered:** heavily procedural
- **Game engine:** introduced in 2.0 beta 1, settings undocumented

The procedural models are Blender node trees that do not survive glTF export. For Godot, use MakeSkin plus baked maps. Treat any procedural look as something to bake.

### Cited Findings
- MPFB FAQ "The skin looks flat and boring": since December 2024 the default is MakeSkin, "a plain image texture based material without any particular procedural aspects". You can choose another skin model in the material library settings and must load a new skin afterwards for it to apply — [MPFB FAQ](https://static.makehumancommunity.org/mpfb/faq/skin_flat.html)
- MPFB 2.0.8 release notes: the default skin model changed from Layered to MakeSkin — [MPFB 2.0.8](https://static.makehumancommunity.org/mpfb/releases/release_208.html)
- The materials overview, by contrast, still calls enhanced skin "the default skin material in MPFB2". The overview appears outdated relative to 2.0.8 and the FAQ — [MPFB Materials overview](https://static.makehumancommunity.org/mpfb/docs/materials/overview.html)
- MakeSkin is "forwards compatible with the MHMAT file format" and is "the default material for all assets" — [MPFB Materials overview](https://static.makehumancommunity.org/mpfb/docs/materials/overview.html)
- Enhanced skin is a semi-procedural material that tints the diffuse and adds bump, with "one material instance per body section" (e.g. *.body, *.lips, *.fingernails) — [MPFB Enhanced skin](https://static.makehumancommunity.org/mpfb/docs/materials/skinv1.html)
- MPFB 2.0 beta 1 added a "Game Engine" material; no settings documentation was found — [MPFB 2.0 beta 1](https://static.makehumancommunity.org/mpfb/releases/release_20b1.html)
- MPFB 2.0-alpha3 introduced a "completely new skin shader, which is highly configurable" for colors and bump structure (the layered model) — [MPFB 2.0-alpha3](https://static.makehumancommunity.org/mpfb/releases/release_20a3.html)
- Related docs: skin loading, skin randomization, node groups — [MPFB materials docs](https://static.makehumancommunity.org/mpfb/docs/materials.html)

### Inferences
- **Recommended for this pipeline:**
  - Keep MakeSkin (image-based) for export.
  - If you like Enhanced or Layered pores in Blender, bake their bump/normal and roughness output to images on the MPFB UV, then plug those images into the exported material.
  - Glossy and SSS settings in Blender do not carry to Godot; set them on the Godot side.
- The "Game Engine" material is presumably a simplified, export-friendly node setup. Its exact maps are unknown, so check MPFB's source (`mpfb/data/...` json node trees) before relying on it.
- The MakeHuman CC0 ethnic skins share the same UV, so blending them (e.g. a tanned mix of caucasian and african/asian albedos) is a straightforward 2D image operation. That is a quick way toward a "tanned" base.

### Gaps
- No documentation was found for MPFB "skin blending" with ethnic textures (a MakeHuman 1.x desktop feature called litsphere/skin blending). It is unclear whether MPFB 2 reproduces it.
- No MakeHuman forum threads with community realism tips were retrieved within the tool-call budget.
- Layered skin settings and the Game Engine material settings are undocumented in the retrieved pages.
