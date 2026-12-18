# ASTREA — Master Technical Specification

**Document:** Master architecture and implementation contract  
**Project repository:** `debsboni7-dot/astrea-5.2`  
**Development branch:** `feature/game-foundation`  
**Current engine baseline:** Godot 4.4.1  
**Status:** Target architecture and staged roadmap; not a statement that all listed features are implemented.

---

## 1. Purpose and authority

This document translates ASTREA's long-term game vision into an implementable architecture. It is a planning and engineering contract for Claude and future contributors.

It does not authorize a rewrite, engine migration, paid service, paid asset generation, deletion of existing files, or reset of player data.

When documents disagree, follow this precedence:
1. The actual project files, scenes, tests, and current Git history for implementation facts.
2. `AGENTS.md` for contributor workflow and safety rules.
3. `docs/ARCHITECTURE.md` and `docs/AUDIT.md` for the current implementation map and known limitations.
4. `docs/ASTREA_PRODUCT_VISION.md` for product direction.
5. This document for the target architecture and staged roadmap.

Update the relevant documents when verified implementation changes. Never describe a planned feature as implemented.

## 2. Project identity

ASTREA is intended to become a persistent, multiplayer-only, open-world medieval-fantasy action MMORPG.

Product principles:
- A living world with persistent history and player-created consequences.
- Player freedom through extensible systems, not unrestricted execution of arbitrary code.
- A bright, monumental Neo Fantasy identity, with varied continent palettes and luminous magic.
- Anime semi-realistic characters with relatively realistic proportions.
- Mobile-first landscape interaction, with PC and other platforms as later or parallel targets where practical.
- Combat, crafting, discovery, social systems, economy, and world simulation must reinforce one another.
- The first priority is a stable, testable vertical slice, not a premature attempt to simulate the entire long-term world.

The five initial continents retain their established identities:
- Astrea: beginner-friendly plains, agriculture, livestock, low threat.
- Van: forests and wood.
- Burg: desert, resources, medium-threat creatures.
- Night: social and crime-focused territory, without ordinary monsters.
- Noir: dangerous territory with aggressive monsters.

The very large long-term world-size ambition is a design target, not a near-term implementation requirement.

## 3. Current technical baseline: preserve the repository

The inspected development branch contains a Godot project:
- `project.godot` identifies Godot 4.4.1 and the main scene `game/world/test_astrea.tscn`.
- Rendering uses Godot Compatibility.
- The project is configured for landscape presentation and touch-oriented controls.
- Existing autoloads include `EventBus`, `GameState`, `SaveManager`, `QuestManager`, and `DataDB`.
- Existing systems include player control, combat primitives, enemy behavior, inventory/equipment, dialogue, quests, persistent chests, region management, mobile controls, and save/state handling.
- Existing automated checks include pure-system tests, player-ground tests, GLB validation, terrain texture validation, and a GitHub Actions visual-check workflow.

**Engine rule:** Godot 4.4.1 is the current runtime and project baseline. Do not replace it with Unreal, Three.js, Unity, or another engine without an explicit product decision and a separately reviewed migration plan. Blender is an asset-authoring tool, not the game runtime. Use the ordinary installed Blender environment; do not assume or require a paid “Blender Pro” edition.

Claude is the coding and integration agent. It must inspect the actual repository before editing and must not invent files, APIs, systems, or test results.

## 4. Architecture principles

### 4.1 Modular core

Build independent modules with explicit contracts. Modules communicate through typed data, stable interfaces, and the existing event bus where appropriate. Avoid hidden cross-dependencies and global mutable state.

### 4.2 Data-driven content

Where possible, content definitions belong in validated data resources rather than hard-coded branches:
- item and material definitions;
- recipes and crafting requirements;
- creature attributes and behavior profiles;
- region and biome definitions;
- skills, techniques, and magic effects;
- quest and event definitions;
- ownership and permission policies.

Use Godot-native resources and/or versioned JSON where each is appropriate. Validate all external or player-authored data before it enters the simulation.

### 4.3 Server authority as a target

The long-term MMORPG must not trust clients for consequential state. Combat outcomes, inventory transfers, currency, ownership, crafting results, permissions, and persistence must eventually be validated by authoritative server-side logic.

The production multiplayer backend, hosting model, database, and regional deployment topology are **not selected by this document**. Evaluate them with a small, measurable technical proof before committing to a paid or difficult-to-reverse service.

### 4.4 Persistent and versioned data

Persist important world and player state using versioned schemas and migrations. Preserve compatibility with existing saves. Any migration must be tested against a copy of representative old save data before rollout.

