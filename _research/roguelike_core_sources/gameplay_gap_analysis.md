# Roguelike Gameplay Gap Analysis For Last Hope First Peace

Date: 2026-07-14

Purpose: compare Last Hope First Peace against mature roguelike/survival
sources and record what gameplay is still missing or worth learning from.

This document is research only. External repositories are pattern references.
Do not copy code, data, text, or assets into Last Hope or ShinokuteGameCore.

## Current Last Hope Baseline

- Five campaign levels with wave clear and a boss clear condition on level 5.
- Arena size, edge margin, spawn tuning, difficulty curve, enemy archetypes,
  projectile archetypes, threat schedule, upgrade pool, and character update
  table are SSOT-backed by game resources.
- Existing enemy roles are narrow: `drone` chaser and `runner` fast flanker.
- Existing projectile roles are narrow: `signal_bolt` nearest-target straight
  bolt and `pierce_bolt` aim-direction piercing bolt.
- Existing run rewards are wave-clear upgrade choices only.
- Existing long-term progression is score/profile/leaderboard wiring, not a
  gameplay achievement or discovery system.

## Source Patterns Reviewed

| Source | Useful pattern | License risk | Use mode |
|---|---|---|---|
| Cataclysm: Dark Days Ahead | Data-driven achievements, scenarios, weather, overmap/mapgen, monsters, recipes, requirements, missions, survival pressure | High for direct reuse | Conceptual reference only |
| Cataclysm: Bright Nights | Similar data-driven survival stack, cleaner fork structure in some areas, rich JSON content categories | High for direct reuse | Conceptual reference only |
| Dungeon Crawl Stone Soup | Branch/depth progression, monster habitat/placement constraints, score/milestone records, god/piety/faction-like progression, rich monster roles | GPL | Conceptual reference only |
| Shattered Pixel Dungeon | Mobile-first run state, daily/custom seeds, limited drops, challenge masks, actor scheduler, badges/journal, quickslot/toolbar | GPLv3 | Conceptual/UI pattern only |

## Gameplay Gaps

| Priority | Gap | Source lesson | Last Hope proposal | Owner | Core rule |
|---|---|---|---|---|---|
| P0 | Enemy roles too shallow | DCSS and Pixel Dungeon use monsters with distinct roles, habitats, spells, packs, and boss variants. | Add game-owned enemy archetypes: tank, shooter, splitter, bomber, shield/support, spawner, aura jammer, elite/champion variants. | Game | Core must not know enemy ids or combat roles. |
| P0 | Wave director lacks role budget | Mature roguelikes control placement by depth, branch, habitat, rarity, bands, and difficulty context. | Expand `threat_schedule` into game-owned role budgets: max concurrent role count, spawn lane/edge mix, elite quota, support quota, boss add quota. | Game | Core can keep weighted picker only; director semantics stay game. |
| P0 | Rewards are only wave upgrades | Shattered uses limited drops and controlled item generation to avoid runaway or scarcity. | Add game-owned reward budget: guaranteed upgrade cadence, rare upgrade caps, healing/repair drops, boss reward table, pity counters. | Game first; possible core primitive later | Core may later get generic limited-counter or budget resolver only after another game needs it. |
| P1 | Run identity missing | Shattered tracks seed, daily run, custom seed, daily replay, generated levels, dropped items. | Add run seed and challenge mask to Last Hope run start; let threat schedule and upgrade rolls use seeded RNG for replay/debug. | Core primitive plus game meaning | Core may own generic run seed/challenge fields; game owns challenge effects. |
| P1 | Challenge modes missing | Shattered challenge mask includes no healing, darkness, champion enemies, stronger bosses. | Add game-owned challenge definitions: no repairs, weak signal, dark sector, elite swarm, no pierce, faster boss, limited upgrades. | Game + UI | Core only stores selected modifier ids/mask if reused. |
| P1 | Meta achievements thin | CDDA achievements and Shattered badges track kills, survival time, discoveries, boss clears, item/crafting feats. | Add achievement/event-stat table: first boss kill, no-hit sector, kill counts by enemy role, clear with challenge, max wave streak. | Core candidate plus game definitions | Core may own generic event-stat/achievement evaluator; definitions, icons, labels stay game/UI. |
| P1 | Map is flat | CDDA overmap/mapgen and DCSS branches make location matter. | Add arena features as SSOT segments: hazard zones, cover/obstacles, repair beacon, signal relay, choke lanes, boss arena phase zones. | Game | Core progression can validate layout dictionaries only. |
| P1 | Boss lacks phase mechanics | Shattered stronger bosses and DCSS branch ends use unique boss pressure, not only HP. | Add boss phases: add waves, shield windows, signal storm, dash/ranged pattern, objective interrupt. | Game | Core should only see final `boss_defeated` move/result. |
| P2 | Projectiles have little build variety | Mature roguelikes have equipment/item identity and status interactions. | Add projectile archetypes: chain, orbit, mine, beam, cone, shotgun, slow field, DOT, knockback. | Game | Core must not know projectile behavior. |
| P2 | Status/effect system absent | Roguelikes use buffs, debuffs, clouds, traps, weather, poison, fear, light/darkness. | Add game-owned status tags: slow, jammed, shielded, marked, burning signal, repair-over-time. | Game first; possible generic modifier stack later | Core may later get `TimedModifierStack`; concrete statuses stay game. |
| P2 | Mobile combat UX not mature | Shattered uses quickslot/toolbar and mobile-first windows. | Add mobile HUD/input spec: virtual stick, auto-fire toggle, upgrade cards sized for touch, quick active button if active skills exist. | UI/function skin + platform adapter | Core can own input binding semantics; layout/art stays UI/platform. |
| P2 | Score history/result detail thin | DCSS score/milestone/chardump records context, cause, branch, stats. | Add result payload detail: level, wave, enemy mix, upgrades picked, challenge ids, boss time, damage taken. | Core payload shape plus game fields | Core can store generic score dict; game owns fields. |
| P3 | Survival/crafting too broad for this shooter | CDDA hunger, thirst, crafting, NPC missions, overmap travel are a different scope. | Do not add now. Save as future survival/roguelike plugin research. | Separate genre plugin later | Do not load into base ShinokuteGameCore. |

