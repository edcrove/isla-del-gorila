# Realistic real-time hair (hair cards) and beards/stubble: Blender authoring, Godot 4 rendering

Scope: wavy medium-length male hair, female ponytail with face-framing wisps, short full beard. Pipeline: Blender (Python-generated cards) -> glTF 2.0 -> Godot 4.x. Current symptom: hair reads as a "blurry, matte, dark helmet" with no strand definition or highlights; beard only painted into skin albedo.

Research date: 2026-10-26. About 22 tool calls. Several sources (godotforums.org threads, MPG DiffLocks page) failed to load in full, so some details come from search snippets. Those are marked.

---

## 1. How professional hair-card workflows work (groom -> baked atlas -> layered placement) and what textures/resolutions are needed

### Takeaway
Professional cards are not made from a generic "strand atlas". They come from a strand groom that is baked into an atlas of clumps, with several maps (alpha, depth, root-tip, ID/random, flow/direction, AO, sometimes normal and translucency). The cards are then placed in ordered layers: scalp cap or painted cap, base/coverage, mid/volume, top/breakup, and support/flyaways. Typical atlases are 1K-4K per hairstyle, and 2K is common for hair plus beard in games.

### Cited Findings
- Epic's Hair Card Generator organises cards in "filters" per card group. Card groups can be "groom layers (blockout layer, mid layer, top layer, flyaways)". Flyaways are "a card with a single strand projected on it, used for details". Each filter exposes Num Clumps, Num Flyaways, Num Triangles and Num Textures. "A higher number of clumps generates more cards that are less wide, and a smaller number of clumps generates fewer, wider cards." "If the cards look jagged, increase the number of triangles." — [Epic: Hair Card Generator for grooms](https://dev.epicgames.com/documentation/unreal-engine/hair-card-generator-for-grooms-in-unreal-engine)
- Epic: if Num Textures is smaller than the number of cards, cards share textures. Texture Compression "compresses the texture along strand direction to save texture space". Reserved Texture Space LOD reserves a share of the atlas for later LODs. The core layer, for scalp coverage, "uses wide cards with less overall triangles" and few textures, which leaves texture space for the visible layers. Flyaways: "The tool creates one card per strand. Set Num Textures to 25, as the shape of the flyaways will be in geometry and not textures." — [Epic: Creating hair cards and LODs](https://dev.epicgames.com/documentation/unreal-engine/creating-hair-cards-and-lods-using-hair-card-generator) (quoted via search snippet)
- Unreal's Python `HairCardsTextureSettings` exposes `atlas_max_resolution`, `pixel_per_centimeters` and `length_texture_count`. Atlas density is driven by texel density per cm of strand. — [UE 5.1 Python API](https://docs.unrealengine.com/5.1/en-US/PythonAPI/class/HairCardsTextureSettings.html) (via search snippet)
- One packed map layout used in a shipped game's mod kit (inZOI, not MetaHuman) is "DIRO": Depth in R, ID in G, Root in B, Opacity in A, saved as a TGA with sRGB OFF. — [inZOI ModKit hair texture setup](https://mod-docs.playinzoi.com/docs/modkit-docs/modkit/project/caz/hair/05-texturesetup)
- A modern Blender baker (Curve-BStrands) outputs 10 maps per atlas: Albedo, Alpha (Opacity), Specular, Depth (Height), Normal, Root-Tip, Direction (Flow), ID, Ambient (AO) and Translucency. The atlas goes up to 8K. This is a good checklist of the full map set. — [Curve-BStrands, Superhive](https://superhivemarket.com/products/curve-bstrands)
- Hazel Brown's real-time hair tutorial series is ordered as Reference -> textures -> Placement: base layer -> volume -> depth -> breakup -> support/flyaways -> optimisation, which is the standard layering. — [Hazel Brown Realtime Hair (Gumroad)](https://hazelbrown.gumroad.com/l/realtimehair); [Part 2 textures](https://videohighlight.com/v/o-baNBDFxtM); [Part 8.1 placement/support](https://videohighlight.com/v/_4JCIYMVCQI)
- Vertex School's article "Hair cards: building the layers, establishing the strays" treats strays as a separate final layer. — [Vertex School](https://www.vertexschool.com/hair-cards-building-the-layers-establishing-the-strays) (title only seen)
- Polycount advice: intersecting cards is "not a problem whatsoever unless the eye can see it". Tapering thick-to-thin outward works. "You want some sort of cap under ur cards... this can be separate piece of geo or painted straight onto the head." Duplicating a single strand with slight offsets gives a flat strand a more 3D look. — [Polycount WIP hair card feedback](https://polycount.com/discussion/238470/wip-hair-card-i-need-some-feedback); [Polycount hair cards feedback](https://polycount.com/discussion/229915/hair-cards-feedback) (via search snippets)
- On resolution: a Blender add-on tutorial bakes the game hair-card atlas at 1024 (Albedo, Alpha, Root-Tip). A commercial low-poly character uses one 2048x2048 set for hair plus beard. — [Keratin Hair Card Studio docs](https://superhivemarket.com/products/hair-card-studio/docs); [RenderHub Hair and Beard Cards](https://www.renderhub.com/cg-studiox/hair-and-beard-cards)
- A Polycount comment says a flow map is not needed if all cards flow straight vertically or horizontally in UV space. Splayed or rotated UV islands need one. — [Polycount comment](https://polycount.com/discussion/comment/2412111/) (via search snippet)
- Cyberpunk 2077 modding docs describe vertex colour used on hair cards (per-card gradient/ID data) as part of a shipped AAA hair pipeline. — [REDmodding wiki: Vertex Color and Hair](https://wiki.redmodding.org/cyberpunk-2077-modding/for-mod-creators-theory/3d-modelling/hair-modeling-beginner-tutorial/vertex-color-and-hair) (title only seen)

### Inferences
- Likely root causes of the "dark matte helmet" in the current pipeline, inferred by comparing the sources with the described setup:
  1. A 10-strand atlas from a PBR pack has no clumps, no depth and no per-strand ID. Every card looks identical and flat, so there is no breakup.
  2. There is no Root-Tip gradient, so there is no darkening at the roots or thinning toward the tips. Cards stay uniformly opaque near the scalp and uniformly dark.
  3. There is no anisotropic specular highlight (see Q3), so the hair reads as matte.
  4. Alpha hash without TAA renders as noise. With mipmapping, alpha coverage also collapses at distance and the cards look blurry and thin.
  5. There are probably too few layers: no separate stray/flyaway layer and no silhouette breakup.
- Recommended minimal map set for Godot. Each map maps directly to a StandardMaterial3D slot or a custom-shader uniform:
  - Albedo, or a single grey strand map tinted in the shader.
  - Alpha (opacity).
  - Root-Tip gradient, used to darken the root colour, fade alpha at the tip and lower specular at the root.
  - Per-strand ID/random, used for colour and roughness variation.
  - Depth, used as fake AO and for highlight shifting.
  - Flow/Direction, only if UV islands are not axis-aligned.
  Pack Root/ID/Depth/AO into one linear (non-sRGB) RGBA, like the DIRO layout above.
- Atlas size for an indie game: one 2048x2048 atlas per hairstyle (male hair, female ponytail) is enough. The beard can share the male atlas or use a 1024 atlas. Strands should be thin enough at 2K to read as individual strands, not 3-4 px blurry ribbons.
- Atlas content for the target looks: 6-10 clump strips of varying width and density (wide dense ones for base, medium ones for mid, thin sparse ones for top). Add 4-6 single- or few-strand flyaway strips and 2-3 short "wisp" strips for the face-framing strands. For wavy hair, bake some clumps with slight lateral waviness and add the large-scale wave in card geometry.

### Gaps
- Epic's own MetaHuman hair-card texture channel list (which maps, which channels) was not confirmed. The Hair Card Generator page does not enumerate maps.
- No authoritative per-layer card counts or triangle budgets were found. Epic gives no numbers.

---

## 2. Blender tools to do this (native hair curves/Geometry Nodes, add-ons, baking in Cycles; free alternatives; free/CC0 atlases and assets)

### Takeaway
Blender's native hair-curves system (Geometry Nodes hair node groups) can produce the groom for free. Daniel Bystedt's free GN setup converts curves to cards. Baking a clump atlas can be done by hand in Cycles (free) or with cheap GPL add-ons (Curve-BStrands $19, Hair Tool $52+, plus FiberBake, Keratin, Simple Hair Cards and others). Truly CC0 hair-card atlases are rare. Only one confirmed CC0 alpha pack was found, and most free packs carry attribution or no-resale conditions.

### Cited Findings
- Blender 5.2 LTS manual lists built-in Hair node groups:
  - Deformation (Blend, Displace, Frizz, Hair Curves Noise, Roll, Rotate, Shrinkwrap, Smooth, Straighten, Trim)
  - Generation (Duplicate Hair Curves, Generate Hair Curves, Interpolate Hair Curves)
  - Guides (Braid, Clump, Create Guide Index Map, Curl)
  - Read (Attachment Info, Curve Info, Curve Root, Curve Segment, Curve Tip)
  - Utility (Attach Hair Curves to Surface, Redistribute Curve Points, Restore Curve Segment Length)
  - Write (Set Hair Curve Profile)

  — [Blender Manual: Hair Nodes](https://docs.blender.org/manual/en/latest/modeling/geometry_nodes/hair/index.html)
- Daniel Bystedt's free Geometry Nodes "Hair Cards from Curves" takes hair curves, a hair-card mesh and a surface (head). Cards deform along the curves, card twist aligns to the surface, and length, direction and volume are adjustable. It is free on Gumroad. The article states no licence, and UV/atlas support is not mentioned. — [80.lv article](https://80.lv/articles/free-hair-cards-from-curves-setup-for-blender); [Gumroad download](https://3dbystedt.gumroad.com/l/hairCardsFromCurves); [CG Channel](https://www.cgchannel.com/?p=156171) (snippet says Blender 3.6+)
- Hair Tool (Bartosz Styperek): $52+ on Gumroad with 955 ratings. It generates and models hair cards, bakes textures with channel packing, makes manual or automatic UVs, and builds bones with jiggle preview. v4.x targets Blender 4.2+ and v3.x targets 3.6-4.1. — [Hair Tool Gumroad](https://bartoszstyperek.gumroad.com/l/hairtool) (via search snippet)
- Curve-BStrands: $19, GPL. It needs Blender 5.1+ (tested 5.1 and 5.2) and bakes 10 maps (listed in Q1) at up to 8K. "Create UV-Ready Cards" builds one card per UV slot. Companion "Agile Hair Cards" is in development. — [Curve-BStrands](https://superhivemarket.com/products/curve-bstrands); [docs](https://superhivemarket.com/products/curve-bstrands/docs)
- FiberBake: a self-contained hair-card suite that bakes up to 12 maps in one Cycles bake (paid, price not checked). — [FiberBake, Superhive](https://superhivemarket.com/products/fiberbake-hair-cards)
- Keratin Hair Card Studio bakes an atlas with Albedo, Alpha and Root-Tip to an output folder with cards.json. Its tutorial uses a 1024 atlas. Paid. — [Keratin docs](https://superhivemarket.com/products/hair-card-studio/docs)
- Other paid Blender options seen: Simple Hair Cards (built-in UV editor for atlas cells), LS Hair Card Tool (GN-based, Blender 4.2+), Tuftwork (beta), Facial Hair Toolkit (beards) and GBH Tool. Prices were not verified. — [Simple Hair Cards](https://superhivemarket.com/products/simple-hair-cards); [LS Hair Card Tool](https://blendermarket.com/products/ls-hair-card-tool); [Tuftwork](https://superhivemarket.com/products/tuftwork); [Facial Hair Toolkit](https://www.blendermarket.com/products/facial-hair-toolkit/docs); [GBH Tool](https://superhivemarket.com/products/gbhtool)
- Free/CC0 hair textures:
  - "Hair Alphas For Days" on OpenGameArt is CC0: transparent PNG plus B/W versions at 2048x2048. — [OpenGameArt](https://opengameart.org/content/hair-alphas-for-days-hair38png)
  - A free 4096px hair alpha set on Gumroad allows commercial use, "don't re-sell these as is". — [xonic Gumroad](https://xonic.gumroad.com/l/NXjjB)
  - A free cartoon hair pack (about 50 textures) requires credit and no resale. The search summary did not say which listing this was. Candidates are [olivervrc Gumroad](https://olivervrc.gumroad.com/l/kajuj) and [3dexpertpro Gumroad](https://3dexpertpro.gumroad.com/l/haircard1); unverified.
  - A Payhip anime hair set requires a link back. — [Payhip](https://payhip.com/b/kq6R1)
  - Shy Neko requires credit and bans editing and sharing. — [shyneko Gumroad](https://shyneko.gumroad.com/l/Haircards)
  - An itch.io 4K hair texture set is name-your-price, with no licence visible in results. — [rrfreelance itch.io](https://rrfreelance.itch.io/hair-textures)
- Paid hair-card hairstyles and beards exist (RenderHub "MetaHuman-compatible" short/wavy/pompadour cards; Superhive "Beard and Mustache Part 2-10", from about $15 personal use). These are commercial licences, not CC. — [RenderHub short wavy hair cards](https://www.renderhub.com/khaloui/short-wavy-hair-cards-for-metahuman-game-ready-hairstyle-l); [Superhive Beard and Mustache Part 3](https://superhivemarket.com/products/beard-and-mustache-part-3---professional-realtime-hair-card-)
- Blender's Hair BSDF gained a tangent input so that a "Tangent calculated from UV" keeps tangent space continuous. This is relevant when previewing anisotropy in Blender before export. — [Blender source commit (via search snippet)](https://projects.blender.org/archive/blender-archive/src/commit/57b7833d1eff5e11bbdec654ff09fb24263cc055)

### Inferences
- A free pipeline that fits the existing Python-script approach:
  1. **Groom.** Add a Curves object on the MakeHuman scalp. Use Generate Hair Curves, then Interpolate, Clump, Curl (for waves), Frizz and Trim.
  2. **Bake the atlas in Cycles.** Make a separate "bake groom": 8-12 flat clumps laid side by side on a plane with an orthographic camera. Render passes with Cycles (Principled Hair or emission shaders):
     - Alpha: the alpha pass.
     - Depth: a Z or Mist pass.
     - Root-Tip: Curve Info "Intercept" (or the GN `Curve Root/Tip` / parameter attribute) output as emission.
     - ID: Curve Info "Random" as emission.
     - Flow: tangent as emission, if needed.

     This replicates what the paid bakers do, at the cost of scripting time.
  3. **Build cards.** Use Bystedt's GN setup, or extend the existing Python generator, to place cards along a sparse set of guide curves (one card per clump). Assign each card a UV rectangle of a matching atlas clump (wide clumps for base, narrow for top, single strands for flyaways). Orient V = root->tip so no flowmap is needed.
- If time matters more than $19-52, Curve-BStrands (GPL, cheap, Blender 5.1+) or Hair Tool (Blender 4.2+) removes most of the manual baking work. The add-on's GPL licence does not by itself impose GPL on baked textures. This was not confirmed on the vendor pages, so check.
- Avoid "MetaHuman-compatible" assets for a non-Unreal game: Epic's MetaHuman licence historically restricts use to Unreal Engine (not verified in this session, so check before using).

### Gaps
- No free, open-licence, full hair-card hairstyle (geometry plus atlas) for realistic men's or women's hair was found. BlenderKit, Sketchfab CC-BY and MakeHuman community assets were not searched successfully in this session.
- The licence of Bystedt's GN file (Gumroad) is not stated in the article.
- The minimum Blender version for the hair node-group assets was not confirmed. Memory says 3.5, but no source was retrieved.

---

## 3. Rendering in Godot 4 (alpha modes, A2C, sorting, TAA/FSR, anisotropy plus flowmap, Kajiya-Kay/Marschner, backlight/transmission, community shaders, known issues)

### Takeaway
In Godot 4, two setups work well. Alpha Scissor (threshold about 0.5) with Alpha Antialiasing "Alpha Edge Blend" (alpha-to-coverage) and MSAA 2x/4x gives crisp, shadow-casting, sort-free cards. Alpha Hash only looks good with TAA or FSR2 resolving the dither. Add Anisotropy (built in, Filament-style), with UVs running root->tip or a flowmap. Add Backlight for rim/transmission. For better highlights, use a custom Kajiya-Kay or the MIT-licensed Marschner port. Outer flyaways can optionally use Depth Pre-Pass alpha blending.

### Cited Findings
- Godot StandardMaterial3D transparency modes:
  - **Alpha:** blended, slow, cannot cast shadows.
  - **Alpha Scissor:** pixels below the threshold are not drawn. It is faster, avoids most sorting issues and casts shadows.
  - **Alpha Hash:** dithered "all or nothing" transparency that casts shadows.
  - **Depth Pre-Pass:** "renders the object's fully opaque pixels via the opaque pipeline first, then renders the rest with alpha blending". Sorting is "mostly correct" and it casts shadows.

  Docs: Alpha Hash "is suited for realistic-looking hair", while stylized hair "may work better with alpha scissor". — [Godot docs: StandardMaterial3D](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)
- Alpha Antialiasing (Scissor/Hash only):
  - **Alpha Edge Blend** = alpha to coverage, for a smooth transition.
  - **Alpha Edge Clip** = alpha to coverage plus alpha to one, sharp but antialiased.
  - "Alpha Antialiasing Edge must always be set to a value that is strictly below the alpha scissor threshold." Defaults: edge 0.3, threshold 0.5.
  - Use MSAA 3D of at least 2x.

  — [Godot docs: StandardMaterial3D](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)
- Godot docs on rendering limitations: MSAA does not antialias alpha-tested texture edges unless material alpha antialiasing is enabled. FXAA, TAA and supersampling antialias them regardless. — [Godot docs: 3D rendering limitations (es mirror)](https://godot-es.readthedocs.io/es/4.x/tutorials/3d/3d_rendering_limitations.html)
- Godot PR #40364 (merged Nov 2020) added Alpha Hash, Alpha-to-Coverage and mipped antialiased edges to the Vulkan renderer, aimed at hair and foliage. PR #71261 notes alpha edge AA helps aliasing under scissor or hash, and that scissor can use the depth prepass for correct sorting. — [PR #40364](https://github.com/godotengine/godot/pull/40364); [PR #71261](https://github.com/godotengine/godot/pull/71261)
- NVIDIA "Hashed Alpha Testing" (Wyman & McGuire 2017) is the technique behind Alpha Hash. It is designed to give stable noise that reduces temporal flicker, and it is meant to be resolved by temporal AA. — [NVIDIA paper](https://research.nvidia.com/sites/default/files/pubs/2017-02_Hashed-Alpha-Testing/Wyman2017Hashed.pdf)
- A Godot forum answer says hair is usually done with alpha scissor plus dithering and TAA to hide grain. Enabling TAA affects the whole viewport. — [Godot forum: eyelash thread](https://forum.godotengine.org/t/why-the-eyelash-for-a-3d-character-is-so-huge/71990) (via search snippet)
- A Godot forum thread suggests using TAA/FSR2 to reduce alpha-hash noise, or switching the shader to `ALPHA_SCISSOR_THRESHOLD = 0.5` instead of `ALPHA_HASH_SCALE`. — [godotforums: Marschner hair Godot](https://godotforums.org/d/36563-marschner-hair-godot) (via search snippet; the page failed to load)
- Anisotropy in StandardMaterial3D "changes the shape of the specular blob and aligns it to tangent space... commonly used with hair... works especially well when combined with flowmaps." — [Godot docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)
- A forum post says Godot 4's rewritten BaseMaterial3D anisotropy matches Filament's. The flowmap reading is: R = X and G = Y tangent distortion, 128 = no distortion, blue ignored, and alpha can scale anisotropy strength. This is secondhand from shader code, not official docs. — [godotforums: anisotropic hair with flow map](https://godotforums.org/d/28464-how-to-do-anisotropic-hair-mesh-with-flow-map); [Godot Q&A](https://ask.godotengine.org/123223/how-to-do-anisotropic-hair-mesh-with-flow-map) (via search snippets)
- Backlight "controls how much light from the lit side is transferred to the dark side... works well for thin objects such as plant leaves, grass, human ears". Subsurface scattering is Forward+ only. — [Godot docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)
- Cull mode: glTF imports from Blender often come in with Cull Disabled (double-sided), which costs performance. Hair cards usually need double-sided. — [Godot docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)
- Depth Draw "Depth Pre-Pass" is recommended for "transparent grass or tree foliage". — [Godot docs](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)
- Community shaders:
  - **Marschner-Hair-Godot** (LiveTrower), MIT licence: a Marschner BSDF adaptation of the "Frostbitten" hair WebGPU implementation that also references the UE approach and Kajiya-Kay. A forum reply says flowmap and automatic tangent mapping were later implemented. The Godot version is not stated. — [GitHub LiveTrower/Marschner-Hair-Godot](https://github.com/LiveTrower/Marschner-Hair-Godot); [forum thread](https://godotforums.org/d/36563-marschner-hair-godot)
  - **Kajiya-Kay shader** adapted from a Chinese blog by a forum user who says it "may have errors". — [godotforums: Kajiya-Kay hair rendering](https://godotforums.org/d/33625-kajiya-kay-hair-rendering)
  - **Bauxitedev godot-hair-shader:** places individual hairs via script, which the author says is "probably too slow" in practice. — [GitHub Bauxitedev/godot-hair-shader](https://github.com/Bauxitedev/godot-hair-shader)
  - godotshaders.com only has a toon hair shader (SimpleToonHair, Godot 4.1), not a realistic one. — [godotshaders SimpleToonHair](https://godotshaders.com/shader/simpletoonhair)
- A third-party engine's (Galacean) digital-human hair shader doc is a reference implementation of the dual-shifted Kajiya-Kay highlights (primary/secondary shift using a shift texture). — [Galacean hair shader docs](https://galacean.antgroup.com/engine/en/docs/graphics/material/builtinShaders/digitalHuman/hair) (title only seen)

### Inferences
- Concrete Godot 4 recipe A, crisp and cheap (recommended first try under "simplest thing first"):
  - StandardMaterial3D, Transparency = Alpha Scissor, threshold 0.5.
  - Alpha Antialiasing = Alpha Edge Blend, edge 0.3.
  - Project setting `rendering/anti_aliasing/quality/msaa_3d` = 4x (2x minimum).
  - Cull = Disabled.
  - Albedo from the atlas, with root darkening multiplied in.
  - Roughness about 0.35-0.5 and Specular about 0.5-0.7. Metallic 0.
  - Anisotropy enabled at 0.6-0.8, with a flowmap only if UVs are not root->tip vertical.
  - Backlight enabled, a warm colour about 0.2-0.4 of the hair colour.
  - AO texture from the Depth/AO bake.

  This removes the dithering "fuzz" and the blurry look caused by hash without TAA. These numbers are starting points from general practice, not from a source.
- Recipe B, softer and closer to AAA: Alpha Hash plus TAA (or FSR2 at quality). Use it only if TAA is acceptable for the whole game, given ghosting and the softness it adds everywhere.
- Recipe C, for face-framing wisps and flyaways: a second material with Transparency = Alpha plus Depth Draw = Always or Depth Pre-Pass on a separate small mesh. This gives soft, sub-pixel tips. Because these surfaces are small, sorting errors are rarely visible.
- Anisotropy needs tangents. Export glTF with tangents enabled (Blender exporter: Data > Mesh > Tangents) or Godot will generate them. Make the UV V axis point root->tip on every card so the default tangent direction runs along the strand. Godot's anisotropy stretches the highlight along the tangent; if the highlight runs the wrong way, rotate UVs 90 degrees or use the flowmap. This is an inference from the Filament model; verify in the editor.
- Mipmaps erode alpha-tested coverage with distance, so cards get thinner and more transparent. Fixes: bake alpha with slightly fatter strands, use the scissor threshold around 0.3-0.4 on far LODs, or apply alpha-to-coverage, which PR #40364 says is "mipped antialiased edges". Godot has no built-in "preserve alpha coverage" mip option that was confirmed here.
- Custom shader path: start from StandardMaterial3D (Inspector > Convert to ShaderMaterial). Replace specular with two shifted Kajiya-Kay lobes in `light()`:
  - Primary: white, shifted toward the tip.
  - Secondary: tinted by hair colour, shifted toward the root, broader.
  - Shift each lobe by the ID/random map.

  This is what the Galacean doc and the classic ATI/Scheuermann approach describe. The Marschner port (MIT) is the more physical option and can be read for reference.

### Gaps
- No Godot GitHub issue specific to hair-card artefacts (alpha hash plus TAA ghosting, A2C plus shadows) was retrieved.
- The official StandardMaterial3D docs do not document the flowmap channel convention. Only the forum claim was found.
- No confirmation that the current Marschner-Hair-Godot repo includes the flowmap fix or targets Godot 4.3+.
- Whether Godot 4.x has a transmittance option separate from Backlight was not confirmed in this session.

---

## 4. Beards and stubble in real time (painted stubble, shells/fins, short beard cards, jawline fuzz; AAA practice; cheap replication)

### Takeaway
Shipped characters layer a beard in three parts: painted stubble or shadow in the skin albedo and normal (the "shadow" of hair under the skin), short dense beard cards following the face (often 1-2 layers lying almost flat), and thin "fuzz" or flyaway cards along the jaw, chin and moustache silhouette. Stubble-only looks stay as texture plus normal, sometimes with shells. Few public AAA breakdowns exist. Commercial beard-card packs and tools (FuzzCard, Facial Hair Toolkit) show the same structure.

### Cited Findings
- Commercial game-ready beard packs are built as hair cards with high-res textures. Examples: a Superhive series with Kratos-style, Viking and Santa beards as OBJ, from about $15 personal use; a KhitrovArt short boxed beard plus moustache as UE4/5 hair cards with textures made in FiberShop. — [Superhive Beard and Mustache Part 3](https://superhivemarket.com/products/beard-and-mustache-part-3---professional-realtime-hair-card-); [KhitrovArt short boxed beard](https://forums.unrealengine.com/t/khitrovart-real-time-short-boxed-beard-with-mustache-hair-cards-game-ready-facial-hair/2833447)
- FuzzCard (3ds Max tool, Flipped Normals) is designed for "fur, beard stubble, feathers and microstrands". Short micro-cards are a recognised approach to stubble and fuzz. — [Flipped Normals FuzzCard](https://flippednormals.com/product/fuzz-cards-for-3dsmax-60617)
- Blender's Facial Hair Toolkit (paid) exists for beard authoring. — [Facial Hair Toolkit docs](https://www.blendermarket.com/products/facial-hair-toolkit/docs)
- A Schell Games post explains hair cards using a Naughty Dog image of Nathan Drake's cards (credited to Frank Tzeng). This is general context, not a TLOU2-specific beard breakdown. — [Schell Games blog](https://sglabs.schellgames.com/tagged/hair)
- RenderHub "Hair and Beard Cards" packs hair and beard into a single 2048 texture set. — [RenderHub](https://www.renderhub.com/cg-studiox/hair-and-beard-cards)

### Inferences
- Cheap but convincing beard recipe for Blender to Godot (short full beard):
  1. **Skin layer.** Paint a beard-shadow mask in the head albedo: darken and desaturate toward the hair colour, plus tiny dots at follicle density. Add a fine-noise normal and a roughness bump (higher roughness in the beard area). This is the existing paint; keep it as the base.
  2. **Beard cards.** Generate 150-400 small cards (about 0.8-1.5 cm long, 2-6 mm wide) via the same GN/Python generator, using hair curves grown on a duplicated jaw/cheek/chin/upper-lip region of the head mesh. Use a density map painted from the beard mask. Use 2 layers: an inner layer lying nearly flat (5-15 degrees off the skin) and an outer layer at 20-35 degrees for volume. Strands should follow real growth direction: downward on cheeks, down and forward under the jaw, outward from the philtrum on the moustache.
  3. **Silhouette fuzz.** Add a few dozen single-strand or 2-3-strand cards along the jawline, chin and moustache edge, pointing slightly outward, so the profile silhouette is broken.
  4. **Material.** Use the same hair material as the head hair (Alpha Scissor plus A2C, anisotropy, backlight), with slightly higher roughness. Beard hair is coarser and less shiny.
- Shells (stacking N offset copies of the jaw region with a noise alpha) are an alternative for a 2-5 mm stubble look. In Godot, shells would be N extra meshes or a vertex-shader inflate with `ALPHA_SCISSOR` per layer. They are cheap at 4-8 layers but look poor at grazing angles. For a "short full beard", cards beat shells.
- Rigging: cards must be weighted to the head/jaw bones (copy weights from the MakeHuman head) so the beard follows jaw animation.

### Gaps
- No public technical breakdown was found for The Last of Us Part II, RDR2 or MetaHuman beards. Searches returned only facial-animation articles and product listings. A follow-up could target GDC Vault ("Strand-based hair in Frostbite", "RDR2 character") or the MetaHuman Creator beard docs.
- No sourced figures for typical beard card counts or angles. The numbers above are practitioner estimates.

---

## 5. Generating hair from a reference image (AI/automated tools) and usability

### Takeaway
Research methods that reconstruct 3D hair strands from one image exist and are improving: NeuralHDHair (2022), HairStep (CVPR 2023), DiffLocks (CVPR 2025, data and code released per its authors), and Im2Haircut (2025). They output strand polylines, not game-ready cards. They need a GPU, Python and research-licence code, and would still need curve import into Blender plus card generation. For an indie pipeline they can at best supply a groom that is then carded with the Q2 workflow. Licences were not confirmed and are often non-commercial for academic code.

### Cited Findings
- HairStep (CVPR 2023) proposes a strand-map plus depth-map intermediate representation to transfer synthetic training to real images for single-view 3D hair modelling. It notes NeuralHDHair's code "has not been released", so the authors reimplemented it. — [HairStep arXiv 2303.02700](https://arxiv.org/pdf/2303.02700)
- NeuralHDHair (2022) does automatic high-fidelity hair modelling from a single image using implicit neural representations. — [arXiv 2205.04175](https://arxiv.org/pdf/2205.04175)
- DiffLocks (CVPR 2025) generates 3D hair from a single image with diffusion models, and the authors state data and code are available on their project page. — [CVF open access: DiffLocks](https://openaccess.thecvf.com/content/CVPR2025/html/Rosu_DiffLocks_Generating_3D_Hair_from_a_Single_Image_using_Diffusion_Models_CVPR_2025_paper.html); [MPG publication page](https://is.mpg.de/publications/difflocks-2025) (page blocked by bot check; claim from search snippet)
- Im2Haircut (arXiv Sept 2025) does single-view strand-based hair reconstruction for human avatars, with a project page for code. — [arXiv 2509.01469](https://arxiv.org/html/2509.01469v1)

### Inferences
- Practical use for this project: generate a strand groom from the concept painting (DiffLocks or Im2Haircut, if code and weights run locally), convert the output (typically per-strand point arrays) into a Blender Curves object via Python, then use those curves as guides for the card generator. This is a multi-day research integration with uncertain licence. Hand-grooming with Blender's hair nodes guided by the painting in an image-empty is probably faster for 2-3 characters.
- A painted concept typically shows idealised, non-photographic hair. Single-image methods trained on photos may produce inconsistent results on paintings.
- Low-tech "image to hair" option: use the concept painting as a colour reference only. Sample hair base, root and highlight colours, then bake the atlas albedo in those colours. Most of the perceived likeness comes from colour, silhouette and highlight placement, not exact strand topology.

### Gaps
- Licences for DiffLocks, HairStep and Im2Haircut code were not retrieved. GitHub repo pages were not found by search, and MPG pages are bot-protected. Many MPI/Meshcapade research releases use non-commercial licences, which must be checked before shipping.
- No commercial "image to hair cards" product was found in this session (e.g. a hypothetical AI groom service).
- Whether any of these tools has a Blender importer was not confirmed.
