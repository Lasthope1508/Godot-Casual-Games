extends Node2D

const LastHopeCoreBootstrapScript := preload("res://Scripts/LastHopeCoreBootstrap.gd")
const LastHopeSkinScript := preload("res://Scripts/LastHopeSkin.gd")
const RunContextScript := preload("res://addons/shinokute_game_core/runtime/run_context.gd")
const InputVectorFilterScript := preload("res://addons/shinokute_game_core/runtime/input_vector_filter_2d.gd")
const KinematicMotionSolverScript := preload("res://addons/shinokute_game_core/runtime/kinematic_motion_solver_2d.gd")
const SteeringScript := preload("res://addons/shinokute_game_core/runtime/steering_2d.gd")

@export var level_id := "level_01"
@export var player_speed := 0.0
@export var input_deadzone := 0.0
@export var input_analog_curve := 1.0
@export var normalize_diagonal_movement := true
@export var player_acceleration := 0.0
@export var player_deceleration := 0.0
@export var player_turn_acceleration := 0.0
@export var bullet_speed := 0.0
@export var fire_cooldown := 0.0
@export var bullet_damage := 0
@export var bullet_range := 0.0
@export var projectile_spawn_offset := 0.0
@export var fire_mode := ""
@export var hit_radius := 0.0
@export var player_max_hp := 0
@export var enemy_contact_damage := 0
@export var contact_radius := 0.0
@export var contact_cooldown := 0.0
@export var enemy_spawn_safe_radius := 0.0
@export var enemy_spawn_radius_min := 0.0
@export var enemy_spawn_radius_scale := 0.0
@export var arena_edge_margin := 0.0
@export var normal_enemy_count := 3
@export var normal_enemy_hp := 1
@export var normal_enemy_speed := 0.0
@export var enemy_acceleration := 0.0
@export var enemy_deceleration := 0.0
@export var enemy_turn_acceleration := 0.0
@export var enemy_arrive_radius := 0.0
@export var enemy_separation_radius := 0.0
@export var enemy_separation_weight := 0.0
@export var boss_enemy_speed := 0.0
@export var boss_wave_index := 5
@export var boss_hp := 3
@export var enemy_score := 10
@export var boss_score := 100
@export var result_overlay_key := "result"
@export var upgrade_overlay_key := "upgrade"
@export var username_overlay_key := "username"
@export var combat_catalog_script: Script
@export var targeting_script: Script
@export var projectile_runtime_script: Script
@export var fire_controller_script: Script
@export var threat_director_script: Script
@export var upgrade_catalog_script: Script
@export var weighted_picker_script: Script

var bootstrap: Node
var skin: RefCounted
var combat_catalog: RefCounted
var targeting: RefCounted
var projectile_runtime: RefCounted
var fire_controller: RefCounted
var threat_director: RefCounted
var upgrade_catalog: RefCounted
var run_context: RefCounted
var input_filter: RefCounted
var motion_solver: RefCounted
var steering: RefCounted
var player: Node2D
var gameplay_camera: Camera2D
var enemy_container: Node2D
var bullet_container: Node2D
var feedback_layer: CanvasLayer
var hud_label: Label
var current_wave := 0
var kills := 0
var boss_defeated := false
var enemy_speed_multiplier := 1.0
var boss_hp_multiplier := 1.0
var runtime_ssot: Dictionary = {}
var _player_velocity := Vector2.ZERO
var _fire_timer := 0.0
var _contact_timer := 0.0
var _threat_spawn_timer := 0.0
var _threat_spawn_interval := 0.0
var _wave_spawn_budget := 0
var _wave_spawned_count := 0
var _enemy_serial := 0
var _result_overlay: Node
var _upgrade_overlay: Node
var _username_overlay: Node
var _result_score_submitted := false
var _result_flow_active := false
var _pending_upgrade_next_wave := 0
var active_upgrade_options: Array = []

func _ready() -> void:
	bootstrap = LastHopeCoreBootstrapScript.new()
	add_child(bootstrap)
	var err: int = bootstrap.configure()
	if err == OK and bootstrap.core != null:
		bootstrap.core.start_run("campaign", {"level_id": level_id})
		bootstrap.core.username_required.connect(_show_username_overlay)
	skin = LastHopeSkinScript.new()
	skin.configure(bootstrap.core)
	_setup_nodes()
	_configure_spawn_pool()
	_configure_core_runtime()
	_configure_targeting()
	_configure_projectile_runtime()
	_configure_fire_controller()
	_configure_motion_runtime()
	_configure_threat_director()
	_configure_upgrade_catalog()
	_load_progression_ssot()
	_apply_skin()
	if player != null:
		player.global_position = _play_center()
	_update_camera()
	_initialize_player_health()
	apply_core_runtime_tuning()
	_track("level_ready", {"level_id": level_id})
	spawn_wave(1)

func _process(delta: float) -> void:
	if _upgrade_overlay != null and is_instance_valid(_upgrade_overlay):
		_update_feedback()
		return
	_fire_timer = max(0.0, _fire_timer - delta)
	_contact_timer = max(0.0, _contact_timer - delta)
	_update_player(delta)
	_update_camera()
	_update_bullets(delta)
	_update_enemies(delta)
	_update_threat_spawns(delta)
	_update_feedback()
	if _should_fire_projectile():
		fire_bullet(_aim_direction())

func spawn_wave(wave_index: int) -> Array:
	_setup_nodes()
	_clear_enemies()
	current_wave = wave_index
	var spawned: Array = []
	if bool(runtime_ssot.get("boss_enabled", false)) and wave_index >= int(runtime_ssot.get("boss_wave_index", boss_wave_index)):
		_wave_spawn_budget = 1
		_wave_spawned_count = 1
		_threat_spawn_interval = 0.0
		_threat_spawn_timer = 0.0
		spawned.append(_spawn_enemy(true, _safe_enemy_spawn_position_in_rect(Vector2(_spawn_view_rect().get_center().x, _spawn_view_rect().position.y), _spawn_view_rect(), {})))
	elif wave_index <= int(runtime_ssot.get("wave_count", boss_wave_index - 1)):
		_wave_spawn_budget = int(runtime_ssot.get("normal_enemy_count", normal_enemy_count))
		_wave_spawned_count = 0
		_threat_spawn_interval = float(_threat_spawn_interval_ms_for_wave(wave_index, 0)) / 1000.0
		_threat_spawn_timer = _threat_spawn_interval
		spawned = _spawn_threat_batch(wave_index)
	_submit_wave_move()
	_track("wave_spawned", {"wave": current_wave, "count": spawned.size()})
	_update_hud()
	return spawned

func fire_bullet(direction: Vector2, projectile_id: String = "") -> Node:
	_setup_nodes()
	_configure_targeting()
	_configure_projectile_runtime()
	var core: Node = _core()
	if core == null or core.spawn_pool == null:
		return null
	var projectile: Dictionary = _projectile_archetype(projectile_id)
	var shot_direction := _resolve_projectile_direction(projectile, direction)
	var projectile_speed_value := bullet_speed * float(projectile.get("speed_multiplier", 1.0))
	var projectile_damage_value := int(max(1, int(ceil(float(bullet_damage) * float(projectile.get("damage_multiplier", 1.0))))))
	var projectile_range_value := bullet_range * float(projectile.get("range_multiplier", 1.0))
	var projectile_spawn_offset_value := projectile_spawn_offset * float(projectile.get("spawn_offset_multiplier", 1.0))
	var bullet: Node = core.spawn_pool.spawn(func(instance: Node) -> void:
		instance.name = "Bullet"
		instance.set_meta("direction", shot_direction)
		instance.set_meta("velocity", shot_direction * projectile_speed_value)
		instance.set_meta("damage", projectile_damage_value)
		instance.set_meta("range", projectile_range_value)
		instance.set_meta("distance", 0.0)
		instance.set_meta("projectile_type", String(projectile.get("id", "")))
		instance.set_meta("texture_key", String(projectile.get("texture_key", "")))
		instance.set_meta("behavior_tags", Array(projectile.get("behavior_tags", [])))
		if projectile_runtime != null and projectile_runtime.has_method("configure_projectile"):
			projectile_runtime.configure_projectile(instance, projectile)
		if instance is Node2D:
			if instance is Sprite2D:
				(instance as Sprite2D).texture = _skin_texture(String(projectile.get("texture_key", "bullet_projectile")))
				_apply_sprite_visual_size(instance as Sprite2D, String(projectile.get("visual_metric_key", "bullet_projectile_visual_size")))
			(instance as Node2D).global_position = player.global_position + shot_direction * projectile_spawn_offset_value
			(instance as Node2D).rotation = shot_direction.angle()
	)
	if bullet != null:
		_fire_timer = fire_cooldown * float(projectile.get("cooldown_multiplier", 1.0))
		_publish("bullet_fired", {"wave": current_wave, "direction": shot_direction})
		_track("bullet_fired", {"wave": current_wave})
		_play_core_feedback("tap", 8)
	return bullet

