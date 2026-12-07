extends ItemNode

var zigzag_modifier = preload("res://scenes/projectiles/projectile_modifiers/zigzag.tscn")

func _apply_effect() -> void:
	ProjectileManager.add_modifier(zigzag_modifier.instantiate())
