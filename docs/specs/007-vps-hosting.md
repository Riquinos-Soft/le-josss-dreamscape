# Spec 007 — OVH hosting preparation

Status: implemented
Updated: 2026-11-02
Language: en

Acceptance: the static Web deployment path is implemented. Server operation
details are recorded in [deployment documentation](../../deploy/ovh/README.md).
This normalization does not re-audit credentials, database recovery or capacity.

Scope authorized by the developer on 2026-09-25: rotate the initial Ubuntu
password, create the administrator `j0se`, and prepare the VPS to host the game.
The intended future product is a persistent MMORPG with player accounts. The
developer subsequently authorized proceeding with the architectural preparation.

## Current deliverable

- Verify a fresh SSH login and sudo access as `j0se`.
- Reuse the VPS's existing Docker Compose and Caddy gateway.
- Isolate the game's static Web host on loopback port 8083; preserve existing sites.
- Serve WebAssembly with the correct MIME type, compression and revalidation.
- Support separate release directories and an atomic `current` symlink switch.
- Configure the public HTTPS route at the developer-selected temporary hostname
  `dreamscape.198.244.233.153.sslip.io`.
- Prepare isolated PostgreSQL with persistent storage and local backup/restore.
- On pushes to `main` or manual workflow dispatches against `main`, Actions publishes
  the exact Web artifact after lint and tests pass. Pull requests and other branches never deploy. Use restricted SSH,
  verify the server host key, and restore the previous release on local HTTP failure.

## Boundaries

Hosting does not add persistence or multiplayer to the current single-player
prototype. An authoritative game server, account authentication, storage model,
offsite backup policy and capacity targets require a separate implementation spec.
ADR 004 records the database preparation and proposed runtime boundary. Do not
expose game-server or database ports for this step.
Builds use the repository's pinned Godot toolchain; the static host needs no editor.

## Acceptance

Validate Compose and nginx configuration, container health, HTTP responses,
WebAssembly MIME and gzip, and continued operation of existing containers.
Record missing build/domain and any pending maintenance explicitly.

## Domain migration — 2026-11-02

The developer authorized moving the existing public application to
`dreamscape.laialabs.com` under Laia Labs. This supersedes the temporary-hostname
requirement above; the existing game release and account/database state remain.

Implemented and verified: DNS points to the existing VPS, Caddy provides valid
HTTPS, Django accepts the new host/origin, and game configuration uses the new
WSS endpoint. The old browser entry redirects with HTTP 308. Legacy release and
`/game/*` checks remain compatible with existing CI workflow revisions.
The current workflow and provisioning defaults use the canonical hostname.

Validation: public HTTPS login 200, CSRF POST accepted with invalid credentials
rejected, static CSS/game/release endpoints 200, `/internal/start/` 404, and
verified TLS WebSocket upgrade 101. Existing non-Dreamscape containers retained
their IDs/start times; all seven checked existing sites returned 200. Only the
three Dreamscape application services were recreated with their existing images.
Full gameplay and physical-device acceptance were not repeated for this routing
change. See [the development record](../development.md).
