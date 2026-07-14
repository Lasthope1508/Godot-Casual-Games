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

func enemy_archetype_for_wave(wave_index: int, archetypes: Array, fallback: Dictionary = {}, roll: float = -1.0) -> Dictionary:
	var by_id := {}
	for item in archetypes:
		if item is Dictionary:
			var archetype := Dictionary(item)
			by_id[String(archetype.get("id", ""))] = archetype
	var entries := _enemy_weight_entries_for_wave(wave_index)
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
