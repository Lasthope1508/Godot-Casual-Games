class_name LastHopeSkin
extends RefCounted

var core: Node

func configure(core_node: Node) -> void:
	core = core_node

func get_asset_path(key: String) -> String:
	if core == null or core.theme_manager == null:
		return ""
	return core.theme_manager.get_asset_path(key)

func get_texture(key: String) -> Texture2D:
	var path := get_asset_path(key)
	if path.is_empty():
		return null
	return load(path) as Texture2D

func get_color(key: String, fallback: Color = Color.WHITE) -> Color:
	if core == null or core.theme_manager == null:
		return fallback
	return core.theme_manager.get_color(key, fallback)

func get_metric(key: String, fallback: Variant = null) -> Variant:
	if core == null or core.theme_manager == null:
		return fallback
	return core.theme_manager.get_metric(key, fallback)

func get_text(key: String) -> String:
	return String(get_metric(key, ""))

func apply_texture_rect(rect: TextureRect, key: String) -> void:
	if rect == null:
		return
	rect.texture = get_texture(key)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE

func apply_fullscreen_texture_rect(rect: TextureRect, key: String) -> void:
	apply_texture_rect(rect, key)
	if rect == null:
		return
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.offset_left = 0.0
	rect.offset_top = 0.0
	rect.offset_right = 0.0
	rect.offset_bottom = 0.0
	var viewport := rect.get_viewport()
	if viewport != null:
		rect.size = viewport.get_visible_rect().size

func apply_fullscreen_sprite(sprite: Sprite2D, key: String) -> void:
	if sprite == null:
		return
	sprite.texture = get_texture(key)
	sprite.centered = false
	sprite.position = Vector2.ZERO
	if sprite.texture == null:
		return
	var viewport := sprite.get_viewport()
	if viewport == null:
		return
	var viewport_size := viewport.get_visible_rect().size
	var texture_size := Vector2(sprite.texture.get_width(), sprite.texture.get_height())
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var cover_scale: float = max(viewport_size.x / texture_size.x, viewport_size.y / texture_size.y)
	sprite.scale = Vector2(cover_scale, cover_scale)

func apply_world_sprite(sprite: Sprite2D, key: String, world_rect: Rect2) -> void:
	if sprite == null:
		return
	sprite.texture = get_texture(key)
	sprite.centered = false
	sprite.position = world_rect.position
	if sprite.texture == null:
		return
	var texture_size := Vector2(sprite.texture.get_width(), sprite.texture.get_height())
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	sprite.scale = Vector2(world_rect.size.x / texture_size.x, world_rect.size.y / texture_size.y)

func make_button_art_owned(button: Button) -> void:
	if button == null:
		return
	var empty := StyleBoxEmpty.new()
	button.add_theme_stylebox_override("normal", empty)
	button.add_theme_stylebox_override("hover", empty)
	button.add_theme_stylebox_override("pressed", empty)
	button.add_theme_stylebox_override("focus", empty)
	button.add_theme_color_override("font_color", get_color("text", Color.WHITE))
	button.add_theme_color_override("font_hover_color", get_color("accent", Color.WHITE))
	button.add_theme_color_override("font_pressed_color", get_color("accent", Color.WHITE))
