extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load(LEVEL_PATH) as PackedScene
	_assert_true(packed != null, "level scene loads")
	if packed == null:
		_report("test_last_hope_enemy_projectile_contract")
		return

	var level := packed.instantiate()
	level.set("level_id", "level_05")
	root.add_child(level)
	await process_frame
	await process_frame

	var player := level.get_node("Player") as Node2D
	level._clear_enemies()
	for bullet in level.get_node("Bullets").get_children():
		level.get_node("Bullets").remove_child(bullet)
		bullet.queue_free()

	var shooter_archetype := {
		"id": "sentinel",
		"role": "shooter",
		"texture_key": "enemy_drone",
		"visual_metric_key": "enemy_drone_visual_size",
		"hp_multiplier": 1.2,
		"speed_multiplier": 0.82,
		"score": 18,
		"behavior_tags": ["ranged"],
		"attack_profile": {
			"projectile_id": "sentinel_bolt",
			"projectile_speed": 180,
			"damage": 1,
			"range": 260,
			"cooldown_ms": 900,
			"fire_radius": 320,
			"preferred_distance": 190,
			"texture_key": "bullet_projectile",
			"visual_metric_key": "bullet_projectile_visual_size"
		}
	}
	var enemy := level._spawn_enemy(false, player.global_position + Vector2(140.0, 0.0), shooter_archetype) as Node2D
	_assert_eq(String(enemy.get_meta("role", "")), "shooter", "spawned shooter keeps role metadata")
	_assert_eq(String(Dictionary(enemy.get_meta("attack_profile", {})).get("projectile_id", "")), "sentinel_bolt", "spawned shooter keeps attack profile metadata")
	var hp_before_projectile := int(player.get_meta("hp", 0))

	level.movement_debug_step(Vector2.ZERO, 0.1)
	_assert_eq(level.get_node("Bullets").get_child_count(), 1, "shooter enemy fires an enemy projectile")
	if level.get_node("Bullets").get_child_count() > 0:
		var enemy_projectile := level.get_node("Bullets").get_child(0) as Node2D
		_assert_eq(String(enemy_projectile.get_meta("source", "")), "enemy", "enemy projectile records source")
		_assert_eq(String(enemy_projectile.get_meta("projectile_type", "")), "sentinel_bolt", "enemy projectile records attack projectile id")
		enemy_projectile.global_position = player.global_position
		level._update_bullets(0.1)
		_assert_eq(_to_int(player.get_meta("hp")), hp_before_projectile - 1, "enemy projectile damages player")

	level.queue_free()
	await process_frame
	_report("test_last_hope_enemy_projectile_contract")

func _assert_eq(actual, expected, label: String) -> void:
	if actual != expected:
		_passed = false
		push_error("%s: expected %s got %s" % [label, str(expected), str(actual)])

func _to_int(value) -> int:
	if value == null:
		return -999999
	return int(value)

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
