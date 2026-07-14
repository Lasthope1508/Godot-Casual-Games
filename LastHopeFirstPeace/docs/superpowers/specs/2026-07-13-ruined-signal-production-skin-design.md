# Ruined Signal Production Skin Design

## Goal

Replace the current contract-placeholder visuals with a production-ready first-pass skin for Last Hope First Peace, using owner-approved visual direction A: `Ruined Signal`.

## Ownership Boundary

- Core owns behavior only: routing, overlay signaling, theme getters, resource registry, input, pause, analytics, and session state.
- Game owns all art, UI composition, title/gameplay/overlay presentation, semantic asset keys, owner rects, and screenshot evidence.
- Game skin manager/wrappers may read `core.theme_manager` and `core.resource_registry`, but must not put asset paths inside gameplay logic.

## Visual Direction

`Ruined Signal` means dark ruined-tech survival: black-green backgrounds, amber emergency UI, clean readable player/enemy silhouettes, and tactical panels that still look like game art rather than app forms. Source shapes are not final art. The polished Block Kit is mandatory before final screen assembly.

## Block Kit

Game-owned assets live under `Assets/RuinedSignal/`:

- `UI/title_background.svg`
- `UI/gameplay_background.svg`
- `UI/button_shell.svg`
- `UI/panel_shell.svg`
- `UI/input_shell.svg`
- `UI/leaderboard_row.svg`
- `UI/settings_row.svg`
- `UI/hud_score_frame.svg`
- `UI/logo_mark.svg`
- `Actors/player_ship.svg`
- `Actors/enemy_drone.svg`
- `Actors/boss_drone.svg`
- `VFX/bullet.svg`

Each key is recorded in `docs/asset_manifest.md`, `last_hope_theme_config.tres`, and `last_hope_game_core_config.tres` resource registry where runtime lookup is needed.

## Screens

- Title: background art, logo mark, button shell, transparent native button overlay, text inside owner regions.
- Gameplay: background art, HUD frame, sprite-based player/enemy/boss/bullet assets.
- Pause/settings/result/leaderboard overlays: game-owned panel shell and row shells through theme keys. They can be simple first-pass functional screens, but not default floating labels.

## Testing

Contract tests must prove:

- The skin file exists.
- Theme config has required Ruined Signal asset keys and metrics.
- GameCore resource registry validates required scene/UI/actor/VFX entries.
- Title and level scripts use semantic theme keys instead of hardcoded asset paths.
- Overlays include game-owned skin script/asset keys.

Screenshots must be captured for title, gameplay, and asset test/overlay proof after implementation.
