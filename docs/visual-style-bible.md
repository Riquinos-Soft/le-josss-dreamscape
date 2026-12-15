# Dreamscape Visual Style Bible

Version: 1.1 | 2026-12-15. Developer direction: Secret of Evermore is the primary artistic reference. New numerical suggestions are calibration targets, not claims of developer visual acceptance.

## 1. Creative identity and authority

Dreamscape is a recognizable real world fractured by dreams. Authored stylized 3D geometry, crisp low-resolution pixel artwork, restrained detail, tactile objects, and a warm, mysterious atmosphere. Reality provides the anchor; anomalies provide contrast. Favor memorable places and readable interactions over realism. The game is not a GIS viewer, voxel sandbox, or photorealistic simulator.

Follow the [design contract](design-contract.md), [place authoring](place-authoring.md), and [Spec 019](specs/019-coherent-pixel-environment.md). Secret of Evermore (SNES, 1995) is the primary artistic target for new scenes, NPCs, creatures, props and effects, superseding the earlier multi-reference direction. Jacobo Risa is the current in-game environment comparison baseline; canonical Joss/Lucas atlases remain the technical and character-identity baseline. Where existing visuals differ from the new artistic target, document the gap and improve only the authorized new or changed assets; do not silently replace established characters or scenes. Use original artwork; never import commercial game sprites, tiles, portraits, audio or maps. Preserve existing accepted work. Do not promote rejected V2 art or unaccepted experiments to canonical status. Use the latest explicit developer decisions for conflicts; document them.

The desired balance is a richly handcrafted 16-bit-era action RPG with real-world proportions and occasional impossible architecture. Secret of Evermore is the single primary visual benchmark; Ultima Online may inform interaction design only, not the visual style. Dream effects should feel intentional rather than random.

### Evermore visual signature

- Oblique overhead compositions with a strong sense of depth: visible ground planes, facade faces, overlapping foliage and meaningful foreground occlusion. Achieve the impression using the existing 3D world and camera, not a new tile engine.
- Earthy, nuanced color ramps, dark colored shadows and selective warm highlights. The mood can be lush, eerie or melancholic, never uniformly desaturated or neon.
- Rich, hand-pixelled environments: irregular stone blocks, leaf masses, worn paths, root shapes, water edges, timber grain and small environmental storytelling details. Group pixels into shapes; add medium-scale detail where it communicates material or place.
- Organic asymmetry and selective dithering, with crisp silhouettes, distinct material ramps and restrained outlines. Avoid uniform grid-like repetition, procedural speckle and smooth vector gradients.
- Compact expressive human sprites, readable monsters and purposeful animation. Distinct anatomy and directional shading, not modern kawaii/chibi redesigns or flat generic icons.
- Use painted depth and local contrast to make a scene feel authored, even when geometry is generated. A low-poly blockout with a pixel filter is insufficient.
- The goal is the visual language of Evermore, not a replica of its assets, characters, maps, screen resolution or exact SNES hardware restrictions.

## 2. Camera, scale and pixels

- Keep the existing elevated orthographic camera as the default. Preserve optional perspective mode from [Spec 024](specs/024-third-person-camera.md); inspect both when a new asset exposes angle-dependent problems.
- One Godot unit equals one metre. Do not change global camera zoom, projection, sprite scale or movement to make a new asset fit.
- Match visible pixel clusters at the actual gameplay camera. Prefer nearest sampling, stable local-space texture grids and integer-aligned source artwork. Avoid blurry interpolation, crawling patterns, photographic noise and a full-screen mosaic used to conceal inconsistent artwork.
- Current environment material reference: 12 samples per metre, discrete shade bands. Current human reference: 64x64 cells, maximum 48px body height, feet at y=60, 0.0375 m/pixel. These are distinct established systems; do not force every asset to use the same numerical texture resolution.
- Match silhouette, contact with ground, apparent density and distance readability against the canonical characters and current Jacobo Risa scale, then assess the authored composition and material detail against representative Secret of Evermore gameplay references. Do not copy source pixels.

## 3. Palette and value hierarchy

Extract actual color ramps from canonical runtime art before adding colors, then calibrate new original ramps against the Evermore target. Use hue shifts in shadows and lights rather than changing brightness alone. Use muted granite/earth, olive and sage vegetation, slate roofs, deep blue night, warm amber lights and sparing magical accents. Illustrative seed colors only (not sampled from the game): granite #8D8880, shadow #514D51, slate #485664, sage #68775B, earth #927253, light #D8CBB0, night #242C43, amber #E4B66E, anomaly #A899CA. Never globally replace the current palette with these seeds.

