# Dreamscape master art-generation prompt for Orca/Codex

Use this prompt for new scenes, NPCs, creatures, props, environment kits, procedural maps, or substantial visual changes. Replace the task description with the authorized feature. Read the actual files; do not assume the reference is unchanged.

---

Act as Dreamscape's art director and senior Godot developer. Implement the authorized visual task using Secret of Evermore (SNES, 1995) as the primary artistic direction and preserving established Dreamscape technical and character-identity contracts.

Task: [describe the requested asset, scene, or change and its approved scope].

Before editing:

- Read AGENTS.md, docs/visual-style-bible.md, docs/asset-approval-checklist.md, docs/design-contract.md, and the relevant active spec. For real places also read docs/place-authoring.md. Inspect git status, the current branch and any ongoing agent work. Do not undo concurrent changes.
- Locate the concrete existing reference: Secret of Evermore for the artistic target, Jacobo Risa for existing environment scale and compatibility, canonical Joss/Lucas for character identity, and the relevant existing object/creature for a specialized asset. Inspect actual art and rendered gameplay where practical. Do not use rejected V2 art.
- Write a concise design-fit statement in the active spec: exact paths, expected silhouette, world dimensions, pixel/texture density, palette reference, detail tier, motion/contact anchor, required interactions, what remains unchanged, and the in-game comparison that will validate it.
- If a requested new style conflicts with an accepted decision, record the conflict and resolve it using the latest explicit developer direction. The developer has explicitly selected Secret of Evermore as the primary visual target for new art. Record any gap with older assets; do not silently redesign canonical assets. Do not introduce unrelated specs or systems.

Implementation:

1. Reuse the project's existing geometry/material/animation tools when possible. Keep offline reference data and masters separate from runtime derivatives. Use original artwork and authorized sources. Preserve attribution and provenance.
2. Match the Evermore visual signature: crisp grouped pixels, medium-rich hand-pixelled environments, layered foliage, irregular stone and timber textures, colored shadow ramps, selective highlights/dithering and expressive silhouettes. Reject flat minimalist geometry, generic chibi art, photoreal detail and full-screen pixel filters as substitutes for authored art. Use only original or appropriately licensed assets. Match existing camera-relative density and scale. Maintain one unit = one metre. Keep the canonical orthographic default and optional perspective behavior.
3. For new humanoids, use canonical cell scale, baseline, directions and walk cadence. For creatures, define and document justified scale, contact and animation differences; preserve identity in every frame. For real-world environments, use OSM or scans as spatial references, retain landmark topology and author coherent facades, terrain and props. A filtered scan or raw extrusion is not finished art. For Pontevedra, establish one visually finished representative street/plaza before scaling the art pass; retain its Galician identity and real street topology.
4. Match the shared day/night cycle, world/backdrop grade, HUD separation and the existing interaction/collision rules. Preserve save compatibility, multiplayer authority and item identity. Do not redesign the renderer or install unnecessary dependencies.
5. Integrate the smallest coherent result within the approved task. Use repeatable generation, deterministic seeds where appropriate and stable asset identifiers. Do not overwrite handcrafted overrides during regeneration. Keep technical test scenes out of public entry.

Validation:

- Use docs/asset-approval-checklist.md and record actual evidence. Inspect rendered reference/candidate side by side at the same camera scale and lighting. Assess the Evermore benchmark explicitly, including material richness, layered depth and silhouette clarity. For moving sprites inspect motion and direction transitions; for scenes inspect the real arrival, routes, landmark readability, collisions and day/night. Check compact mobile and optional perspective where relevant.
- Run applicable automated checks, native run and Web export; measure performance where the new assets affect it. Do not hide warnings or claim physical-device validation that was not performed. Documentation-only edits require documentation checks, not gameplay playback.
- If visual quality does not meet the Evermore target or the established compatibility constraints, refine before declaring completion. If reference comparison cannot be performed, record the blocker and keep visual acceptance pending.
- Follow AGENTS.md for model selection, spec IDs, commits and handoff. No automatic push, merge, or deployment unless the developer authorizes it. Do not claim developer acceptance from tests or screenshots alone.

Return a concise report: changed paths, references used, design-fit evidence, actual checks, screenshots or motion evidence, remaining limitations, and next action. Implement the approved feature, not just a plan. Do not expand scope to regenerate existing art unless explicitly requested.
