# Spec 026 — Pontevedra historic centre

Status: implemented
Updated: 2026-12-15
Language: en

Authorization: developer M01 request, 2026-12-15.
Acceptance: local slice. Developer art and device review pending.

## Objective

Explore the OSM centre from Peregrina to Leña through Ferraría.

## Scope

Offline generation and a separately runnable Godot scene at one metre per unit.

## Non-goals

Online destination registration, interiors, streaming and missions.

## Design fit

Compare the Jacobo Risa Joss idle and eight-direction walk at original scale
with the new streets, using its camera rig, billboards, lanterns and pixel grade.
Use granite, arcades, ironwork and terracotta from the old town.

## Requirements

- R1 — Generate clipped floors, footprints, heights, collision and stable metadata offline.
- R2 — Keep manual landmarks independent and credit OpenStreetMap in game.

## Acceptance criteria

- AC1 — Walk the route with collision and camera follow and inspect rendered captures.
- AC2 — Measure rendering, verify existing tests and Web exports.

## Validation

See [development evidence](../development.md) and [generator](../../tools/worldgen/README.md).

## Open questions

Developer art review.

## References

[Design](../design-contract.md) and [real places](../place-authoring.md).
