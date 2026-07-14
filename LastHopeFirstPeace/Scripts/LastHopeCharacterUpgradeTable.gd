class_name LastHopeCharacterUpgradeTable
extends Resource

@export var character_updates: Array = []

func definitions() -> Array:
	var normalized: Array = []
	for item in character_updates:
		if item is Dictionary:
			normalized.append(_normalize_definition(Dictionary(item)))
	return normalized

func definition_for_id(upgrade_id: String) -> Dictionary:
	for item in definitions():
		var entry := Dictionary(item)
		if String(entry.get("id", "")) == upgrade_id:
			return entry.duplicate(true)
	return {}

func _normalize_definition(raw: Dictionary) -> Dictionary:
	return {
		"id": String(raw.get("id", "")),
		"effect": String(raw.get("effect", "")),
		"target_key": String(raw.get("target_key", "")),
		"operation": String(raw.get("operation", "")),
		"value": raw.get("value", null),
		"max_quantity": int(raw.get("max_quantity", 1)),
		"label": String(raw.get("label", raw.get("id", ""))),
		"description": String(raw.get("description", "")),
		"tags": Array(raw.get("tags", []))
	}
