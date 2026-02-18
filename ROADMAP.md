# ROADMAP.md

Roadmap for a Jak-like 2D Side-Scroller built in C (C17) + SDL3.

Core idea: translate the structure/design pillars of *Jak & Daxter: The Precursor Legacy* into a 2D collectathon platformer:
- Movement-first feel
- Hub + spoke world layout with shortcuts
- Major collectibles to unlock gates
- Currency + upgrades
- Eco (temporary power states) for puzzles/combat

This roadmap is written to be actionable for repo-driven agents (Codex) and to create a clear development pathway.

---

## Guiding Principles

1. **Ship playable builds early and often.**
2. **Movement feel is priority #1.** If it feels wrong, stop and fix it.
3. **Determinism & stability > fancy features.**
4. **Data-driven content early** (maps, entities, triggers), avoid hardcoded levels.
5. **Scope control**: postpone complex physics (slopes), procedural generation, and big combat systems until the core loop is fun.

Definition of Done for any milestone:
- Builds and runs
- No crashes in normal play
- Clear input responsiveness
- Basic debug tools exist to validate behavior

---

## Phase 0 — Repo & Engine Skeleton (Foundation)

### Goals
- Project compiles on at least one platform (Linux recommended first).
- SDL3 app loop is stable with fixed timestep.
- Logging, basic assertions, and simple debug overlay exist.

### Required Features
- SDL3 init/shutdown wrapper
- Window + renderer creation
- Fixed timestep update (target 60Hz)
- Input: keyboard (and optional gamepad) with edge detection (pressed/released) + held
- Asset loading: textures (SDL_image optional), font/text (SDL_ttf optional, can be delayed)
- Minimal build system: `Makefile` (and optional `CMakeLists.txt`)
- Folder layout consistent with README

### Deliverable
- `main` runs and shows a blank world with a debug overlay (FPS, dt, input state).

### Exit Criteria
- 60Hz fixed update confirmed
- No memory leaks on clean exit (basic valgrind pass if possible)
- Deterministic update order documented

---

## Phase 1 — Movement Prototype (Core Feel)

### Goals
- Player movement feels good in a simple test map.
- Collision and camera are stable and predictable.

### Required Features
Player:
- Accel/decel movement
- Variable jump height (hold jump = higher)
- Coyote time + jump buffer
- Air control tuning
- Separate gravity (rise vs fall multiplier)
- Basic actions: spin attack (no enemies yet), interact placeholder
- Drop-through one-way platforms

World:
- Tile-based collision layer (solid tiles)
- One-way platform tiles
- Checkpoint + respawn

Camera:
- Smooth follow
- Deadzone
- Velocity lookahead
- Level bounds clamp

Debug Tools:
- Toggle collision visualization
- Show player velocity, grounded state, jump buffer, coyote timer

### Deliverable
- One test map (`test_movement`) with:
  - flat ground
  - stairs/steps (no slopes)
  - gaps
  - one-way platforms
  - moving platform (optional in Phase 1, otherwise Phase 2)

### Exit Criteria
- Movement tuning constants live in one place and are easy to tweak
- No jitter on camera
- No common collision failures (sticking, tunneling at normal speeds)

---

## Phase 2 — Core Collect Loop (Collectathon Basics)

### Goals
- Player can collect currency and major collectibles.
- Hub gate unlocking exists (even if only one gate).

### Required Features
Collectibles:
- Orbs (currency): scattered pickups + counter
- Core Relics (major): pickup + inventory tracking
- Area completion summary UI (minimal)

Progression:
- Gate that unlocks when player has X relics
- Simple upgrade placeholder menu (even if no real upgrades yet)

UI:
- HUD: health placeholder, orb count, relic count
- Minimal pause menu (resume, quit)

Save (lightweight):
- Save relics + orbs + unlocked gate state
- One save slot is fine

### Deliverable
- Map: `hub_1` with:
  - NPC placeholder(s)
  - 1 gate requiring relics
  - 1 branch entry to `level_1`
- Map: `level_1` with:
  - Orbs + 1–2 relic pickups
  - checkpoint(s)

### Exit Criteria
- Collectibles persist across reload
- Gate state persists
- HUD stable and readable

---

## Phase 3 — Risk & Combat Layer (Enemies + Damage)

### Goals
- Add meaningful failure states: damage, knockback, hazards.
- Add at least two enemy archetypes.

### Required Features
Player Health:
- HP system (hearts or bar)
- Damage + knockback
- Invincibility frames
- Death + respawn at checkpoint (lose some orbs optional)

Enemies (minimum 2):
- Walker: patrol + edge turn
- Charger: wind-up then dash
Optional 3rd:
- Shooter: simple projectile

Combat:
- Spin attack hits enemies (hitbox system)
- Basic hitstop on hits (few frames)
- Enemy drops orbs or eco

Hazards:
- Spikes/pits
- Damage volumes

### Deliverable
- `level_1` updated with enemy encounters and hazards
- One “combat room” that validates stability

