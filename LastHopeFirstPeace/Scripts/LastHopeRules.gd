class_name LastHopeRules
extends "res://addons/shinokute_game_core/core/game_rules_adapter.gd"

# Wraps Shinokute GameRulesAdapter. Keep shooter scoring state game-owned.

var _score := 0
var _kills := 0
var _wave := 0
var _level_id := "level_01"
var _boss_defeated := false
var _player_dead := false
var _level_cleared := false

func start_run(context: Dictionary) -> void:
	_score = 0
	_kills = 0
	_wave = 0
	_boss_defeated = false
	_player_dead = false
	_level_cleared = false
	_level_id = String(context.get("level_id", "level_01"))

func can_make_move(move: Dictionary) -> bool:
	return not _player_dead and (move.has("score_delta") or move.has("kills") or move.has("wave") or move.has("boss_defeated") or move.has("player_dead") or move.has("waves_cleared"))

func apply_move(move: Dictionary) -> Dictionary:
	if not can_make_move(move):
		return {"accepted": false, "score": _score, "kills": _kills, "wave": _wave}
	var score_delta := int(move.get("score_delta", 0))
	_score += score_delta
	_kills += int(move.get("kills", 0))
	_wave = max(_wave, int(move.get("wave", _wave)))
	_boss_defeated = _boss_defeated or bool(move.get("boss_defeated", false))
	_player_dead = _player_dead or bool(move.get("player_dead", false))
	_level_cleared = _level_cleared or bool(move.get("waves_cleared", false))
	return {
		"accepted": true,
		"score_delta": score_delta,
		"score": _score,
		"kills": _kills,
		"wave": _wave,
		"boss_defeated": _boss_defeated,
		"level_cleared": _level_cleared
	}

func is_game_over() -> bool:
	return _player_dead or _boss_defeated or _level_cleared

func calculate_score(event: Dictionary) -> int:
	return int(event.get("score_delta", event.get("score", 0)))

func get_result() -> Dictionary:
	return {
		"mode": "campaign",
		"level_id": _level_id,
		"score": _score,
		"kills": _kills,
		"wave": _wave,
		"boss_defeated": _boss_defeated,
		"level_cleared": _level_cleared,
		"player_dead": _player_dead
	}
