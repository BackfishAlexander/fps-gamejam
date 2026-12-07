extends ProjectileModifier

@export var hit_interval: float = 0.1
var _time: float = 0.0

func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= hit_interval:
		projectile._bodies_hit.clear()
		_time = 0.0
