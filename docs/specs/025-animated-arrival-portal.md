# Spec 025 — Animated arrival portal

Status: implemented
Updated: 2026-11-29
Language: en

Authorization: on 2026-11-29 the developer asked to offer registration on the login
screen and make that screen more original with game imagery or animation, then
authorized push and deployment. The developer chose to keep the already deployed
username sign-up (Spec 020, `bf73f5a`) and port only the presentation.
Acceptance: implemented, backend tests and headless Chrome captures pass;
developer visual and physical-device review remain open.

## Objective

Make sign-in and sign-up one discoverable portal and stage it inside the game's own
world art instead of a plain card.

## Scope

- `/` and `/register/` render the same portal with `Entrar` / `Crear cuenta` tabs
  (`data-mode` selects the panel). Tabs switch without reload via `entry.js`;
  plain links keep working without JS. Existing forms, validation, beta-account
  box, recovery link and no-email warning are unchanged in content.
- The sign-up form uses `signup_` ids so both forms share one page without id
  collisions; `beta.js` keeps targeting the sign-in fields.
- No backend data, migration, game client or authority change.

## Non-goals

New account rules, email recovery, CAPTCHA, new art or in-game changes.

## Design fit

References: `dream_castles.png`, canonical Joss/Lucas `walk_right` rows (64 px,
4 frames, `joss.tres`/`lucas.tres`) and the Spec 021 chicken `left` row (3 frames,
flipped for right as `chicken_mount.gd` does). Cropped, unmodified row derivatives
live in `backend/accounts/static/accounts/scene/`, drawn with nearest sampling at
integer scales (1×/2×/3×). The background drifts slowly, light motes rise and the
trio walks the cloud line; `prefers-reduced-motion` stops motion. The card keeps
the existing account palette and typography.

## Requirements

- R1 — Both pages show both forms, the beta box and the scene assets; the active
  tab follows the URL.
- R2 — Existing sign-in, beta and username sign-up behavior is unchanged.

## Acceptance criteria

- AC1 — `test_arrival_portal_shows_both_forms_over_game_scene` plus the existing
  account suite pass.
- AC2 — Captures at 1440×900, 390×844 and 844×390 are readable without horizontal
  overflow.

## Validation

`python3 tools/account_dev.py build/account-venv/bin/python backend/manage.py test accounts --verbosity 1`:
30 tests pass. Captures in ignored `build/verification/registration/integrate-*.png`
(headless Chrome, local dev server). Static captures do not show motion; Safari and
physical iPhone review not performed.

## Open questions

None.

## References

[Spec 020](020-persistent-online-vertical.md), [Spec 021](021-chicken-mount.md),
[design contract](../design-contract.md).
