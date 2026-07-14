extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load(LEVEL_PATH) as PackedScene
	_assert_true(packed != null, "level scene loads")
	if packed == null:
		_report("test_last_hope_projectile_behavior_contract")
		return
	var level := packed.instantiate()
	root.add_child(level)
	await process_frame
	await process_frame
	level.start_level("level_03")
	await process_frame
	_assert_true(level.get("projectile_runtime") != null, "level owns projectile runtime module")
	level._clear_enemies()
	level.set("_fire_timer", 999.0)
	var bullet_container := level.get_node("Bullets")
	for existing_bullet in bullet_container.get_children():
		bullet_container.remove_child(existing_bullet)
		existing_bullet.queue_free()
	var player := level.get_node("Player") as Node2D
	player.global_position = Vector2(200.0, 200.0)
	var first_enemy := _make_enemy("FirstEnemy", Vector2(240.0, 200.0), 1)
	var second_enemy := _make_enemy("SecondEnemy", Vector2(280.0, 200.0), 1)
	level.get_node("Enemies").add_child(first_enemy)
	level.get_node("Enemies").add_child(second_enemy)
	var bullet := level.fire_bullet(Vector2.RIGHT, "pierce_bolt") as Node2D
	_assert_true(bullet != null, "pierce projectile fires")
	if bullet == null:
		level.queue_free()
		await process_frame
		_report("test_last_hope_projectile_behavior_contract")
		return
	_assert_eq(int(bullet.get_meta("pierce_remaining", -1)), 1, "pierce projectile starts with pierce budget")
	bullet.global_position = first_enemy.global_position
	level._update_bullets(0.0)
	_assert_true(bullet_container.get_child_count() == 1, "pierce projectile remains after first hit")
	_assert_eq(int(bullet.get_meta("pierce_remaining", -1)), 0, "pierce budget decrements after first hit")
	bullet.global_position = second_enemy.global_position
	level._update_bullets(0.0)
	_assert_true(bullet_container.get_child_count() == 0, "pierce projectile returns after pierce budget is spent")
	level.queue_free()
	await process_frame
	_report("test_last_hope_projectile_behavior_contract")

func _make_enemy(enemy_name: String, position: Vector2, hp: int) -> Node2D:
	var enemy := Node2D.new()
	enemy.name = enemy_name
	enemy.global_position = position
	enemy.set_meta("enemy_id", int(position.x + position.y))
	enemy.set_meta("boss", false)
	enemy.set_meta("hp", hp)
	enemy.set_meta("max_hp", hp)
	enemy.set_meta("score_value", 1)
	return enemy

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
