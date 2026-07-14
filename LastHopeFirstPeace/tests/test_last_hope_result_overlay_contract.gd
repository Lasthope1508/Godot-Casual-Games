extends SceneTree

const LEVEL_PATH := "res://Scenes/Gameplay/LastHopeLevel01.tscn"

var _passed := true
var _overlay_requests: Array[Dictionary] = []
var _username_required_count := 0

class FakeLeaderboard:
	extends Node
	var submitted: Array = []

	func submit_score(score: int, mode: String = "classic") -> int:
		submitted.append({"score": score, "mode": mode})
		return OK

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load(LEVEL_PATH) as PackedScene
	_assert_true(packed != null, "level scene loads")
	if packed == null:
		_report("test_last_hope_result_overlay_contract")
		return

	var clear_level := packed.instantiate()
	root.add_child(clear_level)
	await process_frame
	var clear_core: Node = clear_level.bootstrap.core
	clear_core.save_store.wipe_all()
	clear_core.overlay_manager.overlay_requested.connect(_on_overlay_requested)
	clear_core.username_required.connect(func(): _username_required_count += 1)
	_clear_active_wave(clear_level)
	_clear_active_wave(clear_level)
	await process_frame
	_assert_true(not clear_core.session.is_running(), "clear run ends session")
	_assert_eq(clear_core.session.score, 120, "clear score is enemy score times enemies defeated")
	_assert_eq(clear_core.save_store.get_best_score("campaign"), 120, "clear submits local best campaign score through core")
	_assert_eq(clear_core.save_store.get_pending_score("campaign"), 120, "clear keeps pending campaign score without username")
	_assert_eq(_username_required_count, 1, "clear score submit requests username through core profile")
	_assert_true(not clear_core.overlay_manager.active_overlays.has("username"), "result flow does not request a separate username overlay")
	_assert_true(clear_core.overlay_manager.active_overlays.has("result"), "clear requests result overlay through core manager")
	_assert_true(clear_level.get_node_or_null("ResultOverlay") != null, "clear instantiates result overlay scene")
	if clear_level.get_node_or_null("ResultOverlay") != null:
		_assert_true(clear_level.get_node("ResultOverlay").skin.core == clear_core, "result overlay uses level core instead of bootstrapping duplicate core")
	if clear_core.overlay_manager.active_overlays.has("result"):
		_assert_eq(String(clear_core.overlay_manager.active_overlays["result"].get("outcome", "")), "cleared", "clear overlay payload records cleared outcome")
	var result_overlay := clear_level.get_node_or_null("ResultOverlay")
	if result_overlay != null:
		_assert_true(result_overlay.has_method("request_next_sector"), "result overlay exposes next sector action")
		_assert_true(result_overlay.get_node_or_null("Dim/PanelShell/Content/Buttons/NextButton") != null, "result overlay has next sector button")
		_assert_true(result_overlay.get("needs_username") == true, "result overlay records username requirement")
		_assert_true(result_overlay.get_node_or_null("Dim/PanelShell/Content/UsernameGroup/NameEdit") != null, "result overlay owns username input")
	_assert_true(clear_level.get_node_or_null("UsernameOverlay") == null, "score submit does not stack separate username overlay over result")
	var fake_leaderboard := FakeLeaderboard.new()
	clear_core.add_child(fake_leaderboard)
	clear_core.leaderboard = fake_leaderboard
	if result_overlay != null:
		var result_name_edit := result_overlay.get_node_or_null("Dim/PanelShell/Content/UsernameGroup/NameEdit") as LineEdit
		if result_name_edit != null:
			result_name_edit.text = "SignalOne"
			result_overlay.submit_username()
			await process_frame
	_assert_eq(clear_core.save_store.get_username(), "SignalOne", "result overlay username input commits through core profile")
	_assert_true(not clear_core.overlay_manager.active_overlays.has("username"), "result username submit closes username overlay state")
	_assert_eq(fake_leaderboard.submitted.size(), 1, "username commit flushes pending score")
	if fake_leaderboard.submitted.size() == 1:
		_assert_eq(int(fake_leaderboard.submitted[0]["score"]), 120, "flushed score is pending campaign score")
		_assert_eq(String(fake_leaderboard.submitted[0]["mode"]), "campaign", "flushed score mode is campaign")
	if result_overlay != null:
		result_overlay.request_next_sector()
		await process_frame
		_assert_eq(String(clear_level.get("level_id")), "level_02", "next sector action advances to level two")
		_assert_true(clear_core.session.is_running(), "next sector starts a new core session")
		_assert_eq(int(clear_level.get("current_wave")), 1, "next sector starts wave one")
		_assert_eq(clear_level.get_node("Enemies").get_child_count(), 3, "next sector spawns level two first threat batch")
		_assert_true(clear_level.get_node_or_null("ResultOverlay") == null, "next sector closes result overlay")
		clear_level.restart_level()
		await process_frame
		_assert_eq(String(clear_level.get("level_id")), "level_02", "retry sector keeps current level id")
		_assert_true(clear_core.session.is_running(), "retry starts current sector run")
		_assert_eq(int(clear_level.get("current_wave")), 1, "retry restarts at wave one")
	clear_level.free()
	await process_frame

	var campaign_level := packed.instantiate()
	root.add_child(campaign_level)
	await process_frame
	var campaign_core: Node = campaign_level.bootstrap.core
	campaign_core.save_store.wipe_all()
	campaign_level.start_level("level_05")
	await process_frame
	while campaign_level.get_node_or_null("ResultOverlay") == null:
		_clear_active_wave(campaign_level)
		await process_frame
	var final_overlay := campaign_level.get_node_or_null("ResultOverlay")
	_assert_eq(String(campaign_level.get("level_id")), "level_05", "final sector remains level five after clear")
	_assert_true(final_overlay != null, "final sector shows result overlay")
	if final_overlay != null:
		_assert_true(final_overlay.get("has_next_sector") == false, "final sector overlay records no next sector")
		var final_next_button := final_overlay.get_node_or_null("Dim/PanelShell/Content/Buttons/NextButton") as Button
		_assert_true(final_next_button != null and not final_next_button.visible, "final sector hides next sector button")
		final_overlay.request_next_sector()
		await process_frame
		_assert_eq(String(campaign_level.get("level_id")), "level_05", "final next action does not leave level five")
	campaign_level.free()
	await process_frame

	var dead_level := packed.instantiate()
	root.add_child(dead_level)
	await process_frame
	var dead_core: Node = dead_level.bootstrap.core
	dead_core.overlay_manager.overlay_requested.connect(_on_overlay_requested)
	while dead_core.session.is_running():
		dead_level.apply_player_damage(1)
		await process_frame
	_assert_true(dead_core.overlay_manager.active_overlays.has("result"), "death requests result overlay through core manager")
	_assert_true(dead_level.get_node_or_null("ResultOverlay") != null, "death instantiates result overlay scene")
	if dead_core.overlay_manager.active_overlays.has("result"):
		_assert_eq(String(dead_core.overlay_manager.active_overlays["result"].get("outcome", "")), "defeated", "death overlay payload records defeated outcome")
	dead_level.free()
	await process_frame

	_assert_true(_overlay_requests.size() >= 2, "overlay request signal emitted for clear and death")
	_report("test_last_hope_result_overlay_contract")

func _clear_active_wave(level: Node) -> void:
	var guard := 0
	while level.get_node_or_null("ResultOverlay") == null and guard < 128:
		guard += 1
		if level.get_node_or_null("UpgradeOverlay") != null:
			var options: Array = Array(level.get("active_upgrade_options"))
			if options.is_empty():
				return
			level.choose_upgrade(String(Dictionary(options[0]).get("id", "")))
			continue
		var enemies: Array = level.get_node("Enemies").get_children().duplicate()
		if enemies.is_empty():
			if int(level.get("_wave_spawned_count")) < int(level.get("_wave_spawn_budget")):
				level._update_threat_spawns(999.0)
				continue
			return
		for enemy in enemies:
			while is_instance_valid(enemy) and enemy.get_parent() != null:
				level.apply_bullet_hit(enemy, 999)

func _on_overlay_requested(key: String, payload: Dictionary) -> void:
	_overlay_requests.append({"key": key, "payload": payload})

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
