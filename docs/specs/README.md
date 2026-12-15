# Specification index and authoring rules

This index assigns spec IDs. The Game Bible defines product/art direction,
accepted ADRs define durable technical decisions, and each spec defines a bounded
deliverable. Plans describe execution; the [roadmap](../roadmap.md) proposes order.
None of these documents silently authorizes unrelated work.

## Current work, not numerical order

Implementation through Spec 018 is deployed in `b9a3ede`. The developer then
authorized Spec 019 for pixel environments and synchronized day/night color.
The playable loop remains awaiting developer acceptance. Specs 015–016 retain visual/mobile
review. Spec 008 waits for real-place references and is not being actively built.
Spec 020 now defines the requested V2 rebuild, including configurable characters,
registration, durable progress and online play. Product scope is authorized;
consequential technical decisions remain open before implementation.
P1 now records the implementation contracts in ADRs 006/007; P2 laboratory is implemented and awaits visual/gameplay review, with
physical acceptance on the selected iPhone 16 Pro + Chrome and operational
release decisions still open.
See [the roadmap](../roadmap.md) for the single current priority sequence.
`implemented` means the deliverable exists; it does not imply accepted or deployed.

## Registry

| ID | Specification | Status | Remaining acceptance |
| --- | --- | --- | --- |
| 001 | [Vertical slice](001-vertical-slice.md) | implemented | Full browser item-loop, art and sustained performance review |
| 002 | [Scanned street and pixel art](002-street-trial.md) | implemented | Developer art review, full browser/mobile gameplay |
| 003 | [Astra and economical-agent workflow](003-agent-workflow.md) | implemented | Protocol documented; Grok automation is not connected |
| 004 | [Landscape mobile controls](004-mobile-touch.md) | implemented | Physical Android/iOS checks; layout refined by 005 |
| 005 | [Touch placement and pixel comparison](005-beta-controls-and-pixels.md) | implemented | Physical devices and developer art review |
| 006 | [Branded boot splash](006-boot-branding.md) | implemented | Manual visual acceptance |
| 007 | [OVH hosting preparation](007-vps-hosting.md) | implemented | Operational checks tracked separately; no multiplayer runtime |
| 008 | [Connected real home microzone](008-real-home-microzone.md) | in-progress | Home-to-bar route awaits location references |
| 009 | [Lourizán and map travel](009-lourizan-and-map-travel.md) | implemented | Developer visual/browser acceptance pending |
| 010 | [Camera clearance, place scale and Lourizán pixel art](010-camera-scale-and-lourizan-art.md) | implemented | Browser/developer review; facade follow-up implemented |
| 011 | [Reusable botanical assets and garden ground](011-botanical-assets.md) | implemented | Developer visual review |
| 012 | [Eight-slot bag and travelling objects](012-eight-slot-bag.md) | implemented | Developer art review and physical mobile gameplay |
| 013 | [Lourizán guide and paged dialogue](013-lourizan-guide-dialogue.md) | implemented | Developer dialogue/art review and browser/physical-device gameplay |
| 014 | [Lucas garden patrol and character art](014-lucas-garden-patrol.md) | implemented | Developer review; art/cadence superseded by 015 and 018 |
| 015 | [Retro character clarity and stable walking](015-retro-character-clarity.md) | implemented | Canonical character refactor; developer visual/mobile review pending |
| 016 | [Lourizán galleries, residents and dream salon](016-lourizan-galleries-and-salon.md) | implemented | Developer art and physical-device acceptance |
| 017 | [Asset workspace cleanup](017-asset-workspace-cleanup.md) | implemented | Inventory, import and Web export verified |
| 018 | [Residents and Lucas beer errand](018-residents-and-beer-errand.md) | implemented | Native delivery verified; developer mobile/art review pending |
| 019 | [Coherent pixel environment art](019-coherent-pixel-environment.md) | implemented | Day/night captures and Web export passed; developer visual review pending |
| 020 | [Persistent online vertical rebuild](020-persistent-online-vertical.md) | in-progress | OVH entry/resume active; personalization tested; public mail/registration, world migration and device acceptance remain |
| 021 | [Jacobo Risa chicken mount](021-chicken-mount.md) | implemented | Developer art and physical-device review; regression suite pending |
| 022 | [Lucas surf arcade](022-lucas-surf-arcade.md) | implemented | Complete-round and physical-device acceptance |
| 023 | [Bar Scandale and bartender jokes](023-bar-scandale.md) | implemented | Developer art review and browser/physical-device gameplay |

