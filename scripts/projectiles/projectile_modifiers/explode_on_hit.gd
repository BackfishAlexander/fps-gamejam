extends ProjectileModifier

func _apply_effects() -> void:
	projectile.hit.connect(_explode)

func _explode() -> void:
	Effects.summon_explosion(projectile.global_position)
