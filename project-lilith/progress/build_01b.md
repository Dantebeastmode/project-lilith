# v0.1.0 • build 01b

- **What changed** — Slimes steer around obstacles, the HUD shows dash readiness, and a breeze crosses both islands. Build ID updated in `scripts/systems/BuildInfo.gd`.
- **Why** — Trees could stop a chase, the dash bar was easy to miss, and the islands felt still.
- **How** — `scripts/expedition.gd` tries angled steps when blocked and remembers the last successful side. `scripts/hud.gd` reads the dash timer directly. `scripts/islands.gd` adds a pair of wind trails per island via `scripts/breeze.gd`, independent of the map seed.
- **Tuning knobs** — Four turns per side from 30° to 120°. Wind sweeps last 2.8 seconds every 4.6 seconds.
- **Known follow-ups** — Dense obstacles can still trap enemies. `tests/expedition_test.gd` covers one blocked lane and dash cooldown alongside the [existing playtest](build_01a.md).
