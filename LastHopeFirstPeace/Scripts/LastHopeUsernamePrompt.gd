extends CanvasLayer

const LastHopeCoreBootstrapScript := preload("res://Scripts/LastHopeCoreBootstrap.gd")
const LastHopeSkinScript := preload("res://Scripts/LastHopeSkin.gd")

@export var overlay_key := "username"

var core: Node
var bootstrap: Node
var skin: RefCounted

func configure(core_node: Node) -> void:
	core = core_node

func _ready() -> void:
	if core == null:
		core = _find_parent_core()
	if core == null:
		bootstrap = LastHopeCoreBootstrapScript.new()
		add_child(bootstrap)
		bootstrap.configure()
		core = bootstrap.core
	skin = LastHopeSkinScript.new()
	skin.configure(core)
	_apply_skin()
	var confirm_button := get_node_or_null("Dim/PanelShell/Content/Buttons/ConfirmButton") as Button
	if confirm_button != null:
		confirm_button.pressed.connect(submit_username)
	var skip_button := get_node_or_null("Dim/PanelShell/Content/Buttons/SkipButton") as Button
	if skip_button != null:
		skip_button.pressed.connect(skip_username)
		skip_button.visible = core != null and core.profile != null and core.profile.config != null and bool(core.profile.config.get("allow_skip_username"))
	var name_edit := get_node_or_null("Dim/PanelShell/Content/NameEdit") as LineEdit
	if name_edit != null:
		name_edit.text_submitted.connect(func(_text: String): submit_username())
		name_edit.grab_focus()

func submit_username() -> void:
	if core == null or core.profile == null:
		_show_error(_skin_text("username_error_profile_missing"))
		return
	var name_edit := get_node_or_null("Dim/PanelShell/Content/NameEdit") as LineEdit
	var username := name_edit.text.strip_edges() if name_edit != null else ""
	var errors: Array = core.profile.validate_username(username)
	if not errors.is_empty():
		_show_error(String(errors[0]))
		return
	if core.profile.commit_username(username):
		_close_overlay()
	else:
		_show_error(_skin_text("username_error_save_failed"))

func skip_username() -> void:
	if core == null or core.profile == null or not core.profile.skip_username():
		_show_error(_skin_text("username_error_skip_unavailable"))
		return
	_close_overlay()

func _apply_skin() -> void:
	if skin == null:
		return
	var panel := get_node_or_null("Dim/PanelShell") as TextureRect
	skin.apply_texture_rect(panel, "panel_shell")
	_fit_panel(panel)
	var title := get_node_or_null("Dim/PanelShell/Content/Title") as Label
	if title != null:
		title.text = _skin_text("username_title")
		title.add_theme_color_override("font_color", skin.get_color("text", Color.WHITE))
	var name_edit := get_node_or_null("Dim/PanelShell/Content/NameEdit") as LineEdit
	if name_edit != null:
		name_edit.placeholder_text = _skin_text("username_placeholder")
	var error_label := get_node_or_null("Dim/PanelShell/Content/ErrorLabel") as Label
	if error_label != null:
		error_label.add_theme_color_override("font_color", skin.get_color("accent", Color.WHITE))
	var skip_button := get_node_or_null("Dim/PanelShell/Content/Buttons/SkipButton") as Button
	if skip_button != null:
		skip_button.text = _skin_text("username_skip_button")
		skin.make_button_art_owned(skip_button)
	var confirm_button := get_node_or_null("Dim/PanelShell/Content/Buttons/ConfirmButton") as Button
	if confirm_button != null:
		confirm_button.text = _skin_text("username_confirm_button")
		skin.make_button_art_owned(confirm_button)

func _fit_panel(panel: TextureRect) -> void:
	if panel == null or skin == null:
		return
	var owner_rect = skin.get_metric("username_panel_owner_rect", skin.get_metric("popup_panel_owner_rect", Vector4(0, 0, 420, 280)))
	var margin: float = float(skin.get_metric("popup_panel_viewport_margin", 24.0))
	var desired_size := Vector2(420.0, 280.0)
	if owner_rect is Vector4:
		desired_size = Vector2(max(1.0, owner_rect.z), max(1.0, owner_rect.w))
	var viewport_size := panel.get_viewport_rect().size
	var fitted_size := Vector2(
		min(desired_size.x, max(1.0, viewport_size.x - margin * 2.0)),
		min(desired_size.y, max(1.0, viewport_size.y - margin * 2.0))
	)
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -fitted_size.x * 0.5
	panel.offset_top = -fitted_size.y * 0.5
	panel.offset_right = fitted_size.x * 0.5
	panel.offset_bottom = fitted_size.y * 0.5

func _show_error(message: String) -> void:
	var error_label := get_node_or_null("Dim/PanelShell/Content/ErrorLabel") as Label
	if error_label == null:
		return
	error_label.text = message
	error_label.visible = true

func _close_overlay() -> void:
	if core != null and core.overlay_manager != null:
		core.overlay_manager.hide_overlay(overlay_key)
	queue_free()

func _skin_text(key: String) -> String:
	if skin == null:
		return ""
	return skin.get_text(key)

func _find_parent_core() -> Node:
	var current := get_parent()
	while current != null:
		var parent_bootstrap = current.get("bootstrap")
		if parent_bootstrap != null and parent_bootstrap.get("core") != null:
			return parent_bootstrap.get("core")
		current = current.get_parent()
	return null
