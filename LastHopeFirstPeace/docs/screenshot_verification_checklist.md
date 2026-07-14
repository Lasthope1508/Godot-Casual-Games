# Last Hope First Peace Screenshot Verification Checklist

Screenshot evidence for the Ruined Signal first-pass skin lives in `docs/screenshots/ruined_signal/`.

## Required Screens

| Screen | Desktop viewport evidence | Mobile viewport evidence | Text fit | Game context | Status |
|---|---|---|---|---|---|
| Title | `docs/screenshots/ruined_signal/title_desktop.png` | `docs/screenshots/ruined_signal/title_mobile.png` | title/start text fits owner nodes | Ruined Signal title skin visible | CAPTURED |
| Level HUD | `docs/screenshots/ruined_signal/gameplay_desktop.png` | `docs/screenshots/ruined_signal/gameplay_mobile.png` | HUD status fits `hud_score_frame` | player/enemies/background visible | CAPTURED |
| Pause overlay | `docs/screenshots/ruined_signal/pause_overlay_desktop.png` | `docs/screenshots/ruined_signal/pause_overlay_mobile.png` | panel text fits responsive panel | pause function skin visible | CAPTURED |
| Settings overlay | `docs/screenshots/ruined_signal/settings_overlay_desktop.png` | `docs/screenshots/ruined_signal/settings_overlay_mobile.png` | panel text fits responsive panel | settings function skin visible | CAPTURED |
| Result overlay | `docs/screenshots/ruined_signal/result_overlay_desktop.png` | `docs/screenshots/ruined_signal/result_overlay_mobile.png` | panel text fits responsive panel | result function skin visible | CAPTURED |
| Result + username prompt | `docs/screenshots/ruined_signal/result_username_overlay_desktop.png` | `docs/screenshots/ruined_signal/result_username_overlay_mobile.png` | title, subtitle, input, OK, retry, and next controls fit one panel | result and username prompt are merged into one function-skin panel | CAPTURED |
| Leaderboard overlay | `docs/screenshots/ruined_signal/leaderboard_overlay_desktop.png` | `docs/screenshots/ruined_signal/leaderboard_overlay_mobile.png` | panel text fits responsive panel | leaderboard function skin visible | CAPTURED |
| Standalone username/profile popup | pending | pending | owner rect exists, standalone path reserved | result score flow uses merged result prompt; standalone first-run profile screen remains prototype/pending | TODO |

## Capture Command

```powershell
$godot='C:\Users\Admin\.gemini\antigravity\bin\Godot\Godot_v4.3-stable_win64_console.exe'
$project='C:\Users\Admin\Desktop\Godot Casual Games\LastHopeFirstPeace'
& $godot --path $project --script "$project\tools\capture_ruined_signal_screenshots.gd"
```

## Current Evidence

- Desktop captures are `1280x720`.
- Mobile captures are `390x844`.
- Contract tests verify SSOT asset keys, scene skin owners, route keys, and no placeholder polygons in the level scene.
- Result score flow username prompt is captured as a merged result panel.
- Standalone username/profile popup remains outside this first-pass screen assembly.
