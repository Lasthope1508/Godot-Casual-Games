# Last Hope First Peace Reskin Checklist

## Project

- Game name: Last Hope First Peace
- Repo path: `C:\Users\Admin\Desktop\Godot Casual Games\LastHopeFirstPeace`
- Reskin goal: turn `advanced_godot_template_isometric` into a Shinokute core-heavy shooter reskin and extract reusable runtime skills into core.
- Owner-approved scope: core-heavy prototype, five campaign levels, wave loop, boss loop, player HP/contact-damage loop, and Ruined Signal first-pass production skin.
- Target platforms: HTML5 first; Android/iOS/Roblox asset keys must remain canonical derivatives.
- ShinokuteGameCore commit: local modified submodule; RuntimeCore extraction in progress.
- Game commit before edits: untracked new project under root workspace.

## Required Reading

- [x] `AGENTS.md` read.
- [x] `docs/reskin_core_skin_boundary.md` read.
- [x] `docs/reskin_runbook.md` read.
- [x] `docs/asset_generation_guardrails.md` read before generating or editing art.
- [x] `addons/shinokute_game_core/README.md` read.
- [x] Existing game structure documented instead of copying `templates/new_game`.
- [ ] Game-local publish checklist read if web/mobile publish is in scope.

## Scope Classification

- [ ] Game skin only.
- [ ] Function skin only.
- [x] Rules adapter work.
- [x] Shared core work.
- [ ] Publish/release work.

Notes:
- Current slice is architecture/core wiring plus playable-loop contract.
- Production function-skin UI is not complete. Current username/result/leaderboard/settings shells are prototype function-skin, not final art approval.
- Owner selected visual direction A: `Ruined Signal`.
- Source visuals are placeholder/basic shapes only. Production skin must pass
  the polished Block Kit gate before final art or screen assembly.

## Canonical Cross-Platform Standard

- [x] Reusable function behavior owner identified in `ShinokuteGameCore`.
- [x] Game adapter/wrapper files identified.
- [x] Game-owned UI/function skin files identified as missing/pending.
- [x] UI skin/layout SSOT exists in `last_hope_theme_config.tres` for Ruined Signal metrics.
- [x] Asset checklist/manifest maps changed old/default roles to canonical new roles.
- [x] Core wiring map names enabled feature, core owner, game wrapper, test, and evidence state.
- [x] Platform map covers iOS, Android, HTML5, and Roblox.
- [x] iOS, Android, HTML5, and Roblox consume the same canonical asset keys.
- [x] Platform-specific derivatives are recorded as derivatives of canonical asset keys, not new design branches.
- [x] Platform-specific code is not added in shared gameplay layer.
- [x] No reusable function code copied into game scenes or platform branches.

Platform map:

| Platform | Runtime/export layer | Input/view shim | Canonical asset keys used | Derivative assets | Notes |
|---|---|---|---|---|---|
| iOS | future export layer | future touch/gamepad shim | manifest keys | none yet | do not fork art |
| Android | future export layer | future touch/gamepad shim | manifest keys | none yet | do not fork art |
| HTML5 | Godot Web future | keyboard/mouse via InputMap | manifest keys | none yet | first target |
| Roblox | future separate platform shim | Roblox input adapter | same semantic keys | none yet | no platform art fork |

## Existing Asset Inventory

Asset manifest:
- Path: `docs/asset_manifest.md`
- [x] Block Kit rows filled for changed/generated assets.
- [x] In-game Size recorded for every accepted Ruined Signal asset.
- [x] Owner Rect recorded for text-bearing Ruined Signal assets.
- [x] Paid generation approval not required; current pass used local deterministic procedural PNG generation.
- [x] Generated PNG reviewed before import.
- [x] Platform usage recorded for iOS, Android, HTML5, and Roblox.
- [x] No platform-specific asset fork exists without owner approval and manifest notes.