| 024 | [Optional third-person camera prototype](024-third-person-camera.md) | implemented | Native/Web comparison complete; developer/physical-device review pending |
| 025 | [Animated arrival portal](025-animated-arrival-portal.md) | implemented | Developer visual and physical-device review |
| 026 | [Pontevedra historic centre](026-pontevedra.md) | implemented | M01 local playable slice, visual review pending |

Next available spec ID: **027**. Recompute from this registry before reserving;
this line is not a standing reservation for an agent or a feature.

## Language and file naming

- Write every spec in **English**: title, metadata, scope, requirements,
  acceptance criteria, validation and open questions. Translate incoming Spanish
  requests faithfully without changing the product decision.
- Keep literal product labels, proper names and quoted source text in their
  original language when necessary, with an English explanation. User-facing
  game text and conversational replies need not become English.
- Use `NNN-short-english-kebab-case.md` and title `# Spec NNN — English title`.
  IDs are unique in this directory, stable and never reused, including retired
  specs. Numbers identify documents; they do not imply delivery priority.
- Before creating a spec, read the index and relevant existing spec. Extend an
  existing spec for another iteration of the same feature. Create a new one for
  a distinct bounded deliverable with its own acceptance criteria.
- Reserve the next number in this index in the same change that adds the file.
  One integrator assigns IDs during concurrent work. Check newly merged index
  changes before committing; resolve a reservation collision before publication.
- Plans and ADRs have independent number spaces. Their IDs need not match spec
  IDs; use explicit links. Never infer a relationship from equal numbers.

## Required content for new or substantially revised specs

Start with [the template](template.md). Include:

1. Title/ID, `Status`, `Updated` date (`YYYY-MM-DD`) and `Language: en`.
2. Objective: concrete player/developer outcome and reason.
3. Scope and non-goals: affected behavior and explicit exclusions.
4. Requirements: observable triggers/results, invariants and edge cases.
5. Numbered acceptance criteria (`AC1`, `AC2`, ...), each with a verification method.
6. Validation: actual commands, environments, results, evidence and limitations.
7. Open questions: unresolved choices, owner and whether they block implementation.
8. References: relevant Bible page, ADRs, other specs and execution plan.

Do not invent budgets, providers, approvals or implementation details that have
not been decided. Escalate only under [Spec 003](003-agent-workflow.md).
Existing historical evidence may keep its original section structure; the
current status must appear first and clearly supersede obsolete observations.

## Lifecycle and evidence

`draft → approved → in-progress → implemented → accepted`, or `superseded`.

- **draft:** proposal; open decisions or authorization remain.
- **approved:** scope authorized by the developer; record that source.
- **in-progress:** authorized implementation underway.
- **implemented:** code/deliverable exists; list checks passed and any acceptance
  still pending. Never use this as a synonym for user acceptance.
- **accepted:** all agreed criteria have evidence, including required developer
  review. Name the acceptance source/date; do not infer it from silence.
- **superseded:** retained with a link to its replacement and a migration note.

Task states such as `ready`, `review` and `done` belong to plans. A completed task
does not automatically complete a spec. Partial supersession must name the exact
clauses replaced. Record manual, automated, native, browser-emulated and physical
device checks distinctly; HTTP/export success is not gameplay acceptance.

## Review and checks

Update incoming/outgoing links, the registry and relevant roadmap status together.
Run `python tools/check_docs.py` from the repository root (Windows local venv:
`.venv/Scripts/python.exe tools/check_docs.py`). The check verifies IDs, titles,
metadata, registry coverage and relative Markdown links. CI runs it too.
English prose and faithful translation require human/agent review; a metadata
declaration is not automatic language detection. Documentation-only edits do not
require replaying gameplay tests.

## One-time normalization — 2026-09-26

Duplicate spec 003 for boot branding became **006**; duplicate spec 002 for VPS
hosting became **007**. Street 002 and workflow 003 retain their established IDs.
The duplicate Joss/art plan 004 became plan **008**. Old filenames are discoverable
in Git history; active links now use the canonical names. This repair is not a
policy of routinely renumbering documents. The three Spanish specs were translated
to English without marking their pending acceptance complete.