Use 3–5 deliberate shade bands as an initial target for ordinary surfaces, with additional controlled shades for focal materials where the Evermore-like richness requires it; reserve high saturation and brightest highlights for focal points. Distinguish interactable, friendly and hostile silhouettes through form and motion as well as color. No arbitrary biome-wide palette reset. Avoid using outlines as a universal fix: follow the outline and edge treatment of the concrete canonical reference.

## 4. Detail budget and composition

| Tier | Use | Visual rule |
| --- | --- | --- |
| D1 | Distant background, modular filler | Broad authored clusters and subdued contrast; not blank primitive blocks |
| D2 | Walkable architecture, props, ordinary NPCs | Medium-rich hand-pixelled material patterns, readable function, contact shadows and selective accents |
| D3 | Landmarks, protagonists, unique creatures | Rich selective detailing, distinctive silhouette, deliberate highlight/shadow clusters and environmental storytelling |

Extra detail belongs in important shapes, not microscopic texture noise. Use intentional negative space, unobstructed walking routes, one dominant focal point per composition and supporting secondary details. Preserve sightlines, character contrast, occlusion handling and existing HUD language. Compare arrival, traversal and interaction views, not only an overhead render. A distant landmark may be simplified; an interactable must be legible nearby.

For each scene, identify the walkable route, arrival framing, major landmarks, focal light, resting areas, and props that actually matter. Do not fill every square metre with decoration. The amount of detail should approach the authored richness of Secret of Evermore while remaining compatible with Jacobo Risa and Joss at the same camera, not with the resolution of an offline concept image. D2 is the default for playable streets: readable, textured and lived-in rather than sparse. Maintain a clear path and silhouette hierarchy.

## 5. Real places and procedural environments

Use OSM, scans and photographs as offline spatial references, not final art. Preserve street topology, landmark relationships, accessible routes and recognizable proportions. Record measured vs inferred data and source/license. Use authored modules for granite facades, slate/tile roofs, galleries, arches, windows, stairs, lanterns and street furniture; match local architecture rather than generic medieval assets. Keep generated blockouts separate from hand-authored landmarks and manual overrides. Stable seeds, identifiers and local metre coordinates make regeneration reproducible. Simplify footprints only within the approved route/recognition tolerances; never block walkable paths with decorative geometry. For Pontevedra start with Peregrina, Ferrería and Leña; verify the real approach and landmarks. A raw extruded OSM model is a blockout, not finished art. For Pontevedra, retain the actual modern/historic Galician identity, then render original stone ramps, arcade shadows, worn paving, roof textures, signs, shutters, pots and irregular vegetation in the Evermore language. Do not convert recognizable streets into a generic medieval fantasy town. Establish one representative finished street/plaza composition as the reusable quality benchmark before scaling the art pass. Record ODbL attribution and obligations for distributed data.

Nature: layered, deliberately drawn foliage clusters with readable highlights and shadow masses; grounded trunks and rocks; coherent shadows; no photographic vegetation. Water and terrain use controlled bands and readable edges. Background horizons share the world grade and depth hierarchy. Interiors preserve material language, traversal and camera clearance; inferred layouts must be described as fictionalized.

For alternate worlds, keep the same pixel density and character readability while varying architectural vocabulary, materials and lighting. An alien planet can look radically different in content without looking like a different game. Define the anomaly's palette and shape rules in the active spec.

## 6. Characters, NPCs and creatures

Use [canonical character presentation](../game/assets/art/characters/README.md).
Humanoid NPCs retain the canonical body vocabulary, grounded feet, face readability and directional presentation. Apply the Evermore-like detail through original clothing folds, hair clusters, restrained directional shading and distinctive silhouettes rather than changing body proportions or simply adding outlines. Standard moving humans: 64x64 cells, maximum 48px body scale, y=60 baseline, 0.0375m/pixel; four walking frames per direction, eight rows in canonical order (down, up, left, right, down_left, down_right, up_left, up_right), idle column zero of the matching row. Preserve existing cadence and direction/phase continuity; idle and walk must share identity, not separately invented heads or torsos. Static residents may use the supported single-pose presentation. Do not fabricate directions at runtime or replace established character art for customization.

