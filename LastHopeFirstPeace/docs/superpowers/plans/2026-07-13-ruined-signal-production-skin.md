# Ruined Signal Production Skin Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Build the first production skin pass for Last Hope First Peace using the owner-approved Ruined Signal direction.

**Architecture:** Core remains behavior-only. The game owns `LastHopeSkin.gd`, assets, scenes, theme/resource registry entries, and screenshots. Title, gameplay, and overlays request assets by semantic key through the skin helper.

**Tech Stack:** Godot 4.3 GDScript, PNG runtime assets generated from game-owned Block Kit tooling, Shinokute `ThemeManager`, Shinokute `ResourceRegistry`, contract tests run headless.

---

### Task 1: Skin SSOT Contract

**Files:**
- Create: `LastHopeFirstPeace/tests/test_last_hope_skin_ssot_contract.gd`
- Modify: `LastHopeFirstPeace/Resources/Data/last_hope_theme_config.tres`
- Modify: `LastHopeFirstPeace/Resources/Data/last_hope_game_core_config.tres`

- [x] Write failing test requiring Ruined Signal asset keys, owner rect metrics, and resource registry entries.
- [x] Run test and confirm it fails because keys/assets are missing.
- [x] Add theme/resource-registry SSOT entries.
- [x] Run test and confirm it passes.

### Task 2: Block Kit Assets

**Files:**
- Create PNGs under `LastHopeFirstPeace/Assets/RuinedSignal/UI/`
- Create PNGs under `LastHopeFirstPeace/Assets/RuinedSignal/Actors/`
- Create PNGs under `LastHopeFirstPeace/Assets/RuinedSignal/VFX/`
- Modify: `LastHopeFirstPeace/docs/asset_manifest.md`

- [x] Create polished PNG Block Kit assets for background, shells, actor sprites, projectile, and logo.
- [x] Record every accepted asset in the manifest with source, owner rect, padding, in-game size, and platform usage.

### Task 3: Game-Owned Skin Helper

**Files:**
- Create: `LastHopeFirstPeace/Scripts/LastHopeSkin.gd`
- Modify tests from Task 1

- [x] Write failing test proving scripts use `LastHopeSkin` and semantic keys, not raw art paths.
- [x] Implement `LastHopeSkin` helper methods for asset texture, color, metric, and transparent button style.
- [x] Run test and confirm it passes.

### Task 4: Title And Gameplay Skin

**Files:**
- Modify: `LastHopeFirstPeace/Scripts/LastHopeTitle.gd`
- Modify: `LastHopeFirstPeace/Scripts/LastHopeLevel.gd`
- Modify: `LastHopeFirstPeace/Scenes/Main/LastHopeTitle.tscn`
- Modify: `LastHopeFirstPeace/Scenes/Gameplay/LastHopeLevel01.tscn`

- [x] Write failing test proving title/gameplay include skinned visual nodes and no placeholder polygons remain.
- [x] Apply title background/logo/button shell through semantic keys.
- [x] Apply gameplay background/HUD/player/enemy/boss/bullet assets through semantic keys.
- [x] Run title/gameplay tests and confirm pass.

### Task 5: Function-Skin Overlays

**Files:**
- Create: `LastHopeFirstPeace/Scripts/LastHopeOverlaySkin.gd`
- Modify: overlay scenes under `LastHopeFirstPeace/Scenes/Overlays/`
- Modify: tests

- [x] Write failing test proving pause/settings/result/leaderboard overlays use panel/row skin keys.
- [x] Implement reusable overlay skin script for game-owned presentation.
- [x] Update overlay scenes with panel shells and readable labels.
- [x] Run tests and confirm pass.

### Task 6: Visual Evidence

**Files:**
- Create screenshots under `LastHopeFirstPeace/docs/screenshots/`
- Modify: `LastHopeFirstPeace/docs/screenshot_verification_checklist.md`
- Modify: `LastHopeFirstPeace/docs/reskin_checklist.md`

- [x] Run Godot import.
- [x] Run all core and game tests.
- [x] Capture title and gameplay screenshots at desktop and mobile viewport.
- [x] Update screenshot checklist and reskin checklist with evidence paths.
