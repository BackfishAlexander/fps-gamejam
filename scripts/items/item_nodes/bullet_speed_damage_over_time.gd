extends ItemNode

@export var default_mult_per_second: float = 1.1
var _modifier_instance: BulletSpeedDamageOverTime

func _apply_effect() -> void:
	if !_modifier_instance:
		_modifier_instance = Scenes.MODIFIER_MORE_DAMAGE_SPEED_OVER_TIME.instantiate()
	
	_modifier_instance.mult_per_second = default_mult_per_second + (float(stack_count) / 10)
	ProjectileManager.add_modifier(_modifier_instance)
