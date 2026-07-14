# Last Hope First Peace SSOT Active Dependency Map

This file defines what "used" and "not used" mean for this reskin.

## Definition

`USED` means a file/folder is on the active dependency graph for the current game:

1. Loaded by `project.godot` main scene, autoload, input, plugin, or export selection.
2. Loaded by `GameCoreConfig` routes, overlays, preloads, theme config, progression catalog, or data resources.
3. Loaded by active scenes/scripts under `Scenes/`, `Scripts/`, `Resources/Data/`, or tests.
4. Required by a contract test or smoke path.
5. Required as a canonical SSOT source for a game-owned role in `docs/asset_manifest.md`.

`NOT USED` does not mean "delete by feeling".

`NOT USED` means all of these are true:

1. Not reachable from the active dependency graph above.
2. Not referenced by a current SSOT role.
3. Not needed as source-reference material for an upcoming core-learning task.
4. Not selected for export/publish.
5. Not required by current contract tests.

Until all five are proven, the correct label is not `NOT_USED`; it is one of:

- `ACTIVE_RUNTIME`
- `ACTIVE_TEST`
- `ACTIVE_SSOT`
- `REFERENCE_ONLY`
- `PENDING_FUNCTION_SKIN`
- `PENDING_EXPORT_AUDIT`
- `REMOVE_CANDIDATE`

## Current Active Roots

| Root | Status | Evidence |
|---|---|---|
| `project.godot` | `ACTIVE_RUNTIME` | `run/main_scene="res://Scenes/Main/LastHopeTitle.tscn"`; editor plugins disabled. |
| `Scenes/Main/LastHopeTitle.tscn` | `ACTIVE_RUNTIME` | Main scene wrapper. |
| `Scripts/LastHopeTitle.gd` | `ACTIVE_RUNTIME` | Title start route to level shell. |
| `Scenes/Gameplay/LastHopeLevel01.tscn` | `ACTIVE_RUNTIME` | Gameplay wrapper scene and HUD owner. |
| `Scripts/LastHopeLevel.gd` | `ACTIVE_RUNTIME` | Reads progression SSOT and wires core runtime helpers. |
| `Scripts/LastHopeCoreBootstrap.gd` | `ACTIVE_RUNTIME` | Creates and configures `GameCore`. |
| `Scripts/LastHopeRules.gd` | `ACTIVE_RUNTIME` | Game-owned `GameRulesAdapter` wrapper. |
| `Resources/Data/last_hope_game_core_config.tres` | `ACTIVE_SSOT` | Game id, routes, overlays, remote defaults, input, preloads, progression owner, semantic resource registry. |
| `Resources/Data/last_hope_theme_config.tres` | `ACTIVE_SSOT` | Theme colors, placeholder assets, UI metrics. |
| `Resources/Data/Progression/*.tres` | `ACTIVE_SSOT` | Runtime wave/boss/enemy/layout values. |
| `addons/shinokute_game_core/` | `ACTIVE_RUNTIME` | Canonical core addon copy. |
| `tests/test_*.gd` | `ACTIVE_TEST` | Contract tests for current behavior. |
| `docs/reskin_checklist.md` | `ACTIVE_SSOT` | Reskin evidence, Core Learning Gate, platform map. |
| `docs/asset_manifest.md` | `ACTIVE_SSOT` | Asset role manifest and placeholder state. |
| `docs/screenshot_verification_checklist.md` | `ACTIVE_SSOT` | Required visual proof map. |

## Current Reference Roots

| Root | Status | Why not production-active |
|---|---|---|
| `addons/top_down/` | `REFERENCE_ONLY` | Copied source-template material. Not loaded by main scene/autoload/plugin. Parts may become game-owned source material only after SSOT role mapping. |

## Archived Dev Reference Roots

| Root | Status | Why archived outside the Godot project |
|---|---|---|
| `../_dev_reference/LastHopeFirstPeace/editor_addons/kanban_tasks/` | `REFERENCE_ONLY` | Editor Kanban/Todo board plugin. Useful only as a dev-tool reference; not gameplay, not runtime core, not function skin. Moved out of `res://addons` after dependency scan found no active references outside docs/internal plugin paths. |
| `../_dev_reference/LastHopeFirstPeace/editor_addons/resource_manager/` | `REFERENCE_ONLY` | Editor `.tres` scan/search/create dock plugin. Its editor UI is not core. The reusable lesson is a future core resource registry/manifest schema, not this plugin implementation. Moved out of `res://addons` after dependency scan found no active references outside docs/internal plugin paths. |

## Current Warning Policy

- Audit warnings inside `addons/top_down/` are expected while it is `REFERENCE_ONLY`.
- Before production/export, every referenced `addons/top_down` asset or behavior must move into an explicit SSOT role or game-owned script/scene.
- `kanban_tasks` and `resource_manager` are no longer inside the Godot project. Keep them outside runtime/export unless a future dev-tool task explicitly restores them.
- No folder may be deleted until a dependency scan proves no active reference exists.

## Next SSOT Tasks

1. Move runtime wave/boss values from script fallback into `ProgressionCatalog` consumption. Status: done.
2. Replace title direct scene path with `core.scene_router` route key. Status: done.
3. Create production UI/function-skin SSOT for title, pause, settings, result, leaderboard, username. Status: pending; semantic registry exists, production visuals still missing.
4. Decide whether any `addons/top_down` assets become canonical Last Hope asset keys.
5. Remove or exclude editor addons after dependency scan. Status: done; archived outside project for later research.
