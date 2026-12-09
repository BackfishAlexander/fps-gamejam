class_name RicochetOffWalls
extends ProjectileModifier

@export var damage_mult_per_ricochet: float = 1.1

func _apply_effects() -> void:
	projectile.world_hit.connect(_ricochet)

func _ricochet() -> void:
	var new_projectile: Projectile = projectile.duplicate()
	new_projectile.initialize(ProjectileManager._get_current_projectile_props(projectile))
	
	var normal = projectile.shape_cast.get_collision_normal(0)
	new_projectile.direction = projectile.direction.bounce(normal)
	World.instance.add_child(new_projectile)
	
	new_projectile.damage *= damage_mult_per_ricochet
	projectile.queue_free()