New asset requests approved by owner:
- Visual direction approved: A `Ruined Signal`.
- Production art generation approval: current pass used local procedural PNGs; future paid/API image batches still require owner approval per asset/batch.

Active dependency SSOT:
- Path: `docs/ssot_active_dependency_map.md`
- Definition: "not used" means not reachable from runtime/test/SSOT/export/reference-learning graph, not a subjective folder label.
- Current `addons/top_down` status: `REFERENCE_ONLY`.
- `kanban_tasks` and `resource_manager` moved out of the Godot project to `../_dev_reference/LastHopeFirstPeace/editor_addons/` after dependency scan. They are dev-tool references only.

Roguelike research boundary record:
- Path: `../_research/roguelike_core_sources/core_boundary_analysis.md`
- Purpose: records which researched roguelike/survival systems are not loaded into Shinokute core, their owner layer, and revisit triggers.

## Upgrade Resolver Responsibility Split

| Layer | Last Hope responsibility |
|---|---|
| Core | Core resolver owns generic id merge, missing-ref reporting, duplicate-id validation, and weighted unique selection. |
| Game | Last Hope game owns character update ids, target keys, operations, values, quantity caps, and stat application. |
| UI/function skin | Upgrade overlay/function skin owns labels, descriptions, option buttons, panel art, and text fit. |

Forbidden:
- Do not put `signal_focus`, `runner_boots`, enemy ids, projectile ids, stat target names, or upgrade effect meanings into `ShinokuteDefinitionResolver`.
- Do not make the upgrade overlay choose or apply stats directly.
- Do not put weighted merge/pick implementation back into `LastHopeUpgradeCatalog` once core owns the generic resolver.

## SSOT Resources

- [x] `GameCoreConfig.tres` updated.
- [x] `ShinokuteThemeConfig.tres` updated.
- [x] Progression SSOT updated for five levels.
- [x] `next_level_id` exported through Shinokute progression difficulty profiles for sector handoff.
- [x] Player HP, enemy contact damage, contact radius, and contact cooldown are stored in progression SSOT.
- [x] Enemy spawn safe radius is stored in progression SSOT; enemy spawn resolver keeps enemies away from the player after viewport clamp.
- [x] Projectile spawn offset, enemy spawn radius minimum, and enemy spawn radius scale are stored in progression SSOT.
- [x] Arena size is stored in progression SSOT and is larger than viewport for real travel time.
- [x] Arena edge margin is stored in progression layout SSOT and consumed by movement clamp, camera spawn view, and enemy spawn bounds through canonical geometry helpers.
- [x] Gameplay background scales to the progression SSOT arena rect, not the viewport rect.
- [x] Enemy archetype list is stored in progression SSOT so new enemy types can be added without core/UI changes.
- [x] Projectile archetype list is stored in progression SSOT so new bullet types can be added without core/UI changes.
- [x] Game-owned combat catalog module resolves enemy/projectile archetypes by id, wave unlock, multipliers, targeting mode, and behavior tags.
- [x] Game-owned targeting module resolves projectile direction from SSOT `targeting_mode`; default bolt uses nearest-enemy auto aim, pierce bolt keeps aim direction.
- [x] Game-owned projectile runtime module resolves projectile hit lifecycle, pierce budget, and hit tracking.
- [x] Function-skin owner rects stored in theme metrics.
- [x] Gameplay feedback font size, world offset, lifetime, and drift are stored in theme metrics.
- [x] Gameplay sprite visual sizes are stored in theme metrics without code fallback sizes.
- [x] Text limits stored in theme metrics.
- [x] HUD and gameplay feedback text templates stored in theme metrics.
- [x] Result overlay win/lose text templates stored in theme metrics.
- [x] Campaign-clear result text and next/retry button labels stored in theme metrics.
- [x] Audio event names stored in theme config as empty until approved assets exist.
- [x] Scene routes stored in `GameCoreConfig`.
- [x] Overlay routes stored in `GameCoreConfig`.
- [x] Semantic resource keys stored in `GameCoreConfig.resource_registry`.
- [x] Platform map stored in this checklist.
- [x] Platform derivatives linked to canonical asset keys.