func apply_bullet_hit(enemy: Node, damage: int = 1) -> Dictionary:
	if enemy == null or not is_instance_valid(enemy) or enemy.get_parent() != enemy_container:
		return {"accepted": false, "defeated": false}
	var hp: int = int(enemy.get_meta("hp", 0)) - int(max(1, damage))
	enemy.set_meta("hp", hp)
	var is_boss := bool(enemy.get_meta("boss", false))
	_publish("enemy_hit", {
		"enemy_id": int(enemy.get_meta("enemy_id", 0)),
		"boss": is_boss,
		"hp": hp,
		"wave": current_wave
	})
	_track("enemy_hit", {"boss": is_boss, "wave": current_wave, "hp": hp})
	if hp > 0:
		_update_enemy_visual(enemy)
		_update_enemy_hp_bar(enemy)
		if enemy is Node2D:
			_show_feedback((enemy as Node2D).global_position, _format_skin_text("enemy_damage_feedback_format", [int(max(1, damage))]), skin.get_color("accent", Color.WHITE) if skin != null else Color.WHITE)
		return {"accepted": true, "defeated": false, "hp": hp}
	kills += 1
	if enemy is Node2D:
		_show_feedback((enemy as Node2D).global_position, _format_skin_text("score_feedback_format", [_enemy_score_value(enemy, is_boss)]), skin.get_color("signal", Color.WHITE) if skin != null else Color.WHITE)
	enemy_container.remove_child(enemy)
	enemy.queue_free()
	if is_boss:
		boss_defeated = true
		_publish("boss_defeated", {"wave": current_wave, "kills": kills})
		_track("boss_defeated", {"wave": current_wave, "kills": kills})
		_play_core_feedback("success", 24)
		_submit_combat_move(_enemy_score_value(enemy, true), 1, true)
		_update_hud()
		_show_result_overlay("cleared")
		return {"accepted": true, "defeated": true, "boss_defeated": true}
	_publish("enemy_defeated", {"wave": current_wave, "kills": kills})
	_track("enemy_defeated", {"wave": current_wave, "kills": kills})
	_submit_combat_move(_enemy_score_value(enemy, false), 1, false)
	_update_hud()
	_handle_wave_clear()
	return {"accepted": true, "defeated": true, "boss_defeated": false}

func apply_core_runtime_tuning() -> void:
	var core: Node = _core()
	if core == null or core.remote_config == null:
		return
	enemy_speed_multiplier = float(core.remote_config.get_float("enemy_speed_multiplier", 1.0))
	boss_hp_multiplier = float(core.remote_config.get_float("boss_hp_multiplier", 1.0))

func toggle_core_pause(paused: bool) -> void:
	var core: Node = _core()
	if core == null or core.pause_controller == null:
		return
	core.pause_controller.set_paused(paused)

func get_core_analytics_event_names() -> Array:
	var core: Node = _core()
	if core == null or core.analytics == null:
		return []
	var names: Array = []
	for event in core.analytics.get_last_events():
		if event is Dictionary:
			names.append(String(event.get("name", "")))
	return names

func get_runtime_ssot() -> Dictionary:
	return runtime_ssot.duplicate(true)

func start_next_level() -> void:
	var next_level_id := String(runtime_ssot.get("next_level_id", ""))
	if next_level_id.is_empty():
		return
	start_level(next_level_id)

func restart_level() -> void:
	start_level(level_id)

func start_level(next_level_id: String) -> void:
	var core: Node = _core()
	if core == null:
		return
	level_id = next_level_id
	current_wave = 0
	kills = 0
	boss_defeated = false
	_result_score_submitted = false
	_fire_timer = 0.0
	_contact_timer = 0.0
	_player_velocity = Vector2.ZERO
	_pending_upgrade_next_wave = 0
	active_upgrade_options = []
	_close_runtime_overlays()
	if core.session != null and core.session.is_running():
		core.session.end_run("restart")
	core.start_run("campaign", {"level_id": level_id})
	_load_progression_ssot()
	_apply_skin()
	if player != null:
		player.set_meta("hp", player_max_hp)
		player.set_meta("max_hp", player_max_hp)
		player.set_meta("velocity", Vector2.ZERO)
		player.modulate = Color.WHITE
		player.global_position = _play_center()
	_clear_enemies()
	if bullet_container != null:
		for bullet in bullet_container.get_children():
			bullet_container.remove_child(bullet)
			bullet.queue_free()
	spawn_wave(1)

func choose_upgrade(upgrade_id: String) -> void:
	var selected := _active_upgrade_by_id(upgrade_id)
	if selected.is_empty():
		return
	_apply_upgrade(selected)
	_close_upgrade_overlay()
	var next_wave := _pending_upgrade_next_wave
	_pending_upgrade_next_wave = 0
	active_upgrade_options = []
	if next_wave > 0:
		_show_feedback(_play_center(), _format_skin_text("wave_start_feedback_format", [next_wave]), skin.get_color("signal", Color.WHITE) if skin != null else Color.WHITE)
		spawn_wave(next_wave)

func _active_upgrade_by_id(upgrade_id: String) -> Dictionary:
	for option in active_upgrade_options:
		if option is Dictionary:
			var entry := Dictionary(option)
			if String(entry.get("id", "")) == upgrade_id:
				return entry.duplicate(true)
	return {}

func _setup_nodes() -> void:
	player = get_node_or_null("Player") as Node2D
	if player == null:
		player = Node2D.new()
		player.name = "Player"
		add_child(player)
	if not bool(player.get_meta("spawn_initialized", false)):
		player.global_position = _play_center()
		player.set_meta("spawn_initialized", true)
	if player.get_child_count() == 0:
		_add_player_shape(player)
	gameplay_camera = get_node_or_null("GameplayCamera") as Camera2D
	if gameplay_camera == null:
		gameplay_camera = Camera2D.new()
		gameplay_camera.name = "GameplayCamera"
		add_child(gameplay_camera)
	gameplay_camera.enabled = true
	gameplay_camera.make_current()
	enemy_container = get_node_or_null("Enemies") as Node2D
	if enemy_container == null:
		enemy_container = Node2D.new()
		enemy_container.name = "Enemies"
		add_child(enemy_container)
	bullet_container = get_node_or_null("Bullets") as Node2D
	if bullet_container == null:
		bullet_container = Node2D.new()
		bullet_container.name = "Bullets"
		add_child(bullet_container)
	feedback_layer = get_node_or_null("FeedbackLayer") as CanvasLayer
	if feedback_layer == null:
		feedback_layer = CanvasLayer.new()
		feedback_layer.name = "FeedbackLayer"
		add_child(feedback_layer)
	hud_label = get_node_or_null("HUD/Status") as Label
	if hud_label == null:
		hud_label = get_node_or_null("Label") as Label

func _configure_spawn_pool() -> void:
	var core: Node = _core()
	if core == null or core.spawn_pool == null:
		return
	core.spawn_pool.configure(_create_bullet_scene(), bullet_container)

func _configure_core_runtime() -> void:
	var core: Node = _core()
	if core == null:
		return
	if core.pause_controller != null:
		core.pause_controller.configure_process_sets(
			[player, enemy_container, bullet_container],
			[hud_label],
			Node.PROCESS_MODE_DISABLED,
			Node.PROCESS_MODE_INHERIT
		)

