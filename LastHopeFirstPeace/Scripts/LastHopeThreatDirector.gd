class_name LastHopeThreatDirector
extends RefCounted

var _runtime_ssot: Dictionary = {}
var _weighted_picker_script: Script

func configure(runtime_ssot: Dictionary, weighted_picker_script: Script = null) -> void:
	_runtime_ssot = runtime_ssot.duplicate(true)
	_weighted_picker_script = weighted_picker_script

func spawn_batch_for_wave(wave_index: int, fallback: int) -> int:
	var schedule := _schedule_for_wave(wave_index)
	return int(max(0, int(schedule.get("spawn_batch", fallback))))

func spawn_interval_ms_for_wave(wave_index: int, fallback: int) -> int:
	var schedule := _schedule_for_wave(wave_index)
	return int(max(0, int(schedule.get("spawn_interval_ms", fallback))))

func spawn_radius_multiplier_for_wave(wave_index: int, fallback: float) -> float:
	var schedule := _schedule_for_wave(wave_index)
	return float(max(0.0, float(schedule.get("spawn_radius_multiplier", fallback))))

func enemy_archetype_for_wave(wave_index: int, archetypes: Array, fallback: Dictionary = {}, roll: float = -1.0, active_enemy_counts: Dictionary = {}) -> Dictionary:
	var by_id := {}
	for item in archetypes:
		if item is Dictionary:
			var archetype := Dictionary(item)
			by_id[String(archetype.get("id", ""))] = archetype
	var entries := _limited_enemy_weight_entries_for_wave(wave_index, by_id, active_enemy_counts)
	if entries.is_empty() or _weighted_picker_script == null:
		return fallback.duplicate(true)
	var picker = _weighted_picker_script.new()
	picker.configure(entries)
	var selected: Dictionary = picker.pick(roll)
	var selected_id := String(selected.get("id", ""))
	if by_id.has(selected_id):
		return Dictionary(by_id[selected_id]).duplicate(true)
	return fallback.duplicate(true)

func _schedule_for_wave(wave_index: int) -> Dictionary:
	var selected: Dictionary = {}
	for item in Array(_runtime_ssot.get("threat_schedule", [])):
		if not (item is Dictionary):
			continue
		var entry := Dictionary(item)
		if int(entry.get("wave", 1)) <= wave_index:
			selected = entry
	return selected.duplicate(true)

func _enemy_weight_entries_for_wave(wave_index: int) -> Array:
	var schedule := _schedule_for_wave(wave_index)
	var entries: Array = Array(schedule.get("enemy_weights", []))
	if entries.is_empty():
		entries = Array(_runtime_ssot.get("enemy_weights", []))
	return entries.duplicate(true)

func _limited_enemy_weight_entries_for_wave(wave_index: int, archetypes_by_id: Dictionary, active_enemy_counts: Dictionary) -> Array:
	var schedule := _schedule_for_wave(wave_index)
	var entries := _enemy_weight_entries_for_wave(wave_index)
	if active_enemy_counts.is_empty():
		return entries
	var filtered: Array = []
	for entry_item in entries:
		if not (entry_item is Dictionary):
			continue
		var entry := Dictionary(entry_item)
		var id := String(entry.get("id", ""))
		if not archetypes_by_id.has(id):
			continue
		if _archetype_blocked_by_limits(Dictionary(archetypes_by_id[id]), schedule, active_enemy_counts):
			continue
		filtered.append(entry)
	return filtered

func _archetype_blocked_by_limits(archetype: Dictionary, schedule: Dictionary, active_enemy_counts: Dictionary) -> bool:
	var role := String(archetype.get("role", ""))
	var id := String(archetype.get("id", ""))
	if _limit_blocks("role", role, Array(schedule.get("role_limits", [])), _count_for(active_enemy_counts, "roles", role)):
		return true
	if _limit_blocks("id", id, Array(schedule.get("archetype_limits", [])), _count_for(active_enemy_counts, "archetypes", id)):
		return true
	return false

func _limit_blocks(key_name: String, key_value: String, limit_entries: Array, active_count: int) -> bool:
	if key_value.is_empty():
		return false
	for item in limit_entries:
		if not (item is Dictionary):
			continue
		var limit := Dictionary(item)
		if String(limit.get(key_name, "")) != key_value:
			continue
		var max_alive := int(limit.get("max_alive", -1))
		if max_alive >= 0 and active_count >= max_alive:
			return true
	return false

func _count_for(active_enemy_counts: Dictionary, group_key: String, item_key: String) -> int:
	if item_key.is_empty():
		return 0
	var group: Dictionary = Dictionary(active_enemy_counts.get(group_key, {}))
	return int(group.get(item_key, 0))
