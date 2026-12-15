# Spec 026 — Pontevedra historic centre

Status: implemented
Updated: 2026-12-15
Language: en

Authorization: developer M01 request, 2026-12-15.
Acceptance: playable spatial slice validated. The Evermore art pass and developer
visual/device review remain pending. Generated geometry is a spatial foundation.

## Objective

Explore the OSM centre from Peregrina to Leña through Ferraría.

## Scope

Offline generation and a separately runnable Godot scene at one metre per unit.

## Non-goals

Online destination registration, interiors, streaming and missions.

## Design fit

Compare the Jacobo Risa Joss idle and eight-direction walk at original scale
with the new streets, using its camera rig, billboards, lanterns and pixel grade.
Use granite, arcades, ironwork and terracotta from the old town. Follow
[the official Evermore direction](../art-direction.md) and
[Visual Style Bible v1.1](../visual-style-bible.md) for all future M01 art.
Use the [asset approval checklist](../asset-approval-checklist.md) for relevant
route evidence and [master generation prompt](../art-generation-prompt.md) for
art assignments. Establish one representative finished street/plaza composition
as the visual benchmark before scaling any separately authorized art pass.
Require rich handcrafted pixel clusters, organic silhouettes, layered surfaces,
earthy ramps and atmospheric lighting. Generic low-poly geometry and shader
pixelation fail visual acceptance. Preserve OSM relationships, manual landmark
work, canonical character identity, controls, collisions and camera behavior.

## Requirements

- R1 — Generate clipped floors, footprints, heights, collision and stable metadata offline.
- R2 — Keep manual landmarks independent and credit OpenStreetMap in game.
- R3 — Author original Evermore-directed environment art on the generated spatial
  foundation. Commercial sprites, textures and maps must not be copied.

## Acceptance criteria

- AC1 — Walk the route with collision and camera follow and inspect rendered captures.
- AC2 — Measure rendering, verify existing tests and Web exports.
- AC3 — Inspect the authored Peregrina–Ferraría–Leña route and Verdura beside Joss
  at gameplay scale in day/night views. Record layered detail, silhouette, palette,
  lighting and readable paths. This visual criterion remains pending.

## Validation

See [development evidence](../development.md) and [generator](../../tools/worldgen/README.md).

## Open questions

Developer art review.

## References

[Design](../design-contract.md) and [real places](../place-authoring.md).
