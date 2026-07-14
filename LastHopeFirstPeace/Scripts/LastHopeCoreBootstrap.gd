class_name LastHopeCoreBootstrap
extends Node

const GameCoreScript := preload("res://addons/shinokute_game_core/core/game_core.gd")
const LastHopeRulesScript := preload("res://Scripts/LastHopeRules.gd")

var core: Node

func configure(config_path: String = "res://Resources/Data/last_hope_game_core_config.tres", save_path: String = "user://last_hope_first_peace.cfg") -> int:
	var config: Resource = load(config_path)
	if config == null:
		return ERR_CANT_OPEN
	if core != null:
		core.queue_free()
	core = GameCoreScript.new()
	add_child(core)
	core.configure(config, save_path)
	var rules_adapter: Node = LastHopeRulesScript.new()
	core.add_child(rules_adapter)
	core.configure_rules_adapter(rules_adapter)
	return OK