func _load_progression_ssot() -> void:
	var core: Node = _core()
	var profile: Dictionary = {}
	if core != null and core.config != null:
		var catalog: Resource = core.config.get("progression_catalog")
		if catalog != null and catalog.has_method("get_level_index") and catalog.has_method("get_difficulty_profile"):
			var index: int = int(catalog.get_level_index(level_id))
			if index >= 0:
				profile = catalog.get_difficulty_profile(index)
	var curve := Dictionary(profile.get("difficulty_curve", {}))
	var completion := Dictionary(profile.get("completion_condition", {}))
	var layout := Dictionary(profile.get("layout_profile", {}))
	var total_enemy_count: int = int(curve.get("enemy_count", normal_enemy_count))
	var ssot_wave_count: int = int(max(1, int(curve.get("wave_count", max(1, boss_wave_index - 1)))))
	var ssot_boss_hp: int = int(curve.get("boss_hp", boss_hp))
	var ssot_normal_enemy_hp: int = int(max(1, int(curve.get("normal_enemy_hp", normal_enemy_hp))))
	var ssot_player_speed: float = float(curve.get("player_speed", player_speed))
	var ssot_input_deadzone: float = float(curve.get("input_deadzone", input_deadzone))
	var ssot_input_analog_curve: float = float(curve.get("input_analog_curve", input_analog_curve))
	var ssot_normalize_diagonal_movement: bool = bool(curve.get("normalize_diagonal_movement", normalize_diagonal_movement))
	var ssot_player_acceleration: float = float(curve.get("player_acceleration", player_acceleration))
	var ssot_player_deceleration: float = float(curve.get("player_deceleration", player_deceleration))
	var ssot_player_turn_acceleration: float = float(curve.get("player_turn_acceleration", ssot_player_acceleration))
	var ssot_normal_enemy_speed: float = float(curve.get("normal_enemy_speed", normal_enemy_speed))
	var ssot_enemy_acceleration: float = float(curve.get("enemy_acceleration", enemy_acceleration))
	var ssot_enemy_deceleration: float = float(curve.get("enemy_deceleration", ssot_enemy_acceleration))
	var ssot_enemy_turn_acceleration: float = float(curve.get("enemy_turn_acceleration", ssot_enemy_acceleration))
	var ssot_enemy_arrive_radius: float = float(curve.get("enemy_arrive_radius", enemy_arrive_radius))
	var ssot_enemy_separation_radius: float = float(curve.get("enemy_separation_radius", enemy_separation_radius))
	var ssot_enemy_separation_weight: float = float(curve.get("enemy_separation_weight", enemy_separation_weight))
	var ssot_boss_enemy_speed: float = float(curve.get("boss_enemy_speed", boss_enemy_speed))
	var ssot_bullet_speed: float = float(curve.get("bullet_speed", bullet_speed))
	var ssot_bullet_damage: int = int(max(1, int(curve.get("bullet_damage", bullet_damage))))
	var ssot_bullet_range: float = float(curve.get("bullet_range", bullet_range))
	var ssot_projectile_spawn_offset: float = float(curve.get("projectile_spawn_offset", projectile_spawn_offset))
	var ssot_fire_mode := String(curve.get("fire_mode", fire_mode))
	var ssot_hit_radius: float = float(curve.get("hit_radius", hit_radius))
	var ssot_fire_cooldown: float = float(curve.get("fire_cooldown_ms", int(fire_cooldown * 1000.0))) / 1000.0
	var ssot_player_max_hp: int = int(max(1, int(curve.get("player_max_hp", player_max_hp))))
	var ssot_enemy_contact_damage: int = int(max(1, int(curve.get("enemy_contact_damage", enemy_contact_damage))))
	var ssot_contact_radius: float = float(curve.get("contact_radius", contact_radius))
	var ssot_contact_cooldown_ms: int = int(max(1, int(curve.get("contact_cooldown_ms", int(contact_cooldown * 1000.0)))))
	var ssot_enemy_spawn_safe_radius: float = float(curve.get("enemy_spawn_safe_radius", enemy_spawn_safe_radius))
	var ssot_enemy_spawn_radius_min: float = float(curve.get("enemy_spawn_radius_min", enemy_spawn_radius_min))
	var ssot_enemy_spawn_radius_scale: float = float(curve.get("enemy_spawn_radius_scale", enemy_spawn_radius_scale))
	var ssot_arena_edge_margin: float = float(layout.get("arena_edge_margin", arena_edge_margin))
	var ssot_boss_enabled: bool = bool(completion.get("boss", ssot_boss_hp > 0))
	var ssot_enemy_archetypes: Array = Array(curve.get("enemy_archetypes", []))
	var ssot_projectile_archetypes: Array = Array(curve.get("projectile_archetypes", []))
	var ssot_default_projectile_id := String(curve.get("default_projectile_id", ""))
	var ssot_threat_schedule: Array = Array(curve.get("threat_schedule", []))
	var ssot_upgrade_pool: Array = Array(curve.get("upgrade_pool", []))
	var ssot_character_updates: Array = _character_update_definitions()
	var ssot_run_seed: int = int(curve.get("run_seed", 0))
	var ssot_challenge_modifiers: Array = Array(curve.get("challenge_modifiers", []))
	run_context = RunContextScript.new()
	run_context.configure(
		"%s:%s" % [String(profile.get("level_id", level_id)), ssot_run_seed],
		ssot_run_seed,
		ssot_challenge_modifiers,
		{"level_id": String(profile.get("level_id", level_id))}
	)
	runtime_ssot = {
		"level_id": String(profile.get("level_id", level_id)),
		"next_level_id": String(profile.get("next_level_id", "")),
		"display_name": String(profile.get("display_name", "")),
		"total_enemy_count": total_enemy_count,
		"wave_count": ssot_wave_count,
		"normal_enemy_count": int(ceil(float(total_enemy_count) / float(ssot_wave_count))),
		"normal_enemy_hp": ssot_normal_enemy_hp,
		"player_speed": ssot_player_speed,
		"input_deadzone": ssot_input_deadzone,
		"input_analog_curve": ssot_input_analog_curve,
		"normalize_diagonal_movement": ssot_normalize_diagonal_movement,
		"player_acceleration": ssot_player_acceleration,
		"player_deceleration": ssot_player_deceleration,
		"player_turn_acceleration": ssot_player_turn_acceleration,
		"normal_enemy_speed": ssot_normal_enemy_speed,
		"enemy_acceleration": ssot_enemy_acceleration,
		"enemy_deceleration": ssot_enemy_deceleration,
		"enemy_turn_acceleration": ssot_enemy_turn_acceleration,
		"enemy_arrive_radius": ssot_enemy_arrive_radius,
		"enemy_separation_radius": ssot_enemy_separation_radius,
		"enemy_separation_weight": ssot_enemy_separation_weight,
		"boss_enemy_speed": ssot_boss_enemy_speed,
		"bullet_speed": ssot_bullet_speed,
		"bullet_damage": ssot_bullet_damage,
		"bullet_range": ssot_bullet_range,
		"projectile_spawn_offset": ssot_projectile_spawn_offset,
		"fire_mode": ssot_fire_mode,
		"hit_radius": ssot_hit_radius,
		"fire_cooldown": ssot_fire_cooldown,
		"player_max_hp": ssot_player_max_hp,
		"enemy_contact_damage": ssot_enemy_contact_damage,
		"contact_radius": ssot_contact_radius,
		"contact_cooldown_ms": ssot_contact_cooldown_ms,
		"enemy_spawn_safe_radius": ssot_enemy_spawn_safe_radius,
		"enemy_spawn_radius_min": ssot_enemy_spawn_radius_min,
		"enemy_spawn_radius_scale": ssot_enemy_spawn_radius_scale,
		"enemy_archetypes": ssot_enemy_archetypes.duplicate(true),
		"projectile_archetypes": ssot_projectile_archetypes.duplicate(true),
		"default_projectile_id": ssot_default_projectile_id,
		"threat_schedule": ssot_threat_schedule.duplicate(true),
		"upgrade_pool": ssot_upgrade_pool.duplicate(true),
		"upgrade_counts": {},
		"character_updates": ssot_character_updates.duplicate(true),
		"run_context": run_context.to_dictionary(),
		"boss_enabled": ssot_boss_enabled,
		"boss_wave_index": ssot_wave_count if ssot_boss_enabled else ssot_wave_count + 1,
		"boss_hp": ssot_boss_hp,
		"arena_width": int(layout.get("arena_width", 480)),
		"arena_height": int(layout.get("arena_height", 270)),
		"arena_edge_margin": ssot_arena_edge_margin,
		"spawn_points": int(layout.get("spawn_points", 4))
	}
	player_speed = ssot_player_speed
	input_deadzone = ssot_input_deadzone
	input_analog_curve = ssot_input_analog_curve
	normalize_diagonal_movement = ssot_normalize_diagonal_movement
	player_acceleration = ssot_player_acceleration
	player_deceleration = ssot_player_deceleration
	player_turn_acceleration = ssot_player_turn_acceleration
	normal_enemy_speed = ssot_normal_enemy_speed
	enemy_acceleration = ssot_enemy_acceleration
	enemy_deceleration = ssot_enemy_deceleration
	enemy_turn_acceleration = ssot_enemy_turn_acceleration
	enemy_arrive_radius = ssot_enemy_arrive_radius
	enemy_separation_radius = ssot_enemy_separation_radius
	enemy_separation_weight = ssot_enemy_separation_weight
	boss_enemy_speed = ssot_boss_enemy_speed
	bullet_speed = ssot_bullet_speed
	bullet_damage = ssot_bullet_damage
	bullet_range = ssot_bullet_range
	projectile_spawn_offset = ssot_projectile_spawn_offset
	fire_mode = ssot_fire_mode
	hit_radius = ssot_hit_radius
	fire_cooldown = ssot_fire_cooldown
	player_max_hp = ssot_player_max_hp
	enemy_contact_damage = ssot_enemy_contact_damage
	contact_radius = ssot_contact_radius
	contact_cooldown = float(ssot_contact_cooldown_ms) / 1000.0
	enemy_spawn_safe_radius = ssot_enemy_spawn_safe_radius
	enemy_spawn_radius_min = ssot_enemy_spawn_radius_min
	enemy_spawn_radius_scale = ssot_enemy_spawn_radius_scale
	arena_edge_margin = ssot_arena_edge_margin
	_configure_combat_catalog()
	_configure_motion_runtime()
	_configure_threat_director()
	_configure_upgrade_catalog()

func _configure_combat_catalog() -> void:
	if combat_catalog == null:
		if combat_catalog_script == null:
			return
		combat_catalog = combat_catalog_script.new()
	combat_catalog.configure(runtime_ssot)

func _configure_targeting() -> void:
	if targeting == null and targeting_script != null:
		targeting = targeting_script.new()

func _configure_projectile_runtime() -> void:
	if projectile_runtime == null and projectile_runtime_script != null:
		projectile_runtime = projectile_runtime_script.new()

func _configure_fire_controller() -> void:
	if fire_controller == null and fire_controller_script != null:
		fire_controller = fire_controller_script.new()

func _configure_motion_runtime() -> void:
	if input_filter == null:
		input_filter = InputVectorFilterScript.new()
	if motion_solver == null:
		motion_solver = KinematicMotionSolverScript.new()
	if steering == null:
		steering = SteeringScript.new()

func _configure_threat_director() -> void:
	if threat_director == null and threat_director_script != null:
		threat_director = threat_director_script.new()
	if threat_director != null and threat_director.has_method("configure"):
		threat_director.configure(runtime_ssot, weighted_picker_script)

