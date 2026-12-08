extends ItemNode

@export var chance: float = 10.0
@export var rotation_deg: float = 10.0
## It always adds one on each side so the middle one can stay centered
@export var base_extra_pairs: int = 1

func _apply_effect() -> void:
	if stack_count == 1:
		ProjectileManager.projectile_spawned.connect(_try_fire_extra_bullets)

func _try_fire_extra_bullets(projectile: Projectile) -> void:
	if !is_instance_valid(projectile): return
	if randi_range(1, 100) >= chance * stack_count: return
	
	var pairs_to_add = base_extra_pairs + (stack_count - 1)
	for pair in pairs_to_add:
		for i in [-1, 1]:
			var new_projectile: Projectile = projectile.duplicate()
			var angle: float = deg_to_rad(rotation_deg * (pair + 1)) * i
			
			new_projectile.initialize(_get_projectile_props(projectile))
			new_projectile.is_friendly = true
			new_projectile.direction = new_projectile.direction.rotated(
				Vector3.UP,
				angle
			)
			# Adding it directly to the world to avoid an infinite loop and so it doesn't add modifiers twice
			World.instance.add_child(new_projectile)
	

func _get_projectile_props(projectile: Projectile) -> ProjectileProps:
	var props: ProjectileProps = ProjectileProps.new()
	props.damage = projectile.damage
	props.is_friendly = projectile.is_friendly
	props.health = projectile.health
	props.is_invincible = projectile.is_invincible
	props.lifetime_seconds = projectile.lifetime_left
	props.direction = projectile.direction
	props.speed = projectile.speed
	
	return props
