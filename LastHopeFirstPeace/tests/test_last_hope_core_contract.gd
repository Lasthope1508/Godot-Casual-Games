extends SceneTree

const CONFIG_PATH := "res://Resources/Data/last_hope_game_core_config.tres"
const BOOTSTRAP_PATH := "res://Scripts/LastHopeCoreBootstrap.gd"

var _passed := true

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	_assert_true(ResourceLoader.exists(CONFIG_PATH), "Last Hope GameCoreConfig resource exists")
	_assert_true(ResourceLoader.exists(BOOTSTRAP_PATH), "Last Hope bootstrap script exists")
	if not _passed:
		_report("test_last_hope_core_contract")
		return

	var cfg: Resource = load(CONFIG_PATH)
	_assert_eq(String(cfg.get("game_id")), "last_hope_first_peace", "game id")
	_assert_eq(String(cfg.get("display_name")), "Last Hope First Peace", "display name")
	_assert_true(cfg.get("theme_config") != null, "theme config attached")
	_assert_true(Dictionary(cfg.get("leaderboard_collections")).has("campaign"), "campaign leaderboard configured")
	_assert_true(Dictionary(cfg.get("scene_routes")).has("menu"), "menu route configured")
	_assert_true(Dictionary(cfg.get("overlay_scenes")).has("pause"), "pause overlay configured")
	_assert_true(Dictionary(cfg.get("ad_placements")).has("interstitial"), "ad placement configured")
	_assert_true(Dictionary(cfg.get("translations")).has("en"), "english localization configured")
	_assert_true(Dictionary(cfg.get("translations")).has("vi"), "vietnamese localization configured")
	_assert_true(Dictionary(cfg.get("remote_defaults")).has("boss_hp_multiplier"), "remote boss hp tuning configured")
	_assert_true(Dictionary(cfg.get("input_bindings")).has("lhfp_fire"), "fire input binding configured")
	_assert_true(Array(cfg.get("preload_scene_paths")).has("res://Scenes/Main/LastHopeTitle.tscn"), "title preload configured")

	var catalog: Resource = cfg.get("progression_catalog")
	_assert_true(catalog != null, "progression catalog attached")
	if catalog != null:
		_assert_eq(String(catalog.get("game_family")), "last_hope_first_peace", "progression game family")
		_assert_eq(Array(catalog.get("level_catalog")).size(), 5, "five progression levels")
		_assert_eq(String(catalog.get_level(4).get("level_id")), "level_05", "fifth level id")
		_assert_true(bool(catalog.get_level(4).get("completion_condition").get("boss")), "fifth level is boss level")
		_assert_eq(catalog.validate().size(), 0, "progression validates")

	var BootstrapScript = load(BOOTSTRAP_PATH)
	var bootstrap: Node = BootstrapScript.new()
	root.add_child(bootstrap)
	bootstrap.configure(CONFIG_PATH, "user://last_hope_contract.cfg")
	await process_frame
	var core: Node = bootstrap.core
	_assert_true(core != null, "bootstrap creates GameCore")
	if core != null:
		_assert_true(core.session != null, "GameSession wired")
		_assert_true(core.save_store != null, "LocalSaveStore wired")
		_assert_true(core.profile != null, "PlayerProfile wired")
		_assert_true(core.leaderboard != null, "LeaderboardClient wired")
		_assert_true(core.geo_service != null, "GeoService wired")
		_assert_true(core.scene_router != null, "SceneRouter wired")
		_assert_true(core.overlay_manager != null, "OverlayManager wired")
		_assert_true(core.theme_manager != null, "ThemeManager wired")
		_assert_true(core.settings != null, "SettingsManager wired")
		_assert_true(core.audio_haptics != null, "AudioHapticsManager wired")
		_assert_true(core.ads != null, "AdsManager wired")
		_assert_true(core.analytics != null, "AnalyticsTracker wired")
		_assert_true(core.localization != null, "LocalizationService wired")
		_assert_true(core.remote_config != null, "RemoteConfigService wired")
		_assert_true(core.pause_controller != null, "PauseController wired")
		_assert_true(core.input_bindings != null, "InputBindingManager wired")
		_assert_true(core.spawn_pool != null, "SpawnPool wired")
		_assert_true(core.interaction_bus != null, "InteractionBus wired")
		_assert_true(core.scene_preload_cache != null, "ScenePreloadCache wired")
		_assert_true(core.scene_preload_cache.has_resource("res://Scenes/Main/LastHopeTitle.tscn"), "preload cache warmed")
		_assert_eq(core.start_run("campaign", {"level_id": "level_01"}), OK, "campaign run starts")
		_assert_eq(core.session.apply_move({"score_delta": 25, "kills": 1, "wave": 1}), OK, "rules adapter accepts scored move")
		_assert_eq(core.session.score, 25, "session scores move")
		core.save_store.wipe_all()
		if core.scene_preload_cache != null:
			core.scene_preload_cache.clear()
	bootstrap.free()
	core = null
	bootstrap = null
	catalog = null
	cfg = null
	await process_frame
	if InputMap.has_action("lhfp_fire"):
		InputMap.erase_action("lhfp_fire")
	_report("test_last_hope_core_contract")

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