func _configure_upgrade_catalog() -> void:
	if upgrade_catalog == null:
		if upgrade_catalog_script == null:
			return
		upgrade_catalog = upgrade_catalog_script.new()
	if upgrade_catalog != null and upgrade_catalog.has_method("configure"):
		upgrade_catalog.configure(runtime_ssot, weighted_picker_script)

func _initialize_player_health() -> void:
	if player == null:
		return
	player.set_meta("max_hp", player_max_hp)
	if not player.has_meta("hp"):
		player.set_meta("hp", player_max_hp)

func _create_bullet_scene() -> PackedScene:
	var bullet := Sprite2D.new()
	bullet.name = "Bullet"
	bullet.texture = _skin_texture("bullet_projectile")
	_apply_sprite_visual_size(bullet, "bullet_projectile_visual_size")
	var scene := PackedScene.new()
	scene.pack(bullet)
	bullet.free()
	return scene

func _spawn_enemy(is_boss: bool, spawn_position: Vector2, archetype: Dictionary = {}) -> Node:
	_enemy_serial += 1
	var enemy := Sprite2D.new()
	enemy.name = "Boss" if is_boss else "Enemy"
	enemy.position = spawn_position
	var texture_key := "boss_drone" if is_boss else String(archetype.get("texture_key", "enemy_drone"))
	enemy.texture = _skin_texture(texture_key)
	_apply_sprite_visual_size(
		enemy,
		"boss_drone_visual_size" if is_boss else String(archetype.get("visual_metric_key", "enemy_drone_visual_size"))
	)
	var tint_color_key := String(archetype.get("tint_color_key", ""))
	if not is_boss and not tint_color_key.is_empty() and skin != null:
		enemy.modulate = skin.get_color(tint_color_key, Color.WHITE)
	enemy.set_meta("enemy_id", _enemy_serial)
	enemy.set_meta("boss", is_boss)
	enemy.set_meta("enemy_type", "boss" if is_boss else String(archetype.get("id", "drone")))
	enemy.set_meta("role", "boss" if is_boss else String(archetype.get("role", "chaser")))
	enemy.set_meta("behavior_tags", [] if is_boss else Array(archetype.get("behavior_tags", [])))
	enemy.set_meta("attack_profile", {} if is_boss else Dictionary(archetype.get("attack_profile", {})).duplicate(true))
	enemy.set_meta("attack_cooldown", 0.0)
	var hp_multiplier := float(archetype.get("hp_multiplier", 1.0))
	var speed_multiplier := float(archetype.get("speed_multiplier", 1.0))
	var hp_value: int = int(ceil(float(int(runtime_ssot.get("boss_hp", boss_hp))) * boss_hp_multiplier)) if is_boss else int(ceil(float(int(runtime_ssot.get("normal_enemy_hp", normal_enemy_hp))) * hp_multiplier))
	var speed_value: float = (boss_enemy_speed if is_boss else normal_enemy_speed) * enemy_speed_multiplier * speed_multiplier
	var accel_value: float = enemy_acceleration * speed_multiplier
	enemy.set_meta("score_value", boss_score if is_boss else int(archetype.get("score", enemy_score)))
	enemy.set_meta("hp", hp_value)
	enemy.set_meta("max_hp", hp_value)
	enemy.set_meta("speed", speed_value)
	enemy.set_meta("acceleration", accel_value)
	enemy.set_meta("velocity", Vector2.ZERO)
	_add_enemy_hp_bar(enemy)
	enemy_container.add_child(enemy)
	return enemy

func _update_player(delta: float) -> void:
	_update_player_with_input(_read_move_input(), delta)

func _read_move_input() -> Vector2:
	var move := Vector2.ZERO
	if Input.is_action_pressed("ui_right"):
		move.x += 1.0
	if Input.is_action_pressed("ui_left"):
		move.x -= 1.0
	if Input.is_action_pressed("ui_down"):
		move.y += 1.0
	if Input.is_action_pressed("ui_up"):
		move.y -= 1.0
	return move

func _update_player_with_input(move: Vector2, delta: float) -> void:
	if player == null:
		return
	_configure_motion_runtime()
	var desired := move
	if input_filter != null and input_filter.has_method("filter"):
		desired = input_filter.filter(move, _input_filter_profile())
	if motion_solver != null and motion_solver.has_method("solve_velocity"):
		_player_velocity = motion_solver.solve_velocity(_player_velocity, desired, delta, _player_motion_profile())
	else:
		_player_velocity = desired.normalized() * player_speed
	player.position += _player_velocity * delta
	player.global_position = _clamp_to_play_rect(player.global_position)
	player.set_meta("velocity", _player_velocity)

func _input_filter_profile() -> Dictionary:
	return {
		"deadzone": input_deadzone,
		"analog_curve": input_analog_curve,
		"normalize_diagonal": normalize_diagonal_movement
	}

func _player_motion_profile() -> Dictionary:
	return {
		"max_speed": player_speed,
		"acceleration": player_acceleration,
		"deceleration": player_deceleration,
		"turn_acceleration": player_turn_acceleration
	}

func _update_camera() -> void:
	if gameplay_camera == null or player == null:
		return
	var viewport_size := _viewport_size()
	var play_rect := _arena_rect()
	var min_x := play_rect.position.x + viewport_size.x * 0.5
	var max_x := play_rect.position.x + play_rect.size.x - viewport_size.x * 0.5
	var min_y := play_rect.position.y + viewport_size.y * 0.5
	var max_y := play_rect.position.y + play_rect.size.y - viewport_size.y * 0.5
	if min_x > max_x:
		min_x = play_rect.get_center().x
		max_x = min_x
	if min_y > max_y:
		min_y = play_rect.get_center().y
		max_y = min_y
	gameplay_camera.global_position = Vector2(
		clamp(player.global_position.x, min_x, max_x),
		clamp(player.global_position.y, min_y, max_y)
	)

func _update_bullets(delta: float) -> void:
	var core: Node = _core()
	if bullet_container == null:
		return
	for bullet in bullet_container.get_children():
		if not (bullet is Node2D):
			continue
		var velocity: Vector2 = bullet.get_meta("velocity", Vector2.ZERO)
		var step := velocity * delta
		(bullet as Node2D).position += step
		bullet.set_meta("distance", float(bullet.get_meta("distance", 0.0)) + step.length())
		if String(bullet.get_meta("source", "player")) == "enemy":
			if _enemy_projectile_hits_player(bullet as Node2D):
				apply_player_damage(int(bullet.get_meta("damage", 1)), false, int(bullet.get_meta("enemy_id", 0)))
				if core != null and core.spawn_pool != null:
					core.spawn_pool.return_instance(bullet)
		else:
			var hit_enemy := _find_hit_enemy(bullet as Node2D)
			if hit_enemy != null:
				apply_bullet_hit(hit_enemy, int(bullet.get_meta("damage", 1)))
				if _projectile_should_return_after_hit(bullet, hit_enemy) and core != null and core.spawn_pool != null:
					core.spawn_pool.return_instance(bullet)
		if is_instance_valid(bullet) and float(bullet.get_meta("distance", 0.0)) >= float(bullet.get_meta("range", 1200.0)):
			if core != null and core.spawn_pool != null:
				core.spawn_pool.return_instance(bullet)

func _enemy_projectile_hits_player(projectile: Node2D) -> bool:
	if projectile == null or player == null:
		return false
	return projectile.global_position.distance_to(player.global_position) <= contact_radius

func _update_enemies(delta: float) -> void:
	if enemy_container == null or player == null:
		return
	for enemy in enemy_container.get_children():
		if not (enemy is Node2D):
			continue
		var enemy_node := enemy as Node2D
		var direction := _enemy_steering_direction(enemy_node)
		var speed := float(enemy.get_meta("speed", 100.0))
		var velocity: Vector2 = enemy.get_meta("velocity", Vector2.ZERO)
		var profile := _enemy_motion_profile(speed, float(enemy.get_meta("acceleration", enemy_acceleration)))
		if motion_solver != null and motion_solver.has_method("solve_velocity"):
			velocity = motion_solver.solve_velocity(velocity, direction, delta, profile)
		else:
			velocity = direction * speed
		enemy.set_meta("velocity", velocity)
		enemy_node.global_position += velocity * delta
		enemy_node.global_position = _clamp_to_play_rect(enemy_node.global_position)
		_update_enemy_attack(enemy_node, delta)
		_apply_contact_damage(enemy_node)

func _enemy_motion_profile(speed: float, acceleration: float) -> Dictionary:
	return {
		"max_speed": speed,
		"acceleration": acceleration,
		"deceleration": enemy_deceleration,
		"turn_acceleration": enemy_turn_acceleration
	}

func _enemy_steering_direction(enemy_node: Node2D) -> Vector2:
	if enemy_node == null or player == null:
		return Vector2.ZERO
	_configure_motion_runtime()
	var role: String = String(enemy_node.get_meta("role", ""))
	var attack_profile: Dictionary = Dictionary(enemy_node.get_meta("attack_profile", {}))
	if role == "shooter" and not attack_profile.is_empty():
		return _enemy_shooter_steering_direction(enemy_node, attack_profile)
	var desired := Vector2.ZERO
	if steering != null and steering.has_method("arrive"):
		desired = steering.arrive(enemy_node.global_position, player.global_position, enemy_arrive_radius)
		if steering.has_method("separation"):
			desired += steering.separation(enemy_node.global_position, _enemy_neighbor_positions(enemy_node), enemy_separation_radius) * enemy_separation_weight
	else:
		desired = (player.global_position - enemy_node.global_position).normalized()
	if desired.length() > 1.0:
		return desired.normalized()
	return desired

