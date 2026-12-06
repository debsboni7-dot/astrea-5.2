# ASTREA REBORN 5.2 - Product vision and continuity brief

This document preserves the high-level direction for future development. It describes the intended game, not a claim that all listed systems already exist in the current playable slice.

## Core identity
- Genre: persistent, multiplayer-only, open-world medieval fantasy action MMORPG.
- Visual identity: Neo Fantasy, cinematic monumental environments, vivid violet/magenta/blue accents, luminous magic, atmospheric depth, detailed 3D worlds. Adapt each continent's palette and scenery rather than repeating one backdrop.
- Character presentation: anime semi-realistic leaning toward realistic proportions and detailed 3D characters.
- Platforms: mobile is the immediate practical target; PC, Mac, iPhone and tablets are also intended. Console support is a later ambition.
- The current repository is a Godot 4.4.1 foundation. Do not silently replace it with Unreal or another engine.

## World
- Five initial continents with distinct identities:
  - Astrea: beginner-friendly plains, agriculture, livestock, low threat.
  - Van: forests and wood.
  - Burg: desert, resources and medium-threat creatures.
  - Night: social and crime-focused territory, with no ordinary monsters.
  - Noir: dangerous territory with aggressive monsters.
- The long-term world-scale ambition is enormous (eventually discussed as 6.9 million km²). Treat this as a long-term design target, not a near-term technical requirement.
- Persistent progression and territory systems are intended. Do not implement resets or wipe player progress casually.

## Races and identity
Planned playable races and their intended bonuses:
- Human: baseline.
- Elf: +10% nature affinity; cannot use dark/demon magic.
- Dwarf: +15% defense; basic abilities only.
- Demon: +20% dark/demon affinity; cannot use light/nature magic.
- Angel: +20% light affinity; cannot use demon magic.
- Orc: +14% physical and fire affinity; cannot use light/nature magic.
- Dragonoid: +15% destruction affinity.

Player's real character name is permanent. Adventurer pseudonym may be changed every 30 days. Race selection should be a clear vertical list with a full-body character preview.

## Combat and progression
- Weapon mastery and strength improve through use.
- No polearms.
- Five technique slots: slots 1-3 normal techniques, slots 4-5 ultimate techniques.
- Magic schools planned: fire, water, wind, earth, ice, lightning, nature, light, dark/demon.
- School access and skill progression should be based on use and progression, not a generic point-allocation menu.
- Death should not remove earned experience.

## Design constraints
- Keep the experience mobile-first, landscape, readable, and touch-friendly.
- Use luminous selection borders and a bright, detailed fantasy presentation. Avoid making the entire game uniformly dark.
- Optimize for stable performance; the long-term target discussed was 40-60 FPS on capable devices, but benchmark actual hardware before making promises.
- Multiplayer, persistence, world scale, and platform support require staged engineering. Build a reliable vertical slice first and do not pretend prototype systems are production MMO infrastructure.

## Current implementation reality
Consult `docs/ARCHITECTURE.md` and `docs/AUDIT.md` for what is actually implemented. The existing foundation includes Godot scenes and scripts for player movement, mobile controls, combat primitives, inventory, dialogue, quests, save/state systems, world environment, and tests. Many of the grand MMORPG systems above remain design targets.
