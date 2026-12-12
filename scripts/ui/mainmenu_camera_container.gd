extends Node3D

@export var rotate_speed: float = 0.1

func _process(delta: float) -> void:
	rotate_y(rotate_speed * delta)
