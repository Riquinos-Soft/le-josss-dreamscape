# Dreamscape Asset Approval Checklist

Use for every new or materially changed visible asset, environment or animation. Copy only relevant checks into the active spec or review record. See [Visual Style Bible](visual-style-bible.md) and [design contract](design-contract.md).

## Asset brief

- Asset ID/category, scene, intended role and approved spec:
- Canonical reference asset/scene and current revision; representative Secret of Evermore gameplay reference and relevant visual traits:
- Detail tier (D1/D2/D3), world dimensions, anchor and expected camera view:
- Palette/material reference, required states and interaction/collision behavior:
- Source/master, provenance, usage rights, generation and normalization process:

## Common checks

- [ ] Uses the correct canonical reference; no rejected or unaccepted art promoted.
- [ ] Pixel clusters, sharpness, shade bands and palette match the reference at gameplay scale.
- [ ] Secret of Evermore is the primary artistic benchmark: authored material detail, layered depth, colored shadows, organic forms and readable silhouettes. No commercial assets copied.
- [ ] D2 playable art is sufficiently rich; flat low-poly blocks, generic pixel filters, excessive smoothing and procedural noise are rejected.
- [ ] Silhouette and function readable; detail tier is appropriate; no photographic noise.
- [ ] Proportions, ground contact, collision and interaction reach are correct.
- [ ] Reuses existing materials, resources and conventions where possible.
- [ ] Current runtime derivative only; source/master and provenance recorded separately.
- [ ] No changes to unrelated gameplay, camera, renderer, authority, persistence or UI.

## Characters and creatures (when applicable)

- [ ] Humanoid atlas matches canonical 64x64, body scale, baseline, row order and pixel size; exceptions documented for nonhumans.
- [ ] Identity, palette and silhouette remain stable across idle and movement.
- [ ] Relevant direction/turn/start/stop transitions preserve phase and foot contact.
- [ ] Other necessary poses, interactions, hitboxes or mount alignment validated.
- [ ] Compared motion against Joss/Lucas or appropriate creature reference, not just stills.

## Locations and props (when applicable)

- [ ] Real place: source/license, measured/inferred data and defining landmarks documented.
- [ ] Arrival, connected routes, stairs/doors and interaction approaches inspected.
- [ ] Spatial scale, facade/roof vocabulary, prop density and ground continuity coherent.
- [ ] Generated blockout separate from manually authored landmark overrides.
- [ ] For Pontevedra, recognizable local architecture and a finished representative street/plaza composition establish the visual benchmark before expansion.
- [ ] Day/night and world/background palette agree; HUD remains readable.
- [ ] Object identity and inventory/world behavior preserved.

## Delivery evidence

- [ ] Reference/candidate captures use the same camera, scale and comparable lighting.
- [ ] Actual gameplay inspected at desktop and compact mobile; optional perspective where relevant.
- [ ] Native, relevant regression and Web export checks recorded with exact results and warnings.
- [ ] Performance comparison recorded where relevant; asset size/load/draw-call impact understood.
- [ ] Remaining limitations and acceptance state explicitly recorded.

Status: proposed / implemented / technically verified / developer visually accepted. These labels describe evidence; use existing spec lifecycle for the authoritative spec status. Unperformed checks are N/A with rationale or pending, not passed. A documentation-only change does not require game playback. Developer visual acceptance remains a separate decision.
