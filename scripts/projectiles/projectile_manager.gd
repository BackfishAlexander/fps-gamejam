extends Node

signal projectile_spawned(projectile: Projectile)

var _modifiers: Array[ProjectileModifier] = []

func add_modifier(modifier: ProjectileModifier) -> void:
	_modifiers.append(modifier)

func remove_modifier(modifier: ProjectileModifier):
	if modifier in _modifiers:
		_modifiers.erase(modifier)

func spawn_projectile(projectile: Projectile, position: Vector3) -> void:
	for modifier in _modifiers:
		projectile.add_child(modifier.duplicate())
	
	World.instance.add_child(projectile)
	projectile.global_position = position
	
	projectile_spawned.emit(projectile)

func _get_current_projectile_props(projectile: Projectile) -> ProjectileProps:
	var props: ProjectileProps = ProjectileProps.new()
	props.damage = projectile.damage
	props.is_friendly = projectile.is_friendly
	props.health = projectile.health
	props.is_invincible = projectile.is_invincible
	props.lifetime_seconds = projectile.lifetime_left
	props.direction = projectile.direction
	props.speed = projectile.speed
	
	return props