Hardcoded values removed:
- Bad copied template SFX paths removed from theme config.
- Remaining hardcoded title/overlay strings are prototype shell text, not final localized function skin. Runtime gameplay HUD/feedback text now reads from the Ruined Signal theme SSOT.
- Gameplay presentation metrics added to theme SSOT: enemy HP bar offset/size. Gameplay background uses arena world rect from progression SSOT.
- Projectile spawn offset and enemy spawn radius tuning now come from progression SSOT. Feedback label presentation now comes from theme SSOT.
- Enemy/projectile schema knowledge moved out of `LastHopeLevel.gd` into `Scripts/LastHopeCombatCatalog.gd`; target selection moved into `Scripts/LastHopeTargeting.gd`; projectile hit lifecycle moved into `Scripts/LastHopeProjectileRuntime.gd`; level orchestration now consumes normalized archetypes, resolved directions, and projectile hit decisions.

## Core Wiring

- [x] Core feature wiring is logic/service only; feature completion also requires game-owned UI/function skin.
- [x] Existing core function owner checked before writing new behavior.
- [x] `GameCore.configure(...)` used.
- [x] `GameCore.configure_rules_adapter(...)` used.
- [x] Runs start through `GameCore.start_run`.
- [x] Moves go through `GameCore.session.apply_move`.
- [x] Scores go through `GameCore.submit_score` in final result flow.
- [ ] Leaderboards go through `GameCore.fetch_leaderboard` in final leaderboard UI.
- [x] Menus have `scene_router` route config; title starts the campaign through `core.scene_router` route key.
- [x] Popups have `overlay_manager` route config and first-pass overlay skins.
- [x] SFX/haptics use `audio_haptics`.
- [x] Ads use `ads` config; no ad UI yet.
- [x] Analytics use `analytics`.
- [ ] Text uses `localization` in production UI.
- [x] Tuning uses `remote_config`.
- [x] Asset/scene semantic lookup uses `resource_registry`.

Copied manager code removed or avoided:
- No new copied `SaveManager`, `LeaderboardManager`, `AdManager`, `AudioManager`, or `ThemeManager`.

Copied reusable function code removed or avoided:
- Runtime pause/input/pool/interaction/preload logic moved to Shinokute core.

## Core Learning Gate

- [x] New reusable behavior/schema discovered during this reskin is listed.
- [x] Each item is classified as core-owned, game-owned, function-skin-owned, or platform-owned.
- [x] Core-owned behavior/schema lives in `addons/shinokute_game_core`.
- [x] Game repo keeps skin, config, assets, adapters, and gameplay-specific shooter logic.
- [x] `Tests/test_reskin_core_audit_contract.gd` passed in Shinokute core suite.
- [x] No core file intentionally contains game asset paths or Last Hope node paths.

Core learning notes:

