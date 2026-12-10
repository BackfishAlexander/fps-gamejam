extends Node

@export var health_component: HealthComponent
@export var regen_interval: float = 2.5

var _regen_timer: float = 0.0

func _ready() -> void:
	assert(health_component != null, "RegenManager must have a HealthComponent assigned.")

func _process(delta: float) -> void:
	_regen_timer += delta
	if _regen_timer >= regen_interval:
		_regen()
		_regen_timer = 0

func _regen() -> void:
	health_component.add_health(StatManager.get_stat(Stat.Id.REGEN, 1))
