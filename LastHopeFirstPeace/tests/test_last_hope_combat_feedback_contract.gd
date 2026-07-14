extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"
const THEME_PATH := "res://Resources/Data/last_hope_theme_config.tres"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(480, 270)
	var packed := load(LEVEL_PATH) as PackedScene
	_assert_true(packed != null, "level scene loads")
	if packed == null:
		_report("test_last_hope_combat_feedback_contract")
		return
	var level := packed.instantiate()
	root.add_child(level)
	await process_frame
	await process_frame
	var enemy_container := level.get_node("Enemies")
	var first_enemy := enemy_container.get_child(0) as Node2D
	_assert_true(first_enemy != null, "enemy exists")
	var before := first_enemy.global_position
	for i in range(12):
		await process_frame
	var after := first_enemy.global_position
	_assert_true(before.distance_to(after) >= 2.0, "enemy visibly moves over frames")

	level.set("_fire_timer", 999.0)
	var feedback_layer := level.get_node("FeedbackLayer")
	for existing_feedback in feedback_layer.get_children():
		feedback_layer.remove_child(existing_feedback)
		existing_feedback.queue_free()
	var bullet_container := level.get_node("Bullets")
	for bullet in bullet_container.get_children():
		bullet_container.remove_child(bullet)
		bullet.queue_free()

	var hit_enemy := enemy_container.get_child(0)
	var max_hp := int(hit_enemy.get_meta("max_hp", 0))
	_assert_true(max_hp >= 2, "enemy has readable multi-hit hp")
	var hit_result: Dictionary = level.apply_bullet_hit(hit_enemy, 1)
	_assert_true(bool(hit_result.get("accepted", false)), "hit accepted")
	_assert_true(not bool(hit_result.get("defeated", false)), "first hit damages without immediate defeat")
	_assert_true(hit_enemy.has_node("HpBar"), "enemy shows hp bar after hit")
	var defeated := false
	for i in range(10):
		var result: Dictionary = level.apply_bullet_hit(hit_enemy, 1)
		if bool(result.get("defeated", false)):
			defeated = true
			break
	_assert_true(defeated, "enemy dies after hp depleted")
	_assert_true(level.has_node("FeedbackLayer"), "level owns feedback layer")
	_assert_true(feedback_layer.get_child_count() > 0, "death feedback is visible")
	var theme = load(THEME_PATH)
	_assert_true(theme != null, "theme config loads")
	if theme != null:
		var feedback := feedback_layer.get_child(feedback_layer.get_child_count() - 1) as Label
		var expected_offset: Vector2 = theme.get_metric("feedback_offset", Vector2.ZERO)
		var expected_ttl := int(theme.get_metric("feedback_ttl_frames", 0))
		var expected_font_size := int(theme.get_metric("feedback_font_size", 0))
		_assert_true(feedback != null, "feedback label exists")
		if feedback != null:
			_assert_true(feedback.get_theme_font_size("font_size") == expected_font_size, "feedback font size uses skin ssot")
			_assert_true(int(feedback.get_meta("ttl_frames", 0)) == expected_ttl, "feedback ttl uses skin ssot")
			_assert_true(feedback.has_meta("source_position"), "feedback records source position for offset contract")
			if feedback.has_meta("source_position"):
				var source_position: Vector2 = feedback.get_meta("source_position", Vector2.ZERO)
				_assert_true(feedback.position.distance_to(source_position + expected_offset) <= 0.1, "feedback offset uses skin ssot")
	for i in range(90):
		await process_frame
	_assert_true(feedback_layer.get_child_count() == 0, "feedback despawns after readable lifetime")

	level.queue_free()
	await process_frame
	_report("test_last_hope_combat_feedback_contract")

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
