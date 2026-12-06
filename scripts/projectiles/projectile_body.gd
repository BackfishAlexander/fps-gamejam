class_name ProjectileBody
extends Node3D

@export var sprite: Sprite3D
@export var collision_shape: CollisionShape3D

func _ready() -> void:
	assert(
		sprite || collision_shape,
		"ProjectileBody '%s' must have a sprite and collision_shape assigned." % name
	)
	
	var parent = get_parent() as Projectile
	assert(parent is Projectile, "ProjectileBody '%s' must be a direct child of Projectile." % name)
	
	parent.body = self

func _process(_delta: float) -> void:
	var camera_position: Vector3 = FPSController.instance.camera.global_position
	if sprite.global_position != camera_position:
		sprite.look_at(FPSController.instance.camera.global_position)
