class_name WeaponData
extends EquippableData

@export_group("Weapon Stats")
@export var damage := 20.0
@export var fire_rate := 2.0
@export var projectile_speed := 10.0
@export var projectile_lifetime := 4.0

@export_group("Projectile")
@export var projectile_body: PackedScene
@export var projectile_modifiers: Array[PackedScene] = []


func create_default_behavior() -> EquippableBehavior:
	return WeaponBehavior.new()
