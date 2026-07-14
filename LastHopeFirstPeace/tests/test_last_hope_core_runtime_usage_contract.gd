extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var level_scene: PackedScene = load(LEVEL_PATH)
	_assert_true(level_scene != null, "level scene loads")
	if level_scene == null:
		_report("test_last_hope_core_runtime_usage_contract")
		return

	var level: Node = level_scene.instantiate()
	level.set("level_id", "level_05")
	root.add_child(level)
	await process_frame

	var core: Node = level.bootstrap.core
	_assert_true(core != null, "core bootstrapped")
	_assert_true(InputMap.has_action("lhfp_fire"), "core input binding applied")
	_assert_true(core.scene_preload_cache.has_resource("res://Scenes/Main/LastHopeTitle.tscn"), "title scene preloaded")
	_assert_true(core.scene_preload_cache.has_resource("res://Scenes/Gameplay/LastHopeLevel01.tscn"), "level scene preloaded")

	_assert_true(level.has_method("apply_core_runtime_tuning"), "level exposes remote tuning hook")
	_assert_true(level.has_method("toggle_core_pause"), "level exposes pause hook")
	_assert_true(level.has_method("get_core_analytics_event_names"), "level exposes analytics helper")
	if not _passed:
		level.free()
		_report("test_last_hope_core_runtime_usage_contract")
		return

	core.remote_config.apply_overrides({
		"enemy_speed_multiplier": 1.5,
		"boss_hp_multiplier": 2.0
	})
	level.apply_core_runtime_tuning()
	var boss_wave: Array = level.spawn_wave(5)
	var boss: Node = boss_wave[0]
	_assert_eq(int(boss.get_meta("hp")), 1000, "remote boss hp multiplier applied")
	_assert_eq(int(boss.get_meta("speed")), 54, "remote enemy speed multiplier applied to ssot boss speed")

	level.toggle_core_pause(true)
	_assert_true(core.pause_controller.is_paused(), "pause controller set paused")
	_assert_eq(level.get_node("Enemies").process_mode, Node.PROCESS_MODE_DISABLED, "enemy container paused by core")
	_assert_eq(level.get_node("Bullets").process_mode, Node.PROCESS_MODE_DISABLED, "bullet container paused by core")
	level.toggle_core_pause(false)
	_assert_true(not core.pause_controller.is_paused(), "pause controller resumed")

	level.apply_bullet_hit(boss, 1000)
	var event_names: Array = level.get_core_analytics_event_names()
	_assert_true(event_names.has("level_ready"), "analytics tracks level ready")
	_assert_true(event_names.has("wave_spawned"), "analytics tracks wave spawned")
	_assert_true(event_names.has("enemy_hit"), "analytics tracks enemy hit")
	_assert_true(event_names.has("boss_defeated"), "analytics tracks boss defeated")

	level.free()
	await process_frame
	_report("test_last_hope_core_runtime_usage_contract")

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
