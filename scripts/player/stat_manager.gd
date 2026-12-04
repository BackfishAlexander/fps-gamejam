extends Node

var _flat_bonuses: Dictionary[Stat.Id, float] = {}
var _multipliers: Dictionary[Stat.Id, float] = {}

func get_stat(stat: Stat.Id, default: float) -> float:
	var _flat = _flat_bonuses.get(stat, 0.0)
	var _mult = _multipliers.get(stat, 1.0)
	
	return (default + _flat) * _mult

func add_multiplier(stat: Stat.Id, amount: float) -> void:
	_multipliers[stat] = _multipliers.get(stat, amount) + amount

func add_flat_bonus(stat: Stat.Id, amount: float) -> void:
	_flat_bonuses[stat] = _flat_bonuses.get(stat, amount) + amount
