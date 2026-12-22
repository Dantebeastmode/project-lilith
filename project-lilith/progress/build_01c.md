# v0.1.0 • build 01c

- **What changed** — Expanded the expedition to a river valley and crystal cave. Hold Tab to see the map. Follow the trail north from spawn and press E near either cave doorway. Four optional relics each heal you and add one maximum HP for the run.
- **Why** — Give the player reasons to explore beyond the short bridge and beacon route.
- **How** — `frontier.gd` adds both regions to the walkable grid in `islands.gd`. Trees, flowers, drifting leaves, moving shade in `breeze.gd` and currents in `sea.gdshader` give the landscape more variety. `expedition.gd` handles transitions and pickups. `hud.gd` maps the current region. `systems/BuildInfo.gd` displays 01c.
- **Tuning knobs** — Region bounds and shrine positions in Frontier, river flow speed 1.15, portal range 2.1 and relic range 1.3.
- **Known follow-ups** — The valley and cave have fixed geography with randomized resources. One cave so far. The map shows live positions and does not pause combat. Dense trees can still stall enemies.
- **Tests** — Use the [01a commands](build_01a.md). The route now includes entering the cave, collecting its relic and returning to the forest.