| Learned behavior/schema | Owner layer | Core file or game adapter | Test/contract | Notes |
|---|---|---|---|---|
| Pause state and process-mode switching | core-owned | `addons/shinokute_game_core/runtime/pause_controller.gd` | `Tests/test_runtime_core_contract.gd`; `tests/test_last_hope_core_runtime_usage_contract.gd` | learned from isometric template runtime needs |
| InputMap defaults and rebinding specs | core-owned | `addons/shinokute_game_core/runtime/input_binding_manager.gd` | same | game config supplies actions |
| Reusable spawn pooling | core-owned | `addons/shinokute_game_core/runtime/spawn_pool.gd` | same | projectiles use it; enemy AI stays game-owned |
| Weighted choice helper | core-owned generic runtime utility | `addons/shinokute_game_core/runtime/weighted_picker.gd` | `Tests/test_runtime_core_contract.gd`; `tests/test_last_hope_threat_director_contract.gd` | learned from survivor references; core only knows weighted dictionaries, not enemies/upgrades |
| Generic definition resolver | core-owned generic runtime utility | `addons/shinokute_game_core/runtime/definition_resolver.gd`; `Scripts/LastHopeUpgradeCatalog.gd` | `Tests/test_runtime_core_contract.gd`; `tests/test_last_hope_upgrade_contract.gd` | learned from Cataclysm data inheritance and Last Hope upgrade SSOT; core merges canonical definitions with weighted id pools, while game owns upgrade meaning and stat application |
| Interaction event bus | core-owned | `addons/shinokute_game_core/runtime/interaction_bus.gd` | same | hit/defeat/boss events use it |
| Scene preload cache | core-owned | `addons/shinokute_game_core/runtime/scene_preload_cache.gd` | same | boot/title/level cache |
| Semantic resource registry | core-owned | `addons/shinokute_game_core/runtime/resource_registry.gd` | `Tests/test_runtime_core_contract.gd`; `Tests/test_game_core_facade.gd`; `tests/test_last_hope_resource_registry_contract.gd` | learned from `resource_manager`; editor UI stayed out of runtime core |
| Progression profile next-level handoff | core-owned schema, game-owned flow trigger, function-skin-owned button state | `addons/shinokute_game_core/core/progression_level.gd`; `addons/shinokute_game_core/core/progression_catalog.gd`; `Scripts/LastHopeLevel.gd`; `Scripts/LastHopeResultOverlay.gd` | `Tests/test_progression_catalog_contract.gd`; `tests/test_last_hope_result_overlay_contract.gd`; `tests/test_last_hope_progression_ssot_contract.gd`; `tests/test_last_hope_skin_ssot_contract.gd` | core exposes generic `next_level_id`; game result prototype decides when to start next sector; final sector hides next button from payload/theme state |
| Shooter enemy/bullet/boss rules | game-owned | `Scripts/LastHopeLevel.gd`; `Scripts/LastHopeCombatCatalog.gd`; `Scripts/LastHopeTargeting.gd`; `Scripts/LastHopeProjectileRuntime.gd`; `Scripts/LastHopeFireController.gd`; `Scripts/LastHopeRules.gd` | `tests/test_last_hope_playable_loop_contract.gd`; `tests/test_last_hope_combat_catalog_contract.gd`; `tests/test_last_hope_projectile_behavior_contract.gd`; `tests/test_last_hope_auto_fire_contract.gd` | not moved to core; archetype schema, targeting mode, fire mode, projectile hit lifecycle, and selection are game-owned modules |
| Shooter arena/camera/spawn system | game-owned tuning/rules | `Scripts/LastHopeLevel.gd`; progression level resources | `tests/test_last_hope_viewport_spawn_contract.gd`; `tests/test_last_hope_progression_ssot_contract.gd` | horde-survival world arena is much larger than the logical viewport, camera follows/clamps through arena, normal enemies spawn from the current camera view edge and outside player safe radius; arena edge margin, projectile spawn offset, enemy spawn radius tuning, and background world coverage are progression/layout SSOT driven |
| Shooter enemy archetype schema | game-owned tuning/schema for this shooter | `Scripts/LastHopeCombatCatalog.gd`; progression level resources | `tests/test_last_hope_combat_catalog_contract.gd`; `tests/test_last_hope_progression_ssot_contract.gd` | `enemy_archetypes` carries id, role, texture key, visual metric key, first-wave unlock, behavior tags, hp/speed multipliers, score, and weight; core remains unaware of shooter enemy types |
| Shooter threat schedule schema | game-owned tuning/schema for this shooter | `Scripts/LastHopeThreatDirector.gd`; progression level resources | `tests/test_last_hope_threat_director_contract.gd`; `tests/test_last_hope_progression_ssot_contract.gd` | `threat_schedule` carries wave, spawn batch, spawn interval, spawn radius multiplier, and weighted enemy ids; source-reference spawn radius/time ideas are SSOT values, not code constants |
| Shooter projectile archetype schema | game-owned tuning/schema for this shooter | `Scripts/LastHopeCombatCatalog.gd`; `Scripts/LastHopeTargeting.gd`; progression level resources | `tests/test_last_hope_combat_catalog_contract.gd`; `tests/test_last_hope_progression_ssot_contract.gd` | `projectile_archetypes` carries id, texture key, visual metric key, targeting mode, speed/damage/range/cooldown/spawn-offset multipliers, pierce, and behavior tags; core remains unaware of shooter projectile types |
| Shooter character upgrade table/runtime | game-owned canonical tuning table and effect application, function-skin-owned picker overlay | `Scripts/LastHopeCharacterUpgradeTable.gd`; `Resources/Data/Progression/last_hope_character_upgrade_table.tres`; `Scripts/LastHopeUpgradeCatalog.gd`; `Scripts/LastHopeLevel.gd`; `Scripts/LastHopeUpgradeOverlay.gd`; `Scenes/Overlays/UpgradeOverlay.tscn`; progression level resources | `tests/test_last_hope_upgrade_contract.gd`; `tests/test_last_hope_playable_loop_contract.gd`; `tests/test_last_hope_result_overlay_contract.gd` | `character_updates` is the canonical table for labels, max quantity metadata, target key, operation, and value; level `upgrade_pool` only carries weighted ids for that sector; wave clear opens one core-managed upgrade overlay before the next wave; code applies generic SSOT modifiers and does not copy source autoload/save |
| Shooter fire mode schema | game-owned tuning/schema for this shooter | `Scripts/LastHopeFireController.gd`; progression level resources | `tests/test_last_hope_auto_fire_contract.gd`; `tests/test_last_hope_progression_ssot_contract.gd` | `fire_mode` drives manual-hold versus auto-target firing from progression SSOT; UI/input binding stays separate; core remains unaware of shooter fire modes |
| Shooter player HP/contact damage/death rules | game-owned | `Scripts/LastHopeLevel.gd`; `Scripts/LastHopeRules.gd` | `tests/test_last_hope_player_damage_contract.gd`; `tests/test_last_hope_progression_ssot_contract.gd` | rules adapter only receives canonical `player_dead` move through core session |
| Result score submit handoff | core-owned persistence, game-owned trigger | `core/game_core.gd`; `Scripts/LastHopeLevel.gd` | `tests/test_last_hope_result_overlay_contract.gd`; core `test_game_core_facade.gd` | game triggers final score; core owns best/pending/profile gate |
| Result username handoff | core-owned profile validation/pending flush, function-skin-owned combined prompt | `Scripts/LastHopeLevel.gd`; `Scripts/LastHopeResultOverlay.gd`; `Scenes/Overlays/ResultOverlay.tscn` | `tests/test_last_hope_result_overlay_contract.gd` | when result submit needs username, game embeds the username input in result overlay and suppresses separate username overlay so only one panel shows |
| Ruined Signal HUD/title/overlay/gameplay feedback visuals | function-skin-owned | `Scenes/Main`; `Scenes/Gameplay`; `Scenes/Overlays`; theme metrics; `Scripts/LastHopeSkin.gd` | `tests/test_last_hope_skin_ssot_contract.gd`; `tests/test_last_hope_skinned_scene_contract.gd`; `tests/test_last_hope_combat_feedback_contract.gd` | first-pass production skin, not final art approval; actor/projectile visual scale is kept small for horde readability; feedback text size/offset/lifetime/drift and sprite visual sizes are theme SSOT driven |

