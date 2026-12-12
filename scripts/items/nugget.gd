class_name Nugget
extends Area3D

@export var value: int = 5


func activate(pos: Vector3) -> void:
	global_position = pos
	visible = true
	call_deferred("set_monitorable", true)

func deactivate() -> void:
	visible = false
	call_deferred("set_monitorable", false)
