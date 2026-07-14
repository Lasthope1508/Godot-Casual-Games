extends SceneTree

var _passed := true

func _init() -> void:
	var project := FileAccess.get_file_as_string("res://project.godot")
	var title_scene := FileAccess.get_file_as_string("res://Scenes/Main/LastHopeTitle.tscn")
	var readme := FileAccess.get_file_as_string("res://README.md")
	_assert_true(project.contains('config/name="Last Hope First Peace"'), "project name is reskinned")
	_assert_true(project.contains('run/main_scene="res://Scenes/Main/LastHopeTitle.tscn"'), "main scene is Last Hope title")
	_assert_true(title_scene.contains('text = "LAST HOPE FIRST PEACE"'), "title scene shows game title")
	_assert_true(title_scene.contains('script = ExtResource("1_title")'), "title scene has navigation script")
	_assert_true(title_scene.contains('start_route_key = "game"'), "title start uses game route key")
	_assert_true(not title_scene.contains('text = "COOL GAME"'), "old title removed")
	var level_scene := FileAccess.get_file_as_string("res://Scenes/Gameplay/LastHopeLevel01.tscn")
	_assert_true(level_scene.contains('script = ExtResource("1_level")'), "level scene has run bootstrap script")
	_assert_true(level_scene.contains('level_id = "level_01"'), "level scene starts level one")
	_assert_true(readme.contains("# Last Hope First Peace"), "README title reskinned")
	_assert_true(not readme.contains("# Godot Game Template"), "template README title removed")
	_report("test_last_hope_reskin_contract")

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
