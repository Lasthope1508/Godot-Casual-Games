extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load(LEVEL_PATH) as PackedScene
	_assert_true(packed != null, "level scene loads")
	if packed == null:
		_report("test_last_hope_auto_fire_contract")
		return

	var level := packed.instantiate()
	root.add_child(level)
	await process_frame
	await process_frame

	var ssot: Dictionary = level.get_runtime_ssot()
	_assert_eq(String(ssot.get("fire_mode", "")), "auto_target", "fire mode comes from progression ssot")

	if InputMap.has_action("lhfp_fire"):
		Input.action_release("lhfp_fire")

	level._clear_enemies()
	var bullet_container := level.get_node("Bullets") as Node
	for bullet in bullet_container.get_children():
		bullet_container.remove_child(bullet)
		bullet.queue_free()
	await process_frame

	var player := level.get_node("Player") as Node2D
	player.global_position = Vector2(300.0, 300.0)
	var near_enemy := Node2D.new()
	near_enemy.name = "NearEnemy"
	near_enemy.global_position = Vector2(300.0, 220.0)
	var far_enemy := Node2D.new()
	far_enemy.name = "FarEnemy"
	far_enemy.global_position = Vector2(460.0, 300.0)
	level.get_node("Enemies").add_child(near_enemy)
	level.get_node("Enemies").add_child(far_enemy)
	level.set("_fire_timer", 0.0)

	level._process(0.2)

	_assert_eq(bullet_container.get_child_count(), 1, "auto fire spawns one projectile without manual input")
	if bullet_container.get_child_count() == 1:
		var bullet := bullet_container.get_child(0)
		_assert_eq(String(bullet.get_meta("projectile_type", "")), "signal_bolt", "auto fire uses default projectile from ssot")
		var velocity: Vector2 = bullet.get_meta("velocity", Vector2.ZERO)
		_assert_true(velocity.normalized().distance_to(Vector2.UP) <= 0.01, "auto fire projectile targets nearest enemy")

	level.queue_free()
	await process_frame

	_report("test_last_hope_auto_fire_contract")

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
