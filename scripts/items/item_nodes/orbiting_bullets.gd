extends ItemNode

@export var radius: float = 2.5

@export_group("Projectiles")
@export var projectile_body: PackedScene
@export var damage: float = 50.0
@export var rotate_speed: float = 2.5


func _physics_process(delta: float) -> void:
	global_position = FPSController.instance.camera.global_position
	rotate_y(rotate_speed * delta)

func _apply_effect() -> void:
	_spawn_projectiles()

func _spawn_projectiles() -> void:
	for child in get_children():
		if child is Projectile:
			child.queue_free() # Resetting per pickup to properly spawn them
	
	var amount: int = stack_count * 2
	print(amount)
	for i in amount:
		var angle_rad: float = TAU * i / amount
		var spawn_pos = Vector3(cos(angle_rad), 0.0, sin(angle_rad)) * radius
		
		var projectile: Projectile = Scenes.PROJECTILE.instantiate()
		projectile.add_child(Scenes.MODIFIER_STANDING_STILL.instantiate())
		projectile.add_child(Scenes.MODIFIER_CAN_REPEATEDLY_HIT.instantiate())
		projectile.add_child(projectile_body.instantiate())
		
		projectile.initialize(_get_projectile_props())
		add_child(projectile)
		projectile.position = spawn_pos

func _get_projectile_props() -> ProjectileProps:
	var props: ProjectileProps = ProjectileProps.new()
	props.direction = Vector3.RIGHT
	props.is_invincible = true
	props.is_friendly = true
	props.damage = damage
	
	return props
