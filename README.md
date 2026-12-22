# Project Lilith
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
- **Art and combat.** The lead plans to draw the original 32×32 hero in eight directions and create signature weapons. Try melee, ranged, and ward-based play with placeholders before committing to full animation sets.
- **Rewards and trust.** Show exact gem costs, keep real-money purchases in store checkout, and test interrupted or repeated claims for lost or duplicate rewards. A session PIN is an idea for a deliberate checkpoint. It cannot establish that a player is human. Use saved finish times for offline construction. No mining or hidden background work.
- **Release planning.** Review ad and analytics collection before submission. Keep signing credentials out of the app and repository. Link official signed releases from the repository. Decide code, art, and branding licenses separately before 1.0. Invite-code co-op remains a later possibility.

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