## Platform Input Matrix

- [x] PC keyboard/mouse behavior recorded.
- [ ] Gamepad behavior recorded.
- [ ] Mobile touch behavior recorded.
- [ ] iOS Web behavior recorded.
- [ ] Android Web/native behavior recorded.
- [x] HTML5 desktop behavior recorded.
- [ ] Roblox behavior recorded when relevant.
- [x] All platform adapters route into one semantic `InputMap` path when possible.

| Platform | Move | Look/camera | Jump/action | Zoom | Adapter/shim | Notes |
|---|---|---|---|---|---|---|
| PC keyboard/mouse | `ui_*` movement | mouse aim | `lhfp_fire` | none | Godot InputMap | current test target |
| Gamepad | TBD | TBD | TBD | none | future InputMap specs | pending |
| Mobile touch | TBD | touch aim/fire | TBD | none | future platform shim | pending |
| iOS Web | TBD | touch shim | TBD | none | future platform shim | pending |
| Android Web/native | TBD | touch shim | TBD | none | future platform shim | pending |
| HTML5 desktop | `ui_*` movement | mouse aim | `lhfp_fire` | none | Godot Web input | first publish target |
| Roblox | semantic move/action | Roblox camera/input | semantic fire | none | future Roblox shim | pending |

## Export Audit

