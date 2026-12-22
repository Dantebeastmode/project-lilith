# v0.1.0 • build 01a

- **What changed** — Added a playable two-island expedition in `scenes/expedition.tscn` and made it the startup scene in `project.godot`. The original `scenes/main.tscn` is unchanged.
- **Why** — Try a gathering and construction quest with combat and a run-specific perk before settling on story, art or progression.
- **How** — `scripts/islands.gd` builds the shoreline and walkable grid from one seed. `shapes.gd` batches primitives for the islands and `actors.gd`. `expedition.gd` handles movement, nearby targets, partial deposits, perks, damage and a capped starting health bonus in `user://expedition_01.cfg`. `hud.gd` shows objectives and the version from `systems/BuildInfo.gd`.
- **Tuning knobs** — Bridge costs 6 wood. Beacon costs 4 wood and 6 stone. Reach is 1.98 units, swing interval 0.44 seconds, camp bonus up to +3 HP. See constants in `expedition.gd`.
- **Known follow-ups** — Playtest difficulty and camera visibility. Enemies steer directly and can stick on scenery. Only resource placement and shoreline edges vary. No mid-run saves.

## Play and test

Open `project.godot` in Godot 4.7 and press F5. Move with WASD, dash with Space, stand near resources or enemies to swing, and deliver by walking onto the marked circles. Choose with 1–3 or click. Press R after a win or loss.

Run from this folder with Godot 4.7 on PATH. The automated test skips the player's save.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/expedition_test.gd
```
