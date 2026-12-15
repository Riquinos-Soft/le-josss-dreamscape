# Roadmap and current checkpoint

## M01 · Local Pontevedra exploration — 2026-12-15

[Spec 026](specs/026-pontevedra.md) adds a separately playable historic centre.
Native route and Chrome entry verified. See [measurements](development.md).
The [official Evermore direction](art-direction.md) now governs its authored art.
The current generated scene is the playable spatial foundation. Its handcrafted
16-bit art pass and developer visual/physical mobile review remain open.

Updated: 2026-11-29. This is the entry point for current priorities. Spec numbers
are identifiers, not execution order. Proposed work below is not implementation
authorization. Older roadmap wording is retained in Git history.

## Local gameplay checkpoint — 2026-11-29

The account world restores Lucas's beer errand, the eight-slot bag and the
rideable chicken. Narci hints at a mounted visit to the salon. The Pazo has a
walkable projecting portico, a rebuilt clock pavilion and a compass at its existing
map exit. The branch includes the animated arrival portal from main.
[Account progress](specs/020-persistent-online-vertical.md) and
[facade evidence](specs/016-lourizan-galleries-and-salon.md).

## Latest release: username signup and optional camera live

Explicit developer release authorization completed: PRs2/3 merged, runtime
`a99a512` deployed at https://dreamscape.laialabs.com/ with matching backend and
migration. Public signup no longer needs email; C toggles the optional camera,
while orthographic remains default. HTTPS/WSS two-player and actual camera
checks pass; previous accounts/characters are preserved. See development for
backup and evidence. Earlier release restrictions below are historical.

## Current bounded experiment: optional perspective camera

[Spec024](specs/024-third-person-camera.md) adds an opt-in C-toggle perspective
camera to the V2 account world. Existing orthographic is still the default;
right-mouse drag orbits, wheel zooms, and the same world-space authority/network
contract remains. Native and Web comparison, collision/input tests and original
route/presence checks are recorded in development. Developer/physical-device
acceptance remains open. No merge/deployment authorized.

The developer additionally requested username/password/repetition signup without
email; that change is isolated in another branch/PR, not bundled into the camera
experiment. Prior uncommitted mission/mount restoration remains untouched.
The older P2-room and mail launch checkpoints below are historical observations;
current account play uses the authored destinations.

## Current bounded follow-ups

Developer authorized username/password/repeated-password registration without
email or verification. This explicitly supersedes the mail launch gate below for
new username accounts; preserve legacy accounts and normal session/ticket safety.
Local signup implementation, 24 account tests and real route/presence roundtrip pass.
This is isolated from the optional third-person camera prototype, which
also remains active in its own branch/PR. No merge or deployment authorized.
See [Spec020](specs/020-persistent-online-vertical.md) for current signup criteria.

## Current bounded increment: public beta entry

Developer authorized one focused PR for documented `beta:beta` login and verified
new-character entry at the existing Pazo de Lourizán. Reuse Spec020's account
runtime and migration0002; preserve all valid saved positions and existing world.
The public character has one active game session: simultaneous visitors require
independent accounts. No anonymous entry, general password exception, automatic
merge/deployment or registration/mail change. Local implementation and verification complete; PR review/release pending. See [Spec020](specs/020-persistent-online-vertical.md) for acceptance.

The earlier mission/mount restoration remains uncommitted in the original
checkout and is outside this isolated branch. The older “P2 room” checkpoint
below is historical: current account play already uses the authored destinations.

## 1. Current priority: controlled persistent online rebuild

The developer requested the V2 refactor plan, including registration, character
creation, online play and durable progress. [Spec 020](specs/020-persistent-online-vertical.md)
records authorized product scope and unresolved architecture;
[Plan 016](plans/016-persistent-vertical-rebuild.md) is the execution sequence.
This steering supersedes further open-ended V1 art polishing as the main priority.
P0 is complete: [baseline and migration inventory](refactor-baseline.md).
P1 technical contracts are reviewed in [ADR 006](adr/006-v2-character-and-scene-contract.md)
and [ADR 007](adr/007-authoritative-persistent-vertical.md). P2 character/collision laboratory is implemented and awaiting review.
The developer corrected the priority: login/register on arrival, create a first
character or resume the existing character at its saved position. A single
`test:test` account was authorized initially. On 2026-10-17 the developer
explicitly requested public registration and outgoing mail configuration, superseding
the single-account product restriction. The registration/verification code exists;
15 local PostgreSQL tests pass, including first character creation and fresh-session
resume after verification. The developer has no custom domain or SMTP service yet.
Public registration remains disabled pending working delivery and D4 recovery choices.

The account entry and movement checkpoint services are now deployed on OVH.
HTTPS login, first character creation, WSS movement, acknowledged logout, fresh-session
resume and recovery after service recreation passed. The current account location
is the P2 validation room; further P3 street authoring remains deferred. Return
logins now show the saved character editor before play, and `Mi personaje` returns
to it from the game after save acknowledgement. Editing preserves identity and
position; first accounts still create exactly one character.

Next: configure an operator-selected mail sender, verify delivery and recovery,
retire the shared test credential and close D4 retention/offsite recovery choices
before enabling public registration. Then validate iPhone 16 Pro + Chrome and
continue the authored route, inventory/quests and two-player replication.
Physical-device acceptance remains open.