### Exit Criteria
- No “hitbox spam” (single hit registers per swing)
- I-frames prevent instant multi-hit deaths
- Enemy movement stable on platforms

---

## Phase 4 — Eco System v1 (Jak Signature Mechanic)

### Goals
- Eco becomes a temporary power state that enables puzzles and combat variance.

### Required Features
Eco Meter + State:
- Eco types (start with 2):
  - Blue Eco: speed boost / device activation
  - Red Eco: stronger attack / break blocks
- Eco pickups and/or vents that fill meter
- Timer-based effects
- UI for eco meter + current eco

Eco Devices:
- Eco door/device that requires specific eco to activate
- Breakable blocks that require red eco

### Deliverable
- `level_eco_intro` map demonstrating:
  - blue eco device gate
  - red eco breakables
  - eco vent refill

### Exit Criteria
- Eco state transitions are consistent and debuggable
- Devices reliably detect eco state
- UI clearly indicates eco type + remaining duration/meter

---

## Phase 5 — NPCs, Quests, and Hub Life

### Goals
- Make hubs feel alive and progression feel guided.
- Add quests that award relics.

### Required Features
Dialogue:
- Simple dialog box system with multi-line text
- NPC interaction trigger

Quest System:
- Quest states: NOT_STARTED / ACTIVE / COMPLETE
- Quest objectives: collect X, reach zone, defeat enemies
- Rewards: relic or large orb bundle

Hub Systems:
- Gate + quest integration
- Optional shop/trade placeholder (orb spending)

### Deliverable
- `hub_1` includes:
  - at least 2 NPCs
  - 1 quest awarding a relic
  - 1 gate requiring relics

### Exit Criteria
- Quest progress persists in save
- Quest reward cannot be duplicated
- Dialogue does not break input/state

---

## Phase 6 — Content Pipeline (Data-Driven Levels)

### Goals
- Stop hardcoding content and support rapid expansion.

### Required Features
Maps:
- Load tilemap from external data (Tiled .tmx or custom format)
- Layers: solid collision, one-way platforms, deco, entities, triggers

Entities from Data:
- Place enemies, pickups, NPCs via map objects
- Parameterized spawns (enemy type, patrol range, etc.)

Triggers:
- Rect zones with actions:
  - checkpoint
  - load map
  - gate requirement check
  - start timed challenge
  - show dialogue

Tools:
- Minimal validator or debug print for map content
- Hot reload optional (nice-to-have)

### Deliverable
- Convert existing hub/levels to data-driven loading
- Add at least 2 new small challenge maps quickly using the pipeline

### Exit Criteria
- New map can be added without code changes (or minimal registration only)
- Entities load reliably and appear in correct positions

---

## Phase 7 — Vertical Slice (TPL-Style Mini Game)

### Goals
Prove the full loop end-to-end with enough content to feel like a game.

### Required Content (Minimum)
- 1 hub (hub_1)
- 2 branching levels (level_1, level_2)
- 1 eco-focused mini-level (level_eco_intro)
- 2 enemy types
- 2 eco types
- 1 quest
- 3 relic objectives per level (mix of challenge types)
- 7 “flies” per area (optional here; can be Phase 8)

Objective Types to Include
- Reach endpoint (platforming)
- Timed route
- Combat room clear
- Eco puzzle
- Optional collectible challenge

### Deliverable
- A build that a new player can play for 15–30 minutes and understand:
  - movement
  - collectibles
  - eco
  - gates
  - quests

### Exit Criteria
- Stable playthrough from start to unlocking the hub gate
- Save/load works
- No major progression blockers

---

## Phase 8 — Expansion & Polish Pass

### Goals
- Add depth and improve feel/feedback.
- Expand the world toward Hub 2.

### Features (Pick in Order)
Polish:
- Better animation system (state machine, blending)
- Particles: dust, impact sparks, eco glow
- Audio: footsteps, attacks, pickups, ambience, music transitions
- Screen shake + camera effects (small, tasteful)

Gameplay:
- Add Scout Flies (7 per area) with completion reward
- Add 1 miniboss
- Add upgrades:
  - orb magnet radius
  - extra health
  - eco duration
  - movement tech (dash/air dash)

World:
- Add Hub 2 + 3 levels
- Add shortcuts and revisit mechanics (metroid-lite)

### Exit Criteria
- 1–2 hours of content with clear progression
- Performance stable on target hardware

---

## Optional Stretch Goals (Post-Core)

- Slopes (only if collision system is mature)
- Advanced eco types (yellow ranged, light/dark interactions)
- Challenge gauntlets and speedrun timers
- Modding support (external scripting, content packs)
- Rebindable controls + gamepad-first UX

---

## Immediate Next Tasks (Suggested)

1. Implement fixed timestep + input edge states
2. Create player controller with coyote + buffer + variable jump
3. Build a minimal tile collision test map and camera follow
4. Add orb pickup + HUD counters
5. Add relic and gate unlock in hub_1

When in doubt: make movement better and build the smallest playable loop.
