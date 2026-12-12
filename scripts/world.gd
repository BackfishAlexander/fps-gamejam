class_name World
extends Node3D

static var instance: World

func _ready() -> void:
	instance = self


func _on_tree_exited() -> void:
	instance = null
