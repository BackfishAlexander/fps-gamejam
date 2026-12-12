extends Node

signal nugget_collected

@export var currency_per_kill: int = 5
@export var nugget_attract_speed: float = 10.0
@export var pickup_range: float = 0.5

var _nugget_scene: PackedScene = preload("res://scenes/nugget.tscn")
var _nuggets: Array[Nugget] = []
var _nuggets_attracting: Array = []

func _ready() -> void:
	Signals.enemy_killed.connect(_drop_nugget_at_enemy)
	Signals.player_ready.connect(func():
		FPSController.instance.nugget_magnet.nugget_detected.connect(_start_attracting)
	)

func _physics_process(_delta: float) -> void:
	_attract_nuggets()

func _attract_nuggets() -> void:
	if _nuggets_attracting.is_empty() or FPSController.instance == null:
		return
	
	var player_pos: Vector3 = FPSController.instance.global_position
	
	for i in range(_nuggets_attracting.size() - 1, -1, -1):
		var nugget: Nugget = _nuggets_attracting[i]
		var to_player: Vector3 = player_pos - nugget.global_position
		var dir: Vector3 = to_player.normalized()
		nugget.global_position += dir * nugget_attract_speed * get_physics_process_delta_time()
		
		if to_player.length() <= pickup_range:
			_nuggets_attracting.remove_at(i)
			_nuggets.append(nugget)
			Currency.add(StatManager.get_stat(Stat.Id.CURRENCY_GAIN, nugget.value))
			nugget.deactivate()
			nugget_collected.emit()

func _drop_nugget_at_enemy(enemy: Enemy) -> void:
	var enemy_pos: Vector3 = enemy.global_position
	var nugget: Nugget = _nuggets.pop_back() if !_nuggets.is_empty() else _create_nugget()
	nugget.activate(enemy_pos)

func _start_attracting(nugget: Nugget) -> void:
	if nugget in _nuggets_attracting: return
	_nuggets_attracting.append(nugget)

func _create_nugget() -> Nugget:
	var nugget: Nugget = _nugget_scene.instantiate()
	World.instance.add_child(nugget)
	return nugget
	
