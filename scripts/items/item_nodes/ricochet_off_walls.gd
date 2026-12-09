extends ItemNode

var modifier_instance: RicochetOffWalls

func _apply_effect() -> void:
	if stack_count == 1:
		modifier_instance = Scenes.MODIFIER_RICOCHET_OFF_WALLS.instantiate()
		ProjectileManager.add_modifier(modifier_instance)
		return
	
	modifier_instance.damage_mult_per_ricochet += 0.1
