# Project Lilith — Design Overview

This overview reflects the project lead's approved summary of the README and Endgame & Prestige Reference. Future design examples are not implementation authorization.

## 1. Identity
Lilith is a sandbox settlement-building game with optional Bullet Heaven combat. Players decide how to spend their time. There is no main storyline, chosen hero, or final villain. Optional stories and collaborations may exist but must never drive or restrict core gameplay.

## 2. Core gameplay
Gather resources, craft tools, build settlements, and expand into new towns. Builders invest materials and time; combat players can choose Bullet Heaven expeditions to reach the same destinations. Both playstyles complement each other. For example, monster gold could fund a golden axe that speeds up wood gathering, but peaceful players can still progress.

**Combat is a shortcut, not a toll.**

## 3. Day and night
During daylight, gather, craft, and develop settlements. At night, sleep safely to advance to morning or stay outside for extra resources while risking combat. Workshops, crops, and shipments advance through the same in-world night either way. Nearby monsters may block sleep until the player retreats or clears them. No mandatory nightly town-defense waves.

## 4. Travel and world development
Open routes through building investments or optional Bullet Heaven expeditions. Repeat trips could use short travel minigames; missing a hazard costs the bonus, not arrival or basic cargo.

Hidden road progression is expressed through visible world changes, without crossing counters or progress bars.

| Example crossings | Possible world change |
| --- | --- |
| 10 | A bridge appears |
| 12 | Another trader uses the road |
| 25–35 | A checkpoint develops |
| 50 | A caravan outpost enables remote shipments |

These thresholds are illustrative, not finalized. Remote shipping is a convenience, not a requirement.

## 5. Endgame and prestige
Prestige provides new ways to play rather than endless stat increases.

- Town prestige: found another settlement in a different location while preserving previous towns.
- Combat prestige: optional trials unlock alternative combat mechanics.
- Shared trophy hall: separate town and combat idol tracks are a working idea.
- Potential idols include Timber, Grove, and Angel, changing how a settlement or run plays.

Players should be able to finish their collections. Replayability comes from enjoyable gameplay, experimentation, revisiting towns, and developing roads, not an endless grind or dependence on live events.

## 6. Combat design
Candidate starting styles are melee (wide axe or whip attacks), ranged (magic or projectiles), and Ward Keeper (area-based combat rewarding positioning). How players initiate combat remains open. Gathering and fighting must feel mechanically distinct.

## 7. Art direction and ownership
Use **256×256 pixels per animation frame** as the default for playable characters in all eight directions, superseding the earlier 32×32, 64×64, and 128×128 frame baselines. Leave transparent space for animation and keep a consistent ground anchor and pixel density. The frame does not dictate character height; taller characters may use larger canvases at the same scale, and smaller placeholders remain valid for movement tests.

The project lead wants to personally create the original characters, eight-direction animations, and signature weapons. AI may assist with supporting assets such as rocks, foliage, tiles, and environmental props once the lead establishes the style.

The forest-clearing scene currently references `assests/256Lilith1.png`, whose actual PNG dimensions are 175×219 pixels. A 256×256 animation frame is the agreed working canvas, not a claim that the current sprite already occupies a square sheet. Keep room for motion and increase the frame only when a specific animation needs it.

## 8. Current development milestone
Native Android movement on the lead's Pixel using Godot, a grayscale environment, and a placeholder character.

- Comfortable eight-direction thumb controls.
- Consistent straight and diagonal movement speed.
- Stop when the thumb lifts.
- Verify on the actual phone.

Everything beyond this milestone is future design discussion, not authorization to implement it.

## 9. Collaboration
The project lead is the developer and creative director. AI acts as coach and collaborator: explain what to do and why, let the lead make the change, then help verify it before moving forward. Do not independently edit project files, implement systems, build, commit, or push without explicit permission.

## Guiding principle
Lilith is about building, expanding, collecting, and experimenting at the player's own pace. Combat adds another enjoyable gameplay option rather than dictating progression. The world develops through gameplay systems, not through a scripted narrative.

This overview does not replace the Android guide or detailed design references. Experimental mechanics remain open for testing.
