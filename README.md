# Le Joss's Dreamscape

[Play the Web prototype](https://dreamscape.laialabs.com/)

## Public beta access

Log in with **username `beta` / password `beta`**. Authentication is required.
First entry creates a character outdoors at the existing Pazo de Lourizán;
return visits open its editor and resume its last committed location.

This is a public, shared character: another beta visitor replaces the previous
active game session. Do not enter personal information. Use distinct accounts
(e.g. the existing `test` and `test2` test accounts) for simultaneous multiplayer.
Public registration still depends on configured verification email delivery.
The beta login is available after this increment is reviewed and provisioned;
this PR does not deploy it. See [account operations](deploy/ovh/ACCOUNTS.md).

![Le Joss's Dreamscape concept art: a dreamlike plaza with a physical item placement preview](docs/images/dreamscape-concept.png)

*Visual concept for the project's direction, not a screenshot of the current build.*

An explorable, stylized 3D world grounded in recognizable reality. A familiar home world gives the player an anchor; Dreamscape emerges as that reality begins to fracture. Crafting, exploration, and RPG-like activities support this identity rather than define its limits.

Real cities and fictionalized places can intersect with memories, dreams, alternate timelines, parallel universes, distant planets, and impossible architecture. An ordinary door might open into another time; a building might contain an impossible interior; a familiar location might later behave differently. The journey can lead from reality through an anomaly into somewhere impossible and back, with lasting connections between those experiences rather than isolated, disposable levels.

Objects can provide those connections. A strange radio discovered in an alternate 1980s city might eventually sit on a shelf in the player's present-day home. Items and player state may cross selected boundaries; not every place has to share the same rules. Object provenance could later become part of discovery and storytelling, but history tracking is not being built now.

## Material world and home

Inspired by Ultima Online's materially interactive world philosophy, objects should be able to leave the world, enter an inventory, and return as physical objects. Long-term possibilities include picking up, dropping, placing, moving, rotating, crafting, storing, trading, and leaving objects in persistent locations. An inventory entry should preserve the object it represents.

Persistent player housing is a long-term pillar: personally arranged spaces filled with crafted furniture, ordinary belongings, discoveries, trophies, and artifacts from dreams or alternate realities. The intended interaction is physical placement and rotation, eventually on floors, tables, shelves, and in containers, rather than decoration slots alone. Housing, persistence, trading, containers, and cross-reality travel are not part of the first slice. This philosophy does not require MMO infrastructure today.

## Visual direction and platforms

Secret of Evermore (SNES, 1995) is the primary official artistic reference.
Dreamscape prioritizes rich handcrafted 16-bit pixel art, organic shapes, layered
environmental detail, earthy color ramps and atmospheric lighting across all
world art, characters, creatures, props, animation and effects. Canonical Joss
and Lucas retain their established identity and movement. All artwork must be
original. Commercial Evermore sprites, textures and maps must not be copied.
Generic low-poly geometry with a pixelation shader does not fulfill this direction.
See [the official art direction and source integration status](docs/art-direction.md).

Pontevedra M01 uses OSM for geographical structure. Its generated geometry is a
playable spatial foundation requiring a handcrafted artistic pass under this
hierarchy. See [the M01 specification](docs/specs/026-pontevedra.md).

Prefer richer interaction and simulation over excessive graphical fidelity: a movable chair, bottle, fish, book, or dream artifact contributes more to this world than expensive surface detail. This guides future tradeoffs, not premature optimization work.

Real-world reconstruction tools such as LingBot-Map may later supply starting geometry. Those places can be simplified, stylized, fictionalized, or radically transformed. Reconstruction stays an offline authoring concern, independent of gameplay architecture; no integration is planned for Spec 001.

Platform priority: Web, macOS development, Android, iOS, possibly other desktop targets. Longer-term activities include interiors, NPCs, fishing, and crafting. Networking, accounts, servers, databases, cloud infrastructure, and persistent housing technology remain future work.

## Documentation

Start with [the roadmap and current checkpoint](docs/roadmap.md), then open the
relevant spec. The lists below are references, not execution order.


- [Repository and minimal architecture](docs/architecture.md)
- [Spec 001: vertical slice](docs/specs/001-vertical-slice.md)
- [Spec 006: branded boot splash](docs/specs/006-boot-branding.md)
- [Spec 002: street traversal and pixel trial](docs/specs/002-street-trial.md)
- [Spec 003: Astra and economical-agent workflow](docs/specs/003-agent-workflow.md)
- [Spec 008: connected real home microzone](docs/specs/008-real-home-microzone.md)
- [Spec 009: Lourizán and map travel](docs/specs/009-lourizan-and-map-travel.md)
- [Spec 013: Lucas Maconheiro and paged dialogue](docs/specs/013-lourizan-guide-dialogue.md)
- [Spec 012: eight-slot bag and travelling objects](docs/specs/012-eight-slot-bag.md)
- [Plan 010: phased Lourizán implementation](docs/plans/010-lourizan-map-travel.md)
- [Delegable task template](docs/plans/task-template.md)
- [Plan and execution status: Joss animation and street art](docs/plans/008-joss-animation-and-street-art.md)
- [Spec index, English authoring rules and template](docs/specs/README.md)
- [Plan index](docs/plans/README.md)
- [Official Evermore art direction](docs/art-direction.md)
- [Visual Style Bible v1.1 — Evermore Edition](docs/visual-style-bible.md)
- [Asset approval checklist](docs/asset-approval-checklist.md)
- [Master art-generation prompt](docs/art-generation-prompt.md)
- [Game-wide design and visual consistency contract](docs/design-contract.md)
- [Roadmap and current checkpoint](docs/roadmap.md)
- [Development environment and Web risks](docs/development.md)
- [OVH deployment and operations](deploy/ovh/README.md)
- [ADR 001: engine and Web baseline](docs/adr/001-engine-and-web-baseline.md)
- [ADR 002: offline asset boundary](docs/adr/002-offline-asset-boundary.md)
- [ADR 003: item identity across world and inventory](docs/adr/003-item-identity-and-world-representation.md)
- [Asset workspace](assets/README.md)

The current local build opens the scanned street with eight-direction walking animation,
smooth wall transparency, and a movable violet block near spawn. Press **E** to
store it in the bag. Open the eight-slot bag with **B/P** or its right-side icon,
select the beer, aim with the mouse, use **Q/E** to rotate, left-click to confirm,
and **Esc** to cancel. Placed objects remain in each visited location for the
running session.
The current scenery pass uses coarse pixel foliage, simple stone banks and a
reduced palette in place of the visible scan's noisy surfaces, preserving the
dark asphalt and garage approach. Follow the direction and distance guide in the upper right to the marked street edge (about 30 m from spawn), then press **M** or the on-screen Map action, select the captured home or Pazo de Lourizán and confirm. Both destinations retain the production character, camera and pixel pass; return through their marked exits. At Lourizán, Lucas Maconheiro walks a short route through the garden; approach him and press **E** or the on-screen **Hablar** action to read his four-page account of the Pazo. The linked public build changes only after a push and deployment.

## Working method

Keep a short spec with scope and observable acceptance criteria. Implement one small step, verify it, and record the result against that spec. Adjust a draft when playtesting changes the design. Use an ADR for a durable cross-cutting decision with a meaningful alternative, not filenames, button labels, or routine implementation details.

No framework, backend, dependency stack, or multiplayer abstraction is needed for Spec 001. No project license has been chosen; dependency licenses do not determine this project's license.
