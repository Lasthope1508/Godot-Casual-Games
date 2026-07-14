extends "res://Scripts/LastHopeOverlaySkin.gd"

@export var has_next_sector := true
@export var next_sector_id := ""
@export var needs_username := false
@export var username_overlay_key := "username"

func _ready() -> void:
	super._ready()
	_setup_username_group()
	var next_button := get_node_or_null("Dim/PanelShell/Content/Buttons/NextButton") as Button
	if next_button != null:
		next_button.text = skin.get_text("result_next_button") if skin != null else ""
		next_button.visible = has_next_sector
		next_button.pressed.connect(request_next_sector)
		skin.make_button_art_owned(next_button)
	var retry_button := get_node_or_null("Dim/PanelShell/Content/Buttons/RetryButton") as Button
	if retry_button != null:
		retry_button.text = skin.get_text("result_retry_button") if skin != null else ""
		retry_button.pressed.connect(request_retry_sector)
		skin.make_button_art_owned(retry_button)

func submit_username() -> void:
	var core: Node = skin.core if skin != null else null
	if core == null or core.profile == null:
		_show_username_error(_skin_text("username_error_profile_missing"))
		return
	var name_edit := get_node_or_null("Dim/PanelShell/Content/UsernameGroup/NameEdit") as LineEdit
	var username := name_edit.text.strip_edges() if name_edit != null else ""
	var errors: Array = core.profile.validate_username(username)
	if not errors.is_empty():
		_show_username_error(String(errors[0]))
		return
	if not core.profile.commit_username(username):
		_show_username_error(_skin_text("username_error_save_failed"))
		return
	if core.overlay_manager != null:
		core.overlay_manager.hide_overlay(username_overlay_key)
	var username_group := get_node_or_null("Dim/PanelShell/Content/UsernameGroup") as Control
	if username_group != null:
		username_group.visible = false
	needs_username = false

func request_next_sector() -> void:
	if not has_next_sector:
		return
	var level := _find_level_parent()
	if level != null and level.has_method("start_next_level"):
		level.start_next_level()

func request_retry_sector() -> void:
	var level := _find_level_parent()
	if level != null and level.has_method("restart_level"):
		level.restart_level()

func _setup_username_group() -> void:
	var username_group := get_node_or_null("Dim/PanelShell/Content/UsernameGroup") as Control
	if username_group != null:
		username_group.visible = needs_username
	var username_title := get_node_or_null("Dim/PanelShell/Content/UsernameGroup/UsernameTitle") as Label
	if username_title != null:
		username_title.text = _skin_text("username_title")
		username_title.add_theme_color_override("font_color", skin.get_color("text", Color.WHITE) if skin != null else Color.WHITE)
	var name_edit := get_node_or_null("Dim/PanelShell/Content/UsernameGroup/NameEdit") as LineEdit
	if name_edit != null:
		name_edit.placeholder_text = _skin_text("username_placeholder")
		name_edit.text_submitted.connect(func(_text: String): submit_username())
		if needs_username:
			name_edit.grab_focus()
	var error_label := get_node_or_null("Dim/PanelShell/Content/UsernameGroup/ErrorLabel") as Label
	if error_label != null:
		error_label.visible = false
		error_label.add_theme_color_override("font_color", skin.get_color("accent", Color.WHITE) if skin != null else Color.WHITE)
	var confirm_button := get_node_or_null("Dim/PanelShell/Content/UsernameGroup/ConfirmButton") as Button
	if confirm_button != null:
		confirm_button.text = _skin_text("username_confirm_button")
		confirm_button.pressed.connect(submit_username)
		if skin != null:
			skin.make_button_art_owned(confirm_button)

func _show_username_error(message: String) -> void:
	var error_label := get_node_or_null("Dim/PanelShell/Content/UsernameGroup/ErrorLabel") as Label
	if error_label == null:
		return
	error_label.text = message
	error_label.visible = true

func _skin_text(key: String) -> String:
	if skin == null:
		return ""
	return skin.get_text(key)

func _find_level_parent() -> Node:
	var current := get_parent()
	while current != null:
		if current.has_method("start_next_level") or current.has_method("restart_level"):
			return current
		current = current.get_parent()
	return null
