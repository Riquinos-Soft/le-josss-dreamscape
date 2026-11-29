# Spec 023 — Bar Scandale and bartender jokes

Status: implemented
Updated: 2026-11-29
Language: en

Authorization: developer requested a new Bar Scandale location on 2026-10-15,
providing five interior photographs, a blond bartender NPC and random very dark jokes.
Acceptance: native route, automated checks and Web export pass; developer art and
physical-device acceptance remain open.

## Objective

Add a recognizable, walkable pixel-art Bar Scandale and a fictional blond bartender
who tells randomly selected Spanish dark-humor jokes when approached.

## Scope

Keep the existing interior and bartender, extend the location into the referenced
street, and use the existing account destination, authoritative travel, and
keyboard/touch conversation flows. Reuse the current character pose and pixel
environment contracts. This remains a bounded location update; it adds no economy
or new persistence system.

## Non-goals

No purchase system, alcohol mechanics, new quests, fabricated real-person biography,
photo textures, online joke generator or changes to account deployment credentials.

## Requirements

- R1 — Travel to "Bar Scandale" and return through a visible exit, keeping the
  player, bag identities, camera and existing destinations functional.
- R2 — Author the narrow room, reddish floor, wooden return bar, suspended metal
  bottle/glass rack, crowded poster walls, blue television and pink disco ball
  from the supplied photos. Dimensions are estimates; no scan was provided.
- R3 — A blond, blue-shirted bartender remains behind the counter and is reachable
  for dialogue from the customer aisle. Counter/wall collisions match the scene;
  conversation works across the countertop but not through walls or at a distance.
- R4 — Each conversation selects one original Spanish dark joke, avoiding immediate
  repetition. Text is fictional NPC dialogue, not attributed to the photographed
  person's real views. No network call or influence on Lucas's quest/rewards.
- R6 — Place a short pedestrian street outside the bar, based on photos of Rúa
  Isabel II. Use granite paving, narrow old-town facades, wrought-iron balconies,
  a clearly signed tavern entrance and two warm street lamps. Keep the bar interior
  behind the threshold and move the map exit to the far end of the frontage.
- R7 — Cap the visible end of the Jacobo Risa scan with a collision-safe authored
  granite retaining wall that follows the street's existing earthy pixel style.
- R5 — Use crisp pixel clusters and earthy materials; preserve indoor warmth,
  shared world/background day-night grading and unaffected HUD colors.

## Acceptance criteria

- AC1 — Native controller route enters, approaches the bartender, talks, and exits.
- AC2 — Map travel, collision obstruction, range and joke repeat behavior pass tests.
- AC3 — Inspect native arrival/dialogue views and compact framing; Web export passes.
  Record physical-device and developer art review separately.

## Isabel II frontage update — 2026-11-29

Extend the existing bar scene into a short exterior street, keeping the same
barrier free account travel and walkable interior. Use the [2024 east-facing
photograph of Isabel II](https://commons.wikimedia.org/wiki/File:Calle_Isabel_II,_este_-_Pontevedra_capital.jpg)
and [Bene Riobó's street photograph](https://commons.wikimedia.org/wiki/File:R%C3%BAa_Isabel_II,_Pontevedra.jpg)
as offline proportion/material references. Model stone walls, narrow upper windows,
iron balconies, granite paving and a timber bar sign. Keep all authored art original.
The two photographs are reference views of the street, not verified photos of the
specific number 7 frontage. The Jacobo Risa scan ends in open geometry, so finish
its backdrop with an authored stone wall joined to the existing banks.

## Validation

Reference inspection: all five supplied images are HEIF data with `.png` filenames;
converted into ignored `build/verification/scandale/references/` only for inspection.
No scan available; the photo-derived street layout is an authored estimate. Godot
4.7.2: full `make check` passes 27 suites, lint, docs, appearance preview and Web
export. The native legacy Scandale suite passes 130 checks. The account-location
suite passes 70 checks, including walking from the interior onto Isabel II and
back. Django's account suite passes 34 tests, and the disposable HTTP/WebSocket/
PostgreSQL round trip passes with two accounts, authoritative travel, and the bar
route. Both standard and account Web exports succeed. The native account capture
at `build/verification/v2/lourizan/scandale-exterior-from-street-end.png` records
the actual street-end camera view. Full logs are under `build/verification/garden/`.
See [development evidence](../development.md) for commands and limitations.

The referenced photographs show the street, not the verified number 7 facade.
Developer visual acceptance, deployed route review, Safari and physical iPhone
validation remain open.

## Open questions

None blocking this bounded implementation. Final visual likeness awaits developer review.

## References

- [Place authoring](../place-authoring.md)
- [Pixel environments](019-coherent-pixel-environment.md)
- [Character contract](../adr/006-v2-character-and-scene-contract.md)
- [Account-first work](020-persistent-online-vertical.md)