### 4.5 Performance tiers

Simulation fidelity must depend on relevance:
- Near active players: detailed interaction and physics.
- Nearby but inactive: reduced update frequency.
- Distant regions: aggregated or event-based simulation.
- Dormant regions: deterministic catch-up from recorded inputs and elapsed world time, where safe.

Never simulate every tree, animal, machine, and NPC at full detail continuously.

### 4.6 Safe extensibility

Player-created behavior must use a constrained, declarative system such as validated behavior graphs, approved operations, bounded parameters, and versioned components. Do not execute arbitrary player code, native modules, scripts, or server commands.

Apply limits to graph size, execution steps, recursion, object counts, network messages, memory, and simulation time. Validate and version every published creation. Keep rollback and abuse reporting possible.

## 5. Target system domains

The following domains describe the intended product. They are not all present in the current playable slice.

### 5.1 Foundation and shared services

Responsibilities:
- Entity/component identity and lifecycle.
- Event routing and module interfaces.
- Configuration and feature flags.
- Data registry and schema validation.
- Permissions and ownership primitives.
- Logging, diagnostics, and error reporting.
- Save/load contracts and version migrations.

The existing `EventBus`, `GameState`, `SaveManager`, and `DataDB` are starting points. Extend them only after inspecting their current contracts and tests.

### 5.2 Physical simulation

Target capabilities:
- Collision, mass, weight, friction, elasticity, durability, and constraints.
- Stable interactions for doors, bridges, objects, tools, machines, and structures.
- Simplified heat, pressure, fluids, electricity, and material reactions only when gameplay requires them.
- Clear quality tiers for mobile performance.

Use Godot's existing physics facilities first. Do not add a second physics engine without a demonstrated gap, compatibility review, and performance test.

### 5.3 Material system

Materials may define validated properties such as density, hardness, toughness, elasticity, brittleness, conductivity, thermal behavior, combustibility, corrosion, and crafting value.

Supported transformations may include cutting, forging, heating, cooling, mixing, polishing, compression, repair, and magical treatment. Results must follow explicit recipes or bounded simulation rules.

Discoveries should record provenance: creator, ingredients, process, conditions, tests, properties, version, and publication/ownership policy.

### 5.4 Behavior system

A behavior is a validated graph or rule set containing:
1. Trigger.
2. Conditions.
3. Approved actions.
4. Result and emitted events.

Examples include a pressure-triggered trap, a wood-processing machine, an irrigation controller, or a player-authored combat sequence. All behavior execution must be bounded, deterministic where possible, and server-validated when consequential.

### 5.5 Creation and construction

Players should eventually assemble and transform objects from available materials and components. The same underlying component definitions should power equipment, tools, machines, furniture, buildings, infrastructure, and vehicles.

A creation must have meaningful in-world behavior where appropriate: a door opens, a bridge has structural limits, a machine consumes inputs, and an item interacts with combat or crafting rules.

Support blueprints, version history, permissions, licensing, sharing, sale, repair, recycling, and validation. Do not promise literally unlimited shapes or functions; enforce technical, gameplay, and moderation limits.

### 5.6 Evolution and world history

Support use-based skill mastery, improvement of techniques, item wear, creature population changes, settlement growth, and civilization-level knowledge progression.

Separate immediate simulation from seasonal and generational simulation. Preserve significant events in a queryable world-history record. Forgotten knowledge may remain archived and be rediscovered.

Biological adaptation must be gradual and bounded by defined creature traits; do not imply instant arbitrary evolution.

### 5.7 Ecology and environment

Target systems include vegetation, wildlife populations, water, soil, climate, seasons, resources, pollution, biodiversity, and natural hazards.

Player actions can change local conditions. Consequences should be causal and bounded, not random punishment. Use aggregated population simulation for distant regions.

### 5.8 Economy and trade

Target systems include production, resource extraction, crafting, transport, storage, markets, supply and demand, contracts, wages, taxes, currency sinks/sources, lending, and business ownership.

Prevent unlimited resource and currency generation. Record transactions and enforce server-side validation. Monitor inflation, market concentration, exploits, and resource depletion.

### 5.9 Society, politics, and justice

Players may form communities, guilds, settlements, and political entities; establish laws, leadership, councils, treaties, taxes, and local institutions.

Distribute powers between residents, owners, communities, and leaders. No single office should silently override all other rights. Server-level protections must prevent local rules from enabling harassment, theft of accounts, or irreversible griefing.

Provide transparent law versions, jurisdiction, evidence records, appeal paths, and moderation escalation.

### 5.10 Professions and knowledge

