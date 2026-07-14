extends SceneTree

const THEME_PATH := "res://Resources/Data/last_hope_theme_config.tres"
const CONFIG_PATH := "res://Resources/Data/last_hope_game_core_config.tres"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var theme = load(THEME_PATH)
	_assert_true(theme != null, "theme config loads")
	var config = load(CONFIG_PATH)
	_assert_true(config != null, "core config loads")
	if theme == null or config == null:
		_report("test_last_hope_skin_ssot_contract")
		return

	var required_asset_keys := [
		"title_background",
		"gameplay_background",
		"logo_mark",
		"button_shell",
		"panel_shell",
		"input_shell",
		"leaderboard_row",
		"settings_row",
		"hud_score_frame",
		"player_ship",
		"enemy_drone",
		"boss_drone",
		"bullet_projectile"
	]
	for key in required_asset_keys:
		var asset_path: String = String(theme.get_asset_path(key))
		_assert_true(not asset_path.is_empty(), "theme asset key exists: %s" % key)
		_assert_true(asset_path.begins_with("res://Assets/RuinedSignal/"), "theme asset is game-owned: %s" % key)
		_assert_true(FileAccess.file_exists(asset_path), "theme asset file exists: %s -> %s" % [key, asset_path])

	var required_metric_keys := [
		"title_safe_rect",
		"player_ship_visual_size",
		"enemy_drone_visual_size",
		"boss_drone_visual_size",
		"bullet_projectile_visual_size",
		"enemy_hp_bar_offset",
		"enemy_hp_bar_size",
		"feedback_font_size",
		"feedback_offset",
		"feedback_ttl_frames",
		"feedback_drift_per_frame",
		"title_button_owner_rect",
		"hud_score_owner_rect",
		"popup_panel_owner_rect",
		"input_shell_owner_rect",
		"leaderboard_row_owner_rect",
		"settings_row_owner_rect",
		"max_button_label_chars",
		"hud_status_format",
		"enemy_damage_feedback_format",
		"score_feedback_format",
		"player_damage_feedback_format",
		"player_dead_feedback",
		"wave_start_feedback_format",
		"level_clear_feedback",
		"campaign_clear_title",
		"campaign_clear_subtitle",
		"result_clear_title",
		"result_clear_subtitle",
		"result_defeated_title",
		"result_defeated_subtitle",
		"result_next_button",
		"result_retry_button",
		"username_panel_owner_rect",
		"username_title",
		"username_placeholder",
		"username_confirm_button",
		"username_skip_button"
	]
	for metric_key in required_metric_keys:
		_assert_true(theme.get_metric(metric_key, null) != null, "theme metric exists: %s" % metric_key)
	_assert_vec2_eq(theme.get_metric("player_ship_visual_size", Vector2.ZERO), Vector2(36.0, 36.0), "player visual size is prototype-scale")
	_assert_vec2_eq(theme.get_metric("enemy_drone_visual_size", Vector2.ZERO), Vector2(28.0, 28.0), "enemy visual size is prototype-scale")
	_assert_vec2_eq(theme.get_metric("boss_drone_visual_size", Vector2.ZERO), Vector2(56.0, 56.0), "boss visual size is prototype-scale")
	_assert_vec2_eq(theme.get_metric("bullet_projectile_visual_size", Vector2.ZERO), Vector2(24.0, 10.0), "bullet visual size is prototype-scale")

	var registry: Dictionary = config.get("resource_registry")
	for key in required_asset_keys:
		_assert_true(registry.has("skin.%s" % key), "resource registry has skin key: %s" % key)

	var skin_script_text := FileAccess.get_file_as_string("res://Scripts/LastHopeSkin.gd")
	_assert_true(skin_script_text.contains("class_name LastHopeSkin"), "game-owned skin helper exists")
	_assert_true(skin_script_text.contains("get_asset_path"), "skin helper reads theme asset paths")
	_assert_true(not skin_script_text.contains("res://Assets/RuinedSignal/"), "skin helper does not hardcode asset paths")

	var level_script_text := FileAccess.get_file_as_string("res://Scripts/LastHopeLevel.gd")
	_assert_true(not level_script_text.contains("Sector %02d"), "level hud text comes from skin ssot")
	_assert_true(not level_script_text.contains("SIGNAL LOST"), "level death text comes from skin ssot")
	_assert_true(not level_script_text.contains("SECTOR CLEAR"), "level clear text comes from skin ssot")
	_assert_true(level_script_text.contains("apply_world_sprite"), "gameplay background scales from world arena rect")
	_assert_true(not level_script_text.contains("apply_fullscreen_sprite(get_node_or_null(\"Backdrop/GameplayBackground\")"), "gameplay background does not scale from viewport")
	_assert_true(not level_script_text.contains("grow(-32.0)"), "arena geometry does not hardcode edge margin")
	_assert_true(not level_script_text.contains("Vector2(-18.0, -32.0)"), "enemy hp bar offset comes from skin ssot")
	_assert_true(not level_script_text.contains("36.0 *"), "enemy hp bar width comes from skin ssot")
	_assert_true(not level_script_text.contains("Vector2(34.0, 14.0)"), "bullet visual size has no code fallback")
	_assert_true(not level_script_text.contains("Vector2(58.0, 58.0)"), "player visual size has no code fallback")
	_assert_true(not level_script_text.contains("Vector2(82.0, 82.0)"), "boss visual size has no code fallback")
	_assert_true(not level_script_text.contains("Vector2(46.0, 46.0)"), "enemy visual size has no code fallback")
	_assert_true(not level_script_text.contains("font_size\", 18"), "feedback font size comes from skin ssot")
	_assert_true(not level_script_text.contains("Vector2(-14.0, -46.0)"), "feedback offset comes from skin ssot")
	_assert_true(not level_script_text.contains("ttl_frames\", 45"), "feedback ttl comes from skin ssot")
	_assert_true(not level_script_text.contains("position.y -= 0.35"), "feedback drift comes from skin ssot")
	_assert_true(level_script_text.contains("overlay_manager.request_overlay(result_overlay_key"), "level requests result through core overlay manager")
	_assert_true(level_script_text.contains("overlay_manager.request_overlay(username_overlay_key"), "level requests username through core overlay manager")

	_report("test_last_hope_skin_ssot_contract")

func _assert_true(value: bool, label: String) -> void:
	if not value:
		_passed = false
		push_error(label)

func _assert_vec2_eq(actual: Vector2, expected: Vector2, label: String) -> void:
	if actual.distance_to(expected) > 0.001:
		_passed = false
		push_error("%s: expected %s got %s" % [label, str(expected), str(actual)])

func _report(name: String) -> void:
	if _passed:
		print("%s: PASS" % name)
		quit(0)
	else:
		print("%s: FAIL" % name)
		quit(1)
