extends ItemNode

func _apply_effect() -> void:
	ProjectileSignals.bullet_hit.connect(_chance_to_explode)

func _chance_to_explode(_target, pos: Vector3) -> void:
	if randi_range(1, 100) <= 10 * stack_count:
		Effects.summon_explosion(pos)
