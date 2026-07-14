extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"

var _passed := true
var _events: Array[Dictionary] = []

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var level_scene: PackedScene = load(LEVEL_PATH)
	_assert_true(level_scene != null, "level scene loads")
	if level_scene == null:
		_report("test_last_hope_playable_loop_contract")
		return

	var level: Node = level_scene.instantiate()
	root.add_child(level)
	await process_frame

	_assert_true(level.get_node_or_null("Player") != null, "player node exists")
	_assert_true(level.get_node_or_null("Enemies") != null, "enemy container exists")
	_assert_true(level.get_node_or_null("Bullets") != null, "bullet container exists")
	_assert_true(level.has_method("spawn_wave"), "level exposes spawn_wave")
	_assert_true(level.has_method("fire_bullet"), "level exposes fire_bullet")
	_assert_true(level.has_method("apply_bullet_hit"), "level exposes apply_bullet_hit")
	_assert_true(level.has_method("movement_debug_step"), "level exposes deterministic movement debug step")
	if not _passed:
		level.free()
		_report("test_last_hope_playable_loop_contract")
		return

	var core: Node = level.bootstrap.core
	_assert_true(core != null, "core bootstrapped")
	_assert_true(core.session.is_running(), "campaign session running")
	core.interaction_bus.interaction_published.connect(_on_interaction)

	var wave: Array = level.spawn_wave(1)
	_assert_eq(wave.size(), 3, "wave one spawns first threat batch from progression ssot")
	_assert_eq(level.get_node("Enemies").get_child_count(), 3, "wave batch enemies parented")
	_assert_eq(int(level.get("current_wave")), 1, "current wave tracked")
	var player_before: Vector2 = (level.get_node("Player") as Node2D).global_position
	var move_result: Dictionary = level.movement_debug_step(Vector2.RIGHT, 0.1)
	_assert_true(float(move_result.get("player_velocity_length", 0.0)) > 0.0, "player movement accelerates instead of teleporting to full speed")
	_assert_true(float(move_result.get("player_velocity_length", 0.0)) < float(level.get("player_speed")), "player velocity ramps below max speed on first step")
	_assert_true((level.get_node("Player") as Node2D).global_position.x > player_before.x, "player moves after motion solver step")
	var enemy_before: Vector2 = (wave[0] as Node2D).global_position
	var steer_result: Dictionary = level.movement_debug_step(Vector2.ZERO, 0.1)
	_assert_true(float(steer_result.get("first_enemy_velocity_length", 0.0)) > 0.0, "enemy movement accelerates through steering")
	_assert_true((wave[0] as Node2D).global_position.distance_to(enemy_before) > 0.0, "enemy moves after steering solver step")

	var bullet: Node = level.fire_bullet(Vector2.RIGHT)
	_assert_true(bullet != null, "bullet spawned")
	_assert_eq(level.get_node("Bullets").get_child_count(), 1, "bullet parented")
	_assert_true(core.spawn_pool.get_active_count() >= 1, "core spawn pool used for bullet")

	var first_enemy: Node = wave[0]
	_assert_eq(int(first_enemy.get_meta("hp")), 3, "normal enemy hp")
	var hit_result: Dictionary = level.apply_bullet_hit(first_enemy)
	_assert_true(not bool(hit_result.get("defeated", false)), "normal enemy survives first hit")
	hit_result = level.apply_bullet_hit(first_enemy)
	_assert_true(not bool(hit_result.get("defeated", false)), "normal enemy survives second hit")
	hit_result = level.apply_bullet_hit(first_enemy)
	_assert_true(bool(hit_result.get("defeated", false)), "normal enemy defeated after hp depletion")
	_assert_eq(level.get_node("Enemies").get_child_count(), 2, "defeated enemy removed")
	_assert_eq(core.session.score, 10, "enemy defeat scores session")
	_assert_eq(int(level.get("kills")), 1, "kill count tracked")
	_assert_true(_has_event("enemy_hit"), "enemy hit event published")
	_assert_true(_has_event("enemy_defeated"), "enemy defeated event published")

	for enemy in level.get_node("Enemies").get_children().duplicate():
		for i in range(3):
			if is_instance_valid(enemy):
				level.apply_bullet_hit(enemy, 1)
	_assert_eq(int(level.get("current_wave")), 1, "wave waits for timed reinforcements")
	level._update_threat_spawns(1.8)
	_assert_eq(level.get_node("Enemies").get_child_count(), 3, "timed reinforcement batch spawns")
	for enemy in level.get_node("Enemies").get_children().duplicate():
		for i in range(3):
			if is_instance_valid(enemy):
				level.apply_bullet_hit(enemy, 1)
	_assert_eq(int(level.get("current_wave")), 1, "clearing wave one waits for upgrade choice")
	_assert_true(level.get_node_or_null("UpgradeOverlay") != null, "clearing wave one opens upgrade overlay")
	var cooldown_before_upgrade := float(level.get("fire_cooldown"))
	level.choose_upgrade("signal_focus")
	await process_frame
	_assert_true(float(level.get("fire_cooldown")) < cooldown_before_upgrade, "upgrade choice applies cooldown modifier")
	_assert_eq(int(level.get("current_wave")), 2, "upgrade choice advances to wave two")
	_assert_eq(level.get_node("Enemies").get_child_count(), 3, "wave two first threat batch spawns")
	for enemy in level.get_node("Enemies").get_children().duplicate():
		for i in range(3):
			if is_instance_valid(enemy):
				level.apply_bullet_hit(enemy, 1)
	level._update_threat_spawns(1.6)
	for enemy in level.get_node("Enemies").get_children().duplicate():
		for i in range(3):
			if is_instance_valid(enemy):
				level.apply_bullet_hit(enemy, 1)
	_assert_true(not core.session.is_running(), "clearing final non-boss wave ends run")
	_assert_true(_has_event("level_cleared"), "level clear event published")

	level.free()
	await process_frame

	var boss_level: Node = level_scene.instantiate()
	boss_level.set("level_id", "level_05")
	root.add_child(boss_level)
	await process_frame
	var boss_core: Node = boss_level.bootstrap.core
	boss_core.interaction_bus.interaction_published.connect(_on_interaction)
	var boss_wave: Array = boss_level.spawn_wave(5)
	_assert_eq(boss_wave.size(), 1, "boss wave spawns one boss")
	var boss: Node = boss_wave[0]
	_assert_true(bool(boss.get_meta("boss")), "boss metadata set")
	_assert_eq(int(boss.get_meta("hp")), 500, "boss hp from progression ssot")
	var boss_result: Dictionary = boss_level.apply_bullet_hit(boss, 500)
	_assert_true(bool(boss_result.get("boss_defeated", false)), "boss defeat reported")
	_assert_true(not boss_core.session.is_running(), "boss defeat ends campaign run")
	_assert_true(_has_event("boss_defeated"), "boss defeated event published")

	boss_level.free()
	await process_frame
	_report("test_last_hope_playable_loop_contract")

func _on_interaction(channel: String, payload: Dictionary) -> void:
	_events.append({"channel": channel, "payload": payload})

func _has_event(channel: String) -> bool:
	for event in _events:
		if String(event.get("channel")) == channel:
			return true
	return false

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
