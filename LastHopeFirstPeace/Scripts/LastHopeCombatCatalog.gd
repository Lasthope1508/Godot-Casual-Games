class_name LastHopeCombatCatalog
extends RefCounted

var _enemy_archetypes: Array = []
var _projectile_archetypes: Array = []
var _default_projectile_id := ""

func configure(runtime_ssot: Dictionary) -> void:
	_enemy_archetypes = []
	for item in Array(runtime_ssot.get("enemy_archetypes", [])):
		if item is Dictionary:
			_enemy_archetypes.append(_normalize_enemy_archetype(Dictionary(item)))
	_projectile_archetypes = []
	for item in Array(runtime_ssot.get("projectile_archetypes", [])):
		if item is Dictionary:
			_projectile_archetypes.append(_normalize_projectile_archetype(Dictionary(item)))
	_default_projectile_id = String(runtime_ssot.get("default_projectile_id", ""))
	if _default_projectile_id.is_empty() and not _projectile_archetypes.is_empty():
		_default_projectile_id = String(Dictionary(_projectile_archetypes[0]).get("id", ""))

func enemy_archetypes() -> Array:
	return _enemy_archetypes.duplicate(true)

func projectile_archetypes() -> Array:
	return _projectile_archetypes.duplicate(true)

func enemy_archetype_for_wave(wave_index: int) -> Dictionary:
	if _enemy_archetypes.is_empty():
		return {}
	var eligible: Array = []
	for archetype in _enemy_archetypes:
		var entry := Dictionary(archetype)
		if int(entry.get("first_wave", 1)) <= wave_index:
			eligible.append(entry)
	if eligible.is_empty():
		return Dictionary(_enemy_archetypes[0]).duplicate(true)
	var selected_index := int(max(0, wave_index - 1)) % eligible.size()
	return Dictionary(eligible[selected_index]).duplicate(true)

func projectile_archetype(projectile_id: String = "") -> Dictionary:
	if _projectile_archetypes.is_empty():
		return {}
	var requested_id := projectile_id
	if requested_id.is_empty():
		requested_id = _default_projectile_id
	for archetype in _projectile_archetypes:
		var entry := Dictionary(archetype)
		if String(entry.get("id", "")) == requested_id:
			return entry.duplicate(true)
	return Dictionary(_projectile_archetypes[0]).duplicate(true)

func _normalize_enemy_archetype(raw: Dictionary) -> Dictionary:
	return {
		"id": String(raw.get("id", "drone")),
		"role": String(raw.get("role", "chaser")),
		"texture_key": String(raw.get("texture_key", "enemy_drone")),
		"visual_metric_key": String(raw.get("visual_metric_key", "enemy_drone_visual_size")),
		"tint_color_key": String(raw.get("tint_color_key", "")),
		"hp_multiplier": float(raw.get("hp_multiplier", 1.0)),
		"speed_multiplier": float(raw.get("speed_multiplier", 1.0)),
		"score": int(raw.get("score", 10)),
		"weight": float(raw.get("weight", 1.0)),
		"first_wave": int(raw.get("first_wave", 1)),
		"behavior_tags": Array(raw.get("behavior_tags", []))
	}

func _normalize_projectile_archetype(raw: Dictionary) -> Dictionary:
	return {
		"id": String(raw.get("id", "signal_bolt")),
		"texture_key": String(raw.get("texture_key", "bullet_projectile")),
		"visual_metric_key": String(raw.get("visual_metric_key", "bullet_projectile_visual_size")),
		"targeting_mode": String(raw.get("targeting_mode", "aim_direction")),
		"speed_multiplier": float(raw.get("speed_multiplier", 1.0)),
		"damage_multiplier": float(raw.get("damage_multiplier", 1.0)),
		"range_multiplier": float(raw.get("range_multiplier", 1.0)),
		"cooldown_multiplier": float(raw.get("cooldown_multiplier", 1.0)),
		"spawn_offset_multiplier": float(raw.get("spawn_offset_multiplier", 1.0)),
		"pierce": int(raw.get("pierce", 0)),
		"behavior_tags": Array(raw.get("behavior_tags", []))
	}
