# Last Hope First Peace

Top-down/isometric Shinokute shooter built from the advanced Godot template.

## First Pass Scope

- Five campaign levels.
- Wave-based arena pressure.
- Boss finale on `level_05`.
- Shinokute core wiring for profile, save, leaderboard, geo, session, progression, theme, settings, audio/haptics, ads, analytics, localization, remote config, routing, overlays, pause, input bindings, spawn pooling, interaction events, and preload cache.

## Ownership

Shinokute core owns reusable runtime and service contracts.

This game owns shooter content: enemy behavior, weapons, projectiles, pickups, boss patterns, arena layout, HUD/function skin, and final art direction.

## Verification

```powershell
$godot='C:\Users\Admin\.gemini\antigravity\bin\Godot\Godot_v4.3-stable_win64_console.exe'
$project='C:\Users\Admin\Desktop\Godot Casual Games\LastHopeFirstPeace'
Get-ChildItem "$project\tests" -Filter 'test_*.gd' | Sort-Object Name | ForEach-Object {
  & $godot --headless --path $project --script $_.FullName
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
```