func _enemy_shooter_steering_direction(enemy_node: Node2D, attack_profile: Dictionary) -> Vector2:
	var to_player: Vector2 = player.global_position - enemy_node.global_position
	var distance: float = to_player.length()
	if distance <= 0.0001:
		return Vector2.ZERO
	var preferred_distance: float = float(attack_profile.get("preferred_distance", 0.0))
	if preferred_distance <= 0.0:
		return _enemy_seek_with_separation(enemy_node)
	if distance < preferred_distance:
		var away: Vector2 = -to_player.normalized()
		if steering != null and steering.has_method("separation"):
			away += steering.separation(enemy_node.global_position, _enemy_neighbor_positions(enemy_node), enemy_separation_radius) * enemy_separation_weight
		return away.normalized() if away.length() > 1.0 else away
	if distance > preferred_distance:
		return _enemy_seek_with_separation(enemy_node)
	if steering != null and steering.has_method("separation"):
		return steering.separation(enemy_node.global_position, _enemy_neighbor_positions(enemy_node), enemy_separation_radius) * enemy_separation_weight
	return Vector2.ZERO

func _enemy_seek_with_separation(enemy_node: Node2D) -> Vector2:
	var desired := Vector2.ZERO
	if steering != null and steering.has_method("seek"):
		desired = steering.seek(enemy_node.global_position, player.global_position)
	else:
		desired = (player.global_position - enemy_node.global_position).normalized()
	if steering != null and steering.has_method("separation"):
		desired += steering.separation(enemy_node.global_position, _enemy_neighbor_positions(enemy_node), enemy_separation_radius) * enemy_separation_weight
	return desired.normalized() if desired.length() > 1.0 else desired

func _update_enemy_attack(enemy_node: Node2D, delta: float) -> void:
	if enemy_node == null or player == null:
		return
	var attack_profile: Dictionary = Dictionary(enemy_node.get_meta("attack_profile", {}))
	if attack_profile.is_empty():
		return
	var cooldown: float = max(0.0, float(enemy_node.get_meta("attack_cooldown", 0.0)) - delta)
	enemy_node.set_meta("attack_cooldown", cooldown)
	if cooldown > 0.0:
		return
	var fire_radius: float = float(attack_profile.get("fire_radius", 0.0))
	if fire_radius <= 0.0 or enemy_node.global_position.distance_to(player.global_position) > fire_radius:
		return
	if _fire_enemy_projectile(enemy_node, attack_profile) != null:
		enemy_node.set_meta("attack_cooldown", float(max(0, int(attack_profile.get("cooldown_ms", 0)))) / 1000.0)

func _fire_enemy_projectile(enemy_node: Node2D, attack_profile: Dictionary) -> Node:
	var core: Node = _core()
	if core == null or core.spawn_pool == null or player == null:
		return null
	var direction: Vector2 = (player.global_position - enemy_node.global_position).normalized()
	if direction == Vector2.ZERO:
		return null
	var projectile_id: String = String(attack_profile.get("projectile_id", ""))
	var projectile_speed: float = float(attack_profile.get("projectile_speed", 0.0))
	var projectile_damage: int = int(attack_profile.get("damage", 0))
	var projectile_range: float = float(attack_profile.get("range", 0.0))
	if projectile_id.is_empty() or projectile_speed <= 0.0 or projectile_damage <= 0 or projectile_range <= 0.0:
		return null
	var texture_key: String = String(attack_profile.get("texture_key", "bullet_projectile"))
	var visual_metric_key: String = String(attack_profile.get("visual_metric_key", "bullet_projectile_visual_size"))
	var bullet: Node = core.spawn_pool.spawn(func(instance: Node) -> void:
		instance.name = "EnemyProjectile"
		instance.set_meta("source", "enemy")
		instance.set_meta("enemy_id", int(enemy_node.get_meta("enemy_id", 0)))
		instance.set_meta("direction", direction)
		instance.set_meta("velocity", direction * projectile_speed)
		instance.set_meta("damage", projectile_damage)
		instance.set_meta("range", projectile_range)
		instance.set_meta("distance", 0.0)
		instance.set_meta("projectile_type", projectile_id)
		instance.set_meta("texture_key", texture_key)
		instance.set_meta("behavior_tags", Array(attack_profile.get("behavior_tags", [])))
		if instance is Node2D:
			if instance is Sprite2D:
				(instance as Sprite2D).texture = _skin_texture(texture_key)
				_apply_sprite_visual_size(instance as Sprite2D, visual_metric_key)
			(instance as Node2D).global_position = enemy_node.global_position
			(instance as Node2D).rotation = direction.angle()
	)
	if bullet != null:
		_publish("enemy_projectile_fired", {"enemy_id": int(enemy_node.get_meta("enemy_id", 0)), "projectile_type": projectile_id, "wave": current_wave})
		_track("enemy_projectile_fired", {"projectile_type": projectile_id, "wave": current_wave})
	return bullet

func _enemy_neighbor_positions(enemy_node: Node2D) -> Array:
	var positions: Array = []
	if enemy_container == null:
		return positions
	for other in enemy_container.get_children():
		if other == enemy_node or not (other is Node2D):
			continue
		positions.append((other as Node2D).global_position)
	return positions

func movement_debug_step(input_vector: Vector2, delta: float) -> Dictionary:
	_update_player_with_input(input_vector, delta)
	_update_enemies(delta)
	var first_enemy_velocity := Vector2.ZERO
	if enemy_container != null and enemy_container.get_child_count() > 0:
		first_enemy_velocity = enemy_container.get_child(0).get_meta("velocity", Vector2.ZERO)
	return {
		"player_velocity": _player_velocity,
		"player_velocity_length": _player_velocity.length(),
		"first_enemy_velocity": first_enemy_velocity,
		"first_enemy_velocity_length": first_enemy_velocity.length()
	}

func _find_hit_enemy(bullet: Node2D) -> Node:
	if enemy_container == null:
		return null
	for enemy in enemy_container.get_children():
		if enemy is Node2D and bullet.global_position.distance_to((enemy as Node2D).global_position) <= hit_radius:
			return enemy
	return null

func _apply_contact_damage(enemy: Node2D) -> void:
	var core: Node = _core()
	if enemy == null or player == null or core == null or core.session == null or not core.session.is_running():
		return
	if _contact_timer > 0.0:
		return
	if player.global_position.distance_to(enemy.global_position) > contact_radius:
		return
	var result: Dictionary = apply_player_damage(enemy_contact_damage, bool(enemy.get_meta("boss", false)), int(enemy.get_meta("enemy_id", 0)))
	if bool(result.get("accepted", false)):
		_contact_timer = contact_cooldown

func apply_player_damage(damage: int, from_boss: bool = false, enemy_id: int = 0) -> Dictionary:
	if player == null:
		return {"accepted": false, "hp": 0, "player_dead": false}
	var core: Node = _core()
	if core == null or core.session == null or not core.session.is_running():
		return {"accepted": false, "hp": int(player.get_meta("hp", 0)), "player_dead": false}
	var amount: int = int(max(1, damage))
	var max_hp: int = int(max(1, int(player.get_meta("max_hp", player_max_hp))))
	var hp: int = int(max(0, int(player.get_meta("hp", max_hp)) - amount))
	player.set_meta("hp", hp)
	player.set_meta("max_hp", max_hp)
	if hp > 0:
		player.modulate = Color(1.0, 0.72, 0.72, 1.0)
	else:
		player.modulate = Color(0.55, 0.55, 0.55, 0.85)
	_publish("player_damaged", {"hp": hp, "max_hp": max_hp, "damage": amount, "boss": from_boss, "enemy_id": enemy_id, "wave": current_wave})
	_track("player_damaged", {"hp": hp, "damage": amount, "boss": from_boss, "wave": current_wave})
	_show_feedback(player.global_position, _format_skin_text("player_damage_feedback_format", [amount]), skin.get_color("accent", Color.WHITE) if skin != null else Color.WHITE)
	_play_core_feedback("damage", 16)
	_update_hud()
	if hp > 0:
		return {"accepted": true, "hp": hp, "player_dead": false}
	_publish("player_dead", {"wave": current_wave, "kills": kills, "score": _session_score()})
	_track("player_dead", {"wave": current_wave, "kills": kills})
	_show_feedback(_play_center(), _skin_text("player_dead_feedback"), skin.get_color("danger", Color.WHITE) if skin != null else Color.WHITE)
	core.session.apply_move({"player_dead": true, "wave": current_wave})
	_update_hud()
	_show_result_overlay("defeated")
	return {"accepted": true, "hp": hp, "player_dead": true}

func _aim_direction() -> Vector2:
	if player == null:
		return Vector2.RIGHT
	var viewport := get_viewport()
	if viewport == null:
		return Vector2.RIGHT
	var mouse_position := viewport.get_mouse_position()
	return (mouse_position - player.global_position).normalized()

func _should_fire_projectile() -> bool:
	var manual_pressed := InputMap.has_action("lhfp_fire") and Input.is_action_pressed("lhfp_fire")
	if fire_controller != null and fire_controller.has_method("should_fire"):
		return fire_controller.should_fire(String(runtime_ssot.get("fire_mode", fire_mode)), _fire_timer, enemy_container, manual_pressed)
	return manual_pressed and _fire_timer <= 0.0

