extends SceneTree

const OUT_DIR := "res://docs/screenshots/ruined_signal"

var captures := [
	{
		"name": "title",
		"scene": "res://Scenes/Main/LastHopeTitle.tscn",
		"sizes": {"desktop": Vector2i(1280, 720), "mobile": Vector2i(390, 844)}
	},
	{
		"name": "gameplay",
		"scene": "res://Scenes/Gameplay/LastHopeLevel01.tscn",
		"sizes": {"desktop": Vector2i(1280, 720), "mobile": Vector2i(390, 844)}
	},
	{
		"name": "pause_overlay",
		"scene": "res://Scenes/Overlays/PauseOverlay.tscn",
		"sizes": {"desktop": Vector2i(1280, 720), "mobile": Vector2i(390, 844)}
	},
	{
		"name": "settings_overlay",
		"scene": "res://Scenes/Overlays/SettingsOverlay.tscn",
		"sizes": {"desktop": Vector2i(1280, 720), "mobile": Vector2i(390, 844)}
	},
	{
		"name": "result_overlay",
		"scene": "res://Scenes/Overlays/ResultOverlay.tscn",
		"sizes": {"desktop": Vector2i(1280, 720), "mobile": Vector2i(390, 844)}
	},
	{
		"name": "result_username_overlay",
		"scene": "res://Scenes/Overlays/ResultOverlay.tscn",
		"properties": {
			"panel_title": "SECTOR CLEAR",
			"panel_subtitle": "Hope signal stabilized.",
			"needs_username": true,
			"has_next_sector": true
		},
		"sizes": {"desktop": Vector2i(1280, 720), "mobile": Vector2i(390, 844)}
	},
	{
		"name": "leaderboard_overlay",
		"scene": "res://Scenes/Overlays/LeaderboardOverlay.tscn",
		"sizes": {"desktop": Vector2i(1280, 720), "mobile": Vector2i(390, 844)}
	}
]

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	for capture in captures:
		for label in capture["sizes"].keys():
			await _capture_scene(String(capture["scene"]), String(capture["name"]), String(label), capture["sizes"][label], Dictionary(capture.get("properties", {})))
	quit(0)

func _capture_scene(scene_path: String, capture_name: String, size_label: String, viewport_size: Vector2i, properties: Dictionary = {}) -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = viewport_size
	root.size = viewport_size
	DisplayServer.window_set_size(viewport_size)
	await process_frame
	await process_frame
	var background: ColorRect = null
	if capture_name.ends_with("_overlay"):
		background = ColorRect.new()
		background.name = "CaptureBackdrop"
		background.color = Color(0.027451, 0.062745, 0.05098, 1)
		background.set_anchors_preset(Control.PRESET_FULL_RECT)
		root.add_child(background)
	var packed := load(scene_path) as PackedScene
	if packed == null:
		push_error("Missing capture scene: %s" % scene_path)
		if background != null:
			background.queue_free()
		return
	var instance := packed.instantiate()
	for property_key in properties.keys():
		if instance.get(String(property_key)) != null:
			instance.set(String(property_key), properties[property_key])
	root.add_child(instance)
	await process_frame
	await process_frame
	await process_frame
	var image := root.get_texture().get_image()
	var out_path := "%s/%s_%s.png" % [OUT_DIR, capture_name, size_label]
	var err := image.save_png(out_path)
	if err != OK:
		push_error("Could not save screenshot %s: %s" % [out_path, err])
	else:
		print("CAPTURED %s" % out_path)
	instance.queue_free()
	if background != null:
		background.queue_free()
	await process_frame
