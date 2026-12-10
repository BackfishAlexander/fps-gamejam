extends ItemNode

@export var chance: int = 5

func _apply_effect() -> void:
	if stack_count == 1:
		Signals.bullet_hit.connect(_chance_to_explode)

func _chance_to_explode(_target, pos: Vector3) -> void:
	if Rng.roll(chance + stack_count * 4):
		Effects.summon_explosion(pos)
