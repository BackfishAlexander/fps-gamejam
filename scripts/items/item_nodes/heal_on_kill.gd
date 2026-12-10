extends ItemNode

@export var health_per_kill: float = 5.0

func _apply_effect() -> void:
	Signals.enemy_killed.connect(_add_health.unbind(1))

func _add_health() -> void:
	FPSController.instance.health_component.add_health(health_per_kill * stack_count)