func _play_rect() -> Rect2:
	return _arena_rect()

func _arena_rect() -> Rect2:
	var arena_width := float(runtime_ssot.get("arena_width", _viewport_size().x))
	var arena_height := float(runtime_ssot.get("arena_height", _viewport_size().y))
	return Rect2(Vector2.ZERO, Vector2(max(1.0, arena_width), max(1.0, arena_height)))

func _arena_edge_margin() -> float:
	return max(0.0, float(runtime_ssot.get("arena_edge_margin", arena_edge_margin)))

func _arena_safe_rect() -> Rect2:
	var rect := _arena_rect()
	var margin := _arena_edge_margin()
	if margin <= 0.0:
		return rect
	return rect.grow(-margin)

func _viewport_size() -> Vector2:
	var viewport := get_viewport()
	if viewport == null:
		return Vector2(480.0, 270.0)
	return viewport.get_visible_rect().size

func _play_center() -> Vector2:
	var rect := _arena_rect()
	return rect.position + rect.size * 0.5

func _camera_view_rect() -> Rect2:
	var viewport_size := _viewport_size()
	var center := gameplay_camera.global_position if gameplay_camera != null else _play_center()
	return Rect2(center - viewport_size * 0.5, viewport_size)

func _spawn_view_rect() -> Rect2:
	_update_camera()
	return _camera_view_rect().grow(-_arena_edge_margin())

func _spawn_radius() -> float:
	var size := _play_rect().size
	var radius_min := float(runtime_ssot.get("enemy_spawn_radius_min", enemy_spawn_radius_min))
	var radius_scale := float(runtime_ssot.get("enemy_spawn_radius_scale", enemy_spawn_radius_scale))
	return max(max(radius_min, min(size.x, size.y) * radius_scale), float(runtime_ssot.get("enemy_spawn_safe_radius", enemy_spawn_safe_radius)))

func _safe_enemy_spawn_position(candidate_position: Vector2) -> Vector2:
	return _safe_enemy_spawn_position_in_rect(candidate_position, _arena_safe_rect(), {})

func _safe_enemy_spawn_position_in_rect(candidate_position: Vector2, bounds_rect: Rect2, _archetype: Dictionary = {}) -> Vector2:
	var clamped := _clamp_to_rect(candidate_position, bounds_rect)
	if player == null:
		return clamped
	var safe_radius := float(runtime_ssot.get("enemy_spawn_safe_radius", enemy_spawn_safe_radius))
	if safe_radius <= 0.0 or clamped.distance_to(player.global_position) >= safe_radius:
		return clamped
	var rect := bounds_rect
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return _play_center()
	var left := rect.position.x
	var top := rect.position.y
	var right := rect.position.x + rect.size.x
	var bottom := rect.position.y + rect.size.y
	var player_position := player.global_position
	var projected_x: float = clamp(player_position.x, left, right)
	var projected_y: float = clamp(player_position.y, top, bottom)
	var candidates := [
		Vector2(left, projected_y),
		Vector2(right, projected_y),
		Vector2(projected_x, top),
		Vector2(projected_x, bottom),
		Vector2(left, top),
		Vector2(right, top),
		Vector2(left, bottom),
		Vector2(right, bottom)
	]
	var best := clamped
	var best_distance := 1000000000.0
	var farthest := clamped
	var farthest_player_distance := -1000000000.0
	for point in candidates:
		var spawn_point: Vector2 = point
		var player_distance: float = spawn_point.distance_to(player_position)
		if player_distance > farthest_player_distance:
			farthest_player_distance = player_distance
			farthest = spawn_point
		if player_distance < safe_radius:
			continue
		var candidate_distance: float = spawn_point.distance_to(candidate_position)
		if candidate_distance < best_distance:
			best_distance = candidate_distance
			best = spawn_point
	if best.distance_to(player_position) >= safe_radius:
		return best
	return farthest

func _edge_enemy_spawn_position(direction: Vector2) -> Vector2:
	if player == null:
		return _safe_enemy_spawn_position(_play_center())
	var spawn_direction := direction.normalized()
	if spawn_direction == Vector2.ZERO:
		spawn_direction = Vector2.RIGHT
	var rect := _spawn_view_rect()
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return _play_center()
	var player_position := _clamp_to_play_rect(player.global_position)
	var best_distance := 1000000000.0
	var edge_point := _safe_enemy_spawn_position_in_rect(player_position + spawn_direction * _spawn_radius(), rect, {})
	if spawn_direction.x > 0.0:
		var t_right: float = ((rect.position.x + rect.size.x) - player_position.x) / spawn_direction.x
		if t_right >= 0.0 and t_right < best_distance:
			var y_right: float = player_position.y + spawn_direction.y * t_right
			if y_right >= rect.position.y and y_right <= rect.position.y + rect.size.y:
				best_distance = t_right
				edge_point = Vector2(rect.position.x + rect.size.x, y_right)
	elif spawn_direction.x < 0.0:
		var t_left: float = (rect.position.x - player_position.x) / spawn_direction.x
		if t_left >= 0.0 and t_left < best_distance:
			var y_left: float = player_position.y + spawn_direction.y * t_left
			if y_left >= rect.position.y and y_left <= rect.position.y + rect.size.y:
				best_distance = t_left
				edge_point = Vector2(rect.position.x, y_left)
	if spawn_direction.y > 0.0:
		var t_bottom: float = ((rect.position.y + rect.size.y) - player_position.y) / spawn_direction.y
		if t_bottom >= 0.0 and t_bottom < best_distance:
			var x_bottom: float = player_position.x + spawn_direction.x * t_bottom
			if x_bottom >= rect.position.x and x_bottom <= rect.position.x + rect.size.x:
				best_distance = t_bottom
				edge_point = Vector2(x_bottom, rect.position.y + rect.size.y)
	elif spawn_direction.y < 0.0:
		var t_top: float = (rect.position.y - player_position.y) / spawn_direction.y
		if t_top >= 0.0 and t_top < best_distance:
			var x_top: float = player_position.x + spawn_direction.x * t_top
			if x_top >= rect.position.x and x_top <= rect.position.x + rect.size.x:
				best_distance = t_top
				edge_point = Vector2(x_top, rect.position.y)
	return _safe_enemy_spawn_position_in_rect(edge_point, rect, {})

func _clamp_to_play_rect(world_position: Vector2) -> Vector2:
	return _clamp_to_rect(world_position, _arena_safe_rect())

func _clamp_to_rect(world_position: Vector2, rect: Rect2) -> Vector2:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return _play_center()
	return Vector2(
		clamp(world_position.x, rect.position.x, rect.position.x + rect.size.x),
		clamp(world_position.y, rect.position.y, rect.position.y + rect.size.y)
	)

func _enemy_archetype_for_wave(_wave_index: int) -> Dictionary:
	if combat_catalog == null:
		return {}
	var fallback: Dictionary = combat_catalog.enemy_archetype_for_wave(_wave_index)
	if threat_director != null and threat_director.has_method("enemy_archetype_for_wave") and combat_catalog.has_method("enemy_archetypes"):
		return threat_director.enemy_archetype_for_wave(_wave_index, combat_catalog.enemy_archetypes(), fallback, -1.0, _active_enemy_counts())
	return fallback

func _active_enemy_counts() -> Dictionary:
	var roles := {}
	var archetypes := {}
	if enemy_container == null:
		return {"roles": roles, "archetypes": archetypes}
	for enemy in enemy_container.get_children():
		if not (enemy is Node):
			continue
		var role := String(enemy.get_meta("role", ""))
		if not role.is_empty():
			roles[role] = int(roles.get(role, 0)) + 1
		var archetype_id := String(enemy.get_meta("enemy_type", ""))
		if not archetype_id.is_empty():
			archetypes[archetype_id] = int(archetypes.get(archetype_id, 0)) + 1
	return {"roles": roles, "archetypes": archetypes}

func _spawn_threat_batch(wave_index: int) -> Array:
	var spawned: Array = []
	var remaining: int = max(0, _wave_spawn_budget - _wave_spawned_count)
	if remaining <= 0:
		return spawned
	var enemies_this_batch: int = min(_threat_spawn_batch_for_wave(wave_index, remaining), remaining)
	var radius := _spawn_radius() * _threat_spawn_radius_multiplier_for_wave(wave_index, 1.0)
	for i in range(enemies_this_batch):
		var serial_index := _wave_spawned_count + i
		var angle := (TAU / float(max(1, _wave_spawn_budget))) * float(serial_index)
		var offset := Vector2(cos(angle), sin(angle)) * radius
		var archetype: Dictionary = _enemy_archetype_for_wave(wave_index)
		spawned.append(_spawn_enemy(false, _edge_enemy_spawn_position(offset.normalized()), archetype))
	_wave_spawned_count += spawned.size()
	if _wave_spawned_count >= _wave_spawn_budget:
		_threat_spawn_timer = 0.0
	return spawned

func _update_threat_spawns(delta: float) -> Array:
	if current_wave <= 0:
		return []
	if bool(runtime_ssot.get("boss_enabled", false)) and current_wave >= int(runtime_ssot.get("boss_wave_index", boss_wave_index)):
		return []
	if _wave_spawned_count >= _wave_spawn_budget:
		return []
	_threat_spawn_timer = max(0.0, _threat_spawn_timer - delta)
	if _threat_spawn_interval > 0.0 and _threat_spawn_timer > 0.0:
		return []
	var spawned := _spawn_threat_batch(current_wave)
	_threat_spawn_timer = _threat_spawn_interval
	return spawned

