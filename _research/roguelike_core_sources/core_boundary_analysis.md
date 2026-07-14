# Roguelike Research Core Boundary Analysis

Date: 2026-07-14

Purpose: record what the roguelike/survival source review taught ShinokuteGameCore, and which researched systems must not enter core yet.

## Core Rule

Core receives reusable primitives only: validation, table resolution, lifecycle signals, generic schedulers, and generic event/effect containers.

Game keeps concrete gameplay: combat rules, enemy AI, projectiles, inventory semantics, survival meters, map generation, and per-genre tuning.

UI/function skin keeps presentation: modals, tabs, buttons, item list visuals, log layout, mobile arrangement, art, text, and theme metrics.

## Not Loaded Into Core

| Source pattern | Keep out of core | Owner | Why | Revisit trigger |
|---|---|---|---|---|
| `godot-roguelike-example/src/combat.gd` | Melee/ranged/AOE combat formulas, damage types, hit math, resistance math | Game | Combat is genre and rules specific. Core must not know bullets, melee, armor, or resistances. | Two or more games need the same abstract damage pipeline shape, not the same formulas. |
| `godot-roguelike-example/src/actions/fire_action.gd` and projectile effects | Projectile trajectories, pierce, thrown item logic, AOE damage behavior | Game | Projectile behavior depends on shooter/roguelike rules and scene nodes. | Extract only a generic `ActionEffect` container if multiple games need effect reporting. |
| `godot-roguelike-example/src/monster_ai.gd` | Behavior tree nodes such as chase player, flee, equip weapon, fire at player | Game | AI nodes depend on map shape, inventory, combat, visibility, player lookup, and enemy identity. | Consider generic behavior-tree runner only after another game needs behavior trees with game-owned node implementations. |
| `godot-roguelike-example/src/map_generators/*` | Dungeon rooms, corridors, obstacles, stairs, decorations, world-gen algorithms | Game or genre plugin | Map topology and tile semantics are game content/rules. Core progression can validate profiles, but not generate rooms. | Add a separate roguelike plugin if multiple games share the exact generation abstraction. |
| `godot-roguelike-example/src/map.gd`, `map_cell.gd`, `terrain.gd` | Tile cell schema, terrain enum, FOV rules, stairs, item-on-ground model | Game | Tile world model is too specific for Shinokute casual core. | Revisit only if Shinokute gets a generic grid-world package with no game content. |
| `godot-roguelike-example/src/item.gd`, `equipment.gd`, `item_factory.gd` | Items, equipment slots, containers, ammo, food, armor, mass | Game | Inventory semantics vary widely and carry content schema. | Core may later add generic list/selection helpers, not item logic. |
| `godot-roguelike-example/scenes/ui/inventory_modal.gd` | Inventory tabs, ground/inventory/equipment modal, drag/drop visuals | UI/function skin plus game | It is presentation coupled to game item semantics. Good pattern only: UI emits semantic requests. | If many games need reusable item-list UI, extract visual-neutral list selection controls only. |
| `godot-roguelike-example/src/status_effect.gd` | Concrete statuses: blind, bleeding, stim, poison, burdened | Game | Status names/effects are content and rules. | Core can get generic `TimedModifierStack`; concrete statuses stay game. |
| Shattered/DCSS/CDDA turn loops | Actor ids, speed tiers, move-point budgets, action costs, priority queues | Future core candidate only | Turn scheduling is valuable, but Last Hope is realtime. Keep the reference parked until a turn-based game needs it. | Add generic `Turn/EnergyScheduler` with game-owned actors/actions after another game proves the shared contract. |
| Cataclysm-BN `data/json/items`, `bionics`, `requirements` | Survival item schemas, bionics, crafting recipes, hunger/thirst/vitamins | Game | Content is large, licensed/mixed, and survival-specific. Use only pattern reference. | Build game-local survival module if a project needs hunger/crafting/world survival. |
| Cataclysm-BN mapgen and overmap JSON | Chunk/world generation data | Game or genre plugin | World-gen content and rule format is not generic casual core. | Revisit for a dedicated survival/roguelike package outside base core. |
| Unity `Roguelike-project` UI/code/assets | Mobile UI implementation and assets | UI reference only | No root license found in quick scan; engine mismatch. Do not copy code/assets. | Use as visual/UX reference only after checking license per asset. |
| `RoguelikeDevResources` and `open-source-games` repo lists | Repo catalog content | Research reference | Lists help choose sources; not runtime logic. | Use to pick more sources, not to import code. |

## Loaded Into Core

| Core primitive | Source lesson | Core owner file |
|---|---|---|
| Generic weighted picker | Survivor/roguelike weighted spawn and loot tables | `Shared/ShinokuteGameCore/addons/shinokute_game_core/runtime/weighted_picker.gd` |
| Generic definition resolver | Cataclysm data inheritance plus Last Hope `character_updates` and level `upgrade_pool` split | `Shared/ShinokuteGameCore/addons/shinokute_game_core/runtime/definition_resolver.gd` |
| Semantic resource registry | Resource manager lesson without editor UI | `Shared/ShinokuteGameCore/addons/shinokute_game_core/runtime/resource_registry.gd` |

## Next Core Candidates

| Candidate | Priority | Boundary |
|---|---|---|
| `ActionResult / ActionEffect` generic container | P1 next | Core stores success/messages/effect payloads only; game defines actions and effects. |
| `TimedModifierStack` generic | P2 | Core stores modifier operations and duration; game maps target keys to stats. |
| `Turn/EnergyScheduler` generic | P2 | Core schedules actors/action costs; game owns actions, AI, combat, map. |
| `RequirementResolver` generic | P3 | Core can resolve abstract AND/OR component requirements; game owns item ids and crafting rules. |