## Preserved Turn-Based Reference

Turn-based lessons are not discarded. They are parked for a future game that
needs tile/turn logic, not for this realtime Last Hope movement slice.

- Shattered Pixel Dungeon and DCSS are useful for actor turn order, speed tiers,
  priority/energy scheduling, branch/depth monster placement, and run-state
  bookkeeping.
- CDDA is useful for action move costs, actor move-point budgets, conditions
  affecting action cost, and shared scheduling for player, monsters, NPCs, and
  environment events.
- Future core candidate: `Turn/EnergyScheduler`, if two games need the same
  abstract contract.
- Not used now: Last Hope remains realtime. Its control feel uses generic
  vector input, kinematic velocity solving, and steering primitives only.

## Recommended Next Slice

Do not touch base core yet. Improve Last Hope game depth first with SSOT tests:

1. Add enemy role expansion in game SSOT: shooter, tank, splitter, support, elite modifier.
2. Add threat director role budget fields and tests.
3. Add reward budget / limited upgrade counters in game.
4. Add run seed + challenge mask as minimal core candidate only if tests prove
   the shape is generic and game effects remain outside core.

## Core Candidate Backlog

| Candidate | When allowed | Core owns | Game/UI owns |
|---|---|---|---|
| Run seed context | Needed by two games or Last Hope replay/debug needs become stable | seed value, run id, deterministic RNG handoff contract | seed effects, enemy/reward tables, UI display |
| Challenge/modifier selection | Two games need same selected-modifier storage shape | selected ids/mask, validation, persistence | modifier definitions, gameplay effects, icons, descriptions |
| Event-stat achievement evaluator | Another game also needs achievements beyond leaderboard | event counters, requirement comparator, unlock state | achievement ids, labels, icons, reward meaning, UI |
| Limited counter/budget resolver | Another game needs capped reward/drop selection | generic id counters, caps, reset/store/restore | reward ids, drop meaning, spawn/drop effects |
| Timed modifier stack | Two games need abstract duration modifiers | target key, op, value, duration bookkeeping | concrete stat mapping, status names, VFX |

## Explicit Non-Core Items

- Enemy AI, shooter roles, projectile behavior, boss phases, hazards, map
  objects, upgrade meanings, rewards, drop ids, challenge meanings, survival
  meters, crafting, inventory, weather effects, branch lore, UI panels, art,
  labels, icons, and mobile layout stay out of ShinokuteGameCore.
- Cataclysm, DCSS, and Shattered code/data stay out of both core and game
  runtime. Only architecture lessons are recorded here.
