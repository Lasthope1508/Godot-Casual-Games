extends ColorRect

const LastHopeCoreBootstrapScript := preload("res://Scripts/LastHopeCoreBootstrap.gd")
const LastHopeSkinScript := preload("res://Scripts/LastHopeSkin.gd")

@export var start_route_key := "game"
@export_file("*.tres") var core_config_path := "res://Resources/Data/last_hope_game_core_config.tres"

var bootstrap: Node
var skin: RefCounted

func _ready() -> void:
	bootstrap = LastHopeCoreBootstrapScript.new()
	add_child(bootstrap)
	bootstrap.configure(core_config_path)
	skin = LastHopeSkinScript.new()
	skin.configure(bootstrap.core)
	_apply_skin()
	var start_button := get_node_or_null("Center/Stack/StartButtonOwner/Start")
	if start_button == null:
		start_button = get_node_or_null("Center/Stack/Start")
	if start_button != null and start_button.has_signal("pressed"):
		skin.make_button_art_owned(start_button)
		start_button.pressed.connect(_on_start_pressed)

func _on_start_pressed() -> void:
	if bootstrap == null or bootstrap.core == null:
		return
	bootstrap.core.scene_router.change_scene(start_route_key)

func _apply_skin() -> void:
	if skin == null:
		return
	skin.apply_texture_rect(get_node_or_null("TitleBackground") as TextureRect, "title_background")
	skin.apply_texture_rect(get_node_or_null("Center/Stack/LogoMark") as TextureRect, "logo_mark")
	skin.apply_texture_rect(get_node_or_null("Center/Stack/StartButtonOwner/ButtonFrame") as TextureRect, "button_shell")
