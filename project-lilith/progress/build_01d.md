# v0.1.0 • build 01d

- **What changed** — `hud.gd` opens a three-mode world picker. `expedition.gd` handles new runs, respawns, continued exploration and separate save slots. `terrain.gd`, `islands.gd`, `frontier.gd` and `sea.gdshader` generate the landscape. Version in `systems/BuildInfo.gd`.
- **Why** — Compare a fresh short expedition, a large bounded Adventure, and an Endless world that generates as you travel.
- **How** — Seeded climate, river bends, coastlines and resource rolls use tile coordinates. The cave has its own grid and seeded alcoves. Only nearby chunks stay loaded. `world_save.gd` records changes, inventory, location and quest progress every five seconds and on menu entry. Adventure and Endless each have one local slot and backup. Expedition resets on R after a win or loss. The existing camp health bonus is shared.
- **Tuning knobs** — 4×4 tiles per chunk, 5×5 active chunks. Expedition spans at most 40×25 tiles and Adventure 111×97. Seed range 1–999999999. Adjust noise and bounds in Terrain.
- **Known follow-ups** — The main landmarks and one cave stay near spawn. Distant regions add terrain and resources, with no extra story quests. Partial damage and enemy positions reset on reload. Endless has no designed coast boundary, but precision, the 100,000-unit save coordinate limit and 4 MiB snapshot limit constrain extreme travel.

## Compare modes

Use 1–3 to choose, F to edit the seed, G to randomize, Enter to play. Esc opens the picker. N requests a replacement for a saved world and prompts before overwriting. Try the same seed in all three modes. Hold Tab for the map. R respawns in persistent worlds after defeat and continues exploration after victory.

Run from the project directory with Godot 4.7. Both suites use isolated test state.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/expedition_test.gd
godot --headless --fixed-fps 60 --script tests/worlds_test.gd
```
