class_name ProjectileModifier
extends Node3D
var projectile: Projectile

func _ready() -> void:
	if get_parent() is not Projectile:
		assert("ProjectileModifier %s must be a direct child of Projectile." % name)
	
	projectile = get_parent()
	
	_apply_effects()

func _apply_effects() -> void:
	pass
