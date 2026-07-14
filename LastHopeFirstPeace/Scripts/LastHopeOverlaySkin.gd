extends CanvasLayer

const LastHopeCoreBootstrapScript := preload("res://Scripts/LastHopeCoreBootstrap.gd")
const LastHopeSkinScript := preload("res://Scripts/LastHopeSkin.gd")

@export var panel_title := ""
@export var panel_subtitle := ""

var bootstrap: Node
var skin: RefCounted

func _ready() -> void:
	var shared_core := _find_parent_core()
	if shared_core == null:
		bootstrap = LastHopeCoreBootstrapScript.new()
		add_child(bootstrap)
		bootstrap.configure()
		shared_core = bootstrap.core
	skin = LastHopeSkinScript.new()
	skin.configure(shared_core)
	_apply_skin()

func _find_parent_core() -> Node:
	var current := get_parent()
	while current != null:
		var parent_bootstrap = current.get("bootstrap")
		if parent_bootstrap != null and parent_bootstrap.get("core") != null:
			return parent_bootstrap.get("core")
		current = current.get_parent()
	return null

func _apply_skin() -> void:
	if skin == null:
		return
	var panel := get_node_or_null("Dim/PanelShell") as TextureRect
	skin.apply_texture_rect(panel, "panel_shell")
	_fit_panel(panel)
	var title := get_node_or_null("Dim/PanelShell/Content/Title") as Label
	if title != null:
		title.text = panel_title
		title.add_theme_color_override("font_color", skin.get_color("text", Color.WHITE))
	var subtitle := get_node_or_null("Dim/PanelShell/Content/Subtitle") as Label
	if subtitle != null:
		subtitle.text = panel_subtitle
		subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		subtitle.add_theme_color_override("font_color", skin.get_color("signal", Color.WHITE))

func _fit_panel(panel: TextureRect) -> void:
	if panel == null:
		return
	var owner_rect = skin.get_metric("popup_panel_owner_rect", Vector4(0, 0, 420, 280))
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
