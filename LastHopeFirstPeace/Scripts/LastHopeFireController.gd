class_name LastHopeFireController
extends RefCounted

const FIRE_MODE_AUTO_TARGET := "auto_target"
const FIRE_MODE_MANUAL_HOLD := "manual_hold"

func should_fire(fire_mode: String, fire_timer: float, enemy_container: Node, manual_pressed: bool) -> bool:
	if fire_timer > 0.0:
		return false
	if fire_mode == FIRE_MODE_AUTO_TARGET:
		return _has_target(enemy_container)
	return manual_pressed

func _has_target(enemy_container: Node) -> bool:
	if enemy_container == null:
		return false
	for child in enemy_container.get_children():
		if child is Node2D:
			return true
	return false