Professions should be extensible combinations of skills, activities, tools, and permissions rather than a permanently closed list.

Knowledge may be private, licensed, shared, or public. Support books, blueprints, teaching, research records, archives, and attribution. Avoid making a player's private invention automatically public.

### 5.11 Combat and magic

Combat target:
- Physical attacks, defense, dodge, parry, counter, stamina/fatigue, and weapon mastery.
- Modular equipment and validated player-created techniques.
- Five technique slots as specified in the product vision.
- No polearms.
- Server-validated hit and damage outcomes in multiplayer.

Magic target:
- Fire, water, wind, earth, ice, lightning, nature, light, and dark/demon schools.
- Costs, conditions, limitations, interactions, and counterplay.
- Extensible spell effects assembled from approved operations.
- Preserve race/school restrictions and bonuses in `docs/ASTREA_PRODUCT_VISION.md`.

Do not implement unrestricted player-authored scripts as spells or attacks.

### 5.12 NPCs and creatures

Use a hybrid simulation:
- Deterministic state machines or behavior trees for routine actions.
- Utility/goal selection for contextual decisions.
- Small, bounded memory for relevant relationships and events.
- Aggregated population simulation when far from players.

Generative AI is not required for every NPC and must not become a mandatory per-frame or per-dialogue paid dependency. Dialogue remains text-only under current project rules.

### 5.13 Exploration, quests, and emergent events

Support authored quests alongside systemic events triggered by world conditions: shortages, discoveries, disputes, expeditions, threats, and community projects.

Player-created contracts and missions must be validated, have clear rewards and conditions, and resist duplication or reward exploits. Exploration records may be public, private, or protected.

### 5.14 Reputation and identity

Track distinct forms of reputation such as commerce, craft, research, combat, leadership, and community service. Do not collapse all social standing into one score. Reputation should be explainable, resistant to easy farming, and appealable where moderation or fraud is involved.

### 5.15 Multiplayer, persistence, and regional simulation

Before large-scale rollout, prove:
- Connection lifecycle and reconnection.
- State replication for players and relevant entities.
- Interest management and region/instance boundaries.
- Authoritative combat and inventory transactions.
- Persistence under disconnects and server restarts.
- Recovery after process or storage failure.
- Load testing with documented device/network profiles.

Do not claim support for one million concurrent players or a million players per server without measured evidence. Scale by region/shard/instance only after a working vertical slice and load tests establish the model.

### 5.16 Rendering, animation, audio, and interface

The current renderer is Godot Compatibility. Keep visuals mobile-conscious:
- Level of detail, visibility/occlusion, batching/instancing where appropriate.
- Texture and material budgets.
- Limited transparent effects and overdraw.
- Responsive landscape UI and touch targets.
- Input abstraction for touch, keyboard, and controller.
- Animation reuse and retargeting where compatible.
- Spatial audio and adaptive ambience only within performance budgets.

Blender is used to author and prepare models, rigs, animations, and scenes. Export validated GLB assets where compatible with the Godot import pipeline. Maintain source provenance and license records.

### 5.17 Security, moderation, and operations

Protect against:
- Client-side currency, inventory, combat, and ownership forgery.
- Duplication and replay exploits.
- Malformed creation graphs and oversized payloads.
- Unauthorized access to private creations or player data.
- Spam, harassment, and griefing.
- Server overload from excessive entities or behaviors.

Include rate limits, audit logs for valuable transactions, backups, restore procedures, moderation tools, and incident response.

### 5.18 Updates and compatibility

Use versioned data definitions and explicit migrations. New components must not silently invalidate old blueprints, saves, or player creations. Provide deprecation periods and compatibility adapters where practical. Test rollback before deploying schema-changing updates.

## 6. Proposed repository organization

This is a target organization, not an instruction to create every folder immediately. Preserve the existing paths and adopt new directories only when a real feature requires them.

```text
game/
  core/             # shared state, events, data, save contracts
  characters/       # player controller and character systems
  combat/
  inventory/
  progression/
  quests/
  npcs/
  enemies/
  world/
  creation/         # future: assembly, crafting, blueprints
  simulation/       # future: physics extensions, materials, behaviors
  economy/          # future
  society/          # future: politics, justice, professions
  environment/      # future: ecology and climate
  networking/       # future: multiplayer boundary and replication
  security/         # future: validation and abuse protection

data/
  items/
  npcs/
  quests/
  regions/
  materials/        # future
  recipes/          # future
  behaviors/        # future validated graph definitions

assets/
  models/
  animations/
  textures/
  materials/
  vfx/
  audio/

docs/
tests/
tools/
licenses/
```

