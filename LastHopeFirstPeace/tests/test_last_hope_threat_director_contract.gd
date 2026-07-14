extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"
const THREAT_DIRECTOR_SCRIPT := "res://Scripts/LastHopeThreatDirector.gd"
const WEIGHTED_PICKER_SCRIPT := "res://addons/shinokute_game_core/runtime/weighted_picker.gd"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load(LEVEL_PATH) as PackedScene
	_assert_true(packed != null, "level scene loads")
	if packed == null:
		_report("test_last_hope_threat_director_contract")
		return

	var level := packed.instantiate()
	level.set("level_id", "level_01")
	root.add_child(level)
	await process_frame
	await process_frame

	var director = level.get("threat_director")
	_assert_true(director != null, "level owns game threat director")
	var ssot: Dictionary = level.get_runtime_ssot()
	_assert_true(Array(ssot.get("threat_schedule", [])).size() >= 2, "progression exposes threat schedule")
	_assert_true(Array(ssot.get("upgrade_pool", [])).size() >= 2, "progression exposes upgrade pool schema")
	if director != null:
		_assert_eq(int(director.spawn_batch_for_wave(1, -1)), 3, "threat director reads wave one batch from ssot")
		_assert_eq(int(director.spawn_interval_ms_for_wave(1, -1)), 1800, "threat director reads wave one interval from ssot")
		_assert_float_eq(float(director.spawn_radius_multiplier_for_wave(1, -1.0)), 1.05, 0.001, "threat director reads spawn radius multiplier from ssot")
		var wave_one_enemy: Dictionary = director.enemy_archetype_for_wave(1, Array(ssot.get("enemy_archetypes", [])), {}, 0.99)
		_assert_eq(String(wave_one_enemy.get("id", "")), "drone", "wave one threat table picks drone")
	var initial_wave: Array = level.spawn_wave(1)
	_assert_eq(initial_wave.size(), 3, "wave one starts with scheduled threat batch")
	_assert_eq(int(level.get("_wave_spawn_budget")), 6, "wave one keeps total spawn budget")
	_assert_eq(int(level.get("_wave_spawned_count")), 3, "wave one tracks spawned batch count")
	for enemy in level.get_node("Enemies").get_children().duplicate():
		level.apply_bullet_hit(enemy, 999)
	_assert_eq(int(level.get("current_wave")), 1, "wave waits for timed reinforcements before clearing")
	level._update_threat_spawns(1.8)
	_assert_eq(level.get_node("Enemies").get_child_count(), 3, "timed reinforcements spawn remaining batch")
	_assert_eq(int(level.get("_wave_spawned_count")), 6, "timed reinforcements spend wave budget")

	level.start_level("level_03")
	await process_frame
	director = level.get("threat_director")
	ssot = level.get_runtime_ssot()
	if director != null:
		var wave_two_enemy: Dictionary = director.enemy_archetype_for_wave(2, Array(ssot.get("enemy_archetypes", [])), {}, 0.99)
		_assert_eq(String(wave_two_enemy.get("id", "")), "runner", "later threat table can pick runner by weight")
	level.start_level("level_05")
	await process_frame
	director = level.get("threat_director")
	ssot = level.get_runtime_ssot()
	if director != null:
		var wave_three_enemy: Dictionary = director.enemy_archetype_for_wave(3, Array(ssot.get("enemy_archetypes", [])), {}, 0.99)
		_assert_eq(String(wave_three_enemy.get("id", "")), "sentinel", "boss sector threat table can pick shooter by weight")
		var director_script := load(THREAT_DIRECTOR_SCRIPT) as Script
		var weighted_picker_script := load(WEIGHTED_PICKER_SCRIPT) as Script
		_assert_true(director_script != null, "threat director script loads")
		_assert_true(weighted_picker_script != null, "weighted picker script loads")
		if director_script != null and weighted_picker_script != null:
			var capped_director = director_script.new()
			capped_director.configure({
				"threat_schedule": [{
					"wave": 3,
					"enemy_weights": [{"id": "drone", "weight": 1}, {"id": "sentinel", "weight": 99}],
					"role_limits": [{"role": "shooter", "max_alive": 1}]
				}]
			}, weighted_picker_script)
			var capped_pick: Dictionary = capped_director.enemy_archetype_for_wave(
				3,
				Array(ssot.get("enemy_archetypes", [])),
				{},
				0.99,
				{"roles": {"shooter": 1}, "archetypes": {"sentinel": 1}}
			)
			_assert_eq(String(capped_pick.get("id", "")), "drone", "role cap blocks additional shooter spawns")

	level.queue_free()
	await process_frame
	_report("test_last_hope_threat_director_contract")

func _assert_eq(actual, expected, label: String) -> void:
	if actual != expected:
		_passed = false
		push_error("%s: expected %s got %s" % [label, str(expected), str(actual)])

func _assert_float_eq(actual: float, expected: float, tolerance: float, label: String) -> void:
	if abs(actual - expected) > tolerance:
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
