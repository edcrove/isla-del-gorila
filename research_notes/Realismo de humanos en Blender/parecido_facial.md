# Facial likeness from a concept sheet in a MakeHuman/MPFB → Godot pipeline

Scope: how to make an MPFB 2 head (hm08 topology, `game_engine` rig, clothes fitted) match a painted concept sheet (front-3/4, other 3/4, profile), using Blender-compatible tools. License status flagged for each option (game may be distributed commercially). Research date: 2026-10-26.

## Q1. KeenTools FaceBuilder for Blender — how it works, art references, topology, transfer, price/license

### Takeaway
FaceBuilder is the most direct "fit a head to several views with pinned landmarks" tool in Blender and is commercially usable, but it has no free tier (15-day full trial, then from US$19.99/month) and outputs its own head topology, so for MPFB it is a *shape source* that must then be wrapped onto the MPFB basemesh. KeenTools does not document painted/AI references; it says "photos and images".

### Cited Findings
- Product description: "A Blender add-on for creating realistic 3D portraits from images"; heads "can be used for ... creating look-alike 3D characters, MetaHumans and 3D avatars or exported in any supported format outside Blender." — [KeenTools FaceBuilder for Blender](https://keentools.io/products/facebuilder-for-blender)
- Page wording is "Create 3D heads using only photos and images"; nothing explicit about drawings, paintings or AI art. — [KeenTools FaceBuilder for Blender](https://keentools.io/products/facebuilder-for-blender)
- Topology/LOD: "Switch your model to high, mid and low poly any time when sculpting or exporting". No specific polycount is published on the page. — [KeenTools FaceBuilder for Blender](https://keentools.io/products/facebuilder-for-blender)
- Transfer to other topologies: KeenTools itself says "As a workaround, you can wrap the FaceBuilder mesh with the needed topology for further purposes." Built-in exports exist only for MetaHuman Creator ("Transfer unique shape and skin texture with compatible UV map directly to MetaHuman Creator") and CC4 ("Export FaceBuilder head to CC4 with just one click"). — [KeenTools FaceBuilder for Blender](https://keentools.io/products/facebuilder-for-blender)
- Pricing for FaceBuilder for Blender as a single add-on (post-July-2026 pricing): Freelancer Monthly US$19.99/month; Freelancer Annual US$15.99/month (US$191.88/year); Studio Annual US$699/year (floating). FaceBundle (FaceBuilder+FaceTracker) Freelancer Monthly US$29.99; FullBundle Freelancer Monthly US$39.99. — [KeenTools FaceBuilder for Blender](https://keentools.io/products/facebuilder-for-blender)
- Trial: "Free trial period for all new users is 15 days after first launch, with no restrictions or limitations." — [KeenTools FaceBuilder for Blender](https://keentools.io/products/facebuilder-for-blender); same 15-day trial stated on [download page](https://keentools.io/download/facebuilder-for-blender)
- Commercial use: "All subscriptions can be used for commercial work." "All results of your work with our products belong to you." "Can I sell models created with FaceBuilder? Yes!" — [KeenTools FaceBuilder for Blender](https://keentools.io/products/facebuilder-for-blender)
- After cancelling: "You will be able to open your projects and export your work results, but you will not be able to make any adjustments in your model with FaceBuilder." — [KeenTools FaceBuilder for Blender](https://keentools.io/products/facebuilder-for-blender)
- Open-source part: "The add-on is an open source adapter for KeenTools Core Library" (the core library is the licensed, closed part). — [KeenTools FaceBuilder for Blender](https://keentools.io/products/facebuilder-for-blender)
- KeenTools 2026.3 (Jul 21 2026): subscriptions became host-specific (separate for Nuke/Blender/Houdini/AE), new FullBundle tier, first price increase since Dec 2022; new keys require plugin 2026.3+. — [KeenTools 2026.3 news](https://keentools.io/news/2026-3)
- Older reference point: a Reddit thread cited a US$599 license price before the 2022 change, showing pricing has moved over time. — [Reddit r/blenderhelp](https://www.reddit.com/r/blenderhelp/comments/witdoe/a_alternative_to_the_facebuilder_addon_keentools/)

### Inferences
- Cheapest legal route for this project: one Freelancer Monthly month (US$19.99) or the 15-day trial to build both heads, export the meshes (export remains allowed after cancel), then do all MPFB work with free tools. Outputs are owned by the user, so there is no downstream license encumbrance.
- FaceBuilder solves pose + camera per image by pinning its own model's landmarks onto the image, so it should accept painted views as long as the painting is perspective-consistent. A concept painting is usually *not* consistent between views (the 3/4 and profile were painted separately), so expect to have to "split the difference" and to rely on fewer pins. The profile view will drive nose/brow/chin projection most strongly. This is untested; try it in the free trial before paying.
- The FaceBuilder head has its own topology. To keep MPFB topology, it must be wrapped (see Q5); FaceBuilder → MPFB is not a built-in path.

### Gaps
- No official KeenTools statement found on using drawings, paintings or AI-generated portraits; community reports were not located in the searches done.
- Exact FaceBuilder vertex counts per LOD were not found on the product page.

## Q2. Automatic fitting of MakeHuman targets to a reference (MPFB features, community scripts, DIY landmark optimisation)

### Takeaway
MPFB has no "fit to photo" or "fit targets to mesh" feature that I could find. It does have MakeTarget, which turns any edit of the basemesh (same vertex count) into a reusable `.target` slider. So the practical path is either (a) wrap the basemesh onto a reference head and save the result as a custom target (Q5), or (b) a DIY optimiser: detect 2D landmarks on each concept view with MediaPipe (Apache-2.0) and solve for MPFB target weights + camera so the projected basemesh landmarks match.

### Cited Findings
- MPFB custom target workflow: "Create and select a Basemesh and find the MakeTarget panel. Unless you know what you are doing, give the target the name 'PrimaryTarget' and click 'create'." ... "When satisfied, click 'save as file' -> 'save target'." Save under `data/custom` to get a separate "custom targets" category; "Restart blender, load your favorite character and find the 'custom targets' panel. Drag the slider to apply the target". — [MPFB docs: Creating a target](https://static.makehumancommunity.org/mpfb/docs/assets/creating_a_target.html)
- Helpers: "When creating larger modifications which might have an effect on clothes or rigging, it is important to remember to also move the helper geometry." "You can see the helper geometry by disabling or removing the mask modifier on the Basemesh." — [MPFB docs: Creating a target](https://static.makehumancommunity.org/mpfb/docs/assets/creating_a_target.html)
- Symmetry: symmetry is done by copying one side to the other, which "requires the basemesh to be in object mode rather than edit mode to have any effect". — [MPFB docs: Creating a target](https://static.makehumancommunity.org/mpfb/docs/assets/creating_a_target.html)
- The topology rule for a valid target: "never add or delete a vertex, face or edge. The topology must be absolutely preserved." "Save Target As" stores "all of the offset deviations of every vertice from the base mesh into the target file." Old-format targets from previous MakeHuman versions are not compatible. — [MakeHuman Community: Targets (MakeTarget)](https://static.makehumancommunity.org/assets/creatingassets/maketarget/targets.html)
- MPFB is "MakeHuman rebuilt as a Blender add-on. You get the same hm08 base mesh and the same target system driving it". — [3DxDEV: MPFB](https://3dxdev.com/tools/mpfb/)
- MediaPipe (provides the Face Landmarker / Face Mesh 478-landmark model) is Apache-2.0 licensed. — [google-ai-edge/mediapipe LICENSE](https://raw.githubusercontent.com/google-ai-edge/mediapipe/master/LICENSE)
- 3DDFA_V2 also outputs 68 2D/3D landmarks (code MIT), but its bundled BFM2009 shape model "is only for academic use. For commercial use, you need to apply for the commercial license". — [3DDFA_V2 README](https://github.com/cleardusk/3DDFA_V2); [3DDFA_V2 bfm/readme.md](https://raw.githubusercontent.com/cleardusk/3DDFA_V2/master/bfm/readme.md)

### Inferences
- DIY optimiser design (all free, commercially safe if only MediaPipe + own code are used):
  1. Run MediaPipe Face Landmarker on each concept view (front-3/4, 3/4, profile). MediaPipe is trained on photos; on painted faces it usually still detects but quality on a pure profile is poor, so hand-place (or correct) ~30-50 key landmarks per view (eye corners, nostrils, subnasale, nose tip, mouth corners, lip midline, chin, jaw angle, brow, ear top/tragus). A small manual landmark set is more reliable than 478 noisy points.
  2. Pick the corresponding hm08 vertex index for each landmark once (store as a JSON map). The hm08 mesh is fixed, so this map is reusable for every character.
  3. In Blender Python (or offline numpy with the target `.target` deltas loaded), parameterise: weights w for the ~40-80 relevant MPFB face targets (they are linear vertex offsets, so vertex positions = base + Σ w_i·Δ_i is cheap to evaluate), plus per-view camera (rotation, translation, focal length). Minimise reprojection error with `scipy.optimize.least_squares`, with bounds on w (slider ranges) and an L2 regulariser pulling w toward 0 to avoid caricature.
  4. Solve the camera first with the base head fixed (or with only global head-proportion targets), then release the face targets; alternate. This is a standard 3DMM-style fit, just with MPFB targets as the basis.
  5. Write the solved weights back through MPFB's modifier API (so the character stays a normal MPFB human), then optionally freeze residual hand-tweaks as a custom target (above).
- Limits: MPFB targets are a fixed, fairly coarse basis; a perfect landmark fit may still not "read" as the same person. The usual finish is a manual sculpt pass on top (Sculpt mode on a shape key, keep vertex count), saved as a custom target.
- Because targets are linear deltas, the same optimisation can fit the basemesh to a *3D* head (from FaceBuilder/AI) using 3D point-to-surface distances instead of 2D reprojection, which is more robust than 2D-only fitting from inconsistent paintings.

### Gaps
- No existing MPFB/MakeHuman "face from photo" or "fit targets to mesh" community script was found in this search; there may be old MakeHuman 1.x forum plugins not indexed.
- MediaPipe's detection quality on painted/stylised faces and pure profiles was not measured in any source found.

## Q3. 3D Morphable Model / monocular face reconstruction research (FLAME, DECA, EMOCA, MICA, SMIRK, HRN, 3DDFA_V2)

### Takeaway
These methods reconstruct a FLAME or BFM head from a single image (single-image shape is low-detail and biased toward the average face; painted input is out of distribution). Most are blocked for a commercial game by non-commercial licenses of either the code or the face model. The notable exception is the new FLAME 2023 Open model under CC-BY-4.0, but the pretrained regressors (DECA/EMOCA/MICA/SMIRK) were trained against older non-commercial FLAME versions.

### Cited Findings
- FLAME: "Released FLAME 2023 Open Model with the Open Source License (CC-BY-4.0); previous versions are only available for non-commercial research purposes" (news dated 11/25). — [FLAME website](https://flame.is.tue.mpg.de/)
- To download FLAME you "sign up under MPI-IS/FLAME and agree to the model license". — [FLAME-Universe](https://github.com/TimoBolkart/FLAME-Universe)
- DECA: "This code and model are available for non-commercial scientific research purposes"; requires the FLAME 2020 model; can export `.obj` (with `--saveObj True`) including a texture extracted from the input image. — [DECA GitHub README](https://github.com/yfeng95/DECA)
- EMOCA (v2): LICENSE is "Software Copyright License for non-commercial scientific research purposes". — [EMOCA LICENSE](https://raw.githubusercontent.com/radekd91/emoca/release/EMOCA_v2/LICENSE)
- INFERNO / EMICA (combination of DECA, EMOCA, SPECTRE and MICA): "available for non-commercial scientific research purposes". — [radekd91/inferno](https://github.com/radekd91/inferno)
- MICA: LICENSE is "Software Copyright License for non-commercial scientific research purposes". — [MICA LICENSE](https://raw.githubusercontent.com/Zielon/MICA/master/LICENSE)
- MICA's distinguishing feature: metrical face shape estimation that "leverages a face recognition network pretrained on large-scale 2D data". — [MICA project page](https://wojciechzielonka.com/mica/)
- SMIRK: code repository is MIT licensed (Copyright 2024 George Retsinas); it reconstructs 3D faces from monocular images with emphasis on expressions. — [SMIRK LICENSE](https://raw.githubusercontent.com/georgeretsi/smirk/main/LICENSE); [SMIRK project page](https://georgeretsi.github.io/smirk/)
- HRN (hierarchical representation network, "accurate and detailed face reconstruction from in-the-wild images"): code repo is Apache-2.0. — [HRN LICENSE](https://raw.githubusercontent.com/youngLBW/HRN/main/LICENSE); [HRN paper](https://arxiv.org/html/2302.14434v2)
- 3DDFA_V2: code MIT, but the modified BFM2009 model it ships "is only for academic use. For commercial use, you need to apply for the commercial license". — [3DDFA_V2 bfm/readme.md](https://raw.githubusercontent.com/cleardusk/3DDFA_V2/master/bfm/readme.md)

### Inferences
- SMIRK's MIT label covers its code only; SMIRK regresses FLAME parameters, so in practice it depends on an older FLAME release under the non-commercial academic license unless retrained against FLAME 2023 Open. HRN is similarly built on a BFM-type 3DMM, which carries its own academic license. Treat both as non-commercial for shipped assets unless that dependency is verified otherwise.
- Even for private reference use, single-image 3DMM results capture overall proportions but smooth away the very features that create likeness (nose shape, lid shape, lip outline). For a 3-view concept sheet, multi-view fitting (FaceBuilder or the DIY optimiser in Q2) is a better match than monocular regressors.
- Using one only as a "reference you look at" (not shipped and not wrapped into the asset) is lower risk, but wrapping its geometry into the game mesh makes the game asset a derivative. Avoid that with non-commercial models.
- If a 3DMM is wanted, the clean route is FLAME 2023 Open (CC-BY-4.0, attribution required) with your own optimiser (as in Q2) rather than the pretrained networks.

### Gaps
- Did not verify which FLAME version SMIRK's released checkpoints require, or the HRN model dependency, from their READMEs (fetch did not return those lines).
- No source evaluates any of these methods on painted or concept-art input.

## Q4. AI image-to-3D tools for heads (Hunyuan3D, TripoSR/Tripo, TRELLIS, Meshy, Rodin, CSM, Headshot, Avaturn, RPM)

### Takeaway
Generators give a dense, arbitrary-topology mesh (often 3/4-view-hallucinated and soft on facial features). They are only useful here as a 3D shape reference to wrap the MPFB basemesh onto. License-wise TRELLIS / TRELLIS.2 and TripoSR are MIT (cleanest). Meshy's free tier output is CC BY 4.0 (attribution required). Hunyuan3D's community license excludes the EU, UK and South Korea.

### Cited Findings
- Hunyuan3D-2 license: "THIS LICENSE AGREEMENT DOES NOT APPLY IN THE EUROPEAN UNION, UNITED KINGDOM AND SOUTH KOREA"; "Territory" means worldwide excluding those. — [Hunyuan3D-2 LICENSE](https://github.com/Tencent-Hunyuan/Hunyuan3D-2/blob/main/LICENSE)
- Hunyuan3D-2 and 2.1 community licences both exclude the EU, UK and South Korea. — [Contrast 3D](https://www.contrast3d.com/blog/hunyuan3d-licencia-union-europea/)
- Commercial use is allowed inside the licensed territory under the Tencent Hunyuan Community license (secondary summary). — [canirun.ai](https://canirun.ai/license/tencent-hunyuan-community/)
- TRELLIS.2-4B model card: "This model is released under the MIT License"; the pipeline exports GLB with PBR textures (example uses `texture_size=4096`, `remesh=True`, decimation target 1,000,000). — [microsoft/TRELLIS.2-4B on Hugging Face](https://huggingface.co/microsoft/TRELLIS.2-4B)
- TRELLIS: "MIT for the model and the majority of the code... (TRELLIS has a couple of non-MIT rendering submodules worth a quick check)". — [triposr.org blog](https://triposr.org/blog/free-image-to-3d) (secondary; the site is promotional for TripoSR)
- TripoSR LICENSE: MIT, "Copyright (c) 2024 Tripo AI & Stability AI". — [TripoSR LICENSE](https://raw.githubusercontent.com/VAST-AI-Research/TripoSR/main/LICENSE)
- Meshy: "If you are on a free plan, we grant you a CC BY 4.0 license instead"; suggested attribution "Model created with Meshy – CC BY 4.0 License"; paid plans give private ownership. — [Meshy help: commercial use](https://help.meshy.ai/en/articles/9992001-can-i-use-meshy-assets-commercially-license-copyright-explained); [Meshy pricing](https://www.meshy.ai/pricing)
- Meshy free allowance: 100 credits/month; 10 Meshy 6 Lite downloads/month; Meshy 6/7 downloads paid; outputs GLB, FBX, OBJ. — [Cinevva 2026 guide](https://app.cinevva.com/guides/ai-3d-model-generators) (secondary)

### Inferences
- For a likeness head, run a generator on the *front-3/4 view* (best feature visibility), then use the result only as a wrap target. Check the profile against the concept profile before wrapping; generators often flatten nose bridge and chin projection.
- Preferred order for this project: TRELLIS.2 (MIT, local, needs a strong NVIDIA GPU) → TripoSR (MIT, lower quality, light) → Meshy free (CC BY 4.0, attribution in credits) → Hunyuan3D only if the developer and distribution are outside EU/UK/KR and the territory clause has been reviewed.
- The user appears to be in a Spanish-speaking region (project names). If the game is sold on Steam worldwide, the Hunyuan territory clause is risky, because users/distribution in the EU are excluded.

### Gaps
- Not researched in this pass (insufficient tool budget): Tripo (hosted) output terms, Rodin/Hyper3D terms, CSM, Reallusion Character Creator Headshot 2 pricing/license, Avaturn, Ready Player Me (current service status unverified). Any claims about these should be checked before use.
- No source found benchmarking these tools specifically on realistic faces or painted portraits.

## Q5. Topology transfer / wrapping in Blender and baking into an MPFB target

### Takeaway
Wrap the MPFB basemesh (template) onto the reference head (target), output the result as a shape key on the basemesh, then save that shape key with MPFB MakeTarget as a custom `.target`. That keeps hm08 vertex order, UVs, rig weights, clothes fitting and Godot export unchanged. BWrap (Blender add-on, GPL, has a free edition with shape-key output) is the best fit. Faceform Wrap is the industry standard but costs US$570+ for commercial use.

### Cited Findings
- BWrap: "wrap an existing mesh onto a new scan, sculpt or character"; uses "Correspondence Points" (eyes, nose, mouth, ears, jawline); steps "Define important correspondences / Wrap / Refine directly inside Blender"; "Use Vertex Groups to exclude areas from wrapping or help parts keep their shape"; "Project textures and vertex paint from the Target onto your Template's UV maps". — [BWrap on Superhive](https://superhivemarket.com/products/bwrap)
- BWrap preserves structure: "each object retains its vertex order, UVs and vertex groups"; output options "Shape Key result, Result Strength, Apply and Remove". — [BWrap on Superhive](https://superhivemarket.com/products/bwrap)
- BWrap pricing/licence: BWrap Full US$29.99, BWrap Free US$0; "Free uses fixed Fast settings and Shape Key output, and still includes Apply and Create Object after wrapping"; licence GPL; supports Blender 4.5 – 5.2. — [BWrap on Superhive](https://superhivemarket.com/products/bwrap)
- Faceform Wrap (ex-R3DS): Indie (annual revenue under US$100K) node-locked US$570; Professional node-locked US$1070; floating US$1470; free for students/schools "for non-commercial purposes only... learning purposes only". — [Faceform](https://faceform.com/)
- R3DS Wrap described as "a topology transfer tool. It allows to utilize the topology you already have and transfer your new 3D-scanned data onto it." — [SCANable](https://scanable.com/introducing-r3ds-wrap-topology-transfer-tool/)
- Wrap 3.4 added a more accurate "BlendWrapping" mode and sculpting brushes. — [CG Channel](https://www.cgchannel.com/2019/06/r3ds-ships-wrap-3-4/)
- MPFB target save path and helper caveat: see Q2 citations — [MPFB docs: Creating a target](https://static.makehumancommunity.org/mpfb/docs/assets/creating_a_target.html)

### Inferences
- Recommended recipe for this pipeline:
  1. Build an MPFB human with the current body/age/gender settings, but set face targets roughly neutral. Duplicate the basemesh as the wrap template (no modifiers except what MPFB needs; disable Mask so helpers are visible).
  2. Import the reference head (FaceBuilder export, TRELLIS mesh or a sculpt). Scale and align it to the MPFB head: match eye-line height, interpupillary distance and head length, not just the bounding box.
  3. In BWrap, place correspondence points on eye corners, lid midpoints, nostrils, nose tip, mouth corners, lip midpoints, chin, jaw angles, ear points. Use a vertex group to lock everything below the neck plus the scalp/back of head if the reference has hair. Exclude the eye and mouth interiors (eyeballs, teeth, tongue and the mouth bag must not be wrapped onto a surface).
  4. Output as a shape key. Inspect around eyelids/lips; fix with Sculpt mode on the shape key (Smooth/Relax), and use Blender's Corrective Smooth or the MPFB symmetry tools if a symmetric face is wanted.
  5. Move helper geometry and joint cubes for the head (eyes, jaw) to stay consistent. MPFB docs warn helpers must follow larger changes or clothes/rig will misfit. Then MakeTarget → "PrimaryTarget" from this shape → "save target" into `data/custom`. The face becomes a "custom targets" slider (0–1) that the existing Python build script can set like any other target, so the build stays reproducible.
  6. Re-run the existing glTF export. The vertex count/order are unchanged, so Godot import, skin weights, clothes and animations are unaffected.
- Free alternatives without BWrap: Shrinkwrap (Project/Nearest Surface Point) applied as shape key after first roughly matching the shape with landmark-driven Lattice/Hooks or the DIY optimiser. Raw Shrinkwrap without correspondence slides features (e.g. lips onto nose), so guide it first. Surface Deform is for binding to a *deforming* cage of the same topology over time, not for fitting to a different-topology scan, so it is not the right tool for this step. "Mesh Data Transfer"-type add-ons transfer attributes/shape between meshes by projection and suffer the same sliding issue.
- Retopoflow is for drawing new topology and does not help, because the MPFB topology must be kept.
- Blend strength: saving the wrap as a target lets you dial 0.6–0.8 if the full wrap looks uncanny or carries reconstruction noise. This is a big advantage over destructive mesh edits.

### Gaps
- No tested report found of BWrap specifically with the MakeHuman hm08 basemesh (helpers/mask). Behaviour with MPFB's hidden helper geometry needs a test (likely exclude helpers via vertex group, then move joint cubes manually).
- Faceform Wrap platform support and feature details (Python/nodes, blendshape transfer) were not on the scraped page.

## Q6. Other likeness tips (camera focal length, lens distortion, proportions, image planes)

### Takeaway
I found no authoritative sources in this pass. The points below are standard practice, offered as inferences for the report writer to verify or present as practitioner advice.

### Cited Findings
- Artists sculpt likeness directly in Blender over references as a normal workflow (example tutorial "Sculpting likeness in Blender in 1 Hour"). — [YouTube: Kenny's Arts](https://www.youtube.com/watch?v=jLOyq0doR6A)
- FaceBuilder solves cameras automatically per image ("automatic camera set up for FaceBuilder in Blender", KeenTools 2.1.0 demo). — [KeenTools official demo](https://www.youtube.com/watch?v=MGILKtOvSII)

### Inferences
- Match the render camera to the painting: concept portraits are usually painted as if seen through a mild telephoto (roughly 85–135 mm full-frame equivalent). Comparing an MPFB render taken with Blender's default 50 mm at close range exaggerates the nose and shrinks the ears, which reads as "not the same person". Fit the focal length per view (the DIY optimiser in Q2 can solve it). Otherwise use about 85–100 mm and keep the head filling a similar fraction of the frame.
- Paintings have no lens distortion model, but artists often mix perspectives. Weight the profile view most for nose/brow/lip/chin projection and the 3/4 views for cheek volume and jaw width; do not try to satisfy all three exactly.
- Set up each concept view as a camera background image or an "Image as Plane"/Reference empty aligned to its solved camera, at partial opacity. Use wireframe or contour overlays (Freestyle or an outline shader) to compare silhouettes; silhouette and feature placement drive likeness more than surface detail.
- Check proportions in this order: (1) head length vs width and skull profile, (2) eye line height and interpupillary distance, (3) nose length (brow-to-subnasale) and projection, (4) mouth width relative to pupils, (5) chin/jaw. Fix global proportions with MPFB's head/face proportion targets before local features.
- Likeness also depends on non-geometry cues already in this pipeline: eyebrow shape/thickness, iris colour and size, lid line, hair line, and skin tone. A geometry fit with the wrong brows often still reads as a different person.
- Compare renders under flat, neutral lighting matching the painting's key light direction. Strong subsurface or AO changes perceived nose and cheek shape.

### Gaps
- Did not find and cite artist or academic sources for focal-length guidance, proportion canons or Blender reference-image setup (Blender manual pages were not fetched). These should be sourced before they are presented as fact.
