extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"

var _passed := true
var _events: Array[Dictionary] = []
var _ended_result: Dictionary = {}

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(480, 270)
	var packed := load(LEVEL_PATH) as PackedScene
	_assert_true(packed != null, "level scene loads")
	if packed == null:
		_report("test_last_hope_player_damage_contract")
		return

	var level := packed.instantiate()
	root.add_child(level)
	await process_frame
	await process_frame

	var core: Node = level.bootstrap.core
	_assert_true(core != null, "core bootstrapped")
	_assert_true(core.session.is_running(), "session starts running")
	core.interaction_bus.interaction_published.connect(_on_interaction)
	core.session.session_ended.connect(_on_session_ended)

	var ssot: Dictionary = level.get_runtime_ssot()
	_assert_eq(_to_int(ssot.get("player_max_hp")), 4, "player hp comes from progression ssot")
	_assert_eq(_to_int(ssot.get("enemy_contact_damage")), 1, "contact damage comes from progression ssot")
	_assert_eq(_to_int(ssot.get("contact_radius")), 28, "contact radius comes from progression ssot")
	_assert_eq(_to_int(ssot.get("contact_cooldown_ms")), 500, "contact cooldown comes from progression ssot")

	var player := level.get_node("Player") as Node2D
	_assert_eq(_to_int(player.get_meta("hp")), 4, "player runtime hp initialized")
	_assert_eq(_to_int(player.get_meta("max_hp")), 4, "player max hp initialized")
	_assert_true(String(level.get_node("HUD/Status").text).contains("HP 4/4"), "hud shows initial hp")

	var enemy := level.get_node("Enemies").get_child(0) as Node2D
	enemy.global_position = player.global_position
	await process_frame
	_assert_eq(_to_int(player.get_meta("hp")), 3, "contact damage reduces player hp once")
	_assert_true(_has_event("player_damaged"), "player damage event published")
	_assert_true(String(level.get_node("HUD/Status").text).contains("HP 3/4"), "hud shows reduced hp")

	enemy.global_position = player.global_position
	await process_frame
	_assert_eq(_to_int(player.get_meta("hp")), 3, "contact cooldown prevents frame drain")

	for i in range(90):
		enemy.global_position = player.global_position
		await process_frame
	_assert_eq(_to_int(player.get_meta("hp")), 2, "contact damage resumes after cooldown")

	var frames := 0
	while core.session.is_running() and frames < 500:
		enemy.global_position = player.global_position
		await process_frame
		frames += 1

	_assert_true(not core.session.is_running(), "player death ends core session")
	_assert_true(bool(_ended_result.get("player_dead", false)), "session result records player death")
	_assert_true(_has_event("player_dead"), "player death event published")
	_assert_true(String(level.get_node("HUD/Status").text).contains("HP 0/4"), "hud shows zero hp")

	level.queue_free()
	await process_frame
	_report("test_last_hope_player_damage_contract")

func _on_interaction(channel: String, payload: Dictionary) -> void:
	_events.append({"channel": channel, "payload": payload})

func _on_session_ended(result: Dictionary) -> void:
	_ended_result = result.duplicate(true)

func _has_event(channel: String) -> bool:
	for event in _events:
		if String(event.get("channel")) == channel:
			return true
	return false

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