Do not move existing scripts merely to match this diagram. Prefer small incremental additions and update references/tests when a move is genuinely necessary.

## 7. Development phases and gates

### Phase 0 — Repository audit and baseline
- Read `AGENTS.md`, README, architecture, audit, and product vision.
- Run the existing tests and visual workflow where available.
- Record the current playable path, known defects, and actual engine/tool versions.
- Do not edit until the audit and proposed file list are clear.

**Exit gate:** baseline tests and known failures are recorded; no unexplained project changes.

### Phase 1 — Stabilize the vertical slice
- Keep the current test world playable.
- Verify player movement, touch controls, camera, interaction, combat, inventory, equipment, dialogue, quests, chest persistence, and save/load.
- Fix regressions before adding broad systems.

**Exit gate:** relevant tests pass and a visual capture is inspected.

### Phase 2 — Data and simulation foundations
- Strengthen schemas and validation for items, regions, NPCs, and quests.
- Add material definitions and simple crafting only when connected to a playable loop.
- Define behavior graphs with a small approved action set.
- Add persistence and migration tests.

**Exit gate:** sample content can be loaded, validated, used, saved, and reloaded without data loss.

### Phase 3 — Single-player simulation prototypes
- Prototype construction, environment changes, basic economy, and NPC routines in a bounded test region.
- Measure frame time, memory, and entity counts on target hardware.
- Keep simulations deterministic and bounded where possible.

**Exit gate:** a repeatable playable demonstration with automated tests and measured performance.

### Phase 4 — Multiplayer proof of concept
- Select a server/backend only after a technical and cost comparison.
- Prove authoritative movement/combat/inventory transactions and persistence.
- Test latency, disconnects, reconnects, and concurrent clients.

**Exit gate:** documented load test and recovery test. No MMO-scale claim before evidence.

### Phase 5 — Expand civilization systems
- Add economy, professions, social governance, justice, knowledge, and territory systems in dependency order.
- Connect each new system to actual gameplay and persistent data.
- Add monitoring and anti-exploit controls before public exposure.

### Phase 6 — Scale, content, and live operations
- Introduce region partitioning and aggregated distant simulation.
- Add operational dashboards, backups, moderation workflows, patch compatibility, and rollback.
- Expand platforms only after performance and input validation.

## 8. Claude operating instructions

For every task:
1. Start by reading this document and `AGENTS.md`.
2. Inspect the actual branch, relevant scenes/scripts/data, and recent Git history.
3. Distinguish implemented behavior from planned behavior.
4. In plan mode, report the smallest coherent change, expected files, risks, and tests.
5. Work only on `feature/game-foundation` unless explicitly instructed otherwise.
6. Preserve existing save compatibility, assets, licenses, budgets, and gameplay.
7. Never replace the engine, project configuration, or architecture without explicit approval.
8. Never spend credits, call paid generation services, or add paid dependencies without prior approval.
9. Do not expose or commit credentials, tokens, or secrets.
10. Run relevant tests and inspect the complete diff.
11. Do not merge to `main` unless explicitly requested.
12. Report exact files changed, commands run, tests passed/failed, and remaining device checks.

### Required completion report

Every implementation task must end with:
- Summary of verified changes.
- Files created/modified/deleted.
- Tests and commands actually executed.
- Test results, including failures.
- Visual evidence or a clear statement that none was produced.
- Risks, limitations, and real-device checks still required.
- Commit SHA and branch, if a commit was made.

## 9. Asset and spending constraints

The repository's current production rules remain binding unless the user explicitly changes them:
- Meshy 6 Lite only for new 3D generation.
- Maximum of 15 GLB files under the documented project cap.
- Meshy spending cap: 1,000 credits.
- Higgsfield spending cap: 20 credits.
- Verify actual cost before any paid operation.
- No paid generation without explicit user approval.
- Existing assets and licenses must be checked before replacement or redistribution.
- No voice-over or narration; in-game dialogue is text-only.

The installed Blender application may be used for local asset authoring and conversion. Do not assume a paid Blender edition, paid add-ons, or cloud rendering.

## 10. Non-goals and claims discipline

This architecture does not promise:
- Infinite arbitrary player actions or unrestricted code execution.
- A fully simulated planet at full fidelity.
- One million concurrent players or one million players on a single server.
- Production-grade MMO networking before a tested server architecture exists.
- Realistic biological, chemical, or economic simulation in every detail.
- That all target systems already exist in the repository.

Build a coherent, extensible game in measurable stages. Prefer a small working system over a huge untested framework.