New creatures: define role, silhouette, body/contact anchor, world dimensions, motion vocabulary and reference character comparison before generation. Make one or two dominant recognizable features; use original dreamlike combinations, organic anatomy, colored shadow ramps and selectively detailed textures, not generic monsters or excessive spikes. Larger/smaller beings may use appropriate cell sizes and frame counts with documented justification. Reuse chicken mount conventions where relevant; do not impose humanoid proportions on nonhumans. Collision, interaction reach and sprite bounds must match the actual world representation. Preview idle, move, turns and any required interaction/mount states at gameplay scale. No gratuitous AI redraws between frames.

For animation, keep the head/torso silhouette and palette stable, anchor the feet, avoid frame-to-frame scale changes or stray pixels, and preserve the walk phase when turning. Add gesture/talk/react/attack animations only when needed by approved gameplay. Compare timing to canonical Joss/Lucas rather than inventing a global frame rate.

## 7. Objects, VFX, lighting and interface

Objects have a clear silhouette, readable material, appropriate metre scale and ground/table contact. Inventory and world presentations preserve item identity. Use existing picking, placement and rotation contracts. No decorative collider that prevents the intended interaction.

Use the existing shared day/night grade, device-time transitions, night-only stars, exterior lamps off by day, permanent warm salon lighting and ungraded HUD. Warm pools, painted contact shadows, darker crevices and soft atmospheric depth support focal points; avoid noisy particle blankets, heavy postprocess and unjustified renderer changes. Dream anomalies may alter a local palette, geometry or motion deliberately, but must retain the game's core pixel vocabulary and readable navigation. Preserve existing UI layout, labels, mobile targets and input behavior.

## 8. Production pipeline

1. Read the relevant spec, design contract and this Bible; name exact canonical references and what stays unchanged.
2. Define intended scale, viewing angle, palette ramps, detail tier, interaction states and source provenance. Select only required variants.
3. Reuse existing resources or create original offline masters. Keep masters, prompts, rights and normalization notes under the existing offline asset workspace; put only current runtime derivatives under game/assets.
4. Normalize at the intended resolution with crisp edges, stable anchors, transparent margins where required and existing import conventions.
5. Integrate with existing Godot scenes/resources and collision, without changing online authority, item identity, saves or unrelated features.
6. Compare side-by-side at identical camera/lighting with canonical references and assess the Evermore-style visual signature using gameplay references (separate from runtime assets). Iterate for visual mismatch; technical success is not art acceptance.
7. Save evidence, actual checks, performance comparison and limitations. Follow project spec/commit workflow; no automatic deployment.

For generative art, specify the concrete reference, role, scale, camera, pixel treatment, color ramps, silhouette, shading, asset type, required poses, and output constraints. Keep the approved source as the reference for derivatives; never use a generated image to silently redefine the style. Record the model/tool and source provenance when available. External tools and uploads remain subject to project permissions.

## 9. Performance and acceptance

Godot 4.7.2, GDScript, Compatibility renderer, Web first. Reuse materials, atlases and repeated modules. Prefer simple collision and measured optimization. Record asset sizes, load time, frame rate/draw calls and test device when relevant; compare with existing scenes before fixing arbitrary global budgets. No new renderer, streaming framework or backend unless separately authorized.

Inspect desktop and compact mobile, actual route and interaction, day/night and both supported views where relevant. Run applicable native, Web export and regression checks. Capture actual in-game images and motion for moving assets. Mark untested/unaccepted aspects separately. Developer visual acceptance is never inferred from tests, export, silence or an isolated generated image.

## 10. Examples of fit

| Acceptable direction | Reject or refine |
| --- | --- |
| Granite plaza with authored stone clusters, shaded arcades, worn paving and distinctive local landmarks | Raw OSM extrusion, flat minimalist blocks or photoreal generic facades |
| NPC with canonical proportions, stable face, hand-pixelled clothing and planted feet | Smooth cartoon, kawaii/chibi redesign or newly invented proportions |
| Creature with one strong silhouette and coherent idle/walk | Photoreal texture or inconsistent regenerated frames |
| Local amber lantern pools and muted night sky | Saturated glow everywhere or unreadable paths |
| Handcrafted architecture with simple, aligned collisions | Decorative geometry that blocks exploration |

## 11. Evolution

This is a living contract, not authorization to rebuild existing scenes. When a deliberate art decision changes, document the reason, reference, affected categories, migration scope and acceptance evidence. Preserve old approved decisions until explicitly superseded. The seed colors and detail tiers above need a rendered reference comparison before being promoted into calibrated hard limits. New art must explicitly follow the Evermore target; retrofitting older locations requires separate authorized scope.
