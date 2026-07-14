extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"
const CATALOG_SCRIPT := "res://Scripts/LastHopeCombatCatalog.gd"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var catalog_script := load(CATALOG_SCRIPT) as Script
	_assert_true(catalog_script != null, "combat catalog script exists")
	if catalog_script == null:
		_report("test_last_hope_combat_catalog_contract")
		return

	var catalog = catalog_script.new()
	_assert_true(catalog.has_method("configure"), "combat catalog configures from runtime ssot")
	_assert_true(catalog.has_method("enemy_archetype_for_wave"), "combat catalog resolves enemy archetype by wave")
	_assert_true(catalog.has_method("projectile_archetype"), "combat catalog resolves projectile archetype by id")

	catalog.configure({
		"enemy_archetypes": [
			{"id": "drone", "role": "chaser", "texture_key": "enemy_drone", "visual_metric_key": "enemy_drone_visual_size", "hp_multiplier": 1.0, "speed_multiplier": 1.0, "score": 10, "first_wave": 1, "behavior_tags": ["chase"]},
			{"id": "runner", "role": "flanker", "texture_key": "enemy_drone", "visual_metric_key": "enemy_drone_visual_size", "hp_multiplier": 0.75, "speed_multiplier": 1.35, "score": 14, "first_wave": 2, "behavior_tags": ["chase", "fast"]},
			{"id": "sentinel", "role": "shooter", "texture_key": "enemy_drone", "visual_metric_key": "enemy_drone_visual_size", "hp_multiplier": 1.2, "speed_multiplier": 0.82, "score": 18, "first_wave": 3, "behavior_tags": ["ranged"], "attack_profile": {"projectile_id": "sentinel_bolt", "projectile_speed": 180, "damage": 1, "range": 260, "cooldown_ms": 900, "fire_radius": 320, "preferred_distance": 190, "texture_key": "bullet_projectile", "visual_metric_key": "bullet_projectile_visual_size"}}
		],
		"projectile_archetypes": [
			{"id": "signal_bolt", "texture_key": "bullet_projectile", "visual_metric_key": "bullet_projectile_visual_size", "targeting_mode": "nearest_enemy", "speed_multiplier": 1.0, "damage_multiplier": 1.0, "range_multiplier": 1.0, "cooldown_multiplier": 1.0, "behavior_tags": ["straight"]},
			{"id": "pierce_bolt", "texture_key": "bullet_projectile", "visual_metric_key": "bullet_projectile_visual_size", "targeting_mode": "aim_direction", "speed_multiplier": 0.86, "damage_multiplier": 1.0, "range_multiplier": 1.15, "cooldown_multiplier": 1.25, "pierce": 1, "behavior_tags": ["straight", "pierce"]}
		],
		"default_projectile_id": "signal_bolt"
	})
	var wave_one_enemy: Dictionary = catalog.enemy_archetype_for_wave(1)
	var wave_two_enemy: Dictionary = catalog.enemy_archetype_for_wave(2)
	_assert_eq(String(wave_one_enemy.get("id", "")), "drone", "wave one uses first unlocked enemy archetype")
	_assert_eq(String(wave_two_enemy.get("id", "")), "runner", "wave two can unlock second enemy archetype")
	_assert_true(Array(wave_two_enemy.get("behavior_tags", [])).has("fast"), "enemy archetype preserves behavior tags")
	var wave_three_enemy: Dictionary = catalog.enemy_archetype_for_wave(3)
	_assert_eq(String(wave_three_enemy.get("id", "")), "sentinel", "wave three can unlock shooter archetype")
	var attack_profile: Dictionary = Dictionary(wave_three_enemy.get("attack_profile", {}))
	_assert_eq(String(attack_profile.get("projectile_id", "")), "sentinel_bolt", "enemy archetype preserves attack projectile id")
	_assert_eq(int(attack_profile.get("cooldown_ms", 0)), 900, "enemy archetype preserves attack cooldown")
	var pierce_projectile: Dictionary = catalog.projectile_archetype("pierce_bolt")
	_assert_eq(String(pierce_projectile.get("id", "")), "pierce_bolt", "projectile archetype resolves by id")
	_assert_eq(String(pierce_projectile.get("targeting_mode", "")), "aim_direction", "projectile archetype preserves targeting mode")
	_assert_true(Array(pierce_projectile.get("behavior_tags", [])).has("pierce"), "projectile archetype preserves behavior tags")
	_assert_eq(int(pierce_projectile.get("pierce", 0)), 1, "projectile archetype keeps pierce count")

	var packed := load(LEVEL_PATH) as PackedScene
	_assert_true(packed != null, "level scene loads")
	if packed == null:
		_report("test_last_hope_combat_catalog_contract")
		return
	var level := packed.instantiate()
	root.add_child(level)
	await process_frame
	await process_frame
	_assert_true(level.get("combat_catalog") != null, "level owns game combat catalog module")
	_assert_true(level.get("targeting") != null, "level owns game targeting module")
	var ssot: Dictionary = level.get_runtime_ssot()
	var projectiles: Array = Array(ssot.get("projectile_archetypes", []))
	_assert_true(projectiles.size() >= 1, "runtime ssot exposes projectile archetypes")
	if projectiles.size() >= 1:
		var default_projectile: Dictionary = Dictionary(projectiles[0])
		_assert_eq(String(default_projectile.get("id", "")), "signal_bolt", "default projectile id comes from ssot")
		_assert_eq(String(default_projectile.get("targeting_mode", "")), "nearest_enemy", "default projectile auto-aim mode comes from ssot")
	level._clear_enemies()
	var player := level.get_node("Player") as Node2D
	player.global_position = Vector2(200.0, 200.0)
	var near_enemy := Node2D.new()
	near_enemy.name = "NearEnemy"
	near_enemy.global_position = Vector2(200.0, 120.0)
	var far_enemy := Node2D.new()
	far_enemy.name = "FarEnemy"
	far_enemy.global_position = Vector2(360.0, 200.0)
	level.get_node("Enemies").add_child(near_enemy)
	level.get_node("Enemies").add_child(far_enemy)
	var bullet: Node = level.fire_bullet(Vector2.RIGHT, "signal_bolt")
	_assert_true(bullet != null, "level fires projectile by archetype id")
	if bullet != null:
		_assert_eq(String(bullet.get_meta("projectile_type", "")), "signal_bolt", "bullet stores projectile archetype id")
		_assert_eq(String(bullet.get_meta("texture_key", "")), "bullet_projectile", "bullet stores semantic texture key")
		_assert_true(Array(bullet.get_meta("behavior_tags", [])).has("straight"), "bullet stores behavior tags")
		var auto_velocity: Vector2 = bullet.get_meta("velocity", Vector2.ZERO)
		_assert_true(auto_velocity.normalized().distance_to(Vector2.UP) <= 0.01, "nearest-enemy projectile auto-aims at closest enemy")
	level.start_level("level_03")
	await process_frame
	level._clear_enemies()
	player = level.get_node("Player") as Node2D
	player.global_position = Vector2(200.0, 200.0)
	near_enemy = Node2D.new()
	near_enemy.name = "NearEnemy"
	near_enemy.global_position = Vector2(200.0, 120.0)
	level.get_node("Enemies").add_child(near_enemy)
	var aimed_bullet: Node = level.fire_bullet(Vector2.RIGHT, "pierce_bolt")
	_assert_true(aimed_bullet != null, "level fires aim-direction projectile by archetype id")
	if aimed_bullet != null:
		var aimed_velocity: Vector2 = aimed_bullet.get_meta("velocity", Vector2.ZERO)
		_assert_true(aimed_velocity.normalized().distance_to(Vector2.RIGHT) <= 0.01, "aim-direction projectile preserves requested direction")
	level.queue_free()
	await process_frame

	_report("test_last_hope_combat_catalog_contract")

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
