# Official art direction — Evermore Edition

Updated: 2026-12-15

Secret of Evermore (SNES, 1995) is Dreamscape's primary and official artistic
reference. This applies to every environment, NPC, creature, building, plant,
prop, animation and visual effect, including the Pontevedra OSM milestone.

## Reference hierarchy

1. The developer's explicit current direction governs visual decisions.
2. Secret of Evermore supplies the primary artistic vocabulary through rich
   handcrafted 16-bit pixel art, organic silhouettes, layered environmental
   detail, earthy color ramps and atmospheric lighting.
3. Canonical Dreamscape Joss and Lucas assets govern character identity,
   proportions, eight-direction poses, foot contact and walking cadence. Apply
   the artistic vocabulary while preserving that recognizable identity.
4. Jacobo Risa and other existing locations supply implementation comparisons
   with their recorded acceptance limits. Evaluate them against this hierarchy.
5. OSM, scans and photographs supply spatial and architectural evidence.
   Reinterpret those measurements through original Dreamscape artwork.

The existing Godot scene architecture, controls, collision scale and gameplay
contracts continue to govern implementation. Art direction can be expressed
through original drawn assets, layered sprites and authored architecture within
that architecture.

## Asset and scene criteria

- Draw deliberate pixel clusters and readable earthy color ramps. Keep nearest
  sampling and consistent detail density beside Joss at gameplay camera scale.
- Build organic silhouettes and varied surfaces. Layer ground wear, masonry,
  foliage, props and architectural detail to give places individual character.
- Compose foreground, traversable space and background with clear depth,
  readable paths and atmospheric lighting. Keep day/night palettes coherent.
- Give characters, creatures and effects authored poses and animation detail
  consistent with the world and canonical character movement.
- Generic low-poly geometry with a pixelation shader fails the art criterion.
  Geometry and shaders support authored artwork. Technical route or performance
  success alone does not establish visual acceptance.
- Create original art. Do not copy or redistribute commercial Secret of Evermore
  sprites, textures or maps. Reference its artistic principles and composition.

## Pontevedra M01 application

The generated footprints, street layout, stable OSM identifiers, metre scale,
collisions and route tests form the spatial foundation. The current repeated
facades and procedural surfaces require an Evermore-directed art pass before
visual acceptance. Keep manually authored landmark art separate from generated
geographical data so regeneration preserves that work.

Prioritize the Peregrina–Ferraría–Leña route and Verdura. Author granite color
ramps, varied paving and masonry clusters, distinctive roof edges and facade
silhouettes, layered vegetation, original props and warm atmospheric light.
Compare the route with canonical Joss at the same camera scale, inspect day and
night, and keep pedestrian paths, collision and camera readability functional.
Record actual captures and remaining visual gaps in the active milestone spec.

## Art Bible v1.1 integration

The supplied Dreamscape Art Bible v1.1 Evermore Edition is integrated through
[the Visual Style Bible](visual-style-bible.md),
[the asset approval checklist](asset-approval-checklist.md) and
[the master generation prompt](art-generation-prompt.md).
Follow the Bible for the detailed visual contract, the checklist for relevant
acceptance evidence and the prompt when assigning an authorized art task.
The numeric suggestions are calibration targets pending rendered comparison.

The three documents were copied from the supplied
`dreamscape-evermore-art-bible-v1.1.zip` following its INTEGRATION.md on
2026-12-15. They extend the existing design contracts within authorized scope.

## Related contracts

- [Game-wide design contract](design-contract.md)
- [Real-place authoring](place-authoring.md)
- [Pontevedra M01](specs/026-pontevedra.md)
- [Canonical character assets](../game/assets/art/characters/README.md)
