class_name LastHopeUpgradeCatalog
extends RefCounted

const DefinitionResolverScript := preload("res://addons/shinokute_game_core/runtime/definition_resolver.gd")
const LimitedCounterScript := preload("res://addons/shinokute_game_core/runtime/limited_counter.gd")

var _upgrade_pool: Array = []
var _definition_resolver
var _definition_resolver_script: Script
var _limited_counter
var _limited_counter_script: Script
var _weighted_picker_script: Script

func configure(
	runtime_ssot: Dictionary,
	weighted_picker_script: Script = null,
	definition_resolver_script: Script = null,
	limited_counter_script: Script = null
) -> void:
	_weighted_picker_script = weighted_picker_script
	var definitions: Array = []
	for item in Array(runtime_ssot.get("character_updates", [])):
		if item is Dictionary:
			definitions.append(_normalize_upgrade(Dictionary(item)))
	var pool_refs: Array = []
	for item in Array(runtime_ssot.get("upgrade_pool", [])):
		if item is Dictionary:
			pool_refs.append(Dictionary(item).duplicate(true))
	_definition_resolver_script = definition_resolver_script if definition_resolver_script != null else DefinitionResolverScript
	_definition_resolver = _definition_resolver_script.new()
	_definition_resolver.configure(definitions, pool_refs, weighted_picker_script)
	_upgrade_pool = []
	for entry in _definition_resolver.resolved_entries():
		if entry is Dictionary:
			_upgrade_pool.append(_normalize_upgrade(Dictionary(entry)))
	_limited_counter_script = limited_counter_script if limited_counter_script != null else LimitedCounterScript
	_limited_counter = _limited_counter_script.new()
	_limited_counter.configure(definitions, Dictionary(runtime_ssot.get("upgrade_counts", {})))

func upgrade_pool() -> Array:
	return _available_pool()

func pick_options(count: int = 3, rolls: Array = []) -> Array:
	var selected: Array = []
	if _definition_resolver == null:
		return selected
	var available := _available_pool()
	if available.is_empty():
		return selected
	for entry in _pick_unique_from_entries(available, count, rolls):
		if entry is Dictionary:
			selected.append(_normalize_upgrade(Dictionary(entry)))
	return selected

func record_selection(upgrade_id: String) -> bool:
	if _limited_counter == null:
		return false
	return _limited_counter.consume(upgrade_id)

func upgrade_counts() -> Dictionary:
	if _limited_counter == null:
		return {}
	return _limited_counter.counts()

func validation_errors() -> Array:
	if _definition_resolver == null:
		return []
	return _definition_resolver.validation_errors()

func missing_refs() -> Array:
	if _definition_resolver == null:
		return []
	return _definition_resolver.missing_refs()

func _available_pool() -> Array:
	if _limited_counter == null:
		return _upgrade_pool.duplicate(true)
	return _limited_counter.filter_entries(_upgrade_pool)

func _pick_unique_from_entries(entries: Array, count: int, rolls: Array = []) -> Array:
	var remaining := entries.duplicate(true)
	var selected: Array = []
	var option_count: int = int(min(max(0, count), remaining.size()))
	for i in range(option_count):
		var picked := _pick_one(remaining, _roll_at(rolls, i))
		if picked.is_empty():
			break
		selected.append(picked.duplicate(true))
		remaining = _without_id(remaining, String(picked.get("id", "")))
	return selected

func _pick_one(entries: Array, roll: float = -1.0) -> Dictionary:
	if entries.is_empty():
		return {}
	if _weighted_picker_script == null:
		return Dictionary(entries[0]).duplicate(true)
	var picker = _weighted_picker_script.new()
	picker.configure(entries)
	return picker.pick(roll).duplicate(true)

func _without_id(entries: Array, id: String) -> Array:
	var filtered: Array = []
	for item in entries:
		var entry := Dictionary(item)
		if String(entry.get("id", "")) != id:
			filtered.append(entry)
	return filtered

func _roll_at(rolls: Array, index: int) -> float:
	if index >= 0 and index < rolls.size():
		return float(rolls[index])
	return -1.0

func _normalize_upgrade(raw: Dictionary) -> Dictionary:
	return {
		"id": String(raw.get("id", "")),
		"weight": float(raw.get("weight", 1.0)),
		"max_quantity": int(raw.get("max_quantity", 1)),
		"target_key": String(raw.get("target_key", "")),
		"operation": String(raw.get("operation", "")),
		"value": raw.get("value", null),
		"label": String(raw.get("label", raw.get("id", ""))),
		"description": String(raw.get("description", "")),
		"effect": String(raw.get("effect", ""))
	}
