extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"
const UPGRADE_SCRIPT := "res://Scripts/LastHopeUpgradeCatalog.gd"
const CHARACTER_UPGRADE_TABLE_PATH := "res://Resources/Data/Progression/last_hope_character_upgrade_table.tres"
const WEIGHTED_PICKER_SCRIPT := "res://addons/shinokute_game_core/runtime/weighted_picker.gd"
const DEFINITION_RESOLVER_SCRIPT := "res://addons/shinokute_game_core/runtime/definition_resolver.gd"
const LIMITED_COUNTER_SCRIPT := "res://addons/shinokute_game_core/runtime/limited_counter.gd"
const RUN_CONTEXT_SCRIPT := "res://addons/shinokute_game_core/runtime/run_context.gd"
const RESKIN_CHECKLIST_PATH := "res://docs/reskin_checklist.md"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var checklist := FileAccess.get_file_as_string(RESKIN_CHECKLIST_PATH)
	_assert_true(checklist.contains("Upgrade Resolver Responsibility Split"), "checklist documents upgrade resolver responsibility split")
	_assert_true(checklist.contains("Core resolver owns generic id merge, missing-ref reporting, duplicate-id validation, and weighted unique selection."), "checklist keeps resolver role core-generic")
	_assert_true(checklist.contains("Last Hope game owns character update ids, target keys, operations, values, quantity caps, and stat application."), "checklist keeps upgrade semantics game-owned")
	_assert_true(checklist.contains("Upgrade overlay/function skin owns labels, descriptions, option buttons, panel art, and text fit."), "checklist keeps upgrade presentation UI-owned")
	var upgrade_script := load(UPGRADE_SCRIPT) as Script
	_assert_true(upgrade_script != null, "upgrade catalog script exists")
	var weighted_picker_script := load(WEIGHTED_PICKER_SCRIPT) as Script
	_assert_true(weighted_picker_script != null, "weighted picker script exists")
	var definition_resolver_script := load(DEFINITION_RESOLVER_SCRIPT) as Script
	_assert_true(definition_resolver_script != null, "definition resolver script exists")
	var limited_counter_script := load(LIMITED_COUNTER_SCRIPT) as Script
	_assert_true(limited_counter_script != null, "limited counter script exists")
	var run_context_script := load(RUN_CONTEXT_SCRIPT) as Script
	_assert_true(run_context_script != null, "run context script exists")
	if upgrade_script == null or weighted_picker_script == null or definition_resolver_script == null or limited_counter_script == null or run_context_script == null:
		_report("test_last_hope_upgrade_contract")
		return

	var catalog = upgrade_script.new()
	_assert_true(catalog.has_method("configure"), "upgrade catalog configures from runtime ssot")
	_assert_true(catalog.has_method("pick_options"), "upgrade catalog selects weighted options")
	var character_upgrade_table := load(CHARACTER_UPGRADE_TABLE_PATH)
	_assert_true(character_upgrade_table != null, "character upgrade table ssot resource exists")
	if character_upgrade_table != null:
		_assert_true(Array(character_upgrade_table.get("character_updates")).size() >= 3, "character upgrade table owns canonical update definitions")
		_assert_true(character_upgrade_table.has_method("definition_for_id"), "character upgrade table resolves definition by id")
		var signal_focus: Dictionary = character_upgrade_table.definition_for_id("signal_focus")
		_assert_eq(String(signal_focus.get("target_key", "")), "fire_cooldown", "character table owns signal focus target key")
		_assert_eq(String(signal_focus.get("operation", "")), "multiply", "character table owns signal focus operation")
	catalog.configure({
		"character_updates": Array(character_upgrade_table.get("character_updates")) if character_upgrade_table != null else [],
		"upgrade_pool": [
			{"id": "signal_focus", "weight": 10},
			{"id": "runner_boots", "weight": 6}
		]
	}, weighted_picker_script, definition_resolver_script, limited_counter_script)
	var options: Array = catalog.pick_options(2, [0.99, 0.0])
	_assert_eq(options.size(), 2, "upgrade catalog returns requested unique options")
	if options.size() == 2:
		_assert_eq(String(Dictionary(options[0]).get("id", "")), "runner_boots", "weighted roll can select runner boots")
		_assert_eq(String(Dictionary(options[1]).get("id", "")), "signal_focus", "weighted roll then selects remaining option")
	var capped_catalog = upgrade_script.new()
	capped_catalog.configure({
		"character_updates": [
			{"id": "rare", "target_key": "player_speed", "operation": "add", "value": 1, "max_quantity": 1},
			{"id": "common", "target_key": "player_speed", "operation": "add", "value": 1, "max_quantity": 2}
		],
		"upgrade_pool": [
			{"id": "rare", "weight": 10},
			{"id": "common", "weight": 1}
		]
	}, weighted_picker_script, definition_resolver_script, limited_counter_script)
	_assert_eq(String(Dictionary(capped_catalog.pick_options(1, [0.0])[0]).get("id", "")), "rare", "cap test starts with rare option")
	_assert_true(capped_catalog.record_selection("rare"), "upgrade catalog records chosen upgrade")
	var after_cap: Array = capped_catalog.pick_options(2, [0.0, 0.0])
	_assert_eq(after_cap.size(), 1, "upgrade catalog removes capped options from future picks")
	if after_cap.size() == 1:
		_assert_eq(String(Dictionary(after_cap[0]).get("id", "")), "common", "upgrade catalog keeps uncapped remaining options")

	var packed := load(LEVEL_PATH) as PackedScene
	_assert_true(packed != null, "level scene loads")
	if packed == null:
		_report("test_last_hope_upgrade_contract")
		return

	var level := packed.instantiate()
	root.add_child(level)
	await process_frame
	_assert_true(level.get("upgrade_catalog") != null, "level owns game upgrade catalog module")
	_assert_true(level.has_method("choose_upgrade"), "level exposes upgrade choice action for UI")
	var ssot: Dictionary = level.get_runtime_ssot()
	_assert_true(ssot.has("run_context"), "runtime ssot exposes core run context")
	_assert_true(Array(ssot.get("upgrade_pool", [])).size() >= 2, "runtime ssot exposes upgrade pool")
	_assert_true(Array(ssot.get("character_updates", [])).size() >= 3, "runtime ssot exposes central character upgrade table")
	var first_pool_ref := Dictionary(Array(ssot.get("upgrade_pool", []))[0])
	_assert_true(not first_pool_ref.has("target_key"), "level upgrade pool does not duplicate target key")
	_assert_true(not first_pool_ref.has("operation"), "level upgrade pool does not duplicate operation")
	_assert_true(not first_pool_ref.has("value"), "level upgrade pool does not duplicate modifier value")
	_assert_true(level.bootstrap.core.resource_registry.has_resource_key("data.character_upgrade_table"), "resource registry owns character upgrade table key")
	_clear_active_wave_to_upgrade(level)
	await process_frame
	_assert_eq(int(level.get("current_wave")), 1, "wave clear waits for upgrade before next wave")
	_assert_true(level.get_node_or_null("UpgradeOverlay") != null, "wave clear opens upgrade overlay")
	_assert_true(level.bootstrap.core.overlay_manager.active_overlays.has("upgrade"), "upgrade overlay is requested through core overlay manager")
	var active_options: Array = Array(level.get("active_upgrade_options"))
	_assert_true(active_options.size() >= 2, "level stores active upgrade options from pool")
	if active_options.size() >= 1:
		_assert_true(Dictionary(active_options[0]).has("target_key"), "active upgrade option merges central character update definition")
	var before_cooldown := float(level.get("fire_cooldown"))
	level.choose_upgrade("signal_focus")
	await process_frame
	var after_choice_ssot: Dictionary = level.get_runtime_ssot()
	_assert_eq(int(Dictionary(after_choice_ssot.get("upgrade_counts", {})).get("signal_focus", 0)), 1, "choosing upgrade records generic upgrade count")
	_assert_true(level.get_node_or_null("UpgradeOverlay") == null, "choosing upgrade closes upgrade overlay")
	_assert_true(float(level.get("fire_cooldown")) < before_cooldown, "signal focus applies cooldown modifier from ssot")
	_assert_eq(int(level.get("current_wave")), 2, "choosing upgrade starts pending next wave")
	level.free()
	await process_frame

	_report("test_last_hope_upgrade_contract")

func _clear_active_wave_to_upgrade(level: Node) -> void:
	var guard := 0
	while level.get_node_or_null("UpgradeOverlay") == null and guard < 20:
		guard += 1
		var enemies: Array = level.get_node("Enemies").get_children().duplicate()
		if enemies.is_empty():
			if int(level.get("_wave_spawned_count")) < int(level.get("_wave_spawn_budget")):
				level._update_threat_spawns(999.0)
				continue
			return
		for enemy in enemies:
			while is_instance_valid(enemy) and enemy.get_parent() != null:
				level.apply_bullet_hit(enemy, 999)

func _assert_eq(actual, expected, label: String) -> void:
	if actual != expected:
		_passed = false
		push_error("%s: expected %s got %s" % [label, str(expected), str(actual)])

func _assert_true(value: bool, label: String) -> void:
	if not value:
		_passed = false
		push_error(label)

func _report(name: String) -> void:
	if _passed:
		print("%s: PASS" % name)
		quit(0)
	else:
		print("%s: FAIL" % name)
		quit(1)
