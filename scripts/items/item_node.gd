class_name ItemNode
extends Node3D

var stack_count: int = 1

func _ready() -> void:
	assert(get_parent() is ItemManager, "ItemNode must be a direct child of ItemManager.")
	_apply_effect()

func _apply_effect() -> void:
	pass
