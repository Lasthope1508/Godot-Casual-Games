extends "res://Scripts/LastHopeOverlaySkin.gd"

@export var next_wave := 0
@export var options: Array = []

func _ready() -> void:
	super._ready()
	var title := get_node_or_null("Dim/PanelShell/Content/Title") as Label
	if title != null:
		title.text = _skin_text("upgrade_panel_title")
	var subtitle := get_node_or_null("Dim/PanelShell/Content/Subtitle") as Label
	if subtitle != null:
		subtitle.text = _skin_text("upgrade_panel_subtitle")
	_build_option_buttons()

func _build_option_buttons() -> void:
	var option_list := get_node_or_null("Dim/PanelShell/Content/Options") as VBoxContainer
	if option_list == null:
		return
	for child in option_list.get_children():
		option_list.remove_child(child)
		child.queue_free()
	for option in options:
		if not (option is Dictionary):
			continue
		var entry := Dictionary(option)
		var button := Button.new()
		button.name = "Upgrade_%s" % String(entry.get("id", ""))
		button.text = _option_text(entry)
		button.custom_minimum_size = Vector2(320.0, 48.0)
		button.pressed.connect(func(): _choose_option(String(entry.get("id", ""))))
		option_list.add_child(button)
		if skin != null:
			skin.make_button_art_owned(button)

func _choose_option(option_id: String) -> void:
	var level := _find_level_parent()
	if level != null and level.has_method("choose_upgrade"):
		level.choose_upgrade(option_id)

func _option_text(option: Dictionary) -> String:
	var label := String(option.get("label", option.get("id", "")))
	var description := String(option.get("description", ""))
	if description.is_empty():
		return label
	return "%s - %s" % [label, description]

func _skin_text(key: String) -> String:
	if skin == null:
		return ""
	return skin.get_text(key)

func _find_level_parent() -> Node:
	var current := get_parent()
	while current != null:
		if current.has_method("choose_upgrade"):
			return current
		current = current.get_parent()
	return null
