extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var level_scene: PackedScene = load(LEVEL_PATH)
	_assert_true(level_scene != null, "level scene loads")
	if level_scene == null:
		_report("test_last_hope_progression_ssot_contract")
		return

	var level_one: Node = level_scene.instantiate()
	level_one.set("level_id", "level_01")
	root.add_child(level_one)
	await process_frame

	_assert_true(level_one.has_method("get_runtime_ssot"), "level exposes runtime ssot")
	if not _passed:
		level_one.free()
		_report("test_last_hope_progression_ssot_contract")
		return

	var l1_ssot: Dictionary = level_one.get_runtime_ssot()
	_assert_eq(String(l1_ssot.get("level_id")), "level_01", "level one id from ssot")
	_assert_eq(String(l1_ssot.get("next_level_id")), "level_02", "level one next sector id from ssot")
	_assert_eq(int(l1_ssot.get("total_enemy_count")), 12, "level one enemy count from ssot")
	_assert_eq(int(l1_ssot.get("wave_count")), 2, "level one wave count from ssot")
	_assert_eq(int(l1_ssot.get("normal_enemy_count")), 6, "level one per-wave enemy count from ssot")
	_assert_eq(_to_int(l1_ssot.get("arena_width")), 1920, "level one arena width from ssot")
	_assert_eq(_to_int(l1_ssot.get("arena_height")), 1080, "level one arena height from ssot")
	_assert_eq(_to_int(l1_ssot.get("player_speed")), 165, "level one player speed from ssot")
	_assert_eq(_to_int(l1_ssot.get("player_acceleration")), 620, "level one player acceleration from ssot")
	_assert_eq(_to_int(l1_ssot.get("player_deceleration")), 760, "level one player deceleration from ssot")
	_assert_eq(_to_int(l1_ssot.get("enemy_acceleration")), 180, "level one enemy acceleration from ssot")
	_assert_eq(_to_int(l1_ssot.get("enemy_separation_radius")), 72, "level one enemy separation radius from ssot")
	_assert_eq(_to_int(l1_ssot.get("normal_enemy_speed")), 36, "level one enemy speed from ssot")
	_assert_eq(_to_int(l1_ssot.get("boss_enemy_speed")), 28, "level one boss speed from ssot")
	_assert_eq(_to_int(l1_ssot.get("bullet_speed")), 260, "level one bullet speed from ssot")
	_assert_eq(_to_int(l1_ssot.get("bullet_damage")), 1, "level one bullet damage from ssot")
	_assert_eq(_to_int(l1_ssot.get("bullet_range")), 360, "level one bullet range from ssot")
	_assert_eq(_to_int(l1_ssot.get("projectile_spawn_offset")), 28, "level one projectile spawn offset from ssot")
	_assert_eq(String(l1_ssot.get("fire_mode", "")), "auto_target", "level one fire mode from ssot")
	_assert_eq(_to_int(l1_ssot.get("hit_radius")), 22, "level one hit radius from ssot")
	_assert_eq(_to_int(l1_ssot.get("player_max_hp")), 4, "level one player hp from ssot")
	_assert_eq(_to_int(l1_ssot.get("enemy_contact_damage")), 1, "level one contact damage from ssot")
	_assert_eq(_to_int(l1_ssot.get("contact_radius")), 28, "level one contact radius from ssot")
	_assert_eq(_to_int(l1_ssot.get("contact_cooldown_ms")), 500, "level one contact cooldown from ssot")
	_assert_eq(_to_int(l1_ssot.get("enemy_spawn_safe_radius")), 96, "level one enemy spawn safe radius from ssot")
	_assert_eq(_to_int(l1_ssot.get("enemy_spawn_radius_min")), 48, "level one enemy spawn radius min from ssot")
	_assert_float_eq(_to_float(l1_ssot.get("enemy_spawn_radius_scale")), 0.32, 0.001, "level one enemy spawn radius scale from ssot")
	_assert_eq(_to_int(l1_ssot.get("arena_edge_margin")), 48, "level one arena edge margin from ssot")
	var l1_archetypes: Array = Array(l1_ssot.get("enemy_archetypes", []))
	_assert_true(l1_archetypes.size() >= 1, "level one enemy archetypes from ssot")
	if l1_archetypes.size() >= 1:
		_assert_eq(String(Dictionary(l1_archetypes[0]).get("id", "")), "drone", "level one first enemy archetype id from ssot")
	_assert_eq(_to_int(level_one.get("player_speed")), 165, "runtime player speed uses ssot")
	_assert_eq(_to_int(level_one.get("bullet_speed")), 260, "runtime bullet speed uses ssot")
	_assert_eq(_to_int(level_one.get("player_max_hp")), 4, "runtime player hp uses ssot")
	_assert_eq(_to_int(level_one.get("enemy_contact_damage")), 1, "runtime contact damage uses ssot")
	_assert_eq(_to_int(level_one.get("contact_radius")), 28, "runtime contact radius uses ssot")
	_assert_true(not bool(l1_ssot.get("boss_enabled")), "level one has no boss")
	var l1_wave: Array = level_one.spawn_wave(1)
	_assert_eq(l1_wave.size(), 3, "level one wave uses ssot threat batch")
	_assert_eq(int(level_one.get("_wave_spawn_budget")), 6, "level one wave keeps ssot enemy budget")
	_assert_eq(_to_int(l1_wave[0].get_meta("speed")), 36, "spawned enemy speed uses ssot")
	_assert_eq(_to_int(l1_wave[0].get_meta("acceleration")), 180, "spawned enemy acceleration uses ssot")
	_assert_true(l1_wave[0].has_meta("velocity"), "spawned enemy owns velocity state for steering")
	_assert_eq(String(l1_wave[0].get_meta("enemy_type", "")), "drone", "spawned enemy type uses ssot archetype")
	var bullet: Node = level_one.fire_bullet(Vector2.RIGHT)
	_assert_eq(_to_int(bullet.get_meta("damage")), 1, "spawned bullet damage uses ssot")
	_assert_eq(_to_int(bullet.get_meta("range")), 360, "spawned bullet range uses ssot")
	_assert_eq(_to_int((bullet as Node2D).global_position.distance_to((level_one.get_node("Player") as Node2D).global_position)), 28, "spawned bullet offset uses ssot")
	var no_boss_wave: Array = level_one.spawn_wave(3)
	_assert_eq(no_boss_wave.size(), 0, "non-boss level does not invent boss wave")
	level_one.free()
	await process_frame

	var boss_level: Node = level_scene.instantiate()
	boss_level.set("level_id", "level_05")
	root.add_child(boss_level)
	await process_frame
	var boss_ssot: Dictionary = boss_level.get_runtime_ssot()
	_assert_eq(String(boss_ssot.get("level_id")), "level_05", "boss level id from ssot")
	_assert_eq(String(boss_ssot.get("next_level_id")), "", "final sector has no next sector id")
	_assert_eq(_to_int(boss_ssot.get("arena_width")), 3840, "boss level arena width from ssot")
	_assert_eq(_to_int(boss_ssot.get("arena_height")), 2160, "boss level arena height from ssot")
	_assert_eq(int(boss_ssot.get("boss_hp")), 500, "boss hp from ssot")
	_assert_eq(_to_int(boss_ssot.get("player_max_hp")), 6, "boss level player hp from ssot")
	_assert_eq(_to_int(boss_ssot.get("player_acceleration")), 700, "boss level player acceleration from ssot")
	_assert_eq(_to_int(boss_ssot.get("enemy_acceleration")), 240, "boss level enemy acceleration from ssot")
	_assert_eq(_to_int(boss_ssot.get("contact_radius")), 30, "boss level contact radius from ssot")
	_assert_eq(_to_int(boss_ssot.get("enemy_spawn_safe_radius")), 120, "boss level enemy spawn safe radius from ssot")
	_assert_eq(_to_int(boss_ssot.get("projectile_spawn_offset")), 28, "boss level projectile spawn offset from ssot")
	_assert_eq(_to_int(boss_ssot.get("enemy_spawn_radius_min")), 48, "boss level enemy spawn radius min from ssot")
	_assert_float_eq(_to_float(boss_ssot.get("enemy_spawn_radius_scale")), 0.32, 0.001, "boss level enemy spawn radius scale from ssot")
	_assert_eq(_to_int(boss_ssot.get("arena_edge_margin")), 72, "boss level arena edge margin from ssot")
	_assert_eq(int(boss_ssot.get("boss_wave_index")), 5, "boss wave index from ssot wave count")
	_assert_true(bool(boss_ssot.get("boss_enabled")), "boss level enables boss")
	var boss_threat_schedule: Array = Array(boss_ssot.get("threat_schedule", []))
	var found_shooter_limit := false
	for wave_item in boss_threat_schedule:
		if not (wave_item is Dictionary):
			continue
		var wave_entry := Dictionary(wave_item)
		if int(wave_entry.get("wave", 0)) != 3:
			continue
		for limit_item in Array(wave_entry.get("role_limits", [])):
			if limit_item is Dictionary and String(Dictionary(limit_item).get("role", "")) == "shooter":
				found_shooter_limit = true
				_assert_eq(int(Dictionary(limit_item).get("max_alive", 0)), 2, "boss level shooter cap comes from ssot")
	_assert_true(found_shooter_limit, "boss level threat schedule declares shooter role cap")
	var boss_archetypes: Array = Array(boss_ssot.get("enemy_archetypes", []))
	var found_sentinel := false
	for item in boss_archetypes:
		if item is Dictionary and String(Dictionary(item).get("id", "")) == "sentinel":
			found_sentinel = true
			_assert_eq(String(Dictionary(item).get("role", "")), "shooter", "sentinel role comes from ssot")
			_assert_eq(String(Dictionary(Dictionary(item).get("attack_profile", {})).get("projectile_id", "")), "sentinel_bolt", "sentinel attack profile comes from ssot")
	_assert_true(found_sentinel, "boss level ssot includes shooter archetype")
	var boss_wave: Array = boss_level.spawn_wave(5)
	_assert_eq(boss_wave.size(), 1, "boss ssot spawns one boss")
	_assert_eq(int(boss_wave[0].get_meta("hp")), 500, "spawned boss hp uses ssot")
	boss_level.free()
	await process_frame

	_report("test_last_hope_progression_ssot_contract")

func _assert_eq(actual, expected, label: String) -> void:
	if actual != expected:
		_passed = false
		push_error("%s: expected %s got %s" % [label, str(expected), str(actual)])

func _to_int(value) -> int:
	if value == null:
		return -999999
	return int(value)

func _to_float(value) -> float:
	if value == null:
		return -999999.0
	return float(value)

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
