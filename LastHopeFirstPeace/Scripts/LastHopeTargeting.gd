class_name LastHopeTargeting
extends RefCounted

func resolve_direction(origin: Vector2, requested_direction: Vector2, enemy_container: Node, targeting_mode: String) -> Vector2:
	var fallback := requested_direction.normalized()
	if fallback == Vector2.ZERO:
		fallback = Vector2.RIGHT
	if targeting_mode != "nearest_enemy":
		return fallback
	var nearest := _nearest_enemy(origin, enemy_container)
	if nearest == null:
		return fallback
	var direction := (nearest.global_position - origin).normalized()
	return fallback if direction == Vector2.ZERO else direction

func _nearest_enemy(origin: Vector2, enemy_container: Node) -> Node2D:
	if enemy_container == null:
		return null
	var best: Node2D = null
	var best_distance := INF
	for child in enemy_container.get_children():
		if not (child is Node2D):
			continue
		var distance := origin.distance_squared_to((child as Node2D).global_position)
		if distance < best_distance:
			best_distance = distance
			best = child as Node2D
	return best