func _threat_spawn_batch_for_wave(wave_index: int, fallback: int) -> int:
	if threat_director != null and threat_director.has_method("spawn_batch_for_wave"):
		return int(threat_director.spawn_batch_for_wave(wave_index, fallback))
	return fallback

func _threat_spawn_interval_ms_for_wave(wave_index: int, fallback: int) -> int:
	if threat_director != null and threat_director.has_method("spawn_interval_ms_for_wave"):
		return int(threat_director.spawn_interval_ms_for_wave(wave_index, fallback))
	return fallback

func _threat_spawn_radius_multiplier_for_wave(wave_index: int, fallback: float) -> float:
	if threat_director != null and threat_director.has_method("spawn_radius_multiplier_for_wave"):
		return float(threat_director.spawn_radius_multiplier_for_wave(wave_index, fallback))
	return fallback

func _projectile_archetype(projectile_id: String = "") -> Dictionary:
	if combat_catalog == null:
		return {}
	return combat_catalog.projectile_archetype(projectile_id)

func _projectile_should_return_after_hit(projectile: Node, enemy: Node) -> bool:
	if projectile_runtime != null and projectile_runtime.has_method("should_return_after_hit"):
		return projectile_runtime.should_return_after_hit(projectile, enemy)
	return true

func _resolve_projectile_direction(projectile: Dictionary, requested_direction: Vector2) -> Vector2:
	if targeting != null and targeting.has_method("resolve_direction") and player != null:
		return targeting.resolve_direction(player.global_position, requested_direction, enemy_container, String(projectile.get("targeting_mode", "aim_direction")))
	var fallback := requested_direction.normalized()
	return Vector2.RIGHT if fallback == Vector2.ZERO else fallback

func _enemy_score_value(enemy: Node, is_boss: bool) -> int:
	if enemy == null:
		return boss_score if is_boss else enemy_score
	return int(enemy.get_meta("score_value", boss_score if is_boss else enemy_score))

func _clear_enemies() -> void:
	if enemy_container == null:
		return
	for enemy in enemy_container.get_children():
		enemy_container.remove_child(enemy)
		enemy.free()

func _add_player_shape(parent: Node2D) -> void:
	var body := Sprite2D.new()
	body.name = "Body"
	body.texture = _skin_texture("player_ship")
	_apply_sprite_visual_size(body, "player_ship_visual_size")
	parent.add_child(body)

func _apply_sprite_visual_size(sprite: Sprite2D, metric_key: String) -> void:
	if sprite == null or sprite.texture == null:
		return
	var target_size := _skin_vector2_metric(metric_key)
	if target_size == Vector2.ZERO:
		return
	var texture_size := Vector2(sprite.texture.get_width(), sprite.texture.get_height())
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var uniform_scale: float = min(target_size.x / texture_size.x, target_size.y / texture_size.y)
	sprite.scale = Vector2(uniform_scale, uniform_scale)

func _update_enemy_visual(enemy: Node) -> void:
	if not (enemy is CanvasItem):
		return
	var hp: int = int(max(0, int(enemy.get_meta("hp", 0))))
	var max_hp: int = int(max(1, int(enemy.get_meta("max_hp", 1))))
	(enemy as CanvasItem).modulate = Color(1.0, 1.0, 1.0, 0.45 + 0.55 * (float(hp) / float(max_hp)))

func _add_enemy_hp_bar(enemy: Sprite2D) -> void:
	if enemy == null:
		return
	var bar := ColorRect.new()
	bar.name = "HpBar"
	bar.color = skin.get_color("accent", Color(0.95, 0.70, 0.31, 0.95)) if skin != null else Color(0.95, 0.70, 0.31, 0.95)
	bar.position = _skin_vector2_metric("enemy_hp_bar_offset")
	bar.size = _skin_vector2_metric("enemy_hp_bar_size")
	bar.set_meta("full_size", bar.size)
	enemy.add_child(bar)

func _update_enemy_hp_bar(enemy: Node) -> void:
	if enemy == null:
		return
	var bar := enemy.get_node_or_null("HpBar") as ColorRect
	if bar == null:
		return
	var hp: int = int(max(0, int(enemy.get_meta("hp", 0))))
	var max_hp: int = int(max(1, int(enemy.get_meta("max_hp", 1))))
	var full_size: Vector2 = bar.get_meta("full_size", bar.size)
	bar.size.x = full_size.x * (float(hp) / float(max_hp))

func _skin_vector2_metric(metric_key: String) -> Vector2:
	if skin == null:
		return Vector2.ZERO
	var metric = skin.get_metric(metric_key, Vector2.ZERO)
	if metric is Vector2:
		return metric
	return Vector2.ZERO

func _skin_int_metric(metric_key: String) -> int:
	if skin == null:
		return 0
	return int(skin.get_metric(metric_key, 0))

func _skin_float_metric(metric_key: String) -> float:
	if skin == null:
		return 0.0
	return float(skin.get_metric(metric_key, 0.0))

func _show_feedback(world_position: Vector2, text: String, color: Color) -> void:
	_setup_nodes()
	if feedback_layer == null:
		return
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", _skin_int_metric("feedback_font_size"))
	label.add_theme_color_override("font_color", color)
	label.position = world_position + _skin_vector2_metric("feedback_offset")
	label.set_meta("source_position", world_position)
	label.set_meta("ttl_frames", _skin_int_metric("feedback_ttl_frames"))
	feedback_layer.add_child(label)

func _update_feedback() -> void:
	if feedback_layer == null:
		return
	for child in feedback_layer.get_children():
		var ttl := int(child.get_meta("ttl_frames", 0)) - 1
		child.set_meta("ttl_frames", ttl)
		if child is Control:
			(child as Control).position.y -= _skin_float_metric("feedback_drift_per_frame")
		if ttl <= 0:
			feedback_layer.remove_child(child)
			child.queue_free()

func _apply_skin() -> void:
	if skin == null:
		return
	skin.apply_world_sprite(get_node_or_null("Backdrop/GameplayBackground") as Sprite2D, "gameplay_background", _arena_rect())
	skin.apply_texture_rect(get_node_or_null("HUD/HudFrame") as TextureRect, "hud_score_frame")
	var status := get_node_or_null("HUD/Status") as Label
	if status != null:
		status.add_theme_color_override("font_color", skin.get_color("text", Color.WHITE))

func _skin_text(key: String) -> String:
	if skin == null:
		return ""
	return skin.get_text(key)

func _format_skin_text(key: String, values: Array) -> String:
	var template := _skin_text(key)
	if template.is_empty():
		return ""
	return template % values

func _skin_texture(key: String) -> Texture2D:
	if skin == null:
		return null
	return skin.get_texture(key)

func _submit_wave_move() -> void:
	var core: Node = _core()
	if core != null and core.session != null and core.session.is_running():
		core.session.apply_move({"wave": current_wave})

func _submit_combat_move(score_delta: int, kill_delta: int, defeated_boss: bool) -> void:
	var core: Node = _core()
	if core != null and core.session != null and core.session.is_running():
		core.session.apply_move({
			"score_delta": score_delta,
			"kills": kill_delta,
			"wave": current_wave,
			"boss_defeated": defeated_boss
		})

func _handle_wave_clear() -> void:
	if enemy_container == null or enemy_container.get_child_count() > 0:
		return
	if _wave_spawned_count < _wave_spawn_budget:
		return
	var wave_count := int(runtime_ssot.get("wave_count", current_wave))
	if current_wave < wave_count:
		if _request_wave_upgrade(current_wave + 1):
			return
		_show_feedback(_play_center(), _format_skin_text("wave_start_feedback_format", [current_wave + 1]), skin.get_color("signal", Color.WHITE) if skin != null else Color.WHITE)
		spawn_wave(current_wave + 1)
		return
	_submit_level_clear()

func _request_wave_upgrade(next_wave: int) -> bool:
	var core: Node = _core()
	if core == null or core.overlay_manager == null or upgrade_catalog == null or not upgrade_catalog.has_method("pick_options"):
		return false
	_close_upgrade_overlay()
	active_upgrade_options = upgrade_catalog.pick_options(3)
	if active_upgrade_options.is_empty():
		return false
	_pending_upgrade_next_wave = next_wave
	var payload := {
		"level_id": String(runtime_ssot.get("level_id", level_id)),
		"wave": current_wave,
		"next_wave": next_wave,
		"options": active_upgrade_options.duplicate(true)
	}
	var err: int = core.overlay_manager.request_overlay(upgrade_overlay_key, payload)
	if err != OK:
		_pending_upgrade_next_wave = 0
		active_upgrade_options = []
		return false
	var overlay_path: String = core.overlay_manager.get_overlay_path(upgrade_overlay_key)
	if overlay_path.is_empty():
		_pending_upgrade_next_wave = 0
		active_upgrade_options = []
		return false
	var packed := load(overlay_path) as PackedScene
	if packed == null:
		_pending_upgrade_next_wave = 0
		active_upgrade_options = []
		return false
	_upgrade_overlay = packed.instantiate()
	_upgrade_overlay.name = "UpgradeOverlay"
	if _upgrade_overlay.get("next_wave") != null:
		_upgrade_overlay.set("next_wave", next_wave)
	if _upgrade_overlay.get("options") != null:
		_upgrade_overlay.set("options", active_upgrade_options.duplicate(true))
	add_child(_upgrade_overlay)
	return true

