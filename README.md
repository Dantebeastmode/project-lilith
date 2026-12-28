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
The project lead wants to personally create the original character designs, eight-direction animations, and signature weapons. AI may assist with supporting assets such as rocks, foliage, tiles, and environmental props once the lead establishes the style.

Use **256×256 pixels per animation frame** by default for playable characters in all eight directions. Keep the same ground anchor across frames and leave transparent space for hair, clothing, and weapon swings. The 256×256 canvas supersedes the earlier 32×32, 64×64, and 128×128 character-frame baselines; it provides room for animation, not a required body height. Existing smaller placeholder sprites remain valid for movement tests. Taller characters, including future collaborations, can use larger frames when needed. Keep the same pixel density and align the feet to the same ground plane across characters.

For the first scale test, draw the woodsman about 48 pixels tall and Lilith, the second playable character and mage, 36–40 pixels tall. Give her a broom about her own height. Preserve the lead’s hand-drawn base sprite. AI may assist with animation frames as needed, subject to the lead’s review.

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

---

# Contributor kickoff and milestone reference

## Contributor kickoff and milestone timeline

**Current milestone — Eight-direction touch movement on a Pixel**  
**Next design decision — How does a player enter combat?**

### A message to the team

The best way to understand Lilith is to picture a player coming home. They walk across a bridge where they used to ford a creek. A trader now travels the road they helped open. From the hill, they can still see the first town they built. That’s how we want players to remember their time here.

The latest contributor playtest gave us something worth keeping. Walking up to wood and stone made gathering feel natural. Then the player walked up to a slime and watched the same mining swing kill it. That’s where we lost the distinction between gathering and fighting.

Keep gathering simple. Give players a real choice about fighting. Someone who spends the evening building should be able to reach the same towns as someone who loves combat. The fighter might get there with a better axe or a bigger haul. Both should have a good evening.

Our immediate job is smaller. Let’s get a placeholder moving comfortably under a thumb on a real phone. We’ll use that experience to judge everything we add next.

## What the playtest taught us

The project lead played the contributor build. A follow-up code review confirmed that when enemies are active, the player automatically targets a nearby enemy ahead of nearby resources. Both use the same timed strike. That explains why the slime felt like another rock.

| Situation | What we want the player to experience |
| --- | --- |
| Walk up to a tree or rock | Gathering is easy to start. The player can tell what they collected. |
| Walk past a slime while gathering | The player can recognize danger and choose how to respond. A gathering swing alone shouldn’t silently resolve the encounter. |
| Choose to fight | The player can tell what weapon or ability fired, what it hit, and when the enemy is about to strike back. |
| Choose to avoid combat | A builder can still gather essentials, expand, and reach the next town. |

**Open decision for the project lead** — Should weapons fire automatically once the player enters a combat encounter, or should the player deliberately initiate an attack? Before changing controls, describe what the player does with their thumb and what they see in response. A new animation alone won’t settle that question.

## Milestone timeline

This is a proposed sequence. Only the first milestone is active. Each checkpoint describes what we should be able to demonstrate before moving on.

### 1 · Prove movement on Android — current

Start with the existing Godot project on Nobara. Confirm which local copy and starting scene we’re using. The workspace contains both a main project and a contributor copy.

Use a grayscale clearing and a blob. Install a native debug APK on the project lead’s Pixel. Keep final art and iOS for later.

**Ready to move on when** the lead can steer in all eight directions, switch between straight and diagonal movement without a speed jump, and lift a thumb to stop. Test this on the phone itself.

### 2 · Separate gathering from combat — proposed next

Use a small test area with a tree, a rock, a slime, and room to walk around it. Keep the gathering behavior that worked. Agree on the combat trigger before implementing it.

**Ready to move on when** a tester can demonstrate gathering, avoiding a fight, and engaging an enemy as three distinct choices. Ask the tester what started the fight and how they knew they were attacking.

### 3 · Prove the first settlement loop

Gather materials, craft a tool, and build something visible. Give combat an optional payoff. For example, monster gold could help craft a golden axe that speeds up wood gathering.

