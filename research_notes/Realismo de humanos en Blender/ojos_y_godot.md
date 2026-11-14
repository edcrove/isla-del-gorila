# Realistic eyes in real time, and the Blender → glTF → Godot 4 material pipeline for realistic humans

Research date: 2026-10-26. Godot source and class docs were read from the `master` branch of godotengine/godot on that date. The online docs are labelled "Godot Engine 4.7". Source line numbers refer to `modules/gltf/gltf_document.cpp` on master.

## 1. Eye realism in real time: anatomy layers, cheap vs expensive, Godot approaches, iris texture sources

### Takeaway
A realistic eye needs depth (iris below a refracting cornea), a darker limbal ring, a sclera that is not pure white and is shadowed at the corners, a sharp wet highlight, and some contact shading where the lids meet the eyeball. In Godot all of this is normally done with a custom spatial shader on the eyeball, not with StandardMaterial3D. Two free Godot 4 eye shaders with usable iris textures already exist: RoboPoets "digital_human" (MIT code, CC0 art) and MatMADNESS "HumanShaders" (MIT / CC BY 4.0). Either one is a better starting point than tuning StandardMaterial3D.

### Cited Findings

**How AAA and commercial pipelines layer the eye**
- MetaHuman eyes use the material instances `MI_EyeL_Baked` / `MI_EyeR_Baked`, which "offer a large amount of customization to the sclera, cornea, iris, pupil for runtime use". The baked set supplies basecolor and normal maps for both the sclera and the iris. — [Epic: MetaHuman materials and textures](https://dev.epicgames.com/documentation/metahuman/metahuman-materials-and-textures)
- According to a search-result summary, the MetaHuman Character Python API exposes cornea properties including `limbus_color`, `limbus_softness` and `size`. I did not open the page itself. — [Epic Python API: MetaHumanCharacterEyeCorneaProperties](https://dev.epicgames.com/documentation/en-us/unreal-engine/python-api/class/MetaHumanCharacterEyeCorneaProperties)
- Reallusion's Character Creator → Unreal setup splits the eye into separate shaders:
  - **Eye Occlusion** shader: Depth Offset, Shadow 1 / Shadow 2 Strength, and Bottom Blur Range / Blur Strength / Expand to remove gaps.
  - **Eye Cornea** shader: Iris Color/Brightness, Iris UV Radius (fixes an unnatural ring), Iris Depth Scale, Sclera Brightness, Sclera UV Radius, Eye Shadow Radius (flesh-tone colour at the eye corner), and Limbus UV Width.
  - **TearLine** shader: specular and metallic are adjustable, and adding normals increases detail.
  - In v1.24, occlusion strength was reduced "to brighten the eyes".
  — [Reallusion Auto Setup manual: Eyes and Eye Occlusion](https://manual.reallusion.com/CC_and_IC_Auto_Setup_Plugin/ENU/CC_and_iC_Auto_Setup/1.2/02_for_Unreal/Eye-and-Eye-Occlusion.htm)
- Days Gone (Sony Bend): the lead rendering programmer described the tear line as "an effect to represent the buildup of liquid between the eye and lower eyelid", "a surprisingly difficult effect to render", and said changing it noticeably alters how a character is perceived. Pupil size also adapts to scene brightness, because a small iris "in a dark space… just feels wrong". — [Kotaku on Days Gone eyes](https://kotaku.com/the-eyes-in-days-gone-look-good-because-they-re-full-of-1834981480)
- Several older engines fake iris depth with parallax rather than geometry. According to search-result summaries, Valve's EyeRefract uses a mask channel for parallax, and a stronger view-angle influence makes the iris look more deeply inset. Unity's "Eye Advanced" and CryEngine's pre-3.6 eye shader also use parallax iris depth. I did not fetch these pages. — [Valve EyeRefract](https://developer.valvesoftware.com/wiki/EyeRefract), [CryEngine Eye Shader](https://cryengine.com/docs/static/engines/cryengine-3/categories/1114113/pages/1048594), [Unity Eye Advanced](https://discussions.unity.com/t/eye-advanced-realistic-eye-shader/568486)

**Godot 4 eye shaders (free)**
- **RoboPoets "Digital Humans for Godot Engine"**
  - License: code MIT, "all art assets are CC0". Last push 2023-12-31, 34 stars.
  - The eye works on a single mesh: "refraction and depth are created entirely in the shader". Features: iris refraction and depth, configurable limbus width and darkness, separately configurable pupil diameter/width/height, parallax occlusion mapping, and SSS. Iris caustics are not implemented.
  - UV requirement: "the front half of the mesh should be projected onto the UV plane with the center of the iris in the center of the plane", with "Up" in UV space matching up in model space.
  — [RoboPoets/digital_human README](https://github.com/RoboPoets/digital_human)
- RoboPoets shader details, from the source:
  - `shaders/eye.gdshaderinc` uniforms include `refraction_strength`, `iris_depth_scale` (1.2), `iris_uv_radius` (0.15), `limbus_uv_width` (0.035), `limbus_darkness` (2.1), `limbus_power` (8), `pupil_scale_x/_y`, `sclera_brightness` (default **0.9**, not 1.0), `veins_power`, `eye_shadow_color` (0.52, 0.32, 0.2, a warm brown corner tint), `eye_shadow_radius` (0.45), parallax layer counts (8–32), and per-region `sss_strength_iris` / `sss_strength_sclera`.
  - `shaders/eye_occlusion.gdshader` is a tiny `unshaded` shader for an occlusion/blur shell over the eye. It samples `hint_screen_texture` with a blur LOD and an opacity.
  - Shipped textures: `iris_color_{amber,blue,brown,gray,green,hazel}.webp`, `iris_color_mask`, `iris_depth`, `iris_displacement` and `eye_tangent`, all CC0.
  — [RoboPoets/digital_human shaders](https://github.com/RoboPoets/digital_human/tree/main/shaders)
- **MatMADNESS "HumanShaders"**
  - Contents: skin shader, eye shader and eye-wetness shader. Supports "Godot 4.5+ (probably works on 4.4)".
  - Status: "work in progress and not actively maintained". Last push 2026-09-20, 937 stars.
  - License: the content of the `HumanShaders` folder is MIT + CC BY 4.0. The bundled Digital Emily 2 head scan has unclear licensing, so contact USC ICT before using it beyond non-commercial work. The "Infinite" head scan is CC BY 3.0.
  — [matmadness/HumanShaders](https://github.com/matmadness/HumanShaders); [Digital Production article](https://digitalproduction.com/2025/09/23/skin-deep-code-clean-free-human-shaders-for-godot-yes-godot-not-unreal/)
- HumanShaders `eye_shader.gdshader` technique, from the source:
  - `render_mode … diffuse_burley, specular_schlick_ggx, sss_mode_skin`.
  - Separate sclera and iris albedo and normal textures, plus an iris heightmap.
  - View-dependent **parallax** offset of the iris UVs with a Fresnel term. This is disabled in the Compatibility renderer (`#if CURRENT_RENDERER != RENDERER_COMPATIBILITY`).
  - SSS strength reduced on the iris (`SSS_STRENGTH = strength * (1 - iris_alpha*0.5)`).
  - A custom GGX specular in `light()` with roughness clamped to avoid artefacts at 0.
  - Defaults: roughness 0.1, specular 0.5, `iris_scale` 3.5.
  - Shipped textures (MIT / CC BY 4.0): `eye_iris_diff`, `eye_iris_nrm`, `eye_iris_parallax`, `eye_sclera_diff`, `eye_sclera_nrm`.
  - The wetness layer is a separate visual shader (`vshader_eye_wetness.tres`, `diffuse_lambert, specular_schlick_ggx`).
  — [HumanShaders eye_shader.gdshader](https://github.com/matmadness/HumanShaders/blob/main/HumanShaders/eye_shader.gdshader)
- **"Refractive Procedural Eye"** on godotshaders.com, by tentabrobpy, MIT:
  - Bends the view ray with GLSL `refract()` (ratio 1/IOR, default IOR 1.376), then intersects it with a plane at iris depth to get the iris UVs.
  - Cornea bulge is done in the vertex shader: vertices inside a cornea sphere are pushed onto it and normals are blended.
  - Works on any sphere mesh. The iris is procedural (two colours), with no texture input.
  — [godotshaders: Refractive Procedural Eye](https://godotshaders.com/shader/eye/)

**StandardMaterial3D options that matter for eyes**
- Refraction is screen-space and "forces the material to be transparent". "Off-screen objects cannot appear in the refraction", and only opaque materials appear in it. That makes it unsuitable for a cornea refracting an iris on the same mesh. — [Godot docs: Standard Material 3D](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html); [BaseMaterial3D class ref](https://github.com/godotengine/godot/blob/master/doc/classes/BaseMaterial3D.xml)
- Clearcoat "adds a secondary transparent pass to the lighting calculation resulting in an added specular blob", with its own `clearcoat_roughness` (default 0.5). This is a cheap way to get a second, sharper wet highlight on an opaque eyeball. — [BaseMaterial3D class ref](https://github.com/godotengine/godot/blob/master/doc/classes/BaseMaterial3D.xml)

**Iris texture sources**
- CC0 sources:
  - RoboPoets iris set: six colours plus mask, depth and displacement. — [RoboPoets/digital_human](https://github.com/RoboPoets/digital_human)
  - OpenGameArt "eye texture" pack (1024×1024, CC0). Realism is unverified. — [OpenGameArt](https://opengameart.org/content/eye-texture)
- CC BY 4.0 / MIT: HumanShaders iris and sclera maps. — [HumanShaders](https://github.com/matmadness/HumanShaders)
- Not CC0 or license unclear:
  - Booth "Realistic Eye Irises for VRoid": derived from a CGCookie tutorial, license unclear.
  - KSDR4 Eyes: the creator's own terms ask for credit.
  - Texturing.XYZ iris packs: paid.
  — [Booth 4644438](https://booth.pm/ja/items/4644438), [Booth 5003028](https://booth.pm/en/items/5003028), [CGPress on Texturing.XYZ iris assets](https://cgpress.org/archives/iris-assets.html)

### Inferences
- Ranked by impact for cost:
  1. Darken and warm the sclera, and add corner shading. Sclera ≈ 0.8–0.9 brightness; RoboPoets defaults to 0.9 with a brown corner tint. This is free.
  2. Low roughness (~0.05–0.1) plus clearcoat or a separate wet highlight. Cheap.
  3. A limbal ring. Cheap: a radial darkening in the shader or texture.
  4. Iris parallax or refraction. Moderate cost; a few texture taps or a POM loop.
  5. An eye-occlusion shell (a transparent blur/darken mesh) and a tear-line mesh. Extra draw calls and transparency sorting; most valuable in close-ups.
  6. SSS on the sclera. Forward+ only; small visual gain.
  Caustics and the caruncle are the least important. The caruncle is better handled by the skin texture at the inner corner.
- The "flat, too white, no depth" symptoms map directly onto missing layers. Too white means no sclera tint or corner occlusion. Flat means no parallax or refraction, so the iris texture sits on the sphere surface.
- The fastest route is to adapt RoboPoets' `eye.gdshaderinc` or HumanShaders' eye shader as a ShaderMaterial on the MPFB eyeball. Both expect the iris centred in a front-projected UV layout. Check whether the MPFB eye UVs match this; if not, remap UVs in the shader (scale and offset) or re-project UVs in Blender.
- Pupil dilation driven by scene brightness (the Days Gone note) is a cheap per-character uniform the game script can animate.

### Gaps
- I found no official Epic page that documents the full MetaHuman eye layer stack: eye mesh, cornea refraction, eye-occlusion mesh, tearline/"eyeEdge" mesh and their parameters. The materials page only mentions the baked eye instances.
- I could not fetch an 80.lv or GDC eye breakdown with sizes or values for the meniscus and caruncle.
- I found no CC0 *photographic* iris texture with a verified licence besides the RoboPoets set.
- I could not confirm Godot-version compatibility for RoboPoets: last commit 2023-12-31, and the Godot version is not stated in the README. Expect minor shader API fixes on 4.5–4.7.

## 2. MakeHuman / MPFB 2 eyes: meshes, materials, tips

### Takeaway
MPFB ships only two eye meshes. The high-poly eye has an outer "glass" (cornea) layer that only does anything with the *procedural* eye material. That material is a Blender node group built on clearcoat and transmission, and none of it survives glTF into Godot. In Godot the procedural look is lost: the cornea shell arrives as a plain glTF material, and the iris is only a flat texture on the inner sphere.

### Cited Findings
- "There are only two eyes to choose between". The high-poly eye "has an outer glass layer which is only visible when using procedural eyes". The low-poly eye is a single-layer sphere. — [MPFB docs: Adding bodyparts](https://static.makehumancommunity.org/mpfb/docs/characters/bodyparts.html)
- Eye material type is chosen globally under Apply assets → Library settings → Materials. The options are the texture-based "MakeSkin" or "GameEngine" materials, or "procedural eyes". — [MPFB docs: Adding bodyparts](https://static.makehumancommunity.org/mpfb/docs/characters/bodyparts.html); [MPFB Materials Overview](https://static.makehumancommunity.org/mpfb/docs/materials/overview.html)
- The procedural eye material is "a node-based shader whose visual properties… are controlled by input socket values on a `ShaderNodeGroup`". Presets are saved as `eye_settings.{name}.json` via the "Eye material save files" panel. — [MPFB docs: eyesettings.md](https://github.com/makehumancommunity/mpfb2/blob/master/docs/ui/presets/eyesettings.md)
- Default procedural eye settings, from `src/mpfb/data/settings/eye_settings.default.json`:
  - Outer layer: `OuterLayerIOR` 1.33, `OuterLayerTransmission` 1.0, `OuterLayerRoughness` 0.0, `OuterLayerAlpha` 1.0.
  - `Clearcoat` 0.4, `Clearcoat Roughness` 0.0, `InnerLayerRoughness` 0.05.
  - `EyeWhiteColor` (1, 1, 1): **pure white sclera by default**.
  - `IrisToEyeWhiteRelation` 0.39, `PupilSize` 0.3.
  - Iris noise parameters (`IrisFeatureScale` 16.9, `IrisRadialMult`, `IrisClockwiseMult`, section ends 0.1 / 0.8 / 0.85).
  — [mpfb2 eye_settings.default.json](https://github.com/makehumancommunity/mpfb2/blob/master/src/mpfb/data/settings/eye_settings.default.json)
- The procedural eye node tree is defined in `src/mpfb/data/node_trees/procedural_eyes.json`. — [mpfb2 repo](https://github.com/makehumancommunity/mpfb2/tree/master/src/mpfb/data/node_trees)
- MakeSkin is the standard MakeHuman material format and can also be used for eyes. Alternate eye materials work with the MakeSkin-type material. — [MPFB 2.0-alpha3 release notes](https://static.makehumancommunity.org/mpfb/releases/release_20a3.html)

### Inferences
- With MakeSkin or GameEngine eye materials, the Godot side gets a diffuse iris/sclera texture on the inner sphere. The glass shell, if exported, gets a generic material. Godot ignores the transmission, IOR and clearcoat extensions (see section 3), so the shell renders either opaque, which washes out or hides the iris, or invisible, depending on the alpha mode written.
- Practical options:
  - (a) Hide or delete the outer cornea surface on import and put the whole look in a refractive or parallax eye shader on the inner sphere. The RoboPoets and HumanShaders approach is single-mesh.
  - (b) Keep the shell as a thin transparent specular-only layer. Note that in Godot's default blend mode, low ALPHA also fades specular, so you may need `blend_add`, or keep it as a separate clearcoat pass on the eyeball instead.
- The default `EyeWhiteColor` of (1, 1, 1) plus a texture painted near white explains the "sclera too white" symptom. Multiply the sclera toward ~0.8–0.9 with a slight warm/pink tint and darken toward the lids.

### Gaps
- I did not inspect `procedural_eyes.json` node by node, nor the material and UV layout of the high-poly eye's two surfaces (material slot names, whether the iris is centred in UV space). Run a quick Blender inspection on the actual character to confirm before porting a shader.
- I found no official MPFB guidance on exporting eyes to game engines.

## 3. What survives Blender → glTF 2.0 → Godot 4 for human materials, and best practices

### Takeaway
Godot's glTF importer understands only core metallic-roughness PBR plus four material and texture extensions:
- `KHR_materials_emissive_strength`
- `KHR_materials_unlit`
- `KHR_materials_pbrSpecularGlossiness`
- `KHR_texture_transform`

Plus WebP and Basis/KTX textures. Clearcoat, sheen, transmission, volume, IOR, specular, anisotropy, dispersion and iridescence are all exported by Blender but **silently dropped** by Godot. Subsurface, procedural nodes and anything non-PBR never leave Blender at all. Set up skin SSS, eye shaders, hair anisotropy and cloth sheen in Godot. The runtime-script approach used now is valid; extracted or external materials and an import script are the more robust options.

### Cited Findings

**Godot importer: supported extensions and checks**
- The Godot glTF importer's built-in supported-extension list on master is `GODOT_single_root`, `KHR_animation_pointer`, `KHR_lights_punctual`, `KHR_materials_emissive_strength`, `KHR_materials_pbrSpecularGlossiness`, `KHR_materials_unlit`, `KHR_node_visibility` and `KHR_texture_transform`. `GLTFDocumentExtension` modules add `EXT_texture_webp` and `KHR_texture_basisu`. — [godot/modules/gltf/gltf_document.cpp](https://github.com/godotengine/godot/blob/master/modules/gltf/gltf_document.cpp) (≈L7008–7018); [extensions folder](https://github.com/godotengine/godot/tree/master/modules/gltf/extensions)
- If a file lists an unsupported extension in `extensionsRequired`, import fails with "required extension '…' is not supported. Are you missing a GLTFDocumentExtension plugin?". Extensions that are only *used*, not required, are ignored. — [gltf_document.cpp](https://github.com/godotengine/godot/blob/master/modules/gltf/gltf_document.cpp) (≈L7406–7418)

**Godot importer: how core material fields are mapped**
- baseColor → `TEXTURE_ALBEDO`. The sampler sets the filter and repeat mode.
- metallicRoughness → the same texture in both slots: metallic from the **blue** channel, roughness from the **green** channel.
- If `metallicFactor` or `roughnessFactor` is absent, Godot sets them to **1.0**.
- normalTexture → normal map with `normal_scale` from `scale`.
- occlusionTexture → AO from the **red** channel. AO on a different texCoord sets `FLAG_AO_ON_UV2`.
- emissiveFactor (converted linear → sRGB) and emissiveTexture (operator MULTIPLY).
- `doubleSided` → `CULL_DISABLED`.
- `alphaMode BLEND` → `TRANSPARENCY_ALPHA_DEPTH_PRE_PASS`; `MASK` → `ALPHA_SCISSOR`. `alphaCutoff` defaults to 0.5.
- glTF `extras` are attached as material metadata.
— [gltf_document.cpp](https://github.com/godotengine/godot/blob/master/modules/gltf/gltf_document.cpp) (≈L3080–3240)

**UV sets and vertex colour**
- Godot supports at most two UV sets per material: the primary set, used by base colour, normal and metal/rough, and a secondary set for occlusion or emission. A metal/rough or normal map on a different UV map than base colour triggers the warning "Godot does not support this", and that UV is ignored. — [gltf_document.cpp](https://github.com/godotengine/godot/blob/master/modules/gltf/gltf_document.cpp)
- **Vertex colour pitfall:** if a primitive has a `COLOR_0` attribute, the importer automatically enables `FLAG_ALBEDO_FROM_VERTEX_COLOR` on its material. The albedo is then multiplied by vertex colour. — [gltf_document.cpp](https://github.com/godotengine/godot/blob/master/modules/gltf/gltf_document.cpp) (≈L1459, 1485–1493)
- The Blender exporter's "Use Vertex Color" option defaults to **Material**: vertex colour is exported only when it is used in the node tree as a Base Color multiplier. The alternatives are Active, Name and None. "Export all vertex colors" writes COLOR_1, COLOR_2 and so on. — [Blender glTF exporter docs (glTF-Blender-IO)](https://github.com/KhronosGroup/glTF-Blender-IO/blob/main/docs/blender_docs/scene_gltf2.rst)

**Blender exporter: what it writes**
- The exporter writes `KHR_materials_clearcoat`, `transmission`, `unlit`, `emissive_strength`, `volume`, `sheen`, `specular`, `anisotropy`, `dispersion`, `ior` and `variants`, plus `KHR_texture_transform`, `KHR_mesh_quantization`, `EXT_mesh_gpu_instancing`, meshopt compression and `KHR_animation_pointer`. `KHR_materials_emissive_strength` is used when any emissive component is > 1.0. — [glTF-Blender-IO docs](https://github.com/KhronosGroup/glTF-Blender-IO/blob/main/docs/blender_docs/scene_gltf2.rst)
- The exporter "constructs a glTF material based on the nodes it recognizes". Images must be PNG or JPEG and other formats are converted. Metal/rough should be packed as roughness in G and metallic in B, Non-Color. Baked AO is exported only through a custom node group named **`glTF Material Output`**, and a Mapping node becomes `KHR_texture_transform`. UDIMs are split into one image per tile. — [glTF-Blender-IO docs](https://github.com/KhronosGroup/glTF-Blender-IO/blob/main/docs/blender_docs/scene_gltf2.rst)

**Godot import-side options for overriding materials**
- `GLTFDocument.texture_map_mode`: the default `TEXTURE_MAP_MODE_REMAP_TO_STANDARD_MATERIAL` remaps maps to StandardMaterial3D slots. `TEXTURE_MAP_MODE_DO_NOT_REMAP` imports maps "as they are", for custom shaders. Flags include `IMPORT_FLAG_GENERATE_TANGENT_ARRAYS` (Mikktspace). — [Godot 4.7 docs: GLTFDocument](https://docs.godotengine.org/en/stable/classes/class_gltfdocument.html)
- `ResourceImporterScene` options:
  - `materials/extract` (0 Keep Internal, 1 Extract Once, …), `materials/extract_format` (.tres or .res), `materials/extract_path`.
  - `import_script/path`: a post-import script for automation.
  - `meshes/ensure_tangents`, default true: "Tangents are required for correct display of normal and height maps, along with any material/shader features that require tangents".
  - Per-material overrides live in the internal `_subresources` dictionary, which the Advanced Import Settings dialog edits.
  — [ResourceImporterScene class ref](https://github.com/godotengine/godot/blob/master/doc/classes/ResourceImporterScene.xml)
- Anisotropy needs mesh tangents: "If the mesh does not contain tangents, the anisotropy effect will appear broken". — [BaseMaterial3D class ref](https://github.com/godotengine/godot/blob/master/doc/classes/BaseMaterial3D.xml)

### Inferences
- **What survives the trip:** base colour (+ factor), metal/rough (G/B packed), normal (+ strength), occlusion (only via `glTF Material Output` or ORM), emissive (+ strength), alpha mode and cutoff, double-sided, texture transform, two UV sets and vertex colour.
- **What must be rebuilt in Godot:** SSS, transmittance and backlight; clearcoat (eye wetness, lips); sheen, done as rim on cloth; anisotropy and flowmaps on hair; refraction and parallax on eyes; detail maps (skin micro-normal); specular level; and any MPFB procedural skin or eye node logic.
- Because unknown extensions are dropped silently, the Godot materials can look "right but flat". Nothing warns that clearcoat or transmission vanished.
- Exporting with "Use Vertex Color = None" is a cheap way to avoid the albedo-from-vertex-colour surprise. So is turning the flag off in the runtime script. This applies if MPFB or any modifier creates colour attributes.
- Robust setup:
  1. Name materials predictably in Blender (e.g. `skin`, `eye`, `cornea`, `hair`, `cloth_*`).
  2. Either use an import script (`import_script/path`, an `EditorScenePostImport`) that swaps in prepared `ShaderMaterial`/`.tres` resources by name, or use Advanced Import Settings to set each surface material to an external `.tres` ("use external"). Then re-exporting from Blender does not overwrite hand-tuned Godot materials.
  3. Runtime adjustment, as done now, works but costs a little at load and is harder to preview in the editor.
- Keep normal and metal/rough maps on UV0. Use UV1 only for AO or lightmaps.

### Gaps
- I did not verify whether Godot 4.7 *stable* (versus master) adds any further `KHR_materials_*` support. The master branch on 2026-10-26 still has none beyond the list above. No third-party `GLTFDocumentExtension` adding clearcoat, sheen or transmission was searched for.
- The exact enum values of `materials/extract` beyond 0 and 1 were truncated in my grep. The rest are presumably "Extract Every Time" or similar; check the Godot 4.7 docs.

## 4. Godot 4 features for realistic humans, and limitations and bugs (4.3–4.7)

### Takeaway
Godot 4's Forward+ renderer has everything needed for convincing close-ups:
- screen-space SSS with a skin mode, plus transmittance;
- clearcoat, anisotropy with flowmaps, rim and detail maps;
- SSAO/SSIL, the AgX tonemapper, PCSS soft shadows and TAA/FSR.

Many of these are Forward+ only. SSS has several long-standing open bugs, especially with MSAA, transparency and directional-light artefacts. Hair and eyelashes are best served by alpha hash + TAA or alpha-to-coverage with MSAA, and TAA ghosts on skinned meshes.

### Cited Findings

**Subsurface scattering**
- SSS is "only available in the Forward+ renderer, not the Mobile or Compatibility renderers". — [Godot docs: Standard Material 3D](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)
- `subsurf_scatter_skin_mode` uses "a special mode optimized for the color and density of human skin, such as boosting the intensity of the red channel". — [BaseMaterial3D class ref](https://github.com/godotengine/godot/blob/master/doc/classes/BaseMaterial3D.xml)
- Strength is multiplied by `subsurf_scatter_texture` (red channel). SSS is not supported on viewports with a transparent background.
- Transmittance (`subsurf_scatter_transmittance_enabled/color/depth/boost/texture`) only works when SSS is enabled. In skin mode the colour and texture are ignored.
- `backlight` is a separate, cheaper light-through effect.
— [BaseMaterial3D class ref](https://github.com/godotengine/godot/blob/master/doc/classes/BaseMaterial3D.xml)
- Global SSS settings, read only at startup (change at runtime via `RenderingServer.sub_surface_scattering_set_quality/_set_scale`):
  - `rendering/environment/subsurface_scattering/subsurface_scattering_quality`, default 1.
  - `…_scale`, default 0.05: higher values "will result in significant artifacts".
  - `…_depth_scale`, default 0.01.
  ShaderMaterials participate by writing `SSS_STRENGTH`. — [ProjectSettings class ref](https://github.com/godotengine/godot/blob/master/doc/classes/ProjectSettings.xml)
- Godot 4.0 rewrote SSS with "a completely new state-of-the-art scattering model" with transmittance. — [Godot Vulkan progress report 7](https://godotengine.org/article/vulkan-progress-report-7)

**Open and recent SSS issues** — all from [godotengine/godot issues](https://github.com/godotengine/godot/issues?q=is%3Aissue+subsurface+scattering)
- #60810 "Vulkan: Subsurface scattering looks buggy with directional lights" (open since 2022)
- #76196 "SSS breaks per-pixel transparency blend modes" (open)
- #88463 "SSS causes ghosting on nearby objects, worse with 4.3" (open)
- #89157 "Screen texture changes when an object with SSS is on screen and MSAA 3D is enabled" (open)
- #118188 "SSS breaks MSAA / causes bleedthrough between transparent and opaque objects" (open, 2026-04)
- #75861 "Improve SSS appearance by using dithering" (proposal)
- #123422 "Crash when enabling Transmittance and Subsurface Scatter on a BaseMaterial3D" (closed, 2026-09)
- #69030 "GLES3 web: SSS makes other meshes render black" (open)

**Other material features**
- Clearcoat adds a second specular lobe (`clearcoat`, `clearcoat_roughness`, `clearcoat_texture` with R = strength, G = gloss).
- Anisotropy changes the specular shape along tangents; the flowmap is a derivative map in R and G, with alpha as strength. It is "useful for… hair reflections".
- Rim "takes light into account". `rim_tint` 0 means light colour and 1 means albedo.
- Detail maps blend a second albedo and normal through a mask (Mix/Add/Sub/Mul).
- The AO map "does not affect direct light by default".
- Specular is "not energy-conserving, so leave it at 0.5".
- `bent_normal_enabled` appears in the current master class reference.
— [Godot docs: Standard Material 3D](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html); [BaseMaterial3D class ref](https://github.com/godotengine/godot/blob/master/doc/classes/BaseMaterial3D.xml)

**Hair and eyelash transparency**
- Alpha Hash "is suited for realistic-looking hair". Alpha antialiasing (alpha to coverage) "relies on… MSAA". Set MSAA 3D to at least 2×, and keep the Alpha Antialiasing Edge "strictly below the alpha scissor threshold". — [Godot docs: Standard Material 3D](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)

**Anti-aliasing and upscaling**
- TAA is Forward+ only. "Some visual instances such as particles and skinned meshes may show ghosting artifacts in motion". It automatically applies a −0.5 mip bias (−0.25 for FXAA, −0.75 for both).
- The screen-space roughness limiter (on by default; Forward+ and Mobile) reduces specular aliasing.
- FSR scaling is Forward+ only.
- `rendering/scaling_3d/mode.macos` / `.ios` allow the MetalFX spatial and temporal modes, which are exclusive to the Metal driver.
— [ProjectSettings class ref](https://github.com/godotengine/godot/blob/master/doc/classes/ProjectSettings.xml)

**Shadows**
- `shadow_bias` defaults to 0.1 and `shadow_normal_bias` to 2.0; too low gives acne, too high peter-panning.
- `light_size` (omni/spot) and `light_angular_distance` (directional; the sun ≈ 0.5°) enable PCSS soft shadows. Directional PCSS is Forward+ only.
- The soft-shadow filter quality settings multiply blur at the High and Ultra levels.
— [Light3D class ref](https://github.com/godotengine/godot/blob/master/doc/classes/Light3D.xml); [ProjectSettings class ref](https://github.com/godotengine/godot/blob/master/doc/classes/ProjectSettings.xml)

**Tonemapping and SSAO**
- `TONE_MAPPER_AGX` (value 4) "desaturates bright values for a more realistic appearance… better than other tonemappers at maintaining the hue", and is "the slowest" option.
- `tonemap_agx_contrast` defaults to 1.25. `tonemap_agx_white` defaults to 16.29; for photorealistic lighting set it to at least 6.0.
- `ssao_light_affect` defaults to 0, so SSAO is invisible in direct light unless raised.
— [Environment class ref](https://github.com/godotengine/godot/blob/master/doc/classes/Environment.xml)

### Inferences
- **Skin** in a ShaderMaterial or StandardMaterial3D: SSS with skin mode at strength ~0.3–0.6, scaled by a mask (strong around eyes, ears, nose and lips, per RoboPoets). Add transmittance for ears, a detail micro-normal, and keep specular at 0.5 with roughness ~0.4–0.6.
- **Avoid MSAA if SSS is used.** Several open issues tie SSS bugs to MSAA. TAA (with the ghosting caveat) or FXAA/SMAA is safer for faces, and alpha-hash hair benefits from TAA.
- On a **Mac** the MetalFX temporal mode is an alternative to TAA/FSR. All temporal methods soften eyelashes and hair; keep render scale at 1.0 for character-select close-ups.
- Raise `ssao_light_affect` a little (~0.1–0.3) for close-ups so contact shading reaches eye sockets and lips even under key light. This is not physically correct, but it is a common art choice.

### Gaps
- I did not find a Godot doc or issue that specifically documents TAA or FSR artefacts on eyelashes or hair cards beyond the general "skinned meshes may ghost" note.
- I did not research SDFGI/VoxelGI behaviour on faces, or contact shadows. Godot 4 has no dedicated contact-shadow toggle in these docs; check whether a 4.7 feature exists.
- I could not confirm in which minor version AgX first shipped (believed to be 4.4); this is unverified.

## 5. Lighting character close-ups in Godot to approximate painted portrait lighting

### Takeaway
I found no Godot-specific portrait-lighting guide. The relevant engine controls are:
- area-like soft lights via `light_size` / `light_angular_distance` (PCSS) and larger specular highlights;
- the AgX tonemapper with a moderate white point and contrast;
- SSAO light affect;
- low-roughness eye materials so the key light produces a catchlight.

A classic three-point rig (warm key, cool weak fill, strong rim from behind) built from these controls should approximate a painted concept sheet. Treat that as a recommendation, not a sourced finding.

### Cited Findings
- `light_size` "simulates a spherical area light, expanding the size of specular highlights". With shadows enabled it renders a penumbra. It is supported in Forward+ and Mobile. A newer master doc text also references `AreaLight3D`. — [Light3D class ref](https://github.com/godotengine/godot/blob/master/doc/classes/Light3D.xml)
- `light_angular_distance` gives soft directional shadows (PCSS), "noticeable performance cost", Forward+ only. — [Light3D class ref](https://github.com/godotengine/godot/blob/master/doc/classes/Light3D.xml)
- AgX white ≥ 6.0 is recommended for photorealistic lighting; higher values give fewer blown highlights but lower contrast. — [Environment class ref](https://github.com/godotengine/godot/blob/master/doc/classes/Environment.xml)
- The `specular_mode` setting only affects the light's specular blob, not sky/SSR/GI reflections. `metallic_specular` = 0 disables those reflections. This matters if catchlights come from a ReflectionProbe or sky rather than a light. — [BaseMaterial3D class ref](https://github.com/godotengine/godot/blob/master/doc/classes/BaseMaterial3D.xml)
- Rim lighting on the material "takes light into account (no light means no rim)". It can add a soft edge glow to skin and cloth when a back light exists. — [Godot docs: Standard Material 3D](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)

### Inferences
- Suggested character-select rig. These are unsourced starting values.
  - Key: a SpotLight3D at about 45° to the side and 30° above, warm (~4500–5000 K look), `light_size` ~0.1–0.3 m for a soft but defined nose shadow, shadow on, `shadow_normal_bias` lowered slightly for face detail.
  - Fill: an OmniLight3D on the opposite side, cool, ~25–35% of key energy, no shadow.
  - Rim/back light: behind and above, ~100–150% of key, so the SSS transmittance on the ears and the hair edge reads.
  - A small, low-energy light near the camera axis for a guaranteed eye catchlight. The eye needs roughness ≤ 0.1 to show a crisp dot.
  - A ReflectionProbe around the character (interior mode) so eyes and skin reflect a controlled environment instead of the sky.
- Painted sheets usually have soft gradients and warm shadow tones. AgX with a slightly lower contrast (~1.1–1.2) plus warm fill and lower SSAO power could approximate that. Verify by A/B screenshots against the sheet.

### Gaps
- No primary source was found on Godot-specific three-point or portrait lighting, or on how painted character sheets are lit. The rig above comes from general photography and CG practice and was not verified against sources in this session.
- ReflectionProbe, SDFGI and VoxelGI settings for small character-select scenes were not researched.
