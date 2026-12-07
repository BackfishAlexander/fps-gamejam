class_name BulletSpeedDamageOverTime
extends ProjectileModifier

@export var mult_per_second: float = 1.5

func _physics_process(delta: float) -> void:
	projectile.speed += (projectile.speed * mult_per_second * delta)
	projectile.damage += (projectile.speed * mult_per_second * delta)
