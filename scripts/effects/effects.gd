# For now I made one global effects script, we can divide this if needed
extends Node

var _explosion: PackedScene = preload("res://scenes/effects/explosion.tscn")

func summon_explosion(global_position: Vector3, size_scale: int = 1.0) -> void:
	var instance: Node3D = _explosion.instantiate()
	get_tree().current_scene.add_child(instance)
	instance.global_position = global_position
	instance.scale *= size_scale
