class_name LastHopeProjectileRuntime
extends RefCounted

func configure_projectile(projectile: Node, archetype: Dictionary) -> void:
	if projectile == null:
		return
	var pierce := int(archetype.get("pierce", 0))
	projectile.set_meta("pierce", pierce)
	projectile.set_meta("pierce_remaining", pierce)
	projectile.set_meta("hit_enemy_ids", [])

func should_return_after_hit(projectile: Node, enemy: Node) -> bool:
	if projectile == null:
		return true
	if enemy != null:
		var enemy_id := int(enemy.get_meta("enemy_id", enemy.get_instance_id()))
		var hit_ids: Array = Array(projectile.get_meta("hit_enemy_ids", []))
		if hit_ids.has(enemy_id):
			return false
		hit_ids.append(enemy_id)
		projectile.set_meta("hit_enemy_ids", hit_ids)
	var remaining := int(projectile.get_meta("pierce_remaining", 0))
	if remaining <= 0:
		return true
	projectile.set_meta("pierce_remaining", remaining - 1)
	return false
