extends Node

var _modifiers: Array[ProjectileModifier] = []

func add_modifier(modifier: ProjectileModifier) -> void:
	_modifiers.append(modifier)

func spawn_projectile(projectile: Projectile, position: Vector3) -> void:
	for modifier in _modifiers:
		projectile.add_child(modifier.duplicate())
	
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = position
