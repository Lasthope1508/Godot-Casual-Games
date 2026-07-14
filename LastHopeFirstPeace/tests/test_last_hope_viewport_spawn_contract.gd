extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(480, 270)
	var packed := load(LEVEL_PATH) as PackedScene
	_assert_true(packed != null, "level scene loads")
	if packed == null:
		_report("test_last_hope_viewport_spawn_contract")
		return
	var level := packed.instantiate()
	root.add_child(level)
	await process_frame
	await process_frame
	var viewport_rect := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	var player := level.get_node_or_null("Player") as Node2D
	var camera := level.get_node_or_null("GameplayCamera") as Camera2D
	var ssot: Dictionary = level.get_runtime_ssot()
	var edge_margin := float(ssot.get("arena_edge_margin", -1.0))
	var arena_rect := Rect2(Vector2.ZERO, Vector2(float(ssot.get("arena_width", 0.0)), float(ssot.get("arena_height", 0.0))))
	var playable_rect := arena_rect.grow(-edge_margin)
	_assert_true(player != null, "player exists")
	_assert_true(camera != null and camera.is_current(), "gameplay camera exists and is current")
	_assert_true(edge_margin > 0.0, "arena edge margin comes from progression ssot")
	_assert_true(level.has_method("_arena_rect"), "level exposes canonical arena rect helper")
	_assert_true(level.has_method("_arena_safe_rect"), "level exposes canonical safe arena helper")
	_assert_true(level.has_method("_camera_view_rect"), "level exposes canonical camera view helper")
	_assert_true(level.has_method("_spawn_view_rect"), "level exposes canonical spawn view helper")
	var background := level.get_node_or_null("Backdrop/GameplayBackground") as Sprite2D
	_assert_true(_sprite_world_size(background).distance_to(arena_rect.size) <= 1.0, "background visual size covers ssot arena, not viewport")
	var spawn_view_rect := _camera_view_rect(camera, viewport_rect, edge_margin)
	if player != null:
		_assert_true(spawn_view_rect.grow(edge_margin).has_point(player.global_position), "player starts inside camera viewport")
		var player_body := player.get_node_or_null("Body") as Sprite2D
		_assert_true(_sprite_fits(player_body, 44.0), "player sprite fits horde-survival viewport scale")
	_assert_true(playable_rect.size.x > viewport_rect.size.x and playable_rect.size.y > viewport_rect.size.y, "safe arena is larger than viewport")
	var enemies := level.get_node_or_null("Enemies")
	_assert_true(enemies != null and enemies.get_child_count() > 0, "wave spawns visible enemies")
	if enemies != null:
		for enemy in enemies.get_children():
			if enemy is Node2D:
				_assert_true(playable_rect.has_point((enemy as Node2D).global_position), "enemy starts inside safe arena")
				_assert_true(_sprite_fits(enemy as Sprite2D, 34.0), "enemy sprite fits horde-survival viewport scale")
				_assert_true(_on_rect_edge((enemy as Node2D).global_position, spawn_view_rect, 2.0), "enemy starts on camera view edge band")
	if player != null and enemies != null and enemies.get_child_count() > 0:
		player.global_position = Vector2(-100.0, -100.0)
		var first_enemy := enemies.get_child(0) as Node2D
		first_enemy.global_position = Vector2(9999.0, 9999.0)
		level._process(0.016)
		_assert_true(playable_rect.has_point(player.global_position), "player is clamped back inside safe arena")
		_assert_true(playable_rect.grow(1.0).has_point(first_enemy.global_position), "enemy is clamped back inside safe arena")
		player.global_position = Vector2(600.0, 320.0)
		level._process(0.016)
		_assert_true(camera != null and camera.global_position.distance_to(player.global_position) <= 1.0, "camera follows player across larger arena")
		player.global_position = Vector2(edge_margin, edge_margin)
		level._process(0.016)
		spawn_view_rect = _camera_view_rect(camera, viewport_rect, edge_margin)
		var safe_radius := float(level.get_runtime_ssot().get("enemy_spawn_safe_radius", 0.0))
		var corner_wave: Array = level.spawn_wave(1)
		for enemy in corner_wave:
			if enemy is Node2D:
				_assert_true((enemy as Node2D).global_position.distance_to(player.global_position) >= safe_radius, "enemy spawn respects player safe radius")
				_assert_true(_on_rect_edge((enemy as Node2D).global_position, spawn_view_rect, 2.0), "corner enemy spawn remains on camera view edge band")
	level.queue_free()
	await process_frame
	_report("test_last_hope_viewport_spawn_contract")

func _assert_true(value: bool, label: String) -> void:
	if not value:
		_passed = false
		push_error(label)

func _sprite_fits(sprite: Sprite2D, max_axis: float) -> bool:
	if sprite == null or sprite.texture == null:
		return false
	var visual_size := Vector2(sprite.texture.get_width(), sprite.texture.get_height()) * sprite.scale.abs()
	return visual_size.x <= max_axis and visual_size.y <= max_axis

func _sprite_world_size(sprite: Sprite2D) -> Vector2:
	if sprite == null or sprite.texture == null:
		return Vector2.ZERO
	return Vector2(sprite.texture.get_width(), sprite.texture.get_height()) * sprite.scale.abs()

func _on_rect_edge(point: Vector2, rect: Rect2, tolerance: float) -> bool:
	var right := rect.position.x + rect.size.x
	var bottom := rect.position.y + rect.size.y
	var on_left: bool = abs(point.x - rect.position.x) <= tolerance
	var on_right: bool = abs(point.x - right) <= tolerance
	var on_top: bool = abs(point.y - rect.position.y) <= tolerance
	var on_bottom: bool = abs(point.y - bottom) <= tolerance
	return on_left or on_right or on_top or on_bottom

func _camera_view_rect(camera: Camera2D, viewport_rect: Rect2, edge_margin: float) -> Rect2:
	if camera == null:
		return viewport_rect
	return Rect2(camera.global_position - viewport_rect.size * 0.5, viewport_rect.size).grow(-edge_margin)

func _report(name: String) -> void:
	if _passed:
		print("%s: PASS" % name)
		quit(0)
	else:
		print("%s: FAIL" % name)
		quit(1)