- [ ] Selected export resources include every runtime core helper.
- [ ] Selected export resources do not include removed game-local schema files.
- [ ] Generated package/PCK scanned for stale schema names.
- [ ] Generated package/PCK scanned for debug/source folders.
- [ ] Generated package/PCK scanned for old JS globals and platform bridge names.
- [ ] Export audit result recorded before publish/test-link handoff.

Enabled shared core features:

| Feature | Core wired | Game-owned UI/function skin | SSOT/theme asset keys | Contract test | Screenshot evidence |
|---|---|---|---|---|---|
| Username/profile | yes | prototype standalone shell plus result-embedded prompt when score submit needs username | panel/input/button text keys and owner rects | core tests + result overlay contract + skinned scene contract | runtime request covered; result flow now uses one combined panel; final art missing |
| Leaderboard | config only | first-pass overlay shell | panel/row semantic keys | skinned scene contract | desktop/mobile captured |
| Result/game over | yes | first-pass overlay shell plus level-end requester, prototype next/retry buttons, and embedded username prompt state | panel semantic key plus result text/button templates | game rules + result overlay + progression SSOT + skin SSOT + skinned scene contract | desktop/mobile captured; runtime overlay request, retry, next-sector handoff, final campaign no-next state, and no stacked username/result panels covered |
| Settings | config only | first-pass overlay shell | panel/row semantic keys | skinned scene contract | desktop/mobile captured |
| Menus/routes | yes | first-pass title skin | title/logo/button semantic keys | reskin + skinned scene contract | desktop/mobile captured |
| Resource registry | yes | config only | scene/overlay/UI/gameplay semantic keys | registry contract | n/a |
| Ads/publish prompts | config only | missing | pending | core tests only | missing |

## Rules Adapter

- Rules adapter file: `Scripts/LastHopeRules.gd`
- [x] `start_run` implemented.
- [x] `can_make_move` implemented.
- [x] `apply_move` implemented.
- [x] `is_game_over` implemented.
- [x] `get_result` implemented.
- [ ] Invalid move behavior tested.
- [x] Game over/result behavior tested.
- [x] Player death behavior tested.
- [x] Level clear and player death result overlay behavior tested.
- [x] Result score submit, local best, pending score, and username request behavior tested.

## Text Fit And Game Context

- [x] All labels fit inside their owner regions at desktop viewport for current Ruined Signal title/HUD/overlays.
- [x] All labels fit inside their owner regions at mobile viewport for current Ruined Signal title/HUD/overlays.
- [x] Text does not overlap current Ruined Signal title/HUD/overlay controls in screenshot-tested scenes.
- [x] Text hierarchy matches current prototype control role and game context.
- [x] No compact game control uses hero-size text.
- [x] Native button backgrounds are transparent where asset art owns the title button frame.
- [x] Screen still reads as a game screen for current prototype gameplay shell.
- [x] Screenshots captured for all changed screens in this pass.