func _apply_upgrade(upgrade: Dictionary) -> void:
	var target_key := String(upgrade.get("target_key", ""))
	var operation := String(upgrade.get("operation", ""))
	if target_key.is_empty() or operation.is_empty():
		return
	var current_value = runtime_ssot.get(target_key, get(target_key) if _has_property(target_key) else null)
	var next_value = _upgrade_value(current_value, operation, upgrade.get("value", null))
	if next_value == null:
		return
	if upgrade_catalog != null and upgrade_catalog.has_method("record_selection"):
		upgrade_catalog.record_selection(String(upgrade.get("id", "")))
		if upgrade_catalog.has_method("upgrade_counts"):
			runtime_ssot["upgrade_counts"] = upgrade_catalog.upgrade_counts()
	runtime_ssot[target_key] = next_value
	if _has_property(target_key):
		set(target_key, next_value)
	_publish("upgrade_selected", {
		"level_id": String(runtime_ssot.get("level_id", level_id)),
		"wave": current_wave,
		"upgrade_id": String(upgrade.get("id", "")),
		"target_key": target_key
	})
	_track("upgrade_selected", {"wave": current_wave, "upgrade_id": String(upgrade.get("id", "")), "target_key": target_key})

func _upgrade_value(current_value, operation: String, modifier):
	match operation:
		"multiply":
			return float(current_value) * float(modifier)
		"add":
			return float(current_value) + float(modifier)
		"set":
			return modifier
	return null

func _has_property(property_name: String) -> bool:
	for property in get_property_list():
		if String(Dictionary(property).get("name", "")) == property_name:
			return true
	return false

func _submit_level_clear() -> void:
	var core: Node = _core()
	_publish("level_cleared", {"wave": current_wave, "kills": kills, "score": _session_score()})
	_track("level_cleared", {"wave": current_wave, "kills": kills})
	_show_feedback(_play_center(), _skin_text("level_clear_feedback"), skin.get_color("signal", Color.WHITE) if skin != null else Color.WHITE)
	if core != null and core.session != null and core.session.is_running():
		core.session.apply_move({"wave": current_wave, "waves_cleared": true})
	_show_result_overlay("cleared")

func _show_result_overlay(outcome: String) -> void:
	var core: Node = _core()
	if core == null or core.overlay_manager == null:
		return
	_result_flow_active = true
	_submit_result_score(outcome)
	var needs_username := _needs_username_for_score(_result_score_mode())
	var payload := {
		"outcome": outcome,
		"score_mode": _result_score_mode(),
		"level_id": String(runtime_ssot.get("level_id", level_id)),
		"next_level_id": String(runtime_ssot.get("next_level_id", "")),
		"has_next_sector": _has_next_sector(),
		"campaign_complete": outcome == "cleared" and not _has_next_sector(),
		"needs_username": needs_username,
		"wave": current_wave,
		"kills": kills,
		"score": _session_score()
	}
	var err: int = core.overlay_manager.request_overlay(result_overlay_key, payload)
	if err != OK:
		_result_flow_active = false
		return
	var overlay_path: String = core.overlay_manager.get_overlay_path(result_overlay_key)
	if overlay_path.is_empty():
		_result_flow_active = false
		return
	var packed := load(overlay_path) as PackedScene
	if packed == null:
		_result_flow_active = false
		return
	if _result_overlay != null and is_instance_valid(_result_overlay):
		_result_overlay.queue_free()
	_result_overlay = packed.instantiate()
	_result_overlay.name = "ResultOverlay"
	if _result_overlay.get("panel_title") != null:
		_result_overlay.set("panel_title", _skin_text(_result_title_key(outcome)))
	if _result_overlay.get("panel_subtitle") != null:
		_result_overlay.set("panel_subtitle", _skin_text(_result_subtitle_key(outcome)))
	if _result_overlay.get("has_next_sector") != null:
		_result_overlay.set("has_next_sector", bool(payload.get("has_next_sector", false)))
	if _result_overlay.get("next_sector_id") != null:
		_result_overlay.set("next_sector_id", String(payload.get("next_level_id", "")))
	if _result_overlay.get("needs_username") != null:
		_result_overlay.set("needs_username", needs_username)
	add_child(_result_overlay)
	_result_flow_active = false

func _has_next_sector() -> bool:
	return not String(runtime_ssot.get("next_level_id", "")).is_empty()

func _needs_username_for_score(mode: String) -> bool:
	var core: Node = _core()
	if core == null or core.save_store == null:
		return false
	return core.save_store.get_username().strip_edges().is_empty() and core.save_store.get_pending_score(mode) > 0

func _result_title_key(outcome: String) -> String:
	if outcome != "cleared":
		return "result_defeated_title"
	return "campaign_clear_title" if not _has_next_sector() else "result_clear_title"

func _result_subtitle_key(outcome: String) -> String:
	if outcome != "cleared":
		return "result_defeated_subtitle"
	return "campaign_clear_subtitle" if not _has_next_sector() else "result_clear_subtitle"

func _close_runtime_overlays() -> void:
	var core: Node = _core()
	if _result_overlay != null and is_instance_valid(_result_overlay):
		_result_overlay.queue_free()
	_result_overlay = null
	_close_upgrade_overlay()
	if _username_overlay != null and is_instance_valid(_username_overlay):
		_username_overlay.queue_free()
	_username_overlay = null
	if core != null and core.overlay_manager != null:
		core.overlay_manager.hide_overlay(result_overlay_key)
		core.overlay_manager.hide_overlay(upgrade_overlay_key)
		core.overlay_manager.hide_overlay(username_overlay_key)

func _close_upgrade_overlay() -> void:
	var core: Node = _core()
	if _upgrade_overlay != null and is_instance_valid(_upgrade_overlay):
		if _upgrade_overlay.get_parent() != null:
			_upgrade_overlay.get_parent().remove_child(_upgrade_overlay)
		_upgrade_overlay.queue_free()
	_upgrade_overlay = null
	if core != null and core.overlay_manager != null:
		core.overlay_manager.hide_overlay(upgrade_overlay_key)

func _show_username_overlay() -> void:
	var core: Node = _core()
	if core == null or core.overlay_manager == null:
		return
	if _result_flow_active or (_result_overlay != null and is_instance_valid(_result_overlay)):
		return
	var err: int = core.overlay_manager.request_overlay(username_overlay_key, {"reason": "score_submit"})
	if err != OK:
		return
	var overlay_path: String = core.overlay_manager.get_overlay_path(username_overlay_key)
	if overlay_path.is_empty():
		return
	var packed := load(overlay_path) as PackedScene
	if packed == null:
		return
	if _username_overlay != null and is_instance_valid(_username_overlay):
		return
	_username_overlay = packed.instantiate()
	_username_overlay.name = "UsernameOverlay"
	if _username_overlay.has_method("configure"):
		_username_overlay.configure(core)
	add_child(_username_overlay)

func _submit_result_score(outcome: String) -> void:
	if _result_score_submitted:
		return
	var core: Node = _core()
	if core == null:
		return
	var score_value := _session_score()
	if score_value <= 0:
		return
	_result_score_submitted = true
	core.submit_score({
		"mode": _result_score_mode(),
		"value": score_value,
		"level_id": String(runtime_ssot.get("level_id", level_id)),
		"outcome": outcome
	})
	_track("score_submit_requested", {"mode": _result_score_mode(), "value": score_value, "outcome": outcome})

func _result_score_mode() -> String:
	return "boss" if boss_defeated else "campaign"

func _publish(channel: String, payload: Dictionary) -> void:
	var core: Node = _core()
	if core != null and core.interaction_bus != null:
		core.interaction_bus.publish(channel, payload)

func _track(event_name: String, payload: Dictionary) -> void:
	var core: Node = _core()
	if core != null and core.analytics != null:
		core.analytics.track(event_name, payload)

func _play_core_feedback(event_name: String, vibration_ms: int) -> void:
	var core: Node = _core()
	if core == null or core.audio_haptics == null:
		return
	core.audio_haptics.play_event(event_name)
	core.audio_haptics.vibrate(vibration_ms)

func _update_hud() -> void:
	if hud_label == null:
		return
	var hp: int = 0
	var max_hp: int = int(max(1, player_max_hp))
	if player != null:
		max_hp = int(max(1, int(player.get_meta("max_hp", player_max_hp))))
		hp = int(max(0, int(player.get_meta("hp", max_hp))))
	hud_label.text = _format_skin_text("hud_status_format", [current_wave, hp, max_hp, kills, _session_score()])

func _session_score() -> int:
	var core: Node = _core()
	if core != null and core.session != null:
		return int(core.session.score)
	return 0

func _core() -> Node:
	if bootstrap == null:
		return null
	return bootstrap.core

func _character_update_definitions() -> Array:
	var core: Node = _core()
	if core == null or core.resource_registry == null:
		return []
	var table = core.resource_registry.get_resource("data.character_upgrade_table")
	if table == null:
		return []
	if table.has_method("definitions"):
		return table.definitions()
	return Array(table.get("character_updates", [])).duplicate(true)