## 2. Legacy release and comparison route

The developer also requested [Spec 023](specs/023-bar-scandale.md): a photo-inspired
pixel Bar Scandale with a blond bartender and random dark jokes. Implemented in the
legacy and account travel worlds, with a walkable Isabel II frontage, a signed
entrance, and an authored stone terminus for the Jacobo Risa backdrop. Native route,
two-account authoritative round trip, tests and both Web exports pass. Developer art
and physical-device review remain open; this does not change account activation.

Explicit bounded follow-up: [Spec 021](specs/021-chicken-mount.md) adds the requested
chicken mount and travel companionship before returning to Plan 016 P0. Native
presentation and Web export completed; mobile/art acceptance remains open.
The developer subsequently requested [Spec 022](specs/022-lucas-surf-arcade.md):
Lucas randomly offers a local beach coin arcade. It is implemented with native
presentation evidence; complete-round and physical-device acceptance remain open.

Recorded implementation/deployment baseline: `ab91b89`, pushed to main. Its
[CI/deployment run](https://github.com/Riquinos-Soft/le-josss-dreamscape/actions/runs/38393362916)
was confirmed successful earlier in this session. Preserve it as the V2 comparison
and rollback reference; successful deployment does not imply art acceptance.
Updated P0 capture reference `753e31c` also passed CI and deployment in run
38487188852. Surf is the subsequent `14d2be5` increment with separate native evidence.

Authorized follow-up implemented: [Spec 019](specs/019-coherent-pixel-environment.md)
unifies Pazo/background pixel art and local day/night color. Use it as the current
reference for the route checkpoint below.

A sequential Pazo pixel-art pass is recorded in [Plan 015](plans/015-terra-palace-pixel-polish.md).
It was executed after explicit developer authorization and awaits visual acceptance.
It assumes the recent “house” request refers to the Pazo, not the separate Casa location.

Current playable scope is [Spec 018](specs/018-residents-and-beer-errand.md), plus remaining
visual/device acceptance of [015](specs/015-retro-character-clarity.md) and
[016](specs/016-lourizan-galleries-and-salon.md). Implementation is complete;
developer acceptance is open. Spec 019 implementation is complete; its art/device review joins this checkpoint.

Review one route on the deployed build:

1. Start at Lourizan; inspect Joss, Lucas and residents standing/walking.
2. Speak to Lucas and receive the beer errand.
3. Travel to Jacobo Risa, collect the beer into the bag and return.
4. Deliver it: beer leaves the bag, balance becomes 20; repeat conversation must
   not pay again. Travel must retain the balance; reload resets the session.
5. Enter/leave the salon, inspect furniture for flicker, then inspect the castle
   illustration outside the map. Check touch bag/dialogue/map controls.

Exit: deployed build confirmed, route reviewed on physical mobile, and concrete
blocking defects resolved. Native checks/export already exist; they do not replace
this review. Current screenshots report issues, not blanket acceptance.

Configurable character appearance is now part of Spec 020 and Plan 016 P2/P4,
including registration and character creation. It is no longer a separate proposed
next feature. Prove one compatible body/pose format before expanding the roster.

## 3. Waiting for input: Casa to Bar

[Spec 008](specs/008-real-home-microzone.md) is partially implemented: the captured
home exterior exists. The connected route, real interior and bar do not. It is
waiting for entrance/stair/floor references, street-to-bar layout and a measured
span. Its lifecycle remains in-progress because scope is incomplete; it is not
an active execution task. Resume only with the required references and priority.

## 4. Implemented baseline, not a feature queue

- Foundations and controls: Specs 001–007. Web engine, movement, item identity,
  touch, boot screen and deployment. Individual acceptance limits stay in specs.
- Places/travel: 009–011. Map travel, authored Pazo/camera and botanical kit.
- Inventory/NPCs: 012–014. Eight-slot bag, dialogue and local Lucas patrol.
- Presentation: 015–017. Canonical character resources, salon/illustrated dream
  backdrop and source/runtime asset cleanup.
- Current gameplay loop: 018. Revised residents, Narci, Lucas smoking/walk and
  the session-only 20-coin beer errand.

These are implemented, not universally accepted. Hosting preparation does not
mean persistence or multiplayer. The beer errand does not imply a quest framework,
shops or durable currency.

## 5. Unscheduled ideas

Further contextual interactions, impossible events, more authored places,
housing, containers, trading, crafting and combat beyond the V2 vertical.
No date, order or implementation authorization is assigned. Do not turn this list
into parallel work. The original Casa/Bar vision remains; repeated Pazo art work
must not silently replace it as the overall product goal.

## Where each kind of information lives

- This roadmap: current checkpoint, proposed next feature, waiting input, backlog.
- [Spec registry](specs/README.md): scope and acceptance status; IDs stay stable.
- [Plan registry](plans/README.md): bounded execution breakdowns and historical
  work records, not another competing priority list.
- [Development](development.md): commands, evidence, known limitations and release
  snapshots. Older entries are historical when superseded by newer records.

Recommended cadence: complete/review the current checkpoint, agree the next
bounded spec, implement it, record verification and deployment, then review before
starting another feature. Developer steering can change priorities explicitly.