Screenshot paths:
- `docs/screenshots/ruined_signal/title_desktop.png`
- `docs/screenshots/ruined_signal/title_mobile.png`
- `docs/screenshots/ruined_signal/gameplay_desktop.png`
- `docs/screenshots/ruined_signal/gameplay_mobile.png`
- `docs/screenshots/ruined_signal/result_username_overlay_desktop.png`
- `docs/screenshots/ruined_signal/result_username_overlay_mobile.png`
- Overlay screenshots recorded in `docs/screenshot_verification_checklist.md`.

## Function Skin Gates

- [x] Existing assets were inventoried before new visual shells were created.
- [x] Placeholder/basic source art identified as non-final.
- [x] Owner-approved visual direction recorded: A `Ruined Signal`.
- [x] Polished Block Kit created before final screen assembly.
- [x] Enabled title/gameplay/overlay shared feature shells have game-owned UI in this pass.
- [x] Shared feature UI uses game SSOT/theme assets.
- [x] Every reused asset has matching role, ratio, crop, padding, and owner rect.
- [x] Every new generated asset follows owner-approved Ruined Signal direction; no paid/API batch was used.
- [x] Function-skin visuals live in the game repo, not Shinokute core.
- [x] Contract test proves chosen controls use SSOT asset keys/owner rects.
- [x] Contract test and screenshot validation exist for title/gameplay/overlay UI in this pass.

## Tests

Reskin audit command:
- Command: `powershell -File Shared/ShinokuteGameCore/tools/reskin_audit.ps1 -GameRoot LastHopeFirstPeace`
- Result: `AUDIT_ERRORS=0`; `AUDIT_WARNINGS=210`.
- HardcodedValueAudit: `200` warnings remain in copied template source (`addons/top_down`) plus SSOT config, scene, test, and capture-tool files. These are blockers before production-ready claim or `-FailOnWarnings`.
- CopiedManagerAudit: `3` warnings remain in copied template UI/test source. These are blockers before production-ready claim or `-FailOnWarnings`.
- TextFitEvidence: Ruined Signal desktop/mobile screenshots recorded above.
- ScreenshotEvidence: `docs/screenshots/ruined_signal/`.

Shinokute core tests:
- Command: run all `Shared/ShinokuteGameCore/Tests/test_*.gd`.
- Result: PASS.
- Pass count: 18.

Game-local tests:
- Command: run all `LastHopeFirstPeace/tests/test_*.gd`.
- Result: PASS.
- Pass count: 13.

Godot import:
- Command: `& $godot --headless --import --path $project`
- Result: import metadata generated for Ruined Signal PNG runtime assets.

Smoke run:
- Command: `& $godot --headless --path $project --quit-after 3`.
- Result: `SMOKE_EXIT=0`.
- Screens checked: title, gameplay, pause, settings, result, leaderboard overlays at desktop and mobile; gameplay viewport spawn regression covered.

Screenshot verification checklist:
- Path: `docs/screenshot_verification_checklist.md`
- Desktop viewport evidence: `docs/screenshots/ruined_signal/*_desktop.png`.
- Mobile viewport evidence: `docs/screenshots/ruined_signal/*_mobile.png`.

## Publish Evidence

Fill only if publishing or making an owner test link.

- Publish runbook read: no.
- Firebase project: not in scope.
- Hosting target: not in scope.
- Export preset: not in scope.
- Output directory: not in scope.
- Artifact sizes: not in scope.
- URL: not in scope.
- Browser smoke result: not in scope.
- Screenshot paths: not in scope for publish; reskin screenshots exist under `docs/screenshots/ruined_signal/`.

## Completion

- Commit hash: not committed.
- Known warnings: copied template/editor addon sources still trigger audit warnings; export audit, gamepad/mobile input matrix, username/profile UI, and publish checklist are pending.
- Known gaps: username/profile UI is not built; `addons/top_down` remains reference-only and still needs per-asset SSOT decisions before production/export.
- Owner follow-up needed: approve whether Ruined Signal first-pass art is final enough or should move to paid/API art pass.
