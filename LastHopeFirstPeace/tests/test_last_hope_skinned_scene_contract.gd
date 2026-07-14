extends SceneTree

var _passed := true

func _init() -> void:
	var title_scene := FileAccess.get_file_as_string("res://Scenes/Main/LastHopeTitle.tscn")
	var title_script := FileAccess.get_file_as_string("res://Scripts/LastHopeTitle.gd")
	var level_scene := FileAccess.get_file_as_string("res://Scenes/Gameplay/LastHopeLevel01.tscn")
	var level_script := FileAccess.get_file_as_string("res://Scripts/LastHopeLevel.gd")
	_assert_true(title_scene.contains("TitleBackground"), "title has background owner node")
	_assert_true(title_scene.contains("ButtonFrame"), "title has button frame owner node")
	_assert_true(title_scene.contains("LogoMark"), "title has logo owner node")
	_assert_true(title_script.contains("LastHopeSkin"), "title uses game-owned skin helper")
	_assert_true(title_script.contains('"title_background"'), "title uses semantic title background key")
	_assert_true(title_script.contains('"button_shell"'), "title uses semantic button shell key")
	_assert_true(title_script.contains('"logo_mark"'), "title uses semantic logo key")
	_assert_true(level_scene.contains("GameplayBackground"), "level has background owner node")
	_assert_true(level_scene.contains("HudFrame"), "level has HUD frame owner node")
	_assert_true(not level_scene.contains("Polygon2D"), "level scene no longer stores placeholder polygons")
	_assert_true(level_script.contains("LastHopeSkin"), "level uses game-owned skin helper")
	_assert_true(level_script.contains('"player_ship"'), "level uses semantic player asset key")
	_assert_true(level_script.contains('"enemy_drone"'), "level uses semantic enemy asset key")
	_assert_true(level_script.contains('"boss_drone"'), "level uses semantic boss asset key")
	_assert_true(level_script.contains('"bullet_projectile"'), "level uses semantic bullet asset key")
	for overlay_path in [
		"res://Scenes/Overlays/PauseOverlay.tscn",
		"res://Scenes/Overlays/SettingsOverlay.tscn",
		"res://Scenes/Overlays/ResultOverlay.tscn",
		"res://Scenes/Overlays/LeaderboardOverlay.tscn",
		"res://Scenes/Overlays/UsernameOverlay.tscn"
	]:
		var overlay_scene := FileAccess.get_file_as_string(overlay_path)
		_assert_true(
			overlay_scene.contains("LastHopeOverlaySkin.gd")
				or overlay_scene.contains("LastHopeResultOverlay.gd")
				or overlay_scene.contains("LastHopeUsernamePrompt.gd"),
			"%s uses game-owned overlay skin script" % overlay_path
		)
		_assert_true(overlay_scene.contains("PanelShell"), "%s has panel shell owner" % overlay_path)
	_report("test_last_hope_skinned_scene_contract")

func _assert_true(value: bool, label: String) -> void:
	if not value:
		_passed = false
		push_error(label)

func _report(name: String) -> void:
	if _passed:
		print("%s: PASS" % name)
		quit(0)
	else:
		print("%s: FAIL" % name)
		quit(1)
