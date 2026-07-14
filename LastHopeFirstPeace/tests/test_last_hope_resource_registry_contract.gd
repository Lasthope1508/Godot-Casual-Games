extends SceneTree

const CONFIG_PATH := "res://Resources/Data/last_hope_game_core_config.tres"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var config: Resource = load(CONFIG_PATH)
	_assert_true(config != null, "core config loads")
	if config == null:
		_report("test_last_hope_resource_registry_contract")
		return
	var registry_entries = config.get("resource_registry")
	_assert_true(typeof(registry_entries) == TYPE_DICTIONARY, "resource registry stored in GameCoreConfig")
	if typeof(registry_entries) != TYPE_DICTIONARY:
		_report("test_last_hope_resource_registry_contract")
		return
	for key in [
		"ui.logo",
		"ui.button",
		"ui.hud_score_owner",
		"actor.player.placeholder",
		"actor.enemy.placeholder",
		"actor.boss.placeholder",
		"projectile.bullet.placeholder",
		"scene.title",
		"scene.gameplay.level_01",
		"overlay.pause",
		"overlay.settings",
		"overlay.result",
		"overlay.leaderboard",
		"overlay.username"
	]:
		_assert_true(registry_entries.has(key), "registry includes %s" % key)
	var bootstrap_script: Script = load("res://Scripts/LastHopeCoreBootstrap.gd")
	var bootstrap: Node = bootstrap_script.new()
	root.add_child(bootstrap)
	_assert_eq(bootstrap.configure(CONFIG_PATH, "user://last_hope_registry_test.cfg"), OK, "bootstrap configures")
	var core: Node = bootstrap.get("core")
	_assert_true(core != null, "core exists")
	if core != null:
		_assert_true(core.get("resource_registry") != null, "core wires resource registry")
		var validation_errors: Array = core.resource_registry.validate()
		_assert_eq(validation_errors.size(), 0, "Last Hope registry validates: %s" % str(validation_errors))
		_assert_eq(core.resource_registry.get_resource_path("scene.gameplay.level_01"), "res://Scenes/Gameplay/LastHopeLevel01.tscn", "gameplay route path is registry-owned")
		_assert_true(core.resource_registry.get_resource("scene.gameplay.level_01") != null, "gameplay scene resource loads from registry")
	bootstrap.free()
	await process_frame
	_report("test_last_hope_resource_registry_contract")

func _assert_eq(actual, expected, label: String) -> void:
	if actual != expected:
		_passed = false
		push_error("%s: expected %s got %s" % [label, str(expected), str(actual)])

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