**Ready to move on when** one tester completes the build without fighting and another can explain what fighting helped them do sooner.

### 4 · Give players a reason to travel

Try two ways to reach the same new town. Builders invest materials and time. Fighters can choose a Bullet Heaven expedition. On repeat trips, try a short travel challenge where a missed hazard costs the bonus while arrival and basic cargo stay safe.

**Ready to move on when** both routes reach the same destination and a returning traveler can point to a change their trips helped create, such as a bridge that removes a washout.

### 5 · Give a finished collection a future

Explore founding a new settlement while keeping old towns on the map. Try separate town and combat idols that change how the next settlement or run plays. Let players finish their collection.

**Ready to move on when** a returning player can choose a different strategy, revisit an old town, or develop a favorite road without needing an endless stat increase or a live event.

## Design notes for later

- **World and story.** The base game, including Bullet Heaven, has no required plot, chosen hero, or final villain. Optional stories and collaborations can stand alone.
- **Day and night.** Sleep safely or stay out for extra resources. If nearby enemies block sleep, explain why and allow retreat. Crops, workshops, and shipments advance through the night either way.
- **Roads.** Show frequent travel through bridges, traders, patrols, and outposts. Keep crossing counts hidden. Exact thresholds, expedition lengths, and bonuses remain open for testing.
- **Art and combat.** The lead plans to draw the original hero in 256×256 frames in eight directions and create signature weapons. Try melee, ranged, and ward-based play with placeholders before committing to full animation sets.
- **Rewards and trust.** Show exact gem costs, keep real-money purchases in store checkout, and test interrupted or repeated claims for lost or duplicate rewards. A session PIN is an idea for a deliberate checkpoint. It cannot establish that a player is human. Use saved finish times for offline construction. No mining or hidden background work.
- **Release planning.** Review ad and analytics collection before submission. Keep signing credentials out of the app and repository. Link official signed releases from the repository. Decide code, art, and branding licenses separately before 1.0. Invite-code co-op remains a later possibility.

## Contributor assignment — Day: Ward Keeper

**Assigned to:** Day  
**Focus:** Explore the Ward Keeper as Lilith's third combat archetype alongside melee and ranged magic.

### Character direction

- The Ward Keeper specializes in area control and positioning rather than direct melee or ranged damage.
- Start with a placeholder character and a visible ward zone. The player should have a meaningful choice between holding their position for another pulse and relocating before being overwhelmed.
- Holy and demonic are possible future specializations, not locked themes or factions. One possible branch rewards staying inside the ward; another rewards leaving at the right moment to release its effect.
- Keep the Ward Keeper distinct from the proposed Angel Idol, which triggers a holy burst on health pickups. Neither system needs an authored storyline.
- The character should fit an approachable, optional Bullet Heaven mode. Never require it for essential gathering or settlement progression.

### First handoff

- [ ] Propose the Ward Keeper's basic ability, how it behaves, and what the player sees when it activates.
- [ ] Sketch the core movement/positioning decision and a simple test encounter using placeholder art.
- [ ] Identify open choices (ward placement, automatic versus deliberate activation, duration, cooldown, radius, and branch behavior) rather than locking in final numbers.
- [ ] Review the concept with the project lead before integrating any combat changes or creating final character art.

This assignment is a character-design direction, not a change to the current Android movement milestone. Coordinate implementation and final art with the project lead. Keep `AGENTS.md` and its coaching-first workflow in mind.

## How to hand off a playtest

Pick one milestone and report one concrete interaction. Include the device and build so someone else can repeat it. Label anything you only reviewed in code.

| Field | Example from the contributor drop |
| --- | --- |
| Device and build | Contributor copy. Device and revision weren’t recorded. |
| What I did | Walked up to a slime the same way I approached a rock. |
| What happened | The character repeated the gathering swing until the slime died. |
| What felt right | Collecting wood and stone was straightforward. |
| What needs a decision | What action should begin combat, and how should the player recognize it? |

**Before taking on work**, confirm the active task with the project lead. Future milestones are discussion material. Pre-1.0 pushes can keep collaborators current when authorized. New invitations wait for the Pixel demo and the lead’s explicit go-ahead.
