extends SceneTree

const TITLE_PATH := "res://Scenes/Main/LastHopeTitle.tscn"
const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var title_scene_text := FileAccess.get_file_as_string(TITLE_PATH)
	var title_script_text := FileAccess.get_file_as_string("res://Scripts/LastHopeTitle.gd")
	_assert_true(title_scene_text.contains('start_route_key = "game"'), "title scene stores route key")
	_assert_true(not title_scene_text.contains("level_scene_path"), "title scene does not store direct level path")
	_assert_true(title_script_text.contains("scene_router.change_scene(start_route_key"), "title start uses core scene router")
	_assert_true(not title_script_text.contains("change_scene_to_file"), "title script does not bypass scene router")
	if not _passed:
		_report("test_last_hope_title_route_contract")
		return

	var packed: PackedScene = load(TITLE_PATH)
	_assert_true(packed != null, "title scene loads")
	if packed == null:
		_report("test_last_hope_title_route_contract")
		return

	var title: Node = packed.instantiate()
	root.add_child(title)
	await process_frame

	var bootstrap: Node = title.get("bootstrap")
	_assert_true(bootstrap != null, "title owns core bootstrap")
	if bootstrap != null:
		var core: Node = bootstrap.get("core")
		_assert_true(core != null, "title bootstrap configures core")
		if core != null:
			_assert_eq(core.scene_router.get_scene_path(title.get("start_route_key")), LEVEL_PATH, "title route key resolves level path")

	title.free()
	await process_frame
	_report("test_last_hope_title_route_contract")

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
